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
    (SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'),
    'kien-truc-security-filter-chain',
    1,
    'Kiến trúc SecurityFilterChain và Lambda DSL chuẩn Spring Security 7',
    'Hiểu cách Spring Security chặn request trước khi vào Controller và viết cấu hình đúng chuẩn Security 7 (không còn and() hay AntPathRequestMatcher).',
    60,
    'Vẽ được đường đi của request qua SecurityFilterChain và cấu hình phân quyền rõ ràng bằng Lambda DSL mới nhất.',
    'Sao chép cấu hình Security từ các blog 2021–2023 dùng and(), authorizeRequests() hay AntPathRequestMatcher sẽ gãy biên dịch ngay trên Spring Security 7.',
    '## 1. Mục tiêu

Chúng ta muốn mở công khai các API xem danh mục khóa học (`GET /api/v1/courses/**`) nhưng khóa chặt mọi API ghi dữ liệu (`POST`, `PUT`, `DELETE`) và API tiến độ cá nhân — đảm bảo yêu cầu chưa xác thực bị chặn ngay từ cửa ngõ trước khi chạm tới logic nghiệp vụ.

## 2. Chướng ngại đầu tiên

Nếu chép một đoạn cấu hình phổ biến từ bài hướng dẫn cũ (Spring Boot 2.x/3.0), bạn sẽ gặp các API đã bị khai tử:

```java
http.authorizeRequests()
    .antMatchers("/api/v1/courses/**").permitAll()
    .anyRequest().authenticated()
    .and()
    .csrf().disable();
```

Trên **Spring Security 7** (đi cùng Spring Boot 4.2), `and()`, `authorizeRequests()`, `AntPathRequestMatcher` và kế thừa `WebSecurityConfigurerAdapter` đều **đã bị loại bỏ hoàn toàn**. Tệ hơn, ngay cả khi gõ lại đúng cú pháp, nếu không hiểu thứ tự Filter, lập trình viên vẫn bối rối vì sao `@RestControllerAdvice` không bắt được lỗi 401/403.

## 3. Tại sao điều đó xảy ra?

Spring Security không chạy bên trong Controller. Nó đứng ở tầng **Servlet Filter** (trước cả `DispatcherServlet`) dưới dạng một chuỗi bộ lọc liên tiếp gọi là **`SecurityFilterChain`**. Mỗi bộ lọc làm đúng một nhiệm vụ: thiết lập header bảo mật, kiểm tra CORS, đọc token/session, xác thực danh tính, rồi kiểm tra quyền truy cập (`AuthorizationFilter`).

Việc loại bỏ chuỗi gọi `.and()` và chuyển sang **Lambda DSL** trong Spring Security 7 giúp cấu hình có cấu trúc khối rõ ràng, tránh nhầm lẫn ngữ cảnh lồng nhau giữa các tính năng bảo mật.

## 4. Tìm ra giải pháp

Trong Spring Security 7, bạn chỉ cần khai báo một `@Bean` kiểu **`SecurityFilterChain`** cấu hình qua `HttpSecurity` với **Lambda DSL**:

- Dùng **`authorizeHttpRequests`** thay cho `authorizeRequests`.
- Dùng **`PathPatternRequestMatcher`** (mặc định qua `requestMatchers(...)`) thay cho `AntPathRequestMatcher`.
- Tách riêng **`AuthenticationEntryPoint`** (trả 401 JSON) và **`AccessDeniedHandler`** (trả 403 JSON) để lỗi bảo mật cũng nhất quán với chuẩn `ProblemDetail` của hệ thống.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng **`SecurityFilterChain` như cổng an ninh nhiều lớp ở sân bay**. Lớp 1 kiểm tra thẻ lên máy bay (CORS/header); lớp 2 kiểm tra hộ chiếu (JWT/Session Authentication); lớp 3 kiểm tra quyền vào phòng chờ VIP (Authorization). Nếu hành khách trượt ngay ở lớp 2, bảo vệ lập tức mời quay lại với mã `401 Unauthorized` — hành khách **chưa từng bước chân vào sảnh nhà ga (`DispatcherServlet` / `@RestController`)**.

*Giới hạn của phép ví von*: Khác với bảo vệ ở sân bay chỉ kiểm tra một lần lúc vào cửa, trong ứng dụng web **mọi HTTP request** (kể cả khi chỉ tải một tài nguyên nhỏ) đều phải đi qua lại chuỗi Filter; với mô hình JWT stateless, server không lưu danh sách ai đang ở trong phòng nên phải xác minh chữ ký token ở mỗi request.

**Before**: Chuỗi `.and()` cũ với `authorizeRequests()` và `antMatchers()` như ở Mục 2 (không biên dịch được trên Security 7).

**After** (Lambda DSL chuẩn Spring Security 7):

```java
@Configuration
@EnableMethodSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
                .csrf(AbstractHttpConfigurer::disable)
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(HttpMethod.GET, "/api/v1/health", "/api/v1/courses/**").permitAll()
                        .requestMatchers("/api/v1/admin/**").hasRole("ADMIN")
                        .anyRequest().authenticated())
                .build();
    }
}
```

Cấu hình trên áp dụng nguyên tắc **Deny-by-default** (`anyRequest().authenticated()` đặt cuối cùng): bất kỳ endpoint mới nào bạn thêm sau này mà quên mở công khai sẽ mặc định được bảo vệ thay vì vô tình lộ ra ngoài Internet.

## 6. Chướng ngại tiếp theo

Tới đây cánh cửa bảo mật đã đứng đúng vị trí. Câu hỏi kế tiếp là: khi một người dùng gửi email và mật khẩu để đăng nhập, chúng ta phải **lưu mật khẩu** thế nào cho an toàn và phân quyền chi tiết đến từng hành động của `STUDENT`, `INSTRUCTOR` và `ADMIN` ra sao?

## 7. Tiến hóa giải pháp

Khi có API thuần nội bộ hoặc SPA cookie, đừng tắt CSRF một cách mù quáng — hãy xem kỹ bài 5 của Mô-đun này để áp dụng `csrf.spa()` của Spring Security 7 đúng trường hợp. Đồng thời, nhớ đọc mục *Removals* và *What''s New 7.0* trên tài liệu gốc Spring Security trước khi viết bất kỳ cấu hình bảo mật mới nào.

## 8. Bức tranh toàn cảnh

Nắm vững `SecurityFilterChain` là chìa khóa mở toàn bộ Spring Security 7: mọi cơ chế tiếp theo (form login, JWT filter, OAuth2, MFA) đều chỉ là cắm đúng bộ lọc vào đúng vị trí trong chuỗi này. Bài tiếp theo sẽ đi vào **băm mật khẩu an toàn và thiết kế phân quyền RBAC**.',
    'Spring Security 7 loại bỏ hoàn toàn and(), authorizeRequests() và AntPathRequestMatcher.|Cấu hình SecurityFilterChain bằng Lambda DSL và luôn kết thúc bằng anyRequest().authenticated() (deny-by-default).|SecurityFilterChain đứng trước DispatcherServlet nên lỗi 401/403 cần xử lý ở tầng Security.|Bật @EnableMethodSecurity để kết hợp bảo vệ cả ở tầng URL lẫn phương thức Service.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'),
    'xac-thuc-mat-khau-va-rbac',
    2,
    'Xác thực mật khẩu an toàn và phân quyền RBAC theo nguyên tắc đặc quyền tối thiểu',
    'Hiểu vì sao tuyệt đối không mã hóa mật khẩu bằng SHA-256 thuần, cách dùng PasswordEncoder và kiểm tra quyền bằng RBAC/@PreAuthorize.',
    55,
    'Thiết kế lưu trữ mật khẩu chống tấn công brute-force/rainbow table và áp dụng phân quyền RBAC đúng tầng.',
    'Lưu mật khẩu dạng văn bản thuần hoặc hash nhanh (MD5/SHA-256) khiến toàn bộ tài khoản bị bẻ khóa trong vài phút nếu lộ bảng users.',
    '## 1. Mục tiêu

Chúng ta muốn hệ thống LMS cho phép học viên đăng ký tài khoản an toàn (ngay cả khi kẻ xấu đánh cắp được bản sao database vẫn không đọc được mật khẩu gốc) và bảo đảm học viên không thể gọi API tạo/xóa khóa học dành riêng cho giảng viên hoặc quản trị viên.

## 2. Chướng ngại đầu tiên

Sai lầm kinh điển là lưu thẳng mật khẩu người dùng hoặc băm bằng SHA-256 không muối:

```java
String hashed = sha256Hex(rawPassword);
user.setPasswordHash(hashed);
```

Với card đồ họa hiện đại, kẻ tấn công có thể thử hàng tỷ mật khẩu SHA-256 mỗi giây; hai người dùng đặt cùng mật khẩu `Password123` lại có cùng chuỗi băm hệt nhau, tạo điều kiện cho tấn công bảng cầu vồng (rainbow table).

## 3. Tại sao điều đó xảy ra?

MD5 và SHA-256 được thiết kế để chạy **càng nhanh càng tốt** (kiểm tra tính toàn vẹn tệp tin hàng GB). Nhưng với mật khẩu, tốc độ nhanh lại chính là **nhược điểm chí tử** vì nó tiếp tay cho kẻ tấn công vét cạn hàng triệu mật khẩu phổ biến mỗi giây.

## 4. Tìm ra giải pháp

Chúng ta cần một thuật toán băm mật khẩu **chậm có chủ đích (adaptive)** và **tự gắn muối ngẫu nhiên (salt)** cho từng người dùng:

- **`BCrypt`** (mặc định vững chắc) hoặc **`Argon2`** (mạnh về tốn cả CPU lẫn RAM), tích hợp qua `PasswordEncoder` của Spring Security (có sẵn `PasswordEncoderFactories.createDelegatingPasswordEncoder()` giúp dễ dàng nâng cấp thuật toán về sau mà không bắt người dùng đổi mật khẩu ngay; Spring Security 7 còn bổ sung tích hợp **Password4j**).
- **RBAC (Role-Based Access Control)** kết hợp **`@PreAuthorize`** cho kiểm tra quyền chi tiết theo vai trò và quyền sở hữu tài nguyên (ví dụ: giảng viên chỉ sửa được khóa học **của chính mình**).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem việc băm mật khẩu bằng BCrypt/Argon2 như **một chiếc két sắt có ổ khóa tự động nặng dần**. Người dùng đăng nhập chỉ cần quay khóa **1 lần** (mất 100–200ms — mắt thường không nhận ra độ trễ). Nhưng kẻ trộm muốn thử 100 triệu mật khẩu sẽ phải mất hàng năm trời. Và vì mỗi két có một **hạt muối ngẫu nhiên (salt)** khác nhau, hai người dùng cùng mật khẩu vẫn cho ra hai chuỗi băm hoàn toàn khác biệt.

*Giới hạn của phép ví von*: Dù băm mật khẩu mạnh tới đâu, nếu API đăng nhập không giới hạn số lần thử (rate limiting) hoặc người dùng đặt mật khẩu quá yếu (`123456`), tài khoản vẫn dễ bị tấn công dò mật khẩu trực tuyến.

**Before**: Băm mật khẩu bằng SHA-256 nhanh, không muối như ở Mục 2.

**After** (`DelegatingPasswordEncoder` + phân quyền RBAC/ownership):

```java
@Bean
public PasswordEncoder passwordEncoder() {
    return PasswordEncoderFactories.createDelegatingPasswordEncoder();
}
```

```java
@Service
public class CourseAdminService {

    @PreAuthorize("hasRole(''ADMIN'') or @courseOwnership.isOwner(authentication.name, #courseId)")
    public void deleteCourse(Long courseId) {
        courseRepository.deleteById(courseId);
    }
}
```

Chuỗi băm mà `DelegatingPasswordEncoder` sinh ra có tiền tố `{bcrypt}...` hoặc `{argon2}...`. Khi sau này công ty muốn đổi thuật toán mạnh hơn, Spring Security chỉ đọc tiền tố của từng user để xác thực đúng thuật toán cũ và mã hóa lại bằng thuật toán mới ngay lần đăng nhập kế tiếp.

## 6. Chướng ngại tiếp theo

Xác thực mật khẩu xong rồi — nhưng giao thức HTTP vốn **phi trạng thái (stateless)**. Làm sao để các request tiếp theo của học viên chứng minh được mình đã đăng nhập mà không bắt họ gõ lại email/mật khẩu ở mỗi lần bấm chuyển bài học?

## 7. Tiến hóa giải pháp

Khi thiết kế quyền trong Spring Security, hãy phân biệt rạch ròi **`ROLE_ADMIN`** (`hasRole("ADMIN")` tự thêm tiền tố `ROLE_`) và **authority** chi tiết (`hasAuthority("COURSE_DELETE")`). Khi quy mô nhóm tăng lên, quyền chi tiết (permission-based) dễ bảo trì hơn vì bạn không phải viết `if (role == ADMIN || role == CONTENT_MANAGER || role == LEAD_INSTRUCTOR)` khắp nơi.

## 8. Bức tranh toàn cảnh

Từ mật khẩu băm có muối với `DelegatingPasswordEncoder` tới phân quyền hai lớp (URL ở `SecurityFilterChain` + nghiệp vụ ở `@PreAuthorize`), chúng ta đã khóa chặt danh tính và thẩm quyền. Ở bài học tiếp theo, chúng ta sẽ giải quyết bài toán **duy trì phiên đăng nhập giữa các request với JWT Stateless và Refresh Token**.',
    'Không dùng MD5/SHA-256 thuần để lưu mật khẩu; dùng BCrypt/Argon2 qua DelegatingPasswordEncoder.|Chuỗi {bcrypt}/{argon2} cho phép nâng cấp thuật toán dần mà không làm gãy mật khẩu cũ.|Kết hợp bảo vệ URL trong SecurityFilterChain với @PreAuthorize kiểm tra quyền sở hữu ở tầng Service.|Luôn bổ sung rate limiting cho endpoint đăng nhập để chống dò mật khẩu trực tuyến.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'),
    'jwt-stateless-va-refresh-token',
    3,
    'JWT Stateless và vòng đời Refresh Token: Vì sao không để Access Token sống 30 ngày?',
    'Hiểu đúng cấu trúc chữ ký JWT, rủi ro không thu hồi được ngay và thiết kế cặp Access Token ngắn hạn + Refresh Token xoay vòng.',
    65,
    'Thiết kế luồng xác thực JWT an toàn, hiểu trade-off so với Session và biết cách thu hồi phiên đăng nhập khi cần.',
    'Dùng JWT sống 30 ngày và nhồi thông tin nhạy cảm vào payload khiến kẻ trộm token truy cập vô hạn và người dùng không thể đăng xuất cưỡng bức.',
    '## 1. Mục tiêu

Chúng ta muốn học viên đăng nhập một lần trên React hoặc ứng dụng di động và gọi API mượt mà qua nhiều máy chủ backend phía sau cân bằng tải (Load Balancer) — đồng thời vẫn có thể **đăng xuất ngay lập tức** hoặc khóa tài khoản bị lộ mà không phải đợi cả tháng.

## 2. Chướng ngại đầu tiên

Rất nhiều dự án mới học JWT phạm cùng một sai lầm: phát ra một chiếc JWT duy nhất có hạn **30 ngày**, thậm chí nhét cả email, số điện thoại, địa chỉ vào payload rồi lưu vào `localStorage` của trình duyệt. Khi máy tính học viên bị đánh cắp token hoặc khi quản trị viên bấm *"Khóa tài khoản"*, chiếc JWT kia vẫn **hoàn toàn hợp lệ cho tới hết 30 ngày**!

## 3. Tại sao điều đó xảy ra?

Hai hiểu lầm phổ biến về JWT (JSON Web Token):

1. **Payload của JWT chỉ được mã hóa Base64URL, KHÔNG bị mã hóa bí mật!** Bất kỳ ai cầm chuỗi token đều đọc thẳng toàn bộ nội dung bên trong. Chữ ký số (signature) chỉ bảo vệ tính **toàn vẹn** (chống sửa đổi).
2. **Vì server không lưu trạng thái (stateless)**, chỉ cần chữ ký đúng và chưa hết hạn `exp`, backend chấp nhận JWT ngay mà không biết người dùng đã bấm Logout hay chưa.

## 4. Tìm ra giải pháp

Mô hình chuẩn công nghiệp là tách vòng đời thành **hai loại token bổ trợ nhau**:

- **Access Token (JWT)**: thời gian sống **ngắn** (5–15 phút), chỉ chứa dữ liệu tối thiểu (`sub`, `scope`/`roles`, `iss`, `iat`, `exp`). Dù có bị lộ, cửa sổ rủi ro rất hẹp.
- **Refresh Token**: chuỗi ngẫu nhiên mật mã (opaque token) lưu dạng **hash** trong database (hoặc Redis), sống dài hơn (ví dụ 7–14 ngày), gửi qua cookie **`HttpOnly` + `Secure` + `SameSite`**, và **xoay vòng (rotate)** mỗi khi đổi Access Token mới — cho phép **thu hồi ngay lập tức** khi logout hoặc phát hiện bất thường.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng JWT giống **thẻ ra vào sự kiện có đóng dấu nổi** (chữ ký số). Nhân viên soát vé chỉ cần sờ dấu nổi và nhìn ngày giờ hết hạn (`exp`) là cho qua ngay, không cần gọi điện về tổng đài kiểm tra danh sách. Nhược điểm: nếu mất thẻ, người nhặt được vẫn vào cửa được cho tới lúc thẻ hết hạn. Do đó, người ta chỉ cấp **thẻ ngắn hạn 15 phút** (Access Token); muốn nhận thẻ 15 phút mới, bạn phải ra quầy chính xuất trình **sổ lưu trú gốc** (Refresh Token) để đối chiếu với danh sách hủy thẻ.

*Giới hạn của phép ví von*: Khi thực hiện xác thực JWT với bất đối xứng (RS256/ES256), server ký bằng khóa bí mật (`private key`) và các dịch vụ khác kiểm chứng bằng khóa công khai (`public key` / JWKS) — điều này **không** tự động giải quyết vấn đề thu hồi trước hạn của Access Token.

**Before**: Một JWT sống 30 ngày, chứa dữ liệu nhạy cảm.

**After** (cấu trúc cặp claims tối thiểu và kiểm tra chặt issuer/expiration):

```java
public record AccessTokenClaims(
        String subject,
        String issuer,
        Instant issuedAt,
        Instant expiresAt,
        List<String> authorities
) {
}
```

Khi cấu hình trên Spring Security 7 với `spring-boot-starter-oauth2-resource-server`, thay vì tự viết Filter parse chuỗi JWT thủ công dễ sót kiểm tra thuật toán (`alg: none`), hãy sử dụng trực tiếp bộ giải mã `JwtDecoder` chuẩn mực (kiểm tra chữ ký, `iss`, `exp` và `nbf`).

## 6. Chướng ngại tiếp theo

Tự xây kho người dùng, xoay vòng Refresh Token, đặt lại mật khẩu và xác thực 2 bước (MFA) cho mỗi dự án nhỏ rất tốn công và dễ phát sinh lỗ hổng. Làm sao tích hợp chuẩn công nghiệp **OAuth 2.0 / OIDC kèm PKCE và MFA gốc của Spring Security 7**?

## 7. Tiến hóa giải pháp

Hãy lưu ý một sự thật thực tế: **không phải ứng dụng nào cũng bắt buộc dùng JWT**. Nếu bạn chỉ có một ứng dụng web duy nhất (monolith) cùng React frontend đặt sau cùng domain/BFF, Session Cookie (lưu trên Redis nếu chạy nhiều instance) lại đơn giản, an toàn trước XSS và thu hồi phiên **tức thì** hơn nhiều so với JWT lưu ở `localStorage`.

## 8. Bức tranh toàn cảnh

JWT giải quyết xuất sắc bài toán xác thực phi trạng thái giữa nhiều dịch vụ, miễn bạn tôn trọng đúng ranh giới của nó: payload tối thiểu không bí mật, Access Token ngắn hạn và Refresh Token có thể xoay vòng/thu hồi. Bài học tiếp theo đưa chúng ta tới bước nhảy lớn của **Spring Security 7: OAuth2/OIDC với PKCE mặc định và MFA tích hợp sẵn**.',
    'Payload của JWT chỉ được encode Base64URL, không phải mã hóa bí mật — không đặt dữ liệu nhạy cảm.|Dùng Access Token ngắn hạn (5-15 phút) kết hợp Refresh Token lưu hash để có thể thu hồi khi logout.|Refresh Token nên truyền qua HttpOnly Secure SameSite cookie và xoay vòng (rotation) mỗi lần cấp mới.|Với hệ thống monolith cùng domain, Session Cookie (+ Redis) đôi khi đơn giản và an toàn hơn JWT.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'),
    'oauth2-oidc-pkce-va-mfa-security-7',
    4,
    'OAuth2 / OIDC, PKCE mặc định và MFA gốc trong Spring Security 7',
    'Hiểu vì sao Password Grant bị loại bỏ, tại sao PKCE được bật mặc định và cách biểu diễn xác thực đa yếu tố với FactorGrantedAuthority.',
    60,
    'Nắm vững luồng Authorization Code + PKCE và những tính năng bảo mật thế hệ mới của Spring Security 7 (gộp Authorization Server, MFA gốc).',
    'Chỉ dựa vào một lớp mật khẩu dễ sụp đổ khi lộ credential; dùng luồng OAuth2 Password Grant cũ khiến mật khẩu gốc đi qua quá nhiều ứng dụng trung gian.',
    '## 1. Mục tiêu

Chúng ta muốn cho phép học viên đăng nhập bằng nhà cung cấp định danh chuẩn (như Keycloak, Google hoặc chính Authorization Server nội bộ) mà **ứng dụng frontend không bao giờ chạm tay vào mật khẩu gốc** — đồng thời yêu cầu thêm bước xác thực thứ hai (OTP/Passkey) đối với các thao tác nhạy cảm như đổi email hay truy cập trang quản trị.

## 2. Chướng ngại đầu tiên

Trong nhiều giáo trình cũ trước năm 2024, người học được hướng dẫn dùng **OAuth2 Password Grant** (gửi thẳng username/password của người dùng từ SPA tới token endpoint) và tự viết hàng loạt `Filter` / bảng cờ session thủ công để kiểm tra xem người dùng đã nhập mã OTP hay chưa.

Cách làm này vừa rủi ro (mật khẩu đi qua client thứ ba), vừa dễ tạo ra các kẽ hở bỏ qua bước kiểm tra OTP khi lập trình viên quên gắn cờ ở một endpoint mới.

## 3. Tại sao điều đó xảy ra?

Tiêu chuẩn **OAuth 2.1** đã loại bỏ hoàn toàn Password Grant và Implicit Grant vì không an toàn trên client công khai (trình duyệt SPA, app di động) do kẻ xấu có thể chặn mã xác thực (`authorization code`) trên đường chuyển hướng.

Với MFA (Multi-Factor Authentication), trước đây Spring Security không có khái niệm hạng nhất để phân biệt *"đã xác thực bằng 1 yếu tố (mật khẩu)"* với *"đã xác thực đủ 2 yếu tố (mật khẩu + OTP/WebAuthn)"* ngay trong đối tượng `Authentication`.

## 4. Tìm ra giải pháp

**Spring Security 7** mang tới ba nâng cấp nền tảng quan trọng:

1. **Gộp trực tiếp Spring Authorization Server**, loại bỏ Password Grant và **mặc định bật PKCE** (Proof Key for Code Exchange) cho luồng Authorization Code.
2. **Hỗ trợ MFA gốc (built-in MFA)** bằng **`FactorGrantedAuthority`** và các yêu cầu quyền đa yếu tố: hệ thống theo dõi rõ từng yếu tố xác thực mà người dùng đã vượt qua (ví dụ `PASSWORD` và `OTT` / `WEBAUTHN`).
3. Chỉ cho phép truy cập trang nhạy cảm khi `Authentication` chứa **đủ** các yếu tố được yêu cầu.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem **PKCE như một chiếc mật khẩu dùng một lần cho giao dịch chuyển hướng**. Trước khi gửi người dùng sang trang đăng nhập, ứng dụng SPA tự nghĩ ra một chuỗi bí mật (`code_verifier`), băm nó thành `code_challenge` rồi gửi bản băm đi. Khi nhận lại `authorization_code`, kẻ gian dù đánh cắp được mã code trên URL cũng **không có `code_verifier` gốc** để đổi lấy token!

Còn **MFA gốc trong Spring Security 7** giống như **con dấu trên hộ chiếu**: qua cổng mật khẩu được đóng dấu 1 (*FACTOR_PASSWORD*); qua thêm bước OTP/Passkey được đóng dấu 2 (*FACTOR_OTT*). Khu vực quản trị quy định rõ: *"Thiếu một trong hai dấu thì mời quay lại đóng thêm dấu còn thiếu"*.

*Giới hạn của phép ví von*: Dù có cả hai yếu tố, nếu thiết bị nhận OTP của người dùng bị nhiễm mã độc hoặc bị tấn công đánh lừa trực tuyến (phishing thời gian thực), mã OTP 6 số vẫn có thể bị đánh cắp — đó là lý do xu hướng chuẩn 2026 ưu tiên thêm **Passkey / WebAuthn** (chống phishing theo tên miền).

**Before** (tự gắn cờ session `boolean otpVerified` dễ quên kiểm tra).

**After** (mô hình yêu cầu đa yếu tố chuẩn Spring Security 7):

```java
@Configuration
@EnableMultiFactorAuthentication(authorities = {
        FactorGrantedAuthority.PASSWORD_AUTHORITY,
        FactorGrantedAuthority.OTT_AUTHORITY
})
public class MfaSecurityConfig {

    @Bean
    public SecurityFilterChain mfaFilterChain(HttpSecurity http) throws Exception {
        return http
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/api/v1/courses/**").permitAll()
                        .requestMatchers("/api/v1/admin/**").authenticated()
                        .anyRequest().authenticated())
                .build();
    }
}
```

Với cấu hình khai báo rõ yếu tố trên, Spring Security 7 tự điều phối luồng: người dùng mới xong bước mật khẩu chỉ mang `FACTOR_PASSWORD` và được chuyển tiếp hoàn tất bước OTP (`FACTOR_OTT`) trước khi thực sự chạm tới các API được bảo vệ.

## 6. Chướng ngại tiếp theo

Tới đây cơ chế xác thực của chúng ta đã đạt chuẩn 2026. Nhưng ngay khi nối **React SPA** (`http://localhost:5173`) vào **Spring Boot API** (`http://localhost:8080`), trình duyệt lập tức chặn đứng request và báo lỗi **CORS** — và nếu bạn dùng Cookie để giữ phiên/Refresh Token, một mối nguy mới mang tên **CSRF** lập tức xuất hiện!

## 7. Tiến hóa giải pháp

Trong dự án thực tế, khi áp dụng MFA không nhất thiết phải bắt người dùng nhập OTP cho mọi tác vụ đọc khóa học thông thường (gây trải nghiệm kém). Hãy dùng **step-up authentication**: đăng nhập cơ bản chỉ yêu cầu mật khẩu; riêng các thao tác giá trị cao (đổi mật khẩu, xuất hóa đơn, xóa khóa học) mới đòi hỏi thêm yếu tố thứ hai.

## 8. Bức tranh toàn cảnh

Bằng việc bỏ Password Grant, bật PKCE mặc định và dùng `FactorGrantedAuthority` của Spring Security 7, bạn đã tiến một bước dài từ "xác thực cơ bản" sang chuẩn bảo mật doanh nghiệp hiện đại. Bài cuối của Mô-đun 4 sẽ gỡ rối dứt điểm cặp bài trùng hay bị hiểu sai nhất trên trình duyệt: **CORS và `csrf.spa()`**.',
    'Spring Security 7 gộp Authorization Server, bỏ Password Grant và mặc định bật PKCE.|Tích hợp MFA gốc bằng FactorGrantedAuthority thay vì tự chế cờ boolean trong session.|PKCE ngăn kẻ tấn công đánh cắp authorization code ở bước chuyển hướng.|Ưu tiên Passkey/WebAuthn và mô hình step-up authentication cho thao tác nhạy cảm.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-4-bao-mat-voi-spring-security-7'),
    'cors-va-spa-csrf-protection',
    5,
    'CORS và bảo vệ CSRF cho React SPA với csrf.spa() trong Spring Security 7',
    'Hiểu đúng sự khác nhau giữa CORS và CSRF, sửa lỗi preflight OPTIONS và dùng cấu hình csrf.spa() chuẩn Spring Security 7.',
    55,
    'Phân biệt chính xác CORS (nới lỏng) và CSRF (bảo vệ cookie) để cấu hình đúng cho ứng dụng React + Spring Boot.',
    'Nhiều lập trình viên bị lỗi CORS/403 khi gọi từ React liền tắt luôn csrf() và mở allowedOrigins("*") kèm credentials, tạo lỗ hổng bảo mật nghiêm trọng.',
    '## 1. Mục tiêu

Chúng ta muốn React SPA (`http://localhost:5173` ở dev, domain riêng ở production) gọi được các API có xác thực của Spring Boot (`http://localhost:8080`) một cách trơn tru — đồng thời ngăn chặn các trang web độc hại khác lén gửi lệnh thay đổi dữ liệu thay mặt người dùng đã đăng nhập.

## 2. Chướng ngại đầu tiên

Vừa mở trình duyệt kết nối Frontend vào Backend, console báo đỏ lỗi **CORS policy**. Khi thử thêm `csrf()`, mọi request `POST`/`PUT` từ React lại trả về **`403 Forbidden`**. Phản xạ phổ biến (nhưng sai lầm) là chép đại hai dòng sau:

```java
config.setAllowedOrigins(List.of("*"));
config.setAllowCredentials(true);
http.csrf(AbstractHttpConfigurer::disable);
```

Cấu hình này vừa bị trình duyệt từ chối (`*` không được đi chung với `allowCredentials(true)`), vừa mở toang cửa cho tấn công **CSRF** nếu ứng dụng dùng Cookie cho phiên đăng nhập hoặc Refresh Token.

## 3. Tại sao điều đó xảy ra?

CORS và CSRF thường bị đánh đồng nhưng thực chất **hoàn toàn ngược hướng nhau**:

- **CORS (Cross-Origin Resource Sharing)** là cơ chế trình duyệt **bảo vệ người dùng** bằng cách mặc định chặn trang web nguồn A đọc phản hồi từ server nguồn B (khác scheme, domain hoặc port). Muốn cho phép React gọi API, backend phải **chủ động liệt kê rõ origin hợp lệ** và trả lời yêu cầu thăm dò **preflight `OPTIONS`**.
- **CSRF (Cross-Site Request Forgery)** xảy ra khi một trang web xấu âm thầm gửi form/request tới API của bạn. Vì trình duyệt **tự động đính kèm Cookie** (kể cả khi request xuất phát từ trang web xấu!), server tưởng đó là người dùng thật bấm nút!

## 4. Tìm ra giải pháp

Hai cấu hình đúng chuẩn **Spring Security 7** khi làm việc với React/SPA:

1. **CORS**: khai báo `CorsConfigurationSource` chỉ cho phép danh sách origin tường minh (đọc từ biến môi trường), bật `.cors(Customizer.withDefaults())` ngay trong `SecurityFilterChain` để preflight `OPTIONS` không bị chặn 401 trước khi vào MVC.
2. **CSRF cho SPA**: Spring Security 7 cung cấp sẵn **`csrf.spa()`** (thay cho hàng chục dòng tự viết `CsrfTokenRequestAttributeHandler` và `CookieCsrfTokenRepository` phức tạp như thời Boot 3.x) khi bạn sử dụng Cookie để xác thực hoặc lưu Refresh Token.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng **CORS là danh sách khách mời được phép nghe điện thoại qua loa ngoài** (Frontend ở domain khác được phép đọc JSON trả về). Còn **CSRF token là mật khẩu phụ viết trên tờ giấy riêng** mà trang web giả mạo không thể đọc được — dù trình duyệt có tự động mang thẻ thành viên (Cookie) đi kèm, thiếu mật khẩu phụ `X-XSRF-TOKEN` trong header thì request `POST`/`PUT` vẫn bị từ chối ngay!

*Giới hạn của phép ví von*: Nếu API của bạn **100% không dùng Cookie** (chỉ gửi JWT qua header `Authorization: Bearer ...` do JavaScript chủ động đính kèm), trình duyệt sẽ không tự gửi token theo request cross-site nên rủi ro CSRF truyền thống không áp dụng. Nhưng chỉ cần bạn dùng **Cookie `HttpOnly` cho Session hoặc Refresh Token**, bảo vệ CSRF là bắt buộc!

**Before**: Mở rộng `*` sai quy tắc và tắt CSRF bất kể có dùng Cookie hay không như ở Mục 2.

**After** (CORS tường minh + `csrf.spa()` gọn sạch trên Spring Security 7):

```java
@Bean
public SecurityFilterChain spaSecurityChain(HttpSecurity http) throws Exception {
    return http
            .cors(Customizer.withDefaults())
            .csrf(csrf -> csrf.spa())
            .authorizeHttpRequests(auth -> auth
                    .requestMatchers(HttpMethod.GET, "/api/v1/courses/**").permitAll()
                    .anyRequest().authenticated())
            .build();
}
```

Đằng sau một dòng `csrf.spa()`, Spring Security 7 thiết lập repository cookie `XSRF-TOKEN` (`HttpOnly=false` để React đọc được giá trị và gắn vào header `X-XSRF-TOKEN`), đồng thời bảo vệ token trước tấn công BREACH bằng cơ chế xử lý request phù hợp cho SPA.

## 6. Chướng ngại tiếp theo

Tới đây bạn đã có một hệ thống LMS đủ 4 tầng: lõi Spring Boot 4.2, REST API hiện đại, PostgreSQL/JPA tối ưu và lớp bảo mật Spring Security 7. Nhưng làm sao bạn **tự tin sửa code hoặc nâng cấp bản vá Spring Boot 4.2.2, 4.2.3 hàng tháng** mà không sợ âm thầm làm hỏng một quy tắc bảo mật hay câu truy vấn JPA nào?

## 7. Tiến hóa giải pháp

Trong môi trường production, hãy đặt Frontend SPA và Backend API cùng gốc tên miền qua Reverse Proxy / API Gateway (ví dụ `lms.example.com` và `lms.example.com/api/...`). Khi cả hai cùng origin, bạn vừa loại bỏ chi phí request preflight `OPTIONS` của CORS, vừa khai thác tối đa khả năng phòng thủ tự nhiên của thuộc tính Cookie `SameSite=Lax`/`Strict`.

## 8. Bức tranh toàn cảnh

Khép lại **Mô-đun 4**, toàn bộ lớp phòng thủ đã hoàn chỉnh: `SecurityFilterChain` dùng Lambda DSL chuẩn Security 7, mật khẩu băm có muối qua `DelegatingPasswordEncoder`, JWT ngắn hạn kèm Refresh Token xoay vòng, OAuth2/PKCE + MFA gốc (`FactorGrantedAuthority`), và cặp CORS + `csrf.spa()` đúng bản chất. Giờ hãy xây dựng **lưới an toàn kiểm thử tự động ở Mô-đun 5: JUnit 6 & Testcontainers 2.0**.',
    'CORS do trình duyệt áp đặt để kiểm soát đọc dữ liệu cross-origin; phải cấu hình trong SecurityFilterChain để preflight OPTIONS đi qua.|CSRF xảy ra do trình duyệt tự đính kèm Cookie — bắt buộc bảo vệ khi dùng Session hoặc Refresh Token cookie.|Spring Security 7 hỗ trợ sẵn csrf.spa() gọn gàng cho ứng dụng React/Angular/Vue.|Không dùng allowedOrigins("*") chung với allowCredentials(true); luôn đọc origin từ biến môi trường.',
    TRUE
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer) VALUES
(
    (SELECT id FROM lessons WHERE slug = 'kien-truc-security-filter-chain'),
    1,
    'DEBUGGING',
    'Khi nâng cấp mã bảo mật cũ lên Spring Security 7, trình biên dịch báo lỗi không tìm thấy and(), authorizeRequests() và AntPathRequestMatcher. Nguyên nhân và cách chuyển đổi là gì?',
    'Nhớ lại định hướng cấu hình mới của Spring Security 7.',
    'Spring Security 7 đã loại bỏ hoàn toàn các API deprecated từ thời trước 2025 (and(), authorizeRequests(), AntPathRequestMatcher). Phải chuyển sang Lambda DSL với authorizeHttpRequests(...) và PathPatternRequestMatcher (requestMatchers).'
),
(
    (SELECT id FROM lessons WHERE slug = 'kien-truc-security-filter-chain'),
    2,
    'PREDICTION',
    'Nếu bạn thêm một API mới @DeleteMapping("/api/v1/courses/{id}") nhưng quên thêm rule cho nó trong SecurityFilterChain kết thúc bằng .anyRequest().authenticated(), người chưa đăng nhập có xóa được khóa học không?',
    'Nhớ lại nguyên tắc deny-by-default.',
    'Không! Quy tắc cuối cùng .anyRequest().authenticated() sẽ chặn mọi endpoint chưa được liệt kê công khai, trả về 401/403 trước khi request chạm tới Controller.'
),
(
    (SELECT id FROM lessons WHERE slug = 'xac-thuc-mat-khau-va-rbac'),
    1,
    'REFLECTION',
    'Vì sao SHA-256 (dù là hàm băm mật mã an toàn cho kiểm tra tệp tin) lại không phù hợp để băm mật khẩu người dùng?',
    'So sánh tốc độ tính toán mong muốn khi kiểm tra checksum file 1GB so với khi băm mật khẩu.',
    'SHA-256 quá nhanh nên kẻ tấn công có thể dò hàng tỷ mật khẩu mỗi giây bằng GPU, và nếu không có salt riêng thì hai mật khẩu giống nhau cho cùng kết quả hash. Phải dùng hàm chậm có chủ đích kèm salt như BCrypt hoặc Argon2.'
),
(
    (SELECT id FROM lessons WHERE slug = 'xac-thuc-mat-khau-va-rbac'),
    2,
    'PREDICTION',
    'Vì sao tiền tố {bcrypt} hoặc {argon2} trong chuỗi băm của DelegatingPasswordEncoder lại hữu ích khi muốn nâng cấp bảo mật về sau?',
    'Hãy tưởng tượng hệ thống đang có 100.000 người dùng cũ băm bằng BCrypt và bạn muốn chuyển sang Argon2.',
    'Tiền tố giúp Spring Security nhận diện thuật toán nào đã băm mật khẩu của từng người dùng: người dùng cũ vẫn đăng nhập bình thường, sau đó hệ thống tự băm lại bằng thuật toán mới mà không cần ép tất cả reset mật khẩu.'
),
(
    (SELECT id FROM lessons WHERE slug = 'jwt-stateless-va-refresh-token'),
    1,
    'DEBUGGING',
    'Một lập trình viên cất số CMND và email cá nhân vào payload của JWT vì nghĩ "đã ký bằng secret key rồi nên không ai đọc được". Giả định này sai ở đâu?',
    'Phân biệt giữa ký số (JWS — Base64URL) và mã hóa nội dung (JWE).',
    'JWT chuẩn (JWS) chỉ encode Base64URL phần payload để truyền an toàn trên HTTP — bất kỳ ai cũng giải mã đọc được trong 1 giây. Chữ ký số chỉ giúp phát hiện nếu nội dung bị sửa đổi, chứ không giấu nội dung.'
),
(
    (SELECT id FROM lessons WHERE slug = 'jwt-stateless-va-refresh-token'),
    2,
    'REFLECTION',
    'Vì sao mô hình Access Token ngắn hạn (15 phút) + Refresh Token xoay vòng giải quyết được nhược điểm của JWT thuần 30 ngày?',
    'Xem điều gì xảy ra ngay khi người dùng bấm Logout hoặc bị khóa tài khoản.',
    'Khi đăng xuất hoặc khóa tài khoản, server xóa/thu hồi Refresh Token trong DB/Redis ngay lập tức nên không thể xin cấp Access Token mới. Thời gian rủi ro tối đa chỉ còn phần ngắn còn lại của Access Token (tối đa 15 phút).'
),
(
    (SELECT id FROM lessons WHERE slug = 'oauth2-oidc-pkce-va-mfa-security-7'),
    1,
    'REFLECTION',
    'Cơ chế PKCE (code_verifier và code_challenge) bảo vệ luồng Authorization Code của React SPA khỏi rủi ro nào?',
    'Giả sử kẻ tấn công nghe lén và lấy được authorization code ở bước chuyển hướng.',
    'Kẻ tấn công không thể dùng authorization code bị đánh cắp để đổi lấy access token vì chúng không sở hữu code_verifier gốc do chính SPA tạo ra lúc bắt đầu luồng đăng nhập.'
),
(
    (SELECT id FROM lessons WHERE slug = 'oauth2-oidc-pkce-va-mfa-security-7'),
    2,
    'PREDICTION',
    'Trong Spring Security 7 khi bật MFA yêu cầu cả PASSWORD_AUTHORITY và OTT_AUTHORITY, một người dùng chỉ vừa nhập đúng mật khẩu đã truy cập được API admin chưa?',
    'Nhớ lại mô hình dấu mộc đa yếu tố của FactorGrantedAuthority.',
    'Chưa! Lúc đó Authentication mới chỉ mang PASSWORD_AUTHORITY, thiếu OTT_AUTHORITY nên Spring Security 7 sẽ yêu cầu người dùng hoàn tất bước xác thực yếu tố thứ hai trước khi cho qua.'
),
(
    (SELECT id FROM lessons WHERE slug = 'cors-va-spa-csrf-protection'),
    1,
    'DEBUGGING',
    'Bạn đã cấu hình CORS ở WebMvcConfigurer rồi, nhưng request từ React vẫn bị chặn 401 ngay ở bước preflight OPTIONS trước khi nhận được header Access-Control-Allow-Origin. Cần sửa ở đâu?',
    'Nhớ lại thứ tự giữa SecurityFilterChain và DispatcherServlet/WebMvcConfigurer.',
    'Request preflight OPTIONS không đính kèm JWT nên bị SecurityFilterChain chặn trước khi kịp tới WebMvcConfigurer. Phải khai báo CorsConfigurationSource và bật .cors(Customizer.withDefaults()) ngay trong SecurityFilterChain.'
),
(
    (SELECT id FROM lessons WHERE slug = 'cors-va-spa-csrf-protection'),
    2,
    'REFLECTION',
    'Khi nào bạn bắt buộc phải bật bảo vệ CSRF (ví dụ csrf.spa() trên Spring Security 7), và khi nào API không chịu rủi ro CSRF truyền thống?',
    'Tự hỏi trình duyệt có TỰ ĐỘNG đính kèm thông tin xác thực vào request cross-site hay không.',
    'Bắt buộc bật CSRF khi sử dụng Cookie (Session Cookie hoặc Refresh Token Cookie) vì trình duyệt tự gửi kèm Cookie trên mọi request tới domain đó. Nếu API 100% chỉ nhận Bearer token trong Authorization header (không dùng cookie xác thực), rủi ro CSRF truyền thống không phát sinh.'
);
