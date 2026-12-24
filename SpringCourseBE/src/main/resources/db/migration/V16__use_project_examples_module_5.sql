UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở thư mục `SpringCourseBE/src/test/java/com/springcourse/lms/`. Hiện dự án đang có **3 bộ integration test** chạy tự động với **11 test cases** mỗi khi bạn gõ `.\mvnw.cmd test`:
- `auth/AuthControllerIntegrationTest.java` (2 tests)
- `course/CourseControllerIntegrationTest.java` (5 tests)
- `lesson/LessonAndProgressIntegrationTest.java` (4 tests)

Bài học này giúp bạn xếp đúng 3 tầng **Kim tự tháp kiểm thử (Test Pyramid)** trên nền tảng **JUnit 6** (Spring Boot 4.2) ngay từ codebase của dự án.

> **Ví dụ đời thường**: Giống như kiểm tra một chiếc xe trước khi xuất xưởng — **Unit Test** kiểm tra từng con ốc/động cơ rời, **Slice Test** kiểm tra riêng bảng điều khiển (`CourseController`), còn **Integration Test** (`@SpringBootTest`) chạy thử cả chiếc xe trên đường thật. *Ranh giới ẩn dụ*: nếu cái gì cũng phải mang cả xe ra đường chạy (chỉ viết `@SpringBootTest`), chi phí thời gian sẽ tăng vọt khi dự án lớn lên.

## 2. Chướng ngại đầu tiên
Trong dự án hiện tại, hãy chú ý `LessonAndProgressIntegrationTest.java`: nó kiểm tra cả **quy tắc nội dung giáo trình** (30 bài, đủ 8 mục `## 1.`..`## 8.`, không có comment `//` trong code block) lẫn **HTTP API tiến độ** thông qua `@SpringBootTest`. Khi số lượng test tăng lên 300 bài, việc luôn khởi động toàn bộ Tomcat/Spring/H2 cho những kiểm tra logic thuần như `JwtService.hashRefreshToken` hoặc `LessonDetailResponse.splitTakeaways` sẽ rất lãng phí.

## 3. Tại sao điều đó xảy ra?
Nhiều đội ngũ quen tay gắn `@SpringBootTest` cho mọi class test vì tiện. Nhưng mỗi context nặng tiêu tốn vài giây khởi động và bộ nhớ RAM, làm developer ngại chạy test cục bộ trước khi commit.

## 4. Tìm ra giải pháp
Đặt đúng test ở đúng tầng kim tự tháp ngay trong `SpringCourseBE`:
- **Tầng đáy (Unit Test thuần — cực nhanh, 0 Spring Context)**: test các hàm thuần như `LessonDetailResponse.splitTakeaways(...)`, `JwtService.generateAccessToken(...)` + `parseAccessToken(...)`, `AuthenticatedUser.learnerKey()`.
- **Tầng giữa (Slice Test)**: test riêng `CourseController` (`@WebMvcTest`) hoặc `LessonProgressRepository` (`@DataJpaTest`).
- **Tầng đỉnh (Full Integration Test)**: giữ đúng 3 test luồng end-to-end quan trọng đang có trong dự án (`AuthControllerIntegrationTest`, `CourseControllerIntegrationTest`, `LessonAndProgressIntegrationTest`).

Ví dụ Unit Test thuần cho `LessonDetailResponse.splitTakeaways(...)`:
```java
class LessonDetailResponseTest {

    @Test
    void splitTakeawaysTrimsAndIgnoresBlankItems() {
        List<String> result = LessonDetailResponse.splitTakeaways(" IoC | | DI | Bean ");
        assertThat(result).containsExactly("IoC", "DI", "Bean");
    }
}
```

Và xem `CourseControllerIntegrationTest.java` thật của dự án đang kiểm thử tầng HTTP/DB:
```java
@Test
void getCoursesReturnsSixOrderedModules() throws Exception {
    mockMvc.perform(get("/api/v1/courses"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.data", hasSize(6)))
            .andExpect(jsonPath("$.data[0].moduleOrder").value(1));
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tầng kiểm thử | Tốc độ | Ví dụ trong `SpringCourseBE` |
| --- | --- | --- |
| Unit Test (JUnit 6) | ~5 ms | `splitTakeaways`, `JwtService` |
| Slice Test (`@WebMvcTest` / `@DataJpaTest`) | ~1 giây | `CourseController` mock service, `JOIN FETCH` repo |
| Integration Test (`@SpringBootTest`) | ~10–15 giây khởi động đầu | `AuthControllerIntegrationTest` (full JWT + cookie) |

## 6. Chướng ngại tiếp theo
Khi nâng dự án từ Spring Boot 3.4.5 lên **Spring Boot 4.2**, một số dependency và annotation kiểm thử thay đổi — đặc biệt là `@MockBean` đã bị thay bằng `@MockitoBean`.

## 7. Tiến hóa giải pháp
Trên Spring Boot 4.2 + **JUnit 6**, toàn bộ nền tảng hợp nhất yêu cầu Java hiện đại, hỗ trợ kiểm tra null/assertion gọn gàng hơn và khuyến nghị dùng **AssertJ** (`assertThat(...)`) giống hệt cách `LessonAndProgressIntegrationTest.java` đang viết.

## 8. Bức tranh toàn cảnh
Biết phân tầng đúng giúp bộ test của `SpringCourseBE` vừa chạy cực nhanh vừa bắt lỗi hồi quy thật (chẳng hạn bài test tự động bắt được ngay nếu ai đó lỡ để sót comment `//` trong SQL bài học!). Bài tiếp theo đi vào **Slice Testing và `@MockitoBean`** trên chính `CourseController`.'
WHERE slug = 'tu-duy-test-pyramid-va-junit-6';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Giả sử bạn chỉ vừa sửa `@RequestParam` hoặc mã HTTP trả về trong `SpringCourseBE/src/main/java/com/springcourse/lms/course/controller/CourseController.java`. Bạn không muốn phải nạp cả Hibernate, Flyway `V1`–`V17` và H2 database chỉ để kiểm tra xem `CourseController` có trả đúng `200`/`404` hay không. Bài học này chỉ cách dùng **Slice Testing (`@WebMvcTest`)** và **`@MockitoBean`** (chuẩn Spring Boot 4.2 thay thế `@MockBean`).

> **Ví dụ đời thường**: Giống như **test riêng bảng điều khiển điều hòa trên bàn kỹ thuật** — kỹ sư cắm một cảm biến nhiệt giả lập (`@MockitoBean`) thay vì phải lắp cả dàn nóng ngoài trời (PostgreSQL/Flyway). *Ranh giới ẩn dụ*: test trên bàn đảm bảo mạch điều khiển đúng, nhưng vẫn cần Integration Test để chắc chắn dây nối với dàn nóng thật không bị đứt.

## 2. Chướng ngại đầu tiên
Khi nâng cấp các dự án Spring Boot 3.x cũ lên Spring Boot 4.2, hàng loạt test dùng `@MockBean` (package `org.springframework.boot.test.mock.mockito.MockBean`) sẽ **không còn biên dịch được** vì annotation này đã bị loại bỏ.

## 3. Tại sao điều đó xảy ra?
Spring Framework chuyển cơ chế bean overriding trực tiếp vào lõi `spring-test` thông qua **`@MockitoBean`** (`org.springframework.test.context.bean.override.mockito.MockitoBean`) để dùng chung nhất quán giữa mọi kiểu test Spring, không phụ thuộc riêng `spring-boot-test`.

## 4. Tìm ra giải pháp
Viết một `@WebMvcTest` cô lập đúng `CourseController.java` của dự án:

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

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Khía cạnh | `@MockBean` (cũ, đã loại bỏ ở Boot 4.2) | `@MockitoBean` (mới, Spring Framework 7) |
| --- | --- | --- |
| Package | `boot.test.mock.mockito` | `test.context.bean.override.mockito` |
| Bean nạp khi test | Chỉ MVC + `CourseController` + `SecurityConfig` | Chỉ đúng slice cần thiết, không boot JPA/Flyway |
| Bảo vệ quy tắc `401`/`404` | Dễ quên import `SecurityConfig` | Import `SecurityConfig` kiểm tra luôn rule bảo mật |

## 6. Chướng ngại tiếp theo
Đừng lạm dụng `@WebMvcTest` thay thế toàn bộ `@SpringBootTest` — vì khi mock `CourseService`, bạn **không hề phát hiện được** nếu `LessonProgressRepository` viết sai câu JPQL hay thiếu cột trong Flyway migration `V11`.

## 7. Tiến hóa giải pháp
Kết hợp hài hòa 2 slice test:
- **`@WebMvcTest`** cho validation DTO (`RegisterRequest`), routing, `GlobalExceptionHandler` và rule `SecurityConfig`.
- **`@DataJpaTest`** cho `CourseRepository`, `LessonProgressRepository` (`JOIN FETCH`) và `RefreshTokenRepository`.
- Giữ `@SpringBootTest` cho các luồng tích hợp đầu-cuối như `AuthControllerIntegrationTest`.

## 8. Bức tranh toàn cảnh
Slice Testing với `@MockitoBean` giúp bạn phản hồi cực nhanh ngay khi sửa Controller hoặc Security rule trong `SpringCourseBE`. Bài tiếp theo giới thiệu công cụ kiểm thử HTTP hợp nhất mới của Spring Boot 4.2: **`RestTestClient`**.'
WHERE slug = 'slice-testing-va-mockito-bean';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/test/java/com/springcourse/lms/auth/AuthControllerIntegrationTest.java`. Hiện tại ta đang kiểm thử bằng `MockMvc` (`mockMvc.perform(post("/api/v1/auth/register")...)` và phải gọi `objectMapper.readTree(...)` thủ công để bóc `accessToken`. Trong **Spring Boot 4.2**, **`RestTestClient`** hợp nhất trải nghiệm viết test HTTP mượt mà, giống hệt `RestClient`.

> **Ví dụ đời thường**: `MockMvc` giống như **công cụ đo mạch rời rạc phải tự đọc số liệu thô rồi tự phiên dịch sang JSON**, còn `RestTestClient` giống như **máy đo tích hợp hiện đại** cắm vào là đọc thẳng đối tượng `AuthResponse`. *Ranh giới ẩn dụ*: cả hai đều có thể chạy giả lập trực tiếp qua `DispatcherServlet` hoặc gọi HTTP thật qua cổng ngẫu nhiên.

## 2. Chướng ngại đầu tiên
Trong `AuthControllerIntegrationTest.java` hiện tại, để lấy `accessToken` sau khi đăng nhập bạn phải viết thêm nhiều dòng boilerplate:

```java
MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(loginJson))
        .andExpect(status().isOk())
        .andReturn();

JsonNode node = objectMapper.readTree(loginResult.getResponse().getContentAsString());
String accessToken = node.path("data").path("accessToken").asText();
```

Đồng thời khi chuyển từ mock servlet sang gọi server thật (`RANDOM_PORT`), bạn lại phải học một API khác (`TestRestTemplate` hoặc `WebTestClient`).

## 3. Tại sao điều đó xảy ra?
Qua nhiều phiên bản Spring, mỗi môi trường kiểm thử lại sinh ra một HTTP client riêng (`MockMvc`, `TestRestTemplate`, `WebTestClient`). **Spring Framework 7 / Spring Boot 4.2** giới thiệu **`RestTestClient`** để thống nhất cả hai thế giới: fluent như `WebTestClient`, đồng bộ nhẹ nhàng không cần WebFlux như `RestClient`!

## 4. Tìm ra giải pháp
Đây là cách viết lại đúng kịch bản `GET /api/v1/courses` và `POST /api/v1/auth/login` của `SpringCourseBE` bằng **`RestTestClient`**:

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureRestTestClient
@ActiveProfiles("test")
class CourseRestTestClientExampleTest {

    @Autowired
    private RestTestClient restTestClient;

    @Test
    void getCoursesReturnsSixModules() {
        restTestClient.get()
                .uri("/api/v1/courses")
                .exchange()
                .expectStatus().isOk()
                .expectBody()
                .jsonPath("$.success").isEqualTo(true)
                .jsonPath("$.data.length()").isEqualTo(6)
                .jsonPath("$.data[0].slug").isEqualTo("module-1-nen-tang-va-co-che-loi-spring-boot-4");
    }
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | `MockMvc` (`AuthControllerIntegrationTest` hiện tại) | `RestTestClient` (Spring Boot 4.2) |
| --- | --- | --- |
| Độ gọn cú pháp | Cần `ObjectMapper` khi đọc body | Fluent `.exchange().expectStatus().expectBody(...)` |
| Dùng với `MockMvc` & `RANDOM_PORT` | Chỉ chạy trong servlet giả lập | **1 API duy nhất** cho cả hai chế độ |
| Phụ thuộc WebFlux | Không | Không cần kéo Reactor/WebFlux |

## 6. Chướng ngại tiếp theo
Nếu đổi sang test qua HTTP thật (`RANDOM_PORT`) thì tốc độ có chậm hơn một chút và bạn vẫn cần lưu ý khi kiểm thử `HttpOnly Cookie` (`springleaf_refresh_token`) giữa các request nối tiếp.

## 7. Tiến hóa giải pháp
Dùng `RestTestClient` cho kiểm thử luồng HTTP end-to-end mới trên Spring Boot 4.2 (có thể bind trực tiếp vào `MockMvc` hoặc server thật). Còn với `SpringCourseBE` hiện tại trên Boot 3.4.5, bộ `MockMvc` trong `AuthControllerIntegrationTest.java` đã kiểm chứng trọn vẹn `Set-Cookie: HttpOnly; Max-Age=604800`, rotation và reuse detection `401`.

## 8. Bức tranh toàn cảnh
Hiểu `RestTestClient` giúp bạn nâng cấp test suite lên chuẩn 2026 cực kỳ trơn tru. Ở bài tiếp theo, ta sẽ giải quyết rủi ro lớn nhất của `application-test.yml`: **test bằng H2 khác với PostgreSQL 16 thật**!'
WHERE slug = 'rest-test-client-trong-spring-boot-4';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/test/resources/application-test.yml`. Hiện dự án đang chạy test trên **H2 in-memory** với chế độ giả lập `MODE=PostgreSQL`. Thực tế trong dự án này chúng ta đã từng va vấp trực tiếp giới hạn đó: `V1__create_courses_table.sql` dùng kiểu **`TIMESTAMPTZ`** chạy rất ngon trên PostgreSQL 16 nhưng lại **nổ lỗi trên H2** (`Unknown data type: "TIMESTAMPTZ"`), buộc phải đổi sang `TIMESTAMP WITH TIME ZONE`!

> **Ví dụ đời thường**: Test trên H2 giống như **tập lái xe trong game giả lập** — giúp nắm luật nhanh nhưng không mô phỏng được ổ gà thật. **Testcontainers** giống như **sân tập lái có đúng loại xe PostgreSQL 16 thật**, tự dọn dẹp sạch sẽ ngay khi bạn thi xong. *Ranh giới ẩn dụ*: Testcontainers cần Docker Engine đang chạy (như Docker Desktop bạn đang dùng cho `spring-course-postgres`).

## 2. Chướng ngại đầu tiên
Dù đã bật `MODE=PostgreSQL`, H2 vẫn **không hỗ trợ 100% tính năng riêng của PostgreSQL 16** như `JSONB` operators, `pg_trgm`, `ILIKE`, advisory locks, hay một số hành vi `UNIQUE` / `COLLATE` của PostgreSQL thật. Một câu SQL pass xanh trên H2 vẫn có thể sập khi deploy lên production!

## 3. Tại sao điều đó xảy ra?
H2 là database Java nhúng gọn nhẹ dùng engine SQL hoàn toàn khác PostgreSQL. `MODE=PostgreSQL` chỉ dịch được một phần cú pháp phổ biến chứ không chạy nhân PostgreSQL thật.

## 4. Tìm ra giải pháp
Với **Testcontainers 2.0** và **`@ServiceConnection`** của Spring Boot (tự động inject `DB_URL`, `username`, `password` của container ngẫu nhiên vào Spring mà **không cần `@DynamicPropertySource`** thủ công):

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

Sau đó chỉ cần gắn `@Import(PostgresTestcontainersConfig.class)` vào `LessonAndProgressIntegrationTest` hoặc `AuthControllerIntegrationTest` — Docker sẽ tự bật một **PostgreSQL 16-alpine thật** đúng cùng image với `docker-compose.yml` của dự án, chạy toàn bộ Flyway `V1`–`V17` và tự xóa container sau khi test xong!

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | H2 `application-test.yml` (hiện tại) | Testcontainers 2.0 + PostgreSQL 16 |
| --- | --- | --- |
| Độ giống production | Khoảng 85% (đã từng lỗi `TIMESTAMPTZ`) | **100%** (cùng `postgres:16-alpine`) |
| Cấu hình port | Không cần port | Tự cấp port ngẫu nhiên, **không đụng `5432`/`5433`** |
| Tự nối DataSource | Khai báo cứng trong YAML | `@ServiceConnection` tự động hoàn toàn |
| Yêu cầu môi trường | Không cần Docker | Cần Docker (trên laptop/CI runner) |

## 6. Chướng ngại tiếp theo
Mỗi class test tự tạo một container PostgreSQL mới sẽ làm tổng thời gian chạy `./mvnw test` kéo dài đáng kể.

## 7. Tiến hóa giải pháp
Dùng chung **1 singleton container tĩnh** (hoặc `@TestConfiguration` kết hợp Spring Context Caching) cho toàn bộ bộ test. Khi `postgres:16-alpine` đã có sẵn trong máy (vì bạn đã pull cho `docker-compose.yml`), thời gian bật container chỉ khoảng 1–2 giây!

## 8. Bức tranh toàn cảnh
Biết dùng H2 khi cần nhanh và **Testcontainers 2.0 + `@ServiceConnection`** cho kiểm thử SQL/migration thật giúp bạn tự tin deploy mà không sợ lệch database. Bài cuối Mô-đun 5 mổ xẻ lý do vì sao test thứ 2 và thứ 3 của `SpringCourseBE` chạy chỉ mất **`0.18s` – `0.58s`**!'
WHERE slug = 'testcontainers-2-va-service-connection';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy nhìn lại log kết quả thật khi chạy `.\mvnw.cmd clean test` trên `SpringCourseBE`:
- `AuthControllerIntegrationTest`: **17.33 giây** (khởi động Spring Context + Flyway + Hibernate lần đầu)
- `CourseControllerIntegrationTest`: **0.179 giây**
- `LessonAndProgressIntegrationTest`: **0.587 giây**

Chuyện gì đã giúp 2 bộ test sau nhanh hơn gần **100 lần**? Đó chính là **Spring Test Context Caching** — và trên **Spring Framework 7 (Spring Boot 4.2)** có thêm **Context Pausing** để giữ RAM luôn gọn nhẹ.

> **Ví dụ đời thường**: Context Caching giống như **bật sẵn lò nướng cho cả 3 mẻ bánh giống công thức** thay vì tắt lò rồi nhóm lửa lại 3 lần. *Ranh giới ẩn dụ*: nếu mẻ bánh thứ 2 đổi một nguyên liệu (`@MockitoBean` hoặc `@ActiveProfiles` khác), Spring buộc phải bật hẳn **1 lò mới** riêng biệt.

## 2. Chướng ngại đầu tiên
Trong dự án thực tế 50 class test, nếu 10 class gắn thêm `@MockitoBean` khác nhau, 5 class dùng `@DirtiesContext`, 5 class đổi `@TestPropertySource`, Spring sẽ tạo ra **20 `ApplicationContext` song song trong RAM**. Kết quả: CI chạy chậm như rùa và dễ dính `OutOfMemoryError`!

## 3. Tại sao điều đó xảy ra?
Spring Test tính một **cache key** từ toàn bộ cấu hình context (classes, active profiles, property sources, mock/spy beans, web environment...). Chỉ cần **1 chi tiết khác nhau**, cache trượt (cache miss) và Spring phải boot lại toàn bộ bean graph + Hibernate + Flyway từ con số 0!

## 4. Tìm ra giải pháp
Xem lý do cả 3 class test trong `SpringCourseBE` dùng chung **100% cache key**:

`AuthControllerIntegrationTest.java`:
```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AuthControllerIntegrationTest {
}
```

`CourseControllerIntegrationTest.java`:
```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CourseControllerIntegrationTest {
}
```

`LessonAndProgressIntegrationTest.java`:
```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class LessonAndProgressIntegrationTest {
}
```

Vì cả 3 có cấu hình y hệt và không dùng `@DirtiesContext`, Spring chỉ chạy Flyway `V1`–`V17` + khởi tạo `SecurityFilterChain` **đúng 1 lần duy nhất**!

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tình huống | Ảnh hưởng tới Context Cache | Thời gian chạy |
| --- | --- | --- |
| 3 class giống hệt annotation (`SpringCourseBE`) | **Cache hit** (dùng chung 1 context) | 17s + 0.18s + 0.58s ≈ **18s** |
| Mỗi class gắn 1 `@MockitoBean` khác nhau | **Cache miss** (3 context riêng) | ~50s và tốn gấp 3 RAM |
| Gắn `@DirtiesContext` tràn lan | Hủy cache sau mỗi class | Rất chậm trên CI |

## 6. Chướng ngại tiếp theo
Với hệ thống lớn có hàng chục integration test không tránh được việc có 4–5 cấu hình context khác nhau, nhiều context cùng nằm im trong cache sẽ giữ mở kết nối DB pool (HikariCP) và chạy ngầm các scheduler tốn tài nguyên.

## 7. Tiến hóa giải pháp
Trên **Spring Framework 7 (Spring Boot 4.2)**, tính năng **Context Pausing** tự động *tạm dừng* các `ApplicationContext` chưa được dùng ngay (dừng `SmartLifecycle` beans như scheduler/listener, giải phóng tải nền) và *đánh thức* cực nhanh khi class test tương ứng quay lại — giúp tiết kiệm tài nguyên trên CI mà không phải đánh đổi tốc độ khởi động lại từ đầu!

## 8. Bức tranh toàn cảnh
Hết **Mô-đun 5**, bạn đã có tư duy kiểm thử chuẩn 2026 soi thẳng vào 3 file test đang chạy của `SpringCourseBE`. **Mô-đun 6** cuối cùng sẽ đưa dự án từ laptop localhost lên môi trường **Production, Vận hành & Mở rộng**!'
WHERE slug = 'toi-uu-toc-do-test-context-caching-pausing';
