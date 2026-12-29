-- In-course Checkpoint Mini-Quizzes for Modules 0..6 (Java Core & Spring Boot 4.2)

-- ============================================================
-- MODULE 0 (11 lessons): checkpoints after 3, 7, 11
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'), 'quiz-m0-c1-oop-collections-generics', 'MINI_QUIZ',
 'Mini-quiz: OOP, Collections & Generics', 'Ôn nhanh cụm bài 0.1 → 0.3 về Interface/Composition, chọn List/Set/Map và Generics.', 3, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'), 'quiz-m0-c2-exception-optional-stream', 'MINI_QUIZ',
 'Mini-quiz: Exception, Optional & Stream API', 'Ôn nhanh cụm bài 0.4 → 0.7 về try-with-resources, Optional, Lambda và Stream pipeline.', 7, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'), 'quiz-m0-c3-modern-java-jvm-loom', 'MINI_QUIZ',
 'Mini-quiz: Java 21/25, JVM & Virtual Threads', 'Ôn nhanh cụm bài 0.8 → 0.11 về record, Sealed Types, Pattern Matching, Stack/Heap và Virtual Threads.', 11, NULL, 70, TRUE);

-- M0 C1 (3 questions)
INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics'), 1,
 'Khi thiết kế lớp `OrderService` cần gửi thông báo qua Email hoặc SMS, cách nào dễ mở rộng và test nhất?',
 'Phụ thuộc vào **interface** (`NotificationSender`) giúp đổi giữa Email/SMS hoặc MockSender khi test mà không sửa `OrderService`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics'), 2,
 'Cần lưu danh sách tag không trùng lặp và kiểm tra `contains()` nhanh O(1), không cần giữ thứ tự. Nên chọn kiểu nào?',
 '`HashSet` loại bỏ phần tử trùng lặp và hỗ trợ `contains()` trung bình O(1) nhờ hàm băm.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics'), 3,
 'Vì sao trong Java nên dùng `List<? extends Number>` khi hàm chỉ **đọc** các số từ danh sách?',
 'Theo nguyên tắc **PECS** (Producer Extends, Consumer Super), `? extends Number` cho phép truyền cả `List<Integer>`, `List<Double>` một cách an toàn khi chỉ đọc ra dưới kiểu `Number`.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 1), 'A', 'Cho `OrderService` kế thừa trực tiếp `EmailSender`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 1), 'B', 'Khai báo dependency kiểu interface `NotificationSender` và truyền vào constructor.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 1), 'C', 'Dùng biến `static EmailSender` toàn cục.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 1), 'D', 'Viết `new EmailSender()` trực tiếp trong mỗi method.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 2), 'A', '`ArrayList`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 2), 'B', '`LinkedList`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 2), 'C', '`HashSet`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 2), 'D', '`HashMap`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 3), 'A', 'Cho phép truyền `List<Integer>` hoặc `List<Double>` khi hàm chỉ đọc phần tử.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 3), 'B', 'Cho phép chèn bất kỳ `String` nào vào `List<Integer>`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 3), 'C', 'Tắt toàn bộ kiểm tra kiểu của compiler.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c1-oop-collections-generics') AND question_order = 3), 'D', 'Ép danh sách tự động sắp xếp tăng dần.', FALSE);

-- M0 C2 (4 questions)
INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream'), 1,
 'Điều kiện để một tài nguyên dùng được trong `try-with-resources` là gì?',
 'Tài nguyên đó phải triển khai interface **`AutoCloseable`** (hoặc `Closeable`).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream'), 2,
 'Nên dùng `Optional<T>` ở vị trí nào là hợp lý nhất?',
 '`Optional<T>` được thiết kế chủ yếu làm **kiểu trả về** (return type) của method để báo hiệu giá trị có thể vắng mặt; không nên dùng cho field Entity hay tham số method.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream'), 3,
 'Cú pháp nào dùng **Method Reference** tương đương với `s -> s.toUpperCase()`?',
 'Gọi instance method trên đối tượng đầu vào của lambda viết gọn là `String::toUpperCase`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream'), 4,
 'Thao tác nào sau đây là **terminal operation** giúp thực sự kích hoạt Stream pipeline?',
 '`.toList()` là terminal operation. `filter`, `map`, `sorted` đều là intermediate operations (lazy).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 1), 'A', 'Kế thừa `RuntimeException`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 1), 'B', 'Triển khai `Serializable`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 1), 'C', 'Triển khai `AutoCloseable` (hoặc `Closeable`).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 1), 'D', 'Đánh dấu `@Component`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 2), 'A', 'Kiểu trả về của method tìm kiếm có thể không có kết quả.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 2), 'B', 'Mọi trường (`field`) trong JPA `@Entity`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 2), 'C', 'Thay thế cho kiểu `List<T>` rỗng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 2), 'D', 'Tham số đầu vào của constructor record.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 3), 'A', '`String.toUpperCase()`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 3), 'B', '`String::toUpperCase`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 3), 'C', '`String->toUpperCase`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 3), 'D', '`new String::upper`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 4), 'A', '`.filter(...)`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 4), 'B', '`.map(...)`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 4), 'C', '`.sorted(...)`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c2-exception-optional-stream') AND question_order = 4), 'D', '`.toList()`', TRUE);

-- M0 C3 (3 questions)
INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom'), 1,
 'Điểm tiện lợi của **Text Blocks** (`"""..."""`) trong Java khi viết SQL hoặc JSON mẫu là gì?',
 'Text Blocks giữ nguyên xuống dòng, tự loại bỏ khoảng trắng thụt lề chung (incidental whitespace) và không cần nối chuỗi `+` hay thoát dấu `"` rườm rà.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom'), 2,
 'Khi dùng `sealed interface PaymentResult permits Success, Failed`, điều gì xảy ra nếu ta thêm `Pending` nhưng quên sửa `switch` biểu thức?',
 'Compiler Java báo lỗi ngay lúc biên dịch vì `switch` không còn bao phủ đầy đủ (non-exhaustive).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom'), 3,
 'Vì sao không nên gom chung Virtual Threads vào một fixed thread pool nhỏ (ví dụ `Executors.newFixedThreadPool(10)`)?',
 'Virtual Threads sinh ra để tạo mới rẻ cho từng tác vụ (`newVirtualThreadPerTaskExecutor()`), không phải để tái sử dụng trong pool cố định nhỏ làm mất khả năng mở rộng đồng thời.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 1), 'A', 'Tự động kiểm tra SQL Injection ngay lúc compile.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 1), 'B', 'Viết chuỗi nhiều dòng sạch sẽ, không cần nối `+` hay escape dấu `"` liên tục.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 1), 'C', 'Tự chạy câu SQL ngay khi khai báo chuỗi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 1), 'D', 'Chỉ dùng được cho chuỗi 1 dòng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 2), 'A', 'Không có cảnh báo nào; chương trình tự bỏ qua `Pending`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 2), 'B', 'Chương trình tự gọi lại nhánh `Success`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 2), 'C', 'Compiler báo lỗi ngay vì `switch` chưa bao phủ đủ kiểu con `Pending`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 2), 'D', 'JVM tự xóa class `Pending`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 3), 'A', 'Vì tạo Virtual Thread rất rẻ, hãy dùng một thread cho mỗi task thay vì pool cố định nhỏ.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 3), 'B', 'Vì Virtual Thread chỉ chạy được trên Windows.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 3), 'C', 'Vì `Executors` không hỗ trợ Java 21.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m0-c3-modern-java-jvm-loom') AND question_order = 3), 'D', 'Vì Virtual Thread không thể xử lý HTTP request.', FALSE);


-- ============================================================
-- MODULE 1 (5 lessons): checkpoints after 2, 5
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'), 'quiz-m1-c1-ioc-lifecycle', 'MINI_QUIZ',
 'Mini-quiz: IoC/DI & Vòng đời Bean', 'Ôn nhanh bài 1.1–1.2 về ApplicationContext, DI và rủi ro lưu trạng thái trong singleton Bean.', 2, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'), 'quiz-m1-c2-autoconfig-config-jspecify', 'MINI_QUIZ',
 'Mini-quiz: Auto-config, Profiles & JSpecify', 'Ôn nhanh bài 1.3–1.5 về modular starters, @ConfigurationProperties và Null Safety.', 5, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle'), 1,
 'Ai chịu trách nhiệm khởi tạo, kết nối dependency và quản lý vòng đời các Bean trong Spring?',
 '`ApplicationContext` (IoC Container) đảm nhận tạo bean, tiêm dependency và gọi các lifecycle callback.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle'), 2,
 'Nếu class `@Service` chỉ có **1 constructor duy nhất**, bạn có bắt buộc phải ghi `@Autowired` trên constructor đó không?',
 'Từ Spring 4.3+, khi bean có đúng 1 constructor, Spring tự động inject dependency mà không cần viết `@Autowired`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle'), 3,
 'Vì sao lưu `List<Order> tempOrders` làm field của một `@Service` singleton là bug nguy hiểm?',
 'Nhiều thread xử lý request đồng thời cùng sửa/đọc một `ArrayList` dùng chung sẽ gây race condition, trộn dữ liệu giữa khách hàng hoặc `ConcurrentModificationException`.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 1), 'A', 'Garbage Collector của JVM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 1), 'B', 'Trình duyệt Chrome.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 1), 'C', '`ApplicationContext` (IoC Container).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 1), 'D', 'PostgreSQL.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 2), 'A', 'Không bắt buộc; Spring tự inject nếu class chỉ có đúng 1 constructor.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 2), 'B', 'Bắt buộc ở mọi phiên bản Spring Boot 4.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 2), 'C', 'Chỉ khi class không có field `final`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 2), 'D', 'Phải thêm `@Bean` trên constructor.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 3), 'A', 'Không biên dịch được.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 3), 'B', 'Trộn lẫn dữ liệu giữa các người dùng và lỗi đa luồng vì singleton dùng chung.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 3), 'C', 'Spring tự xóa biến đó khỏi file `.java`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c1-ioc-lifecycle') AND question_order = 3), 'D', 'Làm PostgreSQL mất index.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify'), 1,
 'Để bật structured logging JSON trên môi trường production trong Spring Boot hiện đại, ta có thể cấu hình gì?',
 'Spring Boot hỗ trợ cấu hình trực tiếp như `logging.structured.format.console: ecs` hoặc `logstash` trong `application-prod.yml`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify'), 2,
 'Annotation nào của JSpecify đánh dấu "mặc định mọi kiểu trong package này là non-null trừ khi ghi `@Nullable`"?',
 '`@NullMarked` đặt ở `package-info.java` giúp tránh phải ghi `@NonNull` lặp đi lặp lại khắp nơi.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify'), 3,
 'Khóa bí mật như `JWT_SECRET` hoặc `DB_PASSWORD` nên được cung cấp cho môi trường production bằng cách nào?',
 'Truyền qua **biến môi trường (Environment Variables)** hoặc Secret Manager; tuyệt đối không commit mật khẩu thật vào Git.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 1), 'A', 'Cấu hình `logging.structured.format.console` trong `application-prod.yml`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 1), 'B', 'Dùng `System.out.println` ghép chuỗi JSON bằng tay.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 1), 'C', 'Tắt toàn bộ log để giảm dung lượng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 1), 'D', 'Đổi tên project thành `json-log`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 2), 'A', '`@NotEmpty`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 2), 'B', '`@NullMarked`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 2), 'C', '`@NeverNull`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 2), 'D', '`@SafePointer`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 3), 'A', 'Commit thẳng vào `application.yml` trên GitHub công khai.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 3), 'B', 'Viết trong comment của Controller.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 3), 'C', 'Gửi vào biến môi trường (env vars) hoặc Secret Manager.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m1-c2-autoconfig-config-jspecify') AND question_order = 3), 'D', 'Đặt làm tên package.', FALSE);


-- ============================================================
-- MODULE 2 (5 lessons): checkpoints after 3, 5
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'), 'quiz-m2-c1-mvc-dto-problem-detail', 'MINI_QUIZ',
 'Mini-quiz: MVC, DTO Validation & ProblemDetail', 'Ôn nhanh bài 2.1–2.3 về DispatcherServlet, DTO record và chuẩn hóa lỗi RFC 9457.', 3, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'), 'quiz-m2-c2-versioning-restclient-openapi', 'MINI_QUIZ',
 'Mini-quiz: API Versioning, RestClient & OpenAPI', 'Ôn nhanh bài 2.4–2.5 về Versioning gốc, @HttpExchange và OpenAPI 3.1.', 5, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail'), 1,
 'Annotation nào kết hợp `@Controller` và `@ResponseBody` để trả JSON trực tiếp?',
 '`@RestController` giúp các method mặc định ghi dữ liệu trả về qua `HttpMessageConverter` (Jackson) vào response body.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail'), 2,
 'Annotation validation nào phù hợp để kiểm tra chuỗi `title` **không được null, không rỗng và không chỉ toàn dấu cách**?',
 '`@NotBlank` kiểm tra đủ cả 3: khác `null`, độ dài > 0 sau khi `trim()`. `@NotNull` vẫn cho chuỗi `""`, `@NotEmpty` vẫn cho `"   "`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail'), 3,
 'Khi có nhiều Controller cùng ném `ResourceNotFoundException`, đặt nơi bắt lỗi ở đâu cho sạch nhất?',
 'Tập trung tại một class gắn **`@RestControllerAdvice`** kèm `@ExceptionHandler(ResourceNotFoundException.class)`.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 1), 'A', '`@RestController`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 1), 'B', '`@Service`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 1), 'C', '`@Repository`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 1), 'D', '`@Configuration`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 2), 'A', '`@NotNull`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 2), 'B', '`@NotBlank`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 2), 'C', '`@Positive`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 2), 'D', '`@Min(0)`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 3), 'A', 'Copy-paste `try/catch` vào từng endpoint.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 3), 'B', 'Đặt trong `main()`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 3), 'C', 'Class xử lý tập trung gắn `@RestControllerAdvice`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c1-mvc-dto-problem-detail') AND question_order = 3), 'D', 'Trong file HTML tĩnh.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi'), 1,
 'Khi nào bạn **BẮT BUỘC** nên nâng phiên bản API (ví dụ từ `1.0` lên `2.0`)?',
 'Khi có **breaking change** (đổi tên trường, xóa trường, đổi kiểu dữ liệu hoặc thay đổi hợp đồng lỗi) làm gãy client hiện tại.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi'), 2,
 'Ưu điểm của việc đặt timeout (`connectTimeout` & `readTimeout`) khi cấu hình `RestClient` gọi API ngoài là gì?',
 'Ngăn thread bị treo vô thời hạn khi dịch vụ bên ngoài chậm hoặc sập mạng, bảo vệ tài nguyên của backend.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi'), 3,
 'Khi thêm một annotation `@GetExchange("/courses")` trên interface, thứ gì thực sự thực thi HTTP request?',
 'Proxy do Spring sinh ra thông qua `HttpServiceProxyFactory` bọc quanh `RestClient` (hoặc `WebClient`).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 1), 'A', 'Khi sửa lỗi chính tả trong comment nội bộ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 1), 'B', 'Khi có **breaking change** phá vỡ tương thích ngược với client cũ.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 1), 'C', 'Khi thêm 1 field tùy chọn (nullable) mới vào response.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 1), 'D', 'Khi đổi màu nút trên frontend.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 2), 'A', 'Tránh treo thread vô hạn khi dịch vụ ngoài chậm hoặc mất kết nối.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 2), 'B', 'Tự động sửa lỗi 500 của server đối tác.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 2), 'C', 'Bỏ qua chứng chỉ TLS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 2), 'D', 'Biến JSON thành XML.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 3), 'A', 'Trình biên dịch javac.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 3), 'B', 'Flyway.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 3), 'C', 'Hibernate.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m2-c2-versioning-restclient-openapi') AND question_order = 3), 'D', 'Proxy của `HttpServiceProxyFactory` dựa trên `RestClient`/`WebClient`.', TRUE);


-- ============================================================
-- MODULE 3 (5 lessons): checkpoints after 2, 5
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'), 'quiz-m3-c1-persistence-n-plus-1', 'MINI_QUIZ',
 'Mini-quiz: Persistence Context & N+1', 'Ôn nhanh bài 3.1–3.2 về dirty checking và cách triệt tiêu N+1 query.', 2, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-3-du-lieu-va-toi-uu-jpa-sql'), 'quiz-m3-c2-spec-tx-flyway', 'MINI_QUIZ',
 'Mini-quiz: Specification, Transaction & Flyway', 'Ôn nhanh bài 3.3–3.5 về truy vấn động, Locking và quản lý migration.', 5, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1'), 1,
 'Chiến lược fetch mặc định của `@ManyToOne` trong JPA là gì?',
 'Trong JPA, các quan hệ kết thúc bằng `ToOne` (`@ManyToOne`, `@OneToOne`) mặc định là **`EAGER`**, còn `ToMany` mặc định là **`LAZY`**. Nên chủ động đặt `fetch = FetchType.LAZY` cho `@ManyToOne` để tránh join thừa.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1'), 2,
 'Làm sao **phát hiện sớm** lỗi N+1 ngay lúc dev/test?',
 'Bật log SQL (`spring.jpa.show-sql` / P6Spy / datasource-proxy) và đếm số câu query phát ra cho 1 request API.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1'), 3,
 'Khi trả về danh sách `Course` **kèm phân trang (`Pageable`)**, điều gì dễ xảy ra nếu `JOIN FETCH` thẳng vào collection `@OneToMany`?',
 'Hibernate phải tải toàn bộ bản ghi vào bộ nhớ rồi tự phân trang (cảnh báo `HHH90003004`), gây tốn RAM nghiêm trọng. Nên tách thành 2 query (lấy ID trang trước, rồi fetch collection theo `IN :ids`).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 1), 'A', '`EAGER` (nên chủ động đổi sang `LAZY` nếu không luôn cần).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 1), 'B', '`LAZY`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 1), 'C', '`CACHED`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 1), 'D', '`ASYNC`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 2), 'A', 'Xóa file log của Spring Boot.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 2), 'B', 'Bật SQL logging / đếm số câu SQL thực thi trên mỗi request.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 2), 'C', 'Chỉ nhìn tốc độ build Maven.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 2), 'D', 'Tắt `ddl-auto`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 3), 'A', 'Hibernate bỏ qua phân trang hoàn toàn và chỉ trả 1 dòng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 3), 'B', 'Database tự xóa bớt bản ghi cũ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 3), 'C', 'Hibernate phải tải toàn bộ kết quả vào RAM để tự cắt trang (`HHH90003004`).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c1-persistence-n-plus-1') AND question_order = 3), 'D', 'Không ảnh hưởng gì.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway'), 1,
 'Khi có 2 dòng `SELECT` bình thường mà không cần lock, `@Transactional` mặc định rollback khi gặp loại exception nào?',
 'Mặc định Spring rollback với **unchecked exception (`RuntimeException` và `Error`)**, không rollback với checked exception trừ khi khai báo `rollbackFor`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway'), 2,
 'Bảng lịch sử nào do **Flyway** tự tạo để theo dõi các migration đã chạy và checksum?',
 'Flyway quản lý bằng bảng `flyway_schema_history`.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway'), 3,
 'Vì sao không nên gọi HTTP API ngoài chậm chạp bên trong một method `@Transactional`?',
 'Vì transaction giữ DB connection suốt thời gian chờ mạng, dễ làm **cạn kiệt HikariCP connection pool** dưới tải cao.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 1), 'A', 'Chỉ `IOException`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 1), 'B', 'Unchecked exception (`RuntimeException` & `Error`).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 1), 'C', 'Mọi exception kể cả đã catch và nuốt lỗi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 1), 'D', 'Không bao giờ tự rollback.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 2), 'A', '`spring_migrations`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 2), 'B', '`hibernate_history`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 2), 'C', '`flyway_schema_history`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 2), 'D', '`db_version_log`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 3), 'A', 'Vì giữ DB connection suốt lúc chờ HTTP dễ làm cạn connection pool.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 3), 'B', 'Vì Java cấm gọi `RestClient` bên trong Service.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 3), 'C', 'Vì JSON response sẽ bị mất header.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m3-c2-spec-tx-flyway') AND question_order = 3), 'D', 'Vì Flyway sẽ chạy lại migration.', FALSE);


-- ============================================================
-- MODULE 4 (5 lessons): checkpoints after 3, 5
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'), 'quiz-m4-c1-filterchain-rbac-jwt', 'MINI_QUIZ',
 'Mini-quiz: FilterChain, RBAC & JWT', 'Ôn nhanh bài 4.1–4.3 về Lambda DSL, BCrypt và vòng đời Access/Refresh Token.', 3, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'), 'quiz-m4-c2-oauth2-mfa-csrf', 'MINI_QUIZ',
 'Mini-quiz: OAuth2 PKCE, MFA & SPA CSRF', 'Ôn nhanh bài 4.4–4.5 về bảo mật hiện đại trên Spring Security 7.', 5, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt'), 1,
 'Trong `SecurityFilterChain`, có thể lưu mật khẩu hoặc secret trong phần **payload** của JWT thường (JWS) không?',
 '**Không!** Payload JWT chỉ được mã hóa Base64Url (ai cũng decode đọc được), **không** được mã hóa bí mật; chữ ký chỉ đảm bảo không bị sửa đổi.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt'), 2,
 'Nguyên tắc **đặc quyền tối thiểu (Least Privilege)** trong RBAC nghĩa là gì?',
 'Chỉ cấp đúng quyền nhỏ nhất cần thiết để user/role thực hiện nhiệm vụ của họ.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt'), 3,
 'Khi thiết lập quyền cho `authorizeHttpRequests`, rule cụ thể (`permitAll` cho `/api/v1/auth/login`) phải đặt ở đâu so với `.anyRequest().authenticated()`?',
 'Phải đặt rule cụ thể **trước** `.anyRequest()` vì Spring Security khớp theo thứ tự từ trên xuống (first match wins).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 1), 'A', 'Được, vì JWT tự mã hóa AES-256 cho payload.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 1), 'B', 'Không, vì payload JWT thường chỉ encode Base64Url ai cũng đọc được.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 1), 'C', 'Được nếu token hết hạn trong 15 phút.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 1), 'D', 'Được nếu gửi qua phương thức POST.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 2), 'A', 'Cấp quyền ADMIN cho tất cả người dùng mới để đỡ gặp lỗi 403.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 2), 'B', 'Chỉ cấp quyền tối thiểu thực sự cần thiết cho từng vai trò.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 2), 'C', 'Không cần kiểm tra quyền với endpoint `DELETE`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 2), 'D', 'Ẩn nút trên UI là đủ, không cần chặn ở Backend.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 3), 'A', 'Đặt **trước** `.anyRequest().authenticated()`.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 3), 'B', 'Đặt sau `.anyRequest().authenticated()`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 3), 'C', 'Thứ tự không quan trọng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c1-filterchain-rbac-jwt') AND question_order = 3), 'D', 'Đặt trong file `application.yml`.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf'), 1,
 'Điểm khác nhau cốt lõi giữa **OAuth 2.0** và **OpenID Connect (OIDC)** là gì?',
 'OAuth 2.0 giải quyết **ủy quyền (authorization)** truy cập tài nguyên; OIDC là lớp định danh (**authentication**) xây trên OAuth 2.0 (bổ sung `id_token`).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf'), 2,
 'Tại sao CORS preflight (`OPTIONS /**`) cần được `permitAll()` trong `SecurityFilterChain`?',
 'Trình duyệt gửi request `OPTIONS` **không** đính kèm token/cookie để hỏi quyền CORS trước khi gửi request thật; nếu bị chặn 401 thì SPA sẽ hỏng.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf'), 3,
 'Mục đích của `csrf.spa()` trong Spring Security 7 là gì?',
 'Cấu hình sẵn mẫu CSRF token an toàn phù hợp cho các ứng dụng Single Page App (React/Vue) dùng cookie xác thực.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 1), 'A', 'OAuth 2.0 chuyên về ủy quyền (authorization); OIDC bổ sung xác thực danh tính (authentication).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 1), 'B', 'OIDC chỉ dùng để lưu mật khẩu vào PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 1), 'C', 'Hai giao thức giống nhau hoàn toàn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 1), 'D', 'OAuth 2.0 không hoạt động qua HTTPS.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 2), 'A', 'Vì `OPTIONS` dùng để đăng nhập thay cho `POST`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 2), 'B', 'Vì trình duyệt gửi preflight `OPTIONS` không mang JWT; nếu chặn 401 thì gọi API chéo domain sẽ lỗi.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 2), 'C', 'Để tắt hoàn toàn HTTPS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 2), 'D', 'Vì `OPTIONS` trả về mật khẩu admin.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 3), 'A', 'Tắt toàn bộ CORS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 3), 'B', 'Mã hóa bundle JavaScript của React.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 3), 'C', 'Cấu hình bảo vệ CSRF chuẩn sẵn cho ứng dụng SPA dùng cookie.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m4-c2-oauth2-mfa-csrf') AND question_order = 3), 'D', 'Tự sinh JWT secret mới mỗi giây.', FALSE);


-- ============================================================
-- MODULE 5 (5 lessons): checkpoints after 3, 5
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'), 'quiz-m5-c1-junit-slice-resttestclient', 'MINI_QUIZ',
 'Mini-quiz: JUnit 6, @MockitoBean & RestTestClient', 'Ôn nhanh bài 5.1–5.3 về kim tự tháp kiểm thử và slice testing hiện đại.', 3, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'), 'quiz-m5-c2-testcontainers-caching', 'MINI_QUIZ',
 'Mini-quiz: Testcontainers 2.0 & Context Caching', 'Ôn nhanh bài 5.4–5.5 về chạy DB thật trong test và giữ bộ test chạy nhanh.', 5, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient'), 1,
 'Để kiểm thử riêng các câu query trong JPA Repository (`@Repository`) mà không nạp Controller, dùng slice annotation nào?',
 '`@DataJpaTest` chỉ cấu hình tầng JPA/Hibernate/DataSource và tự rollback sau mỗi test.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient'), 2,
 'Cấu trúc AAA giúp bài test dễ đọc hơn là viết tắt của cụm từ nào?',
 '**Arrange** (chuẩn bị dữ liệu/mock) → **Act** (gọi hành động cần test) → **Assert** (kiểm tra kết quả).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient'), 3,
 'Khi viết unit test thuần Java cho `ProgressServiceImpl` dùng Mockito, nên khởi động `@SpringBootTest` không?',
 'Không nên. Unit test thuần dùng `@ExtendWith(MockitoExtension.class)` (hoặc `new`) chạy nhanh gấp hàng trăm lần vì không nạp Spring Context.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 1), 'A', '`@WebMvcTest`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 1), 'B', '`@DataJpaTest`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 1), 'C', '`@RestControllerAdvice`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 1), 'D', '`@EnableScheduling`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 2), 'A', 'Arrange – Act – Assert', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 2), 'B', 'Add – Alert – Archive', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 2), 'C', 'Auto – Async – Auth', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 2), 'D', 'Apply – Analyze – Abort', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 3), 'A', 'Bắt buộc dùng `@SpringBootTest` cho mọi unit test.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 3), 'B', 'Không; dùng Mockito hoặc `new` thuần Java để test chạy siêu nhanh.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 3), 'C', 'Chỉ khi máy không có RAM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c1-junit-slice-resttestclient') AND question_order = 3), 'D', 'Phải dùng Docker mới chạy được Mockito.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching'), 1,
 'Khi dùng Testcontainers trong class test kế thừa `AbstractIntegrationTest`, lợi ích của việc dùng chung 1 container (static/singleton container) là gì?',
 'Tránh khởi động lại container PostgreSQL mới cho từng test class, giúp tổng thời gian chạy CI giảm mạnh.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching'), 2,
 'Annotation `@DirtiesContext` có tác động gì đến tốc độ bộ test?',
 'Nó **hủy bỏ cached `ApplicationContext`** và buộc Spring dựng lại context mới cho class sau — chỉ dùng khi thực sự bắt buộc.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching'), 3,
 'Để Testcontainers chạy ổn trên máy CI, yêu cầu hạ tầng tối thiểu là gì?',
 'Môi trường phải có **Docker daemon** (hoặc runtime tương thích Docker API) đang chạy.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 1), 'A', 'Tái sử dụng container giữa nhiều test class giúp bộ test chạy nhanh hơn nhiều.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 1), 'B', 'Xóa tự động toàn bộ source code cũ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 1), 'C', 'Chạy test không cần JDK.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 1), 'D', 'Biến PostgreSQL thành H2.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 2), 'A', 'Làm test chạy nhanh hơn gấp 10 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 2), 'B', 'Phá cache context và ép khởi động lại từ đầu, làm chậm suite test nếu lạm dụng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 2), 'C', 'Tự động xóa database production.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 2), 'D', 'Không có tác động nào.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 3), 'A', 'Có Redis chạy sẵn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 3), 'B', 'Có Nginx cài trên máy.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 3), 'C', 'Có **Docker daemon** (hoặc runtime tương thích) hoạt động.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m5-c2-testcontainers-caching') AND question_order = 3), 'D', 'Phải cài IntelliJ IDEA Ultimate trên CI.', FALSE);


-- ============================================================
-- MODULE 6 (5 lessons): checkpoints after 3, 5
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'), 'quiz-m6-c1-observability-redis-kafka', 'MINI_QUIZ',
 'Mini-quiz: Observability, Redis & Messaging', 'Ôn nhanh bài 6.1–6.3 về Actuator/OTel, Cache Invalidation và xử lý bất đồng bộ.', 3, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'), 'quiz-m6-c2-buildpacks-aot-spring-ai', 'MINI_QUIZ',
 'Mini-quiz: Buildpacks, AOT Cache & Spring AI', 'Ôn nhanh bài 6.4–6.5 về đóng gói container tối ưu và định hướng Capstone 2026.', 5, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka'), 1,
 'Để lần vết một HTTP request đi qua API Gateway → Order Service → Payment Service trong **Distributed Tracing**, hệ thống đính kèm mã định danh gì?',
 '**`traceId`** xuyên suốt cả request (kèm `spanId` cho từng chặng xử lý).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka'), 2,
 'Cơ chế **Dead Letter Queue (DLQ)** trong Kafka/RabbitMQ dùng để làm gì?',
 'Chứa các message lỗi lặp đi lặp lại sau khi đã hết số lần retry, giúp không chặn (block) các message hợp lệ phía sau và để đội vận hành điều tra/replay.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka'), 3,
 'Vì sao gọi `@Cacheable` trên một method **`this.getBySlug(...)`** trong cùng class sẽ **không** ăn cache?',
 'Tương tự `@Transactional`, Spring Cache chạy qua Proxy nên self-invocation bỏ qua interceptor cache.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 1), 'A', '`traceId` (và `spanId` cho từng chặng).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 1), 'B', '`tableName`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 1), 'C', '`gitCommitHash`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 1), 'D', '`passwordHash`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 2), 'A', 'Xóa ngay dữ liệu khách hàng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 2), 'B', 'Lưu tạm message lỗi quá số lần retry để không kẹt hàng đợi chính và dễ điều tra sau.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 2), 'C', 'Tăng tốc ghi ổ cứng SSD.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 2), 'D', 'Thay thế hoàn toàn Redis.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 3), 'A', 'Redis chỉ hỗ trợ `POST`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 3), 'B', 'Không có annotation `@Cacheable` trong Spring Boot 4.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 3), 'C', 'Bẫy **self-invocation** — lời gọi `this.` đi qua thẳng instance, bỏ qua Spring Proxy.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c1-observability-redis-kafka') AND question_order = 3), 'D', 'Vì method trả về kiểu DTO record.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai'), 1,
 'Khi triển khai trong Kubernetes với **graceful shutdown**, cấu hình `server.shutdown: graceful` giúp làm gì?',
 'Cho phép ứng dụng ngừng nhận request mới nhưng vẫn hoàn tất nốt các request đang xử lý dở trước khi tắt hẳn.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai'), 2,
 'Cấu hình nào bật Virtual Threads cho xử lý HTTP request trên Spring Boot 3.2+/4.2?',
 'Chỉ cần đặt `spring.threads.virtual.enabled: true` trong `application.yml` (trên Java 21+).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai'), 3,
 'Khi xây dự án Capstone kết hợp Spring AI, cách an toàn nhất để quản lý khóa API (Gemini/OpenAI) là gì?',
 'Lưu ở biến môi trường / backend server; không bao giờ nhúng API key vào code frontend React.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 1), 'A', 'Xóa sạch database trước khi deploy.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 1), 'B', 'Hoàn tất nốt request đang chạy dở rồi mới dừng pod thay vì ngắt đột ngột.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 1), 'C', 'Tự động tăng gấp đôi số pod.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 1), 'D', 'Tắt logging trên production.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 2), 'A', '`spring.threads.virtual.enabled: true`', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 2), 'B', '`jvm.loom.force: on`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 2), 'C', '`server.virtual-mode: yes`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 2), 'D', '`tomcat.thread-pool: loom`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 3), 'A', 'Ghi cứng API key trong file `src/lib/api.ts` của React.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 3), 'B', 'Đưa API key vào URL query parameter trên trình duyệt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 3), 'C', 'Giữ API key ở backend thông qua biến môi trường, tuyệt đối không lộ ra frontend.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m6-c2-buildpacks-aot-spring-ai') AND question_order = 3), 'D', 'Commit file `.env` lên Git repository.', FALSE);
