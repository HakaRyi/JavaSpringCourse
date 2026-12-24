UPDATE lessons
SET title = 'Spring MVC và luồng xử lý HTTP request qua DispatcherServlet',
    summary = 'Lần theo từng bước một yêu cầu từ trình duyệt React bay vào CourseController của SpringCourseBE rồi quay ngược ra JSON nhờ “lễ tân trung tâm” DispatcherServlet.',
    teaching_goal = 'Tự kể lại được đường đi của 1 HTTP request (GET /api/v1/courses?level=BEGINNER) từ lúc rời trình duyệt cho tới khi trả JSON về giao diện.',
    problem_statement = 'Nếu dùng Servlet thô sơ, mỗi API buộc bạn tự cắt chuỗi URL, tự đọc tham số, tự chuyển kiểu dữ liệu và tự ghép chuỗi JSON rất mệt mỏi.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Spring MVC** là bộ khung giúp ứng dụng Java đón các yêu cầu từ trình duyệt (HTTP request), chuyển đúng vào hàm xử lý bạn viết, rồi tự đóng gói kết quả thành dữ liệu JSON gửi trả lại. Trái tim của nó là một bộ điều phối trung tâm tên là **`DispatcherServlet`**.

Hãy nối tiếp câu chuyện từ cuối Mô-đun 1: lúc này `SpringCourseBE` đã khởi động xong và mọi Bean (`CourseController`, `CourseService`) đã sẵn sàng. Khi bạn mở trình duyệt ở `http://localhost:5173/courses` và bấm nút lọc **“Cơ bản”**, trình duyệt bắn một yêu cầu tới `GET http://localhost:8080/api/v1/courses?level=BEGINNER`. Ta sẽ đi theo xem nó chạy qua những đâu!

## 2. Rắc rối thực tế khi chưa có nó
Nếu bạn viết web Java bằng Servlet thuần (chưa có Spring MVC), chỉ riêng một hàm lấy khóa học thôi bạn cũng phải tự tay:
- Viết một lớp riêng kế thừa `HttpServlet` cho từng đường dẫn (`/courses`, `/lessons`, `/auth`).
- Tự đọc chuỗi chữ `?level=BEGINNER`, tự viết `if/else` kiểm tra nó có hợp lệ không.
- Tự chuyển `CourseLevel.valueOf(...)` và bắt lỗi nếu khách gõ sai.
- Tự gọi thư viện chuyển danh sách khóa học thành chuỗi JSON rồi tự gắn header `Content-Type: application/json`.

Dự án chỉ cần 20 API là code lặp lại tràn ngập khắp nơi!

## 3. Tại sao rắc rối này lại xảy ra?
Vì các công cụ web ở tầng thấp chỉ giao cho bạn “bức thư thô” (`HttpServletRequest`) và “tờ giấy trắng trả lời” (`HttpServletResponse`). Nếu mỗi Controller đều tự bóc thư, tự phiên dịch và tự dán tem gửi lại thì vừa mất thời gian vừa rất dễ sai sót không đồng nhất.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **`DispatcherServlet`** như **quầy lễ tân duy nhất ở tầng trệt của một tòa nhà văn phòng**.
- Mọi vị khách (HTTP request) bước vào cửa đều gặp quầy lễ tân này đầu tiên.
- Lễ tân tra sổ danh bạ để biết khách muốn gặp ai → chỉ đường lên đúng phòng (`CourseController`).
- Sau khi phòng ban xử lý xong và đưa tờ kết quả, lễ tân đóng gói đẹp đẽ vào phong bì chuẩn (JSON) rồi gửi trả lại cho khách.

> **Giới hạn của phép ẩn dụ:** Quầy lễ tân thật chỉ nói chuyện lần lượt từng người. Còn `DispatcherServlet` xử lý **rất nhiều yêu cầu cùng lúc** trên các luồng khác nhau của Tomcat.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/course/controller/CourseController.java`**:

```java
@RestController
@RequestMapping("/api/v1/courses")
public class CourseController {

    private final CourseService courseService;

    public CourseController(CourseService courseService) {
        this.courseService = courseService;
    }

    @GetMapping
    public ApiResponse<List<CourseResponse>> getCourses(
            @RequestParam(required = false) CourseLevel level,
            @RequestParam(required = false, name = "q") String keyword,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(courseService.getPublishedCourses(level, keyword, learnerKey));
    }
}
```

Bạn chẳng cần viết một dòng nào để cắt URL hay xuất JSON:
- `@RequestMapping("/api/v1/courses")` gắn địa chỉ gốc cho cả lớp.
- `@GetMapping` đón yêu cầu `GET`.
- `@RequestParam` tự nhặt chữ `BEGINNER` sau dấu `?level=` và đổi sẵn thành kiểu `CourseLevel.BEGINNER`!
- `@RestController` báo cho Spring biết: hãy tự biến kết quả trả về (`ApiResponse`) thành JSON rồi gửi lại cho React.

## 6. Cách hoạt động từng bước
Đi theo đúng hành trình của `GET /api/v1/courses?level=BEGINNER`:

1. **Qua cổng bảo vệ (`SecurityFilterChain`):** Kiểm tra xem yêu cầu có mang mã đăng nhập (JWT) hay không. Vì `/api/v1/courses` mở công khai nên nó được đi tiếp (nếu có JWT hợp lệ thì gắn kèm `AuthenticatedUser`).
2. **Tới quầy lễ tân (`DispatcherServlet`):** Nó dò bản đồ đường dẫn và tìm ra đúng hàm `CourseController.getCourses(...)`.
3. **Dịch tham số đầu vào:** Spring tự tách `level=BEGINNER` thành `CourseLevel.BEGINNER` và `q` thành `keyword`.
4. **Gọi tầng xử lý nghiệp vụ:** `CourseController` chuyển việc cho `CourseService.getPublishedCourses(...)`.
5. **Đóng gói JSON trả về:** Thư viện **Jackson** tự biến đối tượng Java `ApiResponse` thành chuỗi JSON chuẩn và gửi về cho React vẽ lên màn hình.

## 7. Cạm bẫy hay gặp & Cách tránh
Một nhầm lẫn hay gặp là viết nhầm `@Controller` thay vì `@RestController` khi làm API trả JSON — Spring sẽ đi tìm một trang HTML để trả về và báo lỗi `404` hoặc `500`!

Ngoài ra, đừng viết logic tính toán hay gọi thẳng `Repository` trong `Controller`. Giữ `Controller` thật mỏng (chỉ nhận yêu cầu → gọi `Service` → trả kết quả) đúng như `CourseController.java` đang làm.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Mọi yêu cầu web trong Spring MVC đều đi qua “lễ tân trung tâm” `DispatcherServlet` để tự động tìm đúng hàm Controller, dịch tham số và đóng gói JSON trả về.**

Nhưng giờ có một tình huống rất đáng lo: **nếu ai đó đăng ký tài khoản và gửi lên JSON chứa dữ liệu bậy (email sai định dạng, hoặc tự chèn thêm `"role": "ADMIN"`), hay nếu `AuthController` lỡ trả thẳng bảng `User` có kèm mật khẩu băm thì sao?** Ta sẽ chặn đứng việc đó ở **Bài 2.2: Tách bạch Entity & DTO kèm Jakarta Validation**!',
    key_takeaways = 'DispatcherServlet là cửa đón trung tâm duy nhất (Front Controller) điều phối mọi yêu cầu web trong Spring MVC|@RestController, @GetMapping, @RequestParam và @PathVariable giúp bạn khỏi tự tách chuỗi URL|Spring tự chuyển chữ "BEGINNER" thành enum CourseLevel và tự đổi object Java thành JSON qua Jackson|Mọi yêu cầu đều đi qua lớp bảo vệ SecurityFilterChain trước khi tới Controller'
WHERE slug = 'spring-mvc-va-luong-xu-ly-request';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Khi khách gọi `GET /api/v1/courses?level=BEGINNER`, thành phần nào chịu trách nhiệm biến chữ `"BEGINNER"` thành giá trị `CourseLevel.BEGINNER` và tìm ra đúng hàm `getCourses`?',
    hint = 'Nhớ lại vai trò của “lễ tân trung tâm” đứng trước mọi Controller trong Spring MVC.',
    answer = '`DispatcherServlet`! Nó vừa tìm đúng hàm Controller khớp với đường dẫn, vừa nhờ bộ phân giải tham số (Argument Resolver) đổi `"BEGINNER"` thành enum `CourseLevel.BEGINNER` trước khi gọi hàm.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'spring-mvc-va-luong-xu-ly-request')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Trong `SpringCourseBE`, yêu cầu `GET /api/v1/lessons/ioc-di-va-application-context` sẽ gặp cổng nào TRƯỚC: `SecurityFilterChain` hay `DispatcherServlet`?',
    hint = 'Nghĩ xem vì sao khi chưa đăng nhập thì yêu cầu bị chặn `401` mà chưa hề chạy vào `LessonController`.',
    answer = 'Nó gặp **`SecurityFilterChain` trước**. Đây là dãy bộ lọc đứng bên ngoài cửa trước khi yêu cầu chạm tới `DispatcherServlet` và `LessonController`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'spring-mvc-va-luong-xu-ly-request')
  AND question_order = 2;

UPDATE lessons
SET title = 'Phân tách Entity và DTO record kèm Jakarta Validation 3.1',
    summary = 'Vì sao không bao giờ trả thẳng bảng User trong database ra JSON — học cách tách gói dữ liệu đầu vào/đầu ra bằng record và tự kiểm tra dữ liệu bằng @Valid.',
    teaching_goal = 'Giải thích được rủi ro rò rỉ dữ liệu mật khẩu và lỗ hổng tự sửa quyền (Mass Assignment) khi dùng thẳng Entity, đồng thời tự viết DTO có ràng buộc @NotBlank, @Email, @Size.',
    problem_statement = 'Nhận hoặc trả thẳng Entity JPA ở Controller có thể làm lộ cột passwordHash ra JSON và cho phép kẻ xấu tự gửi kèm "role": "ADMIN" khi đăng ký.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Đối tượng bảng dữ liệu (Entity)** là lớp ánh xạ trực tiếp với các cột trong PostgreSQL (như `User.java`). Còn **đối tượng truyền dữ liệu (DTO — Data Transfer Object)** là cái hộp riêng chỉ đựng đúng những thông tin bạn muốn **nhận vào** từ trình duyệt hoặc **trả ra** cho người dùng xem.

Ở Bài 2.1, ta thấy `Controller` tự biến đối tượng Java thành JSON để trả về. Câu hỏi sống còn đặt ra ngay lúc này là: **chúng ta có nên trả thẳng luôn đối tượng `User` trong database ra JSON không?** Câu trả lời chắc chắn là **KHÔNG**!

## 2. Rắc rối thực tế khi chưa có nó
Mở thử file `auth/model/User.java` trong dự án — bên trong có cột **`passwordHash`** (chuỗi mật khẩu đã băm) và cột **`role`** (vai trò `LEARNER` hay `ADMIN`).

Nếu ở API đăng ký `POST /api/v1/auth/register`, bạn lười tạo DTO mà nhận thẳng `@RequestBody User user`, kẻ xấu chỉ cần gửi JSON như sau:

```json
{
  "fullName": "Người dùng lạ",
  "email": "hack@demo.dev",
  "passwordHash": "123456",
  "role": "ADMIN"
}
```

Thế là hắn **tự phong cho mình quyền `ADMIN`**! Lỗi này trong bảo mật gọi là **gán dữ liệu hàng loạt (Mass Assignment)**. Và nếu bạn trả thẳng `User` ra API, cột `passwordHash` cũng bị lộ ngay trong tab Network của trình duyệt.

## 3. Tại sao rắc rối này lại xảy ra?
Vì **bảng database** và **hợp đồng giao tiếp API** có hai nhiệm vụ hoàn toàn khác nhau. Bảng `users` bắt buộc phải giữ thông tin nhạy cảm (`passwordHash`, `updatedAt`, các quan hệ tải chậm). Nếu dùng chung một lớp cho cả hai việc, sớm muộn bạn cũng để lọt thứ không nên lộ hoặc cho phép người dùng sửa thứ không được phép sửa!

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung quầy ngân hàng:
- **Entity (`User`)** giống như **sổ gốc nội bộ của ngân hàng** — có cả chữ ký mẫu, mã bảo mật, lịch sử kiểm tra nội bộ.
- **DTO (`UserResponse`)** giống như **tờ phiếu sao kê giao dịch** in đưa cho khách — chỉ hiện tên, email, ngày tạo tài khoản, tuyệt đối không in mật khẩu hay ghi chú nội bộ!

> **Giới hạn của phép ẩn dụ:** Tờ phiếu sao kê chỉ dùng để xem (chiều đi ra). Trong lập trình web, ta thường tách riêng luôn cả **DTO đầu vào** (như `RegisterRequest` — tờ đơn khách điền) và **DTO đầu ra** (như `UserResponse` — tờ biên nhận in trả lại).

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/dto/RegisterRequest.java`** để xem DTO đầu vào có sẵn nhãn kiểm tra (Jakarta Validation):

```java
public record RegisterRequest(
        @NotBlank(message = "Họ và tên không được để trống")
        @Size(max = 150, message = "Họ và tên không được vượt quá 150 ký tự")
        String fullName,

        @NotBlank(message = "Email không được để trống")
        @Email(message = "Email không đúng định dạng")
        @Size(max = 255, message = "Email không được vượt quá 255 ký tự")
        String email,

        @NotBlank(message = "Mật khẩu không được để trống")
        @Size(min = 6, max = 100, message = "Mật khẩu phải từ 6 đến 100 ký tự")
        String password,

        @Size(max = 150, message = "Mục tiêu học tập không được vượt quá 150 ký tự")
        String learningGoal
) {
}
```

Để ý: trong `RegisterRequest` **không hề có ô `role`**, nên dù kẻ xấu có gửi kèm `"role": "ADMIN"` thì nó cũng bị phớt lờ hoàn toàn! `AuthService.register()` luôn tự gán cứng `UserRole.LEARNER`.

Và xem DTO đầu ra tại **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/dto/UserResponse.java`**:

```java
public record UserResponse(
        Long id,
        String email,
        String fullName,
        String learningGoal,
        UserRole role,
        Instant createdAt
) {
    public static UserResponse from(User user) {
        return new UserResponse(
                user.getId(),
                user.getEmail(),
                user.getFullName(),
                user.getLearningGoal(),
                user.getRole(),
                user.getCreatedAt()
        );
    }
}
```

Hoàn toàn **không có `passwordHash`** — lộ không được dù bạn có cố tình gọi API bao nhiêu lần đi nữa!

## 6. Cách hoạt động từng bước
1. **Trình duyệt gửi JSON** từ form đăng ký lên `POST /api/v1/auth/register`.
2. **Spring đổ JSON vào `RegisterRequest`**, bỏ qua các trường thừa lạ mặt.
3. **Nhờ chữ `@Valid` trong `AuthController`**, bộ kiểm tra Jakarta Validation soát lần lượt `@NotBlank`, `@Email`, `@Size`. Nếu có ô sai, nó dừng ngay và **không cho chạy vào `AuthService`**.
4. **Hợp lệ thì `AuthService` tạo Entity `User`**, băm mật khẩu, lưu vào PostgreSQL.
5. **Cuối cùng `UserResponse.from(saved)`** chỉ chắt lọc đúng 6 thông tin an toàn rồi trả JSON về React.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Quên chữ `@Valid` ở Controller:** Dù bạn có gắn cả chục `@NotBlank`, `@Email` trong `RegisterRequest`, nếu ở `AuthController` quên viết `@Valid @RequestBody RegisterRequest request` thì Spring **không hề kiểm tra**!
- **Bỏ quên giới hạn độ dài (`@Size`):** Xem `lesson/dto/UpdateLessonProgressRequest.java` — dự án đặt `@Size(max = 5000)` cho ghi chú cá nhân để chặn người dùng cố tình gửi đoạn văn 50 MB làm đầy bộ nhớ server.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Đừng bao giờ nhận hay trả thẳng Entity database ra API — hãy tách riêng DTO đầu vào (có `@Valid`) và DTO đầu ra (chỉ giữ thông tin an toàn).** Nhờ dùng `record` của Java 21, việc tách này cực kỳ ngắn gọn.

Nhưng bây giờ thử nghĩ tiếp: khi `@Valid` phát hiện người dùng gõ sai email và mật khẩu ngắn, hoặc khi `CourseService` không tìm thấy slug khóa học, **làm sao để mọi API cùng trả về một mẫu JSON báo lỗi tiếng Việt gọn gàng duy nhất thay vì mỗi nơi một kiểu?** Hẹn gặp bạn ở **Bài 2.3: Xử lý lỗi tập trung & ProblemDetail**!',
    key_takeaways = 'Entity (như User) chỉ dùng để nối với bảng database, không phơi trực tiếp ra API|Gói dữ liệu truyền tải (DTO) dạng record chỉ chứa đúng những ô được phép nhận hoặc trả|Gắn nhãn kiểm tra (@NotBlank, @Email, @Size) + @Valid để chặn dữ liệu sai ngay ở cửa Controller|Cấu hình open-in-view: false cũng nhắc ta đổi dữ liệu sang DTO sạch trước khi rời tầng Service'
WHERE slug = 'phan-tach-entity-dto-va-jakarta-validation';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Một bạn đồng đội đã gắn `@Email` và `@Size(min = 6)` đầy đủ trong `RegisterRequest.java`, nhưng khi gọi `POST /api/v1/auth/register` bằng mật khẩu `"12"` API vẫn cho đăng ký thành công! Bạn ấy quên chi tiết nào?',
    hint = 'Hãy nhìn vào chữ ký phương thức `register(...)` bên trong `AuthController.java`.',
    answer = 'Bạn ấy quên gắn annotation **`@Valid`** ngay trước `@RequestBody RegisterRequest request`! Không có `@Valid`, Spring MVC sẽ không kích hoạt Jakarta Validation để kiểm tra các ràng buộc trong DTO.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'phan-tach-entity-dto-va-jakarta-validation')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Nêu 2 lý do quan trọng nhất khiến `SpringCourseBE` phải trả về `UserResponse` thay vì trả thẳng entity `User` ở API `/api/v1/auth/me`.',
    hint = 'Hãy nhìn vào các field có trong `User.java` nhưng KHÔNG có trong `UserResponse.java`, và nghĩ tới cấu hình `open-in-view: false`.',
    answer = '1) Không làm lộ cột nhạy cảm `passwordHash` ra JSON trên trình duyệt. 2) Tách bạch hợp đồng API với bảng database, tránh lỗi `LazyInitializationException` khi `open-in-view: false`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'phan-tach-entity-dto-va-jakarta-validation')
  AND question_order = 2;

UPDATE lessons
SET title = 'Xử lý lỗi tập trung với @RestControllerAdvice và ProblemDetail (RFC 9457)',
    summary = 'Gom toàn bộ việc bắt lỗi API về một nơi duy nhất (GlobalExceptionHandler) để trả JSON đồng nhất tiếng Việt — và hiểu chuẩn lỗi quốc tế ProblemDetail.',
    teaching_goal = 'Hiểu cơ chế @RestControllerAdvice, phân biệt lỗi ở tầng Controller/Service với lỗi ở tầng Security Filter (401/403), và biết cách áp dụng chuẩn ProblemDetail (RFC 9457).',
    problem_statement = 'Nếu viết try/catch rải rác trong từng Controller, định dạng JSON báo lỗi giữa các API sẽ lệch nhau và rất dễ vô tình trả HTML lỗi mặc định hoặc lộ stacktrace.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Bộ xử lý lỗi tập trung (`@RestControllerAdvice`)** là một lớp đứng gác chung cho tất cả Controller: hễ bất kỳ API nào ném ra lỗi (không tìm thấy, trùng email, sai dữ liệu đầu vào), nó tự động đón lấy và đổi thành **một mẫu JSON báo lỗi gọn đẹp duy nhất**.

Tiếp nối Bài 2.2: giờ đây `RegisterRequest` đã có `@Valid` để bắt lỗi email sai định dạng, còn `AuthService` ném `EmailAlreadyExistsException` khi đăng ký trùng email. Nếu không có ai gom các lỗi đó lại, trình duyệt React (`AuthPage.tsx`) sẽ không biết phải đọc dòng thông báo lỗi ở đâu để hiện màu đỏ cho người dùng xem!

## 2. Rắc rối thực tế khi chưa có nó
Khi không có chỗ đón lỗi chung, mỗi Controller phải tự viết `try/catch` lặp đi lặp lại. Rồi người viết A trả `{ "error": "Không tìm thấy" }`, người viết B trả `{ "msg": "Not found" }`, còn chỗ quên bắt thì Spring ném thẳng trang **HTML Whitelabel Error** xấu xí.

Phía Frontend `SpringCourseFE` lúc đó sẽ rối tung lên vì không biết phải đọc trường `error`, `msg` hay `message`!

## 3. Tại sao rắc rối này lại xảy ra?
Trong Java, khi một lỗi xảy ra mà không có ai bắt ở gần, nó sẽ **bay ngược dần lên trên** theo danh sách hàm đã gọi (Repository → Service → Controller → `DispatcherServlet`). Nếu không đặt sẵn một “lưới hứng” chung ở trên cùng, `DispatcherServlet` sẽ dùng kiểu báo lỗi mặc định của server.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng một **bệnh viện lớn**: thay vì mỗi bác sĩ tự ghi đơn thuốc trên giấy nháp một kiểu chữ khác nhau khiến quầy thuốc đọc không hiểu, cả bệnh viện quy định dùng chung **một mẫu phiếu chuẩn** — có ô mã bệnh (HTTP status), ô mô tả rõ ràng (message), và dấu thời gian (timestamp).

> **Giới hạn của phép ẩn dụ:** Mẫu phiếu của bệnh viện chỉ dùng cho bác sĩ bên trong. Ở ứng dụng web, có những lỗi bị chặn **ngay ngoài cổng bảo vệ** (`SecurityFilterChain` — lỗi `401` khi thiếu JWT) nên không bao giờ bước tới phòng bác sĩ (`GlobalExceptionHandler`) được!

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/common/exception/GlobalExceptionHandler.java`**:

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiResponse<Void>> handleNotFound(ResourceNotFoundException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ApiResponse.error(ex.getMessage()));
    }

    @ExceptionHandler(EmailAlreadyExistsException.class)
    public ResponseEntity<ApiResponse<Void>> handleEmailExists(EmailAlreadyExistsException ex) {
        return ResponseEntity.status(HttpStatus.CONFLICT)
                .body(ApiResponse.error(ex.getMessage()));
    }

    @ExceptionHandler(UnauthorizedException.class)
    public ResponseEntity<ApiResponse<Void>> handleUnauthorized(UnauthorizedException ex) {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ApiResponse.error(ex.getMessage()));
    }
}
```

Mỗi hàm nhỏ chỉ việc đổi **1 loại lỗi Java** sang **1 mã HTTP chuẩn**:
- Không tìm thấy khóa học/bài học → `404 Not Found`.
- Đăng ký trùng email → `409 Conflict`.
- Sai email/mật khẩu → `401 Unauthorized`.

Và cả 3 đều trả về đúng một vỏ bọc **`ApiResponse.error(message)`** có `{ success: false, message: "...", data: null, timestamp: "..." }`. Nhờ vậy bên `AuthPage.tsx`, bạn chỉ cần đọc đúng một chỗ duy nhất: `error.response.data.message`!

Khi muốn làm việc với nhiều đối tác bên ngoài (ứng dụng mobile, hệ thống công ty khác), Spring Boot có sẵn mẫu lỗi chuẩn quốc tế **`ProblemDetail` (RFC 9457)**:

```java
@ExceptionHandler(ResourceNotFoundException.class)
public ProblemDetail handleNotFoundAsProblemDetail(ResourceNotFoundException ex) {
    ProblemDetail detail = ProblemDetail.forStatusAndDetail(HttpStatus.NOT_FOUND, ex.getMessage());
    detail.setTitle("Không tìm thấy tài nguyên LMS");
    detail.setType(URI.create("https://springleaf.dev/errors/not-found"));
    detail.setProperty("timestamp", Instant.now());
    return detail;
}
```

## 6. Cách hoạt động từng bước
1. **Lỗi phát sinh ở Service hoặc Validation:** Ví dụ `AuthService` ném `EmailAlreadyExistsException`.
2. **Lỗi bay ra khỏi `AuthController`:** Spring thấy có lớp gắn `@RestControllerAdvice`.
3. **Khớp đúng hàm `@ExceptionHandler`:** Spring chuyển lỗi vào `handleEmailExists(...)`.
4. **Trả về JSON sạch sẽ:** Trình duyệt nhận mã `409` kèm câu tiếng Việt *“Email này đã được đăng ký...”* và hiện thẳng lên khung đỏ của `AuthPage.tsx`.
5. **Với lỗi không lường trước (`Exception.class`):** Trả `500` kèm câu an toàn chung chung, **không bao giờ** lộ stacktrace nhạy cảm ra ngoài!

## 7. Cạm bẫy hay gặp & Cách tránh
Một câu hỏi rất hay bị hỏi khi phỏng vấn: **“Vì sao mình đã viết `@ExceptionHandler` bắt lỗi `401`, nhưng khi không gửi JWT gọi `/api/v1/lessons/ioc-di-va-application-context`, hàm đó không hề chạy?”**

Đáp án rất đơn giản: lỗi thiếu JWT bị **`SecurityFilterChain` chặn từ bên ngoài trước khi chạm tới Controller**. Vì vậy trong `auth/security/SecurityConfig.java`, dự án đã viết riêng `authenticationEntryPoint` và `accessDeniedHandler` để tự ghi đúng chuỗi JSON `ApiResponse.error(...)`!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Chốt gọn hai câu: **Dùng `@RestControllerAdvice` (`GlobalExceptionHandler`) để gom toàn bộ lỗi từ Controller/Service về một mẫu JSON duy nhất, và đừng quên tự trả JSON cho lỗi `401`/`403` ngay ở `SecurityConfig`.** Khi làm API cho nhiều bên thứ ba, bạn có thể dùng chuẩn quốc tế `ProblemDetail`.

Bây giờ API của chúng ta đã chuẩn cả đầu vào lẫn báo lỗi. Nhưng vài tháng sau, khi ta cần **đổi lớn cấu trúc JSON của `/api/v1/courses`** mà không làm hỏng bản ứng dụng React hay mobile cũ đang chạy — ta phải làm sao? Hãy sang **Bài 2.4: API Versioning gốc trong Spring Boot 4.2**!',
    key_takeaways = 'Gắn @RestControllerAdvice trên GlobalExceptionHandler để bắt lỗi tập trung cho toàn bộ Controller|Mọi lỗi trong SpringCourseBE đều trả về chung một mẫu ApiResponse.error(message) tiếng Việt|Lỗi 401/403 xảy ra ngay tại cổng SecurityFilterChain trước khi vào Controller nên phải tự trả JSON ở SecurityConfig|ProblemDetail (RFC 9457) là chuẩn báo lỗi quốc tế giúp mọi ứng dụng client dễ đọc thống nhất'
WHERE slug = 'xu-ly-loi-tap-trung-problem-detail';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Khi khách chưa đăng nhập gọi `GET /api/v1/progress/summary`, vì sao JSON báo lỗi `401` được tạo ra bởi `SecurityConfig.java` chứ không phải bởi `GlobalExceptionHandler.java`?',
    hint = 'So sánh vị trí đứng của `SecurityFilterChain` và `DispatcherServlet` mà ta học ở Bài 2.1.',
    answer = 'Vì `SecurityFilterChain` chạy **trước** khi yêu cầu chạm tới `DispatcherServlet` và Controller. `@RestControllerAdvice` chỉ bắt được lỗi bay ra từ Controller/Service, nên lỗi `401`/`403` ở tầng Filter phải do `authenticationEntryPoint` trong `SecurityConfig` trả về.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'xu-ly-loi-tap-trung-problem-detail')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Trong `GlobalExceptionHandler.java`, vì sao nhánh cuối cùng bắt `Exception.class` chỉ trả câu chung *“Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau.”* chứ không trả thẳng `ex.getMessage()`?',
    hint = 'Thử tưởng tượng nếu `ex` là một lỗi SQL chứa tên bảng, địa chỉ cổng hoặc mật khẩu.',
    answer = 'Để tránh **lộ thông tin kỹ thuật nội bộ** (tên bảng, câu SQL, stacktrace) ra ngoài cho kẻ xấu lợi dụng. Lỗi chi tiết chỉ nên ghi vào log nội bộ cho lập trình viên xem.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'xu-ly-loi-tap-trung-problem-detail')
  AND question_order = 2;

UPDATE lessons
SET title = 'API Versioning gốc trên @RequestMapping trong Spring Boot 4.2',
    summary = 'Làm sao nâng cấp cấu trúc trả về của CourseController mà không làm sập các bản Frontend/Mobile cũ — hiểu quy tắc quản lý phiên bản API và tính năng mới của Spring Boot 4.2.',
    teaching_goal = 'Phân biệt thay đổi tương thích ngược vs phá vỡ hợp đồng API, và nắm cách dùng thuộc tính version gốc trong Spring Boot 4.2.',
    problem_statement = 'Nếu đổi trực tiếp kiểu dữ liệu của field `durationHours` trong `CourseResponse`, toàn bộ bản ứng dụng cũ đang gọi `/api/v1/courses` sẽ lập tức lỗi.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Đánh phiên bản API (API Versioning)** là cách cho phép phiên bản cũ và phiên bản mới của một API cùng chạy song song, để những ứng dụng khách (Frontend cũ, app điện thoại chưa cập nhật) không bị sập khi bạn đổi cấu trúc dữ liệu.

Mở thử các Controller trong `SpringCourseBE`, bạn sẽ thấy tất cả đều có chữ **`/v1/`** ở đầu đường dẫn: `/api/v1/courses`, `/api/v1/auth`, `/api/v1/progress`. Chữ `v1` đó không phải trang trí cho đẹp — nó chính là “bảo hiểm” cho tương lai dự án!

## 2. Rắc rối thực tế khi chưa có nó
Giả sử hôm nay `SpringCourseBE` đang chạy ngoài thực tế và có hàng nghìn người dùng đang cài app điện thoại đọc API `/api/v1/courses`. Tuần sau bạn muốn đổi `techStack` từ một chuỗi `"Spring Boot 4.2 · Java 21"` thành mảng `["Spring Boot 4.2", "Java 21"]`.

Nếu bạn sửa thẳng `CourseResponse.java`, **mọi chiếc điện thoại chưa kịp cập nhật app** vẫn gọi `.split("·")` trên một mảng JSON → **sập app ngay tức thì!**

## 3. Tại sao rắc rối này lại xảy ra?
Khi bạn phát hành một API ra ngoài, cấu trúc JSON đó trở thành một **lời hứa (hợp đồng)** với mọi ứng dụng đang gọi nó. Trong Spring Boot 3.4.5 cũ, framework chưa hỗ trợ quản lý phiên bản sẵn, nên nhiều đội phải copy-paste cả một class `CourseV2Controller` rất tốn công bảo trì.

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung thành phố cần xây một cây cầu mới rộng hơn cho ô tô. Thay vì **đập bỏ ngay cây cầu cũ** khiến xe máy tắc đường cả tháng, người ta giữ nguyên cầu cũ (`v1`) cho xe đang đi và mở thêm làn cầu vượt mới (`v2`) ngay bên cạnh, rồi hẹn ngày chuyển dần sang cầu mới.

> **Giới hạn của phép ẩn dụ:** Xây thêm làn cầu chỉ tốn 1 lần tiền. Còn giữ 2–3 phiên bản API song song đòi hỏi bạn phải kiểm thử và bảo trì **cả hai** — nên đừng đẻ phiên bản mới một cách bừa bãi!

## 5. Cách dự án SpringCourseBE giải quyết
Hiện tại trên **Spring Boot 3.4.5**, `SpringCourseBE` đặt sẵn tiền tố `/api/v1/` trong `@RequestMapping`. Khi nâng lên **Spring Boot 4.2**, bạn thậm chí không cần nhân bản Controller — chỉ cần gắn thuộc tính **`version`** trực tiếp ngay trên `@GetMapping` trong cùng một `CourseController`:

```java
@RestController
@RequestMapping("/api/courses")
public class CourseController {

    private final CourseService courseService;

    public CourseController(CourseService courseService) {
        this.courseService = courseService;
    }

    @GetMapping(version = "1.0")
    public ApiResponse<List<CourseResponse>> getCoursesV1() {
        return ApiResponse.ok(courseService.getPublishedCourses(null, null, null));
    }

    @GetMapping(version = "2.0")
    public ApiResponse<List<CourseSummaryV2>> getCoursesV2() {
        return ApiResponse.ok(courseService.getPublishedCoursesV2());
    }
}
```

Và chọn cách client báo phiên bản trong `application.yml` (ví dụ gửi qua header `API-Version`):

```yaml
spring:
  mvc:
    apiversion:
      use:
        header: API-Version
      default: 1.0
```

## 6. Cách hoạt động từng bước
1. **Khách cũ gọi API không kèm header** → Spring dùng bản mặc định `1.0`, chạy `getCoursesV1()`, app cũ không hề biết có bản mới và vẫn chạy bình thường.
2. **Khách mới gọi kèm header `API-Version: 2.0`** → Spring định tuyến thẳng vào `getCoursesV2()` với cấu trúc JSON mới sạch hơn.
3. **Thông báo ngừng hỗ trợ (deprecation):** Sau vài tháng khi đa số người dùng đã cập nhật app, bạn mới lên lịch tắt bản `1.0`.

## 7. Cạm bẫy hay gặp & Cách tránh
Sai lầm phổ biến nhất là **tăng lên `v2` cho những thay đổi rất nhỏ**:
- **Thay đổi tương thích ngược** (ví dụ thêm trường mới `progressPercent` vào `CourseResponse` mà không xóa hay đổi kiểu trường cũ): app cũ vẫn đọc bình thường → **giữ nguyên `v1`**.
- **Thay đổi phá vỡ hợp đồng** (xóa field, đổi `String` thành `List<String>`, đổi mã lỗi): **mới tăng lên `v2`**.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Chỉ tăng phiên bản API khi đổi kiểu hoặc xóa trường làm gãy client cũ; Spring Boot 4.2 cho phép đặt thẳng `version = "1.0"` / `"2.0"` trên `@GetMapping` trong cùng một Controller cho gọn.**

Nói về “hợp đồng API” thì làm sao để người khác (và chính bạn) dễ dàng xem danh sách tất cả API của `SpringCourseBE` và bấm test trực tiếp? Và nếu một dịch vụ khác muốn gọi ngược sang `SpringCourseBE` thì nên dùng công cụ gì? Ta sẽ khép lại Mô-đun 2 ở **Bài 2.5: RestClient, `@HttpExchange` & OpenAPI 3.1**!',
    key_takeaways = 'Chỉ tăng phiên bản API khi có thay đổi phá vỡ hợp đồng (xóa field, đổi kiểu, đổi ý nghĩa)|Thêm field tùy chọn mới (như progressPercent) là tương thích ngược nên giữ nguyên v1|Spring Boot 4.2 hỗ trợ thuộc tính version ngay trên @GetMapping thay vì phải nhân bản nhiều Controller v1/v2'
WHERE slug = 'api-versioning-goc-trong-spring-boot-4';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Bạn muốn thêm một trường mới tên là `shortBadge` vào cuối `CourseResponse` (tất cả trường cũ giữ nguyên tên và kiểu). Có bắt buộc phải tạo thêm API `/api/v2/courses` không?',
    hint = 'Hỏi xem bản `SpringCourseFE` cũ đang đọc JSON có bị lỗi nếu xuất hiện thêm 1 trường lạ mà nó chưa dùng tới không.',
    answer = 'Không bắt buộc! Đây là **thay đổi tương thích ngược** — client cũ chỉ đọc những trường nó cần và bỏ qua trường mới, nên giữ nguyên `v1` là gọn nhẹ và hợp lý nhất.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'api-versioning-goc-trong-spring-boot-4')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Nếu bạn có cả 2 hàm `version = "1.0"` và `version = "2.0"` trên cùng đường dẫn `/api/courses`, lợi ích lớn nhất so với việc tạo 2 file `CourseV1Controller` và `CourseV2Controller` là gì?',
    hint = 'Nghĩ tới việc đọc code, tìm kiếm và bảo trì về lâu dài.',
    answer = 'Tất cả mã điều hướng cho tài nguyên khóa học nằm chung một chỗ (`CourseController`), dùng chung rõ ràng cách đặt phiên bản của framework (header/query/path) thay vì tự nhân bản nhiều lớp giống nhau.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'api-versioning-goc-trong-spring-boot-4')
  AND question_order = 2;

UPDATE lessons
SET title = 'Gọi API hiện đại với RestClient, @HttpExchange và tài liệu hóa OpenAPI 3.1',
    summary = 'Khám phá trang Swagger UI đang chạy sẵn trong SpringCourseBE nhờ OpenApiConfig.java, và cách viết HTTP client hiện đại bằng RestClient / @HttpExchange thay cho RestTemplate cũ.',
    teaching_goal = 'Biết cách khai báo nút Authorize JWT trên Swagger UI (OpenAPI 3.1) và dùng @HttpExchange + RestClient gọn sạch khi backend cần gọi sang dịch vụ HTTP khác.',
    problem_statement = 'Tài liệu API viết bằng tay rất nhanh bị cũ lệch với code; còn dùng RestTemplate cũ để gọi API khác lại rườm rà và dễ quên đặt timeout.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**OpenAPI (Swagger UI)** là công cụ tự đọc code Controller của bạn để tạo ra một **trang tài liệu tương tác trực tiếp** — mở `http://localhost:8080/swagger-ui.html` là bấm test API được ngay! Còn **`RestClient` & `@HttpExchange`** là cách hiện đại để một backend Spring gọi sang một dịch vụ web khác mà không phải viết nhiều dòng nối URL thủ công.

Đây là hai đầu của cùng một cây cầu: một đầu giúp **người khác gọi vào `SpringCourseBE` dễ dàng**, đầu kia giúp **`SpringCourseBE` gọi ra ngoài gọn gàng**.

## 2. Rắc rối thực tế khi chưa có nó
Nếu không có Swagger tự động, mỗi lần bạn thêm một API mới hay sửa tham số lọc, bạn lại phải mở file Word/Google Docs cập nhật bằng tay — và thường chỉ sau 2 tuần là tài liệu sai khác hẳn code thật!

Còn ở chiều gọi ra ngoài, nếu dùng `RestTemplate` đời cũ để gọi sang một hệ thống khác, bạn phải tự lắp chuỗi URL, tự gắn header và dùng những kiểu `ParameterizedTypeReference` khá khó đọc cho danh sách `List<CourseResponse>`.

## 3. Tại sao rắc rối này lại xảy ra?
Vì code thay đổi mỗi ngày, bất kỳ tài liệu nào **tách rời khỏi code** đều nhanh chóng bị lỗi thời. Tương tự, `RestTemplate` đã cũ và ngừng thêm tính năng mới, trong khi `WebClient` lại yêu cầu cả mô hình bất đồng bộ khá nặng nề nếu bạn chỉ cần gọi API đồng bộ đơn giản.

## 4. Ví dụ đời thường để dễ hình dung
- **OpenAPI / Swagger UI** giống như **quyển thực đơn nhà hàng được in tự động từ danh sách món trong bếp**: bếp có món mới hoặc đổi yêu cầu (như “phải có thẻ thành viên VIP”) là thực đơn cập nhật ngay.
- **`@HttpExchange`** giống như **danh bạ quay số nhanh**: bạn chỉ cần bấm tên `getCourses(BEGINNER)`, hệ thống tự bấm đủ số điện thoại đường dài, tự gắn thẻ xác thực và đọc lại kết quả cho bạn.

> **Giới hạn của phép ẩn dụ:** Gọi điện sang một nhà hàng khác vẫn có thể bị máy bận hoặc không ai nhấc máy. Trong code thật, lời gọi HTTP ra ngoài luôn có thể bị treo mạng nên **bắt buộc phải đặt thời gian chờ tối đa (timeout)**.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/common/config/OpenApiConfig.java`**:

```java
@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI lmsOpenAPI() {
        return new OpenAPI()
                .components(new Components()
                        .addSecuritySchemes("bearerAuth", new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")
                                .description("Access Token (JWT, sống 15 phút)")))
                .info(new Info()
                        .title("Java & Spring Boot LMS API")
                        .description("REST API cho nền tảng học trực tuyến khóa học Java và Java Spring Boot.")
                        .version("v1"));
    }
}
```

Khối `addSecuritySchemes("bearerAuth", ...)` chính là lý do góc phải trên của Swagger UI có nút **Authorize** để bạn dán Access Token vào và test thẳng các API bảo mật như `GET /api/v1/lessons/{slug}`!

Còn nếu có một dịch vụ khác muốn gọi vào `SpringCourseBE` theo phong cách **Spring hiện đại**, chỉ cần khai báo một `interface` với **`@HttpExchange`**:

```java
@HttpExchange("/api/v1")
public interface CourseCatalogClient {

    @GetExchange("/courses")
    ApiResponse<List<CourseResponse>> getCourses(@RequestParam("level") CourseLevel level);

    @GetExchange("/health")
    ApiResponse<Map<String, String>> health();
}
```

Nhìn giống hệt `CourseController`, cực kỳ sạch và không có chuỗi URL rối rắm nào!

## 6. Cách hoạt động từng bước
1. **Lúc bật server:** Thư viện `springdoc-openapi` quét các `@RestController`, `@Operation` và DTO của dự án rồi dựng sẵn file mô tả chuẩn OpenAPI 3.1 tại `/v3/api-docs`.
2. **Khi mở `/swagger-ui.html`:** Giao diện đọc mô tả đó và cho bạn điền tham số, dán JWT và bấm “Execute” ngay trên trình duyệt.
3. **Khi dùng `@HttpExchange` gọi ra ngoài:** Spring tự tạo một lớp thực thi ngầm dựa trên **`RestClient`**, gửi HTTP thật, nhận JSON và chuyển thẳng về `ApiResponse<List<CourseResponse>>`.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Quên gắn `security = @SecurityRequirement(name = "bearerAuth")`** trên các API cần đăng nhập (như `LessonController.java` và `ProgressController.java` đang làm) khiến Swagger UI không gửi kèm header `Authorization` khi bạn bấm test.
- **Quên đặt timeout trên `RestClient`:** Nếu máy chủ đối tác treo không trả lời, luồng của bạn sẽ bị giữ cứng mãi mãi cho tới khi server sập theo.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Để Swagger/OpenAPI tự sinh tài liệu sống ngay từ code Controller (kèm nút Authorize JWT), và dùng `RestClient` + `@HttpExchange` khi cần gọi dịch vụ HTTP khác gọn nhẹ.**

Xin chúc mừng bạn đã hoàn thành trọn **Mô-đun 2**! Tới lúc này yêu cầu web đã đi trơn tru qua `DispatcherServlet`, qua DTO có `@Valid`, qua `GlobalExceptionHandler`. Giờ ta bước xuống tầng sâu hơn của tòa nhà — **Cơ sở dữ liệu PostgreSQL & Spring Data JPA**. Ở **Bài 3.1**, có một chuyện cực kỳ thú vị ngay trong `AuthService.java`: vì sao gọi `existing.revoke()` mà **không hề gọi `save()`**, database vẫn tự cập nhật?',
    key_takeaways = 'OpenApiConfig.java tự sinh tài liệu tương tác /swagger-ui.html kèm nút Authorize để gắn Bearer JWT|@HttpExchange biến lời gọi HTTP ra dịch vụ ngoài thành một interface Java gọn như Controller|Dùng RestClient thay cho RestTemplate cũ cho các tác vụ gọi đồng bộ|Luôn đặt giới hạn thời gian chờ (timeout) khi gọi sang máy chủ khác để tránh treo luồng'
WHERE slug = 'restclient-http-exchange-va-openapi';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao trong `OpenApiConfig.java` của dự án, ta cần khai báo `addSecuritySchemes("bearerAuth", ...)` với `.scheme("bearer")`?',
    hint = 'Hãy nghĩ tới cách bạn test `GET /api/v1/lessons/{slug}` trên giao diện Swagger UI.',
    answer = 'Để Swagger UI hiện nút **Authorize** cho phép người kiểm thử dán Access Token JWT vào và tự động đính kèm header `Authorization: Bearer <token>` khi gọi các API yêu cầu đăng nhập.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'restclient-http-exchange-va-openapi')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Khi bạn dùng `RestClient` để gọi sang một hệ thống bên ngoài nhưng quên cấu hình thời gian chờ tối đa (timeout), chuyện gì có thể xảy ra nếu hệ thống kia bị treo?',
    hint = 'Luồng xử lý (thread) của bạn sẽ làm gì trong lúc đợi câu trả lời?',
    answer = 'Luồng sẽ bị giữ kẹt chờ rất lâu hoặc vô hạn. Nếu nhiều người dùng cùng kích hoạt lời gọi đó, toàn bộ luồng xử lý của server sẽ cạn kiệt và ứng dụng ngừng phản hồi.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'restclient-http-exchange-va-openapi')
  AND question_order = 2;
