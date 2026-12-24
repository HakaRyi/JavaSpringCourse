INSERT INTO lessons (
    course_id,
    slug,
    lesson_order,
    title,
    summary,
    estimated_minutes,
    teaching_goal,
    problem_statement,
    content_markdown,
    key_takeaways,
    published
) VALUES
(
    (SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'),
    'spring-data-jpa-4-va-persistence-context',
    1,
    'Spring Data JPA 4 và Persistence Context: Vì sao đổi setter mà database vẫn tự cập nhật?',
    'Giải ảo cơ chế dirty checking, first-level cache và chu kỳ flush trong Persistence Context trên Jakarta Persistence 3.2.',
    60,
    'Hiểu cơ chế quản lý trạng thái Entity của Persistence Context để giải thích được vì sao save() không phải lúc nào cũng chạy SQL ngay.',
    'Nhiều lập trình viên bất ngờ khi câu lệnh UPDATE tự chạy dù không gọi save(), hoặc ngược lại, gọi save() mà chưa thấy dòng mới trong database khi debug.',
    '## 1. Mục tiêu

Chúng ta muốn cập nhật tiêu đề một khóa học trong PostgreSQL mà không phải tự viết lặp đi lặp lại câu lệnh JDBC `PreparedStatement`, tự ánh xạ từng cột `ResultSet` sang object Java và tự theo dõi xem trường nào thực sự đã thay đổi.

## 2. Chướng ngại đầu tiên

Nếu viết bằng JDBC thuần, mỗi thao tác đọc ghi đều kéo theo hàng chục dòng mã chuyển đổi nhàm chán giữa bảng quan hệ và đối tượng Java. Khi chuyển sang Spring Data JPA 4, bạn gọi `course.setTitle("Moi")` bên trong một hàm `@Transactional` mà **quên gọi `repository.save(course)`** — nhưng lúc kiểm tra lại PostgreSQL, tiêu đề vẫn đã đổi!

Trong tình huống khác, một hàm chạy `save(newCourse)` rồi ném ngoại lệ sau đó, và bản ghi lại biến mất không dấu vết.

## 3. Tại sao điều đó xảy ra?

Hibernate (triển khai mặc định của **Jakarta Persistence 3.2** trong Spring Boot 4.2) không gửi từng dòng lệnh Java thẳng sang database ngay lập tức. Ở giữa code Java của bạn và PostgreSQL có một lớp đệm thông minh gọi là **`Persistence Context`** (mỗi `EntityManager` gắn với một context trong phạm vi một transaction).

Mọi Entity được tải lên từ database bên trong transaction đều ở trạng thái **managed** (đang được theo dõi). `Persistence Context` lưu một bản chụp trạng thái ban đầu (snapshot) và chỉ đồng bộ SQL xuống database khi **flush** (thường trước khi commit transaction hoặc trước một câu query có thể bị ảnh hưởng).

## 4. Tìm ra giải pháp

Khi nắm rõ 4 trạng thái vòng đời của Entity trong `Persistence Context`, mọi hành vi trở nên hoàn toàn dự đoán được:

- **Transient**: vừa tạo bằng `new`, JPA chưa hề biết tới.
- **Managed**: đang nằm trong `Persistence Context` (tải qua `findById` hoặc vừa gọi `persist`/`save`). Mọi thay đổi trên setter đều được **dirty checking** tự phát hiện và sinh câu `UPDATE` lúc flush.
- **Detached**: transaction đã đóng (`open-in-view: false`), đối tượng rời khỏi vùng theo dõi.
- **Removed**: đã đánh dấu xóa, sẽ phát câu `DELETE` khi flush.

Spring Data JPA 4 trên Spring Boot 4.2 bổ sung thêm các cải tiến như **Type-safe property paths** và cơ chế nhận diện Entity mới/cũ chuẩn xác qua `Persistable` / `EntityInformation` khi bạn tự gán ID (ví dụ UUID).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng `Persistence Context` như **giỏ hàng nháp trong siêu thị trước khi ra quầy thu ngân**. Bạn lấy một hộp sữa (tải Entity vào context), đổi sang loại ít đường (gọi setter). Hóa đơn ở quầy máy chủ PostgreSQL chưa hề bị in ra cho tới khi bạn **đẩy xe qua quầy thanh toán** (commit/flush). Nếu dọc đường bạn bỏ xe quay về (rollback vì exception), hóa đơn không bao giờ được ghi vào sổ cái.

*Giới hạn của phép ví von*: Khác với giỏ hàng chỉ lưu vài món đồ nhỏ, nếu bạn nạp 50.000 dòng Entity vào một `Persistence Context` duy nhất trong batch job, bộ nhớ snapshot sẽ phình to gây `OutOfMemoryError` và bước dirty checking sẽ chậm dần. Lúc đó phải `flush()` và `clear()` theo từng lô nhỏ hoặc dùng truy vấn cập nhật hàng loạt.

**Before** (gọi `save()` thừa thãi trên Entity đã managed và dựa vào `open-in-view: true`):

```java
@Service
public class LegacyCourseUpdateService {
    private final CourseRepository repository;

    public LegacyCourseUpdateService(CourseRepository repository) {
        this.repository = repository;
    }

    public void rename(Long id, String newTitle) {
        Course course = repository.findById(id).orElseThrow();
        course.setTitle(newTitle);
        repository.save(course);
    }
}
```

**After** (biên transaction tường minh, dựa đúng vào dirty checking và tắt `open-in-view: false`):

```java
@Service
public class CourseUpdateService {
    private final CourseRepository repository;

    public CourseUpdateService(CourseRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public void rename(Long id, String newTitle) {
        Course course = repository.findById(id).orElseThrow();
        course.rename(newTitle);
    }
}
```

Khi `rename` chạy, Hibernate mở `Persistence Context`, chụp bản gốc của `course`, ghi nhận trường `title` đổi giá trị lúc gọi `course.rename(newTitle)`, và tới cuối phương thức `@Transactional` mới phát duy nhất một câu `UPDATE` rồi commit.

## 6. Chướng ngại tiếp theo

`Persistence Context` giúp thao tác một bản ghi cực kỳ tiện. Nhưng chuyện gì sẽ xảy ra ngay khi một khóa học có danh sách 50 bài học (`@OneToMany`) và trang chủ hiển thị 20 khóa học kèm số bài học hoặc tên giảng viên?

## 7. Tiến hóa giải pháp

Trong cấu hình production, luôn đặt `spring.jpa.open-in-view: false`. Để `open-in-view: true` (mặc định lịch sử của Spring Boot) giữ kết nối database mở suốt quá trình serialize JSON ở Controller, dễ gây cạn kiệt connection pool và phát sinh truy vấn SQL ẩn ngoài tầm kiểm soát của tầng Service.

## 8. Bức tranh toàn cảnh

JPA không phải "hộp đen kỳ diệu": nó là một lớp quản lý trạng thái bằng `Persistence Context` giúp giảm code JDBC và gom lệnh SQL hợp lý. Bài học tiếp theo sẽ trực diện xử lý kẻ thù hiệu năng số một của JPA: **quan hệ Entity và lỗi truy vấn N+1**.',
    'Persistence Context theo dõi Entity trạng thái managed bằng bản chụp snapshot để chạy dirty checking khi flush.|Hiểu rõ 4 trạng thái: Transient, Managed, Detached, Removed.|Luôn đặt spring.jpa.open-in-view: false để không giữ kết nối DB mở ở tầng Controller.|Trên Spring Data JPA 4, dùng Persistable nếu tự sinh ID (như UUID) để tránh select thừa trước khi insert.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'),
    'quan-he-entity-va-phong-chong-n-plus-1',
    2,
    'Quan hệ Entity và triệt tiêu tận gốc lỗi truy vấn N+1',
    'Hiểu cơ chế Lazy vs Eager loading, đo số câu SQL thực tế và xử lý dứt điểm N+1 bằng JOIN FETCH, EntityGraph và DTO Projection.',
    65,
    'Thiết kế quan hệ Entity an toàn, phát hiện và diệt tận gốc lỗi N+1 thay vì phó mặc vào fetch mặc định.',
    'Một API hiển thị danh sách 100 khóa học tưởng chỉ chạy 1 câu SELECT nhưng thực chất bắn ra 101 câu truy vấn xuống PostgreSQL làm sập tải hệ thống.',
    '## 1. Mục tiêu

Chúng ta muốn lấy danh sách 100 khóa học kèm danh sách tiêu đề bài học (quan hệ 1-N giữa `Course` và `Lesson`) để hiển thị mục lục LMS với tốc độ phản hồi nhanh và số lượng câu SQL tối thiểu, ổn định dù có 10 hay 1.000 khóa học.

## 2. Chướng ngại đầu tiên

Một lập trình viên khai báo quan hệ `@OneToMany` rồi duyệt danh sách trong Service:

```java
List<Course> courses = courseRepository.findAll();
List<CourseOverview> result = courses.stream()
        .map(c -> new CourseOverview(c.getTitle(), c.getLessons().size()))
        .toList();
```

Khi kiểm tra log SQL với 100 khóa học trong PostgreSQL, màn hình cuộn xuống **101 câu SELECT**: 1 câu lấy toàn bộ khóa học, sau đó là 100 câu `SELECT * FROM lessons WHERE course_id = ?` lặp lại từng cái một!

## 3. Tại sao điều đó xảy ra?

Nguyên nhân gốc đến từ độ lệch giữa mô hình đối tượng Java và mô hình quan hệ SQL:

- Theo mặc định của Jakarta Persistence, `@OneToMany` và `@ManyToMany` là **`FetchType.LAZY`** (chưa tải ngay để tránh kéo cả database về RAM).
- Câu truy vấn `findAll()` chỉ sinh `SELECT * FROM courses`.
- Mỗi lần vòng lặp gọi `c.getLessons().size()`, proxy của Hibernate mới chạy thêm một chuyến đi mạng xuống PostgreSQL để tải riêng bài học của khóa đó. Với `N` khóa học, tổng số câu SQL là **`1 + N`**.

Còn nếu đổi sang `FetchType.EAGER`, lỗi N+1 vẫn không biến mất với JPQL (`findAll()` vẫn sinh truy vấn phụ!) và còn làm mọi nơi không cần `lessons` cũng phải gánh dữ liệu thừa.

## 4. Tìm ra giải pháp

Quy tắc chuẩn từ các chuyên gia hiệu năng JPA (Vlad Mihalcea, Thorben Janssen) gồm hai bước:

1. **Giữ mặc định mọi quan hệ ở `FetchType.LAZY`** (kể cả `@ManyToOne` và `@OneToOne` nếu không phải lúc nào cũng dùng).
2. **Chỉ tải đúng những gì từng use case cần** bằng một trong ba kỹ thuật: **`JOIN FETCH`** trong JPQL, **`@EntityGraph`** trên Repository, hoặc **DTO Projection** (chỉ SELECT đúng cột cần hiển thị).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng bạn cần mua quà cho 100 người bạn ở cùng một siêu thị. Lỗi N+1 giống như bạn đến siêu thị **mua đúng danh sách tên** rồi lái xe về nhà, sau đó lại lái xe ra siêu thị **100 lần riêng biệt** để mua từng món quà! Giải pháp `JOIN FETCH` hoặc `EntityGraph` giống như **cầm sẵn danh sách cả người lẫn quà đi một chuyến duy nhất** rồi mang về.

*Giới hạn của phép ví von*: Khi `JOIN FETCH` **nhiều collection `@OneToMany` cùng lúc** (ví dụ vừa `lessons` vừa `tags`), SQL tạo ra tích Đề-các (Cartesian product) làm số dòng nhân bội cực lớn gây tốn băng thông và lỗi `MultipleBagFetchException`. Khi gặp tình huống đó, hãy tách thành 2 truy vấn nhỏ hoặc dùng DTO Projection chuyên biệt.

**Before**: `courseRepository.findAll()` rồi truy cập `c.getLessons()` trong vòng lặp (sinh `1 + N` câu SQL).

**After** (sử dụng `JOIN FETCH` hoặc `@EntityGraph` để gói gọn còn đúng 1 câu SQL):

```java
public interface CourseRepository extends JpaRepository<Course, Long> {

    @Query("SELECT DISTINCT c FROM Course c LEFT JOIN FETCH c.lessons WHERE c.published = true")
    List<Course> findPublishedWithLessons();

    @EntityGraph(attributePaths = "lessons")
    List<Course> findByPublishedTrueOrderByModuleOrderAsc();
}
```

Với những màn hình danh sách chỉ cần hiển thị `title`, `slug` và **số lượng bài học** (không cần tải nội dung Markdown của từng bài), giải pháp tối ưu hơn nữa là một **DTO Projection** kèm `GROUP BY` — tiết kiệm cả RAM lẫn băng thông mạng.

## 6. Chướng ngại tiếp theo

Tối ưu tải quan hệ giúp màn hình hiển thị nhanh hơn nhiều. Tuy nhiên, nếu người dùng ở giao diện LMS nhập **bất kỳ tổ hợp bộ lọc tùy chọn nào** (từ khóa, cấp độ, số giờ tối thiểu, có bài học mới...) — ta không thể viết 16 phương thức `findByLevelAndTitleAndDuration...` khác nhau.

## 7. Tiến hóa giải pháp

Cảnh giác đặc biệt với **`JOIN FETCH` kết hợp phân trang (`Pageable`)** trên quan hệ `@OneToMany`. Hibernate không thể đặt `LIMIT/OFFSET` chính xác ở SQL khi một khóa học bị nhân ra thành nhiều dòng bởi phép JOIN bài học, nên nó sẽ cảnh báo `HHH90003004: firstResult/maxResults specified with collection fetch` và tải **toàn bộ bảng lên RAM** để cắt trang! Cách xử lý chuẩn là query trước danh sách ID đã phân trang (1 câu SQL nhanh), rồi tải dữ liệu chi tiết theo danh sách ID đó (`WHERE c.id IN :ids`).

## 8. Bức tranh toàn cảnh

Luôn giữ `LAZY`, đo thực tế số câu SQL (không đoán mò bằng cảm giác), và chọn công cụ tải dữ liệu theo đúng use case (`JOIN FETCH`, `@EntityGraph`, hoặc DTO Projection). Bài học tiếp theo sẽ giúp bạn giải quyết bài toán **lọc dữ liệu động sạch sẽ bằng Query Methods, JPQL và JPA Specification**.',
    'Giữ mặc định FetchType.LAZY cho quan hệ Entity, tránh lạm dụng EAGER.|Lỗi N+1 phát sinh khi duyệt collection lazy trong vòng lặp sau một query danh sách.|Triệt tiêu N+1 bằng JOIN FETCH, @EntityGraph hoặc DTO Projection tùy theo use case.|Không dùng JOIN FETCH trên @OneToMany trực tiếp với Pageable vì Hibernate sẽ phân trang trên RAM.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'),
    'query-methods-jpql-va-jpa-specification',
    3,
    'Query Methods, JPQL và JPA Specification cho bộ lọc tìm kiếm động',
    'Chọn đúng công cụ truy vấn giữa Derived Query, JPQL, Native SQL và JPA Specification khi điều kiện lọc thay đổi liên tục.',
    55,
    'Thiết kế tầng truy vấn vừa ngắn gọn vừa dễ mở rộng cho các bộ lọc tìm kiếm đa tiêu chí và phân trang chuẩn.',
    'Tên phương thức Spring Data dài cả trăm ký tự khi thêm nhiều bộ lọc tùy chọn, hoặc ghép chuỗi SQL thủ công gây nguy cơ SQL Injection.',
    '## 1. Mục tiêu

Chúng ta muốn trang tìm kiếm khóa học cho phép học viên lọc theo **bất kỳ sự kết hợp tùy chọn nào**: chỉ theo cấp độ, chỉ theo từ khóa, theo khoảng thời lượng, theo giảng viên, hoặc bỏ trống tất cả kèm sắp xếp và phân trang.

## 2. Chướng ngại đầu tiên

Nếu chỉ dựa vào Derived Query Methods của Spring Data, mỗi tổ hợp điều kiện lại đẻ ra một tên phương thức dài dòng:

```java
List<Course> findByPublishedTrueAndLevelAndDurationHoursGreaterThanEqualAndTitleContainingIgnoreCase(
        CourseLevel level,
        Integer minHours,
        String keyword
);
```

Với 4 bộ lọc tùy chọn, bạn phải viết hàng chục nhánh `if/else` để chọn đúng hàm hoặc nối chuỗi JPQL bằng dấu `+` rất dễ lỗi cú pháp và mở cửa cho lỗ hổng **SQL Injection** nếu không gắn tham số đúng cách.

## 3. Tại sao điều đó xảy ra?

Derived Query Methods được thiết kế cho **truy vấn tĩnh có 1–3 điều kiện cố định**. Khi điều kiện có tính tùy chọn (lúc có lúc không), cấu trúc câu lệnh SQL `WHERE` cần thay đổi linh hoạt tại thời điểm chạy (runtime).

## 4. Tìm ra giải pháp

Chọn đúng công cụ cho đúng độ phức tạp:

- **Derived Query Methods**: truy vấn đơn giản cố định (`findBySlugAndPublishedTrue`).
- **JPQL (`@Query`)**: truy vấn rõ ràng có JOIN FETCH, DTO projection (`SELECT new ...`), hoặc logic điều kiện phức tạp vừa phải.
- **JPA Specification (`JpaSpecificationExecutor`)**: ghép các mảnh điều kiện `Predicate` động một cách an toàn kiểu (type-safe), tái sử dụng được, và **luôn dùng bind parameter** nên miễn nhiễm SQL Injection.
- **Native SQL**: chỉ dùng khi cần tính năng riêng của PostgreSQL (như Full-Text Search, JSONB operator, Window Functions `ROW_NUMBER()`).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng việc lắp ghép câu `WHERE` như **các khối Lego**. Derived Query giống một mô hình **đúc sẵn nguyên khối** — rất nhanh khi lấy ra dùng, nhưng không thể tháo bớt một bánh xe. `JPA Specification` giống **từng viên Lego điều kiện nhỏ** (`hasLevel`, `hasKeyword`, `minDuration`): người dùng chọn tiêu chí nào thì bạn gắn đúng viên đó lại bằng `Specification.where(...)` và `and(...)`.

*Giới hạn của phép ví von*: Dù Lego Specification rất linh hoạt cho bộ lọc CRUD động, nếu câu truy vấn có 7 phép JOIN phức tạp, CTE và hàm thống kê đặc thù của PostgreSQL, viết bằng Criteria/Specification sẽ rất khó đọc — lúc đó Native SQL (hoặc jOOQ) sáng tỏ hơn nhiều.

**Before**: Phương thức `findByPublishedTrueAndLevelAndDurationHoursGreaterThanEqualAndTitleContainingIgnoreCase` khó đọc, cứng nhắc và không xử lý nổi tham số `null` tùy chọn.

**After** (dùng `Specification<Course>` ghép điều kiện động rõ ràng):

```java
public final class CourseSpecifications {
    private CourseSpecifications() {
    }

    public static Specification<Course> isPublished() {
        return (root, query, cb) -> cb.isTrue(root.get("published"));
    }

    public static Specification<Course> hasLevel(CourseLevel level) {
        return (root, query, cb) -> cb.equal(root.get("level"), level);
    }

    public static Specification<Course> keywordContains(String keyword) {
        String pattern = "%" + keyword.trim().toLowerCase() + "%";
        return (root, query, cb) -> cb.or(
                cb.like(cb.lower(root.get("title")), pattern),
                cb.like(cb.lower(root.get("subtitle")), pattern)
        );
    }
}
```

Tại tầng `Service`, bạn chỉ ghép thêm `Specification` khi tham số khác `null` hoặc không rỗng, rồi gọi `courseRepository.findAll(spec, pageable)`. Hibernate luôn truyền `pattern` dưới dạng JDBC parameter `?`, bảo đảm an toàn trước SQL Injection.

## 6. Chướng ngại tiếp theo

Đọc và lọc dữ liệu giờ đã gọn và an toàn. Nhưng điều gì xảy ra khi **hai học viên cùng tranh suất cuối cùng của một lớp workshop** và cùng gọi API đăng ký tại đúng một mili-giây?

## 7. Tiến hóa giải pháp

Khi tạo nhiều truy vấn tìm kiếm `LIKE ''%keyword%''` hoặc lọc `WHERE published = true AND level = ?`, hãy luôn kiểm tra kế hoạch thực thi thực tế bằng `EXPLAIN ANALYZE` trên PostgreSQL để đặt **database index** đúng cột và đúng thứ tự. Lưu ý thêm rằng trong thực tế doanh nghiệp, `LOWER(title) LIKE ''%...%''` không tận dụng được B-Tree index thường — với tìm kiếm tiếng Việt quy mô lớn, hãy cân nhắc `pg_trgm` GIN index hoặc công cụ tìm kiếm chuyên dụng.

## 8. Bức tranh toàn cảnh

Từ giờ bạn biết chính xác khi nào dùng Derived Query, JPQL, JPA Specification hay Native SQL mà không phải gồng ép một công cụ duy nhất cho mọi bài toán. Bài học kế tiếp đưa chúng ta đến vấn đề tinh tế nhất của backend: **quản lý Transaction và tranh chấp dữ liệu đồng thời (Concurrency)**.',
    'Derived Query cho truy vấn ngắn cố định; JPQL cho JOIN FETCH và DTO projection.|JPA Specification ghép điều kiện lọc động an toàn kiểu và tự động dùng bind parameter.|Native SQL phù hợp cho tính năng đặc thù PostgreSQL như Window Functions hoặc pg_trgm.|Luôn kiểm tra truy vấn thật bằng EXPLAIN ANALYZE và đánh index phù hợp.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'),
    'quan-ly-transaction-va-concurrency',
    4,
    'Quản lý Transaction, Proxy và xử lý tranh chấp đồng thời (Optimistic Locking)',
    'Hiểu cách @Transactional hoạt động qua Spring Proxy, các cái bẫy tự gọi nội bộ (self-invocation) và chặn race condition bằng @Version.',
    60,
    'Nắm cơ chế ACID, Proxy của @Transactional và kỹ thuật chống mất cập nhật (lost update) khi nhiều người ghi cùng một bản ghi.',
    'Hai request đồng thời cùng đọc còn 1 ghế trống rồi cả hai cùng trừ ghế và xác nhận thành công, khiến lớp học bị bán quá số lượng (overbooking).',
    '## 1. Mục tiêu

Chúng ta muốn thao tác ghi dữ liệu nhiều bước (ví dụ: trừ số ghế trống của lớp học, tạo bản ghi đăng ký, ghi log giao dịch) phải **nguyên tử** (hoặc thành công toàn bộ, hoặc hoàn tác toàn bộ) và **không bị sai số** ngay cả khi 20 người bấm đăng ký trong cùng một tích tắc.

## 2. Chướng ngại đầu tiên

Hai tình huống rất hay xảy ra ngoài thực tế:

1. **Tự gọi nội bộ (self-invocation)**: Trong `EnrollmentService`, hàm không gắn `@Transactional` gọi `this.saveAtomic(...)` có gắn `@Transactional`. Khi `saveAtomic` ném ngoại lệ giữa chừng, dữ liệu trước đó **vẫn bị commit**!
2. **Mất cập nhật (Lost Update)**: Lớp workshop còn đúng `1` chỗ trống. Yêu cầu A đọc `remainingSeats = 1`. Trước khi A kịp ghi `0`, yêu cầu B cũng đọc `remainingSeats = 1`. Cả hai đều tưởng còn ghế và ghi `0`, tạo ra 2 đơn đăng ký hợp lệ cho 1 chỗ duy nhất!

## 3. Tại sao điều đó xảy ra?

Thứ nhất, Spring hiện thực `@Transactional` bằng **Proxy** bọc bên ngoài Bean. Khi lớp khác gọi vào `enrollmentService.saveAtomic()`, lời gọi đi qua proxy để mở và commit/rollback transaction. Nhưng khi lớp đó tự gọi `this.saveAtomic()`, lời gọi đi thẳng vào đối tượng thật (`this`), **bỏ qua lớp proxy** nên transaction không hề được mở!

Thứ hai, ở mức cô lập mặc định của PostgreSQL (`READ COMMITTED`), hai transaction song song đều được phép đọc cùng một hàng dữ liệu chưa bị sửa rồi ghi đè kết quả của nhau mà không biết bản ghi đã đổi giữa chừng.

## 4. Tìm ra giải pháp

- Giữ ranh giới `@Transactional` rõ ràng ở **phương thức `public` của tầng Service** (tránh gọi qua `this`, và dùng `@Transactional(readOnly = true)` cho các hàm chỉ đọc để tối ưu dirty checking và định tuyến read-replica).
- **Không đặt lời gọi mạng chậm** (gửi email, gọi HTTP `RestClient`) bên trong `@Transactional` vì sẽ giam connection pool.
- Chống **Lost Update** bằng **`@Version` (Optimistic Locking)** của JPA: mỗi bản ghi mang một số phiên bản tăng dần; ai ghi sau với số version cũ sẽ bị từ chối bằng `OptimisticLockException` thay vì âm thầm ghi đè.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng **`@Version` như số thứ tự trên tờ hợp đồng**. Hai nhân viên cùng mở bản hợp đồng **v1** để sửa. Nhân viên A lưu trước: hệ thống kiểm tra *"vẫn là v1 đúng không?"* → lưu thành công và nâng lên **v2**. Một giây sau, nhân viên B bấm lưu dựa trên bản **v1** đã cũ → hệ thống từ chối ngay (*"Đã có người cập nhật lên v2, vui lòng tải lại"*). Không ai bị mất công việc âm thầm.

*Giới hạn của phép ví von*: Optimistic Locking rất tuyệt khi tranh chấp **ít xảy ra** (học viên sửa ghi chú, cập nhật hồ sơ). Nhưng nếu 1.000 người cùng mua đúng 1 vé concert trong 1 giây, đa số sẽ văng lỗi xung đột phải thử lại liên tục — lúc đó **Pessimistic Locking** (`SELECT ... FOR UPDATE`) hoặc cập nhật nguyên tử bằng SQL (`UPDATE ... SET remaining_seats = remaining_seats - 1 WHERE remaining_seats > 0`) sẽ hiệu quả hơn.

**Before**: Hai transaction song song cùng đọc và ghi đè `remainingSeats` không kiểm soát phiên bản.

**After** (bổ sung `@Version` cho Entity và giữ `@Transactional` gọn, không ôm lời gọi mạng):

```java
@Entity
@Table(name = "workshop_sessions")
public class WorkshopSession {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private int remainingSeats;

    @Version
    private Long version;

    public void reserveOneSeat() {
        if (remainingSeats <= 0) {
            throw new IllegalStateException("Da het cho trong");
        }
        this.remainingSeats -= 1;
    }
}
```

Khi Hibernate flush thay đổi, nó tự sinh câu SQL có điều kiện phiên bản:

```sql
UPDATE workshop_sessions
SET remaining_seats = ?, version = ?
WHERE id = ? AND version = ?
```

Nếu giao dịch kia đã đổi `version` trước đó, câu UPDATE ảnh hưởng `0` dòng và Hibernate ném `ObjectOptimisticLockingFailureException` để tầng Service rollback toàn bộ thay đổi một cách an toàn.

## 6. Chướng ngại tiếp theo

Mã Java và transaction của bạn đã cực kỳ chuẩn mực. Nhưng mỗi khi nhóm lập trình viên phát triển tính năng mới (thêm cột, đổi ràng buộc, tạo bảng `lesson_progress`), làm sao đồng bộ **schema database** an toàn trên máy từng dev, môi trường test và máy chủ production mà không chạy tay file SQL rời rạc hay bật `ddl-auto: update` đầy rủi ro?

## 7. Tiến hóa giải pháp

Trong Spring, mặc định `@Transactional` chỉ tự rollback với **Unchecked Exception** (`RuntimeException` và `Error`), không tự rollback với Checked Exception trừ khi khai báo `rollbackFor = Exception.class`. Đồng thời, giữ thời gian giữ transaction thật ngắn: xác thực và gọi API thanh toán/email **trước hoặc sau** khối transaction (hoặc qua mô hình Outbox / event bất đồng bộ sẽ học ở Mô-đun 6).

## 8. Bức tranh toàn cảnh

Bằng cách hiểu rõ Spring Proxy, biên giới `@Transactional` và Optimistic Locking (`@Version`), bạn đã bảo vệ được tính toàn vẹn dữ liệu dưới tải đồng thời. Mảnh ghép cuối cùng của Mô-đun 3 sẽ giải quyết bài toán **quản lý phiên bản cấu trúc cơ sở dữ liệu với Flyway và cập nhật pháp lý quan trọng về Liquibase 5.0**.',
    '@Transactional hoạt động qua Spring Proxy: tự gọi nội bộ (this.method) sẽ bỏ qua transaction.|Mặc định chỉ rollback cho RuntimeException; gắn readOnly = true cho truy vấn chỉ đọc.|Dùng @Version (Optimistic Locking) hoặc câu UPDATE có điều kiện nguyên tử để chống Lost Update.|Không giữ lời gọi mạng chậm (HTTP, SMTP) bên trong phạm vi @Transactional.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'),
    'database-migration-flyway-va-liquibase',
    5,
    'Quản lý phiên bản schema với Flyway (và lưu ý pháp lý Liquibase 5.0)',
    'Thay thế ddl-auto: update bằng migration SQL đánh số với Flyway, đồng thời nắm rõ thay đổi giấy phép FSL của Liquibase 5.0 và starter Boot 4.2.',
    50,
    'Thiết lập quy trình thay đổi schema database an toàn, lặp lại được và hiểu lý do chọn Flyway làm mặc định năm 2026.',
    'Bật hibernate.ddl-auto=update trên production làm mất kiểm soát index/ràng buộc, gây lệch schema giữa các môi trường và không có lịch sử thay đổi.',
    '## 1. Mục tiêu

Chúng ta muốn mỗi thay đổi cấu trúc cơ sở dữ liệu (tạo bảng, thêm cột, tạo index, seed dữ liệu) đều được lưu phiên bản trong Git, tự động chạy theo đúng thứ tự trên mọi môi trường (local, CI, staging, production) và bảo đảm không ai có thể sửa trộm lịch sử đã áp dụng.

## 2. Chướng ngại đầu tiên

Nhiều dự án học tập bật `spring.jpa.hibernate.ddl-auto: update` rồi phó mặc cho Hibernate tự tạo bảng. Hậu quả trên dự án thực tế:

- Hibernate không tự xóa cột cũ, không xử lý chuyển đổi dữ liệu (backfill) khi thêm cột `NOT NULL`.
- Không tạo đầy đủ các `CHECK constraint` hoặc index tối ưu.
- Hai lập trình viên sửa lệch Entity dẫn tới schema trên staging khác schema trên production mà không biết tệp nào chạy trước.

## 3. Tại sao điều đó xảy ra?

Hibernate được tạo ra để ánh xạ đối tượng và truy vấn, **không** phải công cụ quản lý vòng đời tiến hóa schema. Thiếu một sổ cái lịch sử (migration history table) ghi lại phiên bản và mã băm (checksum) của từng bước thay đổi khiến hệ thống không thể kiểm chứng tính nhất quán.

## 4. Tìm ra giải pháp

Chúng ta khóa `spring.jpa.hibernate.ddl-auto: validate` (Hibernate **chỉ kiểm tra** Entity có khớp bảng thật không, tuyệt đối không tự sửa) và giao toàn bộ việc thay đổi schema cho công cụ **Database Migration**:

- **Flyway Community** *(lựa chọn mặc định khuyến nghị 2026)*: viết SQL thuần theo quy ước `V1__mo_ta.sql`, `V2__mo_ta.sql`, lưu lịch sử vào bảng `flyway_schema_history` kèm checksum, **giấy phép lõi vẫn là Apache 2.0**.
- **Lưu ý quan trọng 2025–2026 về Liquibase**: Kể từ **Liquibase Community 5.0.0** (30/09/2025), Liquibase chuyển từ Apache 2.0 sang **Functional Source License (FSL-1.1-ALv2)** — cấm sử dụng thương mại cạnh tranh trực tiếp và mỗi bản chỉ chuyển về Apache 2.0 sau 2 năm (bản 4.33.0 là bản Apache 2.0 cuối cùng). Ngoài ra, trên **Spring Boot 4.2**, nếu dùng Liquibase bạn **bắt buộc** khai báo `spring-boot-starter-liquibase` chứ không chỉ `liquibase-core`.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem **Flyway như cuốn sổ nhật ký kế toán đánh số trang**. Bạn không bao giờ được xé hay tẩy xóa trang số 1 đã chốt sổ (`V1__create_courses_table.sql`). Muốn thêm cột mới hoặc sửa lỗi, bạn phải **ghi một trang bổ sung mới** (ví dụ `V3__create_learning_schema.sql`). Flyway giữ mã băm checksum của từng trang; nếu ai đó lén sửa trang `V1` sau khi đã chạy trên server, Flyway từ chối khởi động ngay để bảo vệ tính nhất quán.

*Giới hạn của phép ví von*: Dù Flyway ngăn sửa tệp cũ, nó không tự biết liệu một câu lệnh `ALTER TABLE` trên bảng 50 triệu dòng có khóa cứng toàn bảng làm downtime hay không. Trên hệ thống lớn, lập trình viên vẫn phải áp dụng mô hình **expand-and-contract** (thêm cột nullable trước → đồng bộ dữ liệu → chuyển code → mới dọn cột cũ).

**Before**: `ddl-auto: update` trong `application.yml`.

**After**: `ddl-auto: validate` kèm Flyway starter chuẩn Spring Boot 4.2 và tệp migration SQL tường minh:

```yaml
spring:
  jpa:
    hibernate:
      ddl-auto: validate
    open-in-view: false
  flyway:
    enabled: true
    locations: classpath:db/migration
```

```sql
CREATE TABLE lesson_bookmarks (
    id BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    learner_key VARCHAR(100) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

Mỗi khi ứng dụng khởi động, Flyway chạy trước Hibernate `EntityManagerFactory`: nó đọc `flyway_schema_history`, thực thi các tệp `V*__*.sql` mới theo đúng thứ tự số, rồi mới tới lượt Hibernate xác thực Entity khớp 100% với bảng thực tế.

## 6. Chướng ngại tiếp theo

Sau 3 mô-đun, hệ thống LMS của chúng ta đã có lõi vững, REST API chuẩn mực và cơ sở dữ liệu tối ưu, có lịch sử phiên bản rõ ràng. Nhưng hiện tại **bất kỳ ai trên Internet cũng có thể gọi thẳng mọi API ghi dữ liệu hay xem tiến độ của người khác!**

## 7. Tiến hóa giải pháp

Khi chạy dự án trong môi trường doanh nghiệp với nhiều replica server khởi động cùng lúc, Flyway tự dùng khóa database (advisory lock trên PostgreSQL) để bảo đảm chỉ **một** instance chạy migration tại một thời điểm. Nếu dự án vẫn bắt buộc chọn Liquibase vì ưu thế changelog YAML/XML và cơ chế rollback tường minh, hãy kiểm tra kỹ chính sách giấy phép FSL-1.1-ALv2 với bộ phận pháp chế và khai báo đúng `spring-boot-starter-liquibase` trên Boot 4.2.

## 8. Bức tranh toàn cảnh

Khép lại **Mô-đun 3**, bạn đã giải mã trọn vẹn tầng dữ liệu hiện đại: `Persistence Context` và dirty checking, diệt lỗi N+1, truy vấn động bằng `JPA Specification`, bảo vệ đồng thời bằng `@Transactional`/`@Version` và quản trị schema an toàn với Flyway. Giờ đã đến lúc dựng bức tường phòng thủ thực thụ ở **Mô-đun 4: Bảo mật với Spring Security 7**.',
    'Khóa hibernate.ddl-auto ở validate; dùng Flyway thay vì update trên mọi môi trường.|Không bao giờ sửa file migration V* đã chạy vì Flyway kiểm tra checksum trong flyway_schema_history.|Flyway Community giữ lõi Apache 2.0; Liquibase 5.0+ đổi sang giấy phép FSL-1.1-ALv2.|Trên Spring Boot 4.2 luôn dùng starter chuyên biệt cho Flyway hoặc Liquibase.',
    TRUE
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer) VALUES
(
    (SELECT id FROM lessons WHERE slug = 'spring-data-jpa-4-va-persistence-context'),
    1,
    'PREDICTION',
    'Trong một phương thức gắn @Transactional, bạn tìm Entity Course bằng findById(), gọi course.setTitle("Moi") rồi kết thúc hàm mà KHÔNG gọi repository.save(course). Tiêu đề trong PostgreSQL có thay đổi không?',
    'Nhớ lại cơ chế snapshot và dirty checking của Persistence Context.',
    'Có thay đổi! Entity tải từ findById() đang ở trạng thái managed trong Persistence Context. Khi transaction kết thúc và flush, Hibernate so sánh với bản chụp gốc, phát hiện title đổi và tự phát câu lệnh UPDATE.'
),
(
    (SELECT id FROM lessons WHERE slug = 'spring-data-jpa-4-va-persistence-context'),
    2,
    'REFLECTION',
    'Vì sao tài liệu chuẩn production khuyến nghị đặt spring.jpa.open-in-view: false thay vì để mặc định true?',
    'Nghĩ xem kết nối database bị giữ mở trong lúc nào khi Controller đang serialize JSON hoặc gọi I/O.',
    'Khi bật open-in-view: true, EntityManager và kết nối DB có thể bị giữ mở suốt quá trình render/serialize JSON ở tầng web, dễ làm cạn connection pool dưới tải cao và vô tình che giấu lỗi N+1 phát sinh lúc trả JSON.'
),
(
    (SELECT id FROM lessons WHERE slug = 'quan-he-entity-va-phong-chong-n-plus-1'),
    1,
    'DEBUGGING',
    'Một API lấy 50 khóa học kèm danh sách bài học bỗng phát sinh 51 câu SQL SELECT. Đổi @OneToMany từ LAZY sang EAGER liệu có giải quyết triệt để vấn đề với courseRepository.findAll() không?',
    'Nhớ lại cách JPQL SELECT c FROM Course c xử lý fetch type.',
    'Không! Với findAll() (JPQL), EAGER vẫn thường kích hoạt thêm 50 câu SELECT phụ để nạp từng collection và còn làm nặng mọi truy vấn khác không cần bài học. Phải giữ LAZY và dùng JOIN FETCH, @EntityGraph hoặc DTO Projection.'
),
(
    (SELECT id FROM lessons WHERE slug = 'quan-he-entity-va-phong-chong-n-plus-1'),
    2,
    'REFLECTION',
    'Rủi ro nghiêm trọng nào xảy ra khi kết hợp trực tiếp LEFT JOIN FETCH c.lessons với phân trang Pageable trên quan hệ @OneToMany?',
    'Tự hỏi khi một khóa học nhân ra thành 5 dòng do JOIN, LIMIT 10 ở SQL có còn nghĩa là 10 khóa học không?',
    'SQL không thể cắt đúng 10 khóa học bằng LIMIT 10 khi các dòng bị nhân lên bởi JOIN. Hibernate sẽ cảnh báo HHH90003004, kéo toàn bộ kết quả vào RAM rồi mới cắt trang, gây tốn bộ nhớ và chậm khi bảng lớn.'
),
(
    (SELECT id FROM lessons WHERE slug = 'query-methods-jpql-va-jpa-specification'),
    1,
    'REFLECTION',
    'Vì sao không nên ghép trực tiếp chuỗi keyword của người dùng vào câu lệnh JPQL/SQL bằng dấu cộng (+)?',
    'Nghĩ đến chuyện người dùng nhập ký tự nháy đơn hoặc một đoạn điều kiện SQL độc hại.',
    'Ghép chuỗi trực tiếp mở ra lỗ hổng SQL/JPQL Injection và làm mất lợi thế query plan caching của database. Luôn truyền giá trị qua named parameter (:keyword) hoặc CriteriaBuilder trong JPA Specification.'
),
(
    (SELECT id FROM lessons WHERE slug = 'query-methods-jpql-va-jpa-specification'),
    2,
    'PREDICTION',
    'Khi nào bạn nên chọn Native SQL thay vì cố viết bằng JPA Specification?',
    'Nghĩ tới các tính năng đặc thù chỉ PostgreSQL có.',
    'Khi truy vấn phụ thuộc tính năng riêng của database (như Window Functions, CTE đệ quy phức tạp, JSONB operators, Full-Text Search pg_trgm) mà Criteria API khiến mã khó đọc hoặc không biểu diễn được.'
),
(
    (SELECT id FROM lessons WHERE slug = 'quan-ly-transaction-va-concurrency'),
    1,
    'DEBUGGING',
    'Trong ClassA, phương thức public nonTxMethod() không có @Transactional gọi trực tiếp this.txMethod() có gắn @Transactional. Khi txMethod() ném RuntimeException ở cuối hàm, dữ liệu ghi trước đó có rollback không?',
    'Nhớ lại Spring Proxy nằm ở đâu khi một đối tượng gọi chính mình bằng this.',
    'Không rollback! Lời gọi this.txMethod() bỏ qua lớp Spring Proxy bao bên ngoài nên không có transaction nào được bắt đầu. Cần tách txMethod() sang Bean khác hoặc gắn @Transactional ngay tại phương thức được gọi từ bên ngoài.'
),
(
    (SELECT id FROM lessons WHERE slug = 'quan-ly-transaction-va-concurrency'),
    2,
    'PREDICTION',
    'Hai yêu cầu cùng đọc một bản ghi có @Version = 3. Yêu cầu A cập nhật trước thành công (version lên 4). Khi yêu cầu B cố cập nhật bản ghi với version = 3 của mình, chuyện gì xảy ra?',
    'Xem câu UPDATE ... WHERE id = ? AND version = 3 tác động bao nhiêu dòng.',
    'Câu UPDATE ảnh hưởng 0 dòng. Hibernate phát hiện xung đột và ném ObjectOptimisticLockingFailureException (rollback giao dịch B), ngăn B âm thầm ghi đè mất thay đổi của A.'
),
(
    (SELECT id FROM lessons WHERE slug = 'database-migration-flyway-va-liquibase'),
    1,
    'DEBUGGING',
    'Một đồng nghiệp lỡ sửa thêm một cột ngay trong tệp V1__create_courses_table.sql đã chạy trên máy chủ test. Lần khởi động tiếp theo Flyway sẽ làm gì?',
    'Nhớ lại vai trò của mã băm checksum trong bảng flyway_schema_history.',
    'Flyway phát hiện checksum tệp V1 trên đĩa không khớp với checksum lưu trong flyway_schema_history và sẽ báo lỗi validation, dừng khởi động ứng dụng. Cách đúng là khôi phục V1 như cũ và tạo file migration mới (ví dụ V11__add_column.sql).'
),
(
    (SELECT id FROM lessons WHERE slug = 'database-migration-flyway-va-liquibase'),
    2,
    'REFLECTION',
    'Vì sao tài liệu chuẩn 2026 khuyến nghị Flyway làm mặc định thay vì Liquibase 5.0+ cho đa số dự án doanh nghiệp?',
    'Xem xét cả yếu tố giấy phép nguồn mở lẫn trải nghiệm dùng với SQL thuần.',
    'Flyway Community giữ lõi thực thi Apache 2.0 gọn nhẹ và quản lý SQL thuần dễ kiểm soát. Trong khi Liquibase 5.0+ (từ 30/09/2025) đổi sang giấy phép FSL-1.1-ALv2 (source-available, cấm cạnh tranh thương mại trực tiếp), tạo rào cản pháp lý cho một số dự án và tổ chức.'
);
