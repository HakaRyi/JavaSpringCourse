UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Mở ngay hai file thật trong dự án:
- `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`
- `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/JwtAuthenticationFilter.java`

Mỗi khi trình duyệt gọi `GET /api/v1/lessons/ioc-di-va-application-context`, request **bị chặn ngay trước khi chạm tới `LessonController`** nếu thiếu hoặc sai JWT. Bài học này giúp bạn nắm trọn kiến trúc `SecurityFilterChain` và cú pháp Lambda DSL hiện đại (chuẩn Spring Security 6/7).

> **Ví dụ đời thường**: `SecurityFilterChain` giống như **dãy cổng kiểm tra an ninh tại sân bay** — khách đi lần lượt qua cổng quét CORS, cổng kiểm tra thẻ lên máy bay (`JwtAuthenticationFilter`), rồi cổng phân khu (`authorizeHttpRequests`) trước khi bước ra cửa khởi hành (`LessonController`). *Ranh giới ẩn dụ*: cổng an ninh đặt trước nhà ga, nên lỗi `401`/`403` xảy ra tại đây không đi tới `GlobalExceptionHandler` của Controller.

## 2. Chướng ngại đầu tiên
Trong các bài hướng dẫn cũ trên mạng, bạn sẽ gặp `WebSecurityConfigurerAdapter`, `.and()`, `authorizeRequests()` và `AntPathRequestMatcher`. Toàn bộ những API đó đã **bị loại bỏ trong Spring Security 7 (Spring Boot 4.2)**. Ngoài ra, nếu quên cấu hình `authenticationEntryPoint`, các API bị chặn sẽ trả HTML hoặc body rỗng làm Frontend không đọc được message JSON.

## 3. Tại sao điều đó xảy ra?
Spring Security được xây dựng như một chuỗi `Servlet Filter` chạy **trước `DispatcherServlet`**. Cú pháp Lambda DSL thay thế `.and()` để loại bỏ nhầm lẫn thụt lề cấu hình, còn chế độ REST API dùng JWT phải tắt `HttpSession` (`STATELESS`) để server không giữ trạng thái đăng nhập trong RAM.

## 4. Tìm ra giải pháp
Đây là cấu hình thật đang chạy trong `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`:

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
            .csrf(AbstractHttpConfigurer::disable)
            .cors(Customizer.withDefaults())
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                    .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                    .requestMatchers(
                            "/api/v1/health",
                            "/api/v1/auth/register",
                            "/api/v1/auth/login",
                            "/api/v1/auth/refresh",
                            "/api/v1/auth/logout",
                            "/swagger-ui/**",
                            "/v3/api-docs/**"
                    ).permitAll()
                    .requestMatchers(
                            HttpMethod.GET,
                            "/api/v1/courses",
                            "/api/v1/courses/*",
                            "/api/v1/courses/*/lessons"
                    ).permitAll()
                    .requestMatchers(
                            "/api/v1/auth/me",
                            "/api/v1/lessons/**",
                            "/api/v1/progress/**"
                    ).authenticated()
                    .anyRequest().authenticated()
            )
            .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

    return http.build();
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Thành phần | Cách cũ (blog lỗi thời) | `SecurityConfig.java` của dự án (chuẩn Security 7) |
| --- | --- | --- |
| Cấu hình base | Kế thừa `WebSecurityConfigurerAdapter` | Khai báo `@Bean SecurityFilterChain` |
| Phân nhánh rule | `.and().authorizeRequests()` | Lambda DSL `.authorizeHttpRequests(auth -> ...)` |
| Phiên làm việc | Mặc định tạo `JSESSIONID` | `SessionCreationPolicy.STATELESS` |
| Lỗi `401`/`403` | HTML mặc định | Custom EntryPoint trả JSON `ApiResponse.error` |

Hãy chú ý quy tắc vàng: **đặt rule cụ thể trước, `.anyRequest().authenticated()` ở cuối** — và luôn mở `HttpMethod.OPTIONS, "/**"` để preflight CORS từ `http://localhost:5173` không bị chặn nhầm thành `401`.

## 6. Chướng ngại tiếp theo
Nếu một request gửi `Authorization: Bearer token-da-het-han` tới endpoint công khai `GET /api/v1/courses` thì chuyện gì xảy ra?

## 7. Tiến hóa giải pháp
Hãy xem `JwtAuthenticationFilter.java` của dự án: khi `jwtService.parseAccessToken(token)` trả về `null`, filter gọi `SecurityContextHolder.clearContext()` và vẫn gọi `filterChain.doFilter(...)`. Nhờ vậy:
- Với endpoint **công khai** (`/api/v1/courses`), khách vẫn xem được 6 mô-đun (`user == null`).
- Với endpoint **bắt buộc auth** (`/api/v1/lessons/{slug}`), Spring Security thấy SecurityContext rỗng và tự trả đúng **`401 Unauthorized`**!

## 8. Bức tranh toàn cảnh
Toàn bộ hàng rào bảo mật của `SpringLeaf Cartoon Academy` gói gọn sáng rõ trong `SecurityConfig.java` và `JwtAuthenticationFilter.java`. Bài tiếp theo đi vào cách dự án mã hóa mật khẩu và gán quyền RBAC.'
WHERE slug = 'kien-truc-security-filter-chain';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `auth/model/UserRole.java`, `auth/service/AuthService.java` và `auth/security/SecurityConfig.java` trong `SpringCourseBE`. Khi bạn đăng ký tài khoản ở `/auth`, mật khẩu không bao giờ được lưu dạng chữ thường trong bảng `users` — nó được băm một chiều bằng **BCrypt** và gắn role `LEARNER` mặc định.

> **Ví dụ đời thường**: Băm mật khẩu bằng BCrypt giống như **nghiền hạt cà phê thành bột rồi đóng dấu vân tay muối riêng (salt)** — không thể ghép ngược từ bột về hạt ban đầu, và hai người cùng đặt mật khẩu `"123456"` vẫn có hai chuỗi hash khác hẳn nhau trong PostgreSQL. *Ranh giới ẩn dụ*: kiểm tra mật khẩu thật chạy hàm `BCrypt` có độ trễ tính toán cố ý để làm chậm tấn công brute-force.

## 2. Chướng ngại đầu tiên
Nếu lưu mật khẩu plain-text hoặc dùng hash nhanh như `MD5` / `SHA-256` không salt, chỉ cần bảng `users` bị lộ một lần, kẻ xấu tra bảng cầu vồng (rainbow table) là đọc sạch mật khẩu của toàn bộ học viên trong vài giây.

## 3. Tại sao điều đó xảy ra?
`MD5` và `SHA-256` được thiết kế để **chạy cực nhanh** (tốt cho checksum file hoặc băm Refresh Token ngẫu nhiên 64 bytes — như `JwtService.hashRefreshToken`). Nhưng với mật khẩu người dùng vốn ngắn và dễ đoán, tốc độ nhanh lại giúp GPU thử hàng tỷ mật khẩu mỗi giây!

## 4. Tìm ra giải pháp
`SpringCourseBE` khai báo bean `BCryptPasswordEncoder` trong `SecurityConfig.java`:

```java
@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

Dùng để băm khi đăng ký và so khớp khi đăng nhập tại `AuthService.java`:

```java
User user = new User(
        email,
        fullName,
        passwordEncoder.encode(request.password()),
        learningGoal,
        UserRole.LEARNER
);
```

```java
if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
    throw new UnauthorizedException("Email hoặc mật khẩu không chính xác");
}
```

Và gắn quyền RBAC tại `JwtAuthenticationFilter.java`:

```java
UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(
        principal,
        null,
        List.of(new SimpleGrantedAuthority("ROLE_" + principal.role().name()))
);
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Thuật toán | Dùng ở đâu trong `SpringCourseBE` | Vì sao phù hợp? |
| --- | --- | --- |
| **BCrypt** (`BCryptPasswordEncoder`) | `users.password_hash` | Chậm có chủ ý + salt ngẫu nhiên từng user |
| **SHA-256** (`MessageDigest`) | `refresh_tokens.token_hash` | Refresh token là 64 byte ngẫu nhiên (512 bit entropy), cần tra cứu nhanh |
| **HS256** (`jjwt`) | Chữ ký `accessToken` | Xác thực toàn vẹn JWT nhanh tại mỗi request |

Lưu ý: Khi báo lỗi đăng nhập, `AuthService.login()` luôn dùng chung câu **"Email hoặc mật khẩu không chính xác"** cho cả trường hợp sai email lẫn sai mật khẩu để chống dò tài khoản (user enumeration).

## 6. Chướng ngại tiếp theo
Sau này khi bạn thêm trang Admin để tạo/sửa khóa học (`POST /api/v1/admin/courses`), làm sao chặn người có role `LEARNER` gọi vào?

## 7. Tiến hóa giải pháp
Vì `JwtAuthenticationFilter` đã gắn `ROLE_LEARNER` hoặc `ROLE_ADMIN`, bạn chỉ cần bật `@EnableMethodSecurity` hoặc thêm rule trong `SecurityConfig.java`:

```java
.requestMatchers("/api/v1/admin/**").hasRole("ADMIN")
```

Spring Security tự động thêm tiền tố `ROLE_` khi so khớp `hasRole("ADMIN")` với `SimpleGrantedAuthority("ROLE_ADMIN")`. Nhớ nguyên tắc **Least Privilege**: mọi tài khoản tự đăng ký luôn nhận `UserRole.LEARNER`.

## 8. Bức tranh toàn cảnh
Biết phân biệt đúng nơi dùng BCrypt (mật khẩu người), SHA-256 (token máy sinh) và RBAC (`ROLE_LEARNER`/`ROLE_ADMIN`) là nền tảng để đi vào trái tim của hệ thống xác thực dự án ở bài tiếp theo: **Access Token 15 phút + Refresh Token 7 ngày HttpOnly Cookie**.'
WHERE slug = 'xac-thuc-mat-khau-va-rbac';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Đây là **bài học sát thực tế nhất** của cả dự án — mở ngay 4 file đang chạy thật trong repo của bạn:
- Backend: `auth/service/JwtService.java`, `auth/service/AuthService.java`, `auth/controller/AuthController.java`
- Frontend: `SpringCourseFE/src/lib/api.ts`

Bạn sẽ đi trọn vòng đời **Access Token 15 phút** (in-memory) + **Refresh Token 7 ngày** (`HttpOnly Cookie` + SHA-256 hash + rotation) + **Axios 401 single-flight auto-refresh**.

> **Ví dụ đời thường**: Access Token giống như **vé vào cửa công viên có hạn 15 phút** (đưa là qua ngay, không cần gọi về trung tâm kiểm tra), còn Refresh Token giống như **cuống vé gốc cất trong ví khóa kín (`HttpOnly Cookie`)** dùng để đổi vé mới trong 7 ngày — mỗi lần đổi vé mới, cuống vé cũ bị xé bỏ ngay (rotation). *Ranh giới ẩn dụ*: ví khóa không ngăn được mã độc máy tính khác, còn `HttpOnly` ngăn hoàn toàn JavaScript (XSS) đọc trộm Refresh Token.

## 2. Chướng ngại đầu tiên
Nếu cho JWT Access Token sống 30 ngày và lưu trong `localStorage`:
1. Mọi đoạn script XSS lọt vào trang đều đọc được token và mạo danh user 30 ngày.
2. Khi user bấm “Đăng xuất” hoặc đổi mật khẩu, server stateless **không có cách nào thu hồi** JWT đã phát ra!

## 3. Tại sao điều đó xảy ra?
JWT là token tự chứa (self-contained) — ai cầm chữ ký hợp lệ trong hạn `exp` đều được tin tưởng. Muốn **vừa nhanh (stateless cho mọi API thường ngày), vừa an toàn (thu hồi được tức thì)**, kiến trúc chuẩn tách làm 2 loại token với thời hạn và nơi lưu trữ khác nhau.

## 4. Tìm ra giải pháp
**Bước 1 — Ký Access Token (15 phút) và băm Refresh Token trong `JwtService.java`:**
```java
public String generateAccessToken(User user) {
    Instant now = Instant.now();
    Instant expiresAt = now.plusMillis(properties.accessTokenExpirationMs());

    return Jwts.builder()
            .subject(String.valueOf(user.getId()))
            .claim("email", user.getEmail())
            .claim("name", user.getFullName())
            .claim("role", user.getRole().name())
            .issuedAt(Date.from(now))
            .expiration(Date.from(expiresAt))
            .signWith(signingKey, Jwts.SIG.HS256)
            .compact();
}
```

**Bước 2 — Đóng gói Refresh Token (7 ngày) vào `HttpOnly Cookie` tại `AuthController.java`:**
```java
private ResponseCookie buildRefreshCookie(String value, Duration maxAge) {
    return ResponseCookie.from(jwtProperties.refreshCookieName(), value)
            .httpOnly(true)
            .secure(jwtProperties.refreshCookieSecure())
            .sameSite("Lax")
            .path(REFRESH_COOKIE_PATH)
            .maxAge(maxAge)
            .build();
}
```

**Bước 3 — Tự động gọi `/auth/refresh` khi gặp `401` (Single-Flight Queue) tại `SpringCourseFE/src/lib/api.ts`:**
```typescript
if (
  status !== 401 ||
  !originalRequest ||
  originalRequest._retry ||
  shouldSkipRefresh(originalRequest.url)
) {
  return Promise.reject(error);
}

originalRequest._retry = true;
const refreshed = await requestTokenRefresh();

if (!refreshed?.accessToken) {
  return Promise.reject(error);
}

originalRequest.headers.Authorization = `Bearer ${refreshed.accessToken}`;
return apiClient(originalRequest);
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Thành phần | 1 JWT sống 30 ngày trong `localStorage` | Kiến trúc `SpringCourseBE` + `SpringCourseFE` |
| --- | --- | --- |
| Access Token | 30 ngày, dễ bị XSS đánh cắp | **15 phút**, giữ trong biến JS in-memory |
| Refresh Token | Không có | **7 ngày**, `HttpOnly; SameSite=Lax; Path=/api/v1/auth` |
| Khi gặp 401 đồng loạt | Đá người dùng ra trang login | `refreshPromise` gom 1 lần refresh, retry mọi request |
| Khi bị lộ Refresh Token cũ | Không phát hiện được | Reuse detection thu hồi toàn bộ phiên của user |

## 6. Chướng ngại tiếp theo
Khi người dùng mở 3 API cùng lúc lúc phút thứ 16 (khi `accessToken` vừa hết hạn), cả 3 API đều trả `401`. Nếu interceptor gọi `/auth/refresh` 3 lần song song, request 1 rotate token khiến request 2 và 3 cầm token cũ bị hiểu nhầm là **token reuse attack** và đá user đăng xuất!

## 7. Tiến hóa giải pháp
Đó chính là lý do `SpringCourseFE/src/lib/api.ts` lưu biến module `refreshPromise`: khi request đầu tiên đang gọi `/auth/refresh`, request thứ 2 và 3 **chờ chung đúng `refreshPromise` đó**, nhận cùng `accessToken` mới rồi retry! Và nhớ luôn dùng một `refreshClient` riêng không gắn interceptor để tránh vòng lặp vô tận 401.

## 8. Bức tranh toàn cảnh
Bạn vừa đi trọn luồng xác thực end-to-end thật sự đang chạy trong repo này (từ `AuthPage.tsx` có linh vật tương tác, qua Axios interceptor, tới `AuthController`, `AuthService`, `JwtService` và bảng `refresh_tokens` PostgreSQL). Bài tiếp theo mở rộng sang **OAuth2/OIDC, PKCE và MFA gốc trong Spring Security 7**.'
WHERE slug = 'jwt-stateless-va-refresh-token';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Trên mẫu Stitch trang `/auth` ban đầu từng có hai nút đăng nhập bằng **GitHub / Google**. Hiện tại `SpringCourseBE` mới dùng Email + Mật khẩu + JWT. Bài học này chỉ ra cách mở rộng chính `SecurityConfig.java` của dự án sang **OAuth2 / OIDC (với PKCE mặc định)** và **MFA gốc** của **Spring Security 7**.

> **Ví dụ đời thường**: Đăng nhập OAuth2/OIDC giống như **nhờ ban quản lý tòa nhà xác nhận danh tính qua thẻ căn cước do nhà nước (Google/GitHub) cấp**, thay vì tự giữ thêm một bản mật khẩu riêng của khách. *Ranh giới ẩn dụ*: nhà nước cấp căn cước không tự biết bạn là `LEARNER` hay `ADMIN` trong `SpringCourseBE`, nên hệ thống vẫn phải ánh xạ `email` sang bảng `users`.

## 2. Chướng ngại đầu tiên
Nếu bạn tự làm “Đăng nhập bằng Google” bằng cách nhận `email` từ React rồi cấp JWT thẳng trên Backend (`POST /api/v1/auth/google { email }`), kẻ xấu chỉ cần gửi email của bất kỳ ai là chiếm trọn tài khoản!

## 3. Tại sao điều đó xảy ra?
Client (trình duyệt) không đáng tin để tự xác nhận danh tính. Backend bắt buộc phải tự trao đổi mã ủy quyền (`authorization_code`) kèm mã bí mật `code_verifier` (PKCE) trực tiếp với server của Google/GitHub để xác minh chữ ký **ID Token**.

## 4. Tìm ra giải pháp
Khi nâng `SpringCourseBE` lên **Spring Security 7**, bạn gắn thêm `oauth2Login` ngay vào `SecurityConfig.java` của dự án (PKCE đã bật mặc định):

```java
http
        .oauth2Login(oauth2 -> oauth2
                .successHandler(oAuth2JwtSuccessHandler)
        );
```

Sau khi Google/GitHub xác minh thành công, `oAuth2JwtSuccessHandler` sẽ:
1. Tìm hoặc tạo `User` tương ứng trong `UserRepository` theo email đã xác thực.
2. Tái sử dụng đúng `AuthService` để cấp **Access Token 15 phút + Refresh Token 7 ngày HttpOnly Cookie** giống hệt luồng đăng nhập thường.

Và trên **Spring Security 7**, xác thực đa yếu tố (**MFA gốc**) dùng `FactorGrantedAuthority` giúp yêu cầu tài khoản `ADMIN` bắt buộc qua cả mật khẩu lẫn yếu tố thứ hai (TOTP/Passkey):

```java
@EnableMultiFactorAuthentication(authorities = {
        FactorGrantedAuthority.PASSWORD_AUTHORITY,
        FactorGrantedAuthority.OTT_AUTHORITY
})
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Email/Password hiện tại (`SpringCourseBE`) | Mở rộng OAuth2 PKCE + MFA Security 7 |
| --- | --- | --- |
| Tích hợp tài khoản | Lưu `password_hash` BCrypt trong `users` | Thêm liên kết `provider`/`provider_id` |
| Chống đánh cắp auth code | Không áp dụng | PKCE mặc định ngay trên Authorization Code Flow |
| Cấp phiên LMS | `AuthController` set JWT + cookie | Dùng chung 1 cơ chế `JwtService` & `refresh_tokens` |

## 6. Chướng ngại tiếp theo
Khi một học viên đã đăng ký bằng email/mật khẩu (`tuan@gmail.com`) rồi sau đó bấm “Đăng nhập bằng Google” cùng email, nếu không kiểm tra kỹ trạng thái `email_verified` thì có nguy cơ bị **Account Takeover** (liên kết nhầm tài khoản).

## 7. Tiến hóa giải pháp
Chỉ tự động gộp tài khoản (account linking) khi provider khẳng định `email_verified = true`, ngược lại yêu cầu người dùng đăng nhập bằng mật khẩu cũ xác nhận trước khi gắn thêm phương thức OAuth2.

## 8. Bức tranh toàn cảnh
Thiết kế `AuthService` và `JwtService` tách bạch trong `SpringCourseBE` giúp bạn sau này cắm thêm Google/GitHub OAuth2 mà không phải sửa bất kỳ API `/courses`, `/lessons`, `/progress` nào. Bài cuối Mô-đun 4 giải quyết bộ đôi nhạy cảm nhất khi ghép React + Spring: **CORS và CSRF cho SPA**.'
WHERE slug = 'oauth2-oidc-pkce-va-mfa-security-7';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Dự án của bạn chạy tách rời hai nguồn (origin) khác nhau:
- Frontend React (`SpringCourseFE`): `http://localhost:5173`
- Backend Spring (`SpringCourseBE`): `http://localhost:8080`

Thử hỏi: nếu chỉ bật `withCredentials: true` ở Axios (`src/lib/api.ts`) mà quên cấu hình `allowCredentials(true)` hoặc dùng `allowedOrigins("*")` ở Backend, chuyện gì sẽ xảy ra? Trình duyệt sẽ **chặn đứng mọi request đăng nhập và gửi cookie Refresh Token**!

> **Ví dụ đời thường**: CORS giống như **danh sách khách quen ở cổng chung cư** — bảo vệ (`SecurityConfig`) chỉ mở cửa và cho mang theo chìa khóa (`Cookie`) nếu đúng địa chỉ `http://localhost:5173`. CSRF giống như **kẻ xấu lén gửi tờ phiếu chuyển tiền qua tay trình duyệt của bạn** khi bạn vô tình mở một trang web lạ. *Ranh giới ẩn dụ*: trình duyệt tự động kiểm tra CORS, còn kẻ tấn công dùng `curl` không bị CORS chặn — CORS **không phải** thay thế cho xác thực JWT.

## 2. Chướng ngại đầu tiên
Trong `SpringCourseBE`, nếu bạn chỉ có `common/config/CorsConfig.java` (tầng Spring MVC) nhưng **quên gọi `.cors(Customizer.withDefaults())` trong `SecurityConfig.java`**, request preflight `OPTIONS /api/v1/auth/login` bị Spring Security chặn trả `401` trước khi kịp tới `CorsConfig`!

## 3. Tại sao điều đó xảy ra?
`SecurityFilterChain` chạy **trước** `DispatcherServlet`. Khi có header `Authorization` hoặc `withCredentials: true`, trình duyệt luôn gửi trước một request `OPTIONS` không mang token để hỏi quyền. Vì thế cấu hình CORS bắt buộc phải đăng ký bean `CorsConfigurationSource` để Spring Security xử lý preflight ngay từ tầng filter.

## 4. Tìm ra giải pháp
Xem cấu hình thật đang chạy tại `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`:

```java
@Bean
public CorsConfigurationSource corsConfigurationSource() {
    CorsConfiguration config = new CorsConfiguration();
    config.setAllowedOrigins(Arrays.stream(allowedOrigins).map(String::trim).toList());
    config.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
    config.setAllowedHeaders(List.of("*"));
    config.setAllowCredentials(true);
    config.setMaxAge(3600L);

    UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
    source.registerCorsConfiguration("/api/**", config);
    return source;
}
```

Và cặp đôi tương ứng ở `SpringCourseFE/src/lib/api.ts`:

```typescript
export const apiClient: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true,
  headers: {
    ''Content-Type'': ''application/json'',
  },
  timeout: 15000,
});
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Khía cạnh | Cấu hình sai phổ biến | Cấu hình chuẩn trong `SpringCourseBE` |
| --- | --- | --- |
| `allowedOrigins` + credentials | Dùng `"*"` → trình duyệt chặn | Chỉ định rõ `http://localhost:5173` từ `app.cors.allowed-origins` |
| Nơi khai báo CORS | Chỉ ở WebMVC (`CorsConfig`) | Bean `CorsConfigurationSource` gắn vào `SecurityFilterChain` |
| Bảo vệ Refresh Cookie | Không đặt `SameSite` / `Path` | `SameSite=Lax`, `HttpOnly=true`, `Path=/api/v1/auth` |

## 6. Chướng ngại tiếp theo
Vì dự án dùng `HttpOnly Cookie` cho `POST /api/v1/auth/refresh` và `POST /api/v1/auth/logout`, nếu một website khác kích hoạt form POST chéo origin lên production (cùng site cha), `SameSite=Lax` vẫn là lớp bảo vệ rất tốt — nhưng nếu muốn phòng thủ CSRF triệt để cho SPA dùng Cookie trên **Spring Security 7** thì làm sao?

## 7. Tiến hóa giải pháp
Spring Security 7 bổ sung DSL gọn gàng **`csrf.spa()`** chuyên cho ứng dụng React/Angular/Vue SPA: server phát cookie `XSRF-TOKEN` để JavaScript đọc và gửi lại qua header `X-XSRF-TOKEN` ở các request ghi dữ liệu, kèm handler xử lý BREACH an toàn. (Lưu ý các endpoint chỉ dùng `Authorization: Bearer <accessToken>` trong memory như `/api/v1/lessons/{slug}/progress` vốn không bị trình duyệt tự gửi kèm token nên đã miễn nhiễm CSRF.)

## 8. Bức tranh toàn cảnh
Kết thúc **Mô-đun 4**, toàn bộ lớp bảo mật của `SpringCourseBE` đã được giải mã từ code thật: `SecurityFilterChain`, BCrypt + RBAC, JWT 15p / Refresh 7 ngày HttpOnly Cookie + Rotation + Axios 401 Queue, OAuth2/MFA và CORS/CSRF. **Mô-đun 5** chuyển sang lưới an toàn **kiểm thử tự động** bằng chính 3 file test của dự án!'
WHERE slug = 'cors-va-spa-csrf-protection';
