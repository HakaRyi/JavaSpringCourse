UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở ngay ba file trong dự án `SpringCourseBE` của bạn:
- `course/controller/CourseController.java`
- `course/service/CourseService.java`
- `course/repository/CourseRepository.java`

Bạn sẽ thấy `CourseController` cần `CourseService`, còn `CourseService` cần `CourseRepository`, `LessonProgressRepository` và `LessonService`. Nhưng trong toàn bộ mã nguồn dự án, bạn không hề thấy dòng `new CourseService(...)` nào cả. Sau bài học này, bạn sẽ hiểu tận gốc vì sao Spring đảo ngược quyền khởi tạo đối tượng (IoC) và tự tiêm phụ thuộc (DI) qua constructor.

> **Ví dụ đời thường**: Giống như một quán cà phê chuyên nghiệp — barista (Service) không tự trồng cà phê hay đóng máy pha (Repository). Quản lý ca (ApplicationContext) chuẩn bị sẵn máy móc và đưa đúng dụng cụ vào tay barista ngay khi mở ca. *Ranh giới ẩn dụ*: quản lý ca là con người có thể linh hoạt, còn `ApplicationContext` khởi tạo đồ thị bean theo metadata (`@RestController`, `@Service`, `@Repository`) và quy tắc nghiêm ngặt lúc startup.

## 2. Chướng ngại đầu tiên
Giả sử trong `CourseController` bạn tự gọi `new` trực tiếp để tạo tầng xử lý:

```java
public class CourseController {
    private final CourseService courseService = new CourseService(
            new CourseRepositoryImpl(),
            new LessonProgressRepositoryImpl(),
            new LessonServiceImpl()
    );
}
```

Ngay khi dự án thêm `CourseControllerIntegrationTest` hoặc đổi cách truy vấn database, bạn mắc kẹt vì không thể thay thế `CourseRepository` bằng bản giả lập hay proxy JPA của Spring.

## 3. Tại sao điều đó xảy ra?
Khi một class tự gọi `new` cho phụ thuộc của nó, nó đồng thời giữ **hai trách nhiệm**:
- Thực thi nghiệp vụ (lấy danh sách khóa học).
- Quyết định cách tạo và lắp ráp toàn bộ chuỗi phụ thuộc phía sau.

Hậu quả là `CourseController` bị gắn cứng (tight coupling) vào implementation cụ thể, khiến code khó mở rộng và gần như không thể kiểm thử cô lập.

## 4. Tìm ra giải pháp
Thay vì tự tạo phụ thuộc, `SpringCourseBE` chuyển quyền tạo và nối dây (wiring) cho **IoC Container** (`ApplicationContext`) thông qua **Constructor Injection**:

File `SpringCourseBE/src/main/java/com/springcourse/lms/course/controller/CourseController.java`:
```java
@RestController
@RequestMapping("/api/v1/courses")
public class CourseController {

    private final CourseService courseService;

    public CourseController(CourseService courseService) {
        this.courseService = courseService;
    }
}
```

File `SpringCourseBE/src/main/java/com/springcourse/lms/course/service/CourseService.java`:
```java
@Service
@Transactional(readOnly = true)
public class CourseService {

    private final CourseRepository courseRepository;
    private final LessonProgressRepository progressRepository;
    private final LessonService lessonService;

    public CourseService(
            CourseRepository courseRepository,
            LessonProgressRepository progressRepository,
            LessonService lessonService
    ) {
        this.courseRepository = courseRepository;
        this.progressRepository = progressRepository;
        this.lessonService = lessonService;
    }
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Tự gọi `new` trong Controller | Constructor Injection trong `SpringCourseBE` |
| --- | --- | --- |
| Quyền tạo đối tượng | `CourseController` tự chịu trách nhiệm | `ApplicationContext` quản lý vòng đời |
| Tính bất biến | Khó dùng `final` cho mọi dependency | Tất cả field đều `private final` |
| Phát hiện thiếu bean | Lỗi `NullPointerException` lúc gọi API | Dừng ngay lúc khởi động (fail-fast) |
| Kiểm thử đơn vị | Không thay được dependency thật | Truyền mock thẳng vào constructor |

Khi `SpringApplication.run(LmsApplication.class, args)` chạy, Spring quét package `com.springcourse.lms`, đăng ký các bean definition (`CourseRepository`, `LessonService`, `CourseService`, `CourseController`), sắp xếp thứ tự phụ thuộc và gọi từng constructor theo đúng đồ thị.

## 6. Chướng ngại tiếp theo
Nếu một developer lười gõ constructor và dùng Field Injection (`@Autowired private CourseService courseService;`), code vẫn chạy — vậy vấn đề nằm ở đâu? Và chuyện gì xảy ra nếu `CourseService` lại inject ngược lại một bean đang inject `CourseService`?

## 7. Tiến hóa giải pháp
Field Injection ẩn đi các phụ thuộc bắt buộc, không dùng được `final` và khiến bạn không thể `new CourseService(...)` trong unit test thuần JUnit. Trong khi đó, Constructor Injection ở `SpringCourseBE` biến phụ thuộc vòng (circular dependency) thành lỗi rõ ràng ngay khi boot để bạn tách lại kiến trúc 3-layer sạch sẽ.

Để đối chiếu trong dự án: mở `auth/controller/AuthController.java` và `auth/service/AuthService.java`, bạn sẽ thấy cả dự án nhất quán dùng 100% Constructor Injection và **không có bất kỳ `@Autowired` field nào**.

## 8. Bức tranh toàn cảnh
IoC và `ApplicationContext` là xương sống của cả `SpringCourseBE` lẫn Spring Boot 4.2. Ở bài tiếp theo, ta sẽ soi vào **vòng đời của Bean và Scope Singleton** bằng chính `JwtService` và `CourseService` của dự án.

*Ghi chú nhãn hiệu: Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.*'
WHERE slug = 'ioc-di-va-application-context';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Trong `SpringCourseBE`, mỗi lần học viên gọi `GET /api/v1/courses` hoặc `POST /api/v1/auth/login`, Spring không hề tạo mới `CourseService` hay `JwtService`. Cả hai đều là **Singleton Bean** dùng chung cho toàn bộ luồng HTTP song song. Sau bài này, bạn sẽ hiểu vòng đời từ lúc khởi tạo đến khi hủy của Bean và vì sao lưu trạng thái người dùng trong field của Service là lỗi bảo mật nghiêm trọng.

> **Ví dụ đời thường**: Một `Singleton` Service giống như cây bút công chứng dùng chung tại quầy giao dịch — ai ký xong cũng trả lại, không ai được viết sẵn tên mình lên thân bút. *Ranh giới ẩn dụ*: cây bút chỉ phục vụ từng người theo lượt, còn `CourseService` và `JwtService` trong Tomcat phục vụ **hàng chục thread cùng lúc** trong bộ nhớ.

## 2. Chướng ngại đầu tiên
Thử tưởng tượng ai đó thêm một biến tạm `currentLearnerKey` vào `CourseService.java` để khỏi phải truyền tham số giữa các method:

```java
@Service
public class CourseService {

    private String currentLearnerKey;

    public List<CourseResponse> getPublishedCourses(CourseLevel level, String keyword, String learnerKey) {
        this.currentLearnerKey = learnerKey;
        return loadForCurrentLearner();
    }
}
```

Khi học viên A (`user:1`) và học viên B (`user:2`) gọi API cùng một mili-giây, thread của B ghi đè `this.currentLearnerKey = "user:2"` ngay trước khi thread của A đọc lại — kết quả là **học viên A thấy tiến độ của học viên B**.

## 3. Tại sao điều đó xảy ra?
Trong Spring, scope mặc định của mọi `@Service`, `@RestController`, `@Repository` là **`singleton`** — nghĩa là **mỗi `ApplicationContext` chỉ tạo đúng 1 instance duy nhất**. Khi Tomcat nhận 50 request đồng thời, 50 thread cùng đọc/ghi chung một vùng nhớ `this.*` của instance `CourseService` đó.

## 4. Tìm ra giải pháp
Hãy xem cách `SpringCourseBE` giữ mọi Service hoàn toàn **stateless** (chỉ giữ dependency/cấu hình bất biến `final`), còn dữ liệu từng request luôn đi qua tham số hoặc biến cục bộ trên stack riêng của từng thread.

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/JwtService.java`:
```java
@Service
public class JwtService {

    private final JwtProperties properties;
    private final SecretKey signingKey;

    public JwtService(JwtProperties properties) {
        this.properties = properties;
        byte[] keyBytes = properties.secret().getBytes(StandardCharsets.UTF_8);
        if (keyBytes.length < 32) {
            throw new IllegalStateException("app.jwt.secret phải dài tối thiểu 32 bytes cho thuật toán HS256");
        }
        this.signingKey = Keys.hmacShaKeyFor(keyBytes);
    }
}
```

`signingKey` được tạo **đúng 1 lần** trong constructor khi ứng dụng khởi động, không bao giờ thay đổi, nên 1.000 thread cùng ký và xác thực JWT hoàn toàn an toàn.

## 5. Hiểu sâu cơ chế & So sánh Before/After
Chu trình sống của một Singleton Bean trong Spring đi qua các bước chính:
1. Instantiation: gọi constructor (`new JwtService(properties)`).
2. Dependency Injection & Aware callbacks.
3. Initialization: `@PostConstruct` / `InitializingBean` (nơi kiểm tra hợp lệ tài nguyên).
4. Proxy wrapping: tạo proxy cho `@Transactional` (xem ở `CourseService` và `AuthService`).
5. Ready to serve: phục vụ mọi request cho tới khi dừng ứng dụng.
6. Destruction: `@PreDestroy` giải phóng kết nối.

| Tiêu chí | Field mutable `currentLearnerKey` | Stateless `CourseService` & `JwtService` |
| --- | --- | --- |
| Thread-safety | Race condition, rò rỉ dữ liệu chéo | An toàn tuyệt đối giữa các request |
| Tốc độ khởi tạo | Vẫn 1 instance nhưng hỏng dữ liệu | Tái sử dụng `signingKey` 1 lần duy nhất |
| Kiểm thử đồng thời | Lỗi chập chờn khó tái hiện | Hành vi dự đoán được 100% |

## 6. Chướng ngại tiếp theo
Đôi khi bạn thật sự cần một đối tượng chỉ sống trong phạm vi 1 HTTP request (ví dụ mang theo traceId hoặc metadata riêng) hoặc tạo mới mỗi lần yêu cầu. Nếu cứ ép tất cả thành Singleton thì phải làm sao?

## 7. Tiến hóa giải pháp
Spring cung cấp các scope chuyên biệt:
- `prototype`: tạo instance mới mỗi lần lấy bean (lưu ý Spring không tự gọi `@PreDestroy` cho prototype).
- `request` (`@RequestScope`): mỗi HTTP request có 1 instance riêng — dùng cẩn thận vì tốn chi phí cấp phát hơn truyền tham số tường minh.

Trong `SpringCourseBE`, chúng ta chọn cách gọn và rõ nhất: giữ `CourseService`, `LessonService`, `AuthService`, `JwtService` là **Singleton stateless** và truyền `AuthenticatedUser user` từ SecurityContext vào method.

## 8. Bức tranh toàn cảnh
Biết rõ Bean được tạo ra và sống như thế nào là tiền đề để hiểu cách **Spring Boot 4.2 tự động cấu hình hàng chục bean** (Tomcat, DataSource, Flyway, SecurityFilterChain) mà không cần bạn tự viết `@Bean` từng cái ở bài tiếp theo.'
WHERE slug = 'bean-lifecycle-va-scopes';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/LmsApplication.java` và `SpringCourseBE/pom.xml`. Chỉ với 11 dòng Java, ứng dụng của bạn đã tự dựng sẵn Tomcat cổng `8080`, `DataSource` PostgreSQL cổng `5433`, JPA Hibernate, Flyway migration và Spring Security filter chain. Bài này giúp bạn giải mã cơ chế **Auto-configuration** và điểm khác biệt về starter dạng module của **Spring Boot 4.2**.

> **Ví dụ đời thường**: Giống như mua bộ nồi lẩu đóng gói sẵn theo từng món — chỉ cần mở hộp “JPA” là có sẵn nước dùng (Hibernate) và bếp (DataSource). *Ranh giới ẩn dụ*: gói thực phẩm không biết bạn có mang bếp riêng hay không, còn Auto-configuration kiểm tra classpath và `@ConditionalOnMissingBean` trước khi tự tạo bean.

## 2. Chướng ngại đầu tiên
Giả sử bạn muốn dùng `PasswordEncoder` dạng BCrypt trong `SecurityConfig.java` của dự án, hoặc muốn tự định nghĩa `CorsConfigurationSource`. Nếu Auto-configuration luôn tạo sẵn bean mặc định bất chấp code của bạn thì ứng dụng sẽ lỗi xung đột 2 bean cùng kiểu (`NoUniqueBeanDefinitionException`).

## 3. Tại sao điều đó xảy ra?
Trong Java Spring thuần (không có Spring Boot), bạn phải tự khai báo thủ công hàng loạt `@Bean` cho `DispatcherServlet`, `Jackson`, `EntityManagerFactory`, `PlatformTransactionManager`. Spring Boot giải quyết bằng **Auto-configuration có điều kiện** — chỉ kích hoạt khi hội đủ 3 yếu tố: có thư viện trên classpath, có property phù hợp, và bạn chưa tự khai báo bean thay thế.

## 4. Tìm ra giải pháp
Đây là điểm khởi động thật của dự án tại `SpringCourseBE/src/main/java/com/springcourse/lms/LmsApplication.java`:

```java
@SpringBootApplication
@ConfigurationPropertiesScan
public class LmsApplication {

    public static void main(String[] args) {
        SpringApplication.run(LmsApplication.class, args);
    }
}
```

Và các starter khai báo trong `SpringCourseBE/pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Khi `SecurityConfig.java` của dự án khai báo `@Bean public SecurityFilterChain securityFilterChain(...)` và `@Bean public PasswordEncoder passwordEncoder()`, Auto-configuration mặc định của Spring Security thấy `@ConditionalOnMissingBean` không còn đúng nên **tự động nhường chỗ** cho cấu hình JWT stateless của bạn.

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Khía cạnh | Spring Boot 3.4.5 (`SpringCourseBE` hiện tại) | Spring Boot 4.2 (Chuẩn 2026) |
| --- | --- | --- |
| Auto-config jar | Gom chung trong `spring-boot-autoconfigure` lớn | Tách nhỏ thành các module độc lập |
| Starter web | `spring-boot-starter-web` | Chuyển hướng sang `spring-boot-starter-webmvc` |
| Starter test | `spring-boot-starter-test` gom nhiều thứ | Module test tách rõ (`webmvc-test`, `data-jpa-test`) |
| Kiểm tra kích hoạt | Chạy với cờ `--debug` | Vẫn dùng `--debug` xem Condition Evaluation Report |

Chính nhờ tách module trong Boot 4.2, dung lượng classpath nhỏ hơn, khởi động nhanh hơn và tránh kéo theo những auto-configuration không dùng tới.

## 6. Chướng ngại tiếp theo
Khi một cấu hình trong `application.yml` không hoạt động hoặc bạn thấy log `Using generated security password`, làm sao biết chính xác lớp Auto-configuration nào đã bật và vì sao?

## 7. Tiến hóa giải pháp
Hãy chạy `SpringCourseBE` với tham số `--debug` để xem **Conditions Evaluation Report** chia rõ 2 mục: *Positive matches* (đã kích hoạt vì thỏa điều kiện) và *Negative matches* (đã bỏ qua vì thiếu class hoặc bạn đã tự khai báo bean).

```bash
./mvnw spring-boot:run -Dspring-boot.run.arguments=--debug
```

Để ý ngay trong log khởi động của dự án: `UserDetailsServiceAutoConfiguration` in mật khẩu sinh ngẫu nhiên vì ta dùng `JwtAuthenticationFilter` thay vì `UserDetailsService` DB — đó chính là dấu hiệu một auto-config đã khớp điều kiện mặc định!

## 8. Bức tranh toàn cảnh
Khi hiểu được `@SpringBootApplication`, `@ConditionalOnMissingBean` và sự tiến hóa modular starter của Spring Boot 4.2, bạn sẽ không còn xem cấu hình Spring là “phép màu” nữa. Bài tiếp theo đi vào cách dự án quản lý cấu hình an toàn kiểu với `@ConfigurationProperties` và Profiles.'
WHERE slug = 'auto-configuration-va-starter-boot-4';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Mở `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/JwtProperties.java`, `application.yml` và `application-test.yml`. Dự án của bạn cần chạy ở 2 môi trường khác hẳn nhau: **PostgreSQL cổng 5433** khi dev thực tế và **H2 in-memory** khi chạy `./mvnw test`. Bài học này chỉ ra cách đóng gói cấu hình type-safe và tách profile sạch sẽ.

> **Ví dụ đời thường**: Giống như bảng công tắc điện của căn nhà có ghi nhãn rõ từng phòng (“Đèn bếp”, “Máy lạnh”) và chế độ “Ở nhà / Đi vắng” (Profile). *Ranh giới ẩn dụ*: công tắc điện gạt trực tiếp khi đang sống, còn `@ConfigurationProperties` được bind và xác thực ngay lúc ứng dụng khởi động.

## 2. Chướng ngại đầu tiên
Nếu bạn rải `@Value("${app.jwt.secret}")`, `@Value("${app.jwt.access-token-expiration-ms}")` khắp `JwtService`, `AuthController`, `SecurityConfig`, chỉ cần gõ sai một chữ trong tên key (`expriation` thay vì `expiration`) là ứng dụng chết ở runtime hoặc lấy nhầm giá trị mặc định.

## 3. Tại sao điều đó xảy ra?
`@Value` gắn chặt từng chuỗi ký tự rải rác ở nhiều class, không gom nhóm theo domain cấu hình (`app.jwt.*`), khó tái sử dụng và làm constructor của Service bị phình to bởi quá nhiều tham số rời rạc (`String`, `long`, `boolean`).

## 4. Tìm ra giải pháp
`SpringCourseBE` gom toàn bộ cấu hình JWT vào một **Java `record` bất biến** có `@ConfigurationProperties(prefix = "app.jwt")`, được quét tự động bởi `@ConfigurationPropertiesScan` trên `LmsApplication`.

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/JwtProperties.java`:
```java
@ConfigurationProperties(prefix = "app.jwt")
public record JwtProperties(
        String secret,
        long accessTokenExpirationMs,
        long refreshTokenExpirationMs,
        String refreshCookieName,
        boolean refreshCookieSecure
) {
}
```

File `SpringCourseBE/src/main/resources/application.yml`:
```yaml
app:
  cors:
    allowed-origins: ${CORS_ALLOWED_ORIGINS:http://localhost:5173}
  jwt:
    secret: ${JWT_SECRET:springLeafCartoonAcademy2026SuperSecretSigningKeyAtLeast64BytesLong!}
    access-token-expiration-ms: ${JWT_ACCESS_EXP_MS:900000}
    refresh-token-expiration-ms: ${JWT_REFRESH_EXP_MS:604800000}
    refresh-cookie-name: ${JWT_REFRESH_COOKIE_NAME:springleaf_refresh_token}
    refresh-cookie-secure: ${JWT_REFRESH_COOKIE_SECURE:false}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Nhiều `@Value` rời rạc | `JwtProperties` record + Profiles |
| --- | --- | --- |
| Gom nhóm cấu hình | Rải rác ở nhiều file | Một nguồn sự thật duy nhất (`app.jwt.*`) |
| Tính bất biến | Phụ thuộc người viết | Java `record` bất biến hoàn toàn |
| Tách môi trường | Dễ ghi nhầm DB dev khi test | `application-test.yml` dùng H2 cô lập |
| Bảo mật bí mật | Hardcode trực tiếp trong code | Đọc qua biến môi trường `${JWT_SECRET}` |

Khi chạy test (`@ActiveProfiles("test")`), Spring Boot nạp `application.yml` rồi ghi đè phần trùng bằng `application-test.yml` (datasource chuyển sang `jdbc:h2:mem:lms_test;MODE=PostgreSQL` mà vẫn giữ cấu trúc Flyway giống production).

## 6. Chướng ngại tiếp theo
Khi deploy lên server production, bạn **không bao giờ được** để giá trị fallback secret mặc định hoặc `refreshCookieSecure: false` chạy thật, và log dạng chữ thuần rất khó tìm kiếm khi có sự cố hàng nghìn request/giây.

## 7. Tiến hóa giải pháp
Bạn có thể bật validation ngay trên `JwtProperties` (`@Validated`, `@NotBlank`, `@Min`) để từ chối khởi động nếu thiếu secret trên production, đồng thời bật **Structured Logging (JSON)** để các hệ thống thu thập log (Loki, ELK) tự tách trường `traceId`, `level`, `logger`:

```yaml
logging:
  structured:
    format:
      console: ecs
```

Đừng quên trên môi trường HTTPS production luôn đặt `JWT_REFRESH_COOKIE_SECURE=true` và truyền `JWT_SECRET` ngẫu nhiên tối thiểu 64 bytes qua biến môi trường.

## 8. Bức tranh toàn cảnh
Quản lý cấu hình chuẩn giúp cùng một file `.jar` của `SpringCourseBE` chạy mượt từ laptop Windows (`localhost:5433`), CI test (H2) đến Docker production. Bài cuối Mô-đun 1 sẽ nâng cấp an toàn kiểu `null` với **JSpecify** trên chính các DTO `record` của dự án.'
WHERE slug = 'configuration-properties-profiles-logging';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `CourseResponse.java` và `LessonDetailResponse.java` trong `SpringCourseBE`. Có những field luôn có giá trị (`id`, `slug`, `title`), nhưng cũng có những field **hoàn toàn có thể `null`** (`thumbnailUrl`, `prerequisites`, `previousLessonSlug`, `nextLessonSlug`). Bài học này giúp bạn dùng **Java 21 `record`** kết hợp chuẩn **JSpecify** của Spring Framework 7 / Spring Boot 4.2 để chặn lỗi `NullPointerException` ngay từ bước biên dịch.

> **Ví dụ đời thường**: Giống như hồ sơ khám bệnh ghi rõ ô nào **bắt buộc điền** và ô nào **có thể để trống**. *Ranh giới ẩn dụ*: lễ tân đọc hồ sơ bằng mắt, còn trình biên dịch và IDE kiểm tra `@NullMarked` / `@Nullable` tự động trên toàn bộ lời gọi hàm.

## 2. Chướng ngại đầu tiên
Trong `LessonDetailResponse.java` của dự án:
- Ở bài 1.1 (`ioc-di-va-application-context`), `previousLessonSlug` là `null`.
- Ở bài cuối (`mo-rong-spring-ai-va-lo-trinh-capstone`), `nextLessonSlug` là `null`.
- Trong `CourseController.java`, tham số `@AuthenticationPrincipal AuthenticatedUser user` là `null` nếu người dùng chưa đăng nhập!

Nếu không có hợp đồng null rõ ràng, một developer mới viết `user.learnerKey()` thẳng trong `CourseController` mà quên kiểm tra `user == null` sẽ gây `500 NullPointerException` ngay khi khách ghé thăm `/api/v1/courses`.

## 3. Tại sao điều đó xảy ra?
Trong Java truyền thống, **mọi kiểu tham chiếu (`String`, `AuthenticatedUser`, `Course`) đều mặc định chấp nhận `null`**. Trước Spring Framework 7, mỗi thư viện lại dùng một bộ annotation khác nhau (`javax.annotation.Nullable`, `org.jetbrains.annotations.Nullable`, `org.springframework.lang.Nullable`), khiến IDE và công cụ static analysis khó hiểu thống nhất.

## 4. Tìm ra giải pháp
Đầu tiên, `SpringCourseBE` đã áp dụng chuẩn Java 21 **`record`** cho toàn bộ DTO để loại bỏ getter/setter/equals boilerplate:

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/model/AuthenticatedUser.java`:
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

Khi nâng lên **Spring Boot 4.2 / Spring Framework 7**, ta đặt `@NullMarked` ở cấp package (`package-info.java`) để mặc định mọi tham số & giá trị trả về đều **không được null**, rồi chỉ đánh dấu `@Nullable` cho đúng các trường thực sự cho phép `null`:

```java
@NullMarked
package com.springcourse.lms.lesson.dto;

import org.jspecify.annotations.NullMarked;
```

```java
public record LessonDetailResponse(
        Long id,
        String slug,
        String title,
        List<String> keyTakeaways,
        @Nullable String previousLessonSlug,
        @Nullable String nextLessonSlug
) {
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Không có hợp đồng Null | `@NullMarked` + `@Nullable` (JSpecify) |
| --- | --- | --- |
| Mặc định tham số | Có thể `null` bất kỳ đâu | Mặc định Non-Null trên toàn package |
| Chỗ bắt buộc check `null` | Phải đọc thân hàm đoán mò | Chữ ký hàm ghi rõ `@Nullable` |
| Phân tích tĩnh (NullAway) | Bỏ sót lỗi tiềm ẩn | Báo lỗi ngay khi biên dịch |
| Phía TypeScript (`SpringCourseFE`) | Khó đồng bộ kiểu | Khớp 1-1 với `previousLessonSlug: string \| null` |

Hãy xem `SpringCourseFE/src/features/lessons/types.ts` — phía Frontend cũng đang dùng kiểu chính xác `previousLessonSlug: string | null` và `thumbnailUrl: string | null` khớp hoàn toàn với Backend!

## 6. Chướng ngại tiếp theo
Đặt `@NullMarked` không tự ném exception ở runtime nếu một thư viện ngoài hoặc JSON từ client cố tình truyền `null` vào field không cho phép.

## 7. Tiến hóa giải pháp
JSpecify là **hợp đồng kiểu tĩnh** (compile-time / IDE). Để bảo vệ cả runtime, ta kết hợp 3 lớp phòng thủ giống hệt `SpringCourseBE`:
1. **Jakarta Validation** (`@NotBlank`, `@NotNull`, `@Email`) ở DTO request (`RegisterRequest.java`).
2. **Database constraint** (`NOT NULL`) trong Flyway migration (`V1`, `V3`, `V11`).
3. **JSpecify `@NullMarked` / `@Nullable`** cho tầng Service & DTO trả về trên Spring Boot 4.2.

## 8. Bức tranh toàn cảnh
Chúc mừng bạn đã hoàn thành **Mô-đun 1**! Toàn bộ cơ chế IoC/DI, Bean Singleton, Auto-configuration, `@ConfigurationProperties` và Java 21 `record`/JSpecify đều nằm ngay trong mã nguồn `SpringCourseBE`. Ở **Mô-đun 2**, ta sẽ lần theo từng HTTP request khi đi qua `CourseController` và `LessonController`.'
WHERE slug = 'jspecify-null-safety-va-java-hien-dai';
