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
    (SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'),
    'actuator-opentelemetry-va-micrometer-2',
    1,
    'Quan sát hệ thống production với Actuator, Micrometer 2 và OpenTelemetry',
    'Xóa mù khi ứng dụng chạy production bằng 3 trụ cột Logs, Metrics, Traces thông qua starter OpenTelemetry tích hợp sẵn trong Spring Boot 4.2.',
    60,
    'Thiết lập health probes, đo lường hiệu năng bằng Micrometer 2 và truy vết phân tán với spring-boot-starter-opentelemetry.',
    'Khi người dùng báo hệ thống LMS "chậm lắm", đội kỹ thuật không biết nghẽn nằm ở câu SQL PostgreSQL, cuộc gọi HTTP dịch vụ ngoài hay bộ nhớ JVM.',
    '## 1. Mục tiêu

Khi ứng dụng chạy thật trên máy chủ hoặc Kubernetes, chúng ta muốn trả lời chính xác trong vòng 2 phút ba câu hỏi: *"Ứng dụng có đang sống khỏe không?"*, *"Bao nhiêu % request đang chậm trên 500ms?"*, và *"Độ trễ đó tốn ở bước nào trong luồng xử lý?"*.

## 2. Chướng ngại đầu tiên

Ở môi trường local, lập trình viên quen nhìn `console.log` hoặc gắn breakpoint trong IDE để gỡ lỗi. Nhưng trên production có 3 replica server đang phục vụ 500 request/giây, bạn không thể gắn debugger; còn nếu chỉ ghi dòng log văn bản rời rạc như `"Bat dau lay khoa hoc"`, rất khó ghép xem 20 dòng log đang xen kẽ nhau thuộc về cùng một request của học viên nào.

## 3. Tại sao điều đó xảy ra?

Hệ thống thiếu khả năng **Observability (Khả năng quan sát)** dựa trên ba trụ cột bổ trợ nhau:

- **Logs**: ghi lại sự kiện chi tiết đã xảy ra.
- **Metrics**: số liệu tổng hợp theo thời gian (RPS, tỷ lệ lỗi 5xx, độ trễ p95/p99, RAM heap).
- **Traces**: bản đồ hành trình đi xuyên qua HTTP → Service → SQL → HTTP ngoài với chung một mã **`traceId`**.

## 4. Tìm ra giải pháp

Trong **Spring Boot 4.2**, bạn không còn phải tự lắp ghép phức tạp bộ SDK OpenTelemetry thủ công như trước nữa. Hệ sinh thái cung cấp sẵn bộ ba tích hợp gọn gàng:

- **`spring-boot-starter-actuator`**: mở endpoint vận hành `/actuator/health/liveness`, `/actuator/health/readiness` và `/actuator/metrics`.
- **Micrometer 2**: lớp đo lường thống nhất xuất số liệu ra Prometheus/Grafana.
- **`spring-boot-starter-opentelemetry`**: auto-configuration chuẩn hóa cả Metrics, Logs và Distributed Traces theo chuẩn mở OpenTelemetry (OTLP).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy hình dung **Observability như bảng điều khiển trong buồng lái máy bay**. **Metrics** là đồng hồ tốc độ và mức nhiên liệu (cho biết xu hướng bất thường ngay lập tức). **Logs** là hộp đen ghi chi tiết từng thông báo. Còn **Traces** là **đường bay radar** gắn mã chuyến bay duy nhất (`traceId`): nhìn vào một vạch thời gian, bạn thấy ngay 10ms tốn ở Controller, 5ms ở Redis và 820ms kẹt ở một câu query SQL thiếu index!

*Giới hạn của phép ví von*: Bật trace 100% ở hệ thống lưu lượng rất cao (hàng chục nghìn RPS) sẽ tốn thêm CPU, bộ nhớ và chi phí lưu trữ backend tracing. Trên production lớn, người ta thường áp dụng **sampling** (ví dụ lấy mẫu 10% request bình thường, nhưng giữ lại 100% request có lỗi hoặc chậm).

**Before** (mở toàn bộ actuator nhạy cảm hoặc ghi log không có ngữ cảnh truy vết):

```yaml
management:
  endpoints:
    web:
      exposure:
        include: "*"
```

**After** (chỉ phơi bày đúng endpoint an toàn, bật Kubernetes probes và sampling hợp lý):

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
  tracing:
    sampling:
      probability: 0.1
```

*Lưu ý bảo mật quan trọng*: Không bao giờ mở công khai `/actuator/env`, `/actuator/heapdump` hay `/actuator/beans` ra Internet vì chúng có thể làm lộ khóa cấu hình hoặc dữ liệu trong bộ nhớ RAM.

## 6. Chướng ngại tiếp theo

Nhờ trace và metrics, bạn phát hiện ngay thủ phạm làm chậm API trang chủ: 90% lưu lượng là đọc lặp đi lặp lại đúng **danh sách 6 khóa học** nhưng lần nào cũng đánh xuống PostgreSQL!

## 7. Tiến hóa giải pháp

Khi một thao tác nghiệp vụ quan trọng cần đo đếm riêng (ví dụ thời gian tạo chứng chỉ hay số lượt hoàn thành bài học), hãy dùng **`ObservationRegistry`** (API thống nhất của Micrometer 2) thay vì gắn thủ công cả logger lẫn timer riêng biệt — nó tự sinh cả metric lẫn trace span cùng lúc.

## 8. Bức tranh toàn cảnh

Actuator, Micrometer 2 và `spring-boot-starter-opentelemetry` mang lại tầm nhìn xuyên suốt trên production. Giờ khi đã **đo được điểm nghẽn thật** (thay vì đoán mò), bài học tiếp theo sẽ giúp bạn tăng tốc độ đọc gấp nhiều lần bằng **Redis Caching và các chiến lược tránh dữ liệu cũ (stale data)**.',
    'Observability gồm 3 trụ cột: Logs (sự kiện), Metrics (số liệu tổng hợp), Traces (hành trình theo traceId).|Spring Boot 4.2 tích hợp sẵn spring-boot-starter-opentelemetry và Micrometer 2.|Chỉ mở các endpoint Actuator cần thiết (health, info, metrics, prometheus), tránh expose "*" ra công khai.|Dùng sampling hợp lý cho distributed tracing để cân bằng chi phí vận hành.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'),
    'caching-voi-redis-va-cache-patterns',
    2,
    'Caching với Redis và bài toán dữ liệu cũ (Cache Invalidation)',
    'Hiểu đúng chiến lược Cache-Aside, TTL, Redis JSON trên Spring Boot 4.2 và phòng tránh Cache Stampede.',
    55,
    'Áp dụng Spring Cache Abstraction + Redis đúng chỗ để giảm tải PostgreSQL mà không để người dùng đọc mãi dữ liệu cũ.',
    'Danh mục khóa học thay đổi vài lần một tuần nhưng mỗi giây có hàng trăm lượt đọc dội thẳng xuống PostgreSQL gây quá tải CPU database.',
    '## 1. Mục tiêu

Chúng ta muốn trang danh mục và chi tiết khóa học phản hồi trong vài mili-giây với tải đọc cao bằng cách giảm số lần truy vấn xuống PostgreSQL — trong khi vẫn đảm bảo khi quản trị viên sửa tiêu đề khóa học, học viên sớm nhìn thấy thông tin mới nhất.

## 2. Chướng ngại đầu tiên

Nếu đặt một `ConcurrentHashMap` ngay trong bộ nhớ RAM của máy chủ backend (local cache): khi chạy 3 replica server phía sau Load Balancer, sửa khóa học ở server 1 chỉ xóa được cache ở server 1 — hai server còn lại vẫn phục vụ nội dung cũ! Còn nếu quên đặt thời hạn hết hạn (TTL), bản ghi rác tích lũy dần làm tràn bộ nhớ JVM.

## 3. Tại sao điều đó xảy ra?

Bộ nhớ cục bộ không được chia sẻ giữa các tiến trình ứng dụng. Trong khi đó, dữ liệu ít đổi nhưng đọc cực nhiều (như danh sách khóa học công khai) lại rất lãng phí khi cứ phải lặp lại cùng một câu lệnh SQL trên PostgreSQL.

## 4. Tìm ra giải pháp

Đưa bộ nhớ đệm ra một kho **Redis dùng chung** bên ngoài ứng dụng và áp dụng mô hình **Cache-Aside** qua **Spring Cache Abstraction** (`@Cacheable`, `@CacheEvict`):

- Đọc dữ liệu: tìm trên Redis trước (**cache hit** → trả ngay trong ~1–2ms); không có (**cache miss**) → đọc PostgreSQL, lưu vào Redis kèm **TTL** (Time To Live), rồi trả kết quả.
- Cập nhật dữ liệu: ghi PostgreSQL xong thì **xóa khóa cache tương ứng** (`@CacheEvict`) để lần đọc sau tự nạp lại bản mới.

Spring Boot 4.2 còn hỗ trợ tích hợp mượt với **Redis JSON** và lưu trữ cấu trúc dữ liệu hiệu quả hơn.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem **Redis cache như cuốn sổ tay đặt ngay trên bàn làm việc**. Khi có ai hỏi địa chỉ 6 khóa học, bạn liếc sổ tay trên bàn (`Redis`) trả lời ngay trong 1 giây thay vì chạy xuống kho lưu trữ tầng hầm (`PostgreSQL`). Nếu có khóa học mới cập nhật, bạn gạch bỏ trang cũ trong sổ tay (`@CacheEvict`), và mỗi cuốn sổ đều có hạn sử dụng (`TTL`) để lỡ quên gạch thì thông tin cũ cũng tự được dọn đi.

*Giới hạn của phép ví von*: Dù Redis nhanh hơn PostgreSQL rất nhiều, khi một khóa cache cực "hot" (ví dụ trang chủ mùa khuyến mãi) **đúng giây vừa hết hạn TTL**, 500 request đồng thời cùng thấy *cache miss* và cùng ập xuống PostgreSQL một lúc (hiện tượng **Cache Stampede**). Lúc đó cần khóa phân tán/sync hoặc làm mới sớm trước khi hết hạn.

**Before**: Mọi request đều gọi trực tiếp PostgreSQL dù dữ liệu khóa học hầu như không đổi.

**After** (`@Cacheable` và `@CacheEvict` với cấu hình TTL rõ ràng):

```java
@Service
public class CachedCourseCatalogService {
    private final CourseRepository courseRepository;

    public CachedCourseCatalogService(CourseRepository courseRepository) {
        this.courseRepository = courseRepository;
    }

    @Cacheable(cacheNames = "courses", key = "#slug", sync = true)
    public CourseView getBySlug(String slug) {
        return courseRepository.findBySlugAndPublishedTrue(slug)
                .map(CourseView::from)
                .orElseThrow();
    }

    @CacheEvict(cacheNames = "courses", key = "#slug")
    public void evictCourse(String slug) {
    }
}
```

Đặt `sync = true` giúp hạn chế cache stampede ở mức từng node khi nhiều luồng cùng hỏi đúng một `slug` vừa hết hạn.

## 6. Chướng ngại tiếp theo

Tốc độ đọc đã tăng vọt! Nhưng ở luồng **ghi dữ liệu**, khi học viên hoàn thành khóa học, hệ thống phải: (1) lưu bản ghi vào PostgreSQL, (2) gửi email chúc mừng, (3) xuất tệp PDF chứng chỉ, và (4) cập nhật thống kê. Nếu làm tuần tự hết trong cùng một HTTP request, người dùng phải chờ xoay vòng 6–8 giây — và nếu máy chủ email tạm sập, **cả thao tác hoàn thành khóa học cũng lỗi theo**!

## 7. Tiến hóa giải pháp

Chỉ cache dữ liệu **ít thay đổi, đọc lặp lại nhiều** (không cache dữ liệu cá nhân nhạy cảm thiếu phân vùng khóa theo user, và tuyệt đối không cache số dư ví tiền). Khi dùng JSON serializer cho Redis trên Spring Boot 4.2, hãy đảm bảo dữ liệu lưu là các DTO `record` phẳng (không lưu trực tiếp JPA `@Entity` có quan hệ lazy proxy).

## 8. Bức tranh toàn cảnh

Redis Cache-Aside giúp giảm tải đọc rõ rệt cho PostgreSQL miễn luôn gắn TTL, xóa cache đúng chỗ và tránh nhầm lẫn lưu Entity lazy. Bài học tiếp theo giải quyết nghẽn luồng **ghi và tác vụ nặng** bằng **Messaging bất đồng bộ (Kafka / RabbitMQ)**.',
    'Ưu tiên Redis dùng chung thay vì HashMap cục bộ khi chạy nhiều replica server.|Mô hình Cache-Aside: @Cacheable khi đọc, @CacheEvict khi cập nhật và luôn đặt TTL.|Chú ý Cache Stampede (dùng sync = true hoặc chiến lược làm mới chủ động cho khóa hot).|Chỉ cache DTO record phẳng, không cache JPA Entity có lazy proxy.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'),
    'messaging-bat-dong-bo-kafka-rabbitmq',
    3,
    'Xử lý bất đồng bộ với Kafka/RabbitMQ và độ tin cậy của Event',
    'Tách các tác vụ chậm (email, PDF chứng chỉ, thống kê) ra khỏi HTTP request và xử lý bài toán gửi trùng hoặc mất sự kiện bằng Outbox & Idempotency.',
    60,
    'Biết khi nào cần Message Broker (RabbitMQ vs Kafka), tránh lỗi giao dịch kép (dual-write) và thiết kế consumer idempotent.',
    'Gọi đồng bộ gửi email và sinh PDF chứng chỉ ngay trong HTTP request khiến API chậm 5-8 giây và dễ sập dây chuyền khi dịch vụ phụ ngừng hoạt động.',
    '## 1. Mục tiêu

Chúng ta muốn ngay khi học viên nhấn hoàn thành khóa học, API trả về `200 OK` trong dưới 100ms — trong khi việc gửi email chúc mừng, sinh tệp chứng chỉ và cập nhật bảng thống kê diễn ra an toàn ở nền, tự thử lại nếu máy chủ email tạm chập chờn.

## 2. Chướng ngại đầu tiên

Nếu gọi trực tiếp hai hệ thống bên ngoài ngay trong luồng xử lý request:

```java
@Transactional
public void completeCourse(Long studentId, String courseSlug) {
    progressRepo.markCourseCompleted(studentId, courseSlug);
    emailClient.sendCongratulations(studentId, courseSlug);
    certificateClient.generatePdf(studentId, courseSlug);
}
```

Có tới ba thảm họa tiềm tàng: request chờ lâu gây giam connection pool PostgreSQL; nếu `emailClient` timeout sau 5 giây, dữ liệu hoàn thành khóa học bị rollback oan; và nếu `emailClient` thành công rồi bước `generatePdf` lỗi, email đã gửi đi không thể thu hồi!

## 3. Tại sao điều đó xảy ra?

Các dịch vụ đang bị **ghép nối đồng bộ theo thời gian (temporal coupling)**: tất cả phải cùng sống khỏe tại đúng cùng một giây thì thao tác của người dùng mới thành công.

## 4. Tìm ra giải pháp

Đặt một **Message Broker** (như **RabbitMQ** hoặc **Apache Kafka**) ở giữa để giao tiếp qua **sự kiện bất đồng bộ (event-driven)**:

- **RabbitMQ**: mạnh về hàng đợi tác vụ (work queue), định tuyến linh hoạt, xóa tin sau khi xử lý xong — rất hợp cho gửi email, xuất PDF.
- **Apache Kafka**: nhật ký sự kiện phân tán (distributed log), lưu giữ lịch sử cho phép nhiều dịch vụ đọc lại độc lập (event streaming, analytics quy mô lớn).

Đồng thời, thiết kế **consumer idempotent** (nhận cùng một sự kiện 2 lần vẫn chỉ sinh 1 chứng chỉ, gửi 1 email) vì đa số hệ thống messaging bảo đảm **at-least-once delivery** (có thể giao lặp khi mạng chập chờn).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng **quầy tiếp nhận đơn ở bưu điện**. Bạn không đứng chờ bưu tá lái xe giao thư tận tay người nhận rồi mới bước ra khỏi quầy! Bạn đưa bức thư kèm địa chỉ (`CourseCompletedEvent`) cho bưu điện đóng dấu nhận, rồi bạn đi làm việc khác ngay. Dù đường kẹt xe hay người nhận tạm vắng nhà, bưu điện vẫn giữ thư và thử giao lại (retry), và nếu quá số lần cho phép sẽ chuyển về kho thư hoàn (**Dead Letter Queue — DLQ**) để nhân viên xử lý riêng.

*Giới hạn của phép ví von*: Trong phần mềm tồn tại bài toán **Dual-Write**: nếu bạn lưu PostgreSQL xong nhưng **ngay mili-giây sau** máy chủ mất điện trước khi kịp gửi event vào Kafka, sự kiện sẽ bị mất! Để khắc phục triệt để, các hệ thống nghiêm túc dùng **Transactional Outbox Pattern** (ghi bản ghi sự kiện vào bảng `outbox_events` ngay trong cùng transaction PostgreSQL, rồi một tiến trình riêng đọc bảng đó đẩy sang broker).

**Before**: Gọi đồng bộ `emailClient` và `certificateClient` trong cùng `@Transactional` như ở Mục 2.

**After** (tách thành sự kiện bất đồng bộ rõ hợp đồng dữ liệu):

```java
public record CourseCompletedEvent(
        UUID eventId,
        Long studentId,
        String courseSlug,
        Instant completedAt
) {
}
```

Khi consumer nhận `CourseCompletedEvent`, nó kiểm tra `eventId` đã được xử lý chưa (bảng `processed_events` có unique constraint trên `event_id`). Nếu đã xử lý rồi thì bỏ qua an toàn — đảm bảo tính **idempotent** ngay cả khi broker giao lại bản tin.

## 6. Chướng ngại tiếp theo

Toàn bộ kiến trúc của hệ thống LMS giờ đã rất vững: từ IoC, REST API, JPA/Flyway, Security 7, Testcontainers 2.0 tới OpenTelemetry, Redis và Messaging. Câu hỏi vận hành kế tiếp: làm sao **đóng gói ứng dụng Spring Boot 4.2 thành container image nhẹ, bảo mật và khởi động nhanh chỉ trong tích tắc** để chạy trên cloud?

## 7. Tiến hóa giải pháp

Trong Spring Boot 4.2, có thêm **auto-configuration cho gRPC (từ bản 4.1)** phục vụ giao tiếp đồng bộ hiệu năng cực cao giữa các dịch vụ nội bộ khi cần hợp đồng nhị phân chặt chẽ (Protobuf). Hãy chọn đúng công cụ: REST/JSON cho API công khai, gRPC cho nội bộ yêu cầu độ trễ thấp, và Kafka/RabbitMQ cho tác vụ bất đồng bộ tách rời.

## 8. Bức tranh toàn cảnh

Bằng việc tách luồng phụ sang Message Broker, gắn DLQ, áp dụng Outbox khi cần độ tin cậy cao và viết consumer idempotent, bạn đã gỡ bỏ sự phụ thuộc dây chuyền giữa các dịch vụ. Bài học tiếp theo đưa ứng dụng lên hạ tầng thật với **Docker, Cloud Native Buildpacks (Ubuntu 26.04), Virtual Threads và AOT Cache (Java 25)**.',
    'Tách tác vụ nặng/chậm khỏi HTTP request bằng RabbitMQ (task queue) hoặc Kafka (event log).|Đa số broker đảm bảo at-least-once delivery nên consumer phải thiết kế idempotent (lọc trùng bằng eventId).|Cấu hình Dead Letter Queue (DLQ) để không làm mất sự kiện lỗi sau nhiều lần retry.|Dùng Transactional Outbox Pattern để giải quyết triệt để rủi ro dual-write giữa DB và Broker.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'),
    'docker-cloud-native-buildpacks-va-aot-cache',
    4,
    'Đóng gói Docker, Cloud Native Buildpacks, Virtual Threads và AOT Cache (Java 25)',
    'Tạo container image chuẩn production bằng một lệnh Buildpacks và tăng tốc khởi động đáng kể với AOT Cache (Project Leyden).',
    55,
    'Biết cách đóng gói Spring Boot 4.2 bằng Cloud Native Buildpacks (Ubuntu 26.04) và hiểu cơ chế tối ưu của Virtual Threads cùng AOT Cache.',
    'Tự viết Dockerfile thủ công chạy bằng quyền root, không phân lớp layer và ứng dụng JVM khởi động chậm làm trễ quá trình auto-scaling trên cloud.',
    '## 1. Mục tiêu

Chúng ta muốn biến mã nguồn Spring Boot 4.2 thành một container image **an toàn (không chạy root), nhỏ gọn, tận dụng cache layer** mà không phải bảo trì tệp Dockerfile phức tạp — đồng thời rút ngắn thời gian khởi động khi Kubernetes mở thêm bản sao ứng dụng (scale out).

## 2. Chướng ngại đầu tiên

Nhiều dự án copy một `Dockerfile` đơn giản 4 dòng:

```dockerfile
FROM openjdk:21
COPY target/app.jar app.jar
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

Cách này có ba vấn đề lớn: image phình to, chạy bằng quyền **root** (rủi ro bảo mật nghiêm trọng), và mỗi lần sửa 1 dòng code Java lại buộc Docker tải lại cả file fat-JAR 80MB thay vì chỉ đổi lớp class nhỏ bé của riêng dự án. Ngoài ra, ứng dụng Spring Boot thông thường mất vài giây nạp class và tạo Bean lúc khởi động.

## 3. Tại sao điều đó xảy ra?

Tệp fat-JAR gói chung hàng chục thư viện ít đổi (Spring, Hibernate, PostgreSQL driver) vào cùng một khối với code nghiệp vụ thay đổi liên tục. Về tốc độ khởi động, mỗi lần JVM bật lên đều phải phân tích, nạp và xác minh lại hàng nghìn class từ đầu.

## 4. Tìm ra giải pháp

Spring Boot 4.2 tích hợp bộ ba công cụ tối ưu hiện đại:

- **Cloud Native Buildpacks (`./mvnw spring-boot:build-image`)**: trên Spring Boot 4.2 sử dụng nền **Ubuntu 26.04**, tự tạo container image **không chạy root**, tự tách layer (dependencies riêng, app code riêng), tự cấu hình bộ nhớ JVM an toàn cho container mà không cần viết `Dockerfile`!
- **Virtual Threads** (`spring.threads.virtual.enabled: true` trên Java 21/25 LTS): giúp xử lý hàng nghìn yêu cầu I/O đồng thời (DB, HTTP client) với rất ít bộ nhớ so với platform thread truyền thống.
- **AOT Cache (Project Leyden, yêu cầu Java 25 LTS+)**: ghi lại kết quả nạp/liên kết class sau một lần chạy huấn luyện rồi tái sử dụng ngay ở lần khởi động thật — nhiều báo cáo kỹ thuật ghi nhận thời gian khởi động có thể rút ngắn đáng kể (tới dưới 1 giây ở một số dự án nhỏ/trung bình, tuy con số thực tế phụ thuộc từng ứng dụng).

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng **AOT Cache như chuẩn bị sẵn sơ đồ bàn tiệc trước giờ đón khách**. Không có AOT Cache, mỗi lần nhà hàng mở cửa (container khởi động), nhân viên phải dỡ từng thùng chén đĩa, tra xem đĩa nào đặt bên trái, cái nào bên phải. Với AOT Cache trên Java 25, bạn chạy thử một lượt huấn luyện (training run) để ghi lại sẵn vị trí tối ưu; tới khi đón khách thật, mọi thứ bày sẵn gần như tức thì!

*Giới hạn của phép ví von*: Nếu sau khi tạo AOT Cache mà bạn đổi classpath, nâng cấp thư viện hoặc thay đổi cờ JVM, cache cũ không còn khớp nữa và cần sinh lại trong pipeline build. Đồng thời, hãy luôn đo thực tế thời gian khởi động trên ứng dụng của bạn trước khi đánh đổi thêm phức tạp sang GraalVM Native Image (vốn compile chậm và hạn chế reflection động hơn).

**Before**: `Dockerfile` chạy bằng `root`, copy nguyên khối fat-JAR không tách layer như ở Mục 2.

**After** (một lệnh Buildpacks chuẩn Spring Boot 4.2 + bật Virtual Threads):

```yaml
spring:
  threads:
    virtual:
      enabled: true
```

```bash
./mvnw spring-boot:build-image
```

Với Spring Boot 4.2 + Java 25 LTS, pipeline CI của bạn có thể chạy thêm bước huấn luyện tạo tệp AOT Cache để mỗi container mới trên production khởi động nhanh mà vẫn giữ trọn sức mạnh của JVM tiêu chuẩn.

## 6. Chướng ngại tiếp theo

Hạ tầng đóng gói, quan sát và mở rộng đã sẵn sàng. Nhưng bức tranh hệ sinh thái Spring năm 2026 còn mở ra một nhánh mới hấp dẫn — **tích hợp mô hình ngôn ngữ lớn (Spring AI)** — và câu hỏi cuối cùng của cả lộ trình: *bạn nên tự tay xây dự án Capstone nào để biến 30 bài học này thành năng lực thật?*

## 7. Tiến hóa giải pháp

Khi bật Virtual Threads trên Java 21/25, hãy nhớ theo dõi hành vi của `connection pool` database (như HikariCP): 5.000 virtual thread cùng chạy được không có nghĩa là PostgreSQL chịu nổi 5.000 kết nối song song! Hãy giữ kích thước connection pool vừa phải và đo tải thực tế bằng công cụ load test trước khi mở rộng quy mô.

## 8. Bức tranh toàn cảnh

Từ `Dockerfile` thô sang Buildpacks không-root trên Ubuntu 26.04, kết hợp Virtual Threads và AOT Cache trên Java 25 LTS giúp ứng dụng Spring Boot 4.2 vừa nhẹ, vừa an toàn, vừa khởi động nhanh. Hãy cùng bước vào **bài học cuối cùng của toàn bộ khóa học: mở rộng với Spring AI và thiết kế dự án Capstone chuẩn 2026**.',
    'Cloud Native Buildpacks (./mvnw spring-boot:build-image) tạo image không-root, tách layer tối ưu trên nền Ubuntu 26.04 (Boot 4.2).|Virtual Threads tăng thông lượng cho tác vụ I/O nhưng không thay thế giới hạn của DB connection pool.|AOT Cache (Project Leyden) yêu cầu Java 25 LTS trở lên và giúp rút ngắn thời gian khởi động JVM.|Kiểm chứng thực tế bằng số liệu đo trước khi chuyển sang GraalVM Native Image.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-6-production-van-hanh-va-mo-rong'),
    'mo-rong-spring-ai-va-lo-trinh-capstone',
    5,
    'Định hướng mở rộng với Spring AI và lộ trình xây dự án Capstone chuẩn 2026',
    'Khép lại 30 bài học bằng bức tranh tổng thể: cách mở rộng thêm trợ lý AI (RAG/Tool Calling) bằng Spring AI và thiết kế Capstone End-to-End.',
    50,
    'Kết nối toàn bộ 6 mô-đun thành một kiến trúc backend hoàn chỉnh và biết cách mở rộng dự án với Spring AI cùng quy trình tự kiểm chứng.',
    'Học xong 30 bài lý thuyết nhưng không ghép lại thành một dự án xuyên suốt dễ khiến kiến thức rời rạc và nhanh quên.',
    '## 1. Mục tiêu

Chúng ta đã đi trọn hành trình từ một hàm `new SmtpEmailSender()` cứng nhắc ở Bài 1 (Mô-đun 1) tới một hệ thống backend sẵn sàng cho production ở Mô-đun 6. Mục tiêu cuối cùng là **nối toàn bộ 30 bài học thành một dự án Capstone thực tế** (ví dụ mở rộng chính nền tảng **Java & Spring Boot LMS** này hoặc hệ thống thương mại điện tử mini) và phác họa hướng nâng cấp tiếp theo với **Spring AI**.

## 2. Chướng ngại đầu tiên

Rất nhiều người học xong khóa backend rồi vẫn bị "tắc" trước màn hình IDE trống: không biết bắt đầu chia module từ đâu, không biết áp dụng cùng lúc JPA, Security 7, Testcontainers 2.0 và Actuator thế nào mà không bị rối. Mặt khác, nếu muốn thêm tính năng hỏi đáp thông minh trên tài liệu bài giảng, việc tự ghép hàng tá SDK của từng nhà cung cấp LLM khác nhau khiến mã nguồn phụ thuộc cứng trở lại — **y hệt bài toán chúng ta gặp ở Bài 1 của Mô-đun 1**!

## 3. Tại sao điều đó xảy ra?

Kiến thức rời rạc chỉ trở thành kỹ năng thật khi đi qua một **vòng lặp thiết kế → cài đặt → kiểm thử → quan sát → tối ưu** trên cùng một miền nghiệp vụ. Và ở mảng AI, mỗi nhà cung cấp (OpenAI, Gemini, Anthropic, Ollama) có REST API, token usage và cấu trúc gọi tool khác nhau nên rất dễ gây tight coupling nếu không có lớp trừu tượng chung.

## 4. Tìm ra giải pháp

**Với Spring AI** (tham chiếu sách *Spring AI in Action* của Craig Walls): Spring áp dụng lại đúng triết lý IoC/Abstraction từ Mô-đun 1 thông qua giao diện thống nhất **`ChatClient`**:

- Tách nghiệp vụ hỏi đáp khóa học khỏi nhà cung cấp mô hình cụ thể.
- Tích hợp sẵn mẫu **RAG (Retrieval-Augmented Generation)** để trợ lý trả lời bám sát nội dung bài học trong database thay vì bịa đặt.
- Hỗ trợ **Tool Calling** để mô hình gọi lại chính các Spring Bean/Service được phân quyền an toàn của bạn.

**Với Dự án Capstone chuẩn 2026** (học theo mô hình `initial/` và `complete/` của `spring-guides` và kiến trúc từ `spring-petclinic-rest`):

1. Khởi tạo bộ khung chuẩn với Spring Boot 4.2 + Java 25 LTS (hoặc Java 21 LTS) + PostgreSQL Docker Compose + Flyway.
2. Chia package theo feature (`auth/`, `course/`, `lesson/`, `enrollment/`, `common/`).
3. Triển khai lần lượt từ Mô-đun 1 → Mô-đun 6 bằng từng nhánh Git riêng.
4. Viết bộ test JUnit 6 + `RestTestClient` + Testcontainers 2.0 chạy tự động trên GitHub Actions CI.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy nhìn **Spring AI `ChatClient` như một phiên dịch viên tiêu chuẩn**: bạn vẫn nói đúng một cấu trúc câu hỏi Java (`prompt().user(...).call().content()`); dù phía sau bạn đổi mô hình từ nhà cung cấp A sang mô hình cục bộ chạy bằng Ollama, lớp dịch vụ LMS hầu như không phải sửa lại!

*Giới hạn của phép ví von*: Khác với cuộc gọi SQL cho kết quả chính xác tuyệt đối, mô hình LLM có tính **xác suất** (có thể trả lời sai hoặc tốn chi phí theo token). Vì vậy, trên production phải luôn kết hợp kiểm soát đầu ra (structured output), giới hạn ngân sách/rate limit, kiểm chứng nguồn RAG và theo dõi AI Observability qua OpenTelemetry.

**Before** (gọi thẳng SDK riêng của từng nhà cung cấp LLM, gắn chặt nghiệp vụ).

**After** (sử dụng lớp trừu tượng `ChatClient` của Spring AI):

```java
@Service
public class LessonTutorService {
    private final ChatClient chatClient;

    public LessonTutorService(ChatClient.Builder builder) {
        this.chatClient = builder.build();
    }

    public String explainObstacle(String lessonTitle, String question) {
        return chatClient.prompt()
                .user("Bai hoc: " + lessonTitle + ". Cau hoi: " + question)
                .call()
                .content();
    }
}
```

## 6. Chướng ngại tiếp theo

Khi bạn tự tay xuất bản khóa học hoặc mã nguồn Capstone công khai lên GitHub/Blog/YouTube, một yêu cầu bắt buộc thường bị bỏ quên là **tuân thủ bản quyền và nhãn hiệu**:

- Mã nguồn tham khảo từ `spring-guides` (Apache 2.0) hay repo GitHub Baeldung (MIT) phải giữ thông báo bản quyền gốc.
- Nội dung giảng giải phải **tự viết bằng lời của bạn** (tài liệu văn bản của Spring Guides dùng giấy phép *NoDerivatives* — không dịch nguyên văn).
- **Không dùng logo chiếc lá Spring** trên ảnh bìa hay chứng chỉ; luôn kèm dòng ghi chú chuẩn: *"Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con."*

## 7. Tiến hóa giải pháp

Checklist hoàn thiện Dự án Capstone của riêng bạn:

- **Core**: Constructor Injection, `@ConfigurationProperties` + `@Validated`, JSpecify `@NullMarked`.
- **Web API**: DTO `record`, Jakarta Validation 3.1, `ProblemDetail` RFC 9457, API Versioning gốc, OpenAPI 3.1.
- **Data**: `ddl-auto: validate`, Flyway migration sạch, không N+1, `@Version` cho tài nguyên cạnh tranh.
- **Security**: `SecurityFilterChain` Lambda DSL chuẩn Security 7, `DelegatingPasswordEncoder`, JWT ngắn hạn + Refresh Token / OAuth2 PKCE + MFA, CORS & `csrf.spa()`.
- **Quality**: JUnit 6, `@MockitoBean`, `RestTestClient`, Testcontainers 2.0 + `@ServiceConnection`, CI GitHub Actions.
- **Production**: Actuator probes, OpenTelemetry starter, Redis Cache-Aside, async event/DLQ, Buildpacks (`spring-boot:build-image`), Virtual Threads & AOT Cache (Java 25).

## 8. Bức tranh toàn cảnh

Chúc mừng bạn đã đi trọn **6 Mô-đun (30 bài học)** theo phương pháp **Problem-Driven Teaching**! Điều quý giá nhất bạn mang theo không phải là danh sách annotation thuộc lòng — mà là **tư duy truy nguyên gốc rễ**: mỗi công nghệ sinh ra đều để giải quyết một nỗi đau cụ thể, có cơ chế hoạt động rõ ràng, có giới hạn riêng, và luôn dẫn tới bước tiến hóa kế tiếp. Hãy bắt tay thực hành từng mô-đun trên chính mã nguồn này và kiểm chứng mọi kiến thức trực tiếp với tài liệu chính thức Spring Boot 4.2!',
    'Áp dụng lại nguyên lý abstraction của Mô-đun 1 khi tích hợp LLM bằng Spring AI ChatClient.|Thực hành Capstone theo vòng lặp: Thiết kế → Cài đặt → Testcontainers 2.0 → CI → Observability.|Đầu ra LLM mang tính xác suất: luôn kết hợp RAG, structured output, rate limit và AI Observability.|Tuân thủ bản quyền Apache 2.0/MIT, không dịch nguyên văn Spring Guides và không dùng logo Spring (Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.).',
    TRUE
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer) VALUES
(
    (SELECT id FROM lessons WHERE slug = 'actuator-opentelemetry-va-micrometer-2'),
    1,
    'REFLECTION',
    'Khi một API chậm bất thường trên production, vì sao cần kết hợp cả Metrics, Traces và Logs thay vì chỉ dùng mỗi Logs?',
    'Tự hỏi công cụ nào báo hiệu xu hướng bất thường, công cụ nào chỉ ra khâu nào chậm, và công cụ nào giữ chi tiết lỗi.',
    'Metrics cho biết tổng quan khi nào độ trễ p95/p99 tăng vọt; Traces (với traceId) bóc tách chính xác bao nhiêu ms tốn ở SQL hay HTTP ngoài; còn Logs ghi chi tiết ngữ cảnh nghiệp vụ và stack trace tại bước xảy ra lỗi.'
),
(
    (SELECT id FROM lessons WHERE slug = 'actuator-opentelemetry-va-micrometer-2'),
    2,
    'DEBUGGING',
    'Một kỹ sư bật management.endpoints.web.exposure.include="*" trên môi trường public để dễ debug. Rủi ro bảo mật nghiêm trọng nào xuất hiện?',
    'Nghĩ tới thông tin chứa trong /actuator/env và /actuator/heapdump.',
    'Kẻ tấn công có thể truy cập /actuator/env để dò cấu hình, /actuator/mappings để lập bản đồ API nội bộ, hoặc tải /actuator/heapdump lấy toàn bộ bộ nhớ RAM (chứa token, mật khẩu đang xử lý). Chỉ nên expose health, info, metrics, prometheus ở mạng phù hợp.'
),
(
    (SELECT id FROM lessons WHERE slug = 'caching-voi-redis-va-cache-patterns'),
    1,
    'DEBUGGING',
    'Khi chạy 3 bản sao Spring Boot đằng sau Load Balancer và dùng ConcurrentHashMap làm cache, người dùng F5 liên tục lúc thấy dữ liệu mới lúc thấy dữ liệu cũ. Vì sao?',
    'Kiểm tra xem 3 máy chủ có chia sẻ chung bộ nhớ Heap JVM hay không.',
    'Vì mỗi replica giữ một ConcurrentHashMap riêng trong RAM. Thao tác xóa cache khi cập nhật chỉ chạy trên 1 replica, để 2 replica kia vẫn giữ dữ liệu cũ. Cần dùng Redis dùng chung bên ngoài.'
),
(
    (SELECT id FROM lessons WHERE slug = 'caching-voi-redis-va-cache-patterns'),
    2,
    'PREDICTION',
    'Hiện tượng Cache Stampede xảy ra vào thời điểm nào và tùy chọn sync = true trên @Cacheable giúp giảm thiểu nó ra sao?',
    'Tưởng tượng khoảnh khắc một khóa cache rất nhiều người đọc đúng lúc hết hạn TTL.',
    'Cache Stampede xảy ra khi khóa hot hết hạn và hàng loạt request đồng thời bị cache miss cùng đánh xuống PostgreSQL. Đặt sync = true khiến trong mỗi JVM chỉ một luồng được nạp lại từ DB và ghi cache, các luồng còn lại đợi kết quả đó.'
),
(
    (SELECT id FROM lessons WHERE slug = 'messaging-bat-dong-bo-kafka-rabbitmq'),
    1,
    'REFLECTION',
    'Bài toán Dual-Write xảy ra khi ghi PostgreSQL xong rồi mới publish event sang Kafka. Hai rủi ro có thể phát sinh nếu ứng dụng sập đúng giữa hai bước là gì?',
    'Xem xét cả thứ tự ghi DB trước rồi gửi Kafka, và gửi Kafka trước rồi ghi DB.',
    'Nếu ghi DB trước rồi sập trước khi gửi Kafka: dữ liệu đã lưu nhưng event mất (không bao giờ gửi email/chứng chỉ). Nếu gửi Kafka trước rồi DB rollback: email đã gửi nhưng đơn hoàn thành không tồn tại. Khắc phục bằng Transactional Outbox Pattern.'
),
(
    (SELECT id FROM lessons WHERE slug = 'messaging-bat-dong-bo-kafka-rabbitmq'),
    2,
    'PREDICTION',
    'Vì sao một consumer Kafka/RabbitMQ bắt buộc phải thiết kế idempotent?',
    'Nhớ lại cam kết giao hàng phổ biến của broker khi mạng chập chờn.',
    'Broker thường bảo đảm at-least-once delivery: nếu consumer xử lý xong nhưng mạng đứt trước khi gửi xác nhận (ACK), broker sẽ giao lại chính sự kiện đó. Nếu không kiểm tra trùng (ví dụ unique eventId), học viên có thể nhận 2 email hoặc 2 chứng chỉ.'
),
(
    (SELECT id FROM lessons WHERE slug = 'docker-cloud-native-buildpacks-va-aot-cache'),
    1,
    'REFLECTION',
    'Vì sao Cloud Native Buildpacks (./mvnw spring-boot:build-image) trên Spring Boot 4.2 thường an toàn và tối ưu hơn một Dockerfile 4 dòng COPY app.jar thủ công?',
    'Chú ý tới quyền user chạy tiến trình, layer cache và phiên bản nền OS.',
    'Buildpacks tự tạo container chạy bằng non-root user, tự tách layer giữa dependency ít đổi và mã nguồn ứng dụng hay đổi để tăng tốc build/pull, đồng thời dựa trên nền Ubuntu 26.04 mới và cấu hình memory JVM phù hợp giới hạn container.'
),
(
    (SELECT id FROM lessons WHERE slug = 'docker-cloud-native-buildpacks-va-aot-cache'),
    2,
    'DEBUGGING',
    'Sau khi bật Virtual Threads (spring.threads.virtual.enabled: true), ứng dụng nhận được 3.000 request đồng thời nhưng lại báo lỗi HikariPool-1 - Connection is not available. Vì sao?',
    'Nhớ lại giới hạn của phép ví von về luồng nhẹ so với kết nối vật lý tới PostgreSQL.',
    'Virtual Threads giải quyết chi phí giữ thread ở JVM, nhưng không tự tăng khả năng chịu tải của PostgreSQL hay kích thước connection pool. Nếu 3.000 luồng cùng tranh 10 kết nối DB (nhất là khi có query chậm/N+1), pool vẫn cạn kiệt — phải tối ưu SQL, caching và đặt giới hạn hợp lý.'
),
(
    (SELECT id FROM lessons WHERE slug = 'mo-rong-spring-ai-va-lo-trinh-capstone'),
    1,
    'REFLECTION',
    'Sử dụng lớp trừu tượng ChatClient của Spring AI áp dụng lại nguyên lý cốt lõi nào từ Mô-đun 1?',
    'Nhớ lại câu chuyện thay đổi nhà cung cấp email ở Bài 1.',
    'Áp dụng nguyên lý tách nghiệp vụ khỏi triển khai cụ thể qua abstraction (tương tự Dependency Inversion / DI), giúp đổi nhà cung cấp mô hình LLM mà không phải viết lại logic tầng Service.'
),
(
    (SELECT id FROM lessons WHERE slug = 'mo-rong-spring-ai-va-lo-trinh-capstone'),
    2,
    'REFLECTION',
    'Khi xuất bản công khai bộ giáo trình hoặc dự án Capstone học theo Spring Guides, hai nguyên tắc bản quyền/nhãn hiệu nào bắt buộc phải tuân thủ?',
    'Nhớ lại quy tắc giấy phép NoDerivatives của văn bản Spring Guides và quy định nhãn hiệu của Broadcom.',
    'Không dịch nguyên văn hay biên tập lại câu chữ hướng dẫn từ spring.io/guides (chỉ được tự viết bằng lời của mình; mã nguồn Apache 2.0/MIT thì giữ nguyên thông báo bản quyền). Đồng thời không dùng logo chiếc lá Spring và luôn kèm ghi chú: "Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con."'
);
