UPDATE lessons
SET title = 'OOP, Interface & Composition: Vì sao Spring ưu tiên Interface thay vì kế thừa sâu?',
    summary = 'Học cách đóng gói dữ liệu và ghép nối các lớp qua giao diện (Interface) theo kiểu đời thường — soi thẳng vào CourseRepository, PasswordEncoder và LessonProgress trong SpringCourseBE.',
    teaching_goal = 'Tự giải thích được vì sao viết mã dựa trên hợp đồng giao diện (interface) và lắp ghép đối tượng (composition) lại dễ sửa hơn kế thừa sâu nhiều tầng.',
    problem_statement = 'Nếu gắn cứng class cụ thể hoặc kế thừa 4–5 tầng, chỉ cần đổi cách mã hóa mật khẩu hay thêm loại truy vấn là phải sửa dây chuyền cả dự án.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Giao diện (Interface)** trong Java là một bản hợp đồng chỉ ghi rõ *“đối tượng này làm được việc gì”*, mà chưa nói cụ thể *“nó làm bằng cách nào”*. Còn **lắp ghép (Composition)** nghĩa là khi một lớp cần công cụ gì thì nhận đúng công cụ đó vào để dùng, thay vì cố kế thừa từ lớp cha dài dằng dặc.

Hãy mở thử file `auth/security/SecurityConfig.java` và `course/repository/CourseRepository.java` trong dự án `SpringCourseBE`. Bạn sẽ để ý một điều rất lạ: ở chỗ khai báo bộ mã hóa mật khẩu, hàm không trả về `BCryptPasswordEncoder`, mà lại trả về `PasswordEncoder` — một cái tên chung chung hơn. Và `CourseRepository` lại chỉ là một `interface` hoàn toàn rỗng, không có lấy một dòng SQL nào! Vì sao người ta lại thích làm vậy?

## 2. Rắc rối thực tế khi chưa có nó
Giả sử trong `AuthService.java`, bạn chọn cách nhanh nhất là gắn cứng luôn tên bộ mã hóa:

```java
public class AuthService {

    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
}
```

Hoặc bạn xây một cây kế thừa sâu 4 tầng chỉ để tái sử dụng vài dòng code:

```java
class BaseEntity { }
class BaseAuditedEntity extends BaseEntity { }
class BaseUser extends BaseAuditedEntity { }
class LearnerUser extends BaseUser { }
```

Hôm nay mọi thứ chạy êm ru. Nhưng tuần sau, khi sếp bảo “đổi sang thuật toán mã hóa mới hơn là Argon2”, bạn phải đi lục từng file có chữ `BCryptPasswordEncoder` để sửa. Còn với cây kế thừa 4 tầng, chỉ cần sửa nhẹ 1 dòng ở `BaseEntity` là tất cả các lớp con phía dưới có thể đổ lỗi theo hàng loạt.

## 3. Tại sao rắc rối này lại xảy ra?
Java chỉ cho phép một lớp **kế thừa duy nhất một lớp cha** (`extends`). Khi bạn dựa vào kế thừa sâu, các lớp bị dán chặt vào nhau từ trên xuống dưới.

Ngoài ra, khi một lớp như `AuthService` tự gọi tên cụ thể `BCryptPasswordEncoder`, nó tự trói mình vào đúng một công nghệ. Muốn đổi công nghệ hoặc thay đồ giả để kiểm thử, bạn không còn chỗ nào để rút ra và cắm cái mới vào.

## 4. Ví dụ đời thường để dễ hình dung
Hãy nghĩ tới **ổ cắm điện hai chấu** trên tường phòng bạn.

Tường nhà chỉ định nghĩa đúng một bản hợp đồng (Interface): “chỗ này có hai lỗ cung cấp điện 220V”. Cái quạt, đèn bàn hay sạc laptop không hề quan tâm điện đó đến từ thủy điện, điện mặt trời hay máy phát điện dự phòng. Khi cần đổi nguồn điện ở trạm, không một cái quạt nào trong nhà bạn phải tháo ra sửa lại!

> **Giới hạn của phép ẩn dụ:** Một ổ cắm vật lý chỉ truyền đúng một loại dòng điện. Còn trong Java, một lớp có thể ký nhiều bản hợp đồng (cài đặt nhiều Interface) khác nhau cùng lúc để làm nhiều vai trò.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`**:

```java
@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

Dòng `PasswordEncoder` chính là “ổ cắm” chung. Còn `new BCryptPasswordEncoder()` là “nguồn điện” hiện tại ta chọn cắm vào. Bên trong `AuthService.java` chỉ giữ biến `private final PasswordEncoder passwordEncoder;`, nên sau này muốn đổi sang thuật toán khác, bạn chỉ sửa đúng **1 dòng** trong `SecurityConfig.java`.

Tiếp theo, mở **`SpringCourseBE/src/main/java/com/springcourse/lms/course/repository/CourseRepository.java`**:

```java
public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByPublishedTrueOrderByModuleOrderAsc();

    List<Course> findByPublishedTrueAndLevelOrderByModuleOrderAsc(CourseLevel level);

    Optional<Course> findBySlugAndPublishedTrue(String slug);
}
```

Bạn chỉ ghi tên các việc cần làm (lấy khóa học đã xuất bản, lọc theo cấp độ, tìm theo slug). Vì nó là một `interface`, Spring Data JPA sẽ tự sinh ra phần code chạy SQL thật ở phía sau khi ứng dụng bật lên.

Cuối cùng, xem cách **`lesson/model/LessonProgress.java`** giữ **đóng gói (encapsulation)** gọn gàng — tức là giấu cách sửa dữ liệu vào trong một hàm rõ nghĩa thay vì để ai muốn sửa gì thì sửa:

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

Mỗi khi học viên bấm hoàn thành hoặc bỏ hoàn thành, ngày `completedAt` và `updatedAt` luôn tự động khớp với nhau, không bao giờ bị lệch.

## 6. Cách hoạt động từng bước
1. **Chốt hợp đồng trước:** Xác định lớp này cần làm việc gì (`PasswordEncoder`, `CourseRepository`).
2. **Viết hoặc chọn bản cài đặt cụ thể:** Hôm nay dùng `BCryptPasswordEncoder`, hoặc để Spring Data tự sinh SQL cho `CourseRepository`.
3. **Lắp ghép vào lớp xử lý:** Truyền `interface` vào qua hàm khởi tạo (Composition) của `AuthService` hoặc `CourseService`.
4. **Dễ dàng thay thế về sau:** Khi có yêu cầu mới hoặc khi chạy kiểm thử, bạn chỉ cần tráo bản cài đặt khác vào đúng chỗ đó mà không phải đập đi sửa lại toàn bộ code phía trên.

## 7. Cạm bẫy hay gặp & Cách tránh
Một lỗi rất quen của người mới là dùng **chuỗi chữ (`String`)** cho những giá trị vốn cố định, ví dụ `String role = "learner"`. Chỉ cần một chỗ gõ nhầm `"leamer"` là sai ngay mà máy không hề báo lỗi!

Cách tránh cực đơn giản: dùng **kiểu liệt kê (`enum`)** đúng như `SpringCourseBE` đang làm ở:
- `auth/model/UserRole.java` (`LEARNER`, `ADMIN`)
- `course/model/CourseLevel.java` (`BEGINNER`, `INTERMEDIATE`, `ADVANCED`)
- `lesson/model/CheckinQuestionType.java` (`PREDICTION`, `REFLECTION`, `DEBUGGING`)

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Hãy để các lớp phụ thuộc vào bản hợp đồng chung (`interface`) rồi lắp ghép chúng lại với nhau thay vì kế thừa sâu nhiều tầng, đồng thời gom quy tắc sửa dữ liệu vào ngay trong đối tượng.** Chính nhờ thói quen này mà toàn bộ dự án `SpringCourseBE` rất dễ đọc và dễ thay đổi.

Giờ bạn đã biết cách tổ chức từng đối tượng riêng lẻ rồi. Nhưng trong thực tế một API như lấy danh sách bài học luôn trả về **rất nhiều** đối tượng cùng lúc. Nên bỏ chúng vào `List`, `Set` hay `Map` cho nhanh, và ký hiệu `<T>` trong `ApiResponse<T>` có ý nghĩa gì? Ta cùng sang **Bài 0.2: Collections Framework & Generics** nhé!',
    key_takeaways = 'Ưu tiên lắp ghép đối tượng (Composition) hơn là kế thừa sâu nhiều tầng|Giao diện (Interface) tách rời việc “làm gì” khỏi chi tiết “làm như thế nào”|Giữ quy tắc sửa trạng thái ngay trong đối tượng (như LessonProgress.update) để dữ liệu không bao giờ lệch nhau|Dùng enum cho tập giá trị cố định (như UserRole, CourseLevel) để tránh gõ sai chính tả'
WHERE slug = 'oop-interface-va-composition';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `AuthService.java`, biến `passwordEncoder` có kiểu là `PasswordEncoder` (một interface). Nếu ngày mai bạn đổi `SecurityConfig.java` trả về `Argon2PasswordEncoder`, bạn có phải sửa code trong `AuthService.java` không?',
    hint = 'Hãy nghĩ tới ví dụ ổ cắm điện: khi nhà máy đổi nguồn điện phía sau tường, cái quạt có phải tháo ra sửa không?',
    answer = 'Không cần sửa dòng nào trong `AuthService.java`! Vì nó chỉ gọi qua hợp đồng `PasswordEncoder` (`encode`, `matches`), Spring sẽ tự cắm bộ mã hóa mới vào cho nó.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'oop-interface-va-composition')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao `LessonProgress.java` gom logic cập nhật vào hàm `update(completed, personalNotes)` thay vì để bên ngoài tự gọi `setCompleted(true)` rồi tự lo `setCompletedAt(...)`?',
    hint = 'Thử nghĩ chuyện gì xảy ra nếu một chỗ nào đó trong dự án gọi `setCompleted(true)` nhưng quên cập nhật ngày giờ hoàn thành.',
    answer = 'Gom vào hàm `update(...)` giúp bảo vệ dữ liệu luôn nhất quán: hễ `completed = true` thì tự ghi `completedAt`, hễ `completed = false` thì tự xóa về `null`. Không nơi nào làm lệch trạng thái được.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'oop-interface-va-composition')
  AND question_order = 2;

UPDATE lessons
SET title = 'Collections Framework & Generics: Chọn đúng List, Set, Map và hiểu ApiResponse<T>',
    summary = 'Cách chọn đúng giỏ đựng dữ liệu (List, Set, Map, LinkedHashMap) để code chạy nhanh và hiểu ký hiệu <T> trong ApiResponse<T> bằng tiếng Việt đời thường.',
    teaching_goal = 'Biết chính xác lúc nào nên dùng List, Set, HashMap hay LinkedHashMap trong dự án thật, và tự viết được một lớp bọc dữ liệu dùng chung (Generics) như ApiResponse<T>.',
    problem_statement = 'Cứ dùng List cho mọi thứ khiến việc tìm kiếm bị chậm dần khi dữ liệu lớn, còn nếu dùng Object thay cho Generics thì rất dễ ép sai kiểu gây sập lúc đang chạy.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Tập hợp dữ liệu (Collections Framework)** là bộ “giỏ đựng” có sẵn của Java để giữ nhiều phần tử cùng lúc (`List`, `Set`, `Map`). Còn **kiểu dữ liệu tổng quát (Generics)** — viết dưới dạng `<T>` — là cách làm một cái hộp dùng chung có thể đựng bất cứ kiểu gì, nhưng lúc đóng gói thì ghi nhãn rõ ràng để không bao giờ lấy nhầm.

Hãy nhìn vào 2 chỗ quen thuộc trong dự án `SpringCourseBE`:
- `common/response/ApiResponse.java`: bạn thấy dòng chữ `public record ApiResponse<T>(...)` — có cái `<T>` ở ngay sau tên.
- `lesson/service/LessonService.java`: chỗ thì dùng `List<Lesson>`, chỗ thì dùng `Set<Long>`, chỗ thì dùng `HashMap`, rồi lại có chỗ dùng `LinkedHashMap`!

Nghe nhiều loại vậy thôi, nhưng chọn đúng loại thực ra rất dễ khi bạn hiểu nhiệm vụ của từng cái.

## 2. Rắc rối thực tế khi chưa có nó
Thử tưởng tượng bạn có 1 danh sách 1.000 bài học và muốn kiểm tra xem bài nào học viên đã làm xong. Nếu bạn nhét các ID đã xong vào một `ArrayList`, rồi cứ mỗi bài lại hỏi `completedIds.contains(lesson.getId())`: máy tính phải **lục lại từ đầu danh sách đến cuối danh sách** cho từng bài một — cực kỳ chậm khi số lượng tăng lên!

Còn nếu không dùng `<T>` mà viết `public record ApiResponse(boolean success, Object data)`, thì khi lấy dữ liệu ra bạn phải tự ép kiểu bằng tay. Chỉ cần nhầm một chữ là chương trình sập ngay lúc người dùng bấm nút (`ClassCastException`).

## 3. Tại sao rắc rối này lại xảy ra?
Mỗi loại giỏ được thiết kế cho một công việc khác nhau:
- `ArrayList` xếp nối đuôi nhau như hàng người, nên muốn tìm 1 người phải dò từng mặt một.
- `HashSet` và `HashMap` tính trước một **mã băm (hash code)** để biết món đồ nằm ở ngăn nào, nên nhảy thẳng tới lấy ngay trong nháy mắt (độ phức tạp gần như tức thì `O(1)`).
- Với `Object`, trình biên dịch Java không biết bạn thực sự bỏ thứ gì vào hộp nên đành nhắm mắt cho qua, tới lúc chạy mới phát hiện nhầm.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng bạn đi quản lý một buổi hội thảo:
- **`List`** giống như **danh sách xếp hàng vào cổng**: ai đến trước đứng trước, ai đến sau đứng sau, và có thể có hai người trùng tên Nguyễn An.
- **`Set`** giống như **rổ thẻ mã số đại biểu**: mỗi mã số chỉ có duy nhất một thẻ, hỏi “mã số 42 có mặt chưa?” là biết ngay.
- **`Map`** giống như **tủ gửi đồ đánh số**: bạn đưa chìa khóa `courseId` (khóa), mở đúng ngăn lấy ngay số bài đã học xong (giá trị).

> **Giới hạn của phép ẩn dụ:** Tủ đồ ngoài đời thường xếp từ 1 đến 10 theo thứ tự. Riêng `HashMap` trong Java **không hứa giữ thứ tự** bạn thêm vào — nếu muốn nó nhớ đúng thứ tự từ Mô-đun 0 tới Mô-đun 6, bạn phải dùng **`LinkedHashMap`**.

## 5. Cách dự án SpringCourseBE giải quyết
Trước hết là cái hộp bọc chung **`SpringCourseBE/src/main/java/com/springcourse/lms/common/response/ApiResponse.java`**:

```java
public record ApiResponse<T>(
        boolean success,
        String message,
        T data,
        Instant timestamp
) {
    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(true, "Success", data, Instant.now());
    }
}
```

Chữ `<T>` giống như một chỗ trống để bạn điền kiểu thật vào khi dùng: ở `CourseController` là `ApiResponse<List<CourseResponse>>`, ở `AuthController` là `ApiResponse<UserResponse>`. Chỉ viết 1 file duy nhất nhưng dùng an toàn cho mọi API!

Tiếp theo là cách **`course/service/CourseService.java`** đếm số bài hoàn thành của từng khóa học bằng `HashMap`:

```java
Map<Long, Integer> completedByCourse = new HashMap<>();
for (LessonProgress lp : progressRepository.findAllByLearnerKeyWithLesson(learnerKey)) {
    if (lp.isCompleted()) {
        Long courseId = lp.getLesson().getCourse().getId();
        completedByCourse.merge(courseId, 1, Integer::sum);
    }
}
```

Dòng `completedByCourse.merge(courseId, 1, Integer::sum);` rất gọn: nếu chưa có khóa học này trong bản đồ thì ghi số `1`; nếu đã có rồi thì lấy số cũ cộng thêm `1`.

Và ở **`lesson/service/LessonService.java`**, khi tổng hợp bảng tiến độ cho cả 7 mô-đun theo đúng thứ tự 0 → 6:

```java
Map<Long, Course> coursesById = new LinkedHashMap<>();
Map<Long, Integer> totalByCourse = new LinkedHashMap<>();
Map<Long, Integer> completedByCourse = new LinkedHashMap<>();
```

Nhờ chọn `LinkedHashMap`, danh sách trả về trên trang chủ luôn ngay ngắn từ Mô-đun 0 đến Mô-đun 6 mà chẳng cần mất công sắp xếp lại.

## 6. Cách hoạt động từng bước
Khi chọn giỏ đựng dữ liệu trong Java, bạn cứ hỏi lần lượt 3 câu:
1. **Có cần ghép đôi theo “Khóa → Giá trị” không?** (Ví dụ: `courseId → số bài đã xong`). Có thì dùng **`Map`** (thêm `LinkedHashMap` nếu cần giữ đúng thứ tự lúc thêm).
2. **Nếu không, bạn có cần loại trùng và tra cứu cực nhanh “đã có chưa” không?** Có thì dùng **`Set`**.
3. **Còn lại, chỉ cần giữ một dãy theo thứ tự để gửi ra JSON?** Dùng **`List`**.

Và nếu viết một lớp bọc dùng chung cho nhiều kiểu khác nhau, gắn `<T>` ngay sau tên lớp để Java kiểm tra kiểu tự động lúc gõ code.

## 7. Cạm bẫy hay gặp & Cách tránh
Một cái bẫy rất dễ dính khi dùng `HashMap` hoặc `HashSet`: nếu bạn tự tạo một class thường rồi dùng nó làm **Khóa (Key)** của `HashMap` nhưng quên viết `equals()` và `hashCode()`, Java sẽ không nhận ra hai đối tượng có nội dung giống hệt nhau!

Cách tránh: hãy luôn dùng các kiểu an toàn có sẵn làm Khóa như `Long`, `String`, `enum`, hoặc kiểu **`record`** của Java 21 (vì `record` tự tạo sẵn `equals` và `hashCode` chuẩn).

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Nói ngắn gọn: **Chọn `List` khi cần danh sách có thứ tự, `Set` khi cần không trùng và tìm nhanh, `Map` khi cần tra cứu theo khóa (và `LinkedHashMap` để giữ thứ tự), còn `<T>` giúp dùng chung một vỏ bọc an toàn cho mọi kiểu dữ liệu.**

Tới đây bạn đã thấy trong `CourseRepository` có kiểu `Optional<Course>` dùng để trả về “có thể có khóa học, cũng có thể không”. Ta sẽ hiểu cặn kẽ cách xử lý lỗi và giá trị vắng mặt thật gọn gàng ở **Bài 0.3: Exception, `Optional` & `try-with-resources`**!',
    key_takeaways = 'List giữ thứ tự và cho phép trùng; Set không trùng và kiểm tra có mặt cực nhanh; Map ghép theo cặp khóa-giá trị|LinkedHashMap nhớ đúng thứ tự lúc thêm vào nên dùng cho bảng tiến độ 7 mô-đun trong LessonService|Ký hiệu <T> (Generics) giúp dùng chung một vỏ bọc ApiResponse<T> cho mọi loại dữ liệu mà vẫn bắt lỗi sai kiểu ngay khi viết code'
WHERE slug = 'collections-framework-va-generics';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Nếu bạn lỡ đổi `LinkedHashMap` trong `LessonService.getProgressSummary()` thành `HashMap`, giao diện bảng tiến độ 7 mô-đun có thể gặp vấn đề gì?',
    hint = 'Nhớ lại điểm khác nhau về thứ tự duyệt giữa `HashMap` và `LinkedHashMap`.',
    answer = 'Danh sách các mô-đun trả về API có thể bị xáo trộn thứ tự (không còn ngay ngắn từ Mô-đun 0 đến Mô-đun 6). `LinkedHashMap` giải quyết việc đó bằng cách nhớ đúng thứ tự lúc thêm vào.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'collections-framework-va-generics')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Ở dòng `completedByCourse.merge(courseId, 1, Integer::sum);` trong `CourseService.java`, chuyện gì xảy ra khi học viên hoàn thành bài đầu tiên của một khóa học (tức là `courseId` CHƯA có trong Map)?',
    hint = 'Hàm `merge` kiểm tra khóa đã có hay chưa trước khi gọi phép cộng.',
    answer = 'Nó tự động ghi cặp `(courseId, 1)` thẳng vào bản đồ luôn. Từ bài thứ hai trở đi, nó mới lấy số cũ cộng với `1` bằng `Integer::sum`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'collections-framework-va-generics')
  AND question_order = 2;

UPDATE lessons
SET title = 'Exception Handling, Optional và quản lý tài nguyên an toàn (try-with-resources)',
    summary = 'Cách báo lỗi rõ nghĩa bằng ngoại lệ (Exception), mở hộp Optional an toàn không gây sập và tự động đóng file/kết nối bằng try-with-resources trong SpringCourseBE.',
    teaching_goal = 'Biết khi nào ném ngoại lệ nghiệp vụ kế thừa RuntimeException, dùng Optional đúng cách qua orElseThrow/ifPresent và đảm bảo mọi tài nguyên I/O luôn tự đóng.',
    problem_statement = 'Gọi thẳng `.get()` trên Optional hoặc viết `catch (Exception e) {}` rỗng khiến lỗi thật bị nuốt mất hoặc nổ ra thành mã 500 khó hiểu.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Ngoại lệ (Exception)** là cách Java báo hiệu “có chuyện bất thường xảy ra rồi, không làm tiếp bình thường được” kèm lý do cụ thể. **`Optional<T>`** là một cái hộp ghi rõ bên ngoài rằng “bên trong có thể có giá trị hoặc đang rỗng”, buộc bạn phải xử lý cả hai trường hợp cho an toàn.

Trong `SpringCourseBE`, những tình huống “không tìm thấy” xảy ra hàng ngày: khách bấm vào một đường dẫn bài học không tồn tại, hay người dùng gõ sai email khi đăng nhập. Nếu không xử lý khéo, ứng dụng sẽ sập thành màn hình lỗi `500` rất khó chịu.

## 2. Rắc rối thực tế khi chưa có nó
Có ba thói quen mà người mới rất hay vướng phải:

1. **Mở hộp mù quáng:**
```java
Optional<User> opt = userRepository.findByEmailIgnoreCase(email);
User user = opt.get();
```
Nếu email không tồn tại, lệnh `.get()` ném ngay lỗi `NoSuchElementException` chung chung, khiến hệ thống không biết đó là lỗi `401` (sai tài khoản) để trả lời nhẹ nhàng.

2. **Nuốt lỗi trong im lặng:**
```java
try {
    readCourseFile();
} catch (Exception e) {
}
```
Khi file bị lỗi hoặc mất, chẳng có thông báo nào hiện ra — bạn ngồi đoán lỗi cả buổi chiều!

3. **Quên đóng file hoặc kết nối:** mở luồng đọc file xong, giữa chừng gặp lỗi rồi thoát ra mà quên gọi `.close()`, lâu ngày server bị cạn tài nguyên.

## 3. Tại sao rắc rối này lại xảy ra?
Java chia ngoại lệ thành hai nhóm:
- **Ngoại lệ bắt buộc kiểm tra (Checked Exception)** như `IOException`: bắt bạn phải viết `try/catch` hoặc `throws` khắp nơi.
- **Ngoại lệ chạy (Unchecked / `RuntimeException`)**: không bắt viết `try/catch` ở mọi tầng trung gian, nên rất gọn để ném lỗi nghiệp vụ từ `Service` thẳng lên bộ xử lý chung `GlobalExceptionHandler`.

## 4. Ví dụ đời thường để dễ hình dung
- **`Optional<User>`** giống như **bưu kiện có dán tem “có thể là hộp trống”**. Người nhận bắt buộc phải nhìn kỹ trước khi lấy đồ ra (`orElseThrow`, `ifPresent`), chứ không được thò tay bốc đại (`.get()`).
- **`try-with-resources`** giống như **cửa kính tự động ở siêu thị**: dù bạn đi ra tay không hay làm rơi túi đồ giữa chừng, cánh cửa vẫn **tự động khép kín** sau lưng bạn — không bao giờ quên đóng!

> **Giới hạn của phép ẩn dụ:** `Optional` chỉ dùng cho kết quả “tìm không thấy” bình thường. Nó không thay thế cho ngoại lệ khi hệ thống gặp sự cố thật (mất mạng, hỏng database).

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/AuthService.java`**:

```java
User user = userRepository.findByEmailIgnoreCase(email)
        .orElseThrow(() -> new UnauthorizedException("Email hoặc mật khẩu không chính xác"));
```

Chỉ đúng 2 dòng thôi nhưng đọc rất êm: tìm theo email; nếu thấy thì lấy `User` ra dùng, nếu hộp rỗng thì ném ngay `UnauthorizedException` kèm thông báo tiếng Việt thân thiện để trả về mã `401`.

Và ở **`auth/service/AuthService.java`** khi đăng xuất:

```java
refreshTokenRepository.findByTokenHashWithUser(hash).ifPresent(RefreshToken::revoke);
```

Nếu còn thấy token trong database thì thu hồi (`revoke()`); nếu không thấy nữa thì thôi, không báo lỗi gì cả.

Còn khi đọc file hay luồng dữ liệu, hãy luôn dùng **`try-with-resources`**:

```java
try (InputStream in = Files.newInputStream(path)) {
    return new String(in.readAllBytes(), StandardCharsets.UTF_8);
}
```

Khi khối `try` kết thúc — dù chạy ngon hay gặp lỗi — Java vẫn tự động gọi `in.close()` giúp bạn.

## 6. Cách hoạt động từng bước
1. **Repository tìm dữ liệu:** Trả về `Optional<Course>` hoặc `Optional<User>` thay vì trả `null`.
2. **Service mở hộp an toàn:** Dùng `.orElseThrow(...)` để đổi trường hợp rỗng thành lỗi nghiệp vụ rõ nghĩa (`ResourceNotFoundException`, `UnauthorizedException`).
3. **Ngoại lệ bay lên `GlobalExceptionHandler`:** Bộ đón lỗi chung của dự án đổi ngoại lệ thành mã HTTP chuẩn (`404`, `401`, `409`) và JSON tiếng Việt.
4. **Nếu là lỗi kỹ thuật cần bọc lại:** Xem `JwtService.hashRefreshToken(...)` — nó bọc `NoSuchAlgorithmException` vào `IllegalStateException` và **truyền kèm nguyên nhân gốc `ex`** để không làm mất dấu vết lúc sửa lỗi.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Không đặt `Optional` làm biến trong `@Entity` hay làm tham số truyền vào hàm:** Chỉ nên dùng nó làm **kết quả trả về** của các hàm tìm kiếm.
- **Không bao giờ viết `catch` trống rỗng:** Nếu bắt lỗi để đổi sang ngoại lệ khác, luôn giữ lại `ex` gốc như `JwtService.java` đang làm.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Chốt gọn hai câu: **Hãy dùng `Optional` cho kết quả tìm kiếm rồi mở bằng `orElseThrow`/`ifPresent` thay vì `.get()`, và luôn ném các ngoại lệ nghiệp vụ kế thừa `RuntimeException` để xử lý tập trung.** Mọi tài nguyên cần đóng thì cứ giao cho `try-with-resources`.

Bạn đã thấy ở dòng `.ifPresent(RefreshToken::revoke)` và `.orElseThrow(() -> new ...)` xuất hiện hai ký hiệu rất gọn là `->` và `::`. Đúng rồi — đó là **Lambda và Method Reference**, bộ đôi sẽ đi cùng **Stream API** ngay ở **Bài 0.4**!',
    key_takeaways = 'Dùng ngoại lệ không bắt buộc khai báo (Unchecked / RuntimeException) cho lỗi nghiệp vụ để dễ đưa lên GlobalExceptionHandler|Optional<T> nên dùng làm kiểu trả về khi tìm kiếm và mở bằng orElseThrow() hoặc ifPresent(), tránh gọi .get() trần|Tuyệt đối không để khối catch trống rỗng làm mất dấu lỗi|Mọi tài nguyên cần đóng (file, luồng mạng) đều bọc trong try-with-resources để Java tự dọn'
WHERE slug = 'exception-optional-va-try-with-resources';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Trong `JwtService.java` có đoạn `catch (NoSuchAlgorithmException ex) { throw new IllegalStateException("Không tìm thấy thuật toán SHA-256", ex); }`. Vì sao ta nên truyền thêm biến `ex` ở cuối?',
    hint = 'Nếu lỗi xảy ra trên server thật, bạn sẽ dựa vào cái gì trong file log để tìm đúng nguyên nhân gốc?',
    answer = 'Truyền `ex` giữ lại **nguyên nhân gốc và dấu vết dòng code lỗi (stacktrace)**. Nếu bỏ quên `ex`, bạn chỉ thấy câu thông báo chung mà mất dấu chi tiết lỗi ban đầu.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'exception-optional-va-try-with-resources')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao các lỗi nghiệp vụ như `ResourceNotFoundException` và `UnauthorizedException` trong `SpringCourseBE` đều kế thừa `RuntimeException`?',
    hint = 'Nghĩ tới việc có phải ghi `throws` ở mọi hàm gọi nó không, và hành vi rollback của `@Transactional` trong Spring.',
    answer = 'Vì `RuntimeException` là ngoại lệ không bắt buộc khai báo `throws` tràn lan ở mọi tầng, dễ dùng trong Lambda/Stream, và Spring `@Transactional` mặc định chỉ tự động hoàn tác (rollback) khi gặp `RuntimeException`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'exception-optional-va-try-with-resources')
  AND question_order = 2;

UPDATE lessons
SET title = 'Lambda Expressions, Method Reference & Stream API chuẩn sạch',
    summary = 'Biến những vòng lặp for lồng nhau thành đường ống xử lý dữ liệu dễ đọc bằng Lambda (->), Method Reference (::) và Stream API — xem thẳng từ code thật của SpringCourseBE.',
    teaching_goal = 'Đọc và viết mượt các chuỗi xử lý `.stream().filter(...).map(...).toList()`, hiểu khi nào nên dùng `::` và biết tránh lỗi sửa dữ liệu bên ngoài trong Stream.',
    problem_statement = 'Viết vòng lặp for với nhiều biến tạm và list trung gian để lọc, cắt khoảng trắng, bỏ phần tử rỗng khiến ý định chính của hàm bị chìm trong code rườm rà.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Biểu thức Lambda (`->`)** là cách viết một hàm ngắn gọn không cần đặt tên để truyền thẳng vào nơi khác. Còn **Stream API** là một “dây chuyền” giúp bạn xử lý lần lượt từng phần tử trong danh sách (lọc, biến đổi, gom nhóm) thành vài dòng mạch lạc.

Ở cuối Bài 0.3, bạn đã thấy dự án viết `.ifPresent(RefreshToken::revoke)`. Nếu mở tiếp `lesson/dto/LessonDetailResponse.java` và `course/service/CourseService.java`, bạn sẽ gặp kiểu viết `.stream().filter(...).map(...).toList()` ở khắp nơi. Bài này giúp bạn đọc và tự viết nó nhẹ nhàng như đọc tiếng Việt!

## 2. Rắc rối thực tế khi chưa có nó
Trong database, cột `key_takeaways` của mỗi bài học lưu các ý chính nối nhau bằng dấu gạch đứng `|`. Bây giờ bạn cần tách nó ra thành danh sách sạch, cắt khoảng trắng thừa ở hai đầu và bỏ qua các mục bị rỗng.

Viết bằng vòng lặp `for` kiểu cũ sẽ trông như thế này:

```java
public static List<String> splitTakeaways(String raw) {
    if (raw == null || raw.isBlank()) {
        return List.of();
    }
    String[] parts = raw.split("\|");
    List<String> result = new ArrayList<>();
    for (String part : parts) {
        String trimmed = part.trim();
        if (!trimmed.isEmpty()) {
            result.add(trimmed);
        }
    }
    return result;
}
```

Code vẫn đúng, nhưng bạn phải tự tạo `result`, tự tạo `trimmed`, rồi tự `add` — nhìn khá dài cho một ý tưởng rất đơn giản.

## 3. Tại sao rắc rối này lại xảy ra?
Vì vòng lặp `for` bắt bạn mô tả **chi li từng bước máy tính phải làm** (tạo list tạm, duyệt từng phần tử, đẩy vào list tạm). Khi bài toán có 3–4 bước lọc và biến đổi liên tiếp, các vòng lặp và lệnh `if` lồng nhau khiến người đọc khó nhận ra ngay mục đích chính của đoạn code.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **băng chuyền sơ chế cam ở một xưởng nước ép**:
- Trạm 1 (`map(String::trim)`): rửa sạch từng quả cam.
- Trạm 2 (`filter(item -> !item.isEmpty())`): loại bỏ quả hỏng.
- Cuối băng chuyền (`toList()`): xếp các quả đạt chuẩn vào thùng giao đi.

> **Giới hạn của phép ẩn dụ:** Băng chuyền thật chạy liên tục mọi lúc. Còn **Stream trong Java chỉ chạy khi bạn đặt “thùng đóng gói” ở cuối** (như `.toList()`, `.collect()`, `.count()`) — và mỗi Stream chỉ dùng được **đúng 1 lần**, muốn duyệt lại phải mở `.stream()` mới.

## 5. Cách dự án SpringCourseBE giải quyết
Mở đúng file **`SpringCourseBE/src/main/java/com/springcourse/lms/lesson/dto/LessonDetailResponse.java`**:

```java
public static List<String> splitTakeaways(String raw) {
    if (raw == null || raw.isBlank()) {
        return List.of();
    }
    return Arrays.stream(raw.split("\|"))
            .map(String::trim)
            .filter(item -> !item.isEmpty())
            .toList();
}
```

Đọc từ trên xuống dưới gần như đọc một câu tiếng Việt:
1. Biến mảng đã cắt thành một dòng chảy (`Arrays.stream`).
2. Với mỗi phần tử, cắt khoảng trắng (`String::trim` — đây là **tham chiếu phương thức (Method Reference)**, viết gọn thay cho `s -> s.trim()`).
3. Chỉ giữ lại những phần tử không rỗng (`filter`).
4. Gom thành danh sách kết quả (`toList()`).

Và trong **`course/service/CourseService.java`**, cách lọc từ khóa và đổi từng `Course` sang `CourseResponse`:

```java
return courses.stream()
        .filter(course -> normalizedKeyword.isEmpty() || matchesKeyword(course, normalizedKeyword))
        .map(course -> CourseResponse.from(course, completedByCourse.getOrDefault(course.getId(), 0)))
        .toList();
```

## 6. Cách hoạt động từng bước
Một dây chuyền Stream luôn gồm 3 phần rõ rệt:
1. **Nguồn dữ liệu:** `courses.stream()` hoặc `Arrays.stream(...)`.
2. **Các bước trung gian (chạy lười — lazy):** `filter` (giữ lại cái nào), `map` (biến đổi thành cái gì). Lúc này Java chưa hề lặp phần tử nào cả!
3. **Bước kết thúc (kích hoạt):** `.toList()`, `.collect(Collectors.toSet())`, `.count()`. Đúng lúc gặp bước này, dữ liệu mới thực sự chảy qua từng trạm từ đầu tới cuối.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Quên bước kết thúc:** Viết `.filter(...).map(...)` mà không có `.toList()` hay `.forEach(...)` thì đoạn code đó không bao giờ chạy!
- **Nhồi việc ghi DB hay sửa biến ngoài vào trong `.map()`:** Hãy giữ các hàm bên trong Stream thuần túy (chỉ biến đổi dữ liệu). Nếu cần ghi database, dùng vòng `for` bình thường cho dễ đọc và dễ gỡ lỗi.
- **Viết lambda quá dài:** Nếu phần bên trong `filter(...)` dài hơn 2 dòng, hãy tách thành một hàm phụ có tên dễ hiểu như `matchesKeyword` trong `CourseService.java`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Lambda (`->`), Method Reference (`::`) và Stream API giúp bạn viết thao tác lọc và biến đổi danh sách rõ mạch như một dây chuyền, nhưng nhớ là nó chỉ chạy khi có bước kết thúc như `.toList()`.** Đây cũng chính là cú pháp bạn sẽ gặp liên tục trong phần bảo mật Spring Security ở Mô-đun 4.

Tới đây, bạn đã biết viết câu lệnh thật gọn rồi. Nhưng còn những **kiểu dữ liệu mới của Java 21–25** giúp cả một class 50 dòng rút gọn còn 6 dòng — đó chính là `record`, `Text Blocks`, `sealed` và `Pattern Matching` ở **Bài 0.5**!',
    key_takeaways = 'Lambda (->) là cách viết rút gọn một hàm ngắn truyền ngay vào chỗ cần dùng|Method Reference (::) còn gọn hơn khi bạn chỉ gọi lại đúng 1 hàm đã có sẵn|Stream chạy lười (lazy): các bước filter/map chỉ thực sự chạy khi có bước kết thúc như toList(), collect(), count()|Không thay đổi dữ liệu bên ngoài hay lưu DB bên trong các bước map/filter'
WHERE slug = 'lambda-method-reference-va-stream-api';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu bạn viết `courses.stream().filter(c -> c.isPublished()).map(c -> convertAndLog(c));` nhưng quên gọi `.toList()` ở cuối, hàm `convertAndLog` có in ra dòng log nào không?',
    hint = 'Nhớ lại tính chất chạy lười (lazy) của các bước trung gian trong Stream API.',
    answer = 'Không in gì cả! Vì `filter` và `map` chỉ dựng sẵn dây chuyền chứ chưa chạy. Phải có bước kết thúc như `.toList()`, `.collect(...)` hoặc `.count()` thì dây chuyền mới bắt đầu quay.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'lambda-method-reference-va-stream-api')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Trong `LessonService.java`, biến `completedIds` được gom bằng `.collect(Collectors.toSet())` thay vì `.toList()`. Lợi ích thực tế là gì?',
    hint = 'Ngay dòng dưới, hàm dùng `completedIds.contains(lesson.getId())` để kiểm tra từng bài học.',
    answer = 'Kiểm tra `contains()` trong `Set` nhanh gần như tức thì (`O(1)`) thay vì quét từng phần tử như `List`, đồng thời đảm bảo danh sách ID không bị trùng nhau.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'lambda-method-reference-va-stream-api')
  AND question_order = 2;

UPDATE lessons
SET title = 'Java 21/25 Hiện đại: record, Sealed Types, Pattern Matching & Text Blocks',
    summary = 'Khám phá 4 tính năng giúp code Java 21/25 ngắn gọn hơn hẳn kiểu cũ — thấy ngay qua AuthenticatedUser, JwtProperties và đoạn JSON trong AuthControllerIntegrationTest.',
    teaching_goal = 'Biết khi nào dùng record (và khi nào KHÔNG dùng cho @Entity), viết JSON nhiều dòng bằng Text Blocks và hiểu lợi ích an toàn của sealed interface + switch Pattern Matching.',
    problem_statement = 'Code Java 8 cũ phải viết hàng chục dòng lặp đi lặp lại chỉ để tạo 1 lớp chứa dữ liệu, nối chuỗi JSON bằng dấu + rối mắt và dễ quên nhánh khi kiểm tra loại kết quả.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
Java ngày nay (**Java 21 LTS** và **Java 25 LTS**) đã gọn gàng hơn thời Java 8 rất nhiều nhờ 4 công cụ: **`record`** (lớp chỉ chứa dữ liệu, không đổi được), **Text Blocks** (chuỗi nhiều dòng dễ đọc), **`sealed`** (giới hạn đúng danh sách loại con được phép) và **khớp mẫu (Pattern Matching)**.

Nếu bạn lướt qua thư mục `dto/` của `SpringCourseBE`, gần như file nào cũng bắt đầu bằng `public record ...` thay vì `public class ...`. Và trong các file kiểm thử, đoạn JSON gửi đi được viết ngay ngắn nhiều dòng chẳng khác gì mở trong Postman. Đó chính là bộ mặt hiện đại của Java!

## 2. Rắc rối thực tế khi chưa có nó
Nếu quay lại thời Java 8 cũ, chỉ để tạo một lớp `AuthenticatedUser` mang 4 thông tin (`id`, `email`, `fullName`, `role`), bạn phải tự viết constructor, 4 hàm `get...()`, `equals()`, `hashCode()`, `toString()` — tổng cộng hơn **50 dòng code lặp đi lặp lại** dù chẳng có logic phức tạp nào!

Còn khi viết chuỗi JSON trong bài kiểm thử, bạn phải ghép từng mẩu bằng dấu `+` và `\n`, chỉ cần quên một dấu nháy là đỏ cả màn hình.

## 3. Tại sao rắc rối này lại xảy ra?
Java đời cũ buộc bạn viết ra mọi thứ dài dòng để thật rõ ràng. Nhưng khi các dự án web cần tạo hàng chục gói dữ liệu trao đổi (DTO) và chuỗi JSON mỗi ngày, phần code lặp đó làm mỏi mắt và che khuất mất phần logic nghiệp vụ quan trọng. Các bản Java mới sinh ra để **loại bỏ phần khung thừa mà vẫn giữ nguyên sự an toàn chặt chẽ của Java**.

## 4. Ví dụ đời thường để dễ hình dung
- **`record`** giống như **thẻ căn cước ép nhựa cứng**: in ra một lần với đủ họ tên, email, quyền; sau đó không ai cầm bút sửa trực tiếp được.
- **`sealed interface`** giống như **tờ phiếu chọn đúng 3 trạng thái** (Thành công / Từ chối / Tạm khóa): nhân viên xử lý (`switch`) không thể lỡ quên một trạng thái nào vì hệ thống sẽ nhắc ngay nếu thiếu!

> **Giới hạn của phép ẩn dụ:** `record` chỉ khóa không cho thay thế các ô bên ngoài. Nếu bạn bỏ một `ArrayList` bình thường vào trong `record`, người khác vẫn có thể `add/remove` phần tử bên trong list đó — vì vậy tốt nhất nên dùng danh sách bất biến (`List.copyOf`).

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/model/AuthenticatedUser.java`**:

```java
public record AuthenticatedUser(
        Long id,
        String email,
        String fullName,
        UserRole role
) {
    public String learnerKey() {
        return "user:" + id;
    }
}
```

Chỉ đúng 10 dòng, Java tự tạo sẵn hàm khởi tạo, các hàm đọc `id()`, `email()`, `fullName()`, `role()`, cùng `equals()`, `hashCode()` và `toString()` chuẩn chỉnh!

Và xem **Text Blocks (`"""`)** trong **`src/test/java/com/springcourse/lms/auth/AuthControllerIntegrationTest.java`**:

```java
String registerBody = """
        {
          "fullName": "Nguyen Minh Tuan",
          "email": "%s",
          "password": "password123",
          "learningGoal": "Backend Junior"
        }
        """.formatted(email);
```

Không còn một dấu `+` hay `\n` nào, đọc phát hiểu ngay cấu trúc JSON gửi vào API!

Còn khi muốn biểu diễn một kết quả chỉ có đúng 3 khả năng cố định, kết hợp **`sealed interface`** và **`switch` khớp mẫu**:

```java
public sealed interface AuthOutcome permits AuthSuccess, AuthRejected, AuthLocked {
}

public record AuthSuccess(String accessToken) implements AuthOutcome { }
public record AuthRejected(String reason) implements AuthOutcome { }
public record AuthLocked(Instant until) implements AuthOutcome { }

String toMessage(AuthOutcome outcome) {
    return switch (outcome) {
        case AuthSuccess(String token) -> "OK";
        case AuthRejected(String reason) -> "Từ chối: " + reason;
        case AuthLocked(Instant until) -> "Tạm khóa đến: " + until;
    };
}
```

## 6. Cách hoạt động từng bước
1. **Dùng `record` cho dữ liệu đi qua lại (DTO / Config):** Như `CourseResponse`, `UserResponse`, `JwtProperties`, `AuthenticatedUser`.
2. **Dùng Text Blocks cho chuỗi dài:** JSON kiểm thử, câu SQL hoặc đoạn hướng dẫn nhiều dòng.
3. **Dùng `sealed` khi tập loại kết quả là cố định:** Nhờ từ khóa `permits`, trình biên dịch biết chính xác chỉ có bấy nhiêu trường hợp.
4. **Dùng `switch` để kiểm tra đủ nhánh:** Nếu ngày sau bạn thêm một nhánh mới (`AuthMfaRequired`) mà quên xử lý trong `switch`, trình biên dịch sẽ báo lỗi ngay lập tức trước cả khi chạy!

## 7. Cạm bẫy hay gặp & Cách tránh
Câu hỏi rất hay gặp: **“Vậy có đổi luôn các lớp `@Entity` (`Course`, `Lesson`, `User`, `RefreshToken`) thành `record` được không?”**

Câu trả lời là **Không!** Vì Hibernate (công cụ ánh xạ database) cần:
- Một hàm khởi tạo không tham số.
- Khả năng sửa giá trị bên trong đối tượng khi cập nhật (như `RefreshToken.revoke()` hay `LessonProgress.update()`).

Do đó `SpringCourseBE` giữ quy ước cực rõ ràng: **`class` bình thường cho `@Entity`**, và **`record` cho DTO / cấu hình / dữ liệu chỉ đọc**.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Java 21/25 `record` và Text Blocks giúp code ngắn sạch dễ đọc, còn `sealed` + `switch` giúp trình biên dịch canh chừng không cho bỏ sót trường hợp mới.** Chỉ nhớ tránh dùng `record` cho các lớp `@Entity` của database.

Chỉ còn một mảnh ghép cuối cùng của Java Core trước khi bạn bước vào Spring Boot: **máy chủ web phục vụ hàng nghìn người học cùng lúc bằng cách nào, bộ nhớ bên trong Java chia ra sao và Virtual Threads giúp nhẹ máy đến mức nào?** Ta cùng khép lại Mô-đun 0 ở **Bài 0.6**!',
    key_takeaways = 'record tạo ra gói dữ liệu bất biến chỉ với vài dòng (mọi DTO trong SpringCourseBE đều dùng record)|Text Blocks (""") giữ nguyên định dạng JSON/SQL nhiều dòng dễ đọc|sealed interface + switch Pattern Matching giúp trình biên dịch nhắc ngay nếu bạn bỏ sót trường hợp mới|Không dùng record cho các lớp @Entity của JPA vì Hibernate cần sửa trạng thái và constructor rỗng'
WHERE slug = 'java-21-25-records-sealed-pattern-matching';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao trong `SpringCourseBE`, các file `User.java`, `RefreshToken.java` (`@Entity`) vẫn là `class` thường còn `UserResponse.java` và `JwtProperties.java` lại là `record`?',
    hint = 'Nhớ lại `record` là cố định không sửa được (final) và không có hàm khởi tạo rỗng.',
    answer = 'Hibernate cần hàm khởi tạo không tham số và khả năng cập nhật trạng thái (như `revoke()`, `update()`) cùng lớp trung gian (proxy). `record` bất biến nên hoàn hảo cho DTO trả ra ngoài và cấu hình chỉ đọc, nhưng không hợp làm `@Entity`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'java-21-25-records-sealed-pattern-matching')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu bạn thêm `public record AuthMfaRequired() implements AuthOutcome` vào danh sách `permits` của `sealed interface AuthOutcome` mà quên thêm dòng `case` cho nó trong `switch`, chuyện gì sẽ xảy ra?',
    hint = 'Trình biên dịch Java biết hết mọi loại con của một `sealed interface`.',
    answer = 'Trình biên dịch `javac` sẽ **báo lỗi ngay khi build** (chưa xử lý hết các trường hợp), giúp bạn sửa ngay lập tức thay vì để lọt lỗi ra ngoài lúc chạy.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'java-21-25-records-sealed-pattern-matching')
  AND question_order = 2;

UPDATE lessons
SET title = 'JVM, Concurrency & Virtual Threads (Project Loom): Sức mạnh xử lý đồng thời của Backend Java',
    summary = 'Hiểu dễ dàng vùng nhớ Stack vs Heap, vì sao chạy nhiều luồng dễ ghi đè dữ liệu và cách luồng ảo (Virtual Threads) của Java 21/25 giúp gánh hàng nghìn request nhẹ nhàng.',
    teaching_goal = 'Phân biệt được bộ nhớ riêng của từng luồng (Stack) với bộ nhớ dùng chung (Heap), hiểu nguyên nhân lỗi ghi đè khi chạy song song và biết khi nào Virtual Threads phát huy tác dụng.',
    problem_statement = 'Mỗi luồng hệ điều hành truyền thống tốn khoảng 1 MB bộ nhớ và ngồi chơi vô ích khi chờ database trả lời — dễ làm server cạn tài nguyên khi có nhiều người truy cập cùng lúc.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Xử lý đồng thời (Concurrency)** là khả năng máy chủ phục vụ nhiều học viên cùng một lúc mà không bắt người sau phải đợi người trước xong hẳn. Còn **luồng ảo (Virtual Threads)** là loại luồng siêu nhẹ mới từ Java 21 giúp làm việc đó tốn rất ít bộ nhớ.

Trên ứng dụng `SpringLeaf`, có thể hàng trăm học viên cùng bấm mở bài học, đăng nhập hoặc lưu ghi chú đúng cùng một giây. Để không bị bất ngờ trước lỗi ghi đè dữ liệu ở Mô-đun 1 (`Singleton Bean`) hay tối ưu tốc độ ở Mô-đun 6, bạn chỉ cần hiểu rõ hai vùng nhớ trong Java và cách luồng ảo hoạt động.

## 2. Rắc rối thực tế khi chưa có nó
Đầu tiên, hãy nhìn một đoạn code đếm lượt xem bài học rất vô hại:

```java
public class LessonViewCounter {
    private int count = 0;

    public void increment() {
        count = count + 1;
    }
}
```

Nếu 1.000 người cùng mở bài đúng lúc, bạn nghĩ `count` sẽ bằng `1000`? Thực tế kết quả hay ra `947` hoặc `982`!

Thứ hai, với **luồng truyền thống (Platform Thread)**: mỗi luồng giống như một suất riêng chiếm khoảng ~1 MB RAM. Khi 5.000 người cùng gửi yêu cầu và mỗi yêu cầu ngồi chờ PostgreSQL trả lời trong 200 ms, máy chủ phải giữ cả 5.000 luồng ngồi chờ không làm gì cả — rất tốn bộ nhớ và dễ nghẽn.

## 3. Tại sao rắc rối này lại xảy ra?
Trong bộ máy chạy Java (**JVM**), dữ liệu nằm ở hai nơi chính:
- **Vùng nhớ riêng của từng luồng (Stack):** chứa tham số hàm và biến tạo ra bên trong hàm. Không luồng nào nhìn trộm được Stack của luồng khác.
- **Vùng nhớ dùng chung (Heap):** chứa các đối tượng tạo ra để chia sẻ (như `LessonViewCounter` hay biến cấp lớp của một Singleton Bean).

Phép `count = count + 1` thực chất là **3 bước rời nhau**: đọc số cũ → cộng 1 → ghi số mới. Hai luồng cùng đọc số `10`, cùng tính ra `11`, rồi cùng ghi đè `11` lên vùng Heap — thế là bị mất mất 1 lượt đếm!

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng một nhà hàng có 1.000 thực khách:
- **Luồng truyền thống (Platform Thread)** giống như **thuê hẳn 1 phục vụ riêng đứng bất động cạnh 1 bàn ăn** chỉ để chờ bếp nướng xong con gà (chờ PostgreSQL). Tốn quá nhiều nhân sự vô ích!
- **Luồng ảo (Virtual Thread)** giống như **1 người phục vụ nhanh nhẹn**: đưa thực đơn xuống bếp xong liền quay đi phục vụ 100 bàn khác; khi nào bếp bấm chuông “món xong” thì quay lại đúng bàn đó bưng đồ ra!

> **Giới hạn của phép ẩn dụ:** Luồng ảo giúp gánh cực tốt những việc **phải ngồi chờ** (như chờ database, chờ mạng — gọi là **I/O-bound**). Nó **không** làm những việc bắt bộ xử lý phải tính toán liên tục (như mã hóa BCrypt hay nén video — gọi là **CPU-bound**) chạy nhanh vượt quá số lõi CPU thật của máy.

## 5. Cách dự án SpringCourseBE giải quyết
Trước hết, để sửa lỗi đếm lượt xem bị mất số trên Heap, ta dùng lớp đếm an toàn **`AtomicInteger`** (thực hiện đọc–cộng–ghi như 1 thao tác duy nhất không bị chen ngang):

```java
public class LessonViewCounter {
    private final AtomicInteger count = new AtomicInteger(0);

    public int increment() {
        return count.incrementAndGet();
    }
}
```

Và trong toàn bộ **`SpringCourseBE`**, các lớp `CourseService`, `LessonService`, `AuthService`, `JwtService` đều **không chứa biến bị thay đổi trên cấp lớp**, nên nhiều luồng đi qua vẫn an toàn tuyệt đối.

Còn khi muốn bật **luồng ảo (Virtual Threads)** trên Spring Boot (Java 21+), bạn chỉ cần thêm đúng 1 cấu hình vào `application.yml`:

```yaml
spring:
  threads:
    virtual:
      enabled: true
```

Từ lúc đó, Tomcat sẽ tự tạo luồng ảo siêu nhẹ cho từng yêu cầu HTTP mà bạn không cần đổi cách viết code Spring MVC quen thuộc.

## 6. Cách hoạt động từng bước
1. **Có yêu cầu mới từ trình duyệt:** JVM cấp một luồng ảo nhẹ hơn hàng trăm lần so với luồng cũ.
2. **Gửi câu SQL tới PostgreSQL:** Trong lúc chờ database trả kết quả, luồng ảo tự “tạm bước xuống” khỏi luồng thật của hệ điều hành để nhường chỗ cho người khác làm việc.
3. **Database trả lời xong:** JVM đánh thức đúng luồng ảo đó lên tiếp tục chạy nốt đoạn code đóng gói JSON gửi về React.
4. **Kết thúc yêu cầu:** Luồng ảo tự giải phóng gọn gàng.

## 7. Cạm bẫy hay gặp & Cách tránh
Nhiều bạn nghe nói bật Virtual Threads là “chạy nhanh vô hạn” nên quên mất nút thắt nằm ở chỗ khác: nếu **số kết nối tối đa tới PostgreSQL (HikariCP pool)** chỉ là `10`, thì dù bạn có tạo 10.000 luồng ảo, vẫn có 9.990 luồng phải xếp hàng chờ 10 kết nối đó!

Vì vậy, vẫn phải luôn giữ câu SQL gọn (tránh lỗi N+1 ở Mô-đun 3) và dùng bộ nhớ đệm (Redis ở Mô-đun 6) khi hệ thống đông người. Ngoài ra trên Java 21, tránh đặt từ khóa `synchronized` bao quanh đoạn chờ mạng/DB dài (trên Java 25 điểm này đã được cải thiện).

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Chốt gọn hai câu: **Biến cục bộ trong hàm luôn an toàn giữa các luồng, còn dữ liệu chia sẻ ở vùng chung phải giữ cố định hoặc dùng công cụ an toàn như `AtomicInteger`.** Luồng ảo (Virtual Threads) giúp máy chủ gánh hàng nghìn yêu cầu phải chờ database/mạng mà code vẫn đơn giản như bình thường.

Chúc mừng bạn đã đi trọn **Mô-đun 0: Java Core & Java 21/25 Hiện đại**! Giờ bạn đã có đầy đủ hành trang để bước sang **Mô-đun 1**, nơi mọi thứ bạn vừa học (`interface`, `Map`/`Set`, `Optional`, `Stream`, `record`, an toàn đa luồng) đều khớp nối trực tiếp vào **cơ chế lõi của Spring Boot**!

*Nguồn tham khảo chính thống: `dev.java`, `inside.java`, Oracle Java SE Support Roadmap.*',
    key_takeaways = 'Mỗi luồng có ngăn xếp riêng (Stack) chứa biến cục bộ an toàn; còn vùng nhớ chung (Heap) chứa đối tượng chia sẻ là nơi dễ xảy ra lỗi ghi đè|Phép cộng count = count + 1 gồm 3 bước (đọc, cộng, ghi) nên nhiều luồng chạy cùng lúc sẽ bị mất số|Luồng ảo (Virtual Threads) siêu nhẹ, tự nhường chỗ khi chờ database hoặc mạng nên cực hợp tác vụ chờ I/O|Bật Virtual Threads trong Spring Boot chỉ với 1 dòng spring.threads.virtual.enabled: true'
WHERE slug = 'jvm-concurrency-va-virtual-threads';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `CourseService.getPublishedCourses(...)`, dòng `Map<Long, Integer> completedByCourse = new HashMap<>();` nằm bên trong thân hàm. Nếu 2 học viên gọi API cùng lúc, dữ liệu của họ có bị ghi đè lên nhau không?',
    hint = 'Nhớ lại sự khác nhau giữa biến cục bộ (tạo riêng cho từng lượt gọi hàm trên Stack) và biến cấp lớp (nằm chung trên Heap).',
    answer = 'Hoàn toàn không! Mỗi lượt gọi hàm tạo ra một `HashMap` riêng biệt, luồng này không chạm được vào của luồng kia. Chỉ khi bạn đưa nó lên làm biến cấp lớp (`this.completedByCourse`) mới bị đè.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jvm-concurrency-va-virtual-threads')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Khi bật `spring.threads.virtual.enabled: true`, việc mã hóa mật khẩu bằng `BCryptPasswordEncoder` (tốn CPU) có tự nhiên nhanh hơn gấp 10 lần không?',
    hint = 'Phân biệt giữa việc **phải ngồi chờ** (I/O-bound) và việc **phải tính toán liên tục** (CPU-bound).',
    answer = 'Không! Virtual Threads giúp tối ưu thời gian ngồi chờ database/mạng (I/O-bound). Còn BCrypt là việc nặng CPU nên tốc độ vẫn bị giới hạn bởi số lõi CPU thật của máy chủ.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jvm-concurrency-va-virtual-threads')
  AND question_order = 2;
