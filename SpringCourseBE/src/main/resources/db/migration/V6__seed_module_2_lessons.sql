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
    (SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'),
    'spring-mvc-va-luong-xu-ly-request',
    1,
    'Spring MVC và luồng xử lý HTTP request qua DispatcherServlet',
    'Hiểu cách một HTTP request đi từ mạng vào DispatcherServlet, HandlerMapping, Converter JSON và ra tới phương thức Controller.',
    55,
    'Lần theo trọn vẹn vòng đời một request trong Spring MVC để hiểu vai trò thật sự của @RestController, @Service và @Repository.',
    'Nếu chỉ biết dán @GetMapping mà không hiểu đường đi của request, bạn sẽ lúng túng khi gặp lỗi 415 Unsupported Media Type, 404 sai URL hay JSON không parse được.',
    '## 1. Mục tiêu

Khi trình duyệt gọi `GET /api/v1/courses?level=BEGINNER`, chúng ta muốn máy chủ nhận đúng tham số từ URL, chạy logic nghiệp vụ tìm khóa học, rồi đóng gói kết quả Java thành chuỗi JSON chuẩn kèm mã trạng thái HTTP phù hợp — mà không phải tự phân tích chuỗi HTTP thô bằng tay.

## 2. Chướng ngại đầu tiên

Nếu viết trực tiếp trên Jakarta Servlet 6.1 thuần mà không có Spring MVC, mỗi endpoint buộc phải tự đọc luồng byte, tách query string, kiểm tra phương thức `GET`/`POST`, gọi thư viện JSON rồi tự ghi header `Content-Type`:

```java
public class RawCourseServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String level = req.getParameter("level");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write("{\"level\":\"" + level + "\"}");
    }
}
```

Khi ứng dụng có 80 endpoint, việc lặp lại mã đọc tham số, ép kiểu số/enum, bắt lỗi JSON và định tuyến URL nhanh chóng biến mã nguồn thành một mớ rối khó bảo trì.

## 3. Tại sao điều đó xảy ra?

Servlet thuần chỉ cung cấp giao diện HTTP rất thấp. Nó không biết khái niệm route động (`/courses/{slug}`), không tự chuyển JSON sang đối tượng Java (deserialization) và không tách riêng mối quan tâm điều phối (giao tiếp HTTP) khỏi nghiệp vụ.

## 4. Tìm ra giải pháp

Spring MVC áp dụng mẫu thiết kế **Front Controller**: đặt một bộ điều phối trung tâm duy nhất tên là **`DispatcherServlet`** đứng trước toàn bộ ứng dụng. Mọi HTTP request đi vào một cửa duy nhất, sau đó `DispatcherServlet` phối hợp với `HandlerMapping` (tìm phương thức `@RestController` khớp URL), `HttpMessageConverter` (dùng **Jackson 3** trên Spring Boot 4.2 để chuyển JSON ↔ Java object) và trả về phản hồi.

Theo lối ví von quen thuộc trong cộng đồng Java Việt Nam: `@RestController` đóng vai trò **lễ tân** đón yêu cầu và trả kết quả HTTP, `@Service` là **bếp trưởng** xử lý luật nghiệp vụ, còn `@Repository` là **thủ kho** làm việc với cơ sở dữ liệu.

## 5. Hiểu sâu cơ chế & So sánh Before/After

*Giới hạn của phép ví von*: Một lễ tân ngoài đời phải giữ từng vị khách đứng nói chuyện tuần tự; còn `DispatcherServlet` phối hợp trên thread pool (hoặc **Virtual Threads** của Java 21/25) và không hề chứa logic nghiệp vụ bên trong. Khi một `@RestController` phình to với câu lệnh tính tiền hay truy vấn DB, nó đang làm việc của bếp trưởng và thủ kho.

**Before**: Servlet thủ công ép chuỗi JSON ở Mục 2.

**After**:

```java
@RestController
@RequestMapping("/api/v1/courses")
public class CourseEndpoint {
    private final CourseLookupService courseLookupService;

    public CourseEndpoint(CourseLookupService courseLookupService) {
        this.courseLookupService = courseLookupService;
    }

    @GetMapping("/{slug}")
    public CourseView getBySlug(@PathVariable String slug) {
        return courseLookupService.findBySlug(slug);
    }
}
```

Khi request `GET /api/v1/courses/spring-boot-4` tới máy chủ:

1. `DispatcherServlet` tiếp nhận request (sau khi đi qua các Servlet Filter như bảo mật hay logging).
2. `HandlerMapping` tìm đúng phương thức `getBySlug` nhờ kết hợp `@RequestMapping("/api/v1/courses")` và `@GetMapping("/{slug}")`.
3. `HandlerAdapter` trích xuất giá trị path variable `spring-boot-4` vào tham số `slug` và gọi phương thức.
4. Vì lớp mang `@RestController` (tổ hợp `@Controller` + `@ResponseBody`), giá trị trả về `CourseView` được chuyển qua `HttpMessageConverter` (Jackson 3) để ghi thành JSON kèm header `application/json` và HTTP 200.

## 6. Chướng ngại tiếp theo

Tiện lợi từ Jackson 3 và Spring MVC dễ khiến người mới làm tắt: nhận thẳng hoặc trả thẳng lớp `@Entity` của JPA ra ngoài API. Điều gì sẽ vỡ khi mật khẩu băm hoặc mối quan hệ dữ liệu bị lộ ra JSON công khai?

## 7. Tiến hóa giải pháp

Ở cấp độ Spring Boot 4.2, hãy nhớ thay thế các cấu hình Jackson 2 (`com.fasterxml.jackson.*` cũ khi cần API tùy biến) sang không gian gói và cấu hình chuẩn của **Jackson 3** trên nền **Jakarta EE 11** (`jakarta.servlet.*`, không còn `javax.*`). Khi cần trả mã trạng thái linh hoạt hơn `200 OK` (như `201 Created` kèm header `Location` khi tạo mới), dùng `ResponseEntity.created(uri).body(data)`.

## 8. Bức tranh toàn cảnh

Hiểu đường đi của `DispatcherServlet` biến mọi lỗi HTTP thành vấn đề có thể truy vết rõ ràng: 404 do `HandlerMapping`, 400 do chuyển đổi tham số, 415/406 do `HttpMessageConverter`. Ở bài tiếp theo, chúng ta sẽ giải quyết rủi ro lớn nhất ngay tại cửa ngõ Controller: **phân tách Entity với DTO và kiểm tra dữ liệu đầu vào bằng Jakarta Validation 3.1**.',
    'DispatcherServlet là Front Controller điều phối mọi HTTP request trong Spring MVC.|@RestController = @Controller + @ResponseBody, dùng Jackson 3 trên Spring Boot 4.2 để chuyển JSON.|Tách rõ vai trò: Controller lo HTTP, Service lo nghiệp vụ, Repository lo dữ liệu.|Trên Spring Boot 4.2 dùng hoàn toàn jakarta.* (Jakarta EE 11), loại bỏ javax.*.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'),
    'phan-tach-entity-dto-va-jakarta-validation',
    2,
    'Phân tách Entity và DTO record kèm Jakarta Validation 3.1',
    'Chặn đứng lỗ hổng mass-assignment, rò rỉ dữ liệu nhạy cảm và dữ liệu rác đi vào tầng nghiệp vụ bằng DTO record và Bean Validation.',
    60,
    'Thiết kế rõ biên giới dữ liệu giữa API và database bằng Java record DTO cùng Jakarta Validation 3.1.',
    'Trả thẳng hoặc nhận thẳng JPA @Entity ở Controller làm lộ trường nội bộ (như passwordHash, role) và cho phép client sửa trái phép quyền quản trị.',
    '## 1. Mục tiêu

Chúng ta muốn cung cấp API đăng ký học viên (`POST /api/v1/students`) chỉ nhận đúng họ tên, email và mật khẩu hợp lệ — tuyệt đối không cho người dùng tự gán quyền `ADMIN` và không bao giờ trả lại trường mật khẩu băm trong JSON phản hồi.

## 2. Chướng ngại đầu tiên

Nhiều hướng dẫn nhanh nhận và trả thẳng entity database ở Controller:

```java
@RestController
@RequestMapping("/api/v1/students")
public class StudentEndpoint {
    private final StudentAccountRepository repository;

    public StudentEndpoint(StudentAccountRepository repository) {
        this.repository = repository;
    }

    @PostMapping
    public StudentEntity register(@RequestBody StudentEntity incoming) {
        return repository.save(incoming);
    }
}
```

Đoạn mã trên chứa ba quả bom nổ chậm: kẻ tấn công có thể gửi kèm `"role": "ADMIN"` trong JSON để leo thang đặc quyền (lỗi **Mass Assignment**); JSON phản hồi sẽ xuất luôn `passwordHash`; và nếu client gửi `email: ""` hay không hợp lệ, lỗi chỉ nổ muộn ở tận database constraint.

## 3. Tại sao điều đó xảy ra?

Nguyên nhân gốc là ép **một lớp duy nhất** (`StudentEntity`) phải gánh hai mục đích thay đổi hoàn toàn độc lập: ánh xạ bảng cơ sở dữ liệu (chứa khóa nội bộ, cờ audit, quan hệ lazy) và hợp đồng giao tiếp HTTP bên ngoài (chứa đúng thông tin client được phép gửi hoặc xem).

## 4. Tìm ra giải pháp

Chúng ta tách riêng hai mô hình dữ liệu:

- **Entity**: đại diện cho bản ghi trong cơ sở dữ liệu, chỉ sống trong tầng dữ liệu/nghiệp vụ.
- **DTO (Data Transfer Object)**: các Java **`record`** bất biến định nghĩa rõ hợp đồng vào (`CreateStudentRequest`) và ra (`StudentResponse`).

Để chặn dữ liệu rác ngay tại cửa ngõ Controller trước khi chạm tới `Service`, ta gắn các ràng buộc **Jakarta Validation 3.1** (`@NotBlank`, `@Email`, `@Size`) trực tiếp lên record request và thêm **`@Valid`** trước `@RequestBody`.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy nghĩ tới **quầy làm thủ tục sân bay**. Bạn không đưa nguyên cả tủ hồ sơ nội bộ của hãng bay cho hành khách tự điền; bạn chỉ đưa đúng **tờ khai lên máy bay** có vài ô cần thiết, và nhân viên soi chiếu (Jakarta Validation) kiểm tra ngay tại quầy xem hộ chiếu còn hạn không, số ghế có hợp lệ không trước khi cho qua cổng.

*Giới hạn của phép ví von*: Jakarta Validation kiểm tra tốt tính hợp lệ **cục bộ trên chính request** (định dạng email, độ dài chuỗi), nhưng không kiểm tra được quy tắc cần tra cứu database (ví dụ email này đã có người đăng ký chưa) — phần đó vẫn thuộc trách nhiệm của `@Service`.

**Before**: Nhận và trả thẳng `StudentEntity` như ở Mục 2.

**After**:

```java
public record CreateStudentRequest(
        @NotBlank(message = "Ho ten khong duoc de trong")
        String fullName,
        @NotBlank(message = "Email khong duoc de trong")
        @Email(message = "Email khong dung dinh dang")
        String email,
        @Size(min = 8, message = "Mat khau toi thieu 8 ky tu")
        String password
) {
}

public record StudentResponse(
        Long id,
        String fullName,
        String email
) {
}

@PostMapping
@ResponseStatus(HttpStatus.CREATED)
public StudentResponse register(@Valid @RequestBody CreateStudentRequest request) {
    return studentService.register(request);
}
```

Nhờ cấu trúc `record`, Jackson 3 chỉ đọc đúng 3 trường `fullName`, `email`, `password` (nếu kẻ tấn công cố gửi thêm `"role": "ADMIN"`, trường đó bị bỏ qua hoàn toàn), kiểm tra ràng buộc trước khi thân phương thức chạy, và `StudentResponse` đảm bảo `passwordHash` không bao giờ có cơ hội lọt ra JSON.

## 6. Chướng ngại tiếp theo

Mặc dù `@Valid` đã chặn thành công dữ liệu sai định dạng, phản hồi lỗi mặc định khi ném `MethodArgumentNotValidException` hoặc `ResourceNotFoundException` lại dài dòng, khác cấu trúc giữa từng tình huống và đôi khi làm lộ cả tên class nội bộ của server.

## 7. Tiến hóa giải pháp

Khi một dự án lớn dần, bạn có thể tạo thêm custom validation annotation (ví dụ kiểm tra Enum hợp lệ hoặc mật khẩu mạnh) và dùng mapper tường minh (static factory `from(entity)` hoặc MapStruct) để chuyển đổi Entity ↔ DTO rõ ràng mà không phụ thuộc reflection ẩn. Giữ nguyên nguyên tắc: **Controller không bao giờ trả Entity trực tiếp**, kể cả trong bài demo nhỏ.

## 8. Bức tranh toàn cảnh

Phân tách Entity và DTO biến biên giới API thành một hợp đồng rõ ràng, an toàn trước mass-assignment và rò rỉ dữ liệu nhạy cảm. Bước tiếp theo, chúng ta sẽ chuẩn hóa cách **báo lỗi tập trung bằng `@RestControllerAdvice` và chuẩn quốc tế `ProblemDetail` (RFC 9457)**.',
    'Không nhận hoặc trả thẳng JPA @Entity ở @RestController để tránh lộ dữ liệu và lỗi Mass Assignment.|Dùng Java record cho Request DTO và Response DTO bất biến, rõ hợp đồng.|Gắn Jakarta Validation 3.1 (@NotBlank, @Email, @Size) kèm @Valid để chặn dữ liệu sai ngay tại cửa ngõ.|Luật nghiệp vụ cần tra cứu DB (trùng email, đủ số dư) vẫn kiểm tra ở tầng Service.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'),
    'xu-ly-loi-tap-trung-problem-detail',
    3,
    'Xử lý lỗi tập trung với @RestControllerAdvice và ProblemDetail (RFC 9457)',
    'Chấm dứt try/catch lặp lại ở từng Controller và chuẩn hóa JSON báo lỗi an toàn cho client theo RFC 9457.',
    50,
    'Xây dựng cơ chế xử lý ngoại lệ toàn cục rõ ràng, dễ mở rộng và không rò rỉ stack trace nội bộ.',
    'Mỗi endpoint tự bắt lỗi bằng try/catch tạo ra 5 định dạng JSON lỗi khác nhau khiến Frontend rất khó hiển thị thông báo chính xác.',
    '## 1. Mục tiêu

Chúng ta muốn mọi lỗi xảy ra ở bất kỳ API nào — dù là không tìm thấy khóa học (404), gửi thiếu trường email (400), xung đột trùng dữ liệu (409) hay lỗi hệ thống bất ngờ (500) — đều trả về **một định dạng JSON nhất quán**, đủ thông tin để Frontend và người gọi xử lý, nhưng tuyệt đối không lộ stack trace Java.

## 2. Chướng ngại đầu tiên

Nếu xử lý lỗi thủ công trong từng phương thức Controller:

```java
@GetMapping("/{slug}")
public ResponseEntity<?> getCourse(@PathVariable String slug) {
    try {
        return ResponseEntity.ok(courseService.findBySlug(slug));
    } catch (CourseNotFoundException ex) {
        return ResponseEntity.status(404).body(Map.of("err", ex.getMessage()));
    } catch (Exception ex) {
        return ResponseEntity.status(500).body(Map.of("errorMessage", ex.toString()));
    }
}
```

Lập trình viên A dùng khóa `"err"`, lập trình viên B dùng `"message"`, còn `ex.toString()` vô tình tiết lộ tên package, lỗi SQL hoặc địa chỉ máy chủ nội bộ cho kẻ tấn công.

## 3. Tại sao điều đó xảy ra?

Vì việc dịch ngoại lệ Java sang HTTP status + JSON bị trộn lẫn vào từng Controller cụ thể. Khi không có nơi gom lỗi trung tâm, mỗi người viết một kiểu và rất dễ lặp lại mã `try/catch` boilerplate hoặc quên bắt một loại ngoại lệ.

## 4. Tìm ra giải pháp

Spring MVC cung cấp **`@RestControllerAdvice`** kết hợp **`@ExceptionHandler`** để gom toàn bộ logic dịch ngoại lệ vào **một lớp duy nhất**. Thay vì tự sáng chế cấu trúc JSON lỗi riêng rồi phải đi giải thích cho từng đội Frontend/Mobile, Spring Framework hỗ trợ sẵn **`ProblemDetail`** theo chuẩn quốc tế **RFC 9457** gồm các trường thống nhất: `type`, `title`, `status`, `detail`, `instance` (và có thể mở rộng thêm `properties`).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem `@RestControllerAdvice` như **phòng chăm sóc sự cố tập trung của tòa nhà**. Nhân viên từng tầng (`@RestController`) không tự phát loa theo giọng điệu riêng mỗi khi mất điện; họ chỉ báo sự cố chuẩn (`throw new CourseNotFoundException(...)`). Phòng sự cố tiếp nhận, phân loại mức độ nghiêm trọng, ghi nhật ký kỹ thuật nội bộ (log đầy đủ stack trace) và gửi một bản thông báo lịch sự, đồng nhất cho khách hàng (`ProblemDetail`).

*Giới hạn của phép ví von*: `@RestControllerAdvice` chỉ bắt được các ngoại lệ **đã đi qua `DispatcherServlet`** tới tầng Controller/Service. Những lỗi xảy ra sớm hơn ở Servlet Filter (như lỗi xác thực JWT trong `SecurityFilterChain` ở Mô-đun 4) sẽ cần handler riêng của Spring Security.

**Before**: `try/catch` thủ công mỗi endpoint với JSON không đồng nhất như ở Mục 2.

**After**:

```java
@RestControllerAdvice
public class GlobalProblemHandler {

    @ExceptionHandler(CourseNotFoundException.class)
    public ProblemDetail handleNotFound(CourseNotFoundException ex) {
        ProblemDetail problem = ProblemDetail.forStatusAndDetail(
                HttpStatus.NOT_FOUND,
                ex.getMessage()
        );
        problem.setTitle("Khong tim thay tai nguyen");
        return problem;
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ProblemDetail handleValidation(MethodArgumentNotValidException ex) {
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        ex.getBindingResult().getFieldErrors()
                .forEach(err -> fieldErrors.put(err.getField(), err.getDefaultMessage()));

        ProblemDetail problem = ProblemDetail.forStatusAndDetail(
                HttpStatus.BAD_REQUEST,
                "Du lieu dau vao khong hop le"
        );
        problem.setTitle("Loi kiem tra du lieu");
        problem.setProperty("errors", fieldErrors);
        return problem;
    }
}
```

Khi `CourseService` ném `CourseNotFoundException`, ngoại lệ bay ngược qua Controller và được `DispatcherServlet` chuyển cho `ExceptionHandlerExceptionResolver` tìm đúng `@ExceptionHandler` khớp nhất. Phản hồi tự động nhận `Content-Type: application/problem+json` kèm cấu trúc rõ ràng.

## 6. Chướng ngại tiếp theo

API của chúng ta đã sạch, validated và báo lỗi chuẩn mực. Nhưng vài tháng sau khi ứng dụng mobile phát hành rộng rãi, đội sản phẩm yêu cầu đổi tên trường JSON hoặc thay đổi cấu trúc phản hồi. Làm sao nâng cấp API cho người dùng mới mà **không làm sập hàng nghìn ứng dụng cũ chưa kịp cập nhật**?

## 7. Tiến hóa giải pháp

Hãy bổ sung thêm một `@ExceptionHandler(Exception.class)` cuối cùng làm lưới an toàn trả về HTTP 500 với thông điệp chung chung (và chỉ ghi chi tiết exception + `traceId` vào log máy chủ). Trên Spring Boot 4.2, bạn có thể bật `spring.mvc.problemdetails.enabled=true` để các lỗi mặc định của Spring MVC cũng tự trả về đúng định dạng RFC 9457.

## 8. Bức tranh toàn cảnh

Từ giờ Controller của bạn chỉ viết **luồng thành công (happy path)** cực kỳ ngắn gọn và dễ đọc. Mọi sai lệch đều có một điểm quy chiếu duy nhất với `ProblemDetail`. Tiếp theo, chúng ta sẽ giải bài toán tiến hóa lâu dài của API bằng tính năng mới nổi bật của Spring Boot 4.2: **API Versioning gốc**.',
    '@RestControllerAdvice gom toàn bộ việc ánh xạ Exception sang HTTP response vào một nơi.|ProblemDetail (RFC 9457) chuẩn hóa JSON lỗi với type, title, status, detail và properties mở rộng.|Không bao giờ trả stack trace hay câu SQL thô cho client ở lỗi 500.|Lỗi ở Filter (như Spring Security) xảy ra trước DispatcherServlet nên cần handler riêng.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'),
    'api-versioning-goc-trong-spring-boot-4',
    4,
    'API Versioning gốc trên @RequestMapping trong Spring Boot 4.2',
    'Chấm dứt cách tách class v1/v2 thủ công rối rắm bằng hỗ trợ API Versioning chính thức của Spring Framework 7.',
    50,
    'Nắm được cách chọn chiến lược versioning (Path, Header, Query, Media Type) và dùng thuộc tính version trên @RequestMapping của Spring Boot 4.2.',
    'Khi thay đổi cấu trúc JSON không tương thích ngược, các ứng dụng mobile và đối tác cũ bị sập ngay nếu không có chiến lược phiên bản API.',
    '## 1. Mục tiêu

Chúng ta muốn nâng cấp endpoint trả thông tin khóa học (ví dụ đổi từ `durationHours` sang cấu trúc object chi tiết hơn gồm giờ lý thuyết và thực hành) để phục vụ ứng dụng web mới, trong khi vẫn giữ nguyên định dạng cũ cho các ứng dụng mobile phiên bản trước chưa kịp cập nhật.

## 2. Chướng ngại đầu tiên

Cách thủ công phổ biến ở Spring Boot 3.x là nhân bản cả đường dẫn hoặc sao chép nguyên một lớp Controller mới:

```java
@RestController
@RequestMapping("/api/v1/courses")
public class CourseV1Endpoint {
    @GetMapping
    public List<String> listV1() {
        return List.of("java-core");
    }
}

@RestController
@RequestMapping("/api/v2/courses")
public class CourseV2Endpoint {
    @GetMapping
    public List<String> listV2() {
        return List.of("java-core-v2");
    }
}
```

Khi ứng dụng có 4 phiên bản và chỉ 2 trong 20 endpoint thực sự đổi cấu trúc, lập trình viên thường rơi vào thế kẹt: hoặc nhân bản 18 endpoint không đổi gây trùng lặp mã, hoặc ghép lẫn logic `if (version == 2)` thủ công bằng header tự đọc rất dễ nhầm.

## 3. Tại sao điều đó xảy ra?

Trước Spring Framework 7, framework chỉ định tuyến dựa trên đường dẫn URL, phương thức HTTP và header `Accept`/`Content-Type`, nhưng chưa hiểu khái niệm **phiên bản API** như một thuộc tính hạng nhất (first-class concept) của việc ánh xạ route.

## 4. Tìm ra giải pháp

Spring Boot 4.2 và Spring Framework 7 bổ sung **hỗ trợ API Versioning gốc**:

- Khai báo chiến lược lấy phiên bản tập trung một lần (qua header `API-Version`, query param `?version=`, path segment hoặc media type).
- Đánh dấu trực tiếp **`version = "1.0"`**, **`version = "2.0"`** ngay trên `@GetMapping` / `@RequestMapping`.
- Hỗ trợ cơ chế tương thích ngược bằng dấu cộng (`version = "1.0+"`) và cấu hình header cảnh báo ngừng hỗ trợ (deprecation).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy hình dung **một quầy giao dịch ngân hàng có nhiều làn số hiệu**. Khách hàng cầm thẻ đời cũ (v1) tự động được hướng dẫn sang bàn xử lý luật cũ; khách hàng cầm thẻ mới (v2) được chuyển sang bàn mới ngay từ sảnh đón (`HandlerMapping`), mà cả hai bàn vẫn dùng chung một quầy và chung kho dữ liệu phía sau — không cần xây hẳn tòa nhà thứ hai.

*Giới hạn của phép ví von*: API Versioning chỉ giải quyết **định tuyến ở lớp giao tiếp HTTP**. Nếu hai phiên bản API đòi hỏi schema cơ sở dữ liệu mâu thuẫn hoàn toàn, bạn vẫn phải thiết kế tầng Service/Mapper và migration theo hướng tương thích ngược (expand-and-contract).

**Before**: Sao chép riêng `CourseV1Endpoint` và `CourseV2Endpoint` với tiền tố URL cứng như ở Mục 2.

**After** (sử dụng API Versioning gốc của Spring Boot 4.2 / Spring Framework 7):

```java
@Configuration
public class ApiVersionConfig implements WebMvcConfigurer {
    @Override
    public void configureApiVersioning(ApiVersionConfigurer configurer) {
        configurer.useRequestHeader("API-Version")
                  .setDefaultVersion("1.0");
    }
}

@RestController
@RequestMapping("/api/courses")
public class CourseVersionedEndpoint {
    @GetMapping(version = "1.0")
    public List<String> listV1() {
        return List.of("java-core");
    }

    @GetMapping(version = "2.0")
    public List<CourseSummaryV2> listV2() {
        return List.of(new CourseSummaryV2("java-core", 6));
    }
}
```

Khi client gửi request `GET /api/courses` kèm header `API-Version: 2.0`, `HandlerMapping` của Spring Framework 7 phân tích phiên bản bằng `ApiVersionResolver`, khớp chính xác phương thức `listV2()`. Nếu client cũ không gửi header, giá trị mặc định `1.0` bảo đảm họ vẫn nhận đúng cấu trúc cũ.

## 6. Chướng ngại tiếp theo

Tới đây API của chúng ta đã sẵn sàng phục vụ client từ bên ngoài. Nhưng thực tế một hệ thống LMS còn phải **đóng vai client** để gọi dịch vụ bên ngoài (như cổng thanh toán, dịch vụ video hay API kiểm tra chứng chỉ). Mã gọi HTTP thủ công bằng `RestTemplate` cũ dài dòng và đang bị loại dần khỏi xu hướng mới.

## 7. Tiến hóa giải pháp

Khi chọn chiến lược versioning, không có một đáp án đúng cho mọi công ty:

- **Header (`API-Version`)**: giữ URL sạch chuẩn REST, dễ kiểm soát qua API Gateway.
- **Path segment (`/api/v1/...`)**: dễ nhìn ngay trên trình duyệt, thuận tiện cho API công khai và caching theo URL.

Quy tắc vàng là chốt **một** chiến lược duy nhất cho toàn dự án ngay từ đầu và chỉ tăng major version khi thực sự có **breaking change** (xóa trường, đổi kiểu dữ liệu, đổi ngữ nghĩa).

## 8. Bức tranh toàn cảnh

Spring Boot 4.2 đưa API Versioning vào thẳng trung tâm Spring MVC giúp bạn nâng cấp hợp đồng API một cách gọn gàng, không sao chép Controller thừa. Tiếp theo, chúng ta khép lại Mô-đun 2 với **giao tiếp dịch vụ ngoài bằng `RestClient`, `@HttpExchange` và tài liệu hóa tự động OpenAPI 3.1**.',
    'Spring Boot 4.2 / Spring Framework 7 hỗ trợ API Versioning gốc trực tiếp trên @RequestMapping(version = ...).|Cấu hình chiến lược (header, path segment, query, media type) tại một nơi duy nhất qua ApiVersionConfigurer.|Chỉ tăng major version khi có thay đổi phá vỡ tương thích ngược (breaking change).|Versioning giải quyết tầng HTTP, không thay thế chiến lược migration tương thích ngược cho database.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-2-thiet-ke-restful-api-hien-dai'),
    'restclient-http-exchange-va-openapi',
    5,
    'Gọi API hiện đại với RestClient, @HttpExchange và tài liệu hóa OpenAPI 3.1',
    'Thay thế RestTemplate cũ bằng RestClient mượt mà, declarative @HttpExchange và xuất tài liệu Swagger chuẩn OpenAPI 3.1.',
    55,
    'Biết cách gọi dịch vụ HTTP ngoài theo chuẩn Spring Boot 4.2 bằng RestClient/@HttpExchange và tự động sinh tài liệu OpenAPI 3.1.',
    'Dùng RestTemplate cũ với hàng loạt mã ghép URL/header/error handler dài dòng và quên cập nhật tài liệu API khiến Frontend gọi sai hợp đồng.',
    '## 1. Mục tiêu

Chúng ta muốn dịch vụ LMS gọi sang một microservice kiểm tra chứng chỉ bên ngoài với ít mã lặp nhất, xử lý lỗi 4xx/5xx rõ ràng, và đồng thời tự động sinh trang tài liệu API tương tác để đội Frontend thử nghiệm ngay không cần hỏi lại từng trường JSON.

## 2. Chướng ngại đầu tiên

Trong nhiều tài liệu Spring cũ giai đoạn 2018–2022, lập trình viên phải viết mã gọi HTTP bằng `RestTemplate` rất rườm rà và khó đọc:

```java
public CertificateDto fetchLegacy(RestTemplate restTemplate, String certId) {
    HttpHeaders headers = new HttpHeaders();
    headers.set("Accept", "application/json");
    HttpEntity<Void> entity = new HttpEntity<>(headers);
    ResponseEntity<CertificateDto> response = restTemplate.exchange(
            "https://certs.example.internal/api/certs/" + certId,
            HttpMethod.GET,
            entity,
            CertificateDto.class
    );
    return response.getBody();
}
```

Khi phải gọi 15 endpoint khác nhau, lớp client ngập tràn mã lặp (`HttpHeaders`, `HttpEntity`, ghép chuỗi URL thủ công, kiểm tra mã lỗi).

## 3. Tại sao điều đó xảy ra?

`RestTemplate` được thiết kế từ thời Java cũ (chưa có fluent API rõ ràng) và có quá nhiều phương thức nạp chồng gây nhầm lẫn. Trong khi đó, `WebClient` của Spring WebFlux buộc lập trình viên ứng dụng MVC đồng bộ phải kéo theo thư viện reactive không cần thiết.

## 4. Tìm ra giải pháp

Spring Boot 4.2 và Spring Framework 7 khuyến nghị cặp công cụ hiện đại cho ứng dụng đồng bộ:

- **`RestClient`**: client HTTP có cú pháp chuỗi (fluent API) hiện đại, gọn nhẹ, không cần WebFlux.
- **`@HttpExchange` (HTTP Service Clients)**: khai báo một Java **interface** mô tả API đích, sau đó để Spring Boot 4.2 **tự động cấu hình** (auto-configure) phần triển khai proxy gửi HTTP request giúp bạn.

Song song đó, tích hợp **OpenAPI 3.1 / Swagger UI** đọc trực tiếp từ `@RestController`, DTO `record` và Jakarta Validation để tài liệu API luôn khớp với code đang chạy.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng bạn cần gọi đồ từ nhà cung cấp bên ngoài. `RestTemplate` giống như mỗi lần đặt hàng đều phải tự viết tay một bức thư giấy dài đủ mục. `RestClient` là một ứng dụng đặt hàng hiện đại gọn gàng. Còn `@HttpExchange` tiến thêm một bước: bạn chỉ cần đưa **bản danh sách thực đơn** (Java interface), nhân viên lễ tân chuyên trách (proxy của Spring) tự đọc thực đơn và thực hiện đúng cuộc gọi HTTP mỗi khi bạn gọi phương thức.

*Giới hạn của phép ví von*: Dù `@HttpExchange` trông giống hệt lời gọi phương thức cục bộ, đằng sau nó vẫn là **một chuyến đi qua mạng** có độ trễ, có thể timeout hoặc rớt kết nối. Vì vậy luôn phải cấu hình timeout và cơ chế thử lại/ngắt mạch hợp lý.

**Before**: `RestTemplate.exchange(...)` dài dòng như ở Mục 2.

**After** (khai báo bằng `@HttpExchange` và `RestClient`):

```java
@HttpExchange(url = "/api/certs", accept = "application/json")
public interface CertificateClient {
    @GetExchange("/{certId}")
    CertificateDto findById(@PathVariable String certId);
}
```

Khi cấu hình `RestClient` (đặt base URL, timeout và `defaultStatusHandler` xử lý 404/500), Spring Framework 7 sinh một dynamic proxy cho `CertificateClient`. Ngoài ra, khi gọi URL động từ người dùng, các bản cập nhật Spring Boot 4.1–4.2 cũng chú trọng phòng chống SSRF trên HTTP client bằng cách chỉ cho phép gọi tới host đã khai báo rõ.

Với tầng cung cấp API ra ngoài, SpringDoc sinh mô tả OpenAPI 3.1 trực tiếp từ chú thích `@Tag`, `@Operation` và các ràng buộc `@NotBlank`, `@Size` trên DTO `record` — thay đổi code là tài liệu tự cập nhật.

## 6. Chướng ngại tiếp theo

Tới đây chúng ta đã xây dựng xong toàn bộ tầng giao tiếp HTTP hoàn chỉnh! Nhưng dữ liệu giả trong `List.of(...)` sẽ bay biến mỗi khi khởi động lại máy chủ. Làm sao lưu trữ bền vững vào PostgreSQL mà không rơi vào những cái bẫy hiệu năng nghiêm trọng như tải thừa dữ liệu hay bùng nổ câu lệnh SQL?

## 7. Tiến hóa giải pháp

Khi dùng `RestClient` hoặc `@HttpExchange` trên production, luôn thiết lập `connectTimeout` và `readTimeout` (không bao giờ để chờ vô hạn). Với dự án Spring Boot 4.2 chạy **Java 21/25 + Virtual Threads**, `RestClient` đồng bộ lại cực kỳ nhẹ khi chờ I/O vì virtual thread tự nhả luồng nền tảng trong lúc đợi phản hồi mạng.

## 8. Bức tranh toàn cảnh

Khép lại **Mô-đun 2**, toàn bộ đường ống HTTP hiện đại đã hoàn thiện: request đi qua `DispatcherServlet`, dữ liệu được cách ly bởi DTO `record` và kiểm tra với Jakarta Validation 3.1, lỗi chuẩn hóa theo `ProblemDetail` (RFC 9457), tiến hóa mượt mà nhờ API Versioning gốc, giao tiếp dịch vụ ngoài sạch sẽ với `RestClient`/`@HttpExchange` và tài liệu hóa tự động bằng OpenAPI 3.1. Giờ hãy tiến vào trái tim của dữ liệu bền vững ở **Mô-đun 3: Dữ liệu & Tối ưu JPA/SQL**.',
    'Ưu tiên RestClient và declarative @HttpExchange thay cho RestTemplate cũ.|Spring Boot 4.2 hỗ trợ auto-configuration cho HTTP Service Clients.|Luôn cấu hình timeout và phòng chống SSRF khi gọi HTTP dịch vụ ngoài.|Tài liệu OpenAPI 3.1 tự đồng bộ từ Controller, record DTO và Jakarta Validation.',
    TRUE
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer) VALUES
(
    (SELECT id FROM lessons WHERE slug = 'spring-mvc-va-luong-xu-ly-request'),
    1,
    'DEBUGGING',
    'Một API POST nhận JSON hoạt động tốt nhưng khi client quên gửi header Content-Type: application/json thì nhận mã lỗi 415. Thành phần nào trong luồng Spring MVC từ chối request đó?',
    'Nhớ lại thành phần chuyên chịu trách nhiệm chuyển đổi thân HTTP request thành Java object.',
    'HandlerMapping vẫn khớp được phương thức, nhưng bước chọn HttpMessageConverter (Jackson 3) không tìm thấy bộ chuyển đổi phù hợp với Content-Type mà client gửi (mặc định thường là text/plain hoặc octet-stream), nên Spring MVC trả về 415 Unsupported Media Type.'
),
(
    (SELECT id FROM lessons WHERE slug = 'spring-mvc-va-luong-xu-ly-request'),
    2,
    'REFLECTION',
    'Sự khác nhau cốt lõi giữa @Controller và @RestController trong Spring MVC là gì?',
    'Nhớ xem kiểu trả về String được hiểu là tên view HTML hay thân JSON/text.',
    '@RestController là tổ hợp @Controller + @ResponseBody: giá trị trả về được ghi thẳng vào thân HTTP response qua HttpMessageConverter (thường là JSON). Trong khi @Controller thuần mặc định coi chuỗi trả về là tên template view để render giao diện HTML.'
),
(
    (SELECT id FROM lessons WHERE slug = 'phan-tach-entity-dto-va-jakarta-validation'),
    1,
    'DEBUGGING',
    'Bạn đã gắn đầy đủ @NotBlank và @Email lên record CreateStudentRequest nhưng khi gửi email rỗng tới API POST, hàm register() vẫn chạy bình thường và lưu bản ghi hỏng. Bạn quên annotation gì ở Controller?',
    'Kiểm tra danh sách tham số của phương thức Controller.',
    'Quên gắn @Valid (hoặc @Validated) ngay trước tham số @RequestBody CreateStudentRequest request. Nếu không có @Valid, Spring MVC chỉ parse JSON chứ không kích hoạt bộ kiểm tra Jakarta Validation.'
),
(
    (SELECT id FROM lessons WHERE slug = 'phan-tach-entity-dto-va-jakarta-validation'),
    2,
    'PREDICTION',
    'Khi một kẻ tấn công gửi thêm trường "role": "ADMIN" vào body JSON của API POST chỉ nhận CreateStudentRequest(fullName, email, password), điều gì xảy ra với quyền người dùng mới?',
    'So sánh giữa nhận Entity trực tiếp và nhận record DTO chỉ có 3 trường.',
    'Với record DTO chỉ có 3 trường, trường "role" không được gán vào Entity. Quyền người dùng hoàn toàn do tầng Service ấn định cứng (ví dụ STUDENT), triệt tiêu lỗ hổng Mass Assignment.'
),
(
    (SELECT id FROM lessons WHERE slug = 'xu-ly-loi-tap-trung-problem-detail'),
    1,
    'PREDICTION',
    'Nếu một lỗi xác thực JWT xảy ra bên trong SecurityFilterChain trước khi request kịp chạm tới DispatcherServlet, phương thức @ExceptionHandler trong @RestControllerAdvice có bắt được nó không?',
    'Xem lại vị trí của Filter so với DispatcherServlet trong kiến trúc Servlet.',
    'Không! @RestControllerAdvice chỉ xử lý ngoại lệ bên trong luồng của DispatcherServlet. Lỗi ở tầng Filter bảo mật phải xử lý qua AuthenticationEntryPoint hoặc AccessDeniedHandler của Spring Security.'
),
(
    (SELECT id FROM lessons WHERE slug = 'xu-ly-loi-tap-trung-problem-detail'),
    2,
    'REFLECTION',
    'Vì sao ở handler bắt Exception.class (lỗi 500 không lường trước), ta không được đặt ex.getMessage() vào trường detail của ProblemDetail trả cho client?',
    'Nghĩ đến loại thông tin nhạy cảm thường có trong thông báo lỗi SQL hoặc lỗi kết nối.',
    'Thông điệp gốc của lỗi 500 có thể tiết lộ tên bảng DB, địa chỉ IP nội bộ, khóa cấu hình hoặc đường dẫn tệp. Chỉ nên ghi đầy đủ stack trace vào log máy chủ kèm traceId, và trả thông báo an toàn ngắn gọn cho client.'
),
(
    (SELECT id FROM lessons WHERE slug = 'api-versioning-goc-trong-spring-boot-4'),
    1,
    'REFLECTION',
    'Việc thêm một trường tùy chọn mới (ví dụ thêm thumbnailUrl) vào JSON response có cần tăng major version từ 1.0 lên 2.0 không?',
    'Tự hỏi liệu các client v1 hiện tại có bị sập khi thấy thêm trường mới hay không.',
    'Thông thường là không — thêm trường mới là thay đổi tương thích ngược (non-breaking change). Chỉ cần tăng major version khi xóa/đổi tên trường, đổi kiểu dữ liệu hoặc thay đổi ý nghĩa nghiệp vụ khiến client cũ bị lỗi.'
),
(
    (SELECT id FROM lessons WHERE slug = 'api-versioning-goc-trong-spring-boot-4'),
    2,
    'PREDICTION',
    'Với ApiVersionConfigurer đặt useRequestHeader("API-Version").setDefaultVersion("1.0"), khi client cũ gọi GET /api/courses mà không đính kèm header API-Version, Spring Boot 4.2 gọi phương thức nào?',
    'Kiểm tra giá trị default version đã cấu hình.',
    'Spring Boot 4.2 tự động ánh xạ request đó về phương thức gắn version = "1.0", giữ cho các client cũ tiếp tục hoạt động mà không cần nâng cấp ngay.'
),
(
    (SELECT id FROM lessons WHERE slug = 'restclient-http-exchange-va-openapi'),
    1,
    'REFLECTION',
    'Nếu interface @HttpExchange trông giống hệt một lời gọi phương thức Java bình thường, lập trình viên rất dễ mắc sai lầm hiệu năng nào?',
    'So sánh độ trễ của một lời gọi trong bộ nhớ RAM và một chuyến gọi mạng HTTP.',
    'Dễ vô tình đặt lời gọi @HttpExchange vào trong vòng lặp for lớn hoặc bên trong một database transaction (@Transactional) đang mở, khiến hàng chục chuyến mạng chậm chạp làm cạn kiệt database connection pool.'
),
(
    (SELECT id FROM lessons WHERE slug = 'restclient-http-exchange-va-openapi'),
    2,
    'DEBUGGING',
    'Dịch vụ chứng chỉ bên ngoài bị treo không trả phản hồi, dẫn tới toàn bộ máy chủ LMS hết sạch thread xử lý sau vài phút. Cấu hình bắt buộc nào đang bị thiếu trên RestClient?',
    'Nghĩ tới thời gian chờ tối đa khi mở kết nối và khi đợi byte phản hồi.',
    'Thiếu connectTimeout và readTimeout trên HTTP client nền của RestClient. Nếu không đặt timeout, mỗi request gọi đi sẽ treo vô thời hạn cho tới khi làm nghẽn toàn bộ tài nguyên ứng dụng.'
);
