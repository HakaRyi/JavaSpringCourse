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
    (SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'),
    'ioc-di-va-application-context',
    1,
    'IoC, Dependency Injection và ApplicationContext: Vì sao không tự gọi new khắp nơi?',
    'Khám phá vấn đề phụ thuộc cứng khi tự khởi tạo đối tượng và cách Spring Framework 7 đảo ngược quyền điều khiển qua ApplicationContext.',
    65,
    'Hiểu vì sao các lớp nghiệp vụ không nên tự tạo phụ thuộc bằng toán tử new và cách Spring Container lắp ráp toàn bộ ứng dụng.',
    'Khi một Service tự khởi tạo Repository hoặc cổng thanh toán bằng new, việc thay đổi triển khai hoặc viết kiểm thử cô lập trở nên đau đớn và dễ gãy.',
    '## 1. Mục tiêu

Giả sử bạn đang xây dựng tính năng đăng ký khóa học cho nền tảng học trực tuyến của chúng ta. Khi học viên nhấn nút đăng ký, lớp xử lý nghiệp vụ cần lưu thông tin vào cơ sở dữ liệu và gửi email xác nhận. Mục tiêu rất đơn giản: viết đoạn mã rõ ràng, dễ thay đổi nhà cung cấp email về sau và kiểm thử được mà không phải gửi email thật.

Lưu ý phạm vi và nhãn hiệu xuyên suốt lộ trình: bài học bám sát chuẩn Spring Boot 4.2 và Spring Framework 7 trên Java 21 hoặc Java 25 LTS. Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.

## 2. Chướng ngại đầu tiên

Cách tự nhiên nhất của người mới là để lớp xử lý đơn đăng ký tự tạo mọi thứ nó cần bằng từ khóa `new`:

```java
public class EnrollmentService {
    private final PostgresEnrollmentRepository repository = new PostgresEnrollmentRepository();
    private final SmtpEmailSender emailSender = new SmtpEmailSender();

    public void enroll(String studentEmail, String courseSlug) {
        repository.save(studentEmail, courseSlug);
        emailSender.send(studentEmail, "Dang ky thanh cong " + courseSlug);
    }
}
```

Khi yêu cầu thay đổi — chẳng hạn môi trường thử nghiệm muốn dùng bộ gửi email giả để tránh spam hộp thư thật, hoặc dự án chuyển sang API gửi email của dịch vụ đám mây — bạn buộc phải mở lại chính mã nguồn của `EnrollmentService` để sửa. Nguy hiểm hơn, nếu 15 dịch vụ khác nhau đều tự gọi `new SmtpEmailSender()`, một lần đổi nhà cung cấp đồng nghĩa với việc sửa 15 nơi và rất dễ bỏ sót.

## 3. Tại sao điều đó xảy ra?

Nguyên nhân gốc nằm ở chỗ `EnrollmentService` đang gánh **hai trách nhiệm hoàn toàn khác nhau**: vừa điều phối nghiệp vụ đăng ký khóa học, vừa quyết định cách khởi tạo và cấu hình các công cụ cấp thấp (`PostgresEnrollmentRepository`, `SmtpEmailSender`).

Trong thiết kế phần mềm, tình huống này tạo ra **phụ thuộc cứng** (tight coupling): lớp cấp cao biết quá rõ tên lớp cụ thể của lớp cấp thấp. Vì vậy, mọi thay đổi về cách tạo phụ thuộc — thêm khóa API, thêm connection pool, đổi môi trường — đều dội ngược lên lớp nghiệp vụ.

## 4. Tìm ra giải pháp

Thay vì để `EnrollmentService` tự đi "sản xuất" công cụ, chúng ta tách thành hai bước trực giác:

- Khai báo những gì dịch vụ **cần dùng** dưới dạng hợp đồng trừu tượng (interface).
- Giao việc chọn và truyền đối tượng cụ thể cho **bên ngoài** thông qua constructor.

Cách tiếp cận này có hai tên gọi chính thức đi liền nhau:

- **Inversion of Control (IoC — Đảo ngược điều khiển)**: quyền quyết định khi nào tạo đối tượng nào không còn nằm trong tay `EnrollmentService`, mà được đảo ngược giao cho một bộ điều phối trung tâm.
- **Dependency Injection (DI — Tiêm phụ thuộc)**: cơ chế cụ thể để đưa các phụ thuộc mà một lớp cần từ bên ngoài vào (phổ biến và an toàn nhất là tiêm qua constructor).

Trong hệ sinh thái Spring Framework 7, bộ điều phối trung tâm đảm nhận IoC/DI chính là **`ApplicationContext`** (một hộp chứa đối tượng — IoC Container). Các đối tượng do `ApplicationContext` tạo ra và quản lý được gọi là **Bean**.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy hình dung một **bếp trưởng trong nhà hàng**. Nếu bếp trưởng phải tự trồng rau, nuôi gà và đóng bàn ghế trước khi nấu một món ăn, nhà bếp sẽ sụp đổ mỗi khi đổi nhà cung cấp nông sản. Thay vào đó, bếp trưởng chỉ công bố danh sách nguyên liệu mình cần theo chuẩn chất lượng; bộ phận thu mua của nhà hàng sẽ tìm đúng nhà cung cấp và giao tận bàn bếp.

*Giới hạn của phép ví von*: Trong đời thực, nguyên liệu rau củ dùng xong sẽ hết. Còn trong `ApplicationContext`, đa số Bean (như `EnrollmentService` hay `EmailSender`) mặc định là một thể hiện dùng chung duy nhất (singleton) được tái sử dụng cho hàng nghìn yêu cầu liên tiếp, chứ không tạo mới rồi tiêu hủy sau mỗi lần dùng.

Hãy so sánh trước và sau khi áp dụng Constructor Injection cùng Spring Framework 7:

**Before** (tự tạo phụ thuộc cứng như ở Mục 2): `EnrollmentService` gắn chặt vào `PostgresEnrollmentRepository` và `SmtpEmailSender`, không thể thay thế khi kiểm thử.

**After**:

```java
public interface EnrollmentRepository {
    void save(String studentEmail, String courseSlug);
}

public interface EmailSender {
    void send(String to, String content);
}

@Service
public class EnrollmentService {
    private final EnrollmentRepository repository;
    private final EmailSender emailSender;

    public EnrollmentService(EnrollmentRepository repository, EmailSender emailSender) {
        this.repository = repository;
        this.emailSender = emailSender;
    }

    public void enroll(String studentEmail, String courseSlug) {
        repository.save(studentEmail, courseSlug);
        emailSender.send(studentEmail, "Dang ky thanh cong " + courseSlug);
    }
}
```

Khi ứng dụng khởi động, luồng bên trong diễn ra như sau:

1. Spring Boot quét các gói mã nguồn để tìm lớp được đánh dấu stereotype (`@Service`, `@Repository`, `@Component`, `@Controller`) hoặc khai báo `@Bean` trong `@Configuration`.
2. `ApplicationContext` đọc đồ thị phụ thuộc và phát hiện `EnrollmentService` cần hai interface `EnrollmentRepository` và `EmailSender`.
3. Bộ chứa tạo trước các Bean triển khai phù hợp, rồi gọi constructor của `EnrollmentService` để truyền hai đối tượng đó vào.
4. Nhờ trường khai báo `private final`, sau khi tạo xong, `EnrollmentService` luôn ở trạng thái hợp lệ và không thể bị thiếu phụ thuộc bất ngờ khi đang chạy.

Trong kiểm thử đơn vị, bạn thậm chí không cần khởi động Spring: chỉ việc gọi trực tiếp `new EnrollmentService(fakeRepo, fakeEmail)` là kiểm chứng xong nghiệp vụ trong vài mili-giây.

## 6. Chướng ngại tiếp theo

Constructor Injection giải quyết xuất sắc bài toán phụ thuộc cứng, nhưng ngay lập tức phát sinh hai câu hỏi thực tế:

- Nếu trong cùng một dự án có **hai Bean** cùng triển khai interface `EmailSender` (ví dụ `SmtpEmailSender` và `CloudEmailSender`), `ApplicationContext` biết chọn cái nào để truyền vào `EnrollmentService`?
- Nếu một Bean cần mở kết nối mạng khi ứng dụng bật và đóng sạch tài nguyên khi tắt máy chủ, Spring gọi chúng vào thời điểm nào và chia sẻ một thể hiện hay nhiều thể hiện?

## 7. Tiến hóa giải pháp

Khi có nhiều triển khai của cùng một interface, Spring cung cấp cơ chế định danh rõ ràng: `@Primary` để chọn ứng viên mặc định, hoặc `@Qualifier("cloudEmail")` để chỉ đích danh tại nơi cần tiêm. Còn đối với các tình huống cần tách biệt theo môi trường (ví dụ local dùng bộ gửi email giả, production dùng SMTP), kết hợp `@Profile` giúp chỉ một triển khai được đăng ký vào `ApplicationContext` ở mỗi thời điểm.

Nếu hai lớp A cần B và B lại cần A, Spring Framework 7 sẽ chủ động từ chối khởi động thay vì âm thầm che giấu lỗi thiết kế — lúc đó bạn cần tách phần logic chung sang lớp C để phá vỡ vòng lặp phụ thuộc.

## 8. Bức tranh toàn cảnh

Toàn bộ mô hình IoC/DI tồn tại vì một mục tiêu duy nhất: **tách việc sử dụng đối tượng khỏi việc lắp ráp đối tượng**. Nhờ `ApplicationContext`, lớp nghiệp vụ của bạn chỉ nói chuyện qua hợp đồng rõ ràng, dễ mở rộng và dễ kiểm thử. Tuy nhiên, để tránh lỗi rò rỉ dữ liệu giữa hai người dùng hoặc rò rỉ kết nối khi tắt ứng dụng, ở bài học tiếp theo chúng ta sẽ mổ xẻ **vòng đời và phạm vi sống (Scope)** của từng Bean bên trong bộ chứa này.',
    'Tách tạo phụ thuộc ra khỏi lớp nghiệp vụ để giảm coupling.|Constructor Injection với trường final đảm bảo Bean luôn đầy đủ phụ thuộc khi khởi tạo.|ApplicationContext là IoC Container đọc đồ thị phụ thuộc và lắp ráp các Bean.|Xử lý đa triển khai bằng @Primary, @Qualifier hoặc @Profile.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'),
    'bean-lifecycle-va-scopes',
    2,
    'Vòng đời Bean và Scopes: Vì sao đặt biến trạng thái trong Service lại làm lộ dữ liệu?',
    'Truy vết hành trình của một Bean từ khởi tạo đến hủy bỏ và hiểu rủi ro thread-safety của singleton scope mặc định.',
    55,
    'Nắm vững vòng đời Bean, các phạm vi sống (singleton, prototype, request) và lý do Spring Service phải thiết kế stateless.',
    'Một biến cục bộ bị đặt nhầm thành field trong @Service khiến thông tin của người dùng A bị ghi đè sang phản hồi của người dùng B khi có nhiều request đồng thời.',
    '## 1. Mục tiêu

Chúng ta muốn một ứng dụng web phục vụ đồng thời hàng trăm học viên truy cập danh sách khóa học mà vẫn tốn ít bộ nhớ và đóng mở tài nguyên bên ngoài (như bộ đệm tạm thời hay kết nối nền) một cách ngăn nắp khi máy chủ khởi động hoặc dừng lại.

## 2. Chướng ngại đầu tiên

Một lập trình viên muốn đếm số khóa học hợp lệ trong mỗi lần lọc nên khai báo một biến trường ngay bên trong lớp dịch vụ:

```java
@Service
public class CourseFilterService {
    private String currentUserEmail;

    public List<String> filterForUser(String email, List<String> allCourses) {
        this.currentUserEmail = email;
        doSlowExternalAudit();
        return List.of(this.currentUserEmail + ":" + allCourses.size());
    }

    private void doSlowExternalAudit() {
        try {
            Thread.sleep(50);
        } catch (InterruptedException ignored) {
            Thread.currentThread().interrupt();
        }
    }
}
```

Khi tự kiểm tra một mình trên máy cá nhân, mọi thứ chạy đúng 100%. Nhưng khi đưa lên môi trường thật với hai học viên An và Bình gọi API gần như cùng lúc, phản hồi của An thỉnh thoảng lại mang email của Bình.

## 3. Tại sao điều đó xảy ra?

Nguyên nhân gốc nằm ở **phạm vi sống (Scope)** mặc định của mọi Bean trong Spring là **`singleton`**. Trên mỗi `ApplicationContext`, Spring chỉ tạo đúng **một** thể hiện duy nhất của `CourseFilterService` và dùng chung nó trên tất cả các luồng xử lý HTTP request.

Khi luồng của An ghi `this.currentUserEmail = "an@example.com"` rồi tạm dừng ở `doSlowExternalAudit()`, luồng của Bình chen vào và ghi đè `this.currentUserEmail = "binh@example.com"`. Lúc luồng của An thức dậy để trả kết quả, nó đọc lại giá trị mới của Bình. Đây là lỗi tranh chấp dữ liệu giữa các luồng (race condition).

## 4. Tìm ra giải pháp

Giải pháp căn bản nhất là phân biệt rõ **hai loại trạng thái**:

- **Dữ liệu dùng riêng cho từng yêu cầu** (email người dùng, giỏ hàng đang sửa, kết quả tạm): phải nằm trong biến cục bộ bên trong phương thức (mỗi luồng có một ngăn xếp stack riêng) hoặc trong đối tượng yêu cầu.
- **Tài nguyên dùng chung bất biến** (tham chiếu Repository, cấu hình đọc lúc khởi động): mới đặt thành field `private final` trên Bean singleton.

Trong các tình huống thực sự cần một thể hiện Bean mới cho từng tác vụ hoặc từng request HTTP, Spring cho phép đổi phạm vi qua **`@Scope`**:

- `singleton` (mặc định): một thể hiện cho toàn bộ `ApplicationContext`.
- `prototype`: tạo thể hiện mới mỗi lần được yêu cầu từ container.
- `request`: một thể hiện cho mỗi HTTP request trong ứng dụng web.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy liên tưởng một **chiếc máy pha cà phê tại quầy chung của văn phòng** (singleton Bean). Công thức pha và vòi nước (các dependency bất biến) được dùng chung cho mọi người. Nhưng nếu bạn ghi tên khách lên chính cái bảng điện tử duy nhất trên thân máy rồi đi ra ngoài 5 phút, người tới sau sẽ xóa tên bạn và in tên họ lên đó. Cốc cà phê và tờ giấy ghi chú (trạng thái theo từng request) phải thuộc riêng từng lượt gọi.

*Giới hạn của phép ví von*: Khác với máy pha cà phê chỉ phục vụ tuần tự từng ly một, một `@Service` singleton trong Spring phục vụ **nhiều luồng song song cùng lúc** trên cùng một vùng nhớ heap. Do đó thiết kế **stateless** (không lưu trạng thái thay đổi theo người dùng) là yêu cầu bắt buộc.

**Before**: `CourseFilterService` giữ `private String currentUserEmail` làm field thay đổi được.

**After** (stateless + hook vòng đời chuẩn Jakarta):

```java
@Service
public class CourseFilterService {
    private final List<String> cachedTags = new ArrayList<>();

    @PostConstruct
    public void warmUp() {
        cachedTags.addAll(List.of("java", "spring-boot", "jpa"));
    }

    public List<String> filterForUser(String email, List<String> allCourses) {
        return List.of(email + ":" + allCourses.size() + ":" + cachedTags.size());
    }

    @PreDestroy
    public void cleanUp() {
        cachedTags.clear();
    }
}
```

Hành trình đầy đủ của một Bean singleton diễn ra theo trình tự cố định:

1. Spring đọc định nghĩa Bean (từ annotation hoặc `@Bean`).
2. Gọi constructor để tạo đối tượng và tiêm toàn bộ phụ thuộc.
3. Thực thi callback sau khởi tạo (như `@PostConstruct` của Jakarta Annotations hoặc phương thức `initMethod` trên `@Bean`).
4. Bean sẵn sàng phục vụ ứng dụng; nếu có proxy (như `@Transactional` hay AOP), Spring bọc Bean trong lớp proxy ở giai đoạn hậu xử lý.
5. Khi `ApplicationContext` đóng lại một cách chuẩn chỉnh, Spring gọi `@PreDestroy` để giải phóng tài nguyên.

*Lưu ý quan trọng*: Với Bean phạm vi `prototype`, Spring chỉ tạo và tiêm phụ thuộc rồi bàn giao cho bạn; container **không** lưu giữ tham chiếu để gọi `@PreDestroy`.

## 6. Chướng ngại tiếp theo

Một cái bẫy tinh vi xuất hiện khi bạn tiêm một Bean có scope ngắn hơn (`prototype` hoặc `request`) trực tiếp vào constructor của một Bean `singleton`. Vì constructor của `singleton` chỉ chạy **một lần duy nhất** lúc khởi động, Bean `prototype` kia cũng bị giữ chết một thể hiện suốt đời ứng dụng!

## 7. Tiến hóa giải pháp

Khi thực sự cần lấy thể hiện mới bên trong một singleton (trường hợp khá hiếm), bạn có thể tiêm `ObjectProvider<MyPrototypeBean>` và gọi `getObject()` mỗi lần dùng, hoặc dùng proxy cho scope web (`proxyMode = ScopedProxyMode.TARGET_CLASS`). Tuy nhiên, trước khi dùng các kỹ thuật này, hãy luôn tự hỏi: liệu dữ liệu này chỉ đơn giản nên truyền qua tham số phương thức dưới dạng Java `record` bất biến không? Câu trả lời thường là có.

## 8. Bức tranh toàn cảnh

Nắm được vòng đời và scope giúp bạn tránh hai nhóm lỗi đắt giá nhất trong Spring: rò rỉ dữ liệu người dùng do nhầm lẫn trạng thái trên singleton, và rò rỉ tài nguyên do quên dọn dẹp khi tắt máy chủ. Nhưng làm sao chỉ với một dependency duy nhất, Spring Boot lại tự động tạo sẵn hàng chục Bean như máy chủ web, Jackson hay DataSource? Bài tiếp theo sẽ giải ảo cơ chế **Auto-configuration và kiến trúc Starter dạng module mới của Spring Boot 4.2**.',
    'Mặc định mọi Spring Bean có scope singleton trên mỗi ApplicationContext.|Service singleton phải stateless: không lưu trạng thái biến đổi theo request làm field.|Hiểu thứ tự vòng đời: khởi tạo, tiêm phụ thuộc, @PostConstruct, sử dụng, @PreDestroy.|Spring không gọi @PreDestroy cho Bean prototype và cần tránh tiêm trực tiếp prototype vào singleton.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'),
    'auto-configuration-va-starter-boot-4',
    3,
    'Auto-configuration và cấu trúc Starter dạng module của Spring Boot 4.2',
    'Giải ảo phép màu tự động cấu hình và hiểu vì sao Spring Boot 4.2 tách nhỏ starter như Flyway, Liquibase và Web.',
    60,
    'Hiểu cơ chế @Conditional đằng sau Auto-configuration và nắm vững sự thay đổi kiến trúc starter modular bắt buộc trên Spring Boot 4.2.',
    'Nhiều lập trình viên nâng cấp từ Spring Boot 3 lên 4 bị bất ngờ khi ứng dụng khởi động bình thường nhưng Flyway/Liquibase không chạy migration hoặc thiếu cấu hình tự động.',
    '## 1. Mục tiêu

Chúng ta muốn khi tạo một dự án backend mới (có web server, JSON serializer, kết nối PostgreSQL và database migration), lập trình viên không phải tự viết hàng trăm dòng cấu hình XML hay Java `@Bean` lặp đi lặp lại — nhưng vẫn phải kiểm soát và gỡ lỗi được khi một tính năng tự động không kích hoạt.

## 2. Chướng ngại đầu tiên

Trong thời kỳ Spring Framework thuần (trước Spring Boot), để chạy một ứng dụng web kết nối database, bạn phải tự tạo `DispatcherServlet`, bộ chuyển đổi JSON, `DataSource`, `EntityManagerFactory`, `TransactionManager` và đảm bảo phiên bản hàng chục thư viện không xung đột nhau.

Khi chuyển sang Spring Boot, mọi thứ tự chạy nên người mới coi đó là "phép màu". Hệ lụy là khi nâng cấp lên **Spring Boot 4.2**, một dự án chỉ khai báo thư viện lõi như `liquibase-core` hoặc `flyway-core` (theo thói quen Spring Boot 3.x) đột nhiên **khởi động thành công mà không hề chạy migration nào**, để lại database trống rỗng và lỗi SQL lúc runtime.

## 3. Tại sao điều đó xảy ra?

Ở Spring Boot 3.x, một module khổng lồ mang tên `spring-boot-autoconfigure` gom toàn bộ mã tự động cấu hình cho hàng trăm công nghệ vào chung một tệp JAR. Chỉ cần có lớp `Liquibase` trên classpath là auto-configuration tự bật lên.

Nhược điểm của kiến trúc monolithic autoconfigure là khó bảo trì, classpath phình to và ranh giới phụ thuộc mờ nhạt. Vì vậy, thế hệ **Spring Boot 4.0–4.2** đã **chia module triệt để**: mã auto-configuration của từng công nghệ được tách vào starter tương ứng. Theo thử nghiệm thực tế được trích dẫn trong tài liệu nghiên cứu chuẩn 2026, trên Spring Boot 4.1+ chỉ khai báo `liquibase-core` sẽ khiến ứng dụng khởi động mà không chạy migration vì thiếu module auto-configuration chuyên biệt.

## 4. Tìm ra giải pháp

Mỗi công nghệ trong Spring Boot 4.2 cần khai báo đúng **starter chuyên biệt** (ví dụ `spring-boot-starter-webmvc`, `spring-boot-starter-liquibase`, `spring-boot-starter-flyway`, `spring-boot-starter-opentelemetry`). Starter đóng hai vai trò: kéo tập thư viện tương thích phiên bản với nhau và gắn kèm đúng module auto-configuration.

Cơ chế kiểm soát việc bật/tắt tự động là nhóm annotation **`@Conditional...`**:

- `@ConditionalOnClass`: chỉ kích hoạt khi có lớp thư viện cụ thể trên classpath.
- `@ConditionalOnMissingBean`: chỉ tạo Bean mặc định nếu lập trình viên **chưa tự khai báo** Bean đó.
- `@ConditionalOnProperty`: chỉ kích hoạt khi một khóa cấu hình mang giá trị chỉ định.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy tưởng tượng một **bộ nội thất lắp ráp sẵn kèm công tắc cảm biến**. Khi bạn mở một thùng `Starter Bếp`, trong đó đã có sẵn bếp từ tương thích nguồn điện và sách hướng dẫn tự lắp. Cảm biến (`@ConditionalOnMissingBean`) sẽ kiểm tra: *"Trong nhà đã có sẵn chiếc bếp riêng của chủ nhà chưa?"* Nếu chưa, nó đặt bếp mặc định vào; nếu bạn đã mua bếp riêng (`@Bean` tự viết), nó tự động nhường chỗ thay vì ghi đè làm hỏng thiết kế của bạn.

*Giới hạn của phép ví von*: Cảm biến thực tế trong Spring Boot chạy **một lần lúc khởi động** khi tạo `ApplicationContext` (dựa trên metadata classpath và properties), chứ không liên tục quét lại khi ứng dụng đang phục vụ người dùng.

So sánh cách khai báo dependency migration trong Maven giữa thói quen cũ và chuẩn Spring Boot 4.2:

**Before** (kiểu Spring Boot 3.x dễ khiến migration im lặng bỏ qua trên Boot 4.2):

```xml
<dependency>
    <groupId>org.liquibase</groupId>
    <artifactId>liquibase-core</artifactId>
</dependency>
```

**After** (khai báo starter chuyên biệt trên Spring Boot 4.2):

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-liquibase</artifactId>
</dependency>
```

Tương tự, với Flyway (lựa chọn mặc định khuyến nghị nhờ lõi Apache 2.0 gọn nhẹ), bạn dùng starter riêng của Flyway thay vì chỉ thêm `flyway-core`. Đồng thời, để tự kiểm chứng xem điều kiện nào khớp hay không khớp khi khởi động, bạn chỉ cần chạy ứng dụng với cờ `debug=true` trong cấu hình để đọc **Conditions Evaluation Report** — báo cáo chỉ rõ từng auto-configuration được bật (Positive matches) hay bị bỏ qua (Negative matches) vì lý do gì.

## 6. Chướng ngại tiếp theo

Hiểu rõ starter và `@Conditional` rồi, một câu hỏi thực tế nảy sinh: nếu ta giữ nguyên một tệp JAR duy nhất cho cả máy chủ dev, staging và production, nhưng mỗi môi trường lại dùng URL database, cổng mạng và mức ghi log khác nhau — ta làm sao thay đổi các thông số đó mà không sửa code hay đóng gói lại?

## 7. Tiến hóa giải pháp

Khi một hành vi mặc định của Spring Boot chưa phù hợp (chẳng hạn cần cấu hình `ObjectMapper` của Jackson 3 tùy chỉnh hoặc tắt một auto-configuration cụ thể), bạn có hai mức điều chỉnh an toàn theo thứ tự ưu tiên:

1. Chỉnh bằng thuộc tính trong `application.yml` hoặc biến môi trường (đơn giản nhất).
2. Khai báo `@Bean` của riêng bạn để kích hoạt cơ chế nhường chỗ của `@ConditionalOnMissingBean`.
3. Loại trừ đích danh lớp cấu hình tự động thông qua `@SpringBootApplication(exclude = ...)`.

## 8. Bức tranh toàn cảnh

Không có phép màu nào ẩn trong Spring Boot: auto-configuration đơn giản là những lớp `@Configuration` thông minh có điều kiện kiểm tra rõ ràng, đi kèm trong các starter dạng module của Spring Boot 4.2. Và khi bạn đã biết cách đọc Conditions Evaluation Report, bạn không còn phải đoán mò khi cấu hình không chạy. Bài học tiếp theo sẽ giúp bạn làm chủ **cấu hình type-safe với `@ConfigurationProperties`, Profiles và Logging**.',
    'Spring Boot 4.2 chia module triệt để: cần khai báo starter riêng cho Flyway, Liquibase, OpenTelemetry và Web.|Auto-configuration hoạt động dựa trên @ConditionalOnClass, @ConditionalOnMissingBean và @ConditionalOnProperty.|Chỉ thêm thư viện lõi (như liquibase-core) có thể khiến ứng dụng khởi động mà không chạy migration.|Bật debug=true để đọc Conditions Evaluation Report khi gỡ lỗi tự động cấu hình.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'),
    'configuration-properties-profiles-logging',
    4,
    'Cấu hình type-safe với @ConfigurationProperties, Profiles và Structured Logging',
    'Chuyển từ @Value rời rạc sang record @ConfigurationProperties có validation, tách cấu hình theo profile và ghi log dễ tra cứu.',
    55,
    'Thiết kế cấu hình ngoài an toàn kiểu, kiểm tra lỗi thiếu biến môi trường ngay khi khởi động và quản lý Profiles/Logging chuẩn production.',
    'Dùng @Value rải rác và lưu mật khẩu thẳng trong mã nguồn khiến ứng dụng chạy sai âm thầm khi gõ nhầm tên biến hoặc để lộ khóa bí mật trên Git.',
    '## 1. Mục tiêu

Chúng ta muốn cùng một bản build JAR của hệ thống LMS có thể chạy mượt trên máy cá nhân, môi trường kiểm thử và máy chủ production với thông tin kết nối, thời hạn JWT và cấu hình gửi email hoàn toàn khác nhau — đồng thời báo lỗi rõ ràng ngay lúc bật nếu cấu hình bị thiếu hoặc sai định dạng.

## 2. Chướng ngại đầu tiên

Nhiều dự án bắt đầu bằng cách rải `@Value` khắp các lớp dịch vụ:

```java
@Service
public class TokenConfigPrinter {
    @Value("${app.jwt.issuer}")
    private String issuer;

    @Value("${app.jwt.ttl-minutes}")
    private int ttlMinutes;

    public String summary() {
        return issuer + ":" + ttlMinutes;
    }
}
```

Rắc rối bùng lên khi dự án có 20 tham số cấu hình: một người gõ nhầm `ttl-minute` (thiếu chữ `s`) trong một file YAML, người khác truyền `-5` phút, còn tệ hơn là cả mật khẩu database nằm cứng trong kho Git. Trong nhiều trường hợp có giá trị mặc định, ứng dụng vẫn khởi động rồi chạy sai suốt nhiều giờ mới bị phát hiện.

## 3. Tại sao điều đó xảy ra?

`@Value` xử lý từng chuỗi riêng lẻ theo kiểu dán nhãn rời rạc: nó không gom nhóm các tham số liên quan, không tự kiểm tra ràng buộc nghiệp vụ (như số dương hay chuỗi không rỗng) và khó tái sử dụng trong unit test. Ngoài ra, nếu bạn trộn lẫn cấu hình của dev và production trong cùng một tệp mà không phân tách nguồn, rủi ro trỏ nhầm database production từ máy dev là hoàn toàn có thật.

## 4. Tìm ra giải pháp

Spring Boot giải quyết vấn đề bằng ba lớp ghép lại:

1. **Externalized Configuration**: tách cấu hình ra khỏi code với thứ tự ưu tiên rõ ràng (biến môi trường và tham số dòng lệnh luôn ghi đè được `application.yml`).
2. **`@ConfigurationProperties` + Bean Validation**: gom nhóm các tham số theo tiền tố vào một Java `record` bất biến, có kiểm tra hợp lệ (`@Validated`, `@NotBlank`, `@Positive`) ngay khi khởi động (fail-fast).
3. **Spring Profiles** (`dev`, `test`, `prod`): kích hoạt riêng nhóm thuộc tính và Bean phù hợp với từng môi trường chạy.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem việc cấu hình ứng dụng như **hệ thống cầu dao điện trước khi vào nhà máy**. `@Value` rời rạc giống như từng sợi dây điện nối thẳng vào từng máy riêng lẻ — đứt hoặc đấu nhầm một dây, cả phân xưởng vẫn có thể chạy lệch pha. Còn `@ConfigurationProperties` kết hợp `@Validated` đóng vai trò **tủ điện trung tâm có bảng thông số và rơ-le bảo vệ**: chỉ cần một thông số sai định mức (như thời hạn token bằng 0), rơ-le ngắt ngay lúc bật để ngăn sự cố lan rộng.

*Giới hạn của phép ví von*: Cơ chế fail-fast kiểm tra **cú pháp và ràng buộc dữ liệu** (có rỗng không, có dương không), chứ không thể tự biết mật khẩu SMTP bạn nhập có đúng trên máy chủ mail hay không cho tới khi thực sự kết nối.

**Before**: `@Value` rời rạc, dễ sai chính tả và không validate giới hạn giá trị như ví dụ ở Mục 2.

**After** (sử dụng Java `record` bất biến kèm Jakarta Validation 3.1):

```java
@Validated
@ConfigurationProperties(prefix = "app.jwt")
public record JwtProperties(
        @NotBlank String issuer,
        @NotNull Duration accessTokenTtl
) {
}
```

Khi ứng dụng kích hoạt `@ConfigurationPropertiesScan`, Spring Boot đọc khóa `app.jwt.issuer` và `app.jwt.access-token-ttl` từ mọi nguồn cấu hình (YAML, `.env`, biến môi trường `APP_JWT_ACCESS_TOKEN_TTL`), tự chuyển chuỗi `15m` thành đối tượng `java.time.Duration`, rồi chạy Jakarta Validation trước khi ứng dụng sẵn sàng phục vụ.

Tương tự, với `application.yml`, cấu hình gốc chứa thông số an toàn mặc định, còn thông tin bí mật đi qua biến môi trường:

```yaml
app:
  jwt:
    issuer: spring-course-lms
    access-token-ttl: 15m

logging:
  level:
    root: INFO
    com.springcourse.lms: DEBUG
```

Trên production, thay vì ghi log tự do khó tìm kiếm, bạn sử dụng SLF4J với tham số giữ chỗ (`{}`) và ưu tiên **structured logging** (JSON log tích hợp sẵn trong Spring Boot) để các hệ thống thu thập log dễ lọc theo `traceId`, `userId` hoặc mã lỗi.

## 6. Chướng ngại tiếp theo

Dù cấu hình đã bất biến và chặt chẽ, một nhóm lỗi cực kỳ phổ biến vẫn âm thầm lẻn vào code Java: `NullPointerException` ở lúc chạy khi dữ liệu cấu hình tùy chọn hoặc giá trị trả về từ repository bị `null`.

## 7. Tiến hóa giải pháp

Trong thực tế vận hành, đừng lưu bí mật (`DB_PASSWORD`, `JWT_SECRET`) trong bất kỳ tệp `application-prod.yml` nào commit lên Git. Hãy dùng biến môi trường hoặc trình quản lý bí mật (Secret Manager) ở hạ tầng triển khai, và thiết lập giá trị mặc định an toàn chỉ cho môi trường `dev`. Đồng thời, tránh nối chuỗi trong câu lệnh log (`logger.debug("User " + heavyObject)`); dùng tham số giữ chỗ (`logger.debug("User {}", userId)`) để không tốn chi phí ghép chuỗi khi mức log đó bị tắt.

## 8. Bức tranh toàn cảnh

Từ giờ bạn có một ranh giới sạch giữa **mã nguồn** (bất biến, dùng chung mọi môi trường) và **cấu hình** (an toàn kiểu, kiểm chứng ngay khi bật qua `@ConfigurationProperties` và Profiles). Mảnh ghép cuối cùng của nền tảng lõi trước khi bước sang REST API là cách **Spring Framework 7 chuẩn hóa phòng chống lỗi null ngay từ lúc biên dịch với JSpecify**.',
    'Ưu tiên Java record với @ConfigurationProperties và @Validated thay cho @Value rải rác.|Áp dụng fail-fast: phát hiện thiếu hoặc sai cấu hình ngay khi ứng dụng khởi động.|Không commit mật khẩu hay khóa bí mật vào Git; dùng biến môi trường theo thứ tự ưu tiên cấu hình.|Dùng SLF4J với placeholder và structured logging thay vì nối chuỗi hay System.out.println.',
    TRUE
),
(
    (SELECT id FROM courses WHERE slug = 'module-1-nen-tang-va-co-che-loi-spring-boot-4'),
    'jspecify-null-safety-va-java-hien-dai',
    5,
    'Null Safety với JSpecify và nền tảng Java 21/25 hiện đại trong Spring Boot 4.2',
    'Chặn lỗi NullPointerException ngay từ lúc biên dịch bằng chuẩn JSpecify của Spring Framework 7 và tận dụng Record/Virtual Threads.',
    55,
    'Áp dụng @NullMarked, @Nullable của JSpecify và hiểu cách Java 21/25 LTS (records, sealed types, virtual threads) nâng chất lượng mã nguồn Spring Boot 4.2.',
    'Các annotation null-safety cũ thiếu đồng bộ giữa các thư viện khiến lập trình viên vẫn gặp NullPointerException bất ngờ trên production.',
    '## 1. Mục tiêu

Chúng ta muốn hợp đồng của mọi phương thức trong dịch vụ LMS trả lời dứt khoát câu hỏi: *"Giá trị này có bao giờ bằng null hay không?"* — để trình biên dịch và công cụ phân tích tĩnh bắt lỗi ngay trên máy lập trình viên, thay vì chờ người dùng gặp lỗi 500 trên production.

## 2. Chướng ngại đầu tiên

Hãy xem một đoạn code tìm khóa học theo slug quen thuộc:

```java
public class CourseTitleHelper {
    public String formatHeadline(String rawTitle) {
        return rawTitle.trim().toUpperCase();
    }
}
```

Khi nhìn chữ ký phương thức `formatHeadline(String rawTitle)`, cả người gọi lẫn trình biên dịch đều không biết `rawTitle` có được phép truyền `null` hay không. Một nơi khác trả về kết quả từ bộ nhớ đệm (vốn có thể không tìm thấy khóa học và trả `null`), truyền thẳng vào đây — và ứng dụng sập với `NullPointerException`. Trước đây, hệ sinh thái Java bị phân mảnh giữa hàng loạt annotation khác nhau (`javax.annotation.Nullable`, `org.jetbrains.annotations.Nullable`, `org.springframework.lang.Nullable`).

## 3. Tại sao điều đó xảy ra?

Trong thiết kế gốc của ngôn ngữ Java, mọi kiểu tham chiếu (như `String`, `Course`) mặc định đều chấp nhận giá trị `null`. Vì thiếu một chuẩn chung duy nhất trên toàn hệ sinh thái Spring, mỗi dự án dùng một kiểu annotation riêng, khiến IDE và công cụ kiểm tra tĩnh (như NullAway) khó suy luận chính xác ranh giới null khi đi qua Spring Framework, Spring Data và Spring Security.

## 4. Tìm ra giải pháp

Ở thế hệ **Spring Framework 7, Spring Data 4 và Spring Security 7**, toàn bộ hệ sinh thái đã thống nhất chuẩn **`JSpecify`**:

- Đặt **`@NullMarked`** ở mức package (thường trong `package-info.java`) để tuyên bố quy ước mặc định: **mọi kiểu tham chiếu trong package này đều không được phép null**.
- Chỉ đánh dấu **`@Nullable`** (của gói `org.jspecify.annotations`) ở những vị trí ngoại lệ thực sự có thể mang giá trị `null`.

Song song đó, kết hợp với tính năng Java hiện đại trên **Java 21 LTS và Java 25 LTS** (đặc biệt `record` cho DTO/Value Object, `sealed interface` cho kết quả nghiệp vụ hữu hạn, và **AOT Cache** của Project Leyden trên Java 25) giúp mã nguồn ngắn gọn, khó sai và khởi động nhanh hơn.

## 5. Hiểu sâu cơ chế & So sánh Before/After

Hãy xem `@NullMarked` như **biển báo quy ước một chiều của cả khu phố**. Nếu đầu mỗi con phố không có biển báo, tài xế phải cắm biển riêng lẻ ở từng ngôi nhà và rất dễ sót một ngõ. Khi đặt một biển chung *"Mặc định cấm null"* ở đầu gói (`package-info.java`), bạn chỉ cần đánh dấu vài vị trí đặc biệt *"Cho phép null"* (`@Nullable`), giúp mã nguồn cực kỳ thoáng mắt và khó bỏ sót.

*Giới hạn của phép ví von*: Bản thân annotation JSpecify **không** tự thêm câu lệnh `if (x == null)` vào bytecode khi chạy. Chúng là siêu dữ liệu hợp đồng dành cho **IDE và công cụ kiểm tra tĩnh** (như NullAway hoặc Error Prone) phát hiện lỗi từ lúc biên dịch.

**Before** (mơ hồ về null như ở Mục 2, không có hợp đồng rõ ràng).

**After** (khai báo hợp đồng rõ ràng với JSpecify trên package đã đánh dấu `@NullMarked`):

```java
@NullMarked
package com.springcourse.lms.course;

import org.jspecify.annotations.NullMarked;
```

```java
public class CourseTitleHelper {
    public String formatHeadline(@Nullable String rawTitle) {
        if (rawTitle == null || rawTitle.isBlank()) {
            return "KHOA HOC JAVA";
        }
        return rawTitle.trim().toUpperCase();
    }
}
```

Khi lập trình viên xóa khối kiểm tra `if (rawTitle == null)` trong lúc sửa code, trình kiểm tra tĩnh sẽ cảnh báo ngay lập tức rằng bạn đang gọi `.trim()` trên một tham chiếu `@Nullable`.

## 6. Chướng ngại tiếp theo

Bạn đã làm chủ nền tảng bên trong JVM của Spring Boot 4.2: IoC/DI, vòng đời Bean, Auto-configuration dạng module, cấu hình an toàn kiểu và Null Safety bằng JSpecify. Câu hỏi tiếp theo là: làm sao biến các dịch vụ nội bộ này thành những **endpoint HTTP an toàn, có kiểm tra dữ liệu đầu vào và chuẩn hóa lỗi** cho client (React, Mobile, dịch vụ khác) gọi vào?

## 7. Tiến hóa giải pháp

Trong lộ trình 2026, hãy kết hợp JSpecify với ba thói quen nhỏ nhưng giá trị cao:

1. Dùng `Optional<T>` cho giá trị trả về của hàm tìm kiếm (như repository) thay vì trả `null`.
2. Dùng `record` bất biến thay vì class getter/setter rườm rà khi truyền dữ liệu giữa các tầng.
3. Gắn công cụ phân tích tĩnh (như NullAway) vào Maven/Gradle build trong CI để bất kỳ vi phạm null-safety nào cũng chặn bản build trước khi lên production.

Lưu ý nguồn tài liệu chuẩn: luôn đối chiếu API với tài liệu gốc Spring Boot 4.2, Spring Framework 7 và dev.java thay vì chép trực tiếp annotation cũ từ bài viết giai đoạn 2021–2024.

## 8. Bức tranh toàn cảnh

Khép lại **Mô-đun 1**, toàn bộ 5 mảnh ghép đã nối liền với nhau: `ApplicationContext` lắp ráp các Bean theo nguyên lý IoC/DI; mỗi Bean tuân thủ vòng đời và scope stateless; các starter dạng module của Boot 4.2 kích hoạt cấu hình có điều kiện; `@ConfigurationProperties` khóa chặt thông số theo môi trường; và JSpecify giữ hợp đồng null rõ ràng ngay từ lúc biên dịch. Chúng ta đã có bộ khung vững chắc để bước sang **Mô-đun 2: Thiết kế RESTful API hiện đại**.',
    'Spring Framework 7, Spring Data 4 và Spring Security 7 chuẩn hóa Null Safety bằng JSpecify.|Đặt @NullMarked ở mức package và chỉ gắn @Nullable cho ngoại lệ thực sự có thể null.|JSpecify phục vụ phân tích tĩnh lúc biên dịch và IDE, không tự sinh kiểm tra null lúc runtime.|Kết hợp Java 21/25 LTS (record, sealed type, Optional) để giảm mã thừa và lỗi runtime.',
    TRUE
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer) VALUES
(
    (SELECT id FROM lessons WHERE slug = 'ioc-di-va-application-context'),
    1,
    'PREDICTION',
    'Nếu bạn khai báo hai class cùng implement interface EmailSender và cùng gắn @Service, chuyện gì xảy ra khi Spring khởi động EnrollmentService?',
    'Hãy nghĩ xem ApplicationContext có tự đoán được bạn muốn gửi email qua SMTP hay Cloud API không.',
    'Ứng dụng sẽ không khởi động và ném NoUniqueBeanDefinitionException vì Spring tìm thấy 2 ứng viên nhưng không biết chọn Bean nào. Cách sửa là gắn @Primary lên một Bean mặc định, dùng @Qualifier tại constructor, hoặc tách bằng @Profile.'
),
(
    (SELECT id FROM lessons WHERE slug = 'ioc-di-va-application-context'),
    2,
    'REFLECTION',
    'Vì sao Constructor Injection với field private final được khuyến nghị hơn Field Injection (@Autowired đặt trực tiếp trên field)?',
    'Hãy thử tưởng tượng cách bạn viết unit test thuần Java mà không khởi động Spring.',
    'Constructor Injection bắt buộc đối tượng luôn có đầy đủ phụ thuộc ngay khi tạo (không bị null bất ngờ), cho phép đánh dấu final bất biến, làm lộ rõ nếu một class phụ thuộc quá nhiều Bean, và cho phép gọi new trực tiếp trong unit test không cần reflection hay Spring Context.'
),
(
    (SELECT id FROM lessons WHERE slug = 'bean-lifecycle-va-scopes'),
    1,
    'DEBUGGING',
    'Một class @Service có biến private int requestCount = 0; dùng để đếm số request từ đầu tới giờ bằng requestCount++. Dù không lộ thông tin cá nhân, con số cuối ngày vẫn bị hụt khi tải cao. Vì sao?',
    'Nghĩ đến chuyện hai luồng cùng đọc và ghi một số nguyên không đồng bộ.',
    'Vì @Service là singleton nên nhiều luồng cùng thực thi requestCount++ (không phải thao tác nguyên tử: đọc, cộng 1, ghi đè), gây mất lượt cập nhật (race condition). Cần dùng AtomicInteger hoặc đẩy việc đếm sang Micrometer Counter.'
),
(
    (SELECT id FROM lessons WHERE slug = 'bean-lifecycle-va-scopes'),
    2,
    'PREDICTION',
    'Nếu bạn tiêm trực tiếp một Bean @Scope("prototype") vào constructor của một Bean @Service (singleton), mỗi lần gọi phương thức của Service có tạo ra đối tượng prototype mới không?',
    'Constructor của Bean singleton chạy bao nhiêu lần trong suốt vòng đời ứng dụng?',
    'Không! Constructor của singleton chỉ chạy một lần duy nhất lúc khởi động, nên nó giữ nguyên đúng một thể hiện prototype đó mãi mãi. Muốn lấy mới mỗi lần gọi, hãy tiêm ObjectProvider hoặc thiết kế lại để truyền dữ liệu qua tham số.'
),
(
    (SELECT id FROM lessons WHERE slug = 'auto-configuration-va-starter-boot-4'),
    1,
    'DEBUGGING',
    'Sau khi nâng cấp một bài mẫu từ Spring Boot 3 lên Spring Boot 4.2, ứng dụng chạy bình thường nhưng các bảng database không được tạo bởi Liquibase dù dependency liquibase-core vẫn có trong pom.xml. Nguyên nhân khả dĩ nhất là gì?',
    'Nhớ lại kiến trúc chia module của Spring Boot 4.x.',
    'Spring Boot 4.x đã tách auto-configuration ra theo module starter riêng. Chỉ khai báo liquibase-core không kéo theo module tự động cấu hình Liquibase; cần thay bằng spring-boot-starter-liquibase (hoặc chuyển sang starter của Flyway).'
),
(
    (SELECT id FROM lessons WHERE slug = 'auto-configuration-va-starter-boot-4'),
    2,
    'REFLECTION',
    'Khi bạn tự định nghĩa một @Bean custom cho DataSource, vì sao Spring Boot không báo lỗi trùng lặp với DataSource auto-configuration mặc định?',
    'Chú ý đến tên điều kiện @ConditionalOnMissingBean.',
    'Vì auto-configuration DataSource của Spring Boot được đánh dấu @ConditionalOnMissingBean(DataSource.class). Khi thấy bạn đã tự khai báo một Bean DataSource, cấu hình mặc định chủ động không kích hoạt để nhường quyền cho bạn.'
),
(
    (SELECT id FROM lessons WHERE slug = 'configuration-properties-profiles-logging'),
    1,
    'PREDICTION',
    'Với record JwtProperties có @Validated và @NotBlank String issuer, điều gì xảy ra khi biến môi trường APP_JWT_ISSUER bị gán thành chuỗi rỗng trên production?',
    'Nhớ lại nguyên tắc fail-fast của @ConfigurationProperties.',
    'Spring Boot sẽ từ chối hoàn toàn việc khởi động ứng dụng và in thông báo lỗi Binding/Validation rõ ràng trỏ tới thuộc tính app.jwt.issuer, ngăn ứng dụng chạy âm thầm với khóa cấu hình hỏng.'
),
(
    (SELECT id FROM lessons WHERE slug = 'configuration-properties-profiles-logging'),
    2,
    'REFLECTION',
    'Trong môi trường container/cloud, tại sao không nên ghi đè trực tiếp mật khẩu thật vào file application-prod.yml trong Git mà nên dùng biến môi trường?',
    'Xem xét cả yếu tố bảo mật lịch sử Git lẫn quy tắc tái sử dụng một bản build JAR duy nhất.',
    'Thứ nhất, mọi người có quyền đọc repo (và cả lịch sử commit) sẽ lộ bí mật. Thứ hai, dùng biến môi trường giúp giữ nguyên một artifact JAR/image duy nhất đi qua dev, staging và prod chỉ bằng cách đổi cấu hình lúc chạy (theo nguyên tắc 12-Factor App).'
),
(
    (SELECT id FROM lessons WHERE slug = 'jspecify-null-safety-va-java-hien-dai'),
    1,
    'PREDICTION',
    'Nếu một package được gắn @NullMarked nhưng bạn không cấu hình công cụ kiểm tra tĩnh như NullAway, truyền null vào một tham số không có @Nullable có bị ném lỗi ngay khi biên dịch javac thuần không?',
    'Nhớ lại giới hạn của phép ví von biển báo quy ước.',
    'Không! JSpecify cung cấp siêu dữ liệu chuẩn cho IDE và công cụ kiểm tra tĩnh (NullAway, Error Prone). Trình biên dịch javac thuần không tự chèn lệnh kiểm tra null lúc chạy hay từ chối biên dịch nếu không bật plugin phân tích tĩnh.'
),
(
    (SELECT id FROM lessons WHERE slug = 'jspecify-null-safety-va-java-hien-dai'),
    2,
    'REFLECTION',
    'Vì sao đặt @NullMarked ở mức package và chỉ đánh dấu @Nullable ở ngoại lệ lại an toàn hơn so với cách ngược lại (mặc định nullable và gắn @NonNull khắp nơi)?',
    'Nghĩ tới tỷ lệ thực tế các tham số/giá trị trả về không bao giờ được phép null trong code nghiệp vụ.',
    'Trong phần lớn code nghiệp vụ, đa số tham số và giá trị trả về đều không mong đợi null. Đặt @NullMarked làm mặc định giúp giảm mạnh số annotation phải gõ, khiến mọi chỗ có thể null (@Nullable) nổi bật rõ ràng và hạn chế việc quên đánh dấu.'
);
