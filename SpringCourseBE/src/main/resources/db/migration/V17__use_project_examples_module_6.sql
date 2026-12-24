UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/health/controller/HealthController.java`. Hiện tại dự án có một endpoint tự viết cực gọn tại `GET /api/v1/health`:

```java
@RestController
@RequestMapping("/api/v1/health")
public class HealthController {

    @GetMapping
    public ApiResponse<Map<String, String>> health() {
        return ApiResponse.ok(Map.of(
                "status", "UP",
                "service", "spring-course-lms"
        ));
    }
}
```

Endpoint này rất tiện để kiểm tra nhanh app đang sống, nhưng trên **production**, nếu PostgreSQL cổng `5433` sập thì `HealthController` vẫn hồn nhiên trả `"UP"`! Bài học này chỉ cách nâng cấp lên **Spring Boot Actuator, Micrometer 2 và OpenTelemetry**.

> **Ví dụ đời thường**: `HealthController` tự viết giống như **hỏi lễ tân “Cửa hàng có mở không?”**, còn **Actuator + OpenTelemetry** giống như **bảng đồng hồ xe hơi** báo cả mức xăng (disk), nhiệt độ động cơ (PostgreSQL pool) và lịch sử từng khúc cua (distributed trace). *Ranh giới ẩn dụ*: bảng đồng hồ chỉ cho xem thông tin bên trong nội bộ — trên production không được mở công khai các endpoint nhạy cảm như `/actuator/env` ra Internet.

## 2. Chướng ngại đầu tiên
Khi 100 học viên kêu “Trang Đọc bài học bị xoay tròn 5 giây”, bạn nhìn log thông thường sẽ **không biết chậm ở bước nào**: `JwtAuthenticationFilter`? `LessonProgressRepository`? Hay HikariCP đang cạn kết nối PostgreSQL?

## 3. Tại sao điều đó xảy ra?
Một hàm trả JSON tĩnh `"UP"` không kiểm tra phụ thuộc thật (database, disk, cache), không xuất metrics (latency p95/p99, error rate) và không gắn `traceId`/`spanId` xuyên suốt từ React (`SpringCourseFE`) qua `SpringCourseBE` xuống PostgreSQL.

## 4. Tìm ra giải pháp
Thêm **`spring-boot-starter-actuator`** (và trên Spring Boot 4.2 kèm module **OpenTelemetry** + **Micrometer 2**):

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  endpoint:
    health:
      probes:
        enabled: true
      show-details: when_authorized
```

Khi bật probes, hệ thống tự tách rõ:
- `/actuator/health/liveness` — ứng dụng JVM còn sống không (nếu treo → restart container).
- `/actuator/health/readiness` — kết nối PostgreSQL `spring_course_lms` đã sẵn sàng nhận traffic chưa (nếu chưa → ngắt route khỏi Load Balancer).

Và trong `SecurityConfig.java`, chỉ mở `permitAll()` cho `/actuator/health/**`, còn `metrics`/`prometheus` yêu cầu quyền nội bộ hoặc cổng quản trị riêng (`management.server.port: 8081`).

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Khía cạnh | `HealthController` hiện tại | Actuator + Micrometer 2 + OpenTelemetry |
| --- | --- | --- |
| Kiểm tra PostgreSQL | Không (luôn trả `UP`) | `DataSourceHealthIndicator` ping thật |
| Số liệu độ trễ API | Không có | Tự đo latency từng endpoint `/api/v1/lessons/{slug}` |
| Truy vết lỗi xuyên tầng | Đọc log rời rạc | Trace từ HTTP → Service → SQL kèm `traceId` |

## 6. Chướng ngại tiếp theo
Nếu mở `management.endpoints.web.exposure.include: "*"` công khai trên Internet, kẻ tấn công có thể gọi `/actuator/env`, `/actuator/heapdump` để đọc sạch `JWT_SECRET` và mật khẩu database!

## 7. Tiến hóa giải pháp
Luôn tuân thủ nguyên tắc **tối thiểu hóa bề mặt tấn công**: chỉ expose đúng `health,prometheus`, chạy cổng quản trị nội bộ không public ra Internet, và giữ `HealthController` cũ chỉ làm endpoint ping nhẹ cho `CourseControllerIntegrationTest`.

## 8. Bức tranh toàn cảnh
Observability (3 trụ cột: **Logs, Metrics, Traces**) là thứ biến `SpringCourseBE` từ một đồ án học tập thành dịch vụ vận hành được thật trên cloud. Bài tiếp theo tối ưu tốc độ đọc cho 6 khóa học và 30 bài học bằng **Redis Caching**.'
WHERE slug = 'actuator-opentelemetry-va-micrometer-2';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy nhìn vào dữ liệu của `SpringLeaf Cartoon Academy` trong PostgreSQL:
- **Dữ liệu rất ít đổi (Static/Catalog)**: danh sách 6 khóa học, nội dung Markdown 8 phần của 30 bài học, 60 câu hỏi Check-in (`courses`, `lessons`, `lesson_checkins`).
- **Dữ liệu thay đổi liên tục theo từng học viên**: trạng thái hoàn thành & ghi chú cá nhân (`lesson_progress`).

Mỗi lần 1.000 học viên mở bài `ioc-di-va-application-context`, không có lý do gì phải kéo lại 8.700 ký tự Markdown từ PostgreSQL 1.000 lần! Bài học này chỉ cách áp dụng **Redis Caching** đúng ranh giới để tăng tốc vượt trội mà **không bao giờ để lộ dữ liệu học viên này cho học viên khác**.

> **Ví dụ đời thường**: Cache giống như **tờ thực đơn ép plastic để ngay trên bàn** — 100 bàn xem không phải chạy vào bếp hỏi đầu bếp món gì giá bao nhiêu. Nhưng **số lượng món riêng của từng bàn (ghi chú cá nhân)** thì không được in chung lên thực đơn dùng chung! *Ranh giới ẩn dụ*: thực đơn hỏng thì đổi tờ mới bằng tay, còn cache cần TTL và cơ chế xóa cache (`@CacheEvict`) khi cập nhật nội dung.

## 2. Chướng ngại đầu tiên
Nếu bạn vội vàng gắn `@Cacheable("lessonDetail")` lên thẳng `LessonService.getLessonDetail(lessonSlug, learnerKey)` mà quên tách phần tiến độ cá nhân, cache key dễ phình to gấp `30 × số học viên` hoặc tệ hơn (nếu quên đưa `learnerKey` vào key) sẽ làm **học viên B đọc được ghi chú cá nhân của học viên A**!

## 3. Tại sao điều đó xảy ra?
Lỗi Cache Invalidation và rò rỉ dữ liệu qua Cache Key là 2 cái bẫy kinh điển nhất khi đưa Redis vào Spring Boot. Chỉ **dữ liệu dùng chung** (không gắn `userId`) mới nên cache ở khóa chung.

## 4. Tìm ra giải pháp
Tách đôi dữ liệu trong `LessonService.java`:
1. **Cache nội dung bài học tĩnh** theo `lessonSlug` (giống nhau cho mọi học viên):
   ```java
   @Cacheable(value = "lessonContent", key = "#lessonSlug")
   public LessonStaticContent getStaticLessonContent(String lessonSlug) {
       Lesson lesson = lessonRepository.findBySlugWithCourse(lessonSlug)
               .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + lessonSlug));
       return LessonStaticContent.from(lesson);
   }
   ```
2. **Đọc tiến độ cá nhân trực tiếp từ PostgreSQL** theo `(lessonId, learnerKey)` (rất nhẹ vì chỉ là 1 dòng theo unique index).
3. **Ghép lại thành `LessonDetailResponse`** trả về cho React.
4. Khi Admin sửa nội dung bài học, xóa cache bằng `@CacheEvict(value = "lessonContent", key = "#lessonSlug")`.

Tương tự, với `CourseService`, cache danh sách 6 khóa học công khai (`coursesCatalog`) theo `level` với TTL (ví dụ 1 giờ), rồi tính phần trăm tiến độ từ `LessonProgressRepository`.

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Chiến lược | Trước khi có Redis | Cache-Aside tách dữ liệu tĩnh/động |
| --- | --- | --- |
| Tải nội dung 30 bài | Luôn đọc TEXT lớn từ PostgreSQL | Đọc từ RAM Redis (~1 ms) |
| Nguy cơ lộ ghi chú cá nhân | Không | **0%** vì `personalNotes` không nằm trong cache chung |
| Dung lượng Redis cần dùng | — | Chỉ đúng 30 key bài học + 6 key khóa học |

## 6. Chướng ngại tiếp theo
Khi hàng nghìn request cùng ập vào một bài học ngay khoảnh khắc cache vừa hết hạn (Cache Stampede), tất cả đều thấy cache miss và đồng loạt dồn xuống PostgreSQL.

## 7. Tiến hóa giải pháp
Dùng thêm **TTL ngẫu nhiên lệch nhẹ (jitter)**, cấu hình `sync = true` trên `@Cacheable` (cho 1 instance) hoặc distributed lock trên Redis ở hệ thống nhiều replica, và luôn chuẩn bị sẵn fallback đọc DB khi Redis bảo trì để không làm sập ứng dụng.

## 8. Bức tranh toàn cảnh
Tách rõ phần **tĩnh dùng chung** và phần **động theo user** là bí quyết dùng Redis cực kỳ an toàn cho các nền tảng LMS như `SpringLeaf Cartoon Academy`. Bài tiếp theo tách các tác vụ phụ sau khi học viên bấm **Hoàn thành bài học** bằng **Kafka/RabbitMQ**.'
WHERE slug = 'caching-voi-redis-va-cache-patterns';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy xem `LessonService.updateProgress(...)` trong `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/service/LessonService.java`. Hiện tại hàm này chỉ làm 1 việc rất nhanh: lưu trạng thái `completed` và `personalNotes` xuống PostgreSQL.

Giả sử sản phẩm mở rộng thêm 4 tính năng ngay khi học viên hoàn thành bài:
1. Gửi email chúc mừng khi xong cả Mô-đun (5/5 bài).
2. Cộng điểm chuỗi ngày học (streak) và bảng xếp hạng.
3. Tạo file PDF chứng nhận khi hoàn thành 30/30 bài.
4. Gửi webhook/thông báo đẩy.

Nếu nhồi cả 4 việc vào trong `PUT /api/v1/lessons/{slug}/progress`, nút **Đánh dấu hoàn thành** sẽ quay 4–5 giây — thậm chí lỗi gửi email còn làm rollback luôn tiến độ vừa học!

> **Ví dụ đời thường**: Giao tiếp bất đồng bộ qua message broker giống như **phiếu đặt món đưa qua cửa sổ bếp** — thu ngân nhận tiền xong (lưu `lesson_progress`), kẹp phiếu vào ray (`Event`), trả hóa đơn cho khách ngay lập tức. Đầu bếp (Consumer) lần lượt làm chứng chỉ, gửi email ở phía sau. *Ranh giới ẩn dụ*: phiếu giấy có thể rơi, còn hệ thống production cần **Outbox Pattern** và **Idempotency** để không mất hay xử lý trùng event.

## 2. Chướng ngại đầu tiên
Nếu gọi đồng bộ `emailService.sendCongratulation(...)` bên trong `@Transactional public LessonProgressResponse updateProgress(...)`, transaction database bị **giữ mở suốt thời gian chờ SMTP server**, làm nghẽn HikariCP connection pool và khiến API chính dễ trả `500` chỉ vì dịch vụ email bảo trì!

## 3. Tại sao điều đó xảy ra?
Gọi đồng bộ ghép chặt **thời gian phản hồi và độ sẵn sàng** của `LessonService` với mọi dịch vụ phụ. Bất kỳ dịch vụ phụ nào chậm hoặc sập đều kéo theo tính năng cốt lõi (lưu tiến độ học) sập theo.

## 4. Tìm ra giải pháp
Định nghĩa một sự kiện domain bất biến bằng Java `record`:

```java
public record LessonCompletedEvent(
        String eventId,
        String learnerKey,
        String lessonSlug,
        String courseSlug,
        Instant completedAt
) {
}
```

Sau khi `LessonService.updateProgress(...)` commit xong dữ liệu vào bảng `lesson_progress`, phát sự kiện lên **Kafka** hoặc **RabbitMQ** để các Consumer độc lập xử lý phía sau (tính streak, gửi email, sinh PDF chứng chỉ).

```java
@KafkaListener(topics = "lms.lesson.completed", groupId = "certificate-service")
public void handleLessonCompleted(LessonCompletedEvent event) {
    certificateService.checkAndIssueIfAllModulesDone(event.learnerKey());
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Gọi đồng bộ trong `LessonService` | Event bất đồng bộ (Kafka/RabbitMQ) |
| --- | --- | --- |
| Độ trễ nút Hoàn thành | 2–5 giây (chờ email/PDF) | **< 50 ms** (chỉ ghi `lesson_progress`) |
| Lỗi SMTP email | Làm hỏng API lưu tiến độ | Tiến độ vẫn an toàn; message tự retry |
| Mở rộng tính năng mới | Phải sửa đi sửa lại `LessonService` | Chỉ thêm Consumer lắng nghe cùng topic |

## 6. Chướng ngại tiếp theo
Hai lỗi phân tán kinh điển sẽ xuất hiện ngay khi bạn dùng Kafka/RabbitMQ:
1. **Dual-write problem**: DB commit thành công nhưng app crash ngay trước dòng `kafkaTemplate.send(...)` → mất sự kiện.
2. **Duplicate delivery**: broker gửi lại cùng 1 `LessonCompletedEvent` → học viên nhận **2 email chúc mừng**!

## 7. Tiến hóa giải pháp
- Chống mất event bằng **Transactional Outbox Pattern**: ghi bản ghi `outbox_events` trong cùng transaction với `lesson_progress`, rồi một tiến trình riêng đẩy lên Kafka/RabbitMQ.
- Chống xử lý trùng bằng **Idempotent Consumer**: kiểm tra `eventId` đã tồn tại trong bảng `processed_events` chưa trước khi gửi email hay cấp chứng chỉ.

## 8. Bức tranh toàn cảnh
Biết ranh giới giữa đồng bộ (`PUT /progress`) và bất đồng bộ (`LessonCompletedEvent`) giúp kiến trúc `SpringCourseBE` luôn mượt và bền bỉ. Bài tiếp theo mổ xẻ **`docker-compose.yml` thật của dự án**, Buildpacks, Virtual Threads và AOT Cache.'
WHERE slug = 'messaging-bat-dong-bo-kafka-rabbitmq';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Hãy mở `docker-compose.yml` ngay tại thư mục gốc `JavaSpringCourse/` của bạn! Toàn bộ PostgreSQL 16 phục vụ dự án đang chạy ổn định trong container `spring-course-postgres` cổng **`5433`**. Bài học này đi từ chính file Docker thật đó đến cách đóng gói **`SpringCourseBE`** bằng **Cloud Native Buildpacks**, **Virtual Threads** và **AOT Cache (Java 25)**.

> **Ví dụ đời thường**: Docker giống như **container vận tải tiêu chuẩn quốc tế** — đóng hàng ở Windows (`localhost`), bốc lên tàu Linux hay cloud đều vừa khít không phải đóng lại kiện hàng. *Ranh giới ẩn dụ*: container giữ môi trường chạy giống nhau, nhưng vẫn phải **tách dữ liệu bền vững ra volume** (`postgres_data`) để khi tắt/xóa container không mất sạch bài học và tài khoản.

## 2. Chướng ngại đầu tiên
Trong chính môi trường của dự án này, cổng `5432` trên Windows đã bị một dịch vụ PostgreSQL cục bộ chiếm trước, gây lỗi `password authentication failed` khi `SpringCourseBE` kết nối vào Docker! Ngoài ra, nếu bạn chỉ copy file `.jar` thô vào image `ubuntu` nặng hàng trăm MB và chạy bằng quyền `root`, image sẽ vừa chậm deploy vừa kém an toàn.

## 3. Tại sao điều đó xảy ra?
Trên môi trường thật, ứng dụng phụ thuộc chặt vào phiên bản JDK, cổng mạng, healthcheck và thứ tự khởi động (backend chỉ nên kết nối khi PostgreSQL đã sẵn sàng). Chạy thủ công không qua container hóa khiến lỗi “chạy trên máy mình nhưng chết trên máy khác” lặp đi lặp lại.

## 4. Tìm ra giải pháp
Xem trực tiếp `docker-compose.yml` đang chạy của dự án:

```yaml
services:
  postgres:
    image: postgres:16-alpine
    container_name: spring-course-postgres
    restart: unless-stopped
    environment:
      POSTGRES_DB: ${POSTGRES_DB:-spring_course_lms}
      POSTGRES_USER: ${POSTGRES_USER:-postgres}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:-postgres}
    ports:
      - "${POSTGRES_PORT:-5433}:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER:-postgres} -d ${POSTGRES_DB:-spring_course_lms}"]
      interval: 5s
      timeout: 5s
      retries: 10

volumes:
  postgres_data:
```

Khi đóng gói `SpringCourseBE` thành Docker image chuẩn production mà **không cần tự viết Dockerfile dễ lỗi**, dùng **Cloud Native Buildpacks**:

```bash
./mvnw spring-boot:build-image
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tối ưu hiện đại | Cách bật | Lợi ích cho `SpringCourseBE` |
| --- | --- | --- |
| **Virtual Threads** (Java 21+) | `spring.threads.virtual.enabled: true` | Phục vụ hàng nghìn request I/O PostgreSQL nhẹ RAM |
| **Buildpacks** | `./mvnw spring-boot:build-image` | Tự tách layer dependencies, non-root user, vá bảo mật OS |
| **AOT Cache** (Java 25 / Boot 4.2) | Project Leyden training run | Rút ngắn mạnh thời gian startup trên Kubernetes / Cloud Run |

Lưu ý: Khi dùng Docker Compose trên mạng nội bộ giữa 2 container `backend` và `postgres`, backend kết nối qua tên service `jdbc:postgresql://postgres:5432/spring_course_lms` (cổng nội bộ `5432`), còn từ laptop Windows bên ngoài kết nối qua `localhost:5433`.

## 6. Chướng ngại tiếp theo
Đóng gói `postgres` trong Compose mà quên dòng `healthcheck` (`pg_isready`), container backend sẽ lao vào kết nối khi PostgreSQL mới khởi động được 1 giây và crash ngay với lỗi `Connection refused`.

## 7. Tiến hóa giải pháp
Kết hợp `healthcheck` (đã có sẵn trong `docker-compose.yml` của dự án) với `depends_on: postgres: condition: service_healthy`, luôn dùng `.env` để đổi cổng/secret không sửa code, và tách rõ `SpringCourseBE` + `SpringCourseFE` thành các image riêng khi triển khai lên cloud.

## 8. Bức tranh toàn cảnh
Từ `docker-compose.yml` đang chạy ở cổng `5433` đến Buildpacks, Virtual Threads và AOT Cache, bạn đã sẵn sàng vận hành cả hệ thống LMS gọn nhẹ và chuyên nghiệp. Bài cuối cùng tổng kết toàn bộ kiến trúc `SpringLeaf Cartoon Academy` và lộ trình mở rộng với **Spring AI**!'
WHERE slug = 'docker-cloud-native-buildpacks-va-aot-cache';

UPDATE lessons
SET content_markdown = '## 1. Bối cảnh & Mục tiêu
Chúc mừng bạn đã đi tới **bài học số 30/30** — và điều tuyệt vời nhất là toàn bộ những gì bạn học từ Mô-đun 1 đến Mô-đun 6 đều đang sống ngay trong chính dự án **`SpringLeaf Cartoon Academy`** trên máy bạn!

```text
JavaSpringCourse/
├── docker-compose.yml     (PostgreSQL 16-alpine, cổng 5433, volume bền vững)
├── SpringCourseBE/        (Java 21, Spring Boot, 3-layer: auth, course, lesson, health, common)
│   └── db/migration/      (Flyway V1 -> V17, 6 mô-đun, 30 bài, 60 check-ins, users, refresh_tokens)
└── SpringCourseFE/        (React 19, Vite, TypeScript, Tailwind v4, Stitch UI, Axios 401 refresh)
```

Bài cuối này giúp bạn nối mọi mảnh ghép thành bức tranh lớn và định hướng tính năng mở rộng cực thực tế: **Trợ lý hỏi đáp bài học với Spring AI (RAG) trên chính bảng `lessons` của dự án**!

> **Ví dụ đời thường**: Giống như một **thư viện có thêm thủ thư AI** — trước khi trả lời câu hỏi “Vì sao `AuthService.refresh` dùng `noRollbackFor`?”, thủ thư mở đúng kệ sách (`lessons` vector store) đọc lại đoạn bài học đó rồi mới trả lời kèm trích dẫn! *Ranh giới ẩn dụ*: thủ thư con người có thể suy đoán, còn RAG ép mô hình AI bám sát dữ liệu gốc từ bảng `lessons` để hạn chế bịa đặt (hallucination).

## 2. Chướng ngại đầu tiên
Nếu bạn gọi thẳng một LLM chung chung (không cung cấp ngữ cảnh dự án) để hỏi “Lớp nào trong `SpringCourseBE` xử lý lỗi `401`?”, mô hình sẽ bịa ra tên class không tồn tại trong repo của bạn.

## 3. Tại sao điều đó xảy ra?
Mô hình ngôn ngữ lớn (LLM) chỉ biết kiến thức công khai lúc huấn luyện, hoàn toàn **không biết mã nguồn riêng tư và 30 bài học** nằm trong PostgreSQL `spring_course_lms` của bạn.

## 4. Tìm ra giải pháp
Áp dụng kiến trúc **RAG (Retrieval-Augmented Generation)** với **Spring AI**:
1. **Ingestion**: chia nhỏ `lessons.content_markdown` của 30 bài học thành chunks, tạo embedding và lưu vào **`pgvector`** ngay trên PostgreSQL 16 (không cần thêm database mới!).
2. **Retrieval**: khi học viên hỏi trong trang `LessonReaderPage.tsx`, `SpringCourseBE` tìm top 3–5 đoạn bài học gần nhất theo ngữ nghĩa.
3. **Generation**: dùng `ChatClient` của Spring AI ghép ngữ cảnh thật vào prompt và trả lời kèm đường dẫn `lessonSlug`:

```java
@Service
public class LessonTutorService {

    private final ChatClient chatClient;
    private final VectorStore vectorStore;

    public LessonTutorService(ChatClient.Builder builder, VectorStore vectorStore) {
        this.chatClient = builder.build();
        this.vectorStore = vectorStore;
    }

    public String ask(String question) {
        List<Document> context = vectorStore.similaritySearch(question);
        String references = context.stream()
                .map(Document::getText)
                .collect(Collectors.joining("
---
"));

        return chatClient.prompt()
                .system("Chỉ trả lời dựa trên tài liệu bài học SpringLeaf sau:
" + references)
                .user(question)
                .call()
                .content();
    }
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Khía cạnh | Chatbot LLM trần | Spring AI + RAG trên bảng `lessons` |
| --- | --- | --- |
| Độ chính xác với repo | Dễ bịa tên file/hàm | Bám sát code `SpringCourseBE` thật |
| Cập nhật bài học mới | Phải train lại model | Chỉ cập nhật vector khi có migration mới |
| Kiểm soát bảo mật | — | Vẫn đi qua `SecurityFilterChain` + JWT 15p của dự án |

## 6. Chướng ngại tiếp theo
Đừng vội làm dự án quá lớn (microservices 10 service + Kubernetes + AI) ngay từ đầu. Nhiều học viên bị kẹt ở phần hạ tầng mà chưa hoàn thành được một sản phẩm hoàn chỉnh chạy từ đầu đến cuối.

## 7. Tiến hóa giải pháp
**Lộ trình Capstone gợi ý từ chính repo `SpringLeaf Cartoon Academy`:**
1. **Bước 1 (Vững nền — bạn đã làm xong)**: Modular monolith 3-layer (`auth`, `course`, `lesson`), PostgreSQL + Flyway, JWT 15p / Refresh 7 ngày HttpOnly Cookie, React/Vite UI.
2. **Bước 2 (Chất lượng sản xuất)**: Chuyển test sang Testcontainers 2.0, bật Actuator/Micrometer, thêm `@Version` chống ghi đè ghi chú cá nhân và `ADMIN` CRUD khóa học (`hasRole("ADMIN")`).
3. **Bước 3 (Mở rộng hiện đại)**: Redis cache cho nội dung bài học tĩnh, Kafka/RabbitMQ cho chứng chỉ PDF + email, OAuth2/MFA (Security 7), và trợ lý RAG với Spring AI + `pgvector`.

## 8. Bức tranh toàn cảnh
Bạn không chỉ vừa hoàn thành 30 bài học **Problem-Driven Teaching** — bạn đang cầm trong tay **một hệ thống Java Spring Boot + React hoàn chỉnh** để tự đọc, sửa, mở rộng và đưa thẳng vào CV xin việc. Chúc bạn luôn giữ niềm vui khám phá cơ chế gốc của phần mềm!

*Ghi chú nhãn hiệu: Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.*'
WHERE slug = 'mo-rong-spring-ai-va-lo-trinh-capstone';
