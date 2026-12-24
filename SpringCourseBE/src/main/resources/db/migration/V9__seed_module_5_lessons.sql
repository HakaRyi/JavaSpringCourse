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
    (SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'),
    'tu-duy-test-pyramid-va-junit-6',
    1,
    'Tư duy Test Pyramid và kiểm thử nền tảng trên JUnit 6 (Spring Boot 4.2)',
    'Hiểu vì sao kiểm thử thủ công không thể mở rộng, cân bằng Unit/Slice/Integration test và chuyển sang JUnit 6 (loại bỏ hoàn toàn JUnit 4).',
    55,
    'Xây dựng chiến lược kiểm thử thực dụng theo kim tự tháp kiểm thử và nắm các điểm bắt buộc của JUnit 6 trên Spring Boot 4.2.',
    'Mỗi lần sửa 5 dòng code hoặc nâng cấp bản vá Spring Boot 4.2.x đều phải tự bấm Postman kiểm tra 30 API, dễ bỏ sót lỗi hồi quy âm thầm.',
    '## 1. Mục tiêu

Chúng ta muốn mỗi khi chỉnh sửa một hàm nghiệp vụ, viết thêm migration mới hoặc nâng cấp bản vá Spring Boot 4.2.x, chỉ cần một lệnh duy nhất là xác minh được toàn bộ luồng quan trọng vẫn chạy đúng trong vài chục giây.

## 2. Chướng ngại đầu tiên

Hai thái cực sai lầm rất hay gặp:

- **Chỉ bấm tay qua Postman/Swagger**: bỏ sót trường hợp biên và không dám tái cấu trúc mã nguồn vì sợ làm vỡ tính năng cũ.
- **Viết toàn bộ test bằng `@SpringBootTest`**: mỗi bài test nhỏ lại khởi động cả Spring Context, Hibernate và kết nối database, khiến bộ test 200 bài chạy mất 15 phút — lập trình viên ngại chạy test ở máy local!

Ngoài ra, khi nâng cấp lên **Spring Boot 4.2**, nhiều dự án cũ dùng import JUnit 4 (`org.junit.Test`, `@RunWith`) sẽ **gãy hoàn toàn** vì JUnit 4 đã bị loại bỏ khỏi hệ sinh thái kiểm thử mặc định.

## 3. Tại sao điều đó xảy ra?

Kiểm thử tự động luôn có sự đánh đổi giữa **tốc độ phản hồi** và **mức độ sát thực tế**. Không có một loại test nào giỏi cả hai cùng lúc: Unit Test thuần Java siêu nhanh (vài mili-giây) nhưng không kiểm tra được câu SQL thật; Integration Test chạy container database rất sát production nhưng tốn vài giây để khởi động.

## 4. Tìm ra giải pháp

Áp dụng mô hình **Kim tự tháp kiểm thử (Test Pyramid)** kết hợp **JUnit 6** (chuẩn bắt buộc trên Spring Boot 4.2):

- **Đáy lớn — Unit Test (JUnit 6 + Mockito thuần, KHÔNG bật Spring)**: kiểm tra mọi nhánh logic nghiệp vụ, ngoại lệ, tính toán biên.
- **Tầng giữa — Slice Test (`@WebMvcTest`, `@DataJpaTest`)**: kiểm tra cô lập riêng tầng HTTP hoặc riêng câu truy vấn JPA.
- **Đỉnh nhỏ — Integration Test (`@SpringBootTest` + `RestTestClient` + Testcontainers 2.0)**: kiểm tra các luồng đầu-cuối (end-to-end) đi xuyên suốt thật qua PostgreSQL.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng việc kiểm tra chất lượng một chiếc ô tô. Bạn không cần lần nào cũng đưa xe ra đường cao tốc chạy thử 200 km (**Integration Test**) chỉ để xem bóng đèn xi-nhan có sáng không. Bạn kiểm tra từng bo mạch trên bàn kỹ thuật (**Unit Test**), kiểm tra từng cụm phanh/đèn (**Slice Test**), rồi chỉ mang những chiếc hoàn chỉnh ra chạy thử trên đường đua thật (**Integration Test**).

*Giới hạn của phép ví von*: Nếu bạn dồn 100% test vào bo mạch rời mà không hề chạy thử trên đường thật, xe vẫn có thể hỏng ở chỗ lắp ghép (như sai tên cột SQL, sai filter bảo mật, lệch JSON serialization). Kim tự tháp chỉ hiệu quả khi có đủ cả ba tầng.

**Before** (Unit Test cũ dùng JUnit 4 đã bị loại bỏ trên Spring Boot 4.2 và lạm dụng `@SpringBootTest`):

```java
@RunWith(SpringRunner.class)
@SpringBootTest
public class LegacyEnrollmentTest {
    @Test
    public void rejectsDuplicateEmail() {
    }
}
```

**After** (JUnit 6 thuần, khởi tạo trực tiếp qua Constructor Injection — chạy xong trong vài mili-giây):

```java
class EnrollmentServiceTest {

    @Test
    void rejectsWhenCourseIsUnpublished() {
        FakeEnrollmentRepository repo = new FakeEnrollmentRepository();
        EnrollmentService service = new EnrollmentService(repo);

        assertThatThrownBy(() -> service.enroll("an@example.com", "draft-course"))
                .isInstanceOf(IllegalStateException.class);
    }
}
```

Chú ý: không có annotation `@SpringBootTest`, không khởi động Tomcat hay Hibernate — nhưng nếu nhờ Bài 1 (Mô-đun 1) bạn đã dùng Constructor Injection thì test viết tự nhiên như code Java thuần.

## 6. Chướng ngại tiếp theo

Unit test đã siêu nhanh cho `Service`. Nhưng làm sao kiểm chứng rằng `@RestController` thực sự ánh xạ đúng URL `/api/v1/courses`, kiểm tra đúng `@Valid`, trả đúng JSON `ProblemDetail` mà **vẫn không phải kéo theo database PostgreSQL thật**?

## 7. Tiến hóa giải pháp

Trong **Spring Boot 4.2**, cấu trúc starter kiểm thử cũng được chia module rõ ràng hơn so với Boot 3.x (`spring-boot-starter-test`, các module test theo từng công nghệ như webmvc-test hoặc data-jpa-test). Luôn đối chiếu tài liệu Spring Boot 4 Testing Docs và hướng dẫn của Philip Riecks (rieckpil.de) để giữ đúng tọa độ dependency mới nhất.

## 8. Bức tranh toàn cảnh

Kim tự tháp kiểm thử giúp bạn cân bằng tốc độ và độ tin cậy, còn **Constructor Injection** từ Mô-đun 1 chính là chìa khóa làm Unit Test thuần Java trên JUnit 6 trở nên nhẹ nhàng. Bài học tiếp theo đi vào tầng giữa của kim tự tháp: **Slice Testing và `@MockitoBean` (thay thế `@MockBean`)**.',
    'Spring Boot 4.2 yêu cầu JUnit 6 và loại bỏ hoàn toàn JUnit 4.|Áp dụng Test Pyramid: nhiều Unit Test nhanh, vừa đủ Slice Test và ít Integration Test sát production.|Nhờ Constructor Injection, Unit Test thuần Java chạy trong vài mili-giây mà không cần bật Spring Context.|Không thay thế hoàn toàn Integration Test bằng mock vì dễ bỏ sót lỗi SQL và bảo mật.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'),
    'slice-testing-va-mockito-bean',
    2,
    'Slice Testing và @MockitoBean (thay thế @MockBean trong Spring Boot 4.2)',
    'Kiểm tra cô lập tầng Web MVC và tầng JPA bằng test slice và cập nhật từ @MockBean cũ sang @MockitoBean chuẩn Spring Framework 7.',
    50,
    'Sử dụng đúng test slice (@WebMvcTest, @DataJpaTest) và thay thế @MockBean/@SpyBean bằng @MockitoBean/@MockitoSpyBean.',
    'Dùng @MockBean từ các bài blog Spring Boot 3.2 trở về trước bị lỗi biên dịch hoặc deprecated trên Spring Boot 4.2.',
    '## 1. Mục tiêu

Chúng ta muốn kiểm tra riêng toàn bộ hợp đồng HTTP của `CourseController` (định tuyến URL, đọc query param, validate DTO `@Valid`, chuyển đổi JSON Jackson 3, xử lý `ProblemDetail` 400/404) mà **không phải khởi động JPA, Flyway hay kết nối PostgreSQL**.

## 2. Chướng ngại đầu tiên

Nếu chạy `@SpringBootTest` chỉ để test xem `POST /api/v1/students` thiếu trường `email` có trả HTTP 400 không, Spring phải khởi tạo hàng trăm Bean không liên quan đến Controller. Khi cố áp dụng Slice Test từ tài liệu cũ, lập trình viên lại gõ `@MockBean` (gói `org.springframework.boot.test.mock.mockito`) — vốn đã bị thay thế và loại bỏ trên thế hệ Spring Boot 4.x!

## 3. Tại sao điều đó xảy ra?

Ở Spring Boot 3.x cũ, `@MockBean` là cơ chế riêng của Spring Boot. Từ Spring Framework 6.2/7 và Spring Boot 4.0–4.2, đội ngũ Spring đưa khả năng thay thế Bean bằng mock trực tiếp vào **Spring TestContext Framework cốt lõi** (`org.springframework.test.context.bean.override.mockito`), giúp chuẩn hóa và thống nhất cách ghi đè Bean trong toàn hệ sinh thái.

## 4. Tìm ra giải pháp

- Dùng **Test Slice** để chỉ nạp đúng một lát cắt của `ApplicationContext` (ví dụ **`@WebMvcTest(CourseController.class)`** chỉ bật tầng web MVC, bỏ qua JPA/DataSource).
- Dùng **`@MockitoBean`** thay cho `@MockBean` (và `@MockitoSpyBean` thay cho `@SpyBean`) để cung cấp bản giả của `CourseService` vào lát cắt `ApplicationContext`.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy hình dung **một buổi tập duyệt kịch bản sân khấu theo từng tổ**. Tổ ánh sáng và lễ tân (`@WebMvcTest`) không cần đợi đội đầu bếp thật nấu xong bữa tiệc (`DataSource` + PostgreSQL) mới tập thử lời thoại chào khách; họ chỉ cần một khay đồ ăn giả (`@MockitoBean CourseService`) có kịch bản phản hồi sẵn để kiểm tra xem lễ tân có phản ứng đúng khi khách hỏi món hết hàng (404) hay gọi sai thực đơn (400) hay không.

*Giới hạn của phép ví von*: Dù buổi tập lễ tân thành công 100%, bạn vẫn **chưa** kiểm chứng được bếp thật có nấu đúng món không (câu query JPQL có đúng cú pháp SQL PostgreSQL không). Phần đó cần `@DataJpaTest` hoặc Integration Test với Testcontainers ở bài 4.

**Before** (`@MockBean` kiểu Spring Boot 3.0–3.3 cũ):

```java
@WebMvcTest(CourseController.class)
class LegacyCourseWebTest {
    @MockBean
    private CourseService courseService;
}
```

**After** (`@MockitoBean` chuẩn Spring Boot 4.2 / Spring Framework 7):

```java
@WebMvcTest(CourseController.class)
class CourseWebSliceTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private CourseService courseService;

    @Test
    void returnsNotFoundProblemWhenSlugMissing() throws Exception {
        when(courseService.getCourseBySlug("khong-ton-tai"))
                .thenThrow(new ResourceNotFoundException("Khong tim thay"));

        mockMvc.perform(get("/api/v1/courses/khong-ton-tai"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.detail").value("Khong tim thay"));
    }
}
```

Vì `@WebMvcTest` chỉ nạp Controller, `GlobalProblemHandler`, Filter bảo mật và Jackson 3, bài test khởi động nhanh hơn hẳn `@SpringBootTest`.

## 6. Chướng ngại tiếp theo

Một khó chịu lâu năm trong kiểm thử Spring là **sự phân mảnh công cụ gọi HTTP**: test slice dùng `MockMvc`, còn test tích hợp chạy web container thật lại phải chuyển sang `TestRestTemplate` với cú pháp khác hẳn!

## 7. Tiến hóa giải pháp

Khi viết nhiều bài test `@WebMvcTest`, hãy cẩn thận không gắn `@MockitoBean` khác nhau bừa bãi trên từng class test con — mỗi tổ hợp `@MockitoBean` mới sẽ buộc Spring tạo một `ApplicationContext` riêng (chúng ta sẽ học tối ưu Context Caching & Context Pausing ở Bài 5 của Mô-đun này).

## 8. Bức tranh toàn cảnh

Slice Test giúp bạn kiểm chứng sắc nét từng tầng (Web, JSON, Validation, ProblemDetail) với chi phí thấp nhờ `@MockitoBean`. Bài học tiếp theo giới thiệu công cụ hợp nhất trải nghiệm kiểm thử HTTP trên Spring Boot 4.2: **`RestTestClient`**.',
    'Thay thế hoàn toàn @MockBean/@SpyBean bằng @MockitoBean/@MockitoSpyBean trong Spring Boot 4.2.|@WebMvcTest chỉ nạp lát cắt web MVC, nhanh hơn nhiều so với @SpringBootTest.|Dùng slice test để xác minh routing, Jackson 3 JSON, Jakarta Validation và ProblemDetail.|Tránh lạm dụng mock khác nhau quá nhiều làm phình số lượng ApplicationContext cache.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'),
    'rest-test-client-trong-spring-boot-4',
    3,
    'Hợp nhất kiểm thử HTTP bằng RestTestClient trong Spring Boot 4.2',
    'Chấm dứt cảnh phải nhớ 2 API test khác nhau giữa MockMvc và TestRestTemplate nhờ RestTestClient thống nhất.',
    50,
    'Hiểu cách sử dụng RestTestClient cho cả mock environment lẫn embedded server thật trên Spring Boot 4.2.',
    'Lập trình viên phải viết MockMvc cho slice test và chuyển sang TestRestTemplate/WebTestClient cho test server thật với cú pháp rời rạc.',
    '## 1. Mục tiêu

Chúng ta muốn có **một cú pháp fluent duy nhất, dễ đọc và an toàn kiểu** để kiểm thử cả các API chạy trong môi trường giả lập (không mở port mạng) lẫn các API chạy thật trên Tomcat nhúng (`RANDOM_PORT`).

## 2. Chướng ngại đầu tiên

Trong Spring Boot 3.x cũ, một dự án thường tồn tại song song ba cách viết test HTTP:

- `MockMvc`: cú pháp `andExpect(jsonPath(...))` theo kiểu chuỗi khó tái sử dụng.
- `TestRestTemplate`: trả về `ResponseEntity`, API cũ kế thừa `RestTemplate` dài dòng.
- `WebTestClient`: cú pháp đẹp nhất nhưng lại buộc dự án MVC phải kéo theo dependency của WebFlux.

## 3. Tại sao điều đó xảy ra?

Vì các lớp công cụ kiểm thử ra đời ở những giai đoạn lịch sử khác nhau (Spring MVC cổ điển, Spring Boot đời đầu, Spring WebFlux). Mỗi công cụ giải quyết đúng nhu cầu thời điểm nó xuất hiện nhưng khiến người mới phải học tới ba kiểu assertion HTTP khác nhau.

## 4. Tìm ra giải pháp

**Spring Boot 4.2 và Spring Framework 7** giới thiệu **`RestTestClient`**: một HTTP test client thống nhất có cú pháp chuỗi (fluent API) hiện đại, gọn nhẹ như `WebTestClient` nhưng **dành trực tiếp cho ứng dụng đồng bộ** mà không cần kéo WebFlux, chạy mượt với cả `MockMvc` lẫn server thật ở `RANDOM_PORT` (`@AutoConfigureRestTestClient`).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem `RestTestClient` như **bộ điều khiển từ xa đa năng** cho tivi và máy chiếu trong phòng họp. Dù tín hiệu đi qua dây cáp giả lập nội bộ (`MockMvc`) hay sóng thật qua cổng mạng (`RANDOM_PORT`), bạn vẫn bấm đúng **một bộ nút quen thuộc** (`get().uri(...)`, `.exchange()`, `.expectStatus()`, `.expectBody(...)`).

*Giới hạn của phép ví von*: Khi gắn `RestTestClient` vào `MockMvc` (mock environment), request không thực sự đi qua TCP socket của Tomcat — các vấn đề đặc thù ở mức mạng hoặc filter của servlet container thật vẫn cần ít nhất một vài bài test với `WebEnvironment.RANDOM_PORT`.

**Before** (`TestRestTemplate` dài dòng kiểu Spring Boot 3.x cũ):

```java
ResponseEntity<String> res = restTemplate.getForEntity("/api/v1/courses", String.class);
assertThat(res.getStatusCode()).isEqualTo(HttpStatus.OK);
assertThat(res.getBody()).contains("module-1");
```

**After** (`RestTestClient` thống nhất trên Spring Boot 4.2):

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureRestTestClient
class CourseApiTest {

    @Autowired
    private RestTestClient restTestClient;

    @Test
    void listsSeededModules() {
        restTestClient.get()
                .uri("/api/v1/courses")
                .exchange()
                .expectStatus().isOk()
                .expectBody()
                .jsonPath("$.success").isEqualTo(true)
                .jsonPath("$.data.length()").isEqualTo(6);
    }
}
```

Bạn có thể chuyển đổi kiểu trả về trực tiếp (`.expectBody(CourseDetailResponse.class)`) để kiểm tra an toàn kiểu bằng AssertJ thay vì chỉ so chuỗi JSON.

## 6. Chướng ngại tiếp theo

Công cụ gửi HTTP test đã cực kỳ đẹp. Nhưng bài test tích hợp của bạn vẫn đang chạy trên **H2 in-memory**! Bạn đã từng gặp lỗi `TIMESTAMPTZ` hoặc toán tử `JSONB` / `ILIKE` / `pg_trgm` chạy xanh ở H2 nhưng **nổ ngay khi triển khai lên PostgreSQL 16 thật** chưa?

## 7. Tiến hóa giải pháp

Khi viết bài kiểm thử tích hợp cho API có bảo mật, luôn bổ sung cả **test kịch bản bị từ chối** (401 khi không có token, 403 khi học viên cố xóa khóa học) bên cạnh luồng thành công 200 — đôi khi lỗi bảo mật chỉ bị phát hiện qua bài test phủ định này.

## 8. Bức tranh toàn cảnh

`RestTestClient` hợp nhất toàn bộ cách kiểm thử HTTP trên Spring Boot 4.2 với một cú pháp duy nhất dễ đọc và không cần WebFlux. Bước tiếp theo, chúng ta loại bỏ rủi ro sai lệch giữa database test và production bằng **Testcontainers 2.0 và `@ServiceConnection`**.',
    'RestTestClient hợp nhất trải nghiệm test HTTP giữa MockMvc và server thật RANDOM_PORT trên Spring Boot 4.2.|Không cần kéo dependency WebFlux để có cú pháp fluent test HTTP hiện đại.|Dùng cả test phủ định (400, 401, 403, 404) chứ không chỉ luồng 200 OK.|Cần kết hợp với Testcontainers khi kiểm thử tính năng đặc thù của PostgreSQL thật.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'),
    'testcontainers-2-va-service-connection',
    4,
    'Kiểm thử với PostgreSQL thật bằng Testcontainers 2.0 và @ServiceConnection',
    'Loại bỏ sai lệch giữa H2 và PostgreSQL bằng container thật, cập nhật tọa độ artifact Testcontainers 2.0 và giảm cấu hình nhờ @ServiceConnection.',
    60,
    'Thiết lập Testcontainers 2.0 + @ServiceConnection để chạy Flyway và JPA tests trên PostgreSQL 16 thật ngay trong CI và local.',
    'Nhiều lỗi cú pháp SQL PostgreSQL, kiểu dữ liệu đặc thù hoặc migration Flyway lọt qua bộ test H2 xanh rì rồi mới sập trên production.',
    '## 1. Mục tiêu

Chúng ta muốn bộ kiểm thử tích hợp (migration Flyway, ràng buộc `CHECK`, index, câu query Native SQL, cơ chế khóa `@Version`) chạy trên **chính phiên bản PostgreSQL 16 giống hệt production** — tự khởi động khi chạy test và tự dọn dẹp sạch sau khi chạy xong, không cần cài sẵn database thủ công trên máy CI.

## 2. Chướng ngại đầu tiên

Chạy test với H2 in-memory tuy nhanh nhưng mang theo sự **giả tạo nguy hiểm**:

- H2 không hiểu hết kiểu dữ liệu hoặc cú pháp PostgreSQL (ví dụ `TIMESTAMPTZ`, `JSONB`, `ON CONFLICT`, `ILIKE`, `pg_trgm`).
- Những tệp migration Flyway xanh trên H2 vẫn có thể văng lỗi trên PostgreSQL thật.
- Trước đây, việc cấu hình Testcontainers 1.x lại phải viết nhiều dòng `@DynamicPropertySource` nối URL/username/password thủ công, và trên **Testcontainers 2.0** (đi kèm Spring Boot 4.2), **61 artifact đã đổi tên với tiền tố `testcontainers-`** (đồng thời bỏ hỗ trợ JUnit 4)!

## 3. Tại sao điều đó xảy ra?

H2 là một hệ quản trị cơ sở dữ liệu Java hoàn toàn khác với PostgreSQL; chế độ `MODE=PostgreSQL` chỉ mô phỏng được một tập con bề mặt. Mặt khác, Testcontainers 2.0 dọn sạch di sản JUnit 4 và thống nhất quy ước đặt tên artifact cho rõ ràng (ví dụ `testcontainers-postgresql`, `testcontainers-junit-jupiter`).

## 4. Tìm ra giải pháp

Kết hợp hai tính năng chuẩn 2026:

1. **Testcontainers 2.0**: khai báo container PostgreSQL dùng chính Docker image `postgres:16-alpine` của dự án (với tọa độ dependency mới có tiền tố `testcontainers-` trên Spring Boot 4.2).
2. **`@ServiceConnection`**: thay thế hoàn toàn khối `@DynamicPropertySource` lặp đi lặp lại. Spring Boot tự đọc host, port ngẫu nhiên, database, username, password từ container đang chạy và tự tiêm vào `DataSource`!

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem việc test bằng H2 giống như **tập lái tàu thủy trong bể bơi nhựa** — mặt nước không có sóng và bờ rất ngắn. Testcontainers 2.0 giống như **hồ thử nghiệm thu nhỏ dùng đúng nước biển và động cơ thật**. Còn `@ServiceConnection` là hệ thống tự cắm ống nhiên liệu và đồng hồ đo ngay khi tàu thả xuống nước — bạn không cần tự cầm thước đo xem container vừa mở cổng số mấy.

*Giới hạn của phép ví von*: Chạy Testcontainers đòi hỏi môi trường local hoặc CI **phải có Docker daemon** đang hoạt động, và lần chạy đầu tiên mất thêm vài giây kéo image và khởi động container (vì vậy hãy dùng `Testcontainers` cho tầng đỉnh Integration Test và giữ Unit Test thuần ở tầng đáy!).

**Before** (tọa độ artifact 1.x + `@DynamicPropertySource` dài dòng):

```java
@DynamicPropertySource
static void configureProps(DynamicPropertyRegistry registry) {
    registry.add("spring.datasource.url", postgres::getJdbcUrl);
    registry.add("spring.datasource.username", postgres::getUsername);
    registry.add("spring.datasource.password", postgres::getPassword);
}
```

**After** (Testcontainers 2.0 với `@ServiceConnection` cực gọn):

```java
@TestConfiguration(proxyBeanMethods = false)
public class PostgresContainerConfig {

    @Bean
    @ServiceConnection
    PostgreSQLContainer postgresContainer() {
        return new PostgreSQLContainer("postgres:16-alpine");
    }
}
```

```java
@SpringBootTest
@Import(PostgresContainerConfig.class)
class FlywayPostgresIntegrationTest {

    @Autowired
    private CourseRepository courseRepository;

    @Test
    void appliesAllMigrationsOnRealPostgres() {
        assertThat(courseRepository.count()).isEqualTo(6);
    }
}
```

Chú ý: bằng cách dùng chung một cấu hình `PostgresContainerConfig` (Singleton Container pattern), toàn bộ class integration test chỉ khởi động **duy nhất một container PostgreSQL** thay vì bật/tắt liên tục.

## 6. Chướng ngại tiếp theo

Tới đây độ tin cậy của bộ kiểm thử đã tiệm cận production! Nhưng khi số lớp test tăng lên 50–100 class, một vấn đề mới lại xuất hiện: **tổng thời gian chạy test kéo dài dần và bộ nhớ RAM trên CI tăng vọt**.

## 7. Tiến hóa giải pháp

Trong **Maven (`pom.xml`)** với Spring Boot 4.2, hãy kiểm tra kỹ tọa độ Testcontainers 2.0 (`org.testcontainers:testcontainers-postgresql`, `org.testcontainers:testcontainers-junit-jupiter`, `org.springframework.boot:spring-boot-testcontainers`). Trên thực tế nhóm có thể gắn Spring Boot `Testcontainers` cả vào chạy local (`mvn spring-boot:test-run`) để dev không cần tự bật `docker-compose.yml`.

## 8. Bức tranh toàn cảnh

Từ giờ bạn hoàn toàn an tâm rằng mọi câu query JPA, ràng buộc PostgreSQL và tệp Flyway đã được kiểm chứng trên **database thật**. Bài cuối của Mô-đun 5 sẽ chỉ ra cách **tăng tốc bộ test bằng Context Caching và Context Pausing tự động của Spring Boot 4.2**.',
    'Testcontainers 2.0 đổi tên 61 artifact với tiền tố testcontainers- và loại bỏ hỗ trợ JUnit 4.|@ServiceConnection thay thế @DynamicPropertySource, tự động cấu hình DataSource từ container.|H2 MODE=PostgreSQL chỉ mô phỏng một phần; luôn chạy integration test quan trọng trên PostgreSQL thật.|Tái sử dụng một container PostgreSQL chung (Singleton Container) để tiết kiệm thời gian khởi động.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-5-kiem-thu-tu-dong-hien-dai'),
    'toi-uu-toc-do-test-context-caching-pausing',
    5,
    'Tối ưu tốc độ kiểm thử: Context Caching và Context Pausing (Spring Framework 7)',
    'Chẩn đoán vì sao Spring liên tục khởi động lại ApplicationContext khi chạy test và tận dụng tính năng Context Pausing mới.',
    50,
    'Hiểu cơ chế khóa cache của Spring TestContext để giảm mạnh thời gian chạy CI và hiểu vai trò của Context Pausing.',
    'Một bộ test chỉ có 40 class nhưng Spring Boot lại in banner khởi động tới 18 lần, ngốn hàng GB RAM và chạy chậm gấp 5 lần bình thường.',
    '## 1. Mục tiêu

Chúng ta muốn bộ kiểm thử gồm hàng chục class (Unit, Slice, Integration với Testcontainers) chạy nhanh, ổn định và tiết kiệm bộ nhớ RAM trên cả máy cá nhân lẫn GitHub Actions CI — để mỗi Pull Request nhận phản hồi xanh/đỏ trong chưa đầy 1 phút.

## 2. Chướng ngại đầu tiên

Bạn nhìn log chạy `./mvnw test` và thấy **logo ASCII của Spring Boot hiện ra lặp đi lặp lại 15 lần** dù tất cả đều là `@SpringBootTest`! Thời gian chạy CI từ 40 giây phình lên 5 phút, thỉnh thoảng còn bị tắt đột ngột do hết bộ nhớ RAM (OOMKilled).

## 3. Tại sao điều đó xảy ra?

Spring TestContext Framework có cơ chế **Context Caching** để tái sử dụng lại `ApplicationContext` đã khởi động giữa các class test. Tuy nhiên, nó chỉ tái sử dụng khi **tất cả cấu hình tạo nên khóa cache giống hệt nhau**: `@ActiveProfiles`, `@TestPropertySource`, danh sách `@MockitoBean`, `@Import`, `@DirtiesContext`... Chỉ cần class A mock thêm 1 Bean hay đổi 1 dòng property so với class B, Spring buộc phải khởi động **một `ApplicationContext` mới toanh** (và giữ cả cái cũ trong cache, ngốn RAM)!

## 4. Tìm ra giải pháp

- **Chuẩn hóa cấu hình test chung**: tạo một lớp cơ sở (`AbstractIntegrationTest`) dùng chung `@SpringBootTest`, `@ActiveProfiles`, `@Import(PostgresContainerConfig.class)` và hạn chế tối đa `@DirtiesContext`.
- **Tận dụng Context Pausing tự động (Spring Framework 7 / Spring Boot 4.2)**: khi một `ApplicationContext` nằm trong cache tạm thời chưa được class test hiện tại dùng tới, framework tự **tạm dừng (pause)** các background task/lifecycle bean không cần thiết để giải phóng tài nguyên và chỉ bật lại (resume) khi cần — giảm tranh chấp tài nguyên nền giữa nhiều context.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng **Context Caching như giữ lại các bàn làm việc đã bày sẵn đồ nghề**. Nếu cả 10 bài test dùng chung một bộ đồ nghề tiêu chuẩn, bạn chỉ mất **5 giây bày bàn lần đầu** rồi dùng lại cho 9 bài sau. Nhưng nếu mỗi bài test tự đòi thay một cái ghế khác (`@MockitoBean` riêng, profile riêng), đội phục vụ phải bày ra **10 căn phòng hoàn toàn khác nhau**. `Context Pausing` giúp tắt đèn và tạm dừng máy móc ở những phòng đang không có ai làm việc!

*Giới hạn của phép ví von*: Nếu một bài test làm **bẩn dữ liệu thật trong PostgreSQL** mà không dọn sạch (hoặc đặt sai cờ `@DirtiesContext`), dù Spring giữ nguyên `ApplicationContext` nhanh đến đâu thì bài test chạy sau vẫn sẽ thất bại bất ngờ (flaky test).

**Before** (mỗi class test gắn cấu hình hơi khác nhau → tạo nhiều context rời rạc):

```java
@SpringBootTest(properties = "app.feature-a=true")
class FeatureATest {
}

@SpringBootTest(properties = "app.feature-b=true")
class FeatureBTest {
}
```

**After** (gom chung vào một lớp base để đạt tỷ lệ trúng cache tối đa):

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureRestTestClient
@Import(PostgresContainerConfig.class)
@ActiveProfiles("test")
public abstract class BaseIntegrationTest {
}
```

Bạn có thể bật mức log `DEBUG` cho `org.springframework.test.context.cache` để xem chính xác số lần `hit` (tái sử dụng) và `miss` (tạo mới), kèm lý do khóa cache bị lệch.

## 6. Chướng ngại tiếp theo

Lưới an toàn kiểm thử đã hoàn chỉnh và chạy nhanh trong CI. Chúc mừng bạn: đến đây chúng ta có thể viết code, bảo mật và kiểm thử ứng dụng vững chắc! Nhưng khi tệp JAR thật sự chạy trên máy chủ **production** lúc 2 giờ sáng với hàng nghìn người dùng đồng thời — làm sao ta biết **API nào đang chậm, lỗi ở câu SQL hay Redis, và làm sao đóng gói triển khai thật nhẹ và khởi động thật nhanh**?

## 7. Tiến hóa giải pháp

Trong pipeline GitHub Actions CI chuẩn 2026 (theo lộ trình 5 bước của tài liệu nghiên cứu), hãy thiết lập chạy tự động toàn bộ bộ test **JUnit 6 + Testcontainers 2.0** mỗi khi có Pull Request mới và định kỳ hàng tháng khi Spring Boot phát hành bản vá (4.2.2, 4.2.3) để phát hiện sớm mọi lỗi hồi quy.

## 8. Bức tranh toàn cảnh

Khép lại **Mô-đun 5**, bộ kỹ năng kiểm thử tự động hiện đại đã trọn vẹn: Unit Test siêu nhanh trên JUnit 6, Slice Test gọn nhẹ với `@MockitoBean`, cú pháp HTTP nhất quán bằng `RestTestClient`, database thật qua Testcontainers 2.0 + `@ServiceConnection`, và tối ưu tốc độ CI nhờ Context Caching & Context Pausing. Giờ chúng ta bước vào chặng về đích: **Mô-đun 6: Production, Vận hành & Mở rộng**.',
    'Mỗi tổ hợp cấu hình khác nhau (property, profile, @MockitoBean) tạo ra một ApplicationContext mới trong cache.|Tạo lớp BaseIntegrationTest dùng chung để tối đa hóa Context Caching và tránh lạm dụng @DirtiesContext.|Spring Framework 7 / Boot 4.2 hỗ trợ tự động Context Pausing giảm tài nguyên khi nhiều context nằm trong cache.|Bật debug log org.springframework.test.context.cache để chẩn đoán số lần cache hit/miss.',
    TRUE
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer) VALUES
(
    (SELECT id FROM lessons WHERE slug = 'tu-duy-test-pyramid-va-junit-6'),
    1,
    'REFLECTION',
    'Nếu một dự án chỉ toàn Unit Test dùng mock mà không có bất kỳ Integration Test nào, loại lỗi thực tế nào rất dễ lọt lên production?',
    'Nghĩ tới những thành phần bị thay thế bởi mock (database, filter bảo mật, SQL, JSON).',
    'Các lỗi ghép nối giữa các tầng sẽ bị che khuất: câu JPQL/SQL sai cú pháp PostgreSQL, migration Flyway lỗi, cấu hình SecurityFilterChain chặn nhầm URL, hoặc sai mapping JSON giữa Controller và Client.'
),
(
    (SELECT id FROM lessons WHERE slug = 'tu-duy-test-pyramid-va-junit-6'),
    2,
    'DEBUGGING',
    'Khi chuyển một class test cũ sang Spring Boot 4.2, trình biên dịch báo không tìm thấy org.junit.Test và org.junit.runner.RunWith. Cần chuyển sang API nào?',
    'Nhớ lại phiên bản JUnit bắt buộc trên Spring Boot 4.2.',
    'Spring Boot 4.2 loại bỏ hoàn toàn JUnit 4 và yêu cầu JUnit 6 (gói org.junit.jupiter.api.Test, bỏ @RunWith và dùng @ExtendWith khi cần extension).'
),
(
    (SELECT id FROM lessons WHERE slug = 'slice-testing-va-mockito-bean'),
    1,
    'DEBUGGING',
    'Trong bài test @WebMvcTest(CourseController.class), ứng dụng báo lỗi không tìm thấy Bean CourseService nên không khởi động được slice context. Annotation nào của Spring Boot 4.2 cần dùng để thay thế @MockBean cũ?',
    'Nhớ tên annotation mới thuộc org.springframework.test.context.bean.override.mockito.',
    'Dùng @MockitoBean (thay thế hoàn toàn cho @MockBean đã bị loại bỏ trong Spring Boot 4.x) lên trường private CourseService courseService; trong class test.'
),
(
    (SELECT id FROM lessons WHERE slug = 'slice-testing-va-mockito-bean'),
    2,
    'PREDICTION',
    'Khi chạy @WebMvcTest(CourseController.class), Hibernate và kết nối PostgreSQL có được khởi động không?',
    'Nhớ lại mục đích cô lập của test slice.',
    'Không! @WebMvcTest chỉ nạp lát cắt web (Controller, Filter, ControllerAdvice, HttpMessageConverter), bỏ qua Repository, Service, JPA và DataSource để chạy thật nhanh.'
),
(
    (SELECT id FROM lessons WHERE slug = 'rest-test-client-trong-spring-boot-4'),
    1,
    'REFLECTION',
    'Ưu điểm lớn nhất của RestTestClient trên Spring Boot 4.2 so với việc dùng song song MockMvc và TestRestTemplate là gì?',
    'Xem lại vấn đề học nhiều cú pháp khác nhau và dependency WebFlux.',
    'RestTestClient cung cấp một cú pháp fluent API duy nhất, hiện đại và an toàn kiểu cho cả mock environment lẫn embedded server thật RANDOM_PORT mà không cần kéo theo thư viện WebFlux.'
),
(
    (SELECT id FROM lessons WHERE slug = 'rest-test-client-trong-spring-boot-4'),
    2,
    'PREDICTION',
    'Khi chỉ kiểm tra một API bảo mật bằng bài test luồng 200 OK (gửi token ADMIN), bạn có phát hiện được lỗi quên cấu hình .hasRole("ADMIN") không?',
    'Nghĩ xem điều gì xảy ra nếu ta không thử gửi token STUDENT hoặc không gửi token.',
    'Không! Phải viết thêm bài test phủ định (không token → 401, token STUDENT → 403) thì mới chứng minh được quy tắc phân quyền đang thực sự chặn truy cập trái phép.'
),
(
    (SELECT id FROM lessons WHERE slug = 'testcontainers-2-va-service-connection'),
    1,
    'REFLECTION',
    'Khi nâng cấp từ Testcontainers 1.x lên Testcontainers 2.0 trên Spring Boot 4.2, hai thay đổi lớn nào cần chú ý trong pom.xml và code test?',
    'Nhớ lại quy ước đổi tên 61 artifact và sự hỗ trợ JUnit.',
    'Testcontainers 2.0 đổi tên 61 artifact với tiền tố testcontainers- (ví dụ testcontainers-postgresql) và bỏ hẳn hỗ trợ JUnit 4. Kết hợp @ServiceConnection giúp bỏ hoàn toàn @DynamicPropertySource thủ công.'
),
(
    (SELECT id FROM lessons WHERE slug = 'testcontainers-2-va-service-connection'),
    2,
    'PREDICTION',
    'Tại sao nên dùng @ServiceConnection thay vì viết tay spring.datasource.url=jdbc:postgresql://localhost:5432/test trong application-test.yml?',
    'Nghĩ tới chuyện hai job CI cùng chạy song song hoặc máy dev đã có PostgreSQL chiếm sẵn port 5432.',
    'Testcontainers ánh xạ container vào một cổng ngẫu nhiên chưa bị chiếm dụng để tránh xung đột port. @ServiceConnection tự đọc cổng động và thông tin đăng nhập từ container rồi tiêm vào DataSource.'
),
(
    (SELECT id FROM lessons WHERE slug = 'toi-uu-toc-do-test-context-caching-pausing'),
    1,
    'DEBUGGING',
    'Trong dự án có 20 class @SpringBootTest nhưng banner Spring Boot vẫn hiện ra 12 lần khiến bộ test chạy rất chậm. Hai nguyên nhân phổ biến nhất là gì?',
    'Kiểm tra xem có thứ gì làm lệch khóa Context Cache hoặc ép hủy context không.',
    'Thứ nhất, các class test khai báo @MockitoBean, @TestPropertySource hoặc @ActiveProfiles khác nhau làm lệch khóa cache. Thứ hai, lạm dụng @DirtiesContext khiến Spring phá hủy và dựng lại toàn bộ context sau từng test.'
),
(
    (SELECT id FROM lessons WHERE slug = 'toi-uu-toc-do-test-context-caching-pausing'),
    2,
    'REFLECTION',
    'Nếu bạn áp dụng Context Pausing và tái sử dụng một ApplicationContext chung, rủi ro gì cần kiểm soát ở tầng dữ liệu giữa các bài test?',
    'Tự hỏi bài test số 2 có nhìn thấy dữ liệu rác do bài test số 1 vừa insert vào PostgreSQL hay không.',
    'Context Caching/Pausing giữ lại Bean nhưng không tự xóa dữ liệu đã commit trong database. Cần đảm bảo mỗi bài test tạo dữ liệu cô lập (slug/email riêng), rollback transaction phù hợp hoặc dọn dẹp bảng trước/sau khi chạy.'
);
