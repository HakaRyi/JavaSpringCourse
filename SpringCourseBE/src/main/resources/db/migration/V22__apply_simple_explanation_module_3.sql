UPDATE lessons
SET title = 'Spring Data JPA 4 và Persistence Context: Vì sao đổi setter mà database vẫn tự cập nhật?',
    summary = 'Giải mã bí ẩn ngay trong AuthService.logout(): gọi existing.revoke() mà không hề gọi save(), vậy mà cột revoked trong PostgreSQL vẫn tự đổi thành true!',
    teaching_goal = 'Hiểu 4 trạng thái sống của một Entity bên trong Persistence Context, cơ chế tự phát hiện thay đổi (dirty checking) và lý do gắn @Transactional(readOnly = true) cho hàm chỉ đọc.',
    problem_statement = 'Nhiều người mới gọi save() thừa thãi ở khắp nơi hoặc ngược lại sửa setter ở ngoài transaction rồi ngạc nhiên vì database không hề lưu lại thay đổi.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Ngữ cảnh lưu trữ (Persistence Context)** là một “tờ giấy nháp tạm” mà Hibernate mở ra trong mỗi giao dịch database (`@Transactional`). Mọi đối tượng Entity đọc từ bảng lên đều được ghi nhớ ở đây, và hễ bạn sửa gì trên nó thì lúc kết thúc giao dịch, Hibernate **tự động ghi xuống PostgreSQL** mà không cần bạn nhắc lại bằng `save()`.

Hãy mở ngay **`auth/service/AuthService.java`** của dự án và nhìn vào hàm `logout(...)`:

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

Bạn để ý không? Chẳng hề có dòng `refreshTokenRepository.save(...)` nào cả! Vậy mà sau khi bấm Đăng xuất, cột `revoked` trong PostgreSQL vẫn tự biến từ `false` thành `true`!

## 2. Rắc rối thực tế khi chưa có nó
Khi chưa hiểu cơ chế này, lập trình viên thường rơi vào một trong hai tình huống khó hiểu:
1. Gọi `existing.revoke()` ở **một hàm không có `@Transactional`** rồi thắc mắc cả buổi sao dữ liệu trong database chẳng hề thay đổi!
2. Khi chạy một tác vụ chỉ đọc danh sách (như lấy 6–7 khóa học), quên báo “chỉ đọc” nên Hibernate vẫn âm thầm chụp bản sao dự phòng cho từng dòng tốn bộ nhớ.

## 3. Tại sao rắc rối này lại xảy ra?
Khi Hibernate tải một dòng từ PostgreSQL lên bên trong giao dịch `@Transactional`, nó **chụp sẵn một bản sao trạng thái ban đầu** (giống chụp hình trước khi sửa). Đến lúc giao dịch chuẩn bị lưu (`commit`), Hibernate so sánh đối tượng hiện tại với bản chụp ban đầu — kỹ thuật này gọi là **tự kiểm tra thay đổi (dirty checking)**. Nếu thấy `revoked` đổi từ `false` sang `true`, nó tự sinh câu lệnh `UPDATE`.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **kế toán làm việc trên tờ giấy nháp trong 1 buổi chốt sổ**:
- Mọi thay đổi đều sửa trực tiếp trên giấy nháp (`Persistence Context`).
- Đến cuối buổi chốt sổ (`commit`), kế toán so lại giấy nháp với sổ cái gốc: dòng nào có khác biệt thì mới chép đè đúng dòng đó xuống sổ cái (PostgreSQL).
- Nếu bạn đã bước ra khỏi phòng chốt sổ rồi mới viết thêm vào mảnh giấy rời (ngoài `@Transactional`), sổ cái gốc không hề hay biết gì cả!

> **Giới hạn của phép ẩn dụ:** Kế toán thật phải tự dò từng dòng bằng mắt. Còn Hibernate tự chụp bản sao và tự so sánh chính xác từng cột khi bạn dùng `@Transactional`.

## 5. Cách dự án SpringCourseBE giải quyết
Ở **`auth/model/RefreshToken.java`** và **`lesson/model/LessonProgress.java`**, dự án không mở setter linh tinh mà viết các hàm nghiệp vụ rõ nghĩa (`revoke()`, `update(...)`):

```java
public void revoke() {
    this.revoked = true;
}
```

Khi `AuthService.logout(...)` đang ở trong `@Transactional` và gọi `existing.revoke()`, Hibernate tự phát sinh câu lệnh:

```sql
UPDATE refresh_tokens SET revoked = true WHERE id = ?
```

Ngược lại, ở **`lesson/service/LessonService.java`**, khi một học viên **lần đầu tiên** lưu tiến độ một bài học, `new LessonProgress(lesson, key)` chưa từng có trong database (chưa được Hibernate theo dõi), nên ta **bắt buộc phải gọi `progressRepository.save(progress)`** để nó được thêm (`INSERT`) vào bảng!

Và ở **`course/service/CourseService.java`**, cả lớp gắn nhãn:

```java
@Service
@Transactional(readOnly = true)
public class CourseService {
```

Dòng `readOnly = true` báo cho Hibernate biết: “cả lớp này chỉ đọc thôi, đừng mất công chụp bản sao kiểm tra thay đổi nhé!”.

## 6. Cách hoạt động từng bước
Một Entity trong JPA đi qua 4 trạng thái chính rất dễ nhớ:
1. **Mới tạo (`Transient`):** Vừa gõ `new LessonProgress(...)` — database chưa hề biết nó tồn tại.
2. **Đang được theo dõi (`Managed`):** Đã được đọc ra trong `@Transactional` (hoặc vừa gọi `save()`). Mọi thay đổi lúc này đều tự lưu khi kết thúc giao dịch!
3. **Đã tách rời (`Detached`):** Khi rời khỏi `@Transactional` (hoặc trả ra Controller với `open-in-view: false`), sửa gì trên đối tượng cũng không còn tác động tới database nữa.
4. **Đã đánh dấu xóa (`Removed`):** Sau khi gọi `delete(entity)`, Hibernate sẽ xóa nó lúc chốt giao dịch.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Sửa Entity ngoài `@Transactional`:** Nếu bạn trả Entity về Controller rồi mới gọi `user.setFullName(...)`, database sẽ **không hề thay đổi**. Mọi thao tác sửa dữ liệu luôn phải nằm gọn bên trong hàm `@Transactional` ở tầng Service.
- **Lạm dụng `save()` thừa trên Entity đang `Managed`:** Dù gọi thêm thường không gây lỗi nhưng làm người đọc hiểu nhầm rằng Hibernate không tự theo dõi thay đổi.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Trong một hàm `@Transactional`, Hibernate tự theo dõi mọi Entity đã đọc ra và tự phát câu lệnh `UPDATE` khi bạn sửa chúng; còn với hàm chỉ đọc, hãy gắn `readOnly = true` cho nhẹ máy.**

Giờ bạn đã biết cách Hibernate lấy 1 dòng dữ liệu rồi. Nhưng khi `CourseService` lấy tiến độ của **30 bài học** cùng lúc, có một “sát thủ hiệu năng” âm thầm khiến Hibernate bắn ra tận **60 câu SQL** chỉ cho 1 lần mở trang chủ! Đó chính là lỗi **N+1** mà ta sẽ tiêu diệt ngay ở **Bài 3.2**!',
    key_takeaways = 'Ngữ cảnh lưu trữ (Persistence Context) là nơi Hibernate theo dõi mọi Entity đã đọc ra trong một giao dịch|Nhờ tự phát hiện thay đổi (dirty checking), gọi existing.revoke() trong @Transactional sẽ tự chạy lệnh UPDATE khi đóng sổ|Entity mới tạo bằng new vẫn cần gọi save() để được theo dõi và INSERT vào database|Gắn @Transactional(readOnly = true) cho hàm chỉ đọc (như CourseService) giúp bỏ qua bước chụp bản sao, tiết kiệm RAM và CPU'
WHERE slug = 'spring-data-jpa-4-va-persistence-context';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `AuthService.logout(...)`, nếu bạn xóa dòng `@Transactional` ở trên đầu hàm mà vẫn giữ nguyên `ifPresent(RefreshToken::revoke)`, chuyện gì sẽ xảy ra khi người dùng bấm Đăng xuất?',
    hint = 'Hãy nhớ Hibernate chỉ tự kiểm tra thay đổi (dirty checking) và ghi xuống DB khi có giao dịch đang mở.',
    answer = 'Câu lệnh `UPDATE refresh_tokens SET revoked = true` sẽ **không được gửi xuống PostgreSQL** (trừ khi bạn tự gọi `save()`), khiến Refresh Token cũ vẫn còn sống và có thể tiếp tục dùng để lấy Access Token!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'spring-data-jpa-4-va-persistence-context')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao cả `CourseService.java` lẫn `LessonService.java` đều gắn `@Transactional(readOnly = true)` ngay ở đầu class, rồi chỉ gắn `@Transactional` thường lên riêng hàm `updateProgress`?',
    hint = 'Nghĩ tới lợi ích khi Hibernate biết trước một hàm chắc chắn chỉ đọc chứ không sửa dữ liệu.',
    answer = 'Vì đại đa số hàm trong hai lớp đó chỉ đọc dữ liệu. `readOnly = true` giúp Hibernate bỏ qua bước chụp bản sao dirty checking cho tiết kiệm CPU/RAM, còn hàm ghi dữ liệu (`updateProgress`) vẫn ghi đè lại bằng `@Transactional` bình thường.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'spring-data-jpa-4-va-persistence-context')
  AND question_order = 2;

UPDATE lessons
SET title = 'Quan hệ Entity và triệt tiêu tận gốc lỗi truy vấn N+1',
    summary = 'Thấy tận mắt lỗi truy vấn N+1 khi tính tiến độ các bài học và cách SpringCourseBE giải quyết gọn trong 1 câu SQL duy nhất bằng JOIN FETCH.',
    teaching_goal = 'Giải thích được vì sao FetchType.LAZY trong vòng lặp gây ra lỗi N+1 câu SQL, và biết dùng JOIN FETCH đúng chỗ như LessonProgressRepository và RefreshTokenRepository.',
    problem_statement = 'Mỗi lần đọc tiến độ của 30 bài học mà quên tải kèm Lesson và Course, Hibernate lặng lẽ bắn thêm hàng chục câu SELECT nhỏ khiến trang web chậm thấy rõ.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Lỗi truy vấn N+1** là tình trạng ứng dụng chạy **1 câu SQL để lấy danh sách**, rồi khi lặp qua từng dòng trong danh sách lại lặng lẽ bắn thêm **N câu SQL nhỏ nữa** để lấy thông tin bảng liên quan — làm số lượt hỏi database tăng vọt không cần thiết!

Tiếp nối Bài 3.1: trong `SpringCourseBE`, mỗi dòng tiến độ (`LessonProgress`) gắn với một bài học (`Lesson`), và mỗi bài học lại gắn với một khóa học (`Course`). Cả hai mối nối đó đều đang đặt chế độ **tải chậm (`FetchType.LAZY`)** — nghĩa là chưa hỏi tới thì chưa lấy.

## 2. Rắc rối thực tế khi chưa có nó
Giả sử trong `LessonProgressRepository`, bạn chỉ viết một hàm rất ngây thơ:

```java
List<LessonProgress> findAllByLearnerKey(String learnerKey);
```

Rồi ở `CourseService.java`, bạn duyệt qua 30 dòng tiến độ của học viên để đếm xem mỗi mô-đun xong mấy bài:

```java
for (LessonProgress lp : progresses) {
    Long courseId = lp.getLesson().getCourse().getId();
}
```

Lúc mới test với 1 bài học thì chẳng thấy chậm gì. Nhưng khi học viên học xong 30 bài:
- Câu SQL thứ 1 lấy 30 dòng `lesson_progress`.
- Vòng lặp chạm vào `lp.getLesson()` → Hibernate bắn thêm **30 câu `SELECT` lấy `lessons`**.
- Vòng lặp chạm vào `.getCourse()` → Hibernate bắn thêm **7 câu `SELECT` lấy `courses`**.

Tổng cộng **38 câu SQL** chỉ để vẽ một thanh tiến độ nhỏ trên trang chủ!

## 3. Tại sao rắc rối này lại xảy ra?
Vì quan hệ đang đặt là **tải chậm (`FetchType.LAZY`)**, câu SQL đầu tiên chỉ đọc đúng bảng `lesson_progress` thôi. Khi vòng lặp Java chạm vào `lp.getLesson()`, Hibernate đành vội vàng chạy xuống PostgreSQL hỏi riêng từng bài một. (Và nếu bạn đã bật `open-in-view: false` như trong `application.yml` của dự án mà lỡ chạm vào `getLesson()` ngoài giao dịch `@Transactional`, nó thậm chí báo lỗi **`LazyInitializationException`** ngay!)

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng bạn cầm danh sách 30 món cần mua ở siêu thị:
- **Lỗi N+1:** Đi siêu thị **chạy 1 chuyến mua cái giỏ**, rồi mua 1 quả táo xong chạy về nhà cất, lại chạy ra mua 1 hộp sữa chạy về nhà cất — lặp đi lặp lại **30 chuyến xe**!
- **`JOIN FETCH`:** Đẩy **1 chiếc xe đẩy duy nhất**, bỏ gọn cả 30 món (kèm thông tin nhóm hàng) vào rồi đi về **đúng 1 lần**!

> **Giới hạn của phép ẩn dụ:** Xe đẩy thật có giới hạn sức chứa. Trong SQL cũng vậy: chỉ nên `JOIN FETCH` đúng những bảng bạn **thực sự cần dùng**, và cần cẩn thận nếu `JOIN FETCH` một danh sách con (`@OneToMany`) đi kèm phân trang.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/lesson/repository/LessonProgressRepository.java`**:

```java
public interface LessonProgressRepository extends JpaRepository<LessonProgress, Long> {

    Optional<LessonProgress> findByLessonIdAndLearnerKey(Long lessonId, String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l JOIN FETCH l.course WHERE lp.learnerKey = :learnerKey")
    List<LessonProgress> findAllByLearnerKeyWithLesson(@Param("learnerKey") String learnerKey);
}
```

Cụm **`JOIN FETCH lp.lesson l JOIN FETCH l.course`** nói thẳng với Hibernate: “lần này tôi cần dùng cả bài học lẫn khóa học đấy, hãy lấy gộp hết bằng **1 câu `INNER JOIN` duy nhất** luôn đi!”.

Dự án áp dụng đúng mẹo này ở cả **`auth/repository/RefreshTokenRepository.java`**:

```java
@Query("SELECT rt FROM RefreshToken rt JOIN FETCH rt.user WHERE rt.tokenHash = :tokenHash")
Optional<RefreshToken> findByTokenHashWithUser(@Param("tokenHash") String tokenHash);
```

Mỗi khi làm mới JWT (`/auth/refresh`), chỉ tốn đúng **1 lượt hỏi PostgreSQL** là có cả `RefreshToken` lẫn thông tin `User`!

## 6. Cách hoạt động từng bước
1. **Giữ mặc định tải chậm (`LAZY`):** Trong `Lesson.java` và `LessonProgress.java`, mọi `@ManyToOne` đều khai báo `fetch = FetchType.LAZY`.
2. **Xem trước Service cần gì:** Khi `CourseService` cần `lesson.course.id`, ta biết trước sẽ phải đọc cả 3 bảng.
3. **Viết `JOIN FETCH` ở Repository:** Đặt tên hàm rõ ràng có chữ `WithLesson` hoặc `WithUser` để người gọi biết nó đã tải sẵn.
4. **Hibernate sinh đúng 1 câu SQL:** PostgreSQL trả đủ dữ liệu trong 1 chuyến đi về, không hề phát sinh thêm truy vấn ẩn nào nữa.

## 7. Cạm bẫy hay gặp & Cách tránh
Một cách “chữa cháy” rất nguy hiểm là đổi `@ManyToOne(fetch = FetchType.LAZY)` thành **`FetchType.EAGER`**. Nghe có vẻ tiện nhưng lại cực kỳ tai hại: sau này ở những màn hình chỉ cần đọc `LessonProgress` mà không cần `Course`, Hibernate vẫn luôn ép join nặng nề một cách thừa thãi!

Hãy luôn nhớ công thức vàng: **Khai báo `LAZY` ở Entity, và chỉ `JOIN FETCH` tại đúng câu query cần dùng.**

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Lỗi N+1 xảy ra khi Hibernate lặng lẽ chạy thêm hàng chục câu SQL trong vòng lặp vì dữ liệu liên quan chưa được tải sẵn; dùng `JOIN FETCH` đúng chỗ gom tất cả về duy nhất 1 câu SQL nhanh gọn.**

Tới đây bạn đã biết dùng `@Query` để viết `JOIN FETCH`. Nhưng khi làm thanh tìm kiếm và lọc khóa học có nhiều ô tùy chọn (cấp độ, từ khóa, số giờ, công nghệ), ta nên chọn **Query Method**, **JPQL**, hay **`Specification`**? Hãy cùng sang **Bài 3.3**!',
    key_takeaways = 'Mọi quan hệ @ManyToOne/@OneToMany nên giữ mặc định tải chậm (FetchType.LAZY) để không kéo thừa dữ liệu|Lỗi N+1 xảy ra khi bạn chạy 1 câu lấy danh sách rồi vào vòng lặp gọi getter của bảng liên kết khiến DB bị hỏi thêm N lần|Dùng JOIN FETCH ngay trong câu @Query (như LessonProgressRepository) để gom tất cả vào đúng 1 câu SQL duy nhất|Tuyệt đối không chữa cháy bằng cách đổi tất cả sang FetchType.EAGER'
WHERE slug = 'quan-he-entity-va-phong-chong-n-plus-1';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu học viên đã hoàn thành 30 bài học và bạn gọi hàm thường `findAllByLearnerKey` (không có `JOIN FETCH`), rồi trong vòng lặp gọi `lp.getLesson().getCourse().getId()`, điều gì sẽ xảy ra?',
    hint = 'Đếm xem có 1 câu lấy `lesson_progress`, cộng thêm các câu lấy `lessons` và `courses`.',
    answer = 'Hibernate sẽ bắn ra hàng chục câu SQL lẻ tẻ (lỗi **N+1**): 1 câu lấy `lesson_progress`, thêm các câu lấy từng `Lesson`, và thêm các câu lấy từng `Course`. Nếu truy cập ngoài transaction với `open-in-view: false`, nó thậm chí ném `LazyInitializationException`!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'quan-he-entity-va-phong-chong-n-plus-1')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao ta nên dùng `JOIN FETCH` ở từng câu query cụ thể thay vì đổi tất cả `@ManyToOne` sang `FetchType.EAGER`?',
    hint = 'Hãy nghĩ tới những màn hình hoặc API chỉ cần lấy 1 bảng thôi mà không dùng đến bảng liên kết.',
    answer = '`EAGER` ép mọi câu query ở khắp nơi lúc nào cũng phải join thêm bảng phụ dù không dùng tới, làm nặng database. Giữ `LAZY` và `JOIN FETCH` đúng query giúp kiểm soát chính xác dữ liệu nào được tải ở từng màn hình.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'quan-he-entity-va-phong-chong-n-plus-1')
  AND question_order = 2;

UPDATE lessons
SET title = 'Query Methods, JPQL và JPA Specification cho bộ lọc tìm kiếm động',
    summary = 'Chọn đúng công cụ viết truy vấn trong CourseRepository và LessonRepository — từ hàm tự đặt tên ngắn gọn đến bộ lọc nhiều tiêu chí an toàn không sợ SQL Injection.',
    teaching_goal = 'Phân biệt rõ lúc nào dùng Derived Query Method, JPQL @Query và JPA Specification, đồng thời hiểu vì sao tuyệt đối không nối chuỗi SQL từ từ khóa người dùng.',
    problem_statement = 'Khi thêm nhiều ô lọc tùy chọn (cấp độ, từ khóa, thời lượng), số lượng tên hàm repository bùng nổ rất nhanh; còn nối chuỗi SQL thủ công lại mở toang lỗ hổng SQL Injection.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
Trong Spring Data JPA có 3 cách chính để hỏi dữ liệu từ PostgreSQL: **tên hàm tự sinh câu lệnh (Query Method)**, **ngôn ngữ truy vấn theo đối tượng (JPQL)** và **mảnh ghép điều kiện động (`Specification`)**.

Hãy nhìn lên thanh tìm kiếm trên trang `/courses` của `SpringLeaf`: hôm nay người dùng mới chỉ lọc theo **cấp độ** (`level`) và **từ khóa** (`q`). Ngày mai nếu ta muốn thêm lọc theo **thời lượng tối đa**, **công nghệ**, và **trạng thái hoàn thành**, ta nên viết câu truy vấn ở `CourseRepository.java` như thế nào cho sạch và an toàn?

## 2. Rắc rối thực tế khi chưa có nó
Hiện tại trong `CourseService.java`, ta đang lọc từ khóa `keyword` bằng Java Stream sau khi lấy hết 7 khóa học về bộ nhớ. Với 7 khóa học thì cực kỳ nhanh.

Nhưng hãy tưởng tượng 1 năm sau nền tảng có **50.000 khóa học**. Nếu bạn vẫn kéo cả 50.000 dòng về RAM rồi mới lọc thì server sẽ sớm hết bộ nhớ! Còn nếu bạn cố đặt tên hàm cho 4 ô lọc tùy chọn, bạn sẽ phải viết ra **16 hàm khác nhau** như `findByLevelAndTitleContainingAndDurationHoursLessThanEqual...` — nhìn phát ngất!

Và nếu có ai đó liều lĩnh nối chuỗi SQL bằng tay kiểu `"WHERE title LIKE ''%" + keyword + "%''"`, kẻ xấu chỉ cần gõ ký tự đặc biệt vào ô tìm kiếm là đánh sập hoặc đọc trộm được cả database (**lỗ hổng SQL Injection**).

## 3. Tại sao rắc rối này lại xảy ra?
Vì mỗi công cụ truy vấn sinh ra cho một mức độ linh hoạt khác nhau: Query Method hợp với câu hỏi **cố định**, nhưng không tự ẩn đi một điều kiện khi người dùng để trống ô lọc.

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung việc gọi món ở quán phở:
- **Query Method** giống như **nút chọn món có sẵn** trên máy tự động (“1 Phở bò chín”). Rất nhanh cho món cố định!
- **JPQL (`@Query`)** giống như **viết yêu cầu riêng lên phiếu** (“Lấy tô phở kèm quẩy nóng, ít hành” — giống `JOIN FETCH`).
- **`Specification`** giống như **các ô tích chọn linh hoạt**: khách tích ô nào (“Không hành”, “Thêm trứng”, “Ít bánh”) thì ghép thêm đúng ô đó, không tích thì bỏ qua!

> **Giới hạn của phép ẩn dụ:** Ghép chữ lên phiếu giấy dễ bị viết nhầm hoặc chen chữ lạ. Còn **`Specification`** dùng kiểu Java chặt chẽ nên luôn tự tách dữ liệu người dùng ra khỏi cấu trúc câu lệnh SQL.

## 5. Cách dự án SpringCourseBE giải quyết
Với các truy vấn cố định 1–2 điều kiện, **`CourseRepository.java`** dùng Query Method siêu ngắn:

```java
public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByPublishedTrueOrderByModuleOrderAsc();

    List<Course> findByPublishedTrueAndLevelOrderByModuleOrderAsc(CourseLevel level);

    Optional<Course> findBySlugAndPublishedTrue(String slug);
}
```

Với các truy vấn cần `JOIN FETCH` qua nhiều bảng, **`LessonRepository.java`** dùng **JPQL (`@Query`)**:

```java
@Query("SELECT l FROM Lesson l JOIN FETCH l.course c WHERE l.published = true AND c.published = true ORDER BY c.moduleOrder ASC, l.lessonOrder ASC")
List<Lesson> findAllPublishedWithCourseOrdered();
```

Và khi cần mở rộng bộ lọc nhiều tiêu chí động xuống thẳng PostgreSQL, ta dùng **`Specification<Course>`**:

```java
public final class CourseSpecifications {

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

Khi ghép `hasLevel(level).and(matchesKeyword(keyword))`, ô nào người dùng để trống (`null`) thì `cb.conjunction()` tự bỏ qua nó một cách gọn gàng!

## 6. Cách hoạt động từng bước
1. **Nhận bộ lọc từ `CoursesPage.tsx`:** Ví dụ `level = BEGINNER`, `keyword = "spring"`.
2. **Dựng điều kiện an toàn:** Mỗi hàm `Specification` chỉ lo đúng 1 tiêu chí lọc.
3. **Sinh SQL có tham số bảo vệ:** Hibernate chuyển thành `WHERE level = ? AND (LOWER(title) LIKE ? OR LOWER(subtitle) LIKE ?)` rồi truyền giá trị riêng biệt (**PreparedStatement**).
4. **PostgreSQL lọc và chỉ trả về đúng các dòng khớp**, tiết kiệm bộ nhớ RAM cho server.

## 7. Cạm bẫy hay gặp & Cách tránh
Khi bảng khóa học hay bài học lớn tới hàng trăm nghìn dòng, phép tìm `LIKE ''%tu-khoa%''` (dấu `%` ở cả hai đầu) không tận dụng được chỉ mục B-tree thông thường trên cột `title`. Lúc đó, ở phía PostgreSQL 16 bạn có thể bổ sung chỉ mục tìm kiếm văn bản (như `pg_trgm` GIN index) trong một file Flyway mới.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Dùng Query Method cho câu hỏi ngắn cố định, dùng JPQL khi cần `JOIN FETCH`, và dùng `Specification` khi có nhiều ô lọc tùy chọn — cả 3 đều tự chặn SQL Injection cho bạn.**

Giờ quay lại một tình huống cực kỳ gay cấn trong chính **`AuthService.java`** của dự án: khi phát hiện kẻ xấu dùng lại Refresh Token cũ, ta vừa muốn **khóa toàn bộ phiên trong database**, vừa muốn **ném lỗi trả `401`**. Nhưng chết rồi — ném lỗi thì Spring tự **xóa sạch lệnh khóa vừa chạy (rollback)**! Cách xử lý cực hay nằm ngay ở **Bài 3.4: Transaction & Optimistic Locking**!',
    key_takeaways = 'Query Method (tự sinh SQL từ tên hàm) hợp nhất cho 1–2 điều kiện cố định như findBySlugAndPublishedTrue|JPQL (@Query) dùng khi cần JOIN FETCH hoặc sắp xếp qua nhiều bảng|JPA Specification giống các mảnh ghép bật/tắt linh hoạt từng bộ lọc tìm kiếm động xuống thẳng PostgreSQL|Cả 3 cách đều tự gắn tham số an toàn (PreparedStatement) chống SQL Injection'
WHERE slug = 'query-methods-jpql-va-jpa-specification';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao trong `CourseSpecifications.matchesKeyword`, việc dùng `cb.like(..., pattern)` lại an toàn hơn nối chuỗi SQL `"LIKE ''%" + keyword + "%''"`?',
    hint = 'Hãy nghĩ tới cách database phân biệt giữa “câu lệnh SQL” và “dữ liệu chữ người dùng gõ”.',
    answer = '`cb.like(...)` sinh câu lệnh dạng `PreparedStatement` có dấu `?` giữ chỗ. Giá trị `pattern` luôn được database coi là **dữ liệu thuần** chứ không bao giờ bị chạy như mã lệnh SQL, nên chặn đứng hoàn toàn SQL Injection.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'query-methods-jpql-va-jpa-specification')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu bạn có 1 ô tìm kiếm với 4 điều kiện tùy chọn (mỗi ô có thể nhập hoặc bỏ trống), bạn nên chọn cách nào trong 3 cách: Query Method, JPQL đơn giản hay `Specification`?',
    hint = 'Tính xem viết Query Method cho 4 điều kiện tùy chọn sẽ cần bao nhiêu tên hàm khác nhau.',
    answer = 'Nên chọn **`Specification`**! Vì nó cho phép ghép từng mảnh điều kiện linh hoạt (`hasLevel`, `matchesKeyword`, ...) mà không phải tạo tới 16 tên hàm Query Method khác nhau.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'query-methods-jpql-va-jpa-specification')
  AND question_order = 2;

UPDATE lessons
SET title = 'Quản lý Transaction, Proxy và xử lý tranh chấp đồng thời (Optimistic Locking)',
    summary = 'Khám phá dòng code bảo mật cực hay trong AuthService.refresh(): vì sao phải viết noRollbackFor = UnauthorizedException.class để lệnh khóa phiên không bị Spring tự hủy mất!',
    teaching_goal = 'Hiểu cơ chế hoàn tác (rollback) mặc định của @Transactional, biết khi nào dùng noRollbackFor, tránh bẫy gọi nội bộ bỏ qua proxy và hiểu khóa lạc quan (@Version).',
    problem_statement = 'Khi phát hiện kẻ xấu tái sử dụng Refresh Token cũ, nếu ném UnauthorizedException trong @Transactional bình thường thì Spring sẽ rollback luôn lệnh thu hồi tất cả phiên vừa chạy!',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Giao dịch database (Transaction — `@Transactional`)** là cơ chế gói nhiều thao tác ghi dữ liệu thành một khối “**hoặc thành công tất cả, hoặc hủy bỏ tất cả**”.

Ở cuối Bài 3.3, ta có một câu hỏi rất thú vị ngay trong **`auth/service/AuthService.java`** của dự án:

```java
@Transactional(noRollbackFor = UnauthorizedException.class)
public AuthResult refresh(String rawRefreshToken)
```

Tại sao tác giả dự án lại phải dặn riêng Spring: **“riêng lỗi `UnauthorizedException` thì ĐỪNG hoàn tác (noRollbackFor) nhé!”**?

## 2. Rắc rối thực tế khi chưa có nó
Hãy đọc kịch bản thật xảy ra trong `AuthService.refresh(...)`:
Kẻ xấu đánh cắp được một **Refresh Token cũ đã bị thu hồi** (`revoked = true`) rồi gửi lên `/api/v1/auth/refresh`. Hệ thống lập tức phát hiện đây là dấu hiệu bị tấn công và làm **2 việc liên tiếp**:
1. Gọi `revokeAllActiveByUserId(userId)` để **khóa toàn bộ các phiên đăng nhập khác** của nạn nhân cho an toàn.
2. Ném `UnauthorizedException` để trả HTTP `401` đuổi kẻ xấu ra.

Nếu bạn chỉ gắn `@Transactional` bình thường, Spring thấy hàm vừa ném ra `UnauthorizedException` (một `RuntimeException`) nên **lập tức hoàn tác (rollback) luôn bước 1**! Thế là các phiên kia vẫn sống nhăn răng như chưa hề có cuộc tấn công nào xảy ra!

## 3. Tại sao rắc rối này lại xảy ra?
Trong Spring, `@Transactional` hoạt động nhờ một **lớp vỏ bọc trung gian (Proxy)** đặt bên ngoài `AuthService`. Mặc định, mỗi khi hàm bên trong ném ra `RuntimeException`, lớp vỏ Proxy hiểu rằng “ôi gặp sự cố rồi, hủy sạch các lệnh SQL vừa chạy đi để giữ database sạch sẽ!”.

Đó là hành vi tuyệt vời khi chuyển tiền ngân hàng (trừ tiền xong mà cộng bị lỗi thì phải hoàn tiền lại). Nhưng trong trường hợp phát hiện token bị lộ của chúng ta, **lệnh khóa phiên lại bắt buộc phải được giữ nguyên!**

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **hệ thống cửa từ ở ngân hàng**:
Một người quẹt **thẻ cũ đã báo mất** để mở cửa két sắt.
- Ngân hàng vẫn **từ chối mở cửa** (trả lỗi `401 UnauthorizedException`).
- Nhưng **biên bản cảnh báo và lệnh khóa toàn bộ thẻ phụ của chủ tài khoản tuyệt đối không được xé bỏ** (`noRollbackFor`)!

> **Giới hạn của phép ẩn dụ:** Cửa từ hoạt động độc lập theo từng sự kiện. Còn nếu trong hàm `refresh` gặp lỗi hỏng mạng database thật hay lỗi code (`NullPointerException`), ta vẫn muốn Spring rollback bình thường — `noRollbackFor` chỉ miễn trừ cho đúng `UnauthorizedException` thôi.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/AuthService.java`**:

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

Nhìn lại cả 2 trường hợp bảo mật đều chạy hoàn hảo:
- Token cũ đã `revoked` bị dùng lại → **lưu chắc chắn lệnh khóa toàn bộ phiên**, đồng thời vẫn trả `401`.
- Token vừa hết hạn → **lưu chắc chắn `existing.revoke()`** xuống DB, đồng thời vẫn trả `401`.

## 6. Cách hoạt động từng bước
1. **Controller gọi `authService.refresh(...)`** → thực chất là gọi qua lớp vỏ **Proxy** của Spring.
2. **Proxy mở 1 giao dịch PostgreSQL** rồi mới gọi hàm `refresh` thật bên trong.
3. **Khi `refresh` ném `UnauthorizedException`**, Proxy kiểm tra quy tắc thấy có `noRollbackFor = UnauthorizedException.class`.
4. **Proxy thực hiện `COMMIT`** (giữ lại lệnh khóa phiên trong DB), sau đó vẫn chuyển tiếp lỗi `UnauthorizedException` lên `GlobalExceptionHandler` để trả mã `401` cho trình duyệt!

## 7. Cạm bẫy hay gặp & Cách tránh
1. **Bẫy tự gọi nội bộ:** Nếu trong một Service bạn viết `this.updateOtherTable()` (có gắn `@Transactional` ở hàm con nhưng gọi từ trong chính class đó), lời gọi sẽ **đi tắt qua `this` mà không đi qua Proxy** — khiến `@Transactional` mất tác dụng! Cách tránh: tách sang một Service khác hoặc đặt `@Transactional` ngay ở hàm ngoài.
2. **Bẫy 2 tab cùng sửa đè (Lost Update):** Nếu học viên mở 2 tab cùng bài học, sửa ghi chú ở Tab 1 lưu lại rồi sang Tab 2 bấm lưu đè bản cũ. Để chặn việc ghi đè âm thầm này, bạn thêm **khóa lạc quan (Optimistic Locking)** bằng đúng 1 trường **`@Version`** trên Entity (`LessonProgress`):

```java
@Version
private Long version;
```

Hibernate sẽ tự kiểm tra `WHERE id = ? AND version = ?`. Nếu Tab 1 vừa tăng số phiên bản lên trước, Tab 2 sẽ bị báo xung đột thay vì âm thầm làm mất ghi chú của Tab 1!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Spring dùng một lớp vỏ trung gian (Proxy) để mở/đóng `@Transactional` và tự hoàn tác khi có lỗi `RuntimeException` — riêng khi cần vẫn lưu dữ liệu bảo mật dù trả lỗi `401` như `AuthService.refresh()`, hãy dùng `noRollbackFor`.**

Mọi bảng (`courses`, `lessons`, `users`, `refresh_tokens`) và dữ liệu thật của chúng ta đều nằm gọn trong PostgreSQL. Nhưng làm sao để khi bạn kéo code về máy khác (hoặc chạy kiểm thử H2), **tất cả các bảng và 36 bài học đều tự dựng đúng 100% mà không sợ mất dữ liệu?** Đó chính là câu chuyện của **Flyway** ở **Bài 3.5**!',
    key_takeaways = 'Mặc định @Transactional tự hoàn tác (rollback) khi gặp RuntimeException để giữ dữ liệu không bị ghi nửa chừng|AuthService.refresh() dùng noRollbackFor = UnauthorizedException.class để VỪA trả 401 VỪA lưu chắc chắn lệnh thu hồi toàn bộ phiên|Gọi hàm @Transactional từ ngay trong cùng 1 class (this.hamKhac()) sẽ bỏ qua lớp proxy của Spring|Dùng cột @Version (Optimistic Locking) để chặn tình huống 2 tab trình duyệt vô tình ghi đè mất ghi chú của nhau'
WHERE slug = 'quan-ly-transaction-va-concurrency';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Trong `AuthService.refresh(...)`, nếu bạn bỏ mất `noRollbackFor = UnauthorizedException.class`, kẻ xấu gửi lại 1 token cũ đã thu hồi thì các token đang hoạt động khác của nạn nhân có thực sự bị khóa trong DB không?',
    hint = 'Nhớ xem `UnauthorizedException` là `RuntimeException` hay Checked Exception, và Proxy mặc định làm gì khi gặp nó.',
    answer = 'Sẽ **không bị khóa**! Vì `UnauthorizedException` kế thừa `RuntimeException`, Proxy mặc định sẽ hoàn tác (rollback) luôn câu lệnh `revokeAllActiveByUserId(...)` vừa chạy.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'quan-ly-transaction-va-concurrency')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao trong Spring, gọi `this.saveSomething()` bên trong cùng 1 lớp `@Service` lại khiến annotation `@Transactional` trên `saveSomething()` không có tác dụng?',
    hint = 'Nghĩ tới ai thực sự chịu trách nhiệm mở và đóng giao dịch khi một hàm được gọi từ bên ngoài.',
    answer = 'Vì `@Transactional` chạy nhờ **lớp vỏ trung gian (Proxy)** bọc bên ngoài bean. Khi gọi từ bên ngoài (Controller → Service) thì đi qua Proxy; còn gọi `this.saveSomething()` từ bên trong thì đi thẳng trực tiếp, bỏ qua Proxy hoàn toàn.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'quan-ly-transaction-va-concurrency')
  AND question_order = 2;

UPDATE lessons
SET title = 'Quản lý phiên bản schema với Flyway (và lưu ý pháp lý Liquibase 5.0)',
    summary = 'Nhìn lại hành trình thật của thư mục db/migration từ V1 đến V25 trong SpringCourseBE — vì sao không bao giờ sửa file SQL cũ và nên bật ddl-auto: validate.',
    teaching_goal = 'Hiểu nguyên tắc quản lý phiên bản database bằng Flyway, lý do tắt placeholder-replacement trong dự án và quy tắc vàng không sửa file migration đã chạy.',
    problem_statement = 'Để Hibernate tự sửa bảng (ddl-auto: update) rất dễ gây mất dữ liệu hoặc lệch cấu trúc khi làm nhóm; còn sửa thẳng file SQL cũ sẽ làm vỡ kiểm tra checksum của Flyway.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Quản lý phiên bản cấu trúc database (Database Migration — Flyway)** là cách lưu toàn bộ lịch sử tạo và sửa bảng dưới dạng các file SQL đánh số thứ tự (`V1`, `V2`, `V3`...). Mỗi khi ứng dụng khởi động, Flyway tự kiểm tra xem database đang ở phiên bản nào và **chỉ chạy đúng những file mới chưa từng chạy**.

Hãy mở thư mục **`SpringCourseBE/src/main/resources/db/migration/`** của chính dự án này! Bạn sẽ thấy trọn bộ lịch sử tiến hóa từ **`V1__create_courses_table.sql`** (tạo bảng khóa học đầu tiên), qua **`V11__create_auth_tables.sql`** (thêm đăng nhập JWT), cho đến chính các file **`V19`–`V25`** đang viết lại bài học cho dễ hiểu hơn!

## 2. Rắc rối thực tế khi chưa có nó
Nếu không dùng Flyway, hai rắc rối lớn sẽ ập đến rất nhanh:
1. Bật `spring.jpa.hibernate.ddl-auto: update` để Hibernate tự sửa bảng: nghe có vẻ nhàn, nhưng nó **không lưu lịch sử**, không biết đổi tên cột (nó xóa cột cũ tạo cột mới — **mất sạch dữ liệu!**), và mỗi máy dev có thể ra một cấu trúc bảng khác nhau.
2. Đã từng xảy ra ngay trong dự án này: nội dung bài học chứa dòng `@Value("${app.jwt.issuer}")`. Vì Flyway mặc định tưởng `${...}` là biến thay thế của nó nên đã dừng ứng dụng báo lỗi `No value provided for placeholder`!

## 3. Tại sao rắc rối này lại xảy ra?
Database thật chứa dữ liệu quý giá của người dùng nên **không thể xóa đi tạo lại mỗi lần cập nhật code**. Bạn cần một cách thay đổi từng bước có thứ tự, có kiểm tra tính toàn vẹn (**mã băm checksum**), và chạy giống hệt nhau trên máy bạn, máy đồng đội và máy chủ thật.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **quyển sổ nhật ký thi công nhà cao tầng**:
- Trang `V1`: Đào móng, xây tầng 1 (`courses`).
- Trang `V3`: Xây thêm tầng 2 (`lessons`, `lesson_progress`).
- Trang `V11`: Lắp hệ thống cửa thẻ từ (`users`, `refresh_tokens`).

Mỗi trang đã làm xong đều được **đóng dấu niêm phong (checksum)**. Muốn sửa phòng hay sơn lại tường, bạn **ghi tiếp vào trang mới (`V19`, `V20`...)**, tuyệt đối không lấy bút xóa sửa lại trang `V1` cũ!

> **Giới hạn của phép ẩn dụ:** Nếu ai đó cố tình lấy bút sửa trang giấy cũ, phải đọc kỹ mới phát hiện. Còn Flyway so sánh tự động **mã băm (checksum)** lưu trong bảng `flyway_schema_history` và **từ chối khởi động ngay** nếu phát hiện file cũ bị chỉnh dù chỉ 1 dấu cách!

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/resources/application.yml`**:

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

Chú ý 2 dòng cực kỳ quan trọng:
- **`ddl-auto: validate`**: cấm Hibernate tự ý sửa bảng; thay vào đó nó chỉ kiểm tra xem các lớp `@Entity` có khớp đúng cột với bảng do Flyway tạo ra không. Sai 1 tên cột là báo lỗi ngay lúc bật server!
- **`placeholder-replacement: false`**: tắt chế độ tự dịch `${...}` của Flyway để nó nạp nguyên văn các đoạn code Spring Boot trong bài học mà không báo lỗi giả.

Và xem **`V11__create_auth_tables.sql`** viết bằng SQL chuẩn để chạy trơn tru trên **cả PostgreSQL 16 lẫn H2 kiểm thử**:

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

## 6. Cách hoạt động từng bước
1. **Bật `SpringCourseBE`:** Trước khi Hibernate kiểm tra bảng, Flyway chạy trước tiên.
2. **Đọc bảng `flyway_schema_history`:** Flyway biết database hiện đang ở phiên bản nào (ví dụ `V19`).
3. **So khớp checksum các file cũ:** Đảm bảo `V1`–`V19` không ai lén sửa.
4. **Chạy tuần tự các file mới (`V20`–`V25`):** Chạy xong ghi thêm dòng mới kèm `success = true`.
5. **Hibernate `validate` kiểm tra lần cuối:** Xác nhận toàn bộ Entity khớp khít với database rồi server mới mở cổng đón khách.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Cạm bẫy sửa file SQL cũ đã chạy:** Thay vì mở lại `V5` hay `V10` để sửa chữ, hãy luôn tạo file `V` mới lớn hơn (đó là lý do dự án này có `V12`–`V25` nối tiếp nhau!).
- **Chọn Flyway hay Liquibase?** Flyway rất trực quan vì viết thẳng SQL chuẩn PostgreSQL. Còn **Liquibase** mạnh khi phải hỗ trợ nhiều loại database khác nhau cùng lúc, nhưng từ **Liquibase 5.0** có lưu ý về giấy phép **FSL** — nếu dùng làm sản phẩm thương mại hãy đọc kỹ điều khoản trước khi chọn.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Luôn dùng cặp đôi `ddl-auto: validate` + Flyway để quản lý lịch sử bảng an toàn bằng file đánh số `V1, V2...`, và tuyệt đối tạo file mới chứ không sửa file cũ đã chạy.**

Xin chúc mừng bạn đã đi trọn **Mô-đun 3** — tầng dữ liệu thật của `SpringCourseBE` giờ đã trong suốt với bạn rồi! Ở **Mô-đun 4**, ta sẽ bước lên tầng thú vị nhất: **bức tường bảo vệ Spring Security & toàn bộ hệ thống đăng nhập JWT 15 phút / Refresh Token 7 ngày** mà bạn đang sử dụng ngay trên trang `/auth`!',
    key_takeaways = 'Flyway giống sổ nhật ký thi công đánh số V1, V2... V25 — muốn thêm hay sửa gì luôn tạo file V mới, không sửa file cũ|Luôn đặt ddl-auto: validate đi kèm Flyway để Spring kiểm tra Entity khớp với bảng thật ngay lúc khởi động|Dự án tắt flyway.placeholder-replacement: false để các ký tự ${...} trong bài học Markdown không làm Flyway báo lỗi nhầm|Liquibase 5.0 có thay đổi giấy phép FSL nên cần kiểm tra kỹ trước khi dùng cho sản phẩm thương mại'
WHERE slug = 'database-migration-flyway-va-liquibase';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Vì sao khi muốn cập nhật lại nội dung các bài học Mô-đun 1, dự án phải tạo file mới `V19__apply_simple_explanation_module_1.sql` thay vì sửa trực tiếp vào file `V5__seed_module_1_lessons.sql` cũ?',
    hint = 'Nhớ lại vai trò của mã băm kiểm tra (checksum) trong bảng `flyway_schema_history`.',
    answer = 'Vì `V5` đã chạy và được Flyway đóng dấu checksum vào `flyway_schema_history`. Nếu sửa trực tiếp `V5`, lần khởi động sau Flyway sẽ báo lệch checksum và từ chối chạy ứng dụng.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'database-migration-flyway-va-liquibase')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Tại sao cấu hình `spring.flyway.placeholder-replacement: false` lại cần thiết trong `application.yml` của dự án `SpringCourseBE`?',
    hint = 'Nghĩ xem trong nội dung bài học Spring Boot có ký tự nào giống cú pháp biến `${...}` của Flyway không.',
    answer = 'Vì các bài học hướng dẫn cấu hình chứa chuỗi thật như `${app.jwt.issuer}` hay `${DB_URL}`. Nếu để `true`, Flyway sẽ tưởng nhầm đó là biến của chính nó và báo lỗi không tìm thấy giá trị thay thế.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'database-migration-flyway-va-liquibase')
  AND question_order = 2;
