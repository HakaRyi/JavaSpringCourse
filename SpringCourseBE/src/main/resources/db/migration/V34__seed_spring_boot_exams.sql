-- Standalone Exams for Modules 0..6 (Java Core & Spring Boot 4.2) — 7 exams, 10 questions each

-- ============================================================
-- MODULE 0: Java Core & Java 21/25 Hiện đại
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'exam-module-0-java-core',
    'EXAM',
    'Bài kiểm tra Mô-đun 0: Java Core & Java 21/25',
    'Đánh giá kiến thức tổng hợp về OOP/Interface, Collections, Generics, Exception, Optional, Stream API, record, Sealed Types, Pattern Matching, JVM và Virtual Threads.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 1,
 'Vì sao trong Spring Boot người ta thường ưu tiên **Interface kết hợp Composition** thay vì kế thừa lớp sâu (deep inheritance)?',
 'Interface tách hợp đồng (contract) khỏi phần cài đặt cụ thể, giúp dễ thay thế implementation (ví dụ mock khi test), tránh phụ thuộc cứng giữa các lớp con-cha và vượt qua giới hạn đơn kế thừa của Java.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 2,
 'Cần lưu trữ danh sách khóa học theo **đúng thứ tự chèn vào**, không cho phép phần tử trùng lặp khóa, và tra cứu nhanh theo `slug` với độ phức tạp trung bình O(1). Bạn nên chọn cấu trúc nào?',
 '`LinkedHashMap` giữ nguyên thứ tự chèn (insertion order) đồng thời vẫn đảm bảo tra cứu theo key với độ phức tạp trung bình O(1) như `HashMap`. `HashSet` không hỗ trợ ánh xạ key-value, `ArrayList` tra cứu theo key là O(n), còn `TreeMap` sắp xếp theo thứ tự tự nhiên/Comparator thay vì thứ tự chèn.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 3,
 'Cho class generic:
```java
public record ApiResponse<T>(boolean success, String message, T data) {}
```
Lợi ích lớn nhất của `<T>` so với việc khai báo field kiểu `Object data` là gì?',
 'Generics cung cấp **type safety ngay lúc biên dịch (compile-time)**, loại bỏ nhu cầu ép kiểu (cast) thủ công và tránh lỗi `ClassCastException` khi chạy production.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 4,
 'Trong Java, đoạn code nào dùng `try-with-resources` đúng cách để đảm bảo `BufferedReader` luôn được đóng kể cả khi xảy ra ngoại lệ?',
 '`try-with-resources` tự động gọi `close()` cho mọi tài nguyên triển khai `AutoCloseable` được khai báo trong dấu ngoặc tròn `try (...)`, kể cả khi có exception ném ra trong block `try`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 5,
 'Đoạn code nào là cách dùng `Optional<Course>` **an toàn và đúng chuẩn** khi không tìm thấy khóa học trong Repository?',
 '`.orElseThrow(...)` trả về giá trị bên trong nếu có, hoặc ném ngoại lệ nghiệp vụ rõ ràng (`ResourceNotFoundException`) nếu rỗng. Gọi `.get()` trực tiếp gây `NoSuchElementException`, còn `orElse(null)` làm mất ý nghĩa phòng tránh `null` của `Optional`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 6,
 'Một developer viết:
```java
courses.stream()
    .filter(Course::isPublished)
    .map(Course::getTitle);
```
Nhưng không có gì xảy ra và danh sách không được thu thập. Nguyên nhân là gì?',
 'Stream API hoạt động theo cơ chế **lazy evaluation**. Các thao tác trung gian (`filter`, `map`) chỉ được thực thi khi có một **terminal operation** như `.toList()`, `.collect(...)`, `.forEach(...)` hoặc `.count()`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 7,
 'Phát biểu nào sau đây **ĐÚNG** về Java `record` (dùng cho DTO Request/Response)?',
 '`record` tự động tạo các trường `private final`, constructor chính, getter (không có tiền tố `get`), `equals()`, `hashCode()` và `toString()`, giúp biểu diễn dữ liệu bất biến (immutable) cực gọn. Nó không thể kế thừa lớp khác (`extends`) nhưng vẫn có thể `implements` interface.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 8,
 'Lợi ích chính khi kết hợp **`sealed interface`** với **Pattern Matching cho `switch`** trong Java 21/25 là gì?',
 'Khi danh sách kiểu con (`permits`) là hữu hạn và biết trước, compiler Java sẽ kiểm tra tính **đầy đủ (exhaustiveness)** của `switch` ngay khi biên dịch — nếu sau này bạn thêm kiểu con mới mà quên xử lý nhánh, code sẽ báo lỗi compile thay vì lỗi ngầm lúc chạy.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 9,
 'Trong bộ nhớ JVM, biến cục bộ kiểu nguyên thủy (`int count = 5;`) và tham chiếu tới đối tượng (`Course c = new Course();`) được lưu ở đâu?',
 'Biến cục bộ và tham chiếu (reference) nằm trên **Stack frame** của thread hiện tại; bản thân đối tượng `new Course()` được cấp phát trên vùng nhớ **Heap** (nơi Garbage Collector quản lý).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core'), 10,
 'Virtual Threads (Project Loom) trong Java 21/25 phù hợp **nhất** với loại tác vụ nào?',
 'Virtual Threads rất nhẹ (do JVM lập lịch trên một tập nhỏ platform carrier threads). Khi gặp **I/O blocking** (gọi DB, gọi HTTP API ngoài), virtual thread tự nhả carrier thread để phục vụ request khác. Với tác vụ thuần tính toán CPU-bound, CPU vẫn là nút thắt cổ chai nên Virtual Threads không giúp nhanh hơn.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 1), 'A', 'Vì Java không hỗ trợ từ khóa `extends` trên class.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 1), 'B', 'Vì giúp tách hợp đồng khỏi cài đặt, dễ thay thế/mock khi test và giảm phụ thuộc cứng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 1), 'C', 'Vì Interface luôn chạy nhanh gấp đôi class thường trong JVM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 1), 'D', 'Vì kế thừa không thể dùng chung phương thức `public`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 2), 'A', '`LinkedHashMap<String, Course>`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 2), 'B', '`ArrayList<Course>`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 2), 'C', '`HashSet<String>`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 2), 'D', '`TreeMap<String, Course>`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 3), 'A', 'Giảm một nửa dung lượng RAM của mỗi đối tượng JSON.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 3), 'B', 'Tự động sinh ra bảng tương ứng trong PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 3), 'C', 'Đảm bảo an toàn kiểu lúc biên dịch và loại bỏ ép kiểu thủ công dễ gây `ClassCastException`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 3), 'D', 'Cho phép một class Java kế thừa nhiều class cha cùng lúc.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 4), 'A', '`try { BufferedReader r = open(); } finally { /* bỏ trống */ }`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 4), 'B', '`try (BufferedReader r = Files.newBufferedReader(path)) { return r.readLine(); }`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 4), 'C', '`BufferedReader r = open(); try { r.readLine(); } catch (Exception e) {}`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 4), 'D', '`catch (BufferedReader r = open()) { r.close(); }`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 5), 'A', '`return repo.findBySlug(slug).get();`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 5), 'B', '`return repo.findBySlug(slug).orElse(null).getTitle();`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 5), 'C', '`Optional<Course> c = null; return c.get();`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 5), 'D', '`return repo.findBySlug(slug).orElseThrow(() -> new ResourceNotFoundException("Not found"));`', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 6), 'A', 'Thiếu **terminal operation** như `.toList()` hoặc `.collect(...)` nên stream lazy không chạy.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 6), 'B', 'Method reference `Course::isPublished` không hợp lệ trong `filter()`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 6), 'C', 'Phải gọi `.parallel()` thì stream mới bắt đầu xử lý.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 6), 'D', 'Không thể gọi `map()` ngay sau `filter()`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 7), 'A', 'Các field trong `record` mặc định là có thể thay đổi (`mutable`) bằng setter tự sinh.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 7), 'B', '`record` tự sinh constructor, accessor, `equals`, `hashCode`, `toString` cho dữ liệu bất biến.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 7), 'C', '`record` có thể `extends` bất kỳ class cha nào trong Java.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 7), 'D', '`record` không thể `implements` interface.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 8), 'A', 'Tự động serialize đối tượng thành mã nhị phân nhanh hơn Jackson.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 8), 'B', 'Cho phép tạo vô hạn class con ở các module khác nhau mà không cần khai báo.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 8), 'C', 'Trình biên dịch kiểm tra đã xử lý đầy đủ mọi nhánh kiểu con ngay lúc compile.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 8), 'D', 'Thay thế hoàn toàn nhu cầu dùng câu lệnh `if/else` cho số nguyên.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 9), 'A', 'Biến cục bộ và tham chiếu trên Heap; đối tượng trên Stack.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 9), 'B', 'Tất cả đều nằm trong Metaspace.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 9), 'C', 'Tất cả đều nằm trong CPU L1 Cache.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 9), 'D', 'Biến cục bộ và tham chiếu trên Stack; đối tượng `new Course()` trên Heap.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 10), 'A', 'Các tác vụ **I/O-bound có độ đồng thời cao** (gọi DB, gọi HTTP API, chờ mạng).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 10), 'B', 'Huấn luyện mô hình AI thuần tính toán ma trận nặng CPU.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 10), 'C', 'Nén video 4K bằng vòng lặp số học liên tục không có I/O.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-0-java-core') AND question_order = 10), 'D', 'Thay thế hoàn toàn connection pool và giới hạn của database.', FALSE);


-- ============================================================
-- MODULE 1: Nền tảng & Cơ chế lõi Spring Boot 4.2
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'),
    'exam-module-1-spring-core',
    'EXAM',
    'Bài kiểm tra Mô-đun 1: Nền tảng & Cơ chế lõi Spring Boot 4.2',
    'Kiểm tra hiểu biết về IoC/DI, ApplicationContext, Bean Lifecycle/Scopes, Auto-configuration kiểu module của Boot 4.2, @ConfigurationProperties, Profiles và JSpecify Null Safety.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 1,
 'Vì sao **Constructor Injection** được khuyến nghị thay vì Field Injection (`@Autowired` trực tiếp trên field)?',
 'Constructor Injection giúp dependency bất biến (`final`), đảm bảo object luôn ở trạng thái hợp lệ ngay khi tạo, phát hiện phụ thuộc bắt buộc dễ dàng và cho phép viết unit test thuần Java mà không cần khởi động Spring Context.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 2,
 'Scope mặc định của mọi Spring Bean (`@Service`, `@Repository`, `@Component`) là gì?',
 'Mặc định Spring tạo **1 instance duy nhất cho mỗi `ApplicationContext`** (`singleton`). Do đó tuyệt đối không nên lưu dữ liệu riêng của từng người dùng vào field của `@Service` vì nhiều request sẽ ghi đè lên nhau.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 3,
 'Một developer thêm biến `private String currentUserEmail;` trong class `@Service` để tiện dùng giữa các hàm. Rủi ro nghiêm trọng nhất là gì?',
 'Vì `@Service` là **singleton** dùng chung giữa mọi thread/request đồng thời, User B có thể ghi đè `currentUserEmail` khi User A đang xử lý dở, dẫn đến **lộ hoặc trộn lẫn dữ liệu người dùng (race condition)**.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 4,
 'Điểm mới nổi bật về cấu trúc **Auto-configuration & Starters** trong Spring Boot 4.2 là gì?',
 'Spring Boot 4.2 mô-đun hóa (modularize) auto-configuration thành các artifact nhỏ gọn theo từng công nghệ thay vì gom tất cả vào một jar khổng lồ duy nhất, giúp giảm kích thước, rõ phụ thuộc và hỗ trợ tốt hơn cho AOT/Native.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 5,
 'Làm thế nào để kiểm tra **vì sao** một Auto-configuration class được kích hoạt hoặc bị bỏ qua khi khởi động Spring Boot?',
 'Bật `debug=true` (hoặc `--debug`) sẽ in **Condition Evaluation Report** (Positive matches & Negative matches), cho thấy chính xác điều kiện nào như `@ConditionalOnClass` hay `@ConditionalOnMissingBean` đã khớp hoặc chưa khớp.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 6,
 'Khi cần bind cả một nhóm cấu hình có cấu trúc như `app.jwt.secret`, `app.jwt.access-token-expiration-ms`, cách nào type-safe và dễ validate nhất?',
 '`@ConfigurationProperties(prefix = "app.jwt")` (có thể kết hợp `record` và `@Validated`) giúp gom cấu hình type-safe, hỗ trợ IDE autocomplete và kiểm tra lỗi cấu hình ngay khi ứng dụng khởi động.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 7,
 'Khi cấu hình `application.yml` và `application-prod.yml`, Spring Boot sẽ xử lý thế nào khi kích hoạt profile `prod`?',
 'Spring Boot nạp `application.yml` làm mặc định, sau đó các key trùng trong `application-prod.yml` sẽ **ghi đè (override)** giá trị mặc định, còn các key không có trong `application-prod.yml` vẫn giữ nguyên từ file gốc.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 8,
 'Trong Spring Boot 4 / Spring Framework 7, bộ annotation chuẩn nào được chọn để hỗ trợ **Null Safety**?',
 'Spring Framework 7 và Spring Boot 4 chuẩn hóa sang **JSpecify** (`org.jspecify.annotations.Nullable`, `@NullMarked`), giúp thống nhất kiểm soát nullability giữa compiler/IDE và Kotlin.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 9,
 'Trong vòng đời của một Bean, nếu có `@PostConstruct`, phương thức đó chạy vào thời điểm nào?',
 'Spring khởi tạo Bean → inject các dependency → chạy các `BeanPostProcessor` trước khởi tạo → gọi `@PostConstruct` (khi dependency đã sẵn sàng) → đưa Bean vào phục vụ.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core'), 10,
 'Annotation `@ConditionalOnMissingBean` thường dùng trong Auto-configuration để làm gì?',
 'Nó đảm bảo cơ chế "convention over configuration": chỉ đăng ký bean mặc định nếu lập trình viên **chưa tự khai báo** bean cùng kiểu. Nhờ đó bạn dễ dàng override bean của Spring Boot chỉ bằng cách tự tạo `@Bean`.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 1), 'A', 'Cho phép field `final`, đảm bảo đủ dependency khi khởi tạo và dễ unit test thuần Java.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 1), 'B', 'Vì Field Injection không thể inject interface.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 1), 'C', 'Vì Constructor Injection tự động kích hoạt transaction.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 1), 'D', 'Vì `@Autowired` trên field bị cấm hoàn toàn trong Java 21.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 2), 'A', '`prototype`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 2), 'B', '`request`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 2), 'C', '`singleton`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 2), 'D', '`session`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 3), 'A', 'Ứng dụng sẽ không thể biên dịch.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 3), 'B', 'Nhiều request dùng chung 1 instance singleton nên sẽ ghi đè nhau, gây lộ/trộn dữ liệu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 3), 'C', 'Spring tự động xóa biến sau mỗi 10 giây.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 3), 'D', 'Biến `String` sẽ không thể lưu trong Heap.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 4), 'A', 'Loại bỏ hoàn toàn khái niệm Starter trong Maven.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 4), 'B', 'Gom toàn bộ Spring Web, JPA, Security vào 1 file jar duy nhất.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 4), 'C', 'Bắt buộc mọi dự án phải viết lại cấu hình XML.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 4), 'D', 'Chia nhỏ (modularize) auto-configuration thành từng module riêng biệt rõ ràng, gọn nhẹ.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 5), 'A', 'Bật `debug=true` để xem **Condition Evaluation Report**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 5), 'B', 'Thêm `@EnableScheduling` vào class main.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 5), 'C', 'Xóa file `pom.xml` rồi chạy lại.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 5), 'D', 'Đổi tên package sang `com.default`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 6), 'A', 'Đọc file `application.yml` thủ công bằng `FileInputStream`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 6), 'B', 'Dùng `@ConfigurationProperties(prefix = "app.jwt")` (có thể kết hợp `record` & validation).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 6), 'C', 'Hard-code trực tiếp trong `@RestController`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 6), 'D', 'Tạo biến `public static` trong `Application.java`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 7), 'A', 'Bỏ qua hoàn toàn `application.yml` và chỉ đọc `application-prod.yml`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 7), 'B', 'Báo lỗi xung đột key khi cả 2 file cùng tồn tại.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 7), 'C', 'Nạp `application.yml` trước, sau đó các key trong `application-prod.yml` ghi đè lên giá trị mặc định.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 7), 'D', 'Nối chuỗi giá trị của 2 file lại với nhau.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 8), 'A', '`javax.validation.NotNull`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 8), 'B', '`lombok.NonNull`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 8), 'C', '`java.lang.Nullable`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 8), 'D', '**JSpecify** (`@NullMarked`, `@Nullable`)', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 9), 'A', 'Ngay **sau khi dependency đã được inject** vào Bean.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 9), 'B', 'Trước khi constructor của Bean chạy.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 9), 'C', 'Chỉ khi ứng dụng nhận tín hiệu tắt (shutdown).', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 9), 'D', 'Mỗi lần có một HTTP GET request mới.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 10), 'A', 'Xóa bean của developer nếu trùng tên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 10), 'B', 'Chỉ tạo bean mặc định khi lập trình viên **chưa tự định nghĩa** bean tương ứng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 10), 'C', 'Bắt buộc chạy trên Java 25.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-1-spring-core') AND question_order = 10), 'D', 'Tự động tạo bản sao `prototype` khi không tìm thấy bean.', FALSE);


-- ============================================================
-- MODULE 2: Thiết kế RESTful API hiện đại
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'),
    'exam-module-2-rest-api',
    'EXAM',
    'Bài kiểm tra Mô-đun 2: Thiết kế RESTful API hiện đại',
    'Kiểm tra luồng DispatcherServlet, tách Entity/DTO record, Jakarta Validation 3.1, ProblemDetail (RFC 9457), API Versioning gốc trên Boot 4.2, RestClient/@HttpExchange và OpenAPI 3.1.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 1,
 'Trong Spring MVC, thành phần trung tâm đóng vai trò **Front Controller** tiếp nhận mọi HTTP request rồi điều phối tới Controller tương ứng là gì?',
 '`DispatcherServlet` nhận mọi request, hỏi `HandlerMapping` để tìm đúng method controller, gọi qua `HandlerAdapter`, áp dụng message converter (`Jackson`) để trả về JSON response.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 2,
 'Rủi ro bảo mật nào dễ xảy ra nhất khi trả thẳng JPA `@Entity` (ví dụ `User`) từ Controller ra JSON thay vì map sang DTO `record`?',
 'Trả trực tiếp `@Entity` dễ làm **rò rỉ trường nhạy cảm** (như `passwordHash`), gây lỗi vòng lặp serialize quan hệ hai chiều, kích hoạt lazy-loading ngoài ý muốn hoặc cho phép mass-assignment khi nhận trực tiếp Entity ở request body.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 3,
 'Để Spring Boot tự động kích hoạt kiểm tra `@NotBlank`, `@Email` trên tham số DTO của endpoint POST, bạn cần đặt annotation nào trước `@RequestBody`?',
 'Đặt `@Valid` (hoặc `@Validated`) trước `@RequestBody LoginRequest request`. Nếu vi phạm, Spring ném `MethodArgumentNotValidException` để `@RestControllerAdvice` xử lý trả HTTP 400.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 4,
 'Chuẩn **`ProblemDetail` (RFC 9457)** trong Spring Framework / Boot giúp giải quyết vấn đề gì?',
 'Nó chuẩn hóa JSON phản hồi lỗi HTTP với các trường nhất quán (`type`, `title`, `status`, `detail`, `instance`) trên toàn bộ API thay vì mỗi developer tự đặt một format lỗi khác nhau.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 5,
 'Khi xử lý lỗi bằng `@RestControllerAdvice` và không tìm thấy tài nguyên (ví dụ `/courses/khong-ton-tai`), mã trạng thái HTTP đúng chuẩn REST là gì?',
 '`404 Not Found` thể hiện chính xác tài nguyên không tồn tại. `500` dành cho lỗi hệ thống bất ngờ, `200` gây hiểu nhầm cho client, `401` dành cho chưa xác thực.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 6,
 'Điểm mới đáng chú ý về **API Versioning** trong Spring Boot 4.2 / Spring Framework 7 là gì?',
 'Spring Framework 7 hỗ trợ **API Versioning gốc (first-class)** ngay trên `@RequestMapping(version = "1.0")` (theo header, query param, media type hoặc path segment) thay vì phải tự chép đường dẫn/filter thủ công.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 7,
 'HTTP method nào mang tính **idempotent** (gọi 1 lần hay nhiều lần liên tiếp vẫn cho cùng trạng thái tài nguyên trên server)?',
 '`PUT` (và `GET`, `DELETE`) là idempotent về mặt ngữ nghĩa REST. `POST` tạo mới tài nguyên mỗi lần gọi nên không idempotent nếu không có idempotency key.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 8,
 'Trong Spring Boot 4.2, để gọi đồng bộ (synchronous) một REST API bên ngoài với cú pháp fluent hiện đại thay thế cho `RestTemplate` cũ, bạn nên dùng gì?',
 '`RestClient` là HTTP client đồng bộ hiện đại với fluent API sạch sẽ; nếu muốn gọi theo kiểu khai báo interface (declarative), bạn có thể kết hợp với **`@HttpExchange`**.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 9,
 'Lợi ích chính của **`@HttpExchange`** (HTTP Interface Client) là gì?',
 'Bạn chỉ cần khai báo một Java interface với `@GetExchange`/`@PostExchange`; Spring tự sinh proxy gọi HTTP qua `RestClient` hoặc `WebClient`, giảm boilerplate code.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api'), 10,
 'Khi tài liệu hóa API với **OpenAPI 3.1 / Swagger UI (springdoc)**, nên làm gì đối với JWT hoặc lỗi?',
 'Khai báo `@SecurityRequirement` (cho endpoint cần token) và `@Operation` / `@ApiResponse` mô tả rõ ý nghĩa từng endpoint và status code để frontend/partner tích hợp chính xác.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 1), 'A', '`EntityManager`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 1), 'B', '`DispatcherServlet`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 1), 'C', '`FlywayMigrator`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 1), 'D', '`JdbcTemplate`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 2), 'A', 'Rò rỉ trường nhạy cảm (như `passwordHash`), lỗi vòng lặp JSON và gắn chặt schema DB với API.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 2), 'B', 'Trình duyệt không đọc được chữ viết hoa trong JSON.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 2), 'C', 'Spring MVC không cho phép dùng `ResponseEntity` với Entity.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 2), 'D', 'Database tự động drop cột không được serialize.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 3), 'A', '`@Transactional`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 3), 'B', '`@ResponseBody`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 3), 'C', '`@Valid`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 3), 'D', '`@Nullable`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 4), 'A', 'Tự động tăng tốc độ truy vấn SQL gấp 3 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 4), 'B', 'Thay thế hoàn toàn file log của ứng dụng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 4), 'C', 'Mã hóa toàn bộ JSON trả về thay cho HTTPS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 4), 'D', 'Chuẩn hóa cấu trúc JSON báo lỗi HTTP (`type`, `title`, `status`, `detail`, `instance`) toàn hệ thống.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 5), 'A', '`404 Not Found`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 5), 'B', '`200 OK` kèm body rỗng', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 5), 'C', '`500 Internal Server Error`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 5), 'D', '`302 Found`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 6), 'A', 'Chỉ hỗ trợ duy nhất phiên bản `v1` cố định.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 6), 'B', 'Hỗ trợ khai báo `version` gốc trực tiếp trên `@RequestMapping` (header/query/path/media type).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 6), 'C', 'Bắt buộc tạo một project Spring Boot mới cho mỗi phiên bản API.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 6), 'D', 'Chỉ hỗ trợ versioning qua SOAP XML.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 7), 'A', '`POST` (tạo đơn hàng mới không có idempotency key)', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 7), 'B', 'Cả `POST` và `CONNECT` luôn tạo kết quả giống hệt nhau', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 7), 'C', '`PUT` (cập nhật toàn bộ tài nguyên xác định theo ID)', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 7), 'D', 'Không có HTTP method nào idempotent.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 8), 'A', '`HttpURLConnection` viết tay', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 8), 'B', '`Socket` TCP thô', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 8), 'C', '`JDBCTemplate`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 8), 'D', '`RestClient` (hoặc khai báo bằng `@HttpExchange`)', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 9), 'A', 'Khai báo interface Java với `@GetExchange`/`@PostExchange` để Spring tự sinh proxy gọi HTTP gọn gàng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 9), 'B', 'Biến database table thành REST endpoint không cần bảo mật.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 9), 'C', 'Thay thế giao thức HTTPS bằng UDP.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 9), 'D', 'Lưu cache vĩnh viễn trên ổ cứng server.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 10), 'A', 'Ghi mật khẩu thật của admin vào mô tả API để tester dễ đăng nhập.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 10), 'B', 'Gắn `@SecurityRequirement`, `@Operation` rõ ràng cho endpoint cần xác thực và mô tả mã lỗi.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 10), 'C', 'Ẩn toàn bộ response schema khỏi frontend.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-2-rest-api') AND question_order = 10), 'D', 'Gộp tất cả endpoint vào 1 đường dẫn `/api` duy nhất.', FALSE);


-- ============================================================
-- MODULE 3: Dữ liệu & Tối ưu JPA/SQL
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'),
    'exam-module-3-jpa-sql',
    'EXAM',
    'Bài kiểm tra Mô-đun 3: Dữ liệu & Tối ưu JPA/SQL',
    'Kiểm tra kiến thức về Persistence Context, dirty checking, phòng chống N+1 query, JPA Specification, Transaction/Optimistic Locking và database migration với Flyway.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 1,
 'Vì sao bên trong một method có `@Transactional`, bạn chỉ gọi `course.setTitle("Mới");` mà không gọi `repo.save(course)` nhưng dữ liệu trong DB vẫn tự cập nhật khi commit?',
 'Entity đang ở trạng thái **managed** trong **Persistence Context** (first-level cache). Khi flush/commit, Hibernate thực hiện **dirty checking** (so sánh với snapshot ban đầu) và tự sinh câu lệnh `UPDATE`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 2,
 'Lỗi **N+1 Query** xảy ra trong tình huống nào?',
 'Bạn chạy 1 query lấy N bản ghi cha (ví dụ 50 `Course`), sau đó trong vòng lặp truy cập quan hệ lazy `course.getLessons()` khiến Hibernate bắn thêm N câu `SELECT` riêng lẻ (tổng cộng 51 query).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 3,
 'Cách **chuẩn và an toàn nhất** để triệt tiêu N+1 cho một màn hình cụ thể cần lấy `Course` kèm `lessons` là gì?',
 'Dùng **`JOIN FETCH`** trong JPQL hoặc **`@EntityGraph`** đúng tại query của use-case đó thay vì đổi toàn cục sang `FetchType.EAGER` (vì `EAGER` làm nặng cả những API không cần dữ liệu con).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 4,
 'Khi xây dựng bộ lọc tìm kiếm động có nhiều điều kiện tùy chọn (`level`, `keyword`, `minHours`, ...), công cụ nào của Spring Data JPA giúp ghép điều kiện type-safe, sạch sẽ?',
 '**JPA Specification** (`JpaSpecificationExecutor`) cho phép ghép động các `Predicate` theo từng điều kiện `!= null` thay vì viết hàng chục derived method hoặc nối chuỗi SQL dễ lỗi.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 5,
 'Vì sao đặt `@Transactional(readOnly = true)` ở mức class service cho các hàm chỉ đọc là thói quen tốt?',
 'Hibernate bỏ qua theo dõi dirty checking snapshot (tiết kiệm RAM/CPU), tránh flush ngoài ý muốn và một số driver/DB có thể tối ưu định tuyến query sang read replica.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 6,
 'Một developer gọi `this.updateInternal()` (có `@Transactional`) từ một method **không có** `@Transactional` trong **cùng một class**. Điều gì xảy ra?',
 'Đây là bẫy **self-invocation**. `@Transactional` hoạt động thông qua Spring **Proxy**; lời gọi `this.` đi thẳng trong instance thật mà không đi qua proxy nên transaction mới **không** được tạo ra.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 7,
 '**Optimistic Locking** trong JPA giải quyết bài toán gì và dùng annotation nào?',
 'Dùng **`@Version`** (thường là `Integer` hoặc `Long`). Khi 2 request cùng đọc bản ghi version=1 và cùng cập nhật, người ghi sau sẽ thấy version trong DB đã thành 2 nên Hibernate ném `OptimisticLockException` thay vì ghi đè âm thầm (lost update).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 8,
 'Tại sao trên môi trường **production** bạn nên đặt `spring.jpa.hibernate.ddl-auto: validate` thay vì `update` hay `create-drop`?',
 '`create-drop` xóa sạch dữ liệu khi tắt app; `update` không xóa cột cũ, có thể tạo index/constraint sai hoặc lock bảng trên DB lớn. `validate` chỉ kiểm tra Entity khớp schema, còn việc đổi schema do **Flyway** quản lý có kiểm soát.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 9,
 'Quy tắc vàng khi làm việc với file migration của **Flyway** đã chạy trên môi trường dùng chung/production là gì?',
 'Migration đã apply là **bất biến (immutable)**. Không sửa nội dung file `V1__...sql` cũ (sẽ gây lệch checksum); luôn tạo một file mới tăng số phiên bản (ví dụ `V33__...sql`).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql'), 10,
 'Cần lưu ý gì về cấu hình `spring.jpa.open-in-view: false` trong dự án Spring Boot hiện đại?',
 'Tắt OSIV (`open-in-view: false`) giúp đóng DB connection sớm ngay sau khi rời tầng Service, tránh giữ connection suốt quá trình render JSON và phát hiện sớm lỗi `LazyInitializationException` khi quên fetch dữ liệu.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 1), 'A', 'Do **dirty checking** của Hibernate đối với Entity đang ở trạng thái managed trong Persistence Context.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 1), 'B', 'Do method `setTitle()` tự mở kết nối JDBC và chạy `UPDATE` ngay lập tức.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 1), 'C', 'Do `@RestController` tự quét lại toàn bộ RAM sau mỗi giây.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 1), 'D', 'Do Java String là immutable.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 2), 'A', 'Khi database bị đầy ổ cứng và không tạo thêm được bảng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 2), 'B', 'Chạy 1 query lấy N bản ghi cha rồi duyệt truy cập quan hệ lazy làm phát sinh thêm N query con.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 2), 'C', 'Khi câu lệnh `INSERT` có quá 1 cột khóa ngoại.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 2), 'D', 'Khi đặt quá nhiều index trên cùng một bảng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 3), 'A', 'Đổi tất cả quan hệ trong toàn bộ Entity sang `FetchType.EAGER`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 3), 'B', 'Thêm `Thread.sleep(10)` trong vòng lặp.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 3), 'C', 'Dùng `JOIN FETCH` hoặc `@EntityGraph` đúng tại query cần lấy kèm dữ liệu con.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 3), 'D', 'Xóa khóa ngoại giữa 2 bảng trong PostgreSQL.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 4), 'A', 'Nối chuỗi JSON trực tiếp vào native SQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 4), 'B', 'Gọi `findAll()` rồi lọc bằng Java `for` trên toàn bộ bảng 1 triệu dòng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 4), 'C', 'Tạo 2^N derived query method cho mọi tổ hợp.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 4), 'D', '**JPA Specification** (`JpaSpecificationExecutor`) ghép `Predicate` động type-safe.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 5), 'A', 'Bỏ qua dirty checking không cần thiết, tránh flush nhầm và hỗ trợ tối ưu read-only ở tầng DB.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 5), 'B', 'Biến mọi bảng PostgreSQL thành chỉ đọc vĩnh viễn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 5), 'C', 'Bỏ qua kiểm tra đăng nhập Spring Security.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 5), 'D', 'Tự động lưu kết quả query vào Redis.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 6), 'A', 'Spring tự động tách sang thread mới để chạy transaction.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 6), 'B', 'Do gọi `this.` bỏ qua Spring Proxy nên `@Transactional` trên `updateInternal()` **không** có hiệu lực.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 6), 'C', 'Code không biên dịch được trong Java 21.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 6), 'D', 'Database sẽ tự nâng cấp lên Serializable isolation.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 7), 'A', '`@GeneratedValue` — khóa bảng vĩnh viễn trước khi đọc.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 7), 'B', '`@Transient` — bỏ qua cột không lưu xuống DB.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 7), 'C', '`@Version` — phát hiện xung đột ghi đè đồng thời (lost update) mà không giữ lock lâu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 7), 'D', '`@Lob` — nén dữ liệu văn bản dài.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 8), 'A', 'Để Hibernate tự xóa và tạo lại bảng mỗi lần deploy.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 8), 'B', 'Để bỏ qua hoàn toàn Flyway.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 8), 'C', 'Để cho phép Entity và DB lệch kiểu dữ liệu thoải mái.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 8), 'D', 'Chỉ kiểm tra Entity khớp schema DB, tránh rủi ro mất dữ liệu và để Flyway quản lý migration.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 9), 'A', 'Không sửa file migration cũ đã chạy; luôn tạo file migration mới với số version tiếp theo.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 9), 'B', 'Gộp tất cả thay đổi DB vào lại file `V1__init.sql` mỗi tuần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 9), 'C', 'Xóa bảng `flyway_schema_history` trước mỗi lần deploy.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 9), 'D', 'Đặt tên file ngẫu nhiên không cần version.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 10), 'A', 'Giữ DB connection mở mãi mãi cho đến khi user đóng trình duyệt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 10), 'B', 'Trả DB connection về pool sớm sau tầng Service và tránh query lazy ngoài ý muốn ở Controller.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 10), 'C', 'Tắt toàn bộ tính năng transaction của Spring.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-3-jpa-sql') AND question_order = 10), 'D', 'Tự động convert JPQL sang SQLite.', FALSE);


-- ============================================================
-- MODULE 4: Bảo mật với Spring Security 7
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'),
    'exam-module-4-security-7',
    'EXAM',
    'Bài kiểm tra Mô-đun 4: Bảo mật với Spring Security 7',
    'Đánh giá kiến thức về SecurityFilterChain Lambda DSL, BCrypt & RBAC, JWT & Refresh Token, OAuth2/OIDC với PKCE mặc định, MFA gốc và bảo vệ CORS/CSRF cho SPA.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 1,
 'Trong **Spring Security 7**, cách cấu hình `HttpSecurity` hợp lệ và bắt buộc là gì?',
 'Spring Security 7 loại bỏ hoàn toàn kiểu nối chuỗi cũ `and()`, `authorizeRequests()` và `AntPathRequestMatcher`; thay vào đó dùng **Lambda DSL** và `authorizeHttpRequests(...)`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 2,
 'Request HTTP đi qua lớp nào **trước khi** chạm tới `@RestController` để thực hiện xác thực JWT và kiểm tra quyền?',
 '**`SecurityFilterChain`** (chuỗi servlet filters nằm trước `DispatcherServlet`). Nhờ vậy request không hợp lệ bị chặn sớm với 401/403 trước khi chạy logic Controller/Service.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 3,
 'Vì sao mật khẩu người dùng phải băm bằng **`BCryptPasswordEncoder`** (hoặc Argon2) thay vì `SHA-256` thường hay mã hóa 2 chiều?',
 'Mật khẩu cần hàm băm 1 chiều **có salt ngẫu nhiên và cố tình chậm (cost factor)** để chống brute-force và rainbow table. `SHA-256` quá nhanh nên kẻ tấn công thử hàng tỷ mật khẩu/giây.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 4,
 'Sự khác biệt đúng giữa HTTP **`401 Unauthorized`** và **`403 Forbidden`** trong Spring Security là gì?',
 '**401** nghĩa là **chưa xác thực** (thiếu/sai/hết hạn token). **403** nghĩa là **đã xác thực** danh tính thành công nhưng không đủ quyền (role/authority) truy cập tài nguyên đó.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 5,
 'Tại sao không nên đặt thời gian sống của **JWT Access Token** là 30 ngày mà nên dùng Access Token ngắn (10–15 phút) kèm **Refresh Token**?',
 'JWT là stateless nên rất khó thu hồi tức thì nếu bị lộ. Access Token ngắn hạn thu hẹp cửa sổ rủi ro, còn Refresh Token (lưu DB/hash trong `HttpOnly` cookie) cho phép **thu hồi (revoke)** hoặc xoay vòng (rotate) an toàn.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 6,
 'Cách lưu trữ Refresh Token an toàn **nhất** phía trình duyệt cho ứng dụng React SPA là gì?',
 'Cookie với cờ **`HttpOnly`** (JavaScript không đọc được → giảm rủi ro XSS), **`Secure`** (chỉ gửi qua HTTPS) và **`SameSite=Lax/Strict`** (chống CSRF cơ bản).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 7,
 'Trong luồng **OAuth2 Authorization Code Flow** hiện đại (Spring Security 7), **PKCE** giúp chống lại tấn công nào?',
 'PKCE (`code_verifier` & `code_challenge`) ngăn kẻ tấn công đánh cắp **authorization code** trên đường redirect rồi đem đổi lấy access token.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 8,
 'Tính năng mới về **Multi-Factor Authentication (MFA)** trong Spring Security 7 là gì?',
 'Spring Security 7 hỗ trợ MFA gốc (native MFA) thông qua cơ chế **`FactorGrantedAuthority`** và các matcher/rule kiểm tra người dùng đã hoàn tất đủ các yếu tố xác thực (mật khẩu + OTP/passkey...).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 9,
 'Trong cấu hình CORS khi Frontend gửi kèm `HttpOnly` cookie (`withCredentials: true`), cấu hình nào là **SAI và bị trình duyệt chặn**?',
 'Khi `allowCredentials(true)`, trình duyệt **cấm** header `Access-Control-Allow-Origin: *`. Phải khai báo rõ origin cụ thể (ví dụ `http://localhost:5173`) hoặc `allowedOriginPatterns`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7'), 10,
 'Trong mô hình `SessionCreationPolicy.STATELESS` dùng JWT Bearer header (không dựa vào session cookie để gọi API nghiệp vụ), vì sao nhiều REST API tắt CSRF hoặc dùng `csrf.spa()` khi có cookie?',
 'CSRF lợi dụng việc trình duyệt tự gửi cookie kèm request cross-site. Nếu xác thực dựa hoàn toàn vào header `Authorization: Bearer ...` thì trình duyệt không tự đính kèm nên miễn nhiễm CSRF; còn nếu xác thực bằng session/cookie cho SPA thì bật `csrf.spa()`.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 1), 'A', 'Kế thừa `WebSecurityConfigurerAdapter` và nối `.and()`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 1), 'B', 'Khai báo `@Bean SecurityFilterChain` dùng **Lambda DSL** và `authorizeHttpRequests(...)`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 1), 'C', 'Dùng `authorizeRequests()` kết hợp `AntPathRequestMatcher`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 1), 'D', 'Viết annotation `@SecurityRule` trong `application.yml`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 2), 'A', '`SecurityFilterChain` (chuỗi Servlet Filter).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 2), 'B', 'Tầng `@Repository` JPA.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 2), 'C', 'Bộ máy Flyway Migration.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 2), 'D', 'Jackson ObjectMapper sau khi serialize response.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 3), 'A', 'Để khi quên mật khẩu hệ thống có thể giải mã gửi lại mật khẩu gốc.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 3), 'B', 'Vì `BCrypt` nén mật khẩu thành đúng 4 ký tự.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 3), 'C', 'Vì `BCrypt` có salt ngẫu nhiên và tốc độ tính toán chậm có kiểm soát để chống brute-force.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 3), 'D', 'Vì `SHA-256` không chạy được trên Linux.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 4), 'A', 'Hai mã hoàn toàn giống nhau và dùng thay thế nhau tùy thích.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 4), 'B', '`401` là không tìm thấy URL; `403` là lỗi server.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 4), 'C', '`401` là đã đăng nhập nhưng sai role; `403` là chưa đăng nhập.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 4), 'D', '`401` là chưa xác thực (hoặc token hết hạn); `403` là đã xác thực nhưng không đủ quyền.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 5), 'A', 'Thu hẹp rủi ro khi lộ Access Token vì JWT stateless khó thu hồi ngay; Refresh Token cho phép revoke/rotate.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 5), 'B', 'JWT không thể lưu trường `exp` lớn hơn 24 giờ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 5), 'C', 'Trình duyệt tự động xóa JWT sau đúng 30 phút.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 5), 'D', 'Refresh Token giúp bỏ qua bước kiểm tra mật khẩu khi đăng ký tài khoản mới.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 6), 'A', 'Lưu dạng plain text trong URL query string `?token=...`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 6), 'B', 'Cookie `HttpOnly`, `Secure` và `SameSite` phù hợp.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 6), 'C', 'Ghi vào biến toàn cục `window.refreshToken`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 6), 'D', 'Lưu vào `localStorage` không mã hóa và share qua header Referer.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 7), 'A', 'Tấn công SQL Injection vào bảng `users`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 7), 'B', 'Tấn công DDoS tầng mạng TCP.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 7), 'C', 'Tấn công đánh cắp **authorization code** trên bước redirect để đổi lấy token.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 7), 'D', 'Lỗi định dạng JSON trả về từ Controller.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 8), 'A', 'Loại bỏ hoàn toàn đăng nhập bằng mật khẩu.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 8), 'B', 'Chỉ hỗ trợ duy nhất SMS OTP qua nhà mạng Mỹ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 8), 'C', 'Không tương thích với OAuth2.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 8), 'D', 'Hỗ trợ MFA gốc tích hợp qua `FactorGrantedAuthority`.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 9), 'A', 'Kết hợp `allowCredentials(true)` với `Access-Control-Allow-Origin: *`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 9), 'B', 'Cấu hình cụ thể `allowedOriginPatterns` là `http://localhost:5173`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 9), 'C', 'Cho phép method `OPTIONS` đi qua preflight.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 9), 'D', 'Đặt `maxAge(3600L)` để cache kết quả preflight.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 10), 'A', 'Vì Bearer token không thể bị đánh cắp trong mọi tình huống.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 10), 'B', 'CSRF chỉ nhắm vào cookie được trình duyệt tự đính kèm; dùng Bearer header thuần thì không tự gửi, còn dùng cookie SPA thì bật `csrf.spa()`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 10), 'C', 'Vì `STATELESS` tự động mã hóa URL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-4-security-7') AND question_order = 10), 'D', 'Vì CSRF không tồn tại trên giao thức HTTPS.', FALSE);


-- ============================================================
-- MODULE 5: Kiểm thử tự động hiện đại (JUnit 6 & Testcontainers 2.0)
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'),
    'exam-module-5-testing',
    'EXAM',
    'Bài kiểm tra Mô-đun 5: Kiểm thử tự động hiện đại',
    'Kiểm tra kiến thức về Test Pyramid, JUnit 6, Slice Testing với @MockitoBean, RestTestClient, Testcontainers 2.0 với @ServiceConnection và Context Caching/Pausing.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 1,
 'Theo chiến lược **Test Pyramid**, loại test nào nên chiếm **số lượng lớn nhất** để giữ tốc độ phản hồi nhanh?',
 '**Unit tests** chạy cực nhanh (vài mili giây, không khởi động Spring Context hay Docker) nên chiếm đáy rộng nhất của kim tự tháp; Integration và E2E tests ít hơn nhưng bao phủ luồng quan trọng.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 2,
 'Trong Spring Boot 4.2, annotation nào **thay thế** `@MockBean` cũ khi giả lập bean trong slice/integration test?',
 'Spring Boot 3.4+/4.2 chuẩn hóa dùng **`@MockitoBean`** (và `@MockitoSpyBean`) thay cho `@MockBean` đã bị deprecated/loại bỏ.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 3,
 'Khi chỉ muốn kiểm tra tầng Controller (mapping URL, validation, JSON serialization, mã lỗi) mà **không** cần nạp JPA Repository hay kết nối DB thật, nên dùng slice test nào?',
 '`@WebMvcTest` chỉ nạp lớp web (Controller, ControllerAdvice, Filter, Jackson), giúp test chạy nhanh gấp nhiều lần `@SpringBootTest`.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 4,
 'Trong Spring Boot 4.2, client kiểm thử mới hợp nhất trải nghiệm test HTTP (thay vì phải nhớ tách biệt `MockMvc` / `TestRestTemplate` / `WebTestClient`) là gì?',
 '**`RestTestClient`** cung cấp API nhất quán để test cả Controller cô lập (mock servlet) lẫn server đang chạy thật qua port ngẫu nhiên.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 5,
 'Vì sao **Testcontainers** với PostgreSQL thật đáng tin hơn H2 in-memory cho một số kiểm thử repository/migration?',
 'Dù H2 nhanh, có những khác biệt về cú pháp SQL, kiểu dữ liệu (`JSONB`, `ARRAY`), index hoặc behavior khóa của PostgreSQL mà H2 `MODE=PostgreSQL` không mô phỏng hoàn toàn 100%.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 6,
 'Annotation `@ServiceConnection` trong Spring Boot Testcontainers giúp loại bỏ boilerplate nào?',
 'Thay vì phải tự viết `@DynamicPropertySource` map thủ công `spring.datasource.url`, `username`, `password`, chỉ cần gắn `@ServiceConnection` trên `@Container` — Spring Boot tự động kết nối.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 7,
 'Khi các test class trong dự án chạy rất chậm vì Spring cứ liên tục khởi động lại `ApplicationContext` hàng chục lần, nguyên nhân thường gặp nhất là gì?',
 'Spring Test **Context Caching** chỉ tái sử dụng context khi cấu hình cache key giống hệt nhau. Việc thay đổi `@ActiveProfiles`, `@TestPropertySource`, hoặc khai báo `@MockitoBean` khác nhau giữa nhiều test class tạo ra nhiều context riêng biệt.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 8,
 'Tính năng **Context Pausing** trong Spring Framework 7 giúp tối ưu bộ test lớn như thế nào?',
 'Khi số lượng cached context tăng lên và các context cũ tạm không dùng, Spring có thể **tạm dừng (pause)** các bean vòng đời (như listener/scheduler) để giảm chiếm dụng tài nguyên và chỉ resume khi cần dùng lại.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 9,
 'Trong kiểm thử với JUnit 6, khi nào nên dùng `@ParameterizedTest`?',
 'Khi bạn muốn chạy **cùng một logic assertion** với nhiều bộ dữ liệu đầu vào/kỳ vọng (ví dụ test hàm validate email, tính % điểm, các edge case null/empty) mà không copy-paste nhiều `@Test` trùng lặp.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing'), 10,
 'Hành động nào nên **TRÁNH** khi viết unit/integration test?',
 'Mock chính class đang kiểm thử (System Under Test), viết test phụ thuộc thứ tự chạy hoặc chia sẻ dữ liệu bẩn giữa các test làm suite bị flaky (lúc pass lúc fail).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 1), 'A', '**Unit test** (chạy thuần Java, nhanh, cô lập logic nghiệp vụ).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 1), 'B', 'Manual test bấm tay trên giao diện production.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 1), 'C', 'End-to-End test chạy trình duyệt thật cho mọi nhánh `if/else`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 1), 'D', 'Stress test 10.000 user đồng thời mỗi lần commit.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 2), 'A', '`@FakeService`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 2), 'B', '`@MockitoBean`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 2), 'C', '`@StubComponent`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 2), 'D', '`@InjectMocksBean`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 3), 'A', '`@DataJpaTest`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 3), 'B', '`@SpringBootTest(webEnvironment = DEFINED_PORT)`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 3), 'C', '`@WebMvcTest`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 3), 'D', '`@EnableBatchProcessing`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 4), 'A', '`SeleniumClient`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 4), 'B', '`CurlRunner`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 4), 'C', '`HttpUnitLegacy`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 4), 'D', '`RestTestClient`', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 5), 'A', 'Chạy bằng đúng engine PostgreSQL thật nên bắt được khác biệt SQL, kiểu dữ liệu và migration.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 5), 'B', 'Testcontainers không cần cài Docker trên máy dev hay CI.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 5), 'C', 'Testcontainers luôn khởi động nhanh hơn H2 100 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 5), 'D', 'H2 không hỗ trợ lệnh `SELECT`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 6), 'A', 'Tự động viết unit test bằng AI.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 6), 'B', 'Tự động cấu hình JDBC URL/credentials từ container thay cho `@DynamicPropertySource` thủ công.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 6), 'C', 'Tự động đẩy image lên Docker Hub.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 6), 'D', 'Thay thế hoàn toàn annotation `@Test`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 7), 'A', 'Tên class test có chứa số.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 7), 'B', 'Dùng `assertEquals` thay vì `assertTrue`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 7), 'C', 'Mỗi test class dùng cấu hình/profile/`@MockitoBean` khác nhau làm phá vỡ **Context Caching**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 7), 'D', 'Có quá nhiều comment trong file test.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 8), 'A', 'Xóa bớt file test cũ cho nhẹ ổ cứng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 8), 'B', 'Tự động bỏ qua các test đang fail.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 8), 'C', 'Chạy tất cả test trên 1 CPU duy nhất.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 8), 'D', 'Tạm dừng (pause) các lifecycle bean trong context cache không hoạt động để tiết kiệm tài nguyên.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 9), 'A', 'Khi cần kiểm tra cùng một logic với nhiều bộ dữ liệu đầu vào/kỳ vọng (edge cases).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 9), 'B', 'Khi muốn tắt hoàn toàn Spring Security.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 9), 'C', 'Khi chỉ có đúng 1 trường hợp cố định không tham số.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 9), 'D', 'Để kết nối tới database production.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 10), 'A', 'Đặt tên test mô tả rõ hành vi mong đợi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 10), 'B', 'Để các test phụ thuộc thứ tự chạy và chia sẻ trạng thái bẩn gây flaky test.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 10), 'C', 'Kiểm tra cả happy path và error path.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-5-testing') AND question_order = 10), 'D', 'Tách biệt dữ liệu test rõ ràng.', FALSE);


-- ============================================================
-- MODULE 6: Production, Vận hành & Mở rộng
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'),
    'exam-module-6-production',
    'EXAM',
    'Bài kiểm tra Mô-đun 6: Production, Vận hành & Mở rộng',
    'Đánh giá kiến thức về Actuator, Micrometer 2, OpenTelemetry, Redis caching & invalidation, messaging bất đồng bộ Kafka/RabbitMQ, Buildpacks, AOT Cache và định hướng Spring AI.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 1,
 'Ba trụ cột quan sát hệ thống (**Observability**) thường dùng với Actuator, Micrometer 2 và OpenTelemetry là gì?',
 'Ba trụ cột gồm **Logs** (nhật ký sự kiện có cấu trúc), **Metrics** (số liệu đo lường: CPU, RPS, p99 latency) và **Distributed Traces** (lần vết 1 request đi qua nhiều service bằng traceId).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 2,
 'Sự khác biệt giữa **Liveness probe** và **Readiness probe** trên Kubernetes/Actuator là gì?',
 'Liveness kiểm tra app còn "sống" không (fail → restart pod). Readiness kiểm tra app đã sẵn sàng nhận traffic chưa (ví dụ DB sẵn sàng chưa; fail → tạm rút khỏi load balancer, chưa cần restart).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 3,
 'Khi dùng `@Cacheable(cacheNames = "courses", key = "#slug", sync = true)` với Redis/Cache, tùy chọn **`sync = true`** giúp giảm rủi ro nào?',
 'Nó giúp hạn chế **cache stampede (thundering herd)** ở mức một node: khi key vừa hết hạn và nhiều request ập tới cùng lúc, chỉ 1 thread nạp từ DB và populate cache thay vì tất cả cùng đánh sập DB.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 4,
 'Trong chiến lược **Cache-Aside**, khi một admin cập nhật thông tin khóa học trong DB, bạn nên làm gì để tránh trả dữ liệu cũ (stale data)?',
 'Ghi cập nhật vào DB thành công rồi **evict/xóa key cache tương ứng** (`@CacheEvict`) — và vẫn đặt TTL hợp lý làm lưới an toàn nếu bước xóa cache tạm lỗi.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 5,
 'Tại sao nên đẩy tác vụ gửi email chúc mừng và tạo PDF chứng chỉ sang **Kafka/RabbitMQ** thay vì gọi đồng bộ trong transaction hoàn thành khóa học?',
 'Tách bất đồng bộ giúp API phản hồi nhanh cho người dùng, tránh lỗi email server làm rollback luôn kết quả học tập, đồng thời dễ retry có kiểm soát khi dịch vụ ngoài chập chờn.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 6,
 'Vì sao **Consumer** đọc message từ Kafka/RabbitMQ bắt buộc phải thiết kế theo tính **Idempotent**?',
 'Các message broker thực tế thường bảo đảm **at-least-once delivery** (mạng lag có thể gửi trùng message). Consumer idempotent đảm bảo dù nhận cùng 1 event 2 lần cũng không gửi 2 email hoặc trừ tiền 2 lần.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 7,
 'Lợi ích khi đóng gói ứng dụng Spring Boot bằng **Cloud Native Buildpacks** (`spring-boot:build-image`) so với Dockerfile viết vội là gì?',
 'Buildpacks tự tách **layered JAR** (dependencies ít đổi nằm layer riêng để cache tốt), áp dụng bản vá bảo mật OS/JRE chuẩn và cấu hình JVM container-aware mà không cần viết Dockerfile phức tạp.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 8,
 '**AOT Cache** (Java 25 / Project Leyden) giúp cải thiện yếu tố nào cho ứng dụng Spring Boot khi triển khai production?',
 'Lưu trước các lớp đã phân tích/tải/khởi tạo (training run) để các lần khởi động sau **nhanh hơn đáng kể** và giảm thời gian warm-up cho các service cần auto-scale.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 9,
 'Trong hệ thống chạy trên container/Kubernetes, cấu hình nào giúp tránh lộ thông tin nhạy cảm từ Actuator?',
 'Chỉ expose các endpoint thực sự cần thiết (`health`, `info`, `prometheus`/`metrics`), ẩn chi tiết `health` với người lạ và khóa endpoint quản trị (`env`, `beans`, `heapdump`) sau mạng nội bộ/quyền admin.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-6-production'), 10,
 'Khi mở rộng hệ thống Backend Java sang **Spring AI**, khái niệm nào giúp mã nguồn của bạn ít bị khóa chặt (vendor lock-in) vào một nhà cung cấp LLM duy nhất?',
 '**`ChatClient` / lớp trừu tượng provider** của Spring AI giúp đổi giữa OpenAI, Gemini, Anthropic hay Ollama chủ yếu qua cấu hình/starter mà hạn chế sửa logic nghiệp vụ.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 1), 'A', '**Logs, Metrics và Distributed Traces**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 1), 'B', 'HTML, CSS và JavaScript.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 1), 'C', 'Unit test, Integration test và UI test.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 1), 'D', 'Tables, Views và Indexes.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 2), 'A', 'Hai probe giống hệt nhau, chỉ khác tên tiếng Anh.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 2), 'B', 'Liveness fail → restart container; Readiness fail → tạm ngừng đẩy traffic tới pod đó.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 2), 'C', 'Readiness chỉ dùng khi tắt server.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 2), 'D', 'Liveness kiểm tra dung lượng ổ cứng của người dùng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 3), 'A', 'Tự động xóa dữ liệu trong PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 3), 'B', 'Bỏ qua mã hóa TLS khi kết nối Redis.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 3), 'C', 'Hạn chế **cache stampede** khi nhiều thread cùng tải một key vừa hết hạn trên cùng một node.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 3), 'D', 'Biến Redis thành message broker giống Kafka.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 4), 'A', 'Tắt cache vĩnh viễn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 4), 'B', 'Đặt TTL là 10 năm để đỡ query DB.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 4), 'C', 'Chỉ cập nhật Redis mà không cập nhật DB.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 4), 'D', 'Cập nhật DB rồi **xóa (evict) key cache tương ứng**, kết hợp TTL hợp lý.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 5), 'A', 'Giúp API phản hồi nhanh, cô lập lỗi dịch vụ ngoài và dễ retry an toàn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 5), 'B', 'Vì Spring Boot không thể gửi email trực tiếp trong code Java.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 5), 'C', 'Vì Kafka thay thế hoàn toàn nhu cầu dùng PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 5), 'D', 'Để giảm kích thước file PDF chứng chỉ.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 6), 'A', 'Vì Kafka chỉ gửi message khi người dùng refresh trình duyệt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 6), 'B', 'Vì broker thường cam kết **at-least-once delivery** nên consumer có thể nhận trùng event.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 6), 'C', 'Vì mọi message đều bị mất 50% theo mặc định.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 6), 'D', 'Vì idempotency giúp bỏ qua khâu logging.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 7), 'A', 'Chạy ứng dụng không cần JVM lẫn container.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 7), 'B', 'Tự động sinh giao diện React từ code Java.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 7), 'C', 'Tối ưu layered image, bảo mật OS/JRE mặc định và cấu hình JVM container-aware chuẩn mực.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 7), 'D', 'Miễn phí chi phí máy chủ AWS/GCP.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 8), 'A', 'Giảm một nửa dung lượng bảng PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 8), 'B', 'Thay thế Redis trong kiến trúc caching.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 8), 'C', 'Tự động nâng cấp Java 8 lên Java 25.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 8), 'D', 'Tăng tốc **thời gian khởi động (startup) & warm-up** của ứng dụng.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 9), 'A', 'Mở công khai toàn bộ `/actuator/env`, `/actuator/heapdump` ra Internet.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 9), 'B', 'Chỉ expose endpoint tối thiểu (`health`, `info`, `metrics`) và bảo vệ endpoint quản trị.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 9), 'C', 'Đặt mật khẩu DB vào `/actuator/info`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 9), 'D', 'Tắt toàn bộ HTTPS trên load balancer.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 10), 'A', 'Gọi trực tiếp URL riêng của từng vendor bằng chuỗi hard-code.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 10), 'B', 'Lưu toàn bộ prompt trong câu lệnh SQL migration.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 10), 'C', 'Lớp trừu tượng thống nhất như `ChatClient` / model interface của Spring AI.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-6-production') AND question_order = 10), 'D', 'Viết lại toàn bộ Controller mỗi khi đổi model.', FALSE);
