UPDATE lessons
SET title = 'Tư duy Test Pyramid và kiểm thử nền tảng trên JUnit 6 (Spring Boot 4.2)',
    summary = 'Hiểu 3 tầng của Kim tự tháp kiểm thử qua đúng 3 bộ test đang chạy trong SpringCourseBE — biết lúc nào viết Unit Test siêu nhanh, lúc nào mới bật cả @SpringBootTest.',
    teaching_goal = 'Phân biệt rõ 3 tầng kiểm thử (Unit Test, Slice Test, Integration Test), biết chọn đúng tầng để bộ test vừa chắc chắn vừa chạy nhanh.',
    problem_statement = 'Nếu gắn @SpringBootTest cho mọi bài kiểm thử (kể cả test một hàm cắt chuỗi nhỏ), bộ test sẽ ngày càng nặng và chậm đến mức không ai muốn chạy trước khi lưu code.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Kim tự tháp kiểm thử (Test Pyramid)** là cách xếp 3 loại kiểm thử tự động thành hình tam giác: **nhiều bài nhỏ chạy cực nhanh ở đáy**, **vừa phải bài kiểm tra từng tầng ở giữa**, và **vài bài chạy cả hệ thống thật ở đỉnh**.

Trong `SpringCourseBE`, mỗi khi bạn gõ `.\mvnw.cmd test`, máy tính đang tự động chạy **11 bài kiểm thử** ở thư mục `src/test/java/com/springcourse/lms/` — kiểm tra từ đăng nhập JWT, xoay vòng cookie, đến kiểm tra xem cả 36 bài học có quên sót mục nào hay lỡ để comment thừa không!

## 2. Rắc rối thực tế khi chưa có nó
Nếu không có kiểm thử tự động, mỗi lần bạn sửa `SecurityConfig.java` hay cập nhật Flyway migration mới, bạn phải tự mở Postman bấm lại từ đăng ký, đăng nhập, refresh token, lọc khóa học... rất tốn công và cực dễ bỏ sót lỗi cũ.

Ngược lại, nếu cái gì bạn cũng gắn `@SpringBootTest` (khởi động lại cả Spring, Hibernate, Flyway, Tomcat giả lập chỉ để test một hàm cắt chuỗi đơn giản), dự án lớn lên vài trăm test là mỗi lần kiểm tra phải chờ 10 phút!

## 3. Tại sao rắc rối này lại xảy ra?
Vì mỗi loại test có một **đánh đổi giữa độ thật và tốc độ**. Test không bật Spring chạy trong vài mili-giây nhưng không kiểm tra được SQL hay bảo mật. Test bật cả Spring (`@SpringBootTest`) kiểm tra rất thật nhưng cần vài giây khởi động ban đầu.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng việc kiểm tra một chiếc ô tô trước khi giao khách:
- **Đáy — Unit Test:** Thử riêng bóng đèn pha và còi xem có sáng, có kêu không (nhanh cực kỳ, làm hàng trăm lần).
- **Giữa — Slice Test:** Thử riêng bảng điều khiển điều hòa trên bàn kỹ thuật (nhanh vừa phải).
- **Đỉnh — Integration Test:** Lái cả chiếc xe ra đường thử nghiệm thật để chắc chắn vô-lăng, phanh, động cơ phối hợp ăn khớp (làm kỹ cho các luồng quan trọng nhất).

> **Giới hạn của phép ẩn dụ:** Xe thật thử xong chỉ biết lúc đó chạy tốt. Còn kiểm thử phần mềm chạy lại được **mỗi lần bạn sửa code**, giúp phát hiện ngay lập tức nếu bản sửa mới vô tình làm hỏng tính năng cũ!

## 5. Cách dự án SpringCourseBE giải quyết
Hiện dự án có sẵn 3 file kiểm thử tích hợp bảo vệ toàn bộ luồng sống còn:
- `auth/AuthControllerIntegrationTest.java` (2 tests: đăng ký → cookie 7 ngày → trùng email → sai mật khẩu → refresh xoay vòng → tái sử dụng token cũ `401` → đăng xuất).
- `course/CourseControllerIntegrationTest.java` (5 tests: health, 7 mô-đun, lọc `BEGINNER`, chi tiết kèm bài học, slug không tồn tại `404`).
- `lesson/LessonAndProgressIntegrationTest.java` (4 tests: kiểm tra cả 36 bài học + 72 check-ins + đủ 8 mục + 0 comment, và API tiến độ bảo vệ bởi JWT).

Và nếu muốn viết thêm một **Unit Test thuần** (chạy mất ~5 mili-giây, **không cần bật Spring**) cho hàm cắt chuỗi `LessonDetailResponse.splitTakeaways(...)`:

```java
class LessonDetailResponseTest {

    @Test
    void splitTakeawaysTrimsAndIgnoresBlankItems() {
        List<String> result = LessonDetailResponse.splitTakeaways(" IoC | | DI | Bean ");
        assertThat(result).containsExactly("IoC", "DI", "Bean");
    }
}
```

## 6. Cách hoạt động từng bước
1. **Lúc viết hàm nhỏ tính toán thuần:** Viết Unit Test JUnit 6 + AssertJ (`assertThat(...)`) chạy tức thì.
2. **Lúc viết Controller hay Repository riêng:** Viết Slice Test (sẽ học ngay ở Bài 5.2).
3. **Lúc nối luồng quan trọng từ đầu đến cuối:** Giữ Integration Test (`@SpringBootTest`) như 3 file thật của dự án.
4. **Trước khi gộp code (commit/PR):** Chạy `.\mvnw.cmd test` — cả 11/11 bài đều xanh là yên tâm đi tiếp!

## 7. Cạm bẫy hay gặp & Cách tránh
Một mẹo rất hay: **test không chỉ kiểm tra code Java mà còn kiểm tra luôn quy tắc nội dung!** Nhìn vào `LessonAndProgressIntegrationTest.java`, chính nó đã cứu chúng ta nhiều lần khi tự phát hiện nếu có bài học nào thiếu mục `## 1.`..`## 8.` hoặc lỡ sót dấu `//` trong đoạn code mẫu!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Đặt bài kiểm tra ở đúng tầng — dùng Unit Test nhanh cho logic thuần và giữ Integration Test cho các luồng quan trọng nhất.**

Nhưng giả sử hôm nay bạn chỉ sửa nhẹ một dòng trả lỗi `404` trong `CourseController.java`, mà không muốn nạp cả database và Flyway `V1`–`V25` thì làm thế nào? Đáp án nằm ngay ở **Bài 5.2: Slice Testing & `@MockitoBean`**!',
    key_takeaways = 'Kim tự tháp kiểm thử có nhiều Unit Test siêu nhanh ở đáy, vừa phải Slice Test ở giữa, và ít Integration Test chạy toàn hệ thống ở đỉnh|Unit Test thuần (không bật Spring) phù hợp cho các hàm logic gọn như LessonDetailResponse.splitTakeaways|Integration Test (@SpringBootTest) giữ lại cho các luồng quan trọng nối cả DB và Security như AuthControllerIntegrationTest|Dùng AssertJ (assertThat) giúp câu kiểm tra dễ đọc như tiếng Anh'
WHERE slug = 'tu-duy-test-pyramid-va-junit-6';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Nếu bạn muốn kiểm tra hàm `LessonDetailResponse.splitTakeaways("a | | b")`, nên viết Unit Test thuần hay gắn `@SpringBootTest`? Vì sao?',
    hint = 'Hàm đó có cần tới PostgreSQL, Tomcat hay Spring Security không?',
    answer = 'Nên viết **Unit Test thuần**! Vì đây là hàm xử lý chuỗi hoàn toàn độc lập, không cần database hay Spring Context nên chạy chỉ mất vài mili-giây.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'tu-duy-test-pyramid-va-junit-6')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `LessonAndProgressIntegrationTest.java`, nếu một bạn mới lỡ thêm một bài học mới thiếu mục `## 7.` thì chuyện gì xảy ra khi chạy `.\mvnw.cmd test`?',
    hint = 'Nhớ xem bài test đầu tiên trong file đó duyệt qua những gì.',
    answer = 'Bộ test sẽ **báo đỏ (FAIL) ngay lập tức** và in rõ tên slug bài học bị thiếu mục `## 7.` — giúp chặn lỗi quy chuẩn giáo trình tự động trước khi đưa lên Git!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'tu-duy-test-pyramid-va-junit-6')
  AND question_order = 2;

UPDATE lessons
SET title = 'Slice Testing và @MockitoBean (thay thế @MockBean trong Spring Boot 4.2)',
    summary = 'Cách cắt riêng đúng 1 tầng (như CourseController) ra để test cực nhanh bằng @WebMvcTest và @MockitoBean thay thế cho @MockBean cũ đã bị loại bỏ.',
    teaching_goal = 'Biết dùng @WebMvcTest để test riêng Controller + SecurityConfig, hiểu thay đổi @MockitoBean trên Spring Boot 4.2 và nhớ khi nào không nên lạm dụng mock.',
    problem_statement = 'Cứ sửa 1 dòng Controller mà phải nạp cả database H2 và Flyway V1–V25 thì chậm; còn code hướng dẫn cũ dùng @MockBean sẽ không biên dịch được trên Spring Boot 4.2.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Kiểm thử lát cắt (Slice Testing)** là cách chỉ bật đúng **1 lát mỏng** của ứng dụng (ví dụ chỉ bật tầng Web với `@WebMvcTest` hoặc chỉ bật tầng Database với `@DataJpaTest`) để kiểm tra cho nhanh. Còn **`@MockitoBean`** là nhãn giúp thay thế một Bean thật bằng **bản giả lập (mock)** trong lúc kiểm thử.

Tiếp nối Bài 5.1: hôm nay bạn chỉ sửa 2 dòng mã lỗi `404` bên trong `CourseController.java`. Bật cả Hibernate và Flyway chạy 25 file SQL chỉ để xem `CourseController` có trả `404` không thì thật quá lãng phí!

## 2. Rắc rối thực tế khi chưa có nó
Nếu bạn thử làm theo các bài hướng dẫn Spring Boot 3.x cũ trên mạng, bạn sẽ gặp annotation **`@MockBean`** (`org.springframework.boot.test.mock.mockito.MockBean`). Nhưng trên **Spring Boot 4.2**, annotation đó đã **bị gỡ bỏ** — dự án sẽ báo lỗi biên dịch đỏ lòm!

## 3. Tại sao rắc rối này lại xảy ra?
Nhóm phát triển Spring chuyển cơ chế thay thế Bean bằng mock vào thẳng lõi **`spring-test`** để mọi loại test đều dùng chung một chuẩn duy nhất, rõ ràng hơn — đó chính là **`@MockitoBean`**.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng bạn là thợ sửa **bảng điều khiển điều hòa**. Bạn chỉ cần cắm một **cái cảm biến nhiệt giả** (`@MockitoBean`) có thể vặn tay thành 40°C để thử xem màn hình bảng điều khiển có hiện cảnh báo đỏ không — chẳng cần mất công vác cả dàn nóng ngoài trời (PostgreSQL/Flyway) vào bàn làm việc!

> **Giới hạn của phép ẩn dụ:** Kiểm tra riêng trên bàn giúp sửa mạch cực nhanh, nhưng không đảm bảo lúc lắp lên tường thì **ống dẫn gas thật** (câu SQL JPQL và Flyway) vẫn chạy ngon. Do đó vẫn luôn cần bài Integration Test thật như `AuthControllerIntegrationTest`.

## 5. Cách dự án SpringCourseBE giải quyết
Đây là cách viết một bài **`@WebMvcTest`** gọn nhẹ kiểm tra riêng `CourseController.java` của dự án:

```java
@WebMvcTest(CourseController.class)
@Import(SecurityConfig.class)
class CourseControllerSliceTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private CourseService courseService;

    @MockitoBean
    private JwtService jwtService;

    @Test
    void getCourseByUnknownSlugReturns404() throws Exception {
        when(courseService.getCourseBySlug("khong-ton-tai", null))
                .thenThrow(new ResourceNotFoundException("Không tìm thấy khóa học: khong-ton-tai"));

        mockMvc.perform(get("/api/v1/courses/khong-ton-tai"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.success").value(false));
    }
}
```

Bạn nhìn thấy sức mạnh của nó rồi chứ:
- Spring **không hề bật** Hibernate, DataSource hay Flyway!
- `@MockitoBean` giả lập `CourseService` để ép nó ném `ResourceNotFoundException`.
- `@Import(SecurityConfig.class)` giúp test kiểm tra luôn cả luật bảo mật thật (`permitAll` / `401`)!

## 6. Cách hoạt động từng bước
1. `@WebMvcTest(CourseController.class)` chỉ nạp đúng các phần của Spring MVC (`DispatcherServlet`, Jackson, `GlobalExceptionHandler`, `CourseController`).
2. `@MockitoBean` tạo ra `CourseService` và `JwtService` giả để truyền vào hàm khởi tạo của Controller và Filter.
3. `when(...).thenThrow(...)` dặn trước bản giả cách trả lời.
4. `mockMvc.perform(...)` giả lập gọi HTTP `GET` và kiểm tra kết quả `404` + `success: false`.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Quên `@Import(SecurityConfig.class)`:** Không import `SecurityConfig`, `@WebMvcTest` sẽ dùng cấu hình bảo mật mặc định và tự chặn `GET /api/v1/courses/...` thành `401` làm bạn khó hiểu!
- **Ảo tưởng rằng pass Slice Test là hết bug:** Mock `CourseService` không hề chạm tới database, nên nếu câu `JOIN FETCH` ở `LessonProgressRepository` sai chính tả thì Slice Test vẫn xanh! Hãy dùng thêm `@DataJpaTest` hoặc Integration Test để canh tầng SQL.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Dùng `@WebMvcTest` + `@MockitoBean` (chuẩn mới thay cho `@MockBean`) khi muốn test thật nhanh riêng tầng Controller/Validation/Security mà không cần bật database.**

Còn khi viết kiểm thử HTTP trong `AuthControllerIntegrationTest.java`, có phải bạn cũng thấy đoạn dùng `MockMvc` rồi lại gọi `objectMapper.readTree(...)` hơi dài dòng không? Ở **Spring Boot 4.2**, có một công cụ mới gọn hơn nhiều: **`RestTestClient`** ở **Bài 5.3**!',
    key_takeaways = 'Kiểm thử lát cắt (Slice Test) chỉ bật đúng 1 tầng cần kiểm tra (@WebMvcTest cho web, @DataJpaTest cho database)|Trên Spring Boot 4.2, @MockBean đã được thay bằng @MockitoBean thuộc lõi spring-test|Dùng mock cho CourseService giúp test Controller chạy cực nhanh nhưng không phát hiện được lỗi SQL ở Repository|Luôn kết hợp cả Slice Test lẫn ít nhất 1 Integration Test thật'
WHERE slug = 'slice-testing-va-mockito-bean';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Khi chuyển mã kiểm thử từ Spring Boot 3.4 lên Spring Boot 4.2, bạn cần đổi annotation `@MockBean` sang annotation nào?',
    hint = 'Đây là annotation mới nằm trong lõi `spring-test` (`org.springframework.test.context.bean.override.mockito`).',
    answer = 'Đổi sang **`@MockitoBean`**! Annotation `@MockBean` cũ đã bị loại bỏ trên Spring Boot 4.2.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'slice-testing-va-mockito-bean')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Bạn đã viết `@WebMvcTest(CourseController.class)` và mock sạch `CourseService`, tất cả test xanh rì. Vậy lỗi nào dưới đây BÀI TEST NÀY sẽ **không thể phát hiện được**?',
    hint = 'Nghĩ xem `@WebMvcTest` có chạy câu JPQL thật hay Flyway migration không.',
    answer = 'Nó **không thể phát hiện lỗi câu SQL/JPQL** (như sai tên cột trong `LessonProgressRepository`) hay lỗi Flyway migration — vì tầng database hoàn toàn không được khởi động khi dùng `@WebMvcTest`!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'slice-testing-va-mockito-bean')
  AND question_order = 2;

UPDATE lessons
SET title = 'Hợp nhất kiểm thử HTTP bằng RestTestClient trong Spring Boot 4.2',
    summary = 'So sánh MockMvc hiện tại trong AuthControllerIntegrationTest với công cụ kiểm thử mới mượt mà hơn của Spring Boot 4.2: RestTestClient.',
    teaching_goal = 'Hiểu vì sao Spring Boot 4.2 giới thiệu RestTestClient để thống nhất cách viết test HTTP (dùng chung cho cả giả lập servlet lẫn cổng mạng thật RANDOM_PORT).',
    problem_statement = 'MockMvc cần bóc JSON thủ công bằng ObjectMapper, và khi muốn chuyển sang test HTTP thật qua cổng mạng lại phải đổi sang học API khác như TestRestTemplate.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**`RestTestClient`** là công cụ kiểm thử HTTP mới của **Spring Boot 4.2 (Spring Framework 7)**, cho phép bạn gọi thử API và kiểm tra kết quả JSON bằng một chuỗi câu lệnh liền mạch, dễ đọc — dùng được cho cả chế độ giả lập lẫn máy chủ chạy thật!

Hãy mở **`src/test/java/com/springcourse/lms/auth/AuthControllerIntegrationTest.java`** của dự án để xem ta đang kiểm thử bằng `MockMvc` như thế nào, rồi so sánh ngay với `RestTestClient`.

## 2. Rắc rối thực tế khi chưa có nó
Trong `AuthControllerIntegrationTest.java` hiện tại, mỗi lần muốn gọi API và lấy trường `accessToken` ra dùng tiếp, bạn phải viết khá dài:

```java
MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(loginJson))
        .andExpect(status().isOk())
        .andReturn();

JsonNode node = objectMapper.readTree(loginResult.getResponse().getContentAsString());
String accessToken = node.path("data").path("accessToken").asText();
```

Hơn nữa, nếu một ngày bạn muốn bật máy chủ thật trên cổng ngẫu nhiên (`RANDOM_PORT`) để kiểm thử xuyên qua tầng mạng thực, `MockMvc` không dùng được nữa — bạn lại phải chuyển sang học một công cụ khác như `TestRestTemplate` hay `WebTestClient`!

## 3. Tại sao rắc rối này lại xảy ra?
Qua nhiều năm phát triển Spring, mỗi cách chạy test lại đẻ ra một công cụ gọi HTTP riêng. Đội ngũ Spring nhận ra người học không cần phải nhớ 3 kiểu API na ná nhau chỉ để kiểm tra mã `200` và trường JSON — nên họ hợp nhất lại thành **`RestTestClient`**.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng trước đây muốn kiểm tra đồ điện: đo ổ cắm trong nhà phải dùng máy đo A (`MockMvc`), còn ra công trình thực tế lại phải cầm máy đo B (`TestRestTemplate`). **`RestTestClient`** giống như **một chiếc đồng hồ đo đa năng duy nhất** — ở đâu cắm vào cũng đọc theo đúng một kiểu!

> **Giới hạn của phép ẩn dụ:** `RestTestClient` chỉ có mặt từ **Spring Framework 7 / Spring Boot 4.2**. Dự án `SpringCourseBE` hiện chạy Spring Boot 3.4.5 nên vẫn đang dùng `MockMvc` ổn định và sạch đẹp.

## 5. Cách dự án SpringCourseBE giải quyết
Khi nâng cấp `SpringCourseBE` lên Spring Boot 4.2, bài kiểm tra `GET /api/v1/courses` trong `CourseControllerIntegrationTest` viết bằng **`RestTestClient`** sẽ trông cực kỳ sáng sủa như thế này:

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureRestTestClient
@ActiveProfiles("test")
class CourseRestTestClientExampleTest {

    @Autowired
    private RestTestClient restTestClient;

    @Test
    void getCoursesReturnsSevenModules() {
        restTestClient.get()
                .uri("/api/v1/courses")
                .exchange()
                .expectStatus().isOk()
                .expectBody()
                .jsonPath("$.success").isEqualTo(true)
                .jsonPath("$.data.length()").isEqualTo(7)
                .jsonPath("$.data[0].slug").isEqualTo("module-0-java-core-va-java-21-25-hien-dai");
    }
}
```

Bạn chỉ việc nối chấm đọc từ trên xuống: *gọi GET → tới đường dẫn `/api/v1/courses` → thực hiện (`exchange`) → mong đợi `200 OK` → kiểm tra JSON*.

## 6. Cách hoạt động từng bước
1. **`restTestClient.get().uri(...)`:** Dựng yêu cầu HTTP.
2. **`.exchange()`:** Gửi yêu cầu (vào servlet giả lập hoặc cổng thật tùy cấu hình test).
3. **`.expectStatus().isOk()`:** Kiểm tra mã HTTP ngay trong chuỗi.
4. **`.expectBody().jsonPath(...)`:** Kiểm tra thẳng nội dung JSON mà không cần tự gọi `ObjectMapper`.

## 7. Cạm bẫy hay gặp & Cách tránh
Khi viết kiểm thử qua cổng thật (`RANDOM_PORT`) có liên quan tới **HttpOnly Cookie** (`springleaf_refresh_token`), hãy nhớ kiểm tra kỹ header `Set-Cookie` (`HttpOnly`, `Max-Age=604800`) giống hệt cách `AuthControllerIntegrationTest.java` hiện tại đang kiểm chứng.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **`RestTestClient` giúp thống nhất mọi bài kiểm thử HTTP trong Spring Boot 4.2 bằng một cú pháp mượt mà dùng được cả ở chế độ giả lập lẫn server thật.**

Nhưng nãy giờ cả 3 bài test trong `SpringCourseBE` vẫn đang chạy trên cơ sở dữ liệu giả lập **H2**, chứ chưa phải **PostgreSQL 16 thật**! Mà chúng ta từng dính lỗi lệch kiểu dữ liệu giữa H2 và PostgreSQL thật rồi — làm sao test trên **đúng PostgreSQL 16 thật mà không làm bẩn database cổng `5433`?** Đó là phép màu của **Testcontainers 2.0** ở **Bài 5.4**!',
    key_takeaways = 'RestTestClient mang lại một cách viết test HTTP mượt mà, thống nhất trong Spring Framework 7 / Spring Boot 4.2|Nó dùng được cho cả môi trường giả lập (nhanh) lẫn server thật (RANDOM_PORT) mà không cần kéo WebFlux|Cú pháp fluent giúp kiểm tra status và JSON gọn hơn hẳn so với gọi MockMvc rồi parse ObjectMapper|Trong SpringCourseBE (Boot 3.4.5), MockMvc hiện tại vẫn hoàn hảo cho kiểm thử Cookie và rotation'
WHERE slug = 'rest-test-client-trong-spring-boot-4';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Ưu điểm lớn nhất khiến Spring Boot 4.2 giới thiệu `RestTestClient` để đứng cùng hoặc thay thế `MockMvc` / `TestRestTemplate` là gì?',
    hint = 'Nghĩ tới việc chuyển đổi giữa test giả lập servlet và test qua cổng mạng thật (`RANDOM_PORT`).',
    answer = 'Nó cung cấp **một API fluent duy nhất, gọn gàng** dùng được cho cả môi trường giả lập lẫn máy chủ chạy thật (`RANDOM_PORT`) mà không cần kéo thêm thư viện WebFlux.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'rest-test-client-trong-spring-boot-4')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `SpringCourseBE` hiện tại (đang dùng Spring Boot 3.4.5), bạn có thể gõ `@AutoConfigureRestTestClient` dùng ngay mà không nâng cấp phiên bản không?',
    hint = 'Nhớ xem `RestTestClient` được thêm từ phiên bản Spring Framework / Spring Boot nào.',
    answer = 'Không! `RestTestClient` là tính năng mới từ **Spring Framework 7 / Spring Boot 4.2**. Ở Boot 3.4.5 hiện tại, ta vẫn dùng `MockMvc` như trong `AuthControllerIntegrationTest.java`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'rest-test-client-trong-spring-boot-4')
  AND question_order = 2;

UPDATE lessons
SET title = 'Kiểm thử với PostgreSQL thật bằng Testcontainers 2.0 và @ServiceConnection',
    summary = 'Nhớ lại lỗi TIMESTAMPTZ giữa H2 và PostgreSQL trong chính dự án này — cách Testcontainers tự bật 1 container PostgreSQL 16 thật riêng biệt rồi tự dọn sạch khi test xong.',
    teaching_goal = 'Hiểu rủi ro khi test trên H2 khác database production, và cách cấu hình Testcontainers 2.0 + @ServiceConnection để test trực tiếp trên PostgreSQL 16 thật.',
    problem_statement = 'H2 giả lập PostgreSQL vẫn có những điểm khác biệt cú pháp và hành vi (như dự án từng gặp lỗi TIMESTAMPTZ ở V1), khiến test pass xanh nhưng deploy thật lại sập.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Testcontainers** là công cụ giúp bài kiểm thử của bạn **tự bật một database thật (như PostgreSQL 16) bằng Docker** ngay lúc chạy test, rồi tự xóa gọn container đó khi test kết thúc.

Chính dự án `SpringCourseBE` của bạn đã từng gặp một kỷ niệm nhớ đời ở `V1__create_courses_table.sql`: câu SQL viết kiểu **`TIMESTAMPTZ`** chạy mượt trên PostgreSQL 16 thật nhưng lại **nổ lỗi đỏ trên H2** (`Unknown data type: "TIMESTAMPTZ"`), buộc phải đổi sang `TIMESTAMP WITH TIME ZONE`!

## 2. Rắc rối thực tế khi chưa có nó
Mở **`src/test/resources/application-test.yml`**, bạn sẽ thấy dòng `jdbc:h2:mem:lms_test;MODE=PostgreSQL`. Dù đã bật chế độ giả lập PostgreSQL, H2 vẫn chỉ dịch được khoảng 85% cú pháp.

Sau này khi bạn thêm các tính năng xịn của PostgreSQL 16 (như `JSONB`, tìm kiếm `pg_trgm`, `ILIKE`, hay `pgvector` cho Spring AI), H2 **hoàn toàn không hỗ trợ** — test chẳng chạy nổi, hoặc tệ hơn là pass trên H2 nhưng sập khi lên production!

## 3. Tại sao rắc rối này lại xảy ra?
Vì **H2** là một database viết bằng Java có bộ xử lý SQL riêng, hoàn toàn khác **PostgreSQL**. Chạy kiểm thử trên database khác loại với database thật lúc nào cũng để lại một khoảng trống rủi ro.

## 4. Ví dụ đời thường để dễ hình dung
- Kiểm thử trên **H2** giống như **tập lái xe trong game giả lập**: nhanh, không cần ra sân, nhưng không bao giờ cảm nhận được ổ gà hay độ dốc thật.
- **Testcontainers** giống như **đưa xe ra sân tập có đúng chiếc xe PostgreSQL 16 thật**: tập xong tự cất xe, chẳng làm ảnh hưởng tới chiếc xe chính bạn đang đi (`spring-course-postgres` ở cổng `5433`)!

> **Giới hạn của phép ẩn dụ:** Muốn ra sân tập thật thì phải mở sẵn **Docker Desktop**. Nếu máy chạy CI không cài Docker, Testcontainers sẽ không bật được container.

## 5. Cách dự án SpringCourseBE giải quyết
Với **Testcontainers 2.0** và nhãn **`@ServiceConnection`** của Spring Boot (tự nối thẳng địa chỉ container vào Spring mà khỏi gõ `DB_URL`):

```java
@TestConfiguration(proxyBeanMethods = false)
public class PostgresTestcontainersConfig {

    @Bean
    @ServiceConnection
    PostgreSQLContainer postgresContainer() {
        return new PostgreSQLContainer(DockerImageName.parse("postgres:16-alpine"));
    }
}
```

Sau đó chỉ cần thêm `@Import(PostgresTestcontainersConfig.class)` vào `AuthControllerIntegrationTest` hoặc `LessonAndProgressIntegrationTest`! Vì máy bạn đã tải sẵn image `postgres:16-alpine` (dùng chung với `docker-compose.yml`), container bật lên chỉ mất tầm 1–2 giây!

## 6. Cách hoạt động từng bước
1. **Bắt đầu chạy `.\mvnw.cmd test`:** Testcontainers tự gọi Docker bật 1 container `postgres:16-alpine` trên một **cổng ngẫu nhiên** (hoàn toàn không đụng cổng `5432` hay `5433`).
2. **`@ServiceConnection` tự điền thông số:** Tự báo cho Spring Boot biết URL, username, password của container tạm đó.
3. **Flyway chạy toàn bộ `V1`–`V25` thật** ngay trên PostgreSQL 16 thật.
4. **Chạy hết 11 bài test xong:** Testcontainers tự động tắt và xóa sạch container tạm, không để lại rác nào!

## 7. Cạm bẫy hay gặp & Cách tránh
Đừng tạo một container PostgreSQL mới riêng cho **từng class test** — như vậy 10 class test sẽ bật 10 database mất rất nhiều thời gian. Hãy dùng chung một `@TestConfiguration` (kết hợp cơ chế tái sử dụng Context của Bài 5.5) để cả bộ test chỉ bật đúng **1 container duy nhất**!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **H2 tiện để kiểm tra nhanh khi chưa có Docker, nhưng Testcontainers 2.0 + `@ServiceConnection` mới đảm bảo test chạy giống hệt PostgreSQL 16 thật trên production mà không chạm vào database cá nhân của bạn.**

À mà bạn có để ý khi chạy `.\mvnw.cmd test` ở dự án này, bài test số 1 mất **~13 giây**, nhưng bài số 2 chỉ mất **0.2 giây** và bài số 3 chỉ mất **0.5 giây** không? Tại sao hai bài sau lại nhanh gấp gần **100 lần**? Câu trả lời nằm ngay ở **Bài 5.5: Tối ưu tốc độ kiểm thử (Context Caching & Pausing)**!',
    key_takeaways = 'H2 tiện và nhanh nhưng không giống PostgreSQL 16 thật 100%|Testcontainers tự bật một container postgres:16-alpine thật trên cổng ngẫu nhiên (không đụng cổng 5432 hay 5433) rồi tự xóa sạch sau khi chạy test|Nhãn @ServiceConnection tự động truyền địa chỉ, tài khoản, mật khẩu của container vào Spring mà không cần viết cấu hình thủ công|Luôn tái sử dụng chung 1 container cho cả bộ test để tiết kiệm thời gian'
WHERE slug = 'testcontainers-2-va-service-connection';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Khi dùng Testcontainers chạy trên máy bạn (nơi cổng `5432` bị Windows chiếm và cổng `5433` là `spring-course-postgres` đang chạy), container kiểm thử có bị đụng cổng không? Vì sao?',
    hint = 'Nhớ cách Testcontainers chọn cổng khi bật container tạm và vai trò của `@ServiceConnection`.',
    answer = 'Hoàn toàn không đụng! Testcontainers tự xin một **cổng ngẫu nhiên còn trống** cho container tạm, và `@ServiceConnection` tự đưa đúng cổng đó vào Spring Boot.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'testcontainers-2-va-service-connection')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Tại sao dự án `SpringCourseBE` vẫn từng gặp lỗi `Unknown data type: "TIMESTAMPTZ"` dù đã cấu hình `MODE=PostgreSQL` cho H2 trong `application-test.yml`?',
    hint = 'H2 có chạy nhân PostgreSQL thật hay chỉ giả lập một phần cú pháp?',
    answer = 'Vì H2 chỉ **giả lập một phần** cú pháp SQL của PostgreSQL chứ không phải PostgreSQL thật. Những khác biệt kiểu này chỉ được bắt trọn 100% khi kiểm thử bằng **Testcontainers PostgreSQL 16**.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'testcontainers-2-va-service-connection')
  AND question_order = 2;

UPDATE lessons
SET title = 'Tối ưu tốc độ kiểm thử: Context Caching và Context Pausing (Spring Framework 7)',
    summary = 'Giải thích vì sao AuthControllerIntegrationTest mất ~13s nhưng CourseControllerIntegrationTest chỉ mất ~0.2s — và cách tránh làm vỡ bộ nhớ đệm kiểm thử.',
    teaching_goal = 'Hiểu cách Spring Test tái sử dụng chung 1 ApplicationContext (Context Caching), nhận diện nguyên nhân làm mất cache và hiểu thêm Context Pausing trên Spring Framework 7.',
    problem_statement = 'Nếu mỗi class test dùng một cấu hình hơi khác nhau hoặc gắn @DirtiesContext bừa bãi, Spring phải khởi động lại từ đầu hàng chục lần khiến CI cực kỳ chậm và tốn RAM.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Lưu đệm ngữ cảnh kiểm thử (Context Caching)** là mẹo cực thông minh của Spring Test: hễ các class test có cấu hình giống hệt nhau, Spring chỉ khởi động toàn bộ ứng dụng **đúng 1 lần đầu**, rồi dùng lại luôn bộ nhớ đó cho các class test sau!

Bạn hãy nhớ lại log kết quả thật khi chạy `.\mvnw.cmd test` trên chính dự án `SpringCourseBE`:
- `AuthControllerIntegrationTest`: **~13.5 giây** (lần đầu khởi động Spring + Flyway `V1`–`V25` + Hibernate).
- `CourseControllerIntegrationTest`: **0.21 giây**!
- `LessonAndProgressIntegrationTest`: **0.54 giây**!

Hai bài sau nhanh hơn bài đầu gần **60 lần** nhờ đúng cơ chế này!

## 2. Rắc rối thực tế khi chưa có nó
Trong các dự án lớn có 50 class test, nếu 10 class gắn `@MockitoBean` khác nhau, 5 class gắn thêm `@TestPropertySource`, và 5 class gắn `@DirtiesContext` (ra lệnh “xóa đi bật lại”), Spring sẽ phải khởi động **hàng chục bản ứng dụng riêng biệt** — làm bộ test chạy chậm gấp nhiều lần và dễ hết RAM (`OutOfMemoryError`)!

## 3. Tại sao rắc rối này lại xảy ra?
Spring quyết định có dùng lại Context cũ hay không bằng cách tạo một **chìa khóa nhận diện (cache key)** ghép từ toàn bộ cấu hình của class test (profile đang bật, các bean giả `@MockitoBean`, thuộc tính ghi đè...). Chỉ cần **lệch đúng 1 chi tiết nhỏ**, chìa khóa khác nhau là Spring buộc phải tạo hẳn một Context mới toanh từ đầu!

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng bạn là thợ làm bánh nướng **3 mẻ bánh cùng đúng 1 công thức**:
- **Context Caching:** Bật lò nóng sẵn **1 lần duy nhất** (tốn 13 giây đầu), rồi cứ thế đẩy lần lượt mẻ 2 (0.2 giây) và mẻ 3 (0.5 giây) vào nướng!
- **Mất cache (cache miss):** Mỗi mẻ lại tắt lò, đợi nguội rồi nhóm lại từ đầu — cực kỳ tốn thời gian và tốn điện!

> **Giới hạn của phép ẩn dụ:** Trong phần mềm, dùng chung lò nướng (Context) thì **nhiệt không làm bẩn bánh** nếu mỗi test giữ dữ liệu sạch sẽ (như dùng email riêng cho từng test trong `LessonAndProgressIntegrationTest`). Nếu test 1 lỡ xóa dữ liệu mà test 2 cần, test 2 có thể bị sai do dùng chung database tạm!

## 5. Cách dự án SpringCourseBE giải quyết
Nhìn cả 3 class kiểm thử thật trong `SpringCourseBE` — tất cả đều gắn **giống hệt nhau từng annotation**:

```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AuthControllerIntegrationTest {
}
```

```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CourseControllerIntegrationTest {
}
```

```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class LessonAndProgressIntegrationTest {
}
```

Vì cả 3 dùng chung đúng 1 chìa khóa cấu hình và **không hề gắn `@DirtiesContext`**, Spring chỉ chạy Flyway `V1`–`V25` và dựng `SecurityFilterChain` **đúng 1 lần duy nhất** cho cả bộ test!

## 6. Cách hoạt động từng bước
1. **Chạy `AuthControllerIntegrationTest`:** Chưa có cache → khởi động Spring Boot + H2 + Flyway (13s) → cất Context vào bộ đệm.
2. **Chạy `CourseControllerIntegrationTest`:** Thấy trùng y hệt cấu hình → lấy ngay Context có sẵn ra chạy (0.2s)!
3. **Chạy `LessonAndProgressIntegrationTest`:** Tiếp tục tái sử dụng đúng Context đó (0.5s)!
4. **Trên Spring Framework 7 (Boot 4.2) — Context Pausing:** Khi có nhiều Context khác nhau nằm chờ trong cache, Spring biết **tạm dừng (`pause`)** các Context chưa dùng ngay (dừng tác vụ nền cho nhẹ RAM) và **đánh thức lại cực nhanh** khi đến lượt!

## 7. Cạm bẫy hay gặp & Cách tránh
- **Tránh lạm dụng `@DirtiesContext`:** Chỉ dùng khi một test thực sự phá hỏng trạng thái toàn cục không thể dọn được.
- **Đừng trộn nhiều `@MockitoBean` khác nhau khắp các `@SpringBootTest`:** Hãy gom mock ở Slice Test (`@WebMvcTest`) để giữ số lượng `@SpringBootTest` Context ở mức tối thiểu (lý tưởng nhất là 1–2 Context cho cả dự án).

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Giữ cấu hình annotation của các `@SpringBootTest` đồng nhất để tận dụng Context Caching giúp cả bộ test chạy nhanh gấp hàng chục lần, và tận dụng Context Pausing ở Spring Boot 4.2 để tiết kiệm RAM.**

Xin chúc mừng bạn đã đi trọn **Mô-đun 5: Kiểm thử tự động**! Giờ ứng dụng của chúng ta đã sạch code, chặt bảo mật, xanh 11/11 test. Bước cuối cùng là đưa `SpringLeaf Cartoon Academy` ra **môi trường vận hành thật (Production)** — xem chuyện gì xảy ra nếu PostgreSQL cổng `5433` đột nhiên tắt ở **Mô-đun 6, Bài 6.1: Actuator, Micrometer & OpenTelemetry**!',
    key_takeaways = 'Spring Test dùng chung 1 ApplicationContext (Context Caching) cho mọi class test có cấu hình giống hệt nhau|Nhờ cache hit, test thứ 2 và 3 trong SpringCourseBE chỉ mất ~0.2s – 0.5s thay vì 13s|Thay đổi @ActiveProfiles, thêm @MockitoBean khác nhau hoặc gắn @DirtiesContext sẽ làm tạo thêm Context mới nặng RAM|Context Pausing trong Spring Framework 7 tạm dừng các Context chưa dùng đến để tiết kiệm tài nguyên mà không phải xóa đi khởi động lại'
WHERE slug = 'toi-uu-toc-do-test-context-caching-pausing';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu bạn thêm `@MockitoBean private CourseService courseService;` vào RIÊNG `CourseControllerIntegrationTest.java` (trong khi 2 class test kia vẫn dùng bean thật), thời gian chạy `.\mvnw.cmd test` sẽ thay đổi thế nào?',
    hint = 'Nhớ xem thêm một `@MockitoBean` có làm đổi chìa khóa nhận diện (cache key) của Context hay không.',
    answer = 'Chạy **chậm hơn rõ rệt (~gấp đôi thời gian khởi động)**! Vì `CourseControllerIntegrationTest` không còn trùng cache key với 2 class kia nữa, nên Spring buộc phải khởi động thêm **1 `ApplicationContext` mới riêng biệt**.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'toi-uu-toc-do-test-context-caching-pausing')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Khi các bài test dùng chung 1 `ApplicationContext` và 1 database H2 trong bộ nhớ, bạn nên lưu ý điều gì về dữ liệu test (như email khi đăng ký user)?',
    hint = 'Xem cách `AuthControllerIntegrationTest` và `LessonAndProgressIntegrationTest` đặt tên email khác nhau.',
    answer = 'Mỗi test nên dùng dữ liệu **riêng biệt không đụng nhau** (ví dụ `auth-flow@...`, `lesson-detail@...`, `lesson-progress@...`) để test trước không vô tình làm fail test sau vì lỗi trùng email `409`!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'toi-uu-toc-do-test-context-caching-pausing')
  AND question_order = 2;
