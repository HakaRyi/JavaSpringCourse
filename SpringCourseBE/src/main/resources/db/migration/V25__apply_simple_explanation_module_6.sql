UPDATE lessons
SET title = 'Quan sát hệ thống production với Actuator, Micrometer 2 và OpenTelemetry',
    summary = 'Thấy rõ giới hạn của HealthController tự viết khi PostgreSQL sập, và cách nâng cấp lên bộ đồng hồ theo dõi sức khỏe chuẩn production (Actuator, Metrics, Traces).',
    teaching_goal = 'Hiểu 3 trụ cột quan sát hệ thống (Logs, Metrics, Traces), phân biệt liveness vs readiness probe và biết bảo vệ các đường dẫn /actuator nhạy cảm.',
    problem_statement = 'HealthController tự viết luôn trả về chữ "UP" ngay cả khi PostgreSQL cổng 5433 đã tắt — và khi API chậm, bạn không biết chậm ở tầng Filter, Service hay SQL.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Quan sát hệ thống (Observability)** là gắn bộ đồng hồ đo để biết máy chủ đang khỏe hay mệt, chậm ở khâu nào và lỗi từ đâu. Trong hệ sinh thái Spring, bộ công cụ chuẩn gồm **Actuator** (khám sức khỏe thật), **Micrometer 2** (đo số liệu tốc độ) và **OpenTelemetry** (lần theo dấu vết từng yêu cầu).

Mở thử **`health/controller/HealthController.java`** của dự án `SpringCourseBE`! Hiện tại nó chỉ là một hàm rất ngắn trả về `{ "status": "UP", "service": "spring-course-lms" }`. Nhưng thử nghĩ xem: **nếu PostgreSQL cổng `5433` đột ngột sập, `HealthController` vẫn hồn nhiên cười bảo `"UP"`** dù chẳng học viên nào đăng nhập được!

## 2. Rắc rối thực tế khi chưa có nó
Một buổi tối, 50 học viên cùng nhắn tin: *“Trang đọc bài học quay tròn 5 giây rồi mới hiện!”*

Nếu không có số liệu đo (Metrics) và dấu vết (Traces), bạn ngồi nhìn file log chỉ thấy những dòng chữ rời rạc và **mò kim đáy bể**: chậm do `JwtAuthenticationFilter`? Do câu SQL ở `LessonProgressRepository`? Hay do PostgreSQL đã hết kết nối trống?

## 3. Tại sao rắc rối này lại xảy ra?
Một hàm trả JSON tĩnh `"UP"` không hề hỏi thăm tình trạng thật của database, không ghi nhận thống kê tốc độ phản hồi (như 95% request mất bao nhiêu mili-giây), và không có **mã theo dõi (`traceId`)** nối liền một lần bấm từ React tới tận câu SQL bên trong PostgreSQL.

## 4. Ví dụ đời thường để dễ hình dung
- **`HealthController` hiện tại** giống như hỏi nhân viên bảo vệ “Quán có mở cửa không?” — anh ấy chỉ nhìn cái biển “OPEN” mà không biết trong bếp **đã hết gas (PostgreSQL sập)**.
- **Actuator + Micrometer + OpenTelemetry** giống như **bảng đồng hồ xe hơi đầy đủ**: đèn báo xăng, kim nhiệt độ máy, đồng hồ tốc độ và hộp đen ghi lại hành trình từng khúc cua!

> **Giới hạn của phép ẩn dụ:** Bảng đồng hồ xe hơi nằm **trong buồng lái** cho tài xế xem thôi. Trên Internet, tuyệt đối không được mở công khai các đường dẫn nhạy cảm như `/actuator/env` (chứa mật khẩu/secret) cho người lạ xem!

## 5. Cách dự án SpringCourseBE giải quyết
Để nâng cấp từ `HealthController.java` tĩnh lên chuẩn production, bạn thêm gói **`spring-boot-starter-actuator`** và cấu hình gọn trong `application.yml`:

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

Ngay lập tức hệ thống có 2 tín hiệu khám sức khỏe cực kỳ hữu ích:
- **`/actuator/health/liveness`:** Ứng dụng Java còn sống không? (Nếu bị treo cứng → hệ thống tự khởi động lại container.)
- **`/actuator/health/readiness`:** Kết nối **PostgreSQL `spring_course_lms`** đã sẵn sàng đón khách chưa? (Nếu DB đang khởi động lại → tạm ngắt không đẩy thêm khách vào.)

Và trong `SecurityConfig.java`, ta chỉ mở công khai `/actuator/health/**`, còn `metrics` và `prometheus` khóa lại chỉ cho mạng nội bộ giám sát!

## 6. Cách hoạt động từng bước
1. **Nhật ký (Logs):** Ghi lại từng sự kiện lỗi cụ thể dạng JSON có cấu trúc.
2. **Số liệu đo (Metrics — Micrometer 2):** Đếm liên tục số lượt gọi API, tỷ lệ lỗi `401`/`500`, thời gian phản hồi trung bình của từng endpoint `/api/v1/lessons/{slug}`.
3. **Dấu vết (Traces — OpenTelemetry):** Gắn 1 mã `traceId` duy nhất khi yêu cầu bước vào Backend, đo rõ: *kiểm tra JWT mất 1 ms, Service mất 2 ms, câu SQL PostgreSQL mất 48 ms* → nhìn phát biết ngay thủ phạm!

## 7. Cạm bẫy hay gặp & Cách tránh
**Sai lầm chết người:** Viết `management.endpoints.web.exposure.include: "*"` rồi mở công khai ra Internet! Kẻ xấu chỉ cần gọi `/actuator/env` hoặc `/actuator/heapdump` là **đọc sạch `JWT_SECRET` và mật khẩu database** của dự án! Hãy luôn chỉ mở đúng các mục cần thiết (`health,prometheus`) và tách cổng quản trị nội bộ nếu chạy trên cloud.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Hãy dùng Actuator để kiểm tra sức khỏe thật của PostgreSQL thay vì JSON `"UP"` tĩnh, kết hợp Logs–Metrics–Traces để tìm nhanh điểm chậm, và tuyệt đối khóa các đường dẫn `/actuator` nhạy cảm.**

Bây giờ giả sử bạn nhìn đồng hồ đo thấy trang đọc bài học rất đông người xem — mà nội dung chữ của 36 bài học lại hầu như không bao giờ thay đổi. Có nhất thiết 1.000 người xem phải đọc lại từ ổ cứng PostgreSQL 1.000 lần không? Ta sẽ tăng tốc nó bằng **bộ nhớ đệm Redis** ở **Bài 6.2**!',
    key_takeaways = 'Spring Boot Actuator tự kiểm tra thật kết nối PostgreSQL, ổ đĩa và xuất số liệu tốc độ API thay cho HealthController tĩnh|Phân biệt rõ liveness (app còn sống không) và readiness (đã sẵn sàng nhận khách kết nối DB chưa)|Ba trụ cột theo dõi hệ thống gồm Nhật ký (Logs), Số liệu đo (Metrics - Micrometer 2) và Dấu vết đường đi (Traces - OpenTelemetry)|Không bao giờ mở công khai /actuator/env hay /actuator/heapdump ra Internet vì lộ bí mật hệ thống'
WHERE slug = 'actuator-opentelemetry-va-micrometer-2';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao trên môi trường chạy thật, `HealthController` tự viết trong `SpringCourseBE` (`return Map.of("status", "UP")`) lại chưa đủ tin cậy?',
    hint = 'Hãy nghĩ chuyện gì xảy ra khi container PostgreSQL cổng `5433` bị dừng đột ngột.',
    answer = 'Vì `HealthController` luôn trả về `"UP"` mà **không hề kiểm tra kết nối PostgreSQL** hay các phụ thuộc thật. Actuator tự chạy kiểm tra kết nối DB thật (`DataSourceHealthIndicator`) và tách rõ `liveness` / `readiness`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'actuator-opentelemetry-va-micrometer-2')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Một bạn đồng đội cấu hình `management.endpoints.web.exposure.include: "*"` và mở `permitAll()` cho `/actuator/**` để tiện kiểm tra trên server thật. Rủi ro lớn nhất là gì?',
    hint = 'Nghĩ tới những thông tin nằm trong `/actuator/env` hay `/actuator/heapdump`.',
    answer = 'Làm **lộ toàn bộ cấu hình bí mật của hệ thống** như `JWT_SECRET`, mật khẩu PostgreSQL và trạng thái bộ nhớ RAM cho bất kỳ ai trên Internet!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'actuator-opentelemetry-va-micrometer-2')
  AND question_order = 2;

UPDATE lessons
SET title = 'Caching với Redis và bài toán dữ liệu cũ (Cache Invalidation)',
    summary = 'Tăng tốc đọc 36 bài học bằng bộ nhớ đệm Redis — học quy tắc sống còn tách riêng phần bài học dùng chung (tĩnh) và phần ghi chú cá nhân (động) để không bao giờ lộ dữ liệu.',
    teaching_goal = 'Biết áp dụng mô hình Cache-Aside (@Cacheable / @CacheEvict) đúng ranh giới dữ liệu tĩnh vs dữ liệu riêng của từng học viên.',
    problem_statement = 'Đọc lại 8.000 ký tự Markdown của bài học từ PostgreSQL hàng nghìn lần gây lãng phí; nhưng nếu cache ẩu cả đối tượng LessonDetailResponse thì rất dễ làm lộ ghi chú riêng của người khác!',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Bộ nhớ đệm (Cache — thường dùng Redis)** là một kho lưu tạm tốc độ siêu nhanh nằm trên RAM. Thay vì câu hỏi nào cũng chạy tận xuống ổ cứng PostgreSQL hỏi lại, hệ thống cất sẵn câu trả lời phổ biến vào Redis để trả lại gần như ngay lập tức (~1 mili-giây).

Hãy nhìn vào dữ liệu thật của `SpringLeaf`:
- **Phần ít thay đổi (dùng chung):** thông tin 7 mô-đun, nội dung Markdown của 36 bài học, 72 câu Check-in. Ai mở cũng thấy y chang nhau!
- **Phần riêng của từng người:** dấu tick đã hoàn thành và **ghi chú cá nhân** (`lesson_progress`).

Ranh giới này chính là chìa khóa vàng để dùng Redis vừa nhanh vừa an toàn tuyệt đối!

## 2. Rắc rối thực tế khi chưa có nó
Nếu có 1.000 học viên cùng mở bài `1.1` (`ioc-di-va-application-context`) một buổi sáng, PostgreSQL phải đọc đi đọc lại cùng một đoạn văn bản dài gần 9.000 ký tự tận **1.000 lần** — hoàn toàn lãng phí!

Nhưng nếu bạn vội gắn `@Cacheable("lessonDetail")` lên thẳng hàm `LessonService.getLessonDetail(slug, learnerKey)` mà quên đưa `learnerKey` vào khóa cache, **thảm họa lập tức xảy ra**: học viên B mở bài `1.1` và **đọc thấy nguyên ghi chú cá nhân của học viên A**!

## 3. Tại sao rắc rối này lại xảy ra?
Vì Redis chỉ trả lại đúng thứ bạn đã cất vào tương ứng với **khóa (Cache Key)**. Việc nhét chung “dữ liệu công khai của bài học” với “ghi chú riêng tư của học viên” vào một gói cache là một trong hai bài toán khó nhất khi dùng cache (cùng với việc **xóa cache cũ khi dữ liệu gốc đổi — Cache Invalidation**).

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **tờ thực đơn ép nhựa đặt ngay trên mỗi bàn ăn**:
- 100 bàn khách đến xem giá món đều đọc thẳng từ tờ thực đơn đó (Redis Cache), không cần chạy vào bếp hỏi đầu bếp (PostgreSQL) 100 lần.
- Nhưng **yêu cầu ăn uống riêng của từng bàn** (“bàn 3 không hành, ghi chú dị ứng”) thì ghi trên **phiếu order riêng của từng bàn** — tuyệt đối không viết chung lên tờ thực đơn ép nhựa!

> **Giới hạn của phép ẩn dụ:** Khi quán đổi giá phở, chủ quán tự tay thay tờ thực đơn mới. Trong code, nếu admin cập nhật bài học mà quên xóa cache cũ (`@CacheEvict`) hoặc đặt thời hạn sống (`TTL`), học viên sẽ đọc phải **nội dung bài học cũ**!

## 5. Cách dự án SpringCourseBE giải quyết
Cách cực kỳ sạch và an toàn trong `LessonService.java` là **tách làm 2 mảnh rồi ghép lại**:

1. **Cất phần bài học tĩnh dùng chung vào Redis** (khóa chỉ là `lessonSlug`, cả 10.000 người dùng chung đúng 1 ô nhớ):
```java
@Cacheable(value = "lessonContent", key = "#lessonSlug")
public LessonStaticContent getStaticLessonContent(String lessonSlug) {
    Lesson lesson = lessonRepository.findBySlugWithCourse(lessonSlug)
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + lessonSlug));
    return LessonStaticContent.from(lesson);
}
```

2. **Đọc tiến độ và ghi chú riêng trực tiếp từ PostgreSQL** theo `(lessonId, learnerKey)` (rất nhẹ vì chỉ là 1 dòng duy nhất).
3. **Ghép lại thành `LessonDetailResponse`** trả về React.
4. **Khi Admin sửa bài học**, gọi xóa ngay bản cũ trên Redis:
```java
@CacheEvict(value = "lessonContent", key = "#lessonSlug")
public void updateLessonContent(String lessonSlug, UpdateLessonRequest request) {
}
```

## 6. Cách hoạt động từng bước
Mô hình này gọi là **tự kiểm tra cache trước (Cache-Aside)**:
1. Học viên mở bài `1.1` → hệ thống hỏi Redis trước theo khóa `lessonContent::ioc-di-va-application-context`.
2. **Nếu có sẵn (Cache Hit):** Lấy ngay nội dung Markdown trong ~1 ms → hỏi thêm đúng 1 dòng tiến độ cá nhân từ PostgreSQL → trả về!
3. **Nếu chưa có (Cache Miss):** Đọc từ PostgreSQL → cất vào Redis kèm thời hạn tự xóa (**TTL**, ví dụ 1 giờ) → trả về cho các bạn sau dùng chung!

## 7. Cạm bẫy hay gặp & Cách tránh
- **Đàn đông ập vào đúng lúc hết hạn (Cache Stampede):** Khi một bài hot vừa hết hạn TTL, hàng nghìn người cùng thấy trống và lao xuống PostgreSQL cùng lúc. Cách giảm tải: thêm độ lệch ngẫu nhiên vài phút cho TTL (jitter) và bật `sync = true` trên `@Cacheable` cho ứng dụng 1 máy.
- **Lỡ Redis bị tắt bảo trì:** Thiết kế đường dự phòng để khi Redis lỗi tạm thời, app vẫn lùi về đọc PostgreSQL thay vì sập toàn bộ.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Chỉ đưa phần dữ liệu dùng chung (như nội dung 36 bài học) vào Redis và luôn tách riêng phần dữ liệu cá nhân (`personalNotes`) đọc từ PostgreSQL — nhớ kèm TTL và `@CacheEvict` khi sửa dữ liệu.**

Giờ tới một tình huống thực tế khác ngay tại nút **“Đánh dấu hoàn thành”** trong `LessonReaderPage.tsx`: sau này nếu ta muốn **gửi email chúc mừng**, **tính chuỗi ngày học**, và **xuất file PDF chứng chỉ** ngay khi học viên học xong — làm sao để nút đó vẫn bấm ăn ngay trong chưa đầy 50 ms? Mời bạn sang **Bài 6.3: Xử lý bất đồng bộ với Kafka/RabbitMQ**!',
    key_takeaways = 'Bộ nhớ đệm (Cache / Redis) lưu sẵn kết quả thường dùng ngay trên RAM để trả lời cực nhanh (~1 ms)|Chỉ cache chung phần dữ liệu KHÔNG gắn riêng người dùng (như 7 khóa học, 36 nội dung bài học Markdown)|Phần tiến độ và ghi chú cá nhân (personalNotes) phải đọc riêng theo từng học viên từ PostgreSQL|Đặt thời hạn hết hạn (TTL) và xóa cache (@CacheEvict) ngay khi admin sửa nội dung bài học'
WHERE slug = 'caching-voi-redis-va-cache-patterns';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Nếu ai đó gắn `@Cacheable(value = "lessonDetail", key = "#lessonSlug")` lên thẳng hàm `getLessonDetail(lessonSlug, learnerKey)` mà quên tách phần tiến độ cá nhân, hậu quả nghiêm trọng nào sẽ xảy ra?',
    hint = 'Khóa cache chỉ có `lessonSlug` (không có `learnerKey`) nên mọi học viên mở bài đó đều nhận lại cùng 1 kết quả!',
    answer = 'Sẽ bị **lộ ghi chú cá nhân và trạng thái hoàn thành chéo giữa các học viên**! Học viên A mở trước sẽ khiến kết quả chứa `personalNotes` của A lưu vào Redis, rồi học viên B mở sau nhận nhầm đúng ghi chú của A.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'caching-voi-redis-va-cache-patterns')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Khi áp dụng Redis cache cho 36 bài học của `SpringLeaf` bằng cách tách tĩnh/động, chỉ cần lưu bao nhiêu key nội dung bài học trên Redis dù có 50.000 học viên?',
    hint = 'Nhớ lại rằng nội dung bài học dùng chung cho mọi người.',
    answer = 'Chỉ đúng **36 key** (tương ứng 36 bài học)! Cực kỳ tiết kiệm RAM và đạt tỷ lệ trúng cache (Cache Hit) rất cao.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'caching-voi-redis-va-cache-patterns')
  AND question_order = 2;

UPDATE lessons
SET title = 'Xử lý bất đồng bộ với Kafka/RabbitMQ và độ tin cậy của Event',
    summary = 'Giải quyết bài toán nút “Đánh dấu hoàn thành” bị chậm khi phải gửi email và tạo chứng chỉ PDF — dùng sự kiện LessonCompletedEvent gửi qua hàng đợi tin nhắn.',
    teaching_goal = 'Biết phân biệt việc nên làm ngay (đồng bộ) với việc nên đẩy sang nền (bất đồng bộ), hiểu rủi ro mất/trùng tin nhắn và biết cách chống bằng Outbox & Idempotency.',
    problem_statement = 'Nếu nhồi việc gửi email chúc mừng và xuất file PDF chứng chỉ vào thẳng hàm LessonService.updateProgress(), API lưu tiến độ sẽ chậm 3–5 giây và sập lây khi dịch vụ email lỗi.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Nhắn tin bất đồng bộ (Async Messaging — Kafka/RabbitMQ)** là cách ứng dụng chính **gửi một tờ “thông báo sự kiện”** vào hàng đợi trung gian rồi trả lời người dùng ngay lập tức, còn những việc phụ tốn thời gian sẽ do các bộ phận khác âm thầm nhặt ra làm ở phía sau.

Hãy nhìn hàm `LessonService.updateProgress(...)` trong dự án `SpringCourseBE`. Hiện tại nó chỉ ghi 1 dòng vào bảng `lesson_progress` nên cực nhanh. Nhưng thử tưởng tượng sau này sản phẩm muốn mỗi khi học viên hoàn thành bài học thì tự động:
1. Gửi email chúc mừng khi xong cả 1 mô-đun.
2. Cộng điểm chuỗi ngày học (streak).
3. Xuất file PDF chứng chỉ khi xong cả 36/36 bài!

## 2. Rắc rối thực tế khi chưa có nó
Nếu bạn gọi thẳng `emailService.send(...)` và `pdfService.generate(...)` ngay **bên trong** hàm `@Transactional updateProgress(...)`:
- Học viên bấm nút **Đánh dấu hoàn thành** xong phải ngồi chờ quay tròn 4–5 giây!
- Giao dịch PostgreSQL bị **giữ mở suốt lúc chờ server email trả lời**, làm nghẽn kết nối database của tất cả người học khác.
- Tệ nhất: dịch vụ email bảo trì ném lỗi → Spring rollback luôn cả tiến độ bài học bạn vừa lưu!

## 3. Tại sao rắc rối này lại xảy ra?
Vì gọi hàm trực tiếp (đồng bộ) **buộc chặt tốc độ và số phận** của chức năng cốt lõi (lưu tiến độ học) vào tất cả các chức năng phụ. Chỉ cần một mắt xích phụ bị chậm hay hỏng là cả dây chuyền kéo nhau đứng lại.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng **quầy thu ngân quán trà sữa**:
- Bạn trả tiền xong (lưu `lesson_progress` vào PostgreSQL) → thu ngân **in ngay tờ hóa đơn đưa bạn** (trả `200 OK` trong 30 ms) và **kẹp tờ phiếu đặt món lên thanh ray** (gửi `LessonCompletedEvent` vào Kafka/RabbitMQ).
- Bạn đứng ra góc bàn chờ thoải mái; phía sau nhân viên pha chế (Consumer) lần lượt nhặt phiếu làm trà, làm chứng chỉ, gửi email — dù máy in tem có kẹt 10 giây thì thu ngân vẫn tính tiền cho khách sau ngon lành!

> **Giới hạn của phép ẩn dụ:** Tờ phiếu giấy ở quán có thể bị rơi mất hoặc pha nhầm 2 ly giống hệt nhau. Trong phần mềm phân tán, ta cần kỹ thuật **chống mất (Outbox)** và **chống làm trùng (Idempotency)** để không bao giờ gửi nhầm 2 email chúc mừng cho 1 bài học!

## 5. Cách dự án SpringCourseBE giải quyết
Định nghĩa một gói sự kiện bất biến bằng Java `record`:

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

Sau khi `LessonService.updateProgress(...)` lưu xong tiến độ, nó chỉ cần phát đi `LessonCompletedEvent` lên kênh `lms.lesson.completed`. Phía sau, một dịch vụ cấp chứng chỉ độc lập lắng nghe kênh đó:

```java
@KafkaListener(topics = "lms.lesson.completed", groupId = "certificate-service")
public void handleLessonCompleted(LessonCompletedEvent event) {
    certificateService.checkAndIssueIfAllModulesDone(event.learnerKey());
}
```

Sau này muốn thêm tính năng cộng điểm hay gửi thông báo đẩy, bạn **chỉ cần gắn thêm người nghe mới** chứ không phải đụng vào code lưu tiến độ trong `LessonService.java` nữa!

## 6. Cách hoạt động từng bước
1. Học viên bấm “Đánh dấu hoàn thành” trên `LessonReaderPage.tsx`.
2. `LessonService` lưu vào PostgreSQL rồi trả lời giao diện ngay (`< 50 ms`).
3. Sự kiện `LessonCompletedEvent` được đẩy sang **Kafka hoặc RabbitMQ** (hàng đợi bền vững).
4. Các dịch vụ phụ (Email, Chứng chỉ, Streak) từ từ nhặt sự kiện về xử lý; nếu dịch vụ email đang tắt bảo trì thì tin nhắn vẫn nằm ngoan trong hàng đợi chờ lúc bật lại!

## 7. Cạm bẫy hay gặp & Cách tránh
Hai bài toán kinh điển khi dùng hàng đợi tin nhắn:
1. **Chống mất sự kiện (Outbox Pattern):** Nếu PostgreSQL vừa lưu xong nhưng máy chủ mất điện đúng tích tắc trước khi kịp gửi tin sang Kafka → mất sự kiện! Cách khắc phục: ghi sự kiện vào bảng `outbox_events` **trong cùng 1 giao dịch** với `lesson_progress`, rồi có một luồng nền đẩy từ bảng đó sang Kafka sau.
2. **Chống xử lý trùng (Idempotency):** Mạng chập chờn có thể khiến broker gửi lại cùng 1 `LessonCompletedEvent` hai lần. Cách khắc phục: luôn kiểm tra mã **`eventId`** — nếu đã xử lý rồi thì bỏ qua, không gửi email chúc mừng lần 2!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Việc gì người dùng cần thấy ngay (lưu `lesson_progress`) thì làm đồng bộ; việc phụ tốn thời gian (email, chứng chỉ PDF) thì phát sự kiện qua Kafka/RabbitMQ để xử lý nền, nhớ kèm Outbox và kiểm tra trùng `eventId`.**

Giờ hãy quay ra nhìn chính file **`docker-compose.yml`** ở thư mục gốc dự án! Làm sao để đóng gói toàn bộ `SpringCourseBE` + PostgreSQL cổng `5433` thành các “thùng chứa” chạy giống hệt nhau trên mọi máy tính và khởi động thật nhanh? Ta cùng sang **Bài 6.4: Docker, Buildpacks & AOT Cache**!',
    key_takeaways = 'Gửi sự kiện bất đồng bộ qua Kafka/RabbitMQ giúp API chính phản hồi cực nhanh (< 50 ms) và không chết lây theo dịch vụ phụ|Chỉ lưu lesson_progress đồng bộ trong PUT /progress, rồi phát LessonCompletedEvent cho các dịch vụ phụ tự lắng nghe|Dùng mẫu hộp thư đi (Outbox Pattern) để tránh tình huống lưu DB xong nhưng app sập trước khi kịp gửi sự kiện|Dịch vụ nhận tin nhắn phải chịu được việc nhận trùng (Idempotent Consumer) bằng cách kiểm tra eventId'
WHERE slug = 'messaging-bat-dong-bo-kafka-rabbitmq';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Nếu bạn gọi đồng bộ `emailService.send(...)` ngay bên trong `@Transactional LessonService.updateProgress(...)`, hai hậu quả xấu nào có thể xảy ra khi server email bị chậm hoặc sập?',
    hint = 'Nghĩ tới trải nghiệm lúc học viên bấm nút Hoàn thành và chuyện gì xảy ra với giao dịch PostgreSQL.',
    answer = '1) Nút “Đánh dấu hoàn thành” bị chậm nhiều giây và làm nghẽn kết nối PostgreSQL pool (HikariCP). 2) Lỗi ở dịch vụ email phụ có thể làm rollback/hỏng luôn việc lưu tiến độ học cốt lõi!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'messaging-bat-dong-bo-kafka-rabbitmq')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Vì sao trong `LessonCompletedEvent`, chúng ta luôn đặt thêm một mã duy nhất là `eventId`?',
    hint = 'Nghĩ tới tình huống hàng đợi mạng chập chờn và gửi lặp lại cùng một sự kiện 2 lần.',
    answer = 'Để phía nhận (Consumer) kiểm tra xem `eventId` này đã từng được xử lý chưa (Idempotency) — tránh trường hợp học viên bị cộng điểm 2 lần hoặc nhận 2 email chúc mừng trùng nhau!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'messaging-bat-dong-bo-kafka-rabbitmq')
  AND question_order = 2;

UPDATE lessons
SET title = 'Đóng gói Docker, Cloud Native Buildpacks, Virtual Threads và AOT Cache (Java 25)',
    summary = 'Đọc hiểu từng dòng file docker-compose.yml thật đang chạy PostgreSQL cổng 5433 của dự án, và cách đóng gói SpringCourseBE thành image chuẩn production không cần viết Dockerfile rườm rà.',
    teaching_goal = 'Hiểu vai trò của image, port mapping, volume và healthcheck trong docker-compose.yml thật của dự án; biết cách đóng gói Spring Boot bằng Cloud Native Buildpacks và tăng tốc startup với AOT Cache.',
    problem_statement = 'Cài đặt thủ công JDK và PostgreSQL trên từng máy dễ dính đụng cổng (như 5432 trên Windows dự án này) và lỗi “chạy máy mình được nhưng lên server lại hỏng”.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Docker** là cách đóng gói một phần mềm kèm theo đúng hệ điều hành thu nhỏ và môi trường cần thiết vào một **“thùng hàng tiêu chuẩn” (Container)** — mang lên máy Windows, Mac hay máy chủ Linux đều chạy giống hệt nhau.

Nếu bạn mở file **`docker-compose.yml`** ngay tại thư mục gốc `JavaSpringCourse/`, bạn sẽ thấy chính container `spring-course-postgres` đang nuôi toàn bộ **7 khóa học, 36 bài học, 72 Check-in và bảng tài khoản JWT** của dự án!

## 2. Rắc rối thực tế khi chưa có nó
Chính dự án này đã từng gặp một bài học thực tế: trên máy Windows đã có sẵn một PostgreSQL khác chiếm mất cổng `5432`, nên khi Backend kết nối vào bị báo lỗi `password authentication failed`!

Và khi đưa ứng dụng Java lên máy chủ cloud, nếu bạn tự copy file `.jar` thô vào một Docker image `ubuntu` nặng nề và chạy bằng quyền cao nhất (`root`), image vừa tốn dung lượng vừa kém an toàn.

## 3. Tại sao rắc rối này lại xảy ra?
Vì mỗi máy tính cài phiên bản Java, PostgreSQL và cấu hình cổng mạng khác nhau. Khi không có lớp đóng gói và kiểm tra thứ tự khởi động, Backend rất dễ chạy trước lúc database kịp mở cửa và crash ngay với lỗi `Connection refused`.

## 4. Ví dụ đời thường để dễ hình dung
Docker giống như **container vận tải biển chuẩn quốc tế**: bạn xếp hàng vào đúng thùng ở Việt Nam, cẩu lên tàu ở Singapore hay cập cảng châu Âu đều khớp khít không phải dỡ ra đóng lại.

Và **volume (`postgres_data`)** giống như **cái ổ cứng rời cắm bên ngoài thùng**: dù bạn có vứt bỏ thùng container cũ đi để đổi thùng mới (nâng cấp PostgreSQL), dữ liệu bài học và tài khoản vẫn nằm nguyên vẹn không mất 1 dòng!

> **Giới hạn của phép ẩn dụ:** Cổng bên trong thùng PostgreSQL vẫn luôn là `5432`, còn `5433:5432` chỉ là **đổi biển số ngoài cửa** trên máy Windows để khỏi đụng phần mềm khác đang chiếm `5432`!

## 5. Cách dự án SpringCourseBE giải quyết
Mở và đọc từng dòng **`docker-compose.yml`** thật của dự án:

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

Và khi muốn đóng gói chính **`SpringCourseBE`** thành Docker image chuẩn production (tự tách lớp thư viện để build lại nhanh, chạy bằng tài khoản không có quyền `root`), bạn dùng **Cloud Native Buildpacks** — chỉ đúng **1 lệnh**, chẳng cần tự viết `Dockerfile`:

```bash
./mvnw spring-boot:build-image
```

## 6. Cách hoạt động từng bước
1. Khi bạn gõ `docker compose up -d`, Docker tải `postgres:16-alpine` (bản siêu nhẹ).
2. Gắn ổ dữ liệu bền vững `postgres_data` và mở ánh xạ cổng `5433` (máy bạn) → `5432` (bên trong container).
3. Cứ mỗi 5 giây chạy `pg_isready` để xác nhận PostgreSQL đã thật sự khỏe (`healthy`).
4. Khi chạy trên **Java 25 + Spring Boot 4.2**, kết hợp thêm **Virtual Threads** (nhẹ RAM khi chờ DB) và **AOT Cache** (Project Leyden — nhớ trước các bước nạp lớp để rút ngắn mạnh thời gian khởi động container!).

## 7. Cạm bẫy hay gặp & Cách tránh
- **Nhầm cổng trong và ngoài khi nối 2 container:** Từ laptop Windows của bạn gọi vào PostgreSQL trong Docker dùng `localhost:5433`. Nhưng nếu sau này bạn chạy luôn container `backend` **chung mạng Compose** với `postgres`, `backend` phải gọi bằng **`postgres:5432`** (tên service + cổng nội bộ).
- **Lỡ tay gõ `docker compose down -v`:** Chữ `-v` sẽ **xóa luôn cả volume `postgres_data`** (mất sạch dữ liệu tài khoản và ghi chú cá nhân)! Bình thường chỉ nên dùng `docker compose stop`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Docker giữ môi trường chạy nhất quán trên mọi máy, nhớ tách dữ liệu ra `volume` và gắn `healthcheck` để tránh backend lao vào DB chưa sẵn sàng; còn Buildpacks giúp đóng gói Spring Boot thành image bảo mật chỉ với 1 lệnh.**

Chúng ta đã đi tới **cột mốc cuối cùng — Bài 6.5 (bài số 36/36)!** Hãy cùng lùi lại nhìn toàn bộ kiến trúc `SpringLeaf Cartoon Academy` bạn đang cầm trong tay và khám phá cách gắn thêm **trợ lý AI hỏi đáp bài học (Spring AI + RAG)** ngay trên chính bảng `lessons` của dự án!',
    key_takeaways = 'Docker đóng gói phần mềm kèm đúng môi trường chạy giống hệt nhau trên mọi máy tính|Luôn tách dữ liệu bền vững của PostgreSQL ra volume (postgres_data) để tắt/xóa container không mất bài học và tài khoản|Dòng healthcheck (pg_isready) giúp backend biết chính xác lúc nào PostgreSQL đã sẵn sàng mới kết nối|Cloud Native Buildpacks (./mvnw spring-boot:build-image) tự tạo Docker image chuẩn bảo mật không cần viết Dockerfile tay'
WHERE slug = 'docker-cloud-native-buildpacks-va-aot-cache';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Vì sao trong `docker-compose.yml` của dự án lại ghi `"5433:5432"` thay vì `"5432:5432"`, và nếu container `backend` cũng chạy bên trong Docker Compose thì nó nên nối tới cổng nào?',
    hint = 'Phân biệt giữa cổng mở ra ngoài máy Windows của bạn và cổng nội bộ bên trong mạng Docker.',
    answer = 'Cổng ngoài đổi sang `5433` để **tránh đụng PostgreSQL đã cài sẵn trên Windows ở cổng `5432`**. Còn nếu container `backend` nằm chung mạng Compose thì nó gọi thẳng qua tên service và cổng nội bộ **`postgres:5432`**!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'docker-cloud-native-buildpacks-va-aot-cache')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Sự khác nhau giữa lệnh `docker compose stop` và lệnh `docker compose down -v` đối với dữ liệu tài khoản và ghi chú của học viên là gì?',
    hint = 'Hãy nhớ ý nghĩa của cờ `-v` (volumes).',
    answer = '`docker compose stop` chỉ tạm dừng container và **giữ nguyên toàn bộ dữ liệu** trong volume `postgres_data`. Còn `docker compose down -v` sẽ **xóa sạch cả volume**, làm mất toàn bộ tài khoản và ghi chú học tập!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'docker-cloud-native-buildpacks-va-aot-cache')
  AND question_order = 2;

UPDATE lessons
SET title = 'Định hướng mở rộng với Spring AI và lộ trình xây dự án Capstone chuẩn 2026',
    summary = 'Nhìn lại toàn bộ kiến trúc SpringLeaf Cartoon Academy (7 mô-đun, 36 bài, 3-layer, JWT, React) và cách gắn thêm trợ lý hỏi đáp bài học bám sát dữ liệu thật bằng Spring AI (RAG).',
    teaching_goal = 'Nối lại toàn bộ bức tranh kiến trúc từ Java Core đến Production ngay trên dự án thật, hiểu bản chất của RAG (cho AI tra bài học trước khi trả lời) và có lộ trình Capstone rõ ràng.',
    problem_statement = 'Hỏi thẳng một chatbot AI chung chung về mã nguồn riêng của dự án SpringCourseBE sẽ rất dễ bị AI “đoán mò” ra tên class hoặc hàm không hề tồn tại.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Kiến trúc RAG (cho AI tra cứu tài liệu trước khi trả lời)** với **Spring AI** là cách kết nối mô hình AI (như Gemini/OpenAI) với kho bài học thật trong database của bạn: hễ học viên đặt câu hỏi, hệ thống **tìm đúng đoạn bài học liên quan trước** rồi mới đưa cho AI đọc và giải thích!

Chúc mừng bạn đã đi tới **bài cuối cùng — bài 36/36** của `SpringLeaf Cartoon Academy`! Hãy dừng lại vài giây nhìn lại toàn bộ ngôi nhà bạn vừa hiểu xuyên suốt từ móng tới mái:

```text
JavaSpringCourse/
├── docker-compose.yml   (PostgreSQL 16-alpine, cổng 5433, volume bền vững)
├── SpringCourseBE/      (Java 21, 3-layer: auth, course, lesson, health, common)
│   └── db/migration/    (Flyway V1 -> V25: 7 mô-đun, 36 bài, 72 Check-in, JWT tables)
└── SpringCourseFE/      (React 19, Vite, TypeScript, Tailwind v4, Stitch UI, Axios 401 refresh)
```

Mọi kiến thức từ Mô-đun 0 (Java Core) đến Mô-đun 6 (Production) đều đang chạy thật ngay trước mắt bạn!

## 2. Rắc rối thực tế khi chưa có nó
Nếu một ngày bạn muốn gắn thêm một khung chat nhỏ “Hỏi trợ lý về bài học” ngay dưới `LessonReaderPage.tsx` và gọi thẳng một mô hình AI trần trụi (không đưa tài liệu):
- Bạn hỏi: *“File nào trong `SpringCourseBE` dùng `noRollbackFor`?”*
- AI không hề thấy mã nguồn riêng của bạn nên rất dễ **tự bịa ra một cái tên file hoặc đoạn code nghe có vẻ đúng nhưng không tồn tại** (lỗi ảo giác — hallucination)!

## 3. Tại sao rắc rối này lại xảy ra?
Vì các mô hình ngôn ngữ lớn (LLM) chỉ được huấn luyện từ dữ liệu công khai trước đó — chúng **hoàn toàn mù** về nội dung 36 bài học nằm trong PostgreSQL `spring_course_lms` riêng của bạn.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng một **thư viện có thêm thủ thư AI cực giỏi**:
- Nếu bạn bắt thủ thư đứng ở cửa trả lời chay theo trí nhớ → dễ đoán nhầm chi tiết.
- Với **RAG**, mỗi khi bạn hỏi, thủ thư **chạy đúng vào kệ sách `lessons` rút đúng 3 trang bài học liên quan**, đọc kỹ lại ngay tại chỗ, rồi mới giải thích dễ hiểu bằng tiếng Việt kèm đường dẫn bài để bạn tự kiểm chứng!

> **Giới hạn của phép ẩn dụ:** RAG giảm tối đa việc AI bịa đặt, nhưng không đảm bảo đúng 100% trong mọi câu hỏi khó — ta vẫn luôn cần chỉ rõ nguồn bài học và rà soát khi đụng các quyết định quan trọng về bảo mật hay tiền bạc.

## 5. Cách dự án SpringCourseBE giải quyết
Với **Spring AI** kết hợp tiện ích mở rộng **`pgvector`** cài ngay trên PostgreSQL 16 sẵn có, lớp dịch vụ trợ lý bài học trông cực kỳ ngắn gọn:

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

Bạn có nhận ra hết các mảnh ghép quen thuộc không? Constructor Injection (Bài 1.1), Stateless Singleton Bean (Bài 1.2), Stream API `.map().collect()` (Bài 0.4), và vẫn được bảo vệ bởi `SecurityFilterChain` + JWT 15 phút (Bài 4.3)!

## 6. Cách hoạt động từng bước
1. **Nạp kiến thức (Ingestion):** Cắt 36 bài học trong bảng `lessons` thành từng đoạn nhỏ, biến thành các dãy số biểu diễn ngữ nghĩa (embedding) và lưu vào PostgreSQL (`pgvector`).
2. **Tìm đúng đoạn liên quan (Retrieval):** Khi học viên hỏi “vì sao không dùng `localStorage` cho Refresh Token?”, hệ thống tìm ra đúng đoạn tương ứng ở Bài 4.3.
3. **Tổng hợp câu trả lời (Generation):** Gửi câu hỏi kèm đúng 3 đoạn vừa tìm được cho `ChatClient` để AI trả lời chuẩn xác theo giọng văn dễ hiểu `simple-explanation`!

## 7. Cạm bẫy hay gặp & Cách tránh
**Đừng ôm đồm quá lớn ngay từ đầu!** Nhiều bạn mới học xong lại nhảy thẳng sang dựng 10 microservice + Kubernetes + AI cùng lúc rồi nản giữa chừng. Hãy đi đúng lộ trình 3 nấc vững chắc từ chính repo `SpringLeaf Cartoon Academy`:
1. **Nấc 1 (bạn đã có sẵn):** Ứng dụng 3-layer gọn sạch (`auth`, `course`, `lesson`), PostgreSQL + Flyway, JWT 15p / Refresh 7 ngày HttpOnly Cookie, React/Vite UI.
2. **Nấc 2 (chuẩn công việc thật):** Chuyển test sang Testcontainers 2.0, bật Actuator/Micrometer, thêm `@Version` cho `LessonProgress` và thêm màn hình Admin quản lý khóa học (`hasRole("ADMIN")`).
3. **Nấc 3 (mở rộng hiện đại):** Gắn Redis cache cho 36 bài học tĩnh, Kafka/RabbitMQ cho email & chứng chỉ PDF, OAuth2 Google/GitHub, và trợ lý RAG với Spring AI + `pgvector`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Bạn vừa đi trọn một hành trình liền mạch từ Java Core 21/25, Spring Boot, REST API, JPA/SQL, Security JWT, Testing cho tới Production & Spring AI — và toàn bộ đều đang sống thật trong chính mã nguồn dự án này.**

Chặng tiếp theo không còn là đọc bài nữa: hãy mở `SpringCourseBE` và `SpringCourseFE` lên, thử tự thêm **một tính năng nhỏ của riêng bạn** (như nút tìm kiếm bài học, bảng xếp hạng tiến độ, hay vai trò `ADMIN` tạo khóa học mới) — đó là cách nhanh nhất biến kiến thức thành kỹ năng đi làm thật!

*Ghi chú nhãn hiệu: Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.*',
    key_takeaways = 'Toàn bộ 36 bài học đều đang vận hành sống ngay trong repo SpringLeaf Cartoon Academy trên máy bạn|RAG (Retrieval-Augmented Generation) cho AI tìm đúng đoạn bài học trong bảng lessons rồi mới trả lời dựa trên đó để giảm bịa đặt|Bạn có thể lưu vector ngữ nghĩa ngay trong PostgreSQL 16 với tiện ích mở rộng pgvector mà không cần dựng thêm database mới|Lộ trình phát triển bền vững: vững Monolith 3-layer & bảo mật trước, sau đó mới mở rộng Cache, Async Event và AI'
WHERE slug = 'mo-rong-spring-ai-va-lo-trinh-capstone';

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao dùng kiến trúc RAG (tìm đúng đoạn trong bảng `lessons` trước rồi mới gửi cho AI) lại tốt hơn gọi thẳng mô hình AI trần khi làm trợ lý học tập cho `SpringLeaf`?',
    hint = 'Hãy nghĩ xem mô hình AI có tự biết mã nguồn riêng và 36 bài học nằm trong PostgreSQL của bạn không.',
    answer = 'Vì RAG cung cấp **ngữ cảnh thật** từ chính 36 bài học của dự án trước khi AI trả lời — giúp hạn chế tối đa việc AI bịa tên file, tên hàm hay kiến thức không khớp với giáo trình.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'mo-rong-spring-ai-va-lo-trinh-capstone')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Nếu bạn tự chọn **1 tính năng nhỏ tiếp theo** để tự tay code thêm vào `SpringLeaf Cartoon Academy` giúp ôn tập lại cả Backend lẫn Frontend, bạn sẽ chọn gì và nó chạm vào những mô-đun nào?',
    hint = 'Gợi ý: thử nghĩ đến lọc bài học theo trạng thái đã/chưa xong, thêm khóa lạc quan `@Version`, hoặc phân quyền `ADMIN` thêm khóa học mới.',
    answer = 'Ví dụ rất hay: thêm API **`POST /api/v1/admin/courses`** có `@PreAuthorize("hasRole(''ADMIN'')")` và validate DTO — chỉ 1 tính năng nhỏ nhưng giúp bạn thực hành lại trọn vẹn: Java `record` (M0), DI (M1), REST + Validation (M2), JPA/Flyway (M3), RBAC Security (M4) và Test (M5)!'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'mo-rong-spring-ai-va-lo-trinh-capstone')
  AND question_order = 2;
