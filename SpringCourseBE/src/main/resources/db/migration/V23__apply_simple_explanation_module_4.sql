UPDATE lessons
SET title = 'Kiến trúc SecurityFilterChain và Lambda DSL chuẩn Spring Security 7',
    summary = 'Nhìn xuyên qua cổng bảo vệ đứng trước mọi Controller của SpringCourseBE: vì sao /courses thì ai cũng xem được còn /lessons/{slug} phải có JWT hợp lệ mới cho qua.',
    teaching_goal = 'Tự đọc hiểu toàn bộ file SecurityConfig.java của dự án, nắm thứ tự khớp luật từ trên xuống dưới và hiểu vai trò của JwtAuthenticationFilter.',
    problem_statement = 'Nếu không có bộ lọc bảo mật chuẩn đứng trước Controller, bạn sẽ phải chép lặp đoạn kiểm tra đăng nhập ở từng API và rất dễ bỏ sót một đường dẫn nhạy cảm.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Chuỗi bộ lọc bảo mật (`SecurityFilterChain`)** là dãy các chốt kiểm tra đứng **ngay trước cửa** toàn bộ ứng dụng web của bạn. Mọi yêu cầu HTTP dù muốn vào `CourseController`, `LessonController` hay `ProgressController` đều bắt buộc phải đi lần lượt qua các chốt này trước.

Trong `SpringLeaf`, bạn để ý nhé: khách chưa đăng nhập vẫn xem thoải mái trang chủ và danh sách khóa học (`/api/v1/courses`). Nhưng vừa bấm vào đọc bài học (`/api/v1/lessons/ioc-di-va-application-context`), nếu chưa có mã đăng nhập (JWT) là bị chặn lại với mã `401` ngay! Toàn bộ quy tắc đó nằm gọn trong **đúng 1 file**: `auth/security/SecurityConfig.java`.

## 2. Rắc rối thực tế khi chưa có nó
Nếu không dùng `SecurityFilterChain`, bạn sẽ phải tự viết `if (chưa đăng nhập) return 401;` lặp lại trong mọi hàm của `LessonController`, `ProgressController`, `AuthController`. Chỉ cần một ngày thêm API mới mà lỡ quên 1 dòng `if`, dữ liệu riêng tư của người dùng sẽ bị mở toang ra ngoài!

Thêm vào đó, nếu bạn chép code trên các bài viết cũ (`extends WebSecurityConfigurerAdapter`, `.and()`, `authorizeRequests()`), dự án Spring Security mới nhất sẽ **không biên dịch nổi** vì chúng đã bị xóa bỏ.

## 3. Tại sao rắc rối này lại xảy ra?
Vì bảo mật là mối quan tâm dùng chung cho cả hệ thống — nó không nên trộn lẫn vào logic của từng Controller riêng lẻ. Thiết kế chuỗi bộ lọc (Filter Chain) đặt bảo mật ở vòng ngoài cùng giúp bạn **nhìn một chỗ thấy ngay đường dẫn nào mở công khai, đường dẫn nào khóa chặt**.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **dãy cổng kiểm soát an ninh ở sân bay**:
1. Cổng 1 (CORS): xem khách có đi từ đúng nhà ga hợp lệ (`http://localhost:5173`) không.
2. Cổng 2 (`JwtAuthenticationFilter`): soi thẻ lên máy bay (`Authorization: Bearer ...`) xem có thật và còn hạn không.
3. Cổng 3 (`authorizeHttpRequests`): khu sảnh chờ (`/api/v1/courses`) ai cũng vào được; nhưng cửa vào phòng học (`/api/v1/lessons/**`) phải có thẻ hợp lệ mới mở!

> **Giới hạn của phép ẩn dụ:** Cổng sân bay chỉ kiểm tra một lần lúc vào. Còn ở chế độ không lưu phiên (**Stateless** — dùng JWT), mỗi lần trình duyệt gửi một yêu cầu mới đều phải tự trình thẻ lại qua cả 3 cổng.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`**:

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

Hãy đọc kỹ 3 chi tiết đắt giá trong đoạn code này:
- **`SessionCreationPolicy.STATELESS`**: báo Spring đừng tạo phiên đăng nhập cũ trong RAM (`JSESSIONID`) nữa, vì ta xác thực bằng JWT.
- **`.addFilterBefore(jwtAuthenticationFilter, ...)`**: đặt chốt đọc thẻ JWT của ta vào **trước** bước kiểm tra tài khoản mặc định.
- **`.anyRequest().authenticated()`** ở cuối cùng: nguyên tắc an toàn “**đường dẫn nào quên liệt kê thì mặc định khóa hết**”.

## 6. Cách hoạt động từng bước
1. Yêu cầu đi vào `JwtAuthenticationFilter`.
2. Nếu không có header `Authorization: Bearer ...`, filter cứ để `SecurityContext` trống rồi cho đi tiếp.
3. Nếu có JWT hợp lệ, filter đặt thông tin `AuthenticatedUser` vào `SecurityContext`.
4. Nếu JWT **sai hoặc hết hạn**, filter **xóa sạch `SecurityContext`** rồi mới cho đi tiếp (cực hay: nhờ vậy khách cầm token cũ vẫn xem được `/api/v1/courses` công khai, nhưng vào `/api/v1/lessons/{slug}` sẽ bị trả đúng `401`!).
5. Chốt `authorizeHttpRequests` so luật **từ trên xuống dưới** và quyết định cho vào Controller hay trả JSON `401`/`403`.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Quên mở `HttpMethod.OPTIONS, "/**"`:** Trình duyệt gửi yêu cầu hỏi trước (CORS preflight) không kèm JWT; nếu bị `.anyRequest().authenticated()` chặn lại thì Frontend chẳng gọi được API nào cả.
- **Đặt `.anyRequest().authenticated()` lên trên đầu:** Spring xét từ trên xuống nên những dòng `permitAll()` ở dưới sẽ không bao giờ chạy tới.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **`SecurityFilterChain` là dãy cổng gác đứng trước mọi Controller; đặt luật công khai cụ thể lên trước, khóa mặc định ở cuối, và gắn `JwtAuthenticationFilter` để đọc JWT cho từng yêu cầu.**

Qua được cổng kiểm tra rồi, nhưng **khi người dùng gõ mật khẩu lúc đăng ký/đăng nhập, dự án giấu mật khẩu đó kiểu gì trong PostgreSQL và phân biệt quyền học viên vs quản trị viên ra sao?** Mời bạn sang **Bài 4.2: Mã hóa mật khẩu & phân quyền RBAC**!',
    key_takeaways = 'SecurityFilterChain là dãy cổng kiểm tra an ninh chạy TRƯỚC DispatcherServlet và Controller|Luật đặt cụ thể trước (permitAll cho /courses, /auth/login), rồi chốt chặn cuối cùng bằng .anyRequest().authenticated()|Nhớ mở sẵn HttpMethod.OPTIONS để yêu cầu hỏi đường trước của trình duyệt (CORS preflight) không bị chặn 401|Trên Spring Security 6/7 dùng kiểu viết mũi tên (Lambda DSL) — các hàm cũ như .and() và WebSecurityConfigurerAdapter đã bị loại bỏ'
WHERE slug = 'kien-truc-security-filter-chain';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu một khách cầm một **Access Token đã hết hạn** nhưng lại gọi vào endpoint công khai `GET /api/v1/courses`, `JwtAuthenticationFilter` sẽ chặn `401` hay vẫn cho xem danh sách 7 khóa học?',
    hint = 'Nhớ lại hành vi của `JwtAuthenticationFilter.java` khi `parseAccessToken(token)` trả về `null`.',
    answer = 'Vẫn **cho xem bình thường (200 OK)** với `user == null`! Vì `JwtAuthenticationFilter` chỉ xóa trống `SecurityContext` rồi cho đi tiếp; do `/api/v1/courses` là `permitAll()`, nó không bị chặn. Chỉ các đường dẫn `authenticated()` (như `/api/v1/lessons/**`) mới trả `401`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'kien-truc-security-filter-chain')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Vì sao trong `SecurityConfig.java` phải có dòng `.requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()`?',
    hint = 'Nghĩ tới bước trình duyệt tự gửi trước khi thực hiện request `PUT` hoặc gửi header `Authorization` từ `http://localhost:5173` sang `http://localhost:8080`.',
    answer = 'Đó là yêu cầu hỏi đường trước của CORS (preflight `OPTIONS`), và trình duyệt **không gửi kèm JWT** trong yêu cầu đó. Nếu không mở `permitAll()`, yêu cầu `OPTIONS` bị chặn `401` và mọi lệnh gọi từ React đều thất bại.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'kien-truc-security-filter-chain')
  AND question_order = 2;

UPDATE lessons
SET title = 'Xác thực mật khẩu an toàn và phân quyền RBAC theo nguyên tắc đặc quyền tối thiểu',
    summary = 'Hiểu vì sao dự án dùng BCrypt cho mật khẩu người dùng nhưng lại dùng SHA-256 cho Refresh Token, và cách phân quyền theo vai trò (LEARNER / ADMIN) cực dễ hiểu.',
    teaching_goal = 'Phân biệt rõ nơi dùng BCrypt vs SHA-256, hiểu mẹo chống dò email khi báo lỗi đăng nhập và biết cách khóa đường dẫn theo vai trò hasRole("ADMIN").',
    problem_statement = 'Lưu mật khẩu chữ thường hoặc dùng mã băm quá nhanh như MD5/SHA-256 khiến kẻ xấu dễ dàng dò ra mật khẩu của toàn bộ học viên nếu bảng users bị lộ.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Băm mật khẩu một chiều (Password Hashing)** là biến mật khẩu người dùng thành một chuỗi ký tự lộn xộn **không thể giải ngược lại** để lưu vào database. Còn **phân quyền theo vai trò (RBAC — Role-Based Access Control)** là gán nhãn vai trò (như `LEARNER` hoặc `ADMIN`) để quyết định ai được phép làm gì.

Khi bạn bấm đăng ký tài khoản ở trang `/auth` của `SpringLeaf`, mở bảng `users` trong PostgreSQL bạn sẽ không bao giờ thấy mật khẩu bạn vừa gõ — mà chỉ thấy một chuỗi bắt đầu bằng `$2a$10$...`. Đó là công sức của **`BCryptPasswordEncoder`**.

## 2. Rắc rối thực tế khi chưa có nó
Nếu bạn lưu thẳng mật khẩu chữ thường `"123456"` vào cột `password_hash`, chỉ cần một lần sơ suất để lộ bản sao database là toàn bộ tài khoản học viên bị mất sạch.

Còn nếu bạn dùng mã băm nhanh như `MD5` hay `SHA-256` thường cho mật khẩu ngắn, máy tính hiện đại với card đồ họa mạnh có thể thử **hàng tỷ mật khẩu mỗi giây** và tìm ra `"123456"` trong chớp mắt!

## 3. Tại sao rắc rối này lại xảy ra?
Vì con người hay đặt mật khẩu ngắn, dễ nhớ — nên độ khó đoán thấp. Một thuật toán băm sinh ra để **chạy thật nhanh** (tốt cho kiểm tra file) lại vô tình tiếp tay cho kẻ xấu dò mật khẩu hàng loạt nhanh hơn!

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng việc bảo vệ mật khẩu bằng **`BCrypt`** giống như **xay hạt cà phê thành bột rồi trộn thêm một nhúm muối bí mật riêng cho từng ly (`salt`)**:
- Từ ly cà phê đã xay, không ai ghép ngược lại được hạt ban đầu.
- Hai người cùng đặt mật khẩu `"123456"` nhưng nhờ hai nhúm muối khác nhau, hai chuỗi lưu trong PostgreSQL trông **khác nhau hoàn toàn**.
- Cỗ máy xay cố tình quay chậm một chút (~0.1 giây) — người dùng bình thường chẳng thấy phiền, nhưng kẻ xấu muốn thử 1 triệu mật khẩu thì phải chờ hàng ngày trời!

> **Giới hạn của phép ẩn dụ:** Mật khẩu người dùng ngắn nên cần “máy xay chậm” `BCrypt`. Còn **Refresh Token** của dự án do máy sinh ngẫu nhiên 64 byte cực kỳ dài và khó đoán, nên `JwtService.hashRefreshToken` dùng `SHA-256` nhanh là hoàn toàn đúng và an toàn!

## 5. Cách dự án SpringCourseBE giải quyết
Tại **`auth/security/SecurityConfig.java`**:

```java
@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

Khi đăng ký ở **`auth/service/AuthService.java`**:

```java
User user = new User(
        email,
        fullName,
        passwordEncoder.encode(request.password()),
        learningGoal,
        UserRole.LEARNER
);
```

Khi đăng nhập ở **`auth/service/AuthService.java`**:

```java
if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
    throw new UnauthorizedException("Email hoặc mật khẩu không chính xác");
}
```

Để ý: dù người dùng **gõ sai email** (không tồn tại) hay **gõ sai mật khẩu**, dự án đều trả về **đúng cùng một câu tiếng Việt**: *“Email hoặc mật khẩu không chính xác”*. Mẹo nhỏ này ngăn kẻ xấu dò xem email nào đã có tài khoản trên `SpringLeaf`!

Và khi gắn quyền vào phiên ở **`JwtAuthenticationFilter.java`**:

```java
UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(
        principal,
        null,
        List.of(new SimpleGrantedAuthority("ROLE_" + principal.role().name()))
);
```

## 6. Cách hoạt động từng bước
1. **Đăng ký:** `BCrypt` tự sinh một chuỗi muối ngẫu nhiên (`salt`), trộn vào mật khẩu rồi băm thành chuỗi `$2a$10$...` lưu vào cột `users.password_hash`, đồng thời gán cứng vai trò **`LEARNER`**.
2. **Đăng nhập:** `BCrypt.matches(matKhauGoVao, chuoiDaLuu)` tự tách phần `salt` nằm sẵn trong chuỗi đã lưu, băm lại mật khẩu người dùng vừa gõ, rồi so sánh xem có trùng khớp không.
3. **Phân quyền sau đăng nhập:** Mỗi JWT mang claim `"role": "LEARNER"`, được `JwtAuthenticationFilter` đổi thành quyền `ROLE_LEARNER`.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Không bao giờ mã hóa 2 lần** hoặc gọi `encode()` rồi tự dùng `.equals()` để so sánh — vì mỗi lần gọi `BCrypt.encode()` lại sinh `salt` mới nên 2 kết quả không bao giờ giống nhau! Luôn dùng **`passwordEncoder.matches(...)`**.
- **Nhầm lẫn tiền tố `ROLE_`:** Khi sau này bạn thêm đường dẫn quản trị trong `SecurityConfig.java`:
```java
.requestMatchers("/api/v1/admin/**").hasRole("ADMIN")
```
Spring tự động thêm chữ `ROLE_` ở trước để tìm `ROLE_ADMIN`, nên trong `SimpleGrantedAuthority` dự án đã gắn đúng `"ROLE_" + principal.role().name()`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Mật khẩu người dùng luôn băm chậm bằng BCrypt (kiểm tra bằng `matches()`), còn vai trò mặc định lúc đăng ký luôn là quyền thấp nhất (`LEARNER`) và báo lỗi đăng nhập chung chung để chống dò tài khoản.**

Bây giờ người dùng đã qua được bước kiểm tra mật khẩu rồi! Vậy **sau đó dự án cấp loại “thẻ” gì để họ học liên tiếp nhiều bài mà không phải gõ lại mật khẩu, tại sao Access Token chỉ sống 15 phút còn Refresh Token lại sống 7 ngày trong HttpOnly Cookie?** Ta bước vào bài cốt lõi nhất của cả Mô-đun 4: **Bài 4.3: JWT & Vòng đời Refresh Token**!',
    key_takeaways = 'Mật khẩu người dùng luôn phải băm bằng BCrypt (chậm có chủ ý + thêm muối ngẫu nhiên mỗi người)|Refresh Token (máy sinh ngẫu nhiên 64 byte cực dài) mới phù hợp băm nhanh bằng SHA-256|Luôn trả chung câu “Email hoặc mật khẩu không chính xác” để kẻ xấu không dò được email nào đã đăng ký|Tài khoản tự đăng ký luôn nhận quyền thấp nhất (UserRole.LEARNER) theo nguyên tắc đặc quyền tối thiểu'
WHERE slug = 'xac-thuc-mat-khau-va-rbac';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Nếu ai đó viết `passwordEncoder.encode(input).equals(user.getPasswordHash())` để kiểm tra mật khẩu khi đăng nhập thay vì `passwordEncoder.matches(...)`, chuyện gì sẽ xảy ra?',
    hint = 'Nhớ rằng `BCrypt` luôn tự thêm một chuỗi muối ngẫu nhiên (`salt`) mới ở mỗi lần gọi `encode()`.',
    answer = 'Nó sẽ **luôn trả về `false`** dù bạn gõ đúng mật khẩu 100%! Vì mỗi lần `encode()` cho ra một chuỗi băm khác nhau. Bắt buộc phải dùng `passwordEncoder.matches(rawPassword, hashedPassword)`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'xac-thuc-mat-khau-va-rbac')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Tại sao `AuthService.java` dùng `BCrypt` cho mật khẩu người dùng nhưng `JwtService.java` lại dùng `SHA-256` cho Refresh Token?',
    hint = 'So sánh độ dài/độ ngẫu nhiên của mật khẩu con người tự đặt và Refresh Token 64 byte do máy sinh ngẫu nhiên.',
    answer = 'Mật khẩu con người ngắn và dễ đoán nên cần `BCrypt` (cố ý chậm + có salt) để chống thử hàng loạt. Refresh Token là 64 byte ngẫu nhiên (cực khó đoán), chỉ cần `SHA-256` nhanh để tra cứu trong database là đã rất an toàn.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'xac-thuc-mat-khau-va-rbac')
  AND question_order = 2;

UPDATE lessons
SET title = 'JWT Stateless và vòng đời Refresh Token: Vì sao không để Access Token sống 30 ngày?',
    summary = 'Đi trọn luồng đăng nhập thật của SpringLeaf: Access Token 15 phút trong bộ nhớ, Refresh Token 7 ngày qua HttpOnly Cookie, xoay vòng chống trộm và tự động refresh khi gặp 401.',
    teaching_goal = 'Tự kể lại được trọn vẹn cách Access Token (15 phút), Refresh Token (7 ngày HttpOnly Cookie) và Axios 401 queue phối hợp với nhau trong chính dự án này.',
    problem_statement = 'Nếu chỉ phát 1 JWT sống 30 ngày lưu trong localStorage, kẻ xấu chỉ cần lấy được qua lỗi XSS là giả mạo người dùng suốt 1 tháng và server không cách nào thu hồi được.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
Hệ thống đăng nhập của `SpringLeaf` dùng **cặp hai chiếc thẻ** đi cùng nhau:
- **Thẻ ra vào ngắn hạn (Access Token — JWT):** chỉ sống **15 phút**, giữ tạm trong bộ nhớ biến JavaScript (RAM), gửi qua header `Authorization: Bearer ...`.
- **Cuống vé gốc dài hạn (Refresh Token):** sống **7 ngày**, cất kỹ trong **Cookie khóa kín (`HttpOnly Cookie`)** để trình duyệt tự giữ — mã JavaScript trên trang không thể đọc trộm được!

Đây chính là luồng đang chạy thật mỗi khi bạn đăng nhập tại `http://localhost:5173/auth` (nhờ linh vật chiếc lá) và đọc các bài học!

## 2. Rắc rối thực tế khi chưa có nó
Có người sẽ thắc mắc: *“Sao phải bày ra tận 2 token cho mệt? Cứ làm 1 JWT sống 30 ngày rồi lưu vào `localStorage` có phải khỏe hơn không?”*

Cách đó dính ngay 2 tử huyệt bảo mật lớn:
1. Nếu trên web lọt 1 đoạn script độc hại (lỗi XSS từ một thư viện lạ), nó đọc sạch `localStorage` và lấy luôn chiếc thẻ 30 ngày của bạn.
2. Khi bạn bấm “Đăng xuất” trên máy tính ở quán net, vì server không lưu danh sách JWT nên chiếc thẻ đó **vẫn tiếp tục dùng được** suốt 29 ngày còn lại — bạn không tài nào thu hồi được!

## 3. Tại sao rắc rối này lại xảy ra?
JWT giống như một **tờ giấy thông hành tự chứng thực** (cầm vào là qua cổng, server không cần chạy xuống database hỏi lại nên rất nhanh). Chính ưu điểm “không tra DB” đó lại khiến server không biết bạn đã bấm Đăng xuất hay chưa — trừ khi ta cho nó **hết hạn thật nhanh (15 phút)** và kiểm soát việc **cấp thẻ mới** qua một Refresh Token có lưu trong bảng `refresh_tokens`!

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung bạn đi chơi công viên giải trí cả tuần:
- **Access Token (15 phút)** giống như **vé vào cổng từng trò chơi**: đưa lên là vào chơi ngay, chẳng ai gọi điện về quầy trung tâm kiểm tra — nhưng vé chỉ có giá trị 15 phút thôi, rơi mất cũng đỡ lo.
- **Refresh Token (7 ngày)** giống như **cuống vé gốc cất trong ngăn ví có khóa (`HttpOnly`)**: mỗi 15 phút hết vé trò chơi, bạn mang cuống vé gốc ra đổi lấy vé mới. Đổi xong, nhân viên **cắt góc cuống vé cũ và phát cuống vé mới (Rotation)**! Nếu ngày mai có kẻ nào mang cái cuống vé cũ đã cắt góc ra đòi đổi, nhân viên biết ngay có gian lận và **khóa luôn toàn bộ vé của bạn** để bảo vệ!

> **Giới hạn của phép ẩn dụ:** Công viên thật cần bạn tự đi bộ ra quầy đổi vé. Còn ở `SpringLeaf`, bộ chặn lỗi của Axios (`src/lib/api.ts`) **tự động âm thầm đổi thẻ giúp bạn ở hậu trường** nên bạn đọc bài liền mạch chẳng hề hay biết Access Token đã hết hạn!

## 5. Cách dự án SpringCourseBE giải quyết
**(Phối hợp cả `SpringCourseBE` và `SpringCourseFE`)**
**1. Tạo JWT sống 15 phút tại `auth/service/JwtService.java`:**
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

**2. Cất Refresh Token 7 ngày vào HttpOnly Cookie tại `auth/controller/AuthController.java`:**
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
Dòng `.path("/api/v1/auth")` rất tinh tế: trình duyệt **chỉ gửi kèm chiếc cookie này** khi gọi vào `/api/v1/auth/...`, hoàn toàn không gửi kèm lung tung trên mọi API khác.

**3. Tự động gọi `/auth/refresh` khi gặp `401` tại `SpringCourseFE/src/lib/api.ts`:**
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

## 6. Cách hoạt động từng bước
1. **Đăng nhập thành công:** Server trả Access Token (15p) trong JSON (React cất vào biến JS RAM) và gắn Refresh Token (7 ngày) vào `HttpOnly Cookie` (lưu bản băm SHA-256 trong PostgreSQL).
2. **Khi bạn bấm tải lại trang (F5):** Biến RAM mất sạch, nhưng `AuthProvider` tự âm thầm gọi `POST /api/v1/auth/refresh` một lần — trình duyệt tự gửi HttpOnly Cookie lên → nhận lại Access Token mới mà **bạn không phải đăng nhập lại**!
3. **Ở phút thứ 16 (Access Token hết hạn):** Bạn bấm “Lưu ghi chú” → server trả `401`.
4. **Axios âm thầm cứu nguy:** Chặn lỗi `401`, gọi `POST /api/v1/auth/refresh` lấy Access Token mới (đồng thời xoay vòng cookie cũ → mới), gắn header mới và **tự động gửi lại đúng lệnh “Lưu ghi chú”** vừa nãy!
5. **Khi bạn bấm Đăng xuất:** Server đánh dấu `revoked = true` trong DB và xóa sạch cookie (`Max-Age=0`).

## 7. Cạm bẫy hay gặp & Cách tránh
**Cạm bẫy “3 API cùng chết 401 một lúc”:** Giả sử đúng phút thứ 16 bạn mở trang bài học, trình duyệt bắn đồng thời 3 API và cả 3 đều bị `401`. Nếu Axios gọi `/auth/refresh` 3 lần song song, lần 1 đã xoay vòng token rồi — lần 2 và 3 cầm token cũ bị server tưởng là **tấn công tái sử dụng** nên khóa luôn phiên của bạn!

Cách `SpringCourseFE/src/lib/api.ts` tránh bẫy này rất đẹp: nó giữ chung **một biến `refreshPromise` duy nhất** (single-flight). Khi API thứ 1 đang gọi refresh, API thứ 2 và 3 chỉ **đứng đợi chung đúng kết quả đó**, rồi cả 3 cùng thử lại với Access Token mới tinh! Và nhớ dùng `refreshClient` riêng không gắn interceptor để tránh lặp vô tận.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Access Token sống ngắn 15 phút trong bộ nhớ giúp API nhanh gọn, còn Refresh Token 7 ngày trong HttpOnly Cookie có xoay vòng (rotation) và lưu hash trong DB giúp giữ phiên lâu mà vẫn thu hồi được an toàn.** Kết hợp Axios `refreshPromise`, người dùng không bao giờ bị văng giữa chừng.

Còn nếu sau này bạn muốn bật lại hai nút **Đăng nhập bằng GitHub / Google** hoặc thêm **xác thực 2 bước (MFA)** trên trang `/auth` thì làm thế nào cho đúng? Mời bạn sang **Bài 4.4: OAuth2/OIDC, PKCE & MFA**!',
    key_takeaways = 'Access Token (JWT) sống ngắn 15 phút và chỉ giữ trong RAM trình duyệt để giảm thiểu thiệt hại nếu bị lộ|Refresh Token sống 7 ngày cất trong HttpOnly Cookie (JavaScript không đọc trộm được) và lưu bản băm SHA-256 trong bảng refresh_tokens|Mỗi lần đổi token mới, token cũ bị thu hồi ngay (Rotation) — nếu ai đó cố dùng lại token cũ, hệ thống khóa hết phiên của user đó|Axios dùng chung 1 refreshPromise để tránh 3 API cùng gặp 401 gọi /auth/refresh 3 lần song song'
WHERE slug = 'jwt-stateless-va-refresh-token';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Vì sao trong `SpringCourseFE/src/lib/api.ts`, ta phải dùng một `refreshClient` riêng (không gắn response interceptor) để gọi `POST /api/v1/auth/refresh`?',
    hint = 'Hãy nghĩ chuyện gì xảy ra nếu chính lệnh `/api/v1/auth/refresh` cũng trả về `401` (ví dụ sau 7 ngày hết hạn).',
    answer = 'Nếu gọi bằng `apiClient` có gắn interceptor mà `/auth/refresh` trả `401`, interceptor lại cố gọi tiếp `/auth/refresh` lần nữa → **vòng lặp gọi API vô tận** làm treo trình duyệt!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jwt-stateless-va-refresh-token')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Ở phút thứ 16, 3 API cùng trả `401` một lúc. Biến `refreshPromise` dùng chung trong `api.ts` đã giải quyết rắc rối nghiêm trọng nào?',
    hint = 'Nhớ lại cơ chế Rotation và phát hiện tái sử dụng token cũ ở `AuthService.refresh()`.',
    answer = 'Nó đảm bảo chỉ có **đúng 1 yêu cầu `/auth/refresh`** được gửi lên server. Nếu cả 3 cùng gửi song song, cái đầu tiên thu hồi token cũ khiến 2 cái sau bị server hiểu nhầm là tấn công tái sử dụng và khóa mất toàn bộ phiên của học viên!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jwt-stateless-va-refresh-token')
  AND question_order = 2;

UPDATE lessons
SET title = 'OAuth2 / OIDC, PKCE mặc định và MFA gốc trong Spring Security 7',
    summary = 'Cách mở rộng chính hệ thống đăng nhập JWT của SpringCourseBE sang đăng nhập Google/GitHub an toàn (PKCE) và xác thực 2 bước (MFA) theo chuẩn Spring Security 7.',
    teaching_goal = 'Hiểu đúng vì sao backend phải tự xác minh mã ủy quyền với Google/GitHub thay vì tin email từ React gửi lên, và nắm khái niệm PKCE cùng MFA gốc trên Spring Security 7.',
    problem_statement = 'Nếu làm nút “Đăng nhập bằng Google” sai cách bằng việc tin thẳng email do trình duyệt gửi lên, ai cũng có thể mạo danh người khác chỉ bằng 1 dòng JSON.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**OAuth2 / OIDC** là cơ chế cho phép người dùng đăng nhập bằng tài khoản **Google hoặc GitHub** có sẵn mà không cần đặt thêm mật khẩu mới. Còn **xác thực đa yếu tố (MFA)** là yêu cầu người dùng chứng minh thêm một lớp thứ hai (ví dụ mã OTP hoặc khóa Passkey) bên cạnh mật khẩu.

Nhớ lại mẫu thiết kế Stitch trang `/auth` ban đầu từng có hai nút **GitHub** và **Google** (ta đã tạm ẩn đi vì chưa nối backend). Bài học này chỉ bạn cách cắm thêm chúng vào `SpringCourseBE` mà **không phải đập bỏ hệ thống JWT ở Bài 4.3**!

## 2. Rắc rối thực tế khi chưa có nó
Một lỗi rất nguy hiểm mà người mới hay tự chế khi làm “Đăng nhập Google” là:
1. Để React lấy email người dùng rồi gửi `POST /api/v1/auth/google { "email": "admin@springleaf.dev" }`.
2. Backend tin sái cổ và cấp luôn JWT cho `admin@springleaf.dev`!

Thế là bất kỳ ai biết email của bạn cũng chiếm sạch tài khoản mà không cần mật khẩu!

## 3. Tại sao rắc rối này lại xảy ra?
Vì mọi dữ liệu do trình duyệt tự gửi lên đều **có thể bị giả mạo** bằng Postman hoặc `curl`. Muốn tin rằng người đó thực sự sở hữu email kia, **chính máy chủ `SpringCourseBE`** phải trực tiếp hỏi và kiểm tra chữ ký từ máy chủ Google/GitHub.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng bạn vào tòa nhà: thay vì tự tin vào một **mẩu giấy tự ghi tên** do khách đưa, bảo vệ (`SpringCourseBE`) dẫn khách qua quầy công an (**Google/GitHub**) xác nhận thẻ căn cước thật. Khi có giấy xác nhận đóng dấu đỏ (`ID Token`), bảo vệ mới cấp **thẻ học viên nội bộ** (JWT 15 phút + Cookie 7 ngày) của tòa nhà!

> **Giới hạn của phép ẩn dụ:** Công an chỉ xác nhận bạn đúng là anh Tuấn, chứ **không biết anh Tuấn là `LEARNER` hay `ADMIN`** trong `SpringLeaf`. Nên Backend vẫn luôn phải tra lại bảng `users` nội bộ của dự án.

## 5. Cách dự án SpringCourseBE giải quyết
Khi nâng lên **Spring Security 7**, bạn gắn thêm `oauth2Login` ngay vào `SecurityConfig.java` sẵn có (cơ chế bảo vệ mã ủy quyền **PKCE** đã được bật mặc định):

```java
http
        .oauth2Login(oauth2 -> oauth2
                .successHandler(oAuth2JwtSuccessHandler)
        );
```

Bên trong `oAuth2JwtSuccessHandler`:
1. Đọc email đã được Google/GitHub xác thực chữ ký.
2. Tìm hoặc tạo mới bản ghi `User` trong `UserRepository`.
3. Gọi lại đúng logic `AuthService` để cấp **Access Token 15 phút + Refresh Token 7 ngày HttpOnly Cookie** giống hệt đăng nhập thường!

Và nếu muốn bảo vệ chặt hơn nữa cho tài khoản `ADMIN` bằng **MFA gốc của Spring Security 7**:

```java
@EnableMultiFactorAuthentication(authorities = {
        FactorGrantedAuthority.PASSWORD_AUTHORITY,
        FactorGrantedAuthority.OTT_AUTHORITY
})
```

## 6. Cách hoạt động từng bước
1. Người dùng bấm “Đăng nhập bằng Google” → trình duyệt chuyển sang trang Google kèm một mã khóa tạm (PKCE).
2. Người dùng đồng ý → Google gửi về Backend một **mã ủy quyền ngắn hạn (`code`)**.
3. `SpringCourseBE` tự đổi `code` đó kèm chìa khóa bí mật trực tiếp với Google để lấy **ID Token có chữ ký**.
4. Xác nhận xong → Backend phát cặp **JWT 15p + Refresh Cookie 7 ngày** và đưa người dùng về trang chủ `SpringLeaf`.

## 7. Cạm bẫy hay gặp & Cách tránh
**Rủi ro gộp nhầm tài khoản (Account Takeover):** Giả sử ai đó tạo tài khoản bằng một provider lạ chưa xác minh email (`email_verified = false`) rồi trùng email với tài khoản cũ của bạn. Quy tắc an toàn là **chỉ tự động liên kết khi provider khẳng định chắc chắn `email_verified = true`**; còn lại phải yêu cầu người dùng đăng nhập mật khẩu cũ để xác nhận trước!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Đừng bao giờ tin email do trình duyệt tự gửi — hãy để Spring Security tự trao đổi và kiểm tra chữ ký từ Google/GitHub (PKCE), rồi tái sử dụng đúng `JwtService` của dự án để cấp phiên.**

Còn một câu hỏi cuối cùng của Mô-đun 4 mà hầu như **ai ghép React + Spring cũng từng đụng lỗi đỏ lòm**: *vì sao trình duyệt lại chặn `http://localhost:5173` gọi sang `http://localhost:8080`, và `HttpOnly Cookie` có cần chống tấn công giả mạo chéo trang (CSRF) không?* Mời bạn sang **Bài 4.5: CORS & CSRF cho React SPA**!',
    key_takeaways = 'OAuth2/OIDC cho phép xác nhận danh tính qua bên thứ ba uy tín (Google, GitHub) rồi ánh xạ sang bảng users của dự án|PKCE ngăn kẻ xấu đánh cắp mã ủy quyền trên đường chuyển hướng (mặc định bật trong Spring Security 7)|Sau khi Google/GitHub xác nhận xong, backend vẫn tái sử dụng đúng JwtService để cấp cặp Access 15p / Refresh 7 ngày như thường|Chỉ tự động gộp tài khoản nếu email từ provider đã được xác minh (email_verified = true)'
WHERE slug = 'oauth2-oidc-pkce-va-mfa-security-7';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao backend KHÔNG ĐƯỢC tin thẳng `{ "email": "tuan@gmail.com" }` do React gửi lên để làm nút “Đăng nhập bằng Google”?',
    hint = 'Hãy nghĩ xem kẻ xấu có cần dùng giao diện React của bạn không hay có thể dùng `curl`/Postman.',
    answer = 'Vì dữ liệu từ client gửi lên đều giả mạo được. Backend bắt buộc phải tự trao đổi mã ủy quyền (`authorization_code` + PKCE) trực tiếp với server Google/GitHub và xác minh chữ ký ID Token.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'oauth2-oidc-pkce-va-mfa-security-7')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Sau khi Google xác minh xong danh tính người dùng, `SpringCourseBE` có cần sửa lại code bên trong `CourseController`, `LessonController` hay `ProgressController` không?',
    hint = 'Nhớ xem `oAuth2JwtSuccessHandler` sẽ phát ra loại token nào sau khi đăng nhập thành công.',
    answer = 'Hoàn toàn không cần sửa! Vì `oAuth2JwtSuccessHandler` vẫn dùng chung `AuthService` và `JwtService` để phát cặp **Access Token 15 phút + Refresh Token 7 ngày HttpOnly Cookie** giống hệt đăng nhập email/mật khẩu.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'oauth2-oidc-pkce-va-mfa-security-7')
  AND question_order = 2;

UPDATE lessons
SET title = 'CORS và bảo vệ CSRF cho React SPA với csrf.spa() trong Spring Security 7',
    summary = 'Hiểu dứt điểm vì sao React cổng 5173 gọi Spring cổng 8080 hay bị lỗi đỏ CORS, cách dự án cho phép Cookie đi qua an toàn và vai trò của csrf.spa().',
    teaching_goal = 'Cấu hình đúng CORS kèm allowCredentials(true) ngay trong SecurityConfig (không phải chỉ ở CorsConfig), và phân biệt đúng khi nào cần chống CSRF.',
    problem_statement = 'Chỉ cấu hình CORS ở Spring MVC hoặc đặt allowedOrigins("*") khi đang dùng HttpOnly Cookie sẽ khiến trình duyệt chặn đứng mọi yêu cầu đăng nhập từ React.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**CORS (Chia sẻ tài nguyên chéo nguồn)** là quy tắc bảo mật của trình duyệt: nó hỏi Backend xem *“có thực sự cho phép trang `localhost:5173` gọi API và gửi kèm Cookie sang `localhost:8080` không?”*. Còn **CSRF (Giả mạo yêu cầu chéo trang)** là kiểu tấn công khi một trang web xấu lén xúi trình duyệt của bạn tự gửi kèm Cookie đang đăng nhập sang Backend của bạn!

Hai phần mềm trong dự án của chúng ta đang chạy ở hai địa chỉ khác nhau:
- React (`SpringCourseFE`): `http://localhost:5173`
- Spring Boot (`SpringCourseBE`): `http://localhost:8080`

Nếu cấu hình sai dù chỉ 1 dòng ở đây, nút Đăng nhập sẽ báo lỗi mạng đỏ rực ngay trong Console của Chrome!

## 2. Rắc rối thực tế khi chưa có nó
Có hai lỗi kinh điển mà gần như ai mới làm full-stack cũng gặp:
1. Ghi `allowedOrigins("*")` (cho phép tất cả mọi nơi) cùng lúc với `allowCredentials(true)` (gửi kèm Cookie) → **trình duyệt từ chối ngay** vì quá nguy hiểm!
2. Chỉ cấu hình ở `common/config/CorsConfig.java` mà quên bật `.cors(Customizer.withDefaults())` trong `SecurityConfig.java` → yêu cầu hỏi đường trước (`OPTIONS`) bị chặn thành lỗi `401` trước khi kịp chạm vào `CorsConfig`!

## 3. Tại sao rắc rối này lại xảy ra?
Trình duyệt áp dụng chính sách bảo vệ gốc (**Same-Origin Policy**): khác cổng (`5173` ≠ `8080`) cũng bị coi là **hai trang web khác nguồn**. Ngoài ra, trình duyệt có thói quen **tự động gửi kèm Cookie** nếu khớp tên miền, nên kẻ xấu mới lợi dụng thói quen đó để tấn công CSRF.

## 4. Ví dụ đời thường để dễ hình dung
- **CORS** giống như **danh sách khách quen dán ở cổng chung cư**: bảo vệ (`SecurityConfig`) chỉ mở cửa cho khách đi từ đúng địa chỉ `http://localhost:5173` và cho phép họ mang theo chìa khóa (`Cookie`).
- **CSRF** giống như **một kẻ xấu đưa phong bì giả cho bác bưu tá (trình duyệt)** để lén gửi lệnh chuyển tiền vào ngân hàng đang mở sẵn. `SameSite=Lax` và mã `X-XSRF-TOKEN` giúp ngân hàng kiểm tra chắc chắn phong bì đó do chính bạn gửi!

> **Giới hạn của phép ẩn dụ:** CORS chỉ do **trình duyệt** tự giác kiểm tra cho người dùng. Các công cụ như `curl` hay Postman không bị CORS chặn — nên CORS **tuyệt đối không thay thế** cho bảo mật JWT!

## 5. Cách dự án SpringCourseBE giải quyết
**(Phối hợp cả `SpringCourseBE` và `SpringCourseFE`)**
Ở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`**, dự án khai báo bean `CorsConfigurationSource` ngay để tầng bảo mật xử lý được preflight `OPTIONS`:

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

Còn ở **`SpringCourseFE/src/lib/api.ts`**, Axios bật đúng cặp bài trùng **`withCredentials: true`**:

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

## 6. Cách hoạt động từng bước
1. Trình duyệt muốn gọi `POST http://localhost:8080/api/v1/auth/login` từ `http://localhost:5173`.
2. Nó gửi trước một yêu cầu hỏi đường `OPTIONS` (không kèm JWT).
3. `SecurityConfig` thấy đúng nguồn `http://localhost:5173` nên trả `200` kèm header `Access-Control-Allow-Origin: http://localhost:5173` và `Access-Control-Allow-Credentials: true`.
4. Trình duyệt yên tâm gửi tiếp yêu cầu thật và lưu `HttpOnly Cookie` `springleaf_refresh_token` an toàn.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Về CSRF cho SPA dùng Cookie:** Dự án đã đặt `SameSite=Lax` và `Path=/api/v1/auth` cho Refresh Cookie nên chặn được phần lớn kịch bản tấn công chéo trang thông thường. Còn các API ghi dữ liệu như `PUT /api/v1/lessons/{slug}/progress` dùng **`Authorization: Bearer <accessToken>`** (giữ trong RAM chứ không dùng Cookie) nên vốn đã miễn nhiễm CSRF.
- Khi nâng lên **Spring Security 7**, nếu muốn thêm lớp chống CSRF chuẩn cho cả cookie, bạn có thể bật **`csrf.spa()`** để server phát thêm mã `XSRF-TOKEN` cho React gửi lại qua header `X-XSRF-TOKEN`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Khi dùng React khác cổng kèm HttpOnly Cookie, luôn ghi rõ địa chỉ được phép (không dùng `*`), bật `allowCredentials(true)` ở `SecurityConfig`, và bật `withCredentials: true` ở Axios.**

Chúc mừng bạn đã đi trọn **Mô-đun 4: Bảo mật**! Giờ dự án đã đủ tính năng và bảo mật thật rồi — nhưng **làm sao mỗi lần sửa code bạn yên tâm 100% không làm hỏng cái cũ mà không phải bấm tay test lại 36 bài và trang `/auth`?** Đúng lúc này, **lưới an toàn kiểm thử tự động (Testing)** ở **Mô-đun 5** xuất hiện!',
    key_takeaways = 'CORS là luật an toàn của trình duyệt kiểm soát trang nguồn khác (localhost:5173) gọi sang Backend (localhost:8080)|Khi có Cookie (withCredentials: true), bắt buộc ghi rõ địa chỉ được phép — tuyệt đối không dùng allowedOrigins("*")|Phải đăng ký CorsConfigurationSource trong SecurityConfig để request hỏi đường (OPTIONS) không bị chặn 401|Cookie Refresh Token được bảo vệ thêm bằng SameSite=Lax, và Spring Security 7 hỗ trợ csrf.spa() gọn gàng'
WHERE slug = 'cors-va-spa-csrf-protection';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Nếu bạn đổi `app.cors.allowed-origins` thành `"*"` trong khi vẫn giữ `config.setAllowCredentials(true)`, trình duyệt Chrome sẽ làm gì?',
    hint = 'Nhớ quy tắc bảo mật bắt buộc của CORS khi cho phép gửi kèm Cookie.',
    answer = 'Chrome sẽ **chặn đứng toàn bộ request** và báo lỗi CORS đỏ trong Console! Quy tắc trình duyệt cấm tuyệt đối kết hợp `Access-Control-Allow-Origin: *` với `Allow-Credentials: true` — phải ghi rõ địa chỉ cụ thể như `http://localhost:5173`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'cors-va-spa-csrf-protection')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao API `PUT /api/v1/lessons/{slug}/progress` xác thực bằng header `Authorization: Bearer <accessToken>` (giữ trong RAM) lại ít gặp rủi ro CSRF hơn API chỉ dựa vào Cookie?',
    hint = 'Hãy nghĩ xem trình duyệt có tự động đính kèm header `Authorization` khi một trang web lạ lén gửi request không.',
    answer = 'Không! Trình duyệt chỉ **tự động gửi kèm Cookie**, chứ không tự động đính kèm header `Authorization` lưu trong biến JS in-memory. Do đó trang web lạ không mượn được token đó để giả mạo yêu cầu.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'cors-va-spa-csrf-protection')
  AND question_order = 2;
