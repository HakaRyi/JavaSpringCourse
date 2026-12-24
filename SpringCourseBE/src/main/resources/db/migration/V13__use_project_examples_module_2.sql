UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Khi bạn mở `http://localhost:5173/courses` và chọn bộ lọc cấp độ **Cơ bản**, trình duyệt gửi một request HTTP tới `GET http://localhost:8080/api/v1/courses?level=BEGINNER`. Bài học này giúp bạn lần theo từng chặng đường request đi bên trong `SpringCourseBE` trước và sau khi chạm vào `CourseController`.

> **Ví dụ đời thường**: `DispatcherServlet` giống như quầy lễ tân trung tâm ở tòa nhà văn phòng — khách (HTTP request) luôn tới đúng quầy này trước, lễ tân hỏi danh bạ (`HandlerMapping`), chuyển đúng phòng ban (`CourseController`), rồi đóng gói thư trả lời gửi lại (JSON qua Jackson). *Ranh giới ẩn dụ*: lễ tân là người xử lý tuần tự, còn `DispatcherServlet` chạy đa luồng trên Tomcat theo mô hình Front Controller.

## 2. Chướng ngại đầu tiên
Nếu viết ứng dụng web Java bằng Servlet thuần, mỗi endpoint (`/courses`, `/courses/{slug}`, `/lessons/{slug}`) buộc bạn tự viết một class kế thừa `HttpServlet`, tự tách chuỗi URL bằng `substring`, tự đọc `level`, tự chuyển object `Course` thành chuỗi JSON bằng tay.

## 3. Tại sao điều đó xảy ra?
Servlet API ở tầng thấp chỉ cung cấp `HttpServletRequest` và `HttpServletResponse` thô. Khi ứng dụng có hàng chục API (như `CourseController`, `LessonController`, `ProgressController`, `AuthController`), việc lặp lại logic parse tham số, validate và serialize JSON sẽ biến codebase thành mớ hỗn độn.

## 4. Tìm ra giải pháp
`SpringCourseBE` dùng **Spring MVC** — bạn chỉ cần khai báo `@RestController` và để `DispatcherServlet` lo toàn bộ khâu định tuyến, chuyển kiểu enum `CourseLevel`, và trả JSON.

File `SpringCourseBE/src/main/java/com/springcourse/lms/course/controller/CourseController.java`:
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

    @GetMapping("/{slug}")
    public ApiResponse<CourseDetailResponse> getCourseBySlug(
            @PathVariable String slug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(courseService.getCourseBySlug(slug, learnerKey));
    }
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
Luồng xử lý một request `GET /api/v1/courses?level=BEGINNER` trong `SpringCourseBE`:
1. Request đi qua `SecurityFilterChain` (gồm `JwtAuthenticationFilter` đọc Bearer token nếu có).
2. `DispatcherServlet` hỏi `RequestMappingHandlerMapping` → khớp method `CourseController.getCourses`.
3. Argument Resolvers tự convert `"BEGINNER"` → `CourseLevel.BEGINNER`, `"q"` → `keyword`, và lấy `AuthenticatedUser` từ SecurityContext.
4. `CourseService` trả `List<CourseResponse>` bọc trong `ApiResponse`.
5. `HttpMessageConverter` (Jackson) serialize object thành JSON và ghi header `Content-Type: application/json`.

| Khía cạnh | Servlet thuần | `CourseController` (Spring MVC) |
| --- | --- | --- |
| Tách URL & query param | Tự parse chuỗi thủ công | `@PathVariable`, `@RequestParam` tự động |
| Convert `CourseLevel` | `CourseLevel.valueOf` + try/catch | Tự convert, sai kiểu trả `400` qua advice |
| Xuất JSON | Gọi serializer lặp lại từng chỗ | `@RestController` tự serialize qua Jackson |

## 6. Chướng ngại tiếp theo
Nếu người dùng gửi `?level=SUPER_PRO` không tồn tại trong enum `CourseLevel`, hoặc gửi `GET /api/v1/lessons/slug-khong-ton-tai`, chuyện gì xảy ra?

## 7. Tiến hóa giải pháp
Spring MVC ném `MethodArgumentTypeMismatchException` khi sai kiểu tham số và `ResourceNotFoundException` khi `CourseService` không tìm thấy slug. Cả hai đều được bắt tập trung tại `common/exception/GlobalExceptionHandler.java` thay vì viết `try/catch` rải rác trong `CourseController` hay `LessonController`.

## 8. Bức tranh toàn cảnh
Mỗi endpoint của `SpringCourseBE` (`HealthController`, `CourseController`, `LessonController`, `ProgressController`, `AuthController`) đều đi qua cùng một đường ray `DispatcherServlet`. Bài tiếp theo tập trung vào lớp bảo vệ dữ liệu đầu vào/đầu ra bằng **DTO và Jakarta Validation 3.1**.'
WHERE slug = 'spring-mvc-va-luong-xu-ly-request';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở song song hai file trong `SpringCourseBE`:
- Entity: `auth/model/User.java`
- DTO trả về: `auth/dto/UserResponse.java`
- DTO đầu vào: `auth/dto/RegisterRequest.java`

Nếu một ngày bạn trả thẳng entity `User` từ `AuthController`, toàn bộ cột `passwordHash` trong PostgreSQL sẽ bị xuất thẳng ra JSON trên trình duyệt! Bài học này giải thích vì sao phải tách bạch Entity và DTO kèm xác thực tự động bằng Jakarta Validation.

> **Ví dụ đời thường**: Entity giống như **sổ gốc ngân hàng** chứa cả chữ ký mẫu và mật khẩu giao dịch, còn DTO giống như **phiếu sao kê** chỉ in đúng thông tin khách hàng được phép xem. *Ranh giới ẩn dụ*: phiếu sao kê là bản in giấy, còn DTO `record` trong Java kiểm soát chặt cả việc đọc/ghi JSON và ngăn Mass Assignment.

## 2. Chướng ngại đầu tiên
Giả sử ở endpoint `POST /api/v1/auth/register`, ta nhận thẳng Entity `@RequestBody User user`. Kẻ xấu chỉ cần gửi thêm trường JSON:

```json
{
  "fullName": "Hacker",
  "email": "evil@demo.dev",
  "passwordHash": "123456",
  "role": "ADMIN"
}
```

Đó chính là lỗ hổng **Mass Assignment** — người dùng tự leo thang quyền thành `ADMIN` chỉ bằng cách thêm 1 dòng JSON!

## 3. Tại sao điều đó xảy ra?
Entity JPA phục vụ **ánh xạ bảng database** (có `id`, `passwordHash`, `role`, quan hệ lazy `@ManyToOne`). Nó không được thiết kế để làm hợp đồng giao tiếp HTTP với client bên ngoài. Nếu trả thẳng Entity ra JSON, Jackson còn vô tình kích hoạt lazy loading gây lỗi `LazyInitializationException` khi `spring.jpa.open-in-view: false` (đúng cấu hình trong `application.yml` của dự án).

## 4. Tìm ra giải pháp
`SpringCourseBE` tách biệt hoàn toàn **Request DTO** (có Jakarta Validation), **Response DTO** (chỉ chứa field an toàn), và **Entity**.

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/dto/RegisterRequest.java`:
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

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/dto/UserResponse.java`:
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

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Dùng thẳng Entity `User` | Tách `RegisterRequest` / `UserResponse` |
| --- | --- | --- |
| Lộ `passwordHash` | Rò rỉ trực tiếp trong JSON response | `UserResponse` không có field `passwordHash` |
| Mass Assignment (`role`) | Client có thể tự gửi `ADMIN` | `AuthService.register()` ép cứng `UserRole.LEARNER` |
| Kiểm tra dữ liệu | Dễ lưu email rỗng hoặc ghi chú quá dài | `@Valid` kiểm tra ngay trước khi vào Service |
| Tương thích `open-in-view: false` | Dễ nổ `LazyInitializationException` | Đã map sạch sang `record` trong transaction |

Hãy xem thêm `lesson/dto/UpdateLessonProgressRequest.java`: trường `personalNotes` được chặn `@Size(max = 5000)` để tránh client đẩy payload khổng lồ vào bảng `lesson_progress`.

## 6. Chướng ngại tiếp theo
Khi `RegisterRequest` có 2 lỗi cùng lúc (email sai định dạng và mật khẩu ngắn hơn 6 ký tự), phản hồi JSON mặc định của Spring trông khá khó đọc cho Frontend. Làm sao trả lỗi nhất quán, dễ hiển thị lên form `AuthPage.tsx`?

## 7. Tiến hóa giải pháp
Trong `SpringCourseBE`, `GlobalExceptionHandler` bắt `MethodArgumentNotValidException` và nối các thông báo tiếng Việt thân thiện từ annotation (`@NotBlank`, `@Email`, `@Size`) thành một thông điệp rõ ràng. Ở bài tiếp theo, ta sẽ xem cách nâng cấp từ `ApiResponse` tự định nghĩa sang chuẩn quốc tế **`ProblemDetail` (RFC 9457)**.

## 8. Bức tranh toàn cảnh
Tách Entity/DTO bằng Java `record` là quy ước xuyên suốt cả 3 module của dự án (`course/dto`, `lesson/dto`, `auth/dto`). Đây là lớp phòng thủ đầu tiên giúp API sạch, an toàn và dễ đồng bộ TypeScript với `SpringCourseFE`.'
WHERE slug = 'phan-tach-entity-dto-va-jakarta-validation';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở hai file trong `SpringCourseBE`:
- `common/exception/GlobalExceptionHandler.java`
- `common/response/ApiResponse.java`

Mỗi khi đăng ký trùng email (`409`), đăng nhập sai mật khẩu (`401`), không tìm thấy khóa học (`404`) hay sai validation (`400`), ứng dụng của bạn đều trả về **một cấu trúc JSON thống nhất** để `AuthPage.tsx` và `CoursesPage.tsx` hiển thị thông báo tiếng Việt rõ ràng. Bài học này phân tích cơ chế `@RestControllerAdvice` của dự án và cách tiến hóa sang chuẩn `ProblemDetail` (RFC 9457).

> **Ví dụ đời thường**: Thay vì mỗi bác sĩ tự viết đơn thuốc một kiểu chữ khác nhau khiến nhà thuốc bó tay, cả bệnh viện dùng chung một **mẫu đơn chuẩn** có ô chẩn đoán, mã bệnh và hướng dẫn. *Ranh giới ẩn dụ*: mẫu đơn giấy cần người đọc hiểu, còn `ProblemDetail` có sẵn các field chuẩn hóa để mọi client và API Gateway đọc tự động.

## 2. Chướng ngại đầu tiên
Nếu không có xử lý ngoại lệ tập trung, mỗi Controller phải viết `try/catch` riêng cho `ResourceNotFoundException`, `EmailAlreadyExistsException`, `UnauthorizedException`. Chỉ cần một chỗ quên bắt, Spring trả về Whitelabel Error HTML hoặc stacktrace lộ cấu trúc nội bộ.

## 3. Tại sao điều đó xảy ra?
Exception trong Java mặc định đi ngược lên call stack cho tới `DispatcherServlet`. Nếu không có một bộ đón lỗi toàn cục (cross-cutting concern), mã xử lý lỗi sẽ lặp lại khắp các Controller và định dạng JSON lỗi giữa `/auth`, `/courses`, `/lessons` nhanh chóng lệch nhau.

## 4. Tìm ra giải pháp
`SpringCourseBE` dùng `@RestControllerAdvice` tại `SpringCourseBE/src/main/java/com/springcourse/lms/common/exception/GlobalExceptionHandler.java`:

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

Đi kèm mẫu response thống nhất tại `common/response/ApiResponse.java`:
```java
public record ApiResponse<T>(
        boolean success,
        String message,
        T data,
        Instant timestamp
) {
    public static <T> ApiResponse<T> error(String message) {
        return new ApiResponse<>(false, message, null, Instant.now());
    }
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
Khi cần tích hợp nhiều client bên ngoài (mobile app, hệ thống đối tác), Spring Boot hỗ trợ sẵn chuẩn **RFC 9457 (`ProblemDetail`)**:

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

| Tiêu chí | `ApiResponse.error` (hiện tại trong dự án) | `ProblemDetail` (RFC 9457) |
| --- | --- | --- |
| Tương thích `SpringCourseFE` | Khớp trực tiếp `error.response.data.message` | Chuẩn hóa `type`, `title`, `status`, `detail` |
| Chuẩn công nghiệp | Định dạng riêng của dự án | Chuẩn IETF đa nền tảng (`application/problem+json`) |
| Lỗi validation từng field | Nối chuỗi bằng `; ` | Gắn thêm property `errors` dạng Map dễ tô đỏ từng input |

## 6. Chướng ngại tiếp theo
Lỗi `401` khi thiếu JWT trong `JwtAuthenticationFilter` không bao giờ chạm tới `Controller` nên `@RestControllerAdvice` **không thể bắt được**!

## 7. Tiến hóa giải pháp
Đó là lý do trong `auth/security/SecurityConfig.java` của dự án, chúng ta phải cấu hình thêm `authenticationEntryPoint` và `accessDeniedHandler` để ghi trực tiếp JSON `ApiResponse.error(...)` cho lỗi `401`/`403` xảy ra ngay tại tầng Filter!

## 8. Bức tranh toàn cảnh
Một chiến lược xử lý lỗi tốt phải bao phủ cả tầng **Controller/Service** (`GlobalExceptionHandler`) lẫn tầng **Security Filter** (`SecurityConfig`). Bài tiếp theo giải quyết bài toán nâng cấp API mà không làm gãy `SpringCourseFE` đang chạy.'
WHERE slug = 'xu-ly-loi-tap-trung-problem-detail';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy nhìn vào dòng `@RequestMapping` của toàn bộ Controller trong `SpringCourseBE`:
- `CourseController`: `@RequestMapping("/api/v1/courses")`
- `LessonController`: `@RequestMapping("/api/v1")`
- `AuthController`: `@RequestMapping("/api/v1/auth")`

Mọi endpoint đều đang mang tiền tố `/v1/`. Bài học này giúp bạn hiểu vấn đề khi cần thay đổi cấu trúc response của `CourseResponse` và cách **Spring Boot 4.2 / Spring Framework 7** giải quyết bằng **API Versioning gốc**.

> **Ví dụ đời thường**: Giống như một cây cầu cũ (v1) vẫn mở cho xe máy đi lại trong lúc thành phố xây làn cầu vượt mới (v2) ngay bên cạnh. *Ranh giới ẩn dụ*: cầu thật tốn bê tông, còn phiên bản API trong Spring Boot 4.2 chỉ cần thuộc tính `version` trên mapping.

## 2. Chướng ngại đầu tiên
Giả sử phiên bản sau bạn muốn `GET /api/v1/courses` đổi `durationHours` (số nguyên) thành `durationMinutes`, hoặc tách `techStack` từ chuỗi `"Spring Boot 4.2 · Java 21"` thành mảng `List<String>`. Nếu sửa thẳng `CourseResponse`, toàn bộ bản `SpringCourseFE` cũ đang gọi `.split("·")` sẽ crash ngay lập tức.

## 3. Tại sao điều đó xảy ra?
Trong Spring Boot 3.4.5, framework **chưa có API Versioning bậc nhất**. Đội ngũ thường phải tự nhân bản Controller (`CourseV1Controller`, `CourseV2Controller`), dẫn tới trùng URL khó bảo trì và thiếu cơ chế chuẩn để đọc phiên bản từ header/query/path.

## 4. Tìm ra giải pháp
Trên **Spring Boot 4.2**, bạn khai báo trực tiếp `version` trên `@GetMapping` trong cùng một `CourseController`:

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

Và bật chiến lược đọc phiên bản trong `application.yml` (ví dụ qua header `API-Version`):

```yaml
spring:
  mvc:
    apiversion:
      use:
        header: API-Version
      default: 1.0
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Cách quản lý phiên bản | URL hiện tại (`/api/v1/courses`) | Spring Boot 4.2 `version` |
| --- | --- | --- |
| Độ gọn Controller | Phải tạo thêm class mới khi đổi lớn | Giữ chung trong `CourseController` |
| Chiến lược định tuyến | Cố định trong đường dẫn URI | Chọn linh hoạt: Header, Query, MediaType, Path |
| Báo lỗi phiên bản cũ | Tự viết kiểm tra | Framework tự kiểm tra phiên bản được hỗ trợ |
| Hỗ trợ Swagger / OpenAPI | Hiển thị nhiều đường dẫn riêng | Mô tả rõ metadata phiên bản |

## 6. Chướng ngại tiếp theo
Đừng đổi `/api/v1/...` chỉ vì thêm một trường tùy chọn mới (ví dụ thêm `progressPercent` vào `CourseResponse` như chúng ta đã làm ở các bước trước). Phiên bản hóa tràn lan khiến bạn phải duy trì 3–4 bản code song song rất tốn kém.

## 7. Tiến hóa giải pháp
Quy tắc thực tế đang áp dụng trong `SpringCourseBE`:
- **Thay đổi tương thích ngược** (thêm field mới vào `CourseResponse`): giữ nguyên `v1`, không tăng version.
- **Thay đổi phá vỡ hợp đồng** (xóa field, đổi kiểu dữ liệu, đổi ý nghĩa mã lỗi): mới nâng lên `v2` và đặt lịch khai tử (deprecation) rõ ràng cho `v1`.

## 8. Bức tranh toàn cảnh
Biết cách tiến hóa API an toàn giúp hệ thống LMS sống lâu năm mà không làm gián đoạn ứng dụng frontend hay mobile. Bài cuối Mô-đun 2 sẽ đưa bạn sang giao tiếp HTTP hiện đại (`RestClient`, `@HttpExchange`) và tài liệu hóa bằng chính `OpenApiConfig.java` của dự án.'
WHERE slug = 'api-versioning-goc-trong-spring-boot-4';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/common/config/OpenApiConfig.java`. Nhờ cấu hình này, mọi API của dự án đều có tài liệu tương tác tại `/swagger-ui.html` kèm nút **Authorize** để dán JWT Bearer token. Bài học này kết nối cả hai vế của API: **tài liệu hóa chuẩn OpenAPI 3.1** và **gọi API dịch vụ khác** bằng `RestClient` / `@HttpExchange`.

> **Ví dụ đời thường**: OpenAPI giống như **thực đơn có hình và ghi chú dị ứng** (kèm yêu cầu xuất trình thẻ VIP ở món đặc biệt), còn `@HttpExchange` giống như **điện thoại gọi món theo mẫu** — bạn chỉ gọi method Java, không phải tự đọc từng chữ HTTP thô. *Ranh giới ẩn dụ*: điện thoại vẫn phụ thuộc mạng chập chờn nên code thực tế cần đặt timeout rõ ràng.

## 2. Chướng ngại đầu tiên
Khi muốn viết một microservice phụ gọi sang `SpringCourseBE` để lấy danh sách khóa học (`GET /api/v1/courses`), nhiều lập trình viên vẫn copy-paste `RestTemplate` cũ với chuỗi URL rải rác và xử lý header `Authorization` thủ công. Đồng thời trên Swagger UI, nếu không khai báo `SecurityScheme`, người test không có chỗ nào để gắn Access Token kiểm thử `/api/v1/lessons/{slug}`.

## 3. Tại sao điều đó xảy ra?
`RestTemplate` đang dần bước vào chế độ bảo trì, còn `WebClient` kéo theo cả stack reactive chỉ để thực hiện lời gọi đồng bộ đơn giản. Về phía tài liệu API, nếu chỉ mô tả thủ công bằng file Word/Postman, tài liệu sẽ lệch với code ngay lần sửa Controller đầu tiên.

## 4. Tìm ra giải pháp
Đầu tiên, xem cách `SpringCourseBE` khai báo **Bearer JWT SecurityScheme** trong `SpringCourseBE/src/main/java/com/springcourse/lms/common/config/OpenApiConfig.java`:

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

Khi một dịch vụ khác muốn gọi vào `SpringCourseBE` theo phong cách hiện đại, dùng **`@HttpExchange`** kết hợp `RestClient` thay vì `RestTemplate`:

```java
@HttpExchange("/api/v1")
public interface CourseCatalogClient {

    @GetExchange("/courses")
    ApiResponse<List<CourseResponse>> getCourses(@RequestParam("level") CourseLevel level);

    @GetExchange("/health")
    ApiResponse<Map<String, String>> health();
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Công cụ gọi HTTP | `RestTemplate` (cũ) | `RestClient` + `@HttpExchange` |
| --- | --- | --- |
| Phong cách code | Overload method rối rắm | Fluent API & declarative interface |
| Tương thích kiểu | Dễ nhầm `ParameterizedTypeReference` | Khai báo thẳng `ApiResponse<List<CourseResponse>>` |
| Đọc code & test | Nặng boilerplate | Nhìn giống hệt `CourseController` |
| Kết hợp OpenAPI | Không liên quan trực tiếp | Khớp 1-1 với tài liệu Swagger của `SpringCourseBE` |

## 6. Chướng ngại tiếp theo
Nếu một lời gọi HTTP ra ngoài bị treo vì dịch vụ đích mất phản hồi, thread của Tomcat sẽ bị giữ cứng vô hạn cho tới khi toàn bộ server hết pool xử lý.

## 7. Tiến hóa giải pháp
Luôn cấu hình **connect timeout / read timeout** trên `RestClient` và tận dụng annotation `@Operation(security = @SecurityRequirement(name = "bearerAuth"))` như cách `LessonController.java` và `ProgressController.java` trong dự án đang làm để tài liệu Swagger luôn phản ánh đúng yêu cầu bảo mật.

## 8. Bức tranh toàn cảnh
Khép lại **Mô-đun 2**, bạn đã nắm trọn vòng đời HTTP trong `SpringCourseBE`: `DispatcherServlet`, DTO `record` + Validation, `GlobalExceptionHandler` / `ProblemDetail`, API Versioning và OpenAPI 3.1. **Mô-đun 3** sẽ đi sâu vào tầng Database với `Lesson`, `LessonProgress`, `RefreshToken` và Flyway.'
WHERE slug = 'restclient-http-exchange-va-openapi';
