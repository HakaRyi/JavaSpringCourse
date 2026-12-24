UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/AuthService.java` và nhìn hàm `refresh(...)` cũng như `logout(...)`. Bạn sẽ thấy dự án gọi **`existing.revoke();`** nhưng **không hề gọi `refreshTokenRepository.save(existing)`** — vậy mà cột `revoked` trong PostgreSQL vẫn tự động chuyển sang `TRUE`! Bài học này giải mã cơ chế **Persistence Context** và **Dirty Checking** đứng sau hiện tượng đó.

> **Ví dụ đời thường**: Persistence Context giống như **tờ giấy nháp của kế toán trong 1 phiên giao dịch** — sửa bao nhiêu dòng cũng ghi trên giấy nháp, đến lúc đóng sổ (`commit`) kế toán mới đối chiếu bản nháp với sổ cái và ghi 1 lượt xuống database. *Ranh giới ẩn dụ*: kế toán có thể xóa sửa tùy ý, còn Hibernate tự động chụp snapshot lúc đọc Entity để so sánh khi `flush`.

## 2. Chướng ngại đầu tiên
Một bạn mới đọc `AuthService.logout(...)` sẽ nghi ngờ code bị bug vì thiếu `save(...)`:

```java
@Transactional
public void logout(String rawRefreshToken) {
    if (rawRefreshToken == null || rawRefreshToken.isBlank()) {
        return;
    }
    String hash = jwtService.hashRefreshToken(rawRefreshToken);
    refreshTokenRepository.findByTokenHashWithUser(hash).ifPresent(RefreshToken::revoke);
}
```

Nhưng khi kiểm thử, gọi lại `POST /api/v1/auth/refresh` bằng cookie cũ ngay lập tức bị trả `401` — chứng tỏ database **đã thực sự lưu `revoked = true`**!

## 3. Tại sao điều đó xảy ra?
Vì method có `@Transactional`, entity `RefreshToken` lấy ra từ `refreshTokenRepository` nằm ở trạng thái **Managed** bên trong **Persistence Context** (first-level cache). Khi `existing.revoke()` đổi field `this.revoked` từ `false` sang `true`, Hibernate giữ bản snapshot ban đầu. Lúc transaction sắp commit, cơ chế **Dirty Checking** phát hiện sự khác biệt và tự động sinh câu lệnh:

```sql
UPDATE refresh_tokens SET revoked = true WHERE id = ?
```

## 4. Tìm ra giải pháp
Đặt quy tắc cập nhật trạng thái ngay trên domain entity (thay vì setter trần trụi) và để `@Transactional` quản lý chu kỳ flush — đúng cách `RefreshToken.java` và `LessonProgress.java` trong `SpringCourseBE` đang làm.

File `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/model/LessonProgress.java`:
```java
public void update(boolean completed, String personalNotes) {
    Instant now = Instant.now();
    this.completed = completed;
    this.personalNotes = personalNotes;
    if (completed) {
        if (this.completedAt == null) {
            this.completedAt = now;
        }
    } else {
        this.completedAt = null;
    }
    this.updatedAt = now;
}
```

Còn ở `LessonService.updateProgress(...)`, trường hợp tạo mới (`new LessonProgress(lesson, key)`) thì entity đang ở trạng thái **Transient** nên vẫn cần `progressRepository.save(progress)` để chuyển sang **Managed** và `INSERT` vào DB.

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Trạng thái Entity | Trong `SpringCourseBE` | Hành vi khi commit `@Transactional` |
| --- | --- | --- |
| Transient | `new LessonProgress(lesson, key)` chưa gọi `save` | Chưa có trong DB, không tự `INSERT` |
| Managed | `findByTokenHashWithUser(hash)` trong `AuthService` | Mọi thay đổi tự động dirty-check & `UPDATE` |
| Detached | Trả ra ngoài transaction (khi `open-in-view: false`) | Sửa setter không tác động tới DB |
| Removed | Đã gọi `repository.delete(entity)` | Tự động phát câu lệnh `DELETE` khi flush |

## 6. Chướng ngại tiếp theo
Nếu một tác vụ đọc hàng nghìn bản ghi chỉ để hiển thị thống kê (như `CourseService.getPublishedCourses`), Hibernate vẫn tốn CPU/RAM chụp snapshot cho mọi entity để chuẩn bị dirty checking dù ta không hề sửa gì.

## 7. Tiến hóa giải pháp
Đó là lý do `CourseService.java` và `LessonService.java` trong dự án đều gắn **`@Transactional(readOnly = true)`** ở cấp class! Spring báo cho Hibernate biết đây là giao dịch chỉ đọc, bỏ qua snapshot dirty checking và tối ưu bộ nhớ đáng kể trên Spring Data JPA 4.

## 8. Bức tranh toàn cảnh
Hiểu đúng Persistence Context giúp bạn tránh hai sai lầm kinh điển: gọi `save()` thừa thãi trên entity đang managed, và tưởng rằng đổi setter ngoài transaction sẽ cập nhật được database. Bài tiếp theo xử lý sát thủ hiệu năng số 1 của ORM: **lỗi N+1** ngay trên `LessonProgressRepository`.'
WHERE slug = 'spring-data-jpa-4-va-persistence-context';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/model/Lesson.java` và `lesson/repository/LessonProgressRepository.java`. Quan hệ giữa `LessonProgress` → `Lesson` → `Course` đều đặt `FetchType.LAZY`. Khi tính tiến độ 30 bài học cho một học viên ở `CourseService` hoặc `LessonService`, nếu không viết `JOIN FETCH`, Hibernate sẽ bắn ra **1 + N + M câu SQL riêng lẻ**.

> **Ví dụ đời thường**: Giống như đi siêu thị mua 30 món nhưng **mỗi món lại chạy về nhà 1 lần** thay vì bỏ tất cả vào chung 1 xe đẩy (1 câu `JOIN FETCH`). *Ranh giới ẩn dụ*: xe đẩy siêu thị có giới hạn chỗ chứa, còn `JOIN FETCH` cũng nên dùng cẩn thận khi join collection phân trang.

## 2. Chướng ngại đầu tiên
Giả sử trong `LessonProgressRepository`, bạn chỉ viết derived query thông thường:

```java
List<LessonProgress> findAllByLearnerKey(String learnerKey);
```

Rồi trong `CourseService.java` bạn lặp qua từng `LessonProgress` và gọi:

```java
Long courseId = lp.getLesson().getCourse().getId();
```

Vì `@ManyToOne(fetch = FetchType.LAZY)` chưa tải `lesson` và `course`, cứ mỗi dòng tiến độ, Hibernate lại bắn thêm 1 câu `SELECT` lấy `lesson` và 1 câu `SELECT` lấy `course`. Nếu học viên học xong 30 bài, hệ thống phát tới **61 câu SQL** cho một lần mở trang chủ!

## 3. Tại sao điều đó xảy ra?
Lazy loading là lựa chọn đúng để không kéo cả cây dữ liệu khi không cần. Nhưng nếu truy vấn ban đầu không báo trước là ta cần kèm `lesson` và `course`, Hibernate buộc phải nạp lười từng proxy một khi code chạm tới getter bên trong vòng lặp. (Nếu tắt `open-in-view: false` như trong `SpringCourseBE` mà truy cập ngoài transaction, nó thậm chí ném ngay `LazyInitializationException`!)

## 4. Tìm ra giải pháp
Xem trực tiếp cách `SpringCourseBE` diệt tận gốc lỗi N+1 bằng **`JOIN FETCH`** trong cả hai repository của dự án.

File `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/repository/LessonProgressRepository.java`:
```java
public interface LessonProgressRepository extends JpaRepository<LessonProgress, Long> {

    Optional<LessonProgress> findByLessonIdAndLearnerKey(Long lessonId, String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l JOIN FETCH l.course WHERE lp.learnerKey = :learnerKey")
    List<LessonProgress> findAllByLearnerKeyWithLesson(@Param("learnerKey") String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l WHERE lp.learnerKey = :learnerKey AND l.id IN :lessonIds")
    List<LessonProgress> findByLearnerKeyAndLessonIds(
            @Param("learnerKey") String learnerKey,
            @Param("lessonIds") Collection<Long> lessonIds
    );
}
```

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/repository/RefreshTokenRepository.java`:
```java
public interface RefreshTokenRepository extends JpaRepository<RefreshToken, Long> {

    @Query("SELECT rt FROM RefreshToken rt JOIN FETCH rt.user WHERE rt.tokenHash = :tokenHash")
    Optional<RefreshToken> findByTokenHashWithUser(@Param("tokenHash") String tokenHash);
}
```

Chỉ **đúng 1 câu SQL `INNER JOIN`** duy nhất đã lấy trọn `LessonProgress` + `Lesson` + `Course` (hoặc `RefreshToken` + `User`).

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | `findAllByLearnerKey` (Lazy trần) | `JOIN FETCH` trong `LessonProgressRepository` |
| --- | --- | --- |
| Số câu SQL cho 30 bài | 1 + 30 + 6 = ~37–61 query | **Đúng 1 query duy nhất** |
| Hoạt động với `open-in-view: false` | Dễ lỗi `LazyInitializationException` | An toàn 100% khi map sang DTO |
| Kiểm soát độ dài dữ liệu | Không kiểm soát được | Chỉ nạp đúng bảng cần thiết cho màn hình |

## 6. Chướng ngại tiếp theo
Đừng bao giờ đổi `@ManyToOne` sang `FetchType.EAGER` toàn cục để “chữa cháy” — vì khi đó mọi truy vấn không cần `Course` vẫn bị ép join nặng nề. Ngoài ra, nếu `JOIN FETCH` trên `@OneToMany` kèm `Pageable`, Hibernate sẽ phải tải hết vào RAM để phân trang.

## 7. Tiến hóa giải pháp
Nguyên tắc chuẩn trong `SpringCourseBE` và Spring Data JPA 4:
1. Giữ **mọi quan hệ `@ManyToOne`/`@OneToMany` là `LAZY`**.
2. Dùng **`JOIN FETCH`** (hoặc `@EntityGraph`) **đúng tại từng query** thật sự cần dữ liệu liên kết — như `LessonRepository.findBySlugWithCourse` và `RefreshTokenRepository.findByTokenHashWithUser`.
3. Với bài toán đọc không cần sửa dữ liệu, có thể chiếu thẳng sang Java `record` (DTO projection).

## 8. Bức tranh toàn cảnh
Mọi repository chính của dự án (`LessonRepository`, `LessonProgressRepository`, `RefreshTokenRepository`) đều đã được thiết kế chống N+1 từ gốc. Bài tiếp theo đi sâu vào Query Methods, JPQL và `JpaSpecificationExecutor` cho bộ lọc động trên `Course`.'
WHERE slug = 'quan-he-entity-va-phong-chong-n-plus-1';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `CourseRepository.java` và `LessonRepository.java` trong `SpringCourseBE`. Khi truy vấn đơn giản (lọc theo `level`), Spring Data JPA tự sinh SQL từ tên method. Khi cần `JOIN FETCH` hoặc lọc nhiều điều kiện động (từ khóa, cấp độ, số giờ tối đa, công nghệ), ta cần JPQL hoặc **JPA Specification** để giữ code sạch và an toàn kiểu.

> **Ví dụ đời thường**: Derived Query giống như **nút chọn sẵn** trên máy bán nước (“Cà phê sữa”), JPQL giống như **tự ghi yêu cầu vào phiếu pha chế**, còn `Specification` giống như **các mảnh ghép LEGO** bật/tắt linh hoạt từng bộ lọc tìm kiếm. *Ranh giới ẩn dụ*: các mảnh LEGO trong `Specification` được JPA kiểm tra kiểu mạnh chứ không ghép chuỗi SQL dễ bị SQL Injection.

## 2. Chướng ngại đầu tiên
Hiện tại ở `CourseService.java`, ta đang lọc `keyword` bằng Java stream trong bộ nhớ sau khi tải toàn bộ 6 khóa học. Với 6 khóa học thì cực nhanh — nhưng nếu nền tảng mở rộng lên **50.000 khóa học** và thêm lọc `minHours`, `maxHours`, `techStack`, `level`, việc kéo toàn bộ bảng về RAM Java sẽ làm sập ứng dụng.

## 3. Tại sao điều đó xảy ra?
Nếu bạn cố viết derived query method cho 4 tiêu chí tùy chọn, số tổ hợp sẽ bùng nổ thành 2⁴ = 16 method (`findByLevelAndTitleContainingAndDurationHoursBetween...`). Ngược lại, nối chuỗi SQL thủ công kiểu `"WHERE LOWER(title) LIKE ''%" + keyword + "%''"` mở toang cánh cửa cho **SQL Injection**.

## 4. Tìm ra giải pháp
Đầu tiên, xem cách `CourseRepository.java` dùng **Derived Query** cho các truy vấn cố định gọn nhẹ:

File `SpringCourseBE/src/main/java/com/springcourse/lms/course/repository/CourseRepository.java`:
```java
public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByPublishedTrueOrderByModuleOrderAsc();

    List<Course> findByPublishedTrueAndLevelOrderByModuleOrderAsc(CourseLevel level);

    Optional<Course> findBySlugAndPublishedTrue(String slug);
}
```

Khi mở rộng tìm kiếm nhiều điều kiện động xuống thẳng PostgreSQL, cho `CourseRepository` kế thừa thêm `JpaSpecificationExecutor<Course>` và ghép các điều kiện độc lập:

```java
public final class CourseSpecifications {

    public static Specification<Course> isPublished() {
        return (root, query, cb) -> cb.isTrue(root.get("published"));
    }

    public static Specification<Course> hasLevel(CourseLevel level) {
        return (root, query, cb) -> level == null ? cb.conjunction() : cb.equal(root.get("level"), level);
    }

    public static Specification<Course> matchesKeyword(String keyword) {
        if (keyword == null || keyword.isBlank()) {
            return (root, query, cb) -> cb.conjunction();
        }
        String pattern = "%" + keyword.trim().toLowerCase() + "%";
        return (root, query, cb) -> cb.or(
                cb.like(cb.lower(root.get("title")), pattern),
                cb.like(cb.lower(root.get("subtitle")), pattern)
        );
    }
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Công cụ truy vấn | Phù hợp nhất khi | Ví dụ trong `SpringCourseBE` |
| --- | --- | --- |
| Derived Query Method | 1–2 điều kiện cố định | `findBySlugAndPublishedTrue(slug)` |
| JPQL `@Query` | Cần `JOIN FETCH` hoặc sắp xếp chéo bảng | `findAllPublishedWithCourseOrdered()` |
| JPA `Specification` | Bộ lọc động nhiều ô tùy chọn trên UI | Mở rộng bộ lọc `CoursesPage.tsx` |

Tất cả tham số trong `cb.like(...)` và `@Param(...)` đều được bind bằng **PreparedStatement**, triệt tiêu hoàn toàn nguy cơ SQL Injection.

## 6. Chướng ngại tiếp theo
Khi bạn thêm `LIKE ''%tu-khoa%''` (dấu `%` ở cả đầu lẫn cuối), B-tree index thông thường trên cột `title` không thể tối ưu được nếu bảng có hàng trăm nghìn dòng.

## 7. Tiến hóa giải pháp
Khi dữ liệu thật tăng lớn trên PostgreSQL 16, bạn giữ `Specification` ở tầng Java để tránh SQL Injection và kết hợp **PostgreSQL `pg_trgm` GIN index** (hoặc full-text search `tsvector`) trong Flyway migration để tìm kiếm chuỗi con đạt tốc độ mili-giây.

## 8. Bức tranh toàn cảnh
Biết chọn đúng công cụ (Derived Query, JPQL `JOIN FETCH`, `Specification`) giúp `CourseRepository` và `LessonRepository` vừa ngắn gọn vừa sẵn sàng mở rộng. Bài tiếp theo đi sâu vào **Transaction và xử lý tranh chấp đồng thời** với case cực hay ngay trong `AuthService.refresh()`.'
WHERE slug = 'query-methods-jpql-va-jpa-specification';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/AuthService.java` và chú ý dòng đặc biệt này trên hàm `refresh(...)`:

```java
@Transactional(noRollbackFor = UnauthorizedException.class)
public AuthResult refresh(String rawRefreshToken)
```

Vì sao chúng ta phải viết **`noRollbackFor = UnauthorizedException.class`** thay vì `@Transactional` thông thường? Bài học này giúp bạn hiểu tận gốc cơ chế Transaction Proxy, quy tắc rollback và Optimistic Locking (`@Version`).

> **Ví dụ đời thường**: Giống như camera an ninh của ngân hàng — khi phát hiện ai đó dùng **thẻ cũ đã bị khóa** để rút tiền, bảo vệ vẫn từ chối giao dịch (`UnauthorizedException`), nhưng **cuốn băng ghi hình và lệnh khóa toàn bộ thẻ liên quan tuyệt đối không được xóa đi (không rollback)**. *Ranh giới ẩn dụ*: ngân hàng là quy trình vật lý, còn Spring Proxy quyết định `commit` hay `rollback` dựa trên kiểu exception ném ra.

## 2. Chướng ngại đầu tiên
Trong `AuthService.refresh(...)`, khi phát hiện một Refresh Token cũ đã bị thu hồi (`existing.isRevoked()`) vẫn bị gửi lên lần nữa, đó là dấu hiệu kẻ xấu đang tái sử dụng token (token reuse attack). Code thực hiện 2 việc:
1. Gọi `refreshTokenRepository.revokeAllActiveByUserId(userId)` để thu hồi toàn bộ phiên đang sống của user đó.
2. Ném `new UnauthorizedException("Refresh token đã bị thu hồi...")` để trả HTTP `401`.

Nếu chỉ dùng `@Transactional` mặc định, vì `UnauthorizedException` là `RuntimeException`, Spring sẽ **tự động rollback toàn bộ transaction** — khiến câu lệnh `UPDATE refresh_tokens SET revoked = true` vừa chạy bị **hủy sạch**!

## 3. Tại sao điều đó xảy ra?
Mặc định trong Spring Framework, `@Transactional` chỉ **rollback khi có `RuntimeException` hoặc `Error`** chưa được bắt (và không rollback với checked exception). Spring thực hiện điều này bằng một **Dynamic Proxy** bao quanh `AuthService`: khi method ném `UnauthorizedException` ra khỏi proxy, proxy gọi `rollback()` thay vì `commit()`.

## 4. Tìm ra giải pháp
Đúng như đoạn code thật tại `SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/AuthService.java`:

```java
@Transactional(noRollbackFor = UnauthorizedException.class)
public AuthResult refresh(String rawRefreshToken) {
    if (rawRefreshToken == null || rawRefreshToken.isBlank()) {
        throw new UnauthorizedException("Thiếu refresh token");
    }

    String hash = jwtService.hashRefreshToken(rawRefreshToken);
    RefreshToken existing = refreshTokenRepository.findByTokenHashWithUser(hash)
            .orElseThrow(() -> new UnauthorizedException("Refresh token không hợp lệ"));

    if (existing.isRevoked()) {
        refreshTokenRepository.revokeAllActiveByUserId(existing.getUser().getId());
        throw new UnauthorizedException("Refresh token đã bị thu hồi. Vui lòng đăng nhập lại.");
    }

    Instant now = Instant.now();
    if (existing.isExpired(now)) {
        existing.revoke();
        throw new UnauthorizedException("Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.");
    }

    existing.revoke();
    return issueTokenPair(existing.getUser());
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tình huống | `@Transactional` mặc định | `@Transactional(noRollbackFor = UnauthorizedException.class)` |
| --- | --- | --- |
| Phát hiện token reuse | Bị rollback — các token khác vẫn sống! | **Commit lệnh thu hồi toàn bộ phiên** & vẫn trả `401` |
| Token đã hết hạn | Rollback — DB vẫn ghi `revoked = false` | **Commit `revoked = true`** sạch sẽ trong DB |
| Lỗi DB / NullPointerException | Rollback toàn bộ | Vẫn rollback an toàn như bình thường |

## 6. Chướng ngại tiếp theo
Nếu học viên mở 2 tab trình duyệt cùng bài học, sửa ghi chú ở tab 1 rồi lưu đè bằng nội dung cũ ở tab 2 (Lost Update), hoặc 2 request cùng xoay vòng 1 refresh token đúng cùng 1 mili-giây thì sao?

## 7. Tiến hóa giải pháp
Bạn bảo vệ chống ghi đè âm thầm bằng **Optimistic Locking** (`@Version` trên entity `LessonProgress` hoặc `RefreshToken`):

```java
@Version
private Long version;
```

Khi Hibernate chạy `UPDATE ... WHERE id = ? AND version = ?`, nếu request kia đã tăng `version` trước đó thì số dòng cập nhật là `0` và Hibernate ném `ObjectOptimisticLockingFailureException` thay vì âm thầm làm mất dữ liệu. Lưu ý thêm một bẫy kinh điển: gọi hàm `@Transactional` từ **chính bên trong class đó (`this.otherMethod()`)** sẽ bỏ qua Spring Proxy nên annotation không có tác dụng!

## 8. Bức tranh toàn cảnh
Case `noRollbackFor` trong `AuthService.refresh()` là ví dụ sống động nhất cho thấy hiểu sâu cơ chế Transaction Proxy tạo ra khác biệt trực tiếp về bảo mật. Bài cuối Mô-đun 3 đi vào hệ thống **Flyway `V1`–`V17`** ngay trong dự án của bạn.'
WHERE slug = 'quan-ly-transaction-va-concurrency';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở thư mục `SpringCourseBE/src/main/resources/db/migration/`. Bạn sẽ thấy lịch sử tiến hóa đầy đủ của database dự án từ **`V1` đến `V17`**:
- `V1__create_courses_table.sql` (tạo bảng `courses`)
- `V3__create_learning_schema.sql` (tạo `lessons`, `lesson_checkins`, `lesson_progress`)
- `V11__create_auth_tables.sql` (tạo `users`, `refresh_tokens`)
- `V12`–`V17` (cập nhật bài học sang ví dụ thật của dự án)

Bài học này giúp bạn hiểu vì sao **`ddl-auto: validate` + Flyway** là cặp đôi bắt buộc cho production và lý do chúng ta **không bao giờ sửa file migration cũ đã chạy**.

> **Ví dụ đời thường**: Flyway giống như **sổ nhật ký thi công công trình** được đánh số `V1, V2, V3...` và đóng dấu niêm phong (checksum). Muốn thêm tầng mới, bạn ghi trang mới (`V11`), không bao giờ lấy bút xóa sửa trang cũ (`V1`). *Ranh giới ẩn dụ*: sổ giấy có thể xé bỏ, còn Flyway lưu mã băm checksum trong bảng `flyway_schema_history` và từ chối khởi động ngay nếu file cũ bị sửa dù chỉ 1 dấu cách.

## 2. Chướng ngại đầu tiên
Trong dự án `SpringCourseBE`, nếu bạn bật `spring.jpa.hibernate.ddl-auto: update` rồi đổi tên cột hoặc thêm `NOT NULL`, Hibernate không tự viết dữ liệu chuyển đổi cũ, không lưu lịch sử phiên bản và có thể làm mất dữ liệu trên production. Ngoài ra, một lỗi thực tế từng xảy ra ngay trong dự án này: nội dung bài học Markdown chứa chuỗi `@Value("${app.jwt.issuer}")` khiến Flyway tưởng nhầm đó là placeholder của chính nó và báo lỗi `No value provided for placeholder`!

## 3. Tại sao điều đó xảy ra?
Mặc định Flyway bật `placeholder-replacement: true` để thay các biến `${...}` trong file SQL. Khi chèn nội dung bài học kỹ thuật chứa cú pháp `${...}` của Spring, Flyway dừng ngay trước khi chạy SQL. Đồng thời, nếu sửa trực tiếp file `V5__seed_module_1_lessons.sql` sau khi đã migrate lên PostgreSQL cổng `5433`, checksum sẽ lệch và ứng dụng không thể khởi động.

## 4. Tìm ra giải pháp
Xem cấu hình thật tại `SpringCourseBE/src/main/resources/application.yml`:

```yaml
spring:
  jpa:
    hibernate:
      ddl-auto: validate
    open-in-view: false
  flyway:
    enabled: true
    locations: classpath:db/migration
    placeholder-replacement: false
```

Và cách viết migration tương thích cả PostgreSQL 16 lẫn H2 `MODE=PostgreSQL` tại `V11__create_auth_tables.sql`:

```sql
CREATE TABLE users (
    id BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    learning_goal VARCHAR(150),
    role VARCHAR(30) NOT NULL DEFAULT ''LEARNER'',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

Và khi muốn cập nhật bài học ở nhiệm vụ hôm nay, thay vì sửa `V5`–`V10`, ta tạo các migration mới **`V12`–`V17`**!

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | `ddl-auto: update` | `ddl-auto: validate` + Flyway (`SpringCourseBE`) |
| --- | --- | --- |
| Lịch sử thay đổi schema | Không có | Đầy đủ trong `flyway_schema_history` |
| Phát hiện lệch Entity vs DB | Âm thầm bỏ qua | Fail-fast ngay lúc khởi động |
| Kiểm thử trên H2 (`test`) | Có thể khác PostgreSQL | Chạy đúng bộ SQL `V1`–`V17` như thật |
| Cập nhật dữ liệu an toàn | Rất rủi ro | Tạo migration `V12+` mới, giữ nguyên `V1`–`V11` |

## 6. Chướng ngại tiếp theo
Khi chọn công cụ migration cho dự án doanh nghiệp năm 2026, nên chọn **Flyway** hay **Liquibase**?

## 7. Tiến hóa giải pháp
- **Flyway (SQL thuần)**: cực kỳ trực quan, dễ review SQL trên Git PR, hoàn toàn phù hợp cho đội hiểu rõ PostgreSQL như `SpringCourseBE`.
- **Liquibase**: mạnh về trừu tượng hóa đa DBMS (XML/YAML), nhưng cần **kiểm tra kỹ giấy phép FSL (Functional Source License)** từ Liquibase 5.0 khi xây dựng sản phẩm thương mại hóa hoặc dịch vụ SaaS.

## 8. Bức tranh toàn cảnh
Hết **Mô-đun 3**, bạn đã đi trọn tầng dữ liệu thật của `SpringCourseBE`: Persistence Context (`RefreshToken.revoke()`), `JOIN FETCH` chống N+1 (`LessonProgressRepository`), Derived Query/JPQL/Specification, Transaction `noRollbackFor` (`AuthService`) và Flyway `V1`–`V17`. **Mô-đun 4** sẽ mở cửa vào toàn bộ hệ thống **Spring Security & JWT** của dự án!'
WHERE slug = 'database-migration-flyway-va-liquibase';
