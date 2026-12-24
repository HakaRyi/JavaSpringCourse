UPDATE lessons
SET title = 'IoC, Dependency Injection và ApplicationContext: Vì sao không tự gọi new khắp nơi?',
    summary = 'Câu chuyện vì sao trong SpringCourseBE bạn không hề thấy dòng new CourseService(...) nào — hiểu dễ dàng đảo ngược quyền điều khiển, tiêm phụ thuộc và người quản lý đối tượng của Spring.',
    teaching_goal = 'Tự giải thích được bằng lời đời thường Spring tạo và nối các lớp trong SpringCourseBE như thế nào, và vì sao cách này tốt hơn tự gọi new ở khắp nơi.',
    problem_statement = 'Nếu tự gọi new CourseService(...) ngay trong CourseController, mọi lớp bị dán chặt vào nhau khiến bạn không thể đổi cách lấy dữ liệu hay viết kiểm thử dễ dàng.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
Trong Spring, bạn **không tự tay tạo các đối tượng xử lý bằng từ khóa `new`**, mà giao việc đó cho một “người quản lý chung” của Spring. Người quản lý này tạo sẵn mọi thứ lúc ứng dụng khởi động, rồi tự động đưa đúng thứ mỗi lớp đang cần.

Hãy tưởng tượng sáng nay bạn mở dự án `SpringCourseBE` lên để đọc cách hệ thống lấy danh sách khóa học. Bạn mở file `course/controller/CourseController.java`, thấy nó dùng `courseService`. Bạn tò mò tìm xem `courseService` được tạo ở đâu — nhưng lùng khắp toàn bộ dự án, **không hề có một dòng `new CourseService(...)` nào cả**.

Vậy ai đã tạo ra nó, và nó chui vào `CourseController` bằng cách nào? Câu trả lời nằm ở 3 cái tên nghe hơi khó chịu nhưng ý nghĩa lại rất giản dị:
- **Đảo ngược quyền điều khiển (Inversion of Control — gọi tắt là IoC)**: Thay vì bạn tự tạo đồ, bạn trao quyền tạo đồ đó cho Spring.
- **Tiêm phụ thuộc (Dependency Injection — gọi tắt là DI)**: Spring tự động truyền thứ lớp này cần vào cho nó.
- **Ngữ cảnh ứng dụng (ApplicationContext)**: Tên gọi của chính “người quản lý chung” giữ và điều phối mọi đối tượng trong Spring.

## 2. Rắc rối thực tế khi chưa có nó
Trước khi dùng Spring, hãy thử tự viết `CourseController` bằng Java thuần xem điều gì xảy ra. Để trả về danh sách khóa học, `CourseController` cần `CourseService`. Còn `CourseService` lại cần `CourseRepository` để đọc bảng `courses` trong database.

Nếu bạn tự gọi `new` trực tiếp, đoạn code sẽ trông như thế này:

```java
public class CourseController {

    private final CourseService courseService = new CourseService(
            new CourseRepositoryImpl(),
            new LessonProgressRepositoryImpl(),
            new LessonServiceImpl()
    );
}
```

Lúc mới viết 2–3 file thì nhìn có vẻ ổn. Nhưng chỉ cần một tuần sau, dự án của bạn sẽ đụng ngay 3 rắc rối:
1. Mỗi khi `CourseService` cần thêm một công cụ mới (ví dụ bộ nhớ đệm hoặc ghi nhật ký), bạn phải lục sửa luôn cả `CourseController` dù `CourseController` chẳng dùng trực tiếp thứ đó.
2. Khi bạn muốn chạy kiểm thử bằng dữ liệu giả để không làm bẩn PostgreSQL thật, bạn **không thể tráo** `CourseRepositoryImpl` ra được vì nó đã bị hàn cứng ngay bên trong lớp.
3. Ở nơi khác (như `LessonController`), nếu ai đó lại gõ `new LessonServiceImpl()` thêm một lần nữa, ứng dụng tạo ra nhiều bản sao thừa thãi và rất khó kiểm soát.

## 3. Tại sao rắc rối này lại xảy ra?
Gốc rễ nằm ở chỗ `CourseController` đang **ôm đồm hai việc cùng lúc**:
- Việc chính của nó: nhận yêu cầu từ trình duyệt và trả về danh sách khóa học.
- Việc không nên ôm: tự lo cách tạo ra `CourseService`, `CourseRepository`, rồi mọi thứ kéo theo phía sau.

Khi hai lớp dính chặt vào nhau như vậy — trong lập trình gọi là **kết nối chặt (tight coupling)** — thì đụng vào một chỗ là cả dây chuyền phải sửa theo. Giống như việc sửa cái bóng đèn mà phải đập luôn cả mảng tường vậy.

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung một quán cà phê nhỏ có ba vị trí:
- **Nhân viên quầy lễ tân** (`CourseController`): nghe khách gọi món và đưa ly nước cho khách.
- **Nhân viên pha chế** (`CourseService`): biết công thức pha chế, tính toán xem món nào làm xong rồi.
- **Kho nguyên liệu** (`CourseRepository`): lấy hạt cà phê và sữa từ trong tủ ra.

Ở một quán làm ăn chuyên nghiệp, nhân viên pha chế **không bao giờ tự chạy ra vườn trồng cà phê hay tự đi mua máy pha**. Trước giờ mở cửa, **quản lý quán** (`ApplicationContext`) chuẩn bị sẵn quầy, đặt máy pha và rổ nguyên liệu ngay trước mặt từng người. Nhân viên chỉ việc tập trung làm đúng việc của mình.

> **Giới hạn của phép ẩn dụ:** Quản lý quán là con người nên có thể tùy cơ ứng biến. Còn `ApplicationContext` của Spring là phần mềm — nó chỉ biết cần tạo những gì khi bạn gắn nhãn rõ ràng như `@RestController`, `@Service`, hay `@Repository`.

## 5. Cách dự án SpringCourseBE giải quyết
Bây giờ bạn mở lại đúng hai file thật trong dự án để xem code sạch cỡ nào.

Đầu tiên là **`SpringCourseBE/src/main/java/com/springcourse/lms/course/controller/CourseController.java`**:

```java
@RestController
@RequestMapping("/api/v1/courses")
public class CourseController {

    private final CourseService courseService;

    public CourseController(CourseService courseService) {
        this.courseService = courseService;
    }
}
```

Đọc từng dòng thật chậm nhé:
- Nhãn `@RestController` báo cho Spring biết: “Hãy tạo sẵn `CourseController` giúp tôi và dùng nó để đón các yêu cầu web”.
- Dòng `private final CourseService courseService;` nói rõ: “Tôi **bắt buộc phải có** một `CourseService` mới làm việc được, và sau khi nhận xong thì không ai được đổi nó nữa (`final`)”.
- Hàm khởi tạo `public CourseController(CourseService courseService)` giống như cái cửa nhỏ để Spring đưa `CourseService` vào — kỹ thuật này gọi là **tiêm qua hàm khởi tạo (Constructor Injection)**.

Tiếp theo là **`SpringCourseBE/src/main/java/com/springcourse/lms/course/service/CourseService.java`**:

```java
@Service
@Transactional(readOnly = true)
public class CourseService {

    private final CourseRepository courseRepository;
    private final LessonProgressRepository progressRepository;
    private final LessonService lessonService;

    public CourseService(
            CourseRepository courseRepository,
            LessonProgressRepository progressRepository,
            LessonService lessonService
    ) {
        this.courseRepository = courseRepository;
        this.progressRepository = progressRepository;
        this.lessonService = lessonService;
    }
}
```

Bạn thấy không? `CourseService` cũng làm y hệt: nó không tự tạo `CourseRepository` hay `LessonService`, mà chỉ liệt kê đúng 3 thứ mình cần trong hàm khởi tạo.

## 6. Cách hoạt động từng bước
Quay lại câu hỏi đầu bài: **Khi bạn bấm chạy `LmsApplication.java`, chuyện gì đã thực sự diễn ra?**

1. **Bước 1 — Đi dạo tìm nhãn:** `ApplicationContext` quét toàn bộ thư mục `com.springcourse.lms` để tìm các lớp có gắn nhãn của Spring (`@RestController`, `@Service`, `@Repository`).
2. **Bước 2 — Lập danh sách cần tạo:** Nó thấy dự án có `CourseRepository`, `LessonProgressRepository`, `LessonService`, `CourseService`, và `CourseController`. (Những đối tượng do Spring quản lý kiểu này gọi là **đối tượng được Spring quản lý (Bean)**.)
3. **Bước 3 — Xếp thứ tự lắp ráp:** Nó nhìn vào hàm khởi tạo của từng lớp để biết ai cần ai trước. Nó tạo các kho dữ liệu (`Repository`) trước, rồi đưa chúng vào tạo `LessonService`, tiếp theo đưa vào tạo `CourseService`, cuối cùng mới đưa `CourseService` vào tạo `CourseController`.
4. **Bước 4 — Sẵn sàng đón khách:** Khi trình duyệt gọi `GET /api/v1/courses`, cả chuỗi đã nối dây xong xuôi và trả lời ngay tức khắc.

Nếu chẳng may bạn quên gắn nhãn `@Service` trên `CourseService`, ngay ở Bước 3 Spring sẽ dừng ứng dụng và báo lỗi rõ ràng luôn — giúp bạn phát hiện sớm thay vì đợi người dùng bấm vào mới sập.

## 7. Cạm bẫy hay gặp & Cách tránh
Khi học Spring trên mạng, bạn sẽ hay gặp kiểu viết tắt gọi là **tiêm trực tiếp vào biến (Field Injection)** như thế này:

```java
@Autowired
private CourseService courseService;
```

Nhìn ngắn hơn vài dòng thật, nhưng lại rất dễ gây rắc rối về sau:
- Bạn **không dùng được từ khóa `final`**, nên không đảm bảo biến luôn có giá trị.
- Bạn **không thấy rõ danh sách thứ lớp này cần** chỉ bằng cách nhìn hàm khởi tạo.
- Khi viết bài kiểm thử Java thuần không bật Spring, bạn **không thể truyền dữ liệu giả vào** qua hàm khởi tạo.

Vì vậy, trong `SpringCourseBE` (bạn cứ mở thử `auth/controller/AuthController.java` và `auth/service/AuthService.java`), toàn bộ dự án đều giữ đúng một thói quen: **luôn dùng `private final` và truyền qua hàm khởi tạo**.

Một lỗi nữa hay gặp là **phụ thuộc vòng tròn (circular dependency)**: lớp A cần lớp B, nhưng lớp B lại quay ngược lại đòi lớp A. Lúc đó Spring không biết tạo cái nào trước và sẽ báo lỗi ngay khi khởi động — dấu hiệu nhắc bạn tách phần logic dùng chung ra một lớp thứ ba.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Nói ngắn gọn trong hai câu: **Thay vì để từng lớp tự đi gọi `new` khắp nơi, bạn chỉ cần ghi rõ mình cần gì trong hàm khởi tạo rồi để `ApplicationContext` của Spring tạo sẵn và đưa vào.** Nhờ vậy mã nguồn của `SpringCourseBE` vừa gọn gàng, dễ đọc, vừa dễ thay thế khi kiểm thử.

Nhưng khoan đã — câu chuyện chưa dừng ở đây! Nếu có **100 học viên bấm vào xem khóa học cùng một lúc**, Spring có tạo ra 100 bản `CourseService` riêng, hay chỉ tạo đúng 1 bản dùng chung cho cả 100 người? Nếu dùng chung mà bạn lỡ lưu tên học viên vào biến của `CourseService` thì chuyện đáng sợ gì sẽ xảy ra? Ta sẽ mở màn tiếp theo ngay ở **Bài 1.2: Vòng đời Bean và Scopes**!

*Ghi chú nhãn hiệu: Spring® là nhãn hiệu của Broadcom Inc. và/hoặc các công ty con.*',
    key_takeaways = 'Thay vì mỗi lớp tự tạo đồ mình cần bằng new, hãy để Spring tạo sẵn và đưa vào qua hàm khởi tạo (Constructor Injection)|Bộ quản lý trung tâm đó gọi là ngữ cảnh ứng dụng (ApplicationContext)|Tất cả phụ thuộc đều khai báo private final nên code vừa rõ ràng vừa báo lỗi ngay lúc chạy nếu thiếu|Mở CourseController.java và CourseService.java sẽ thấy cả dự án dùng đúng 1 kiểu nối dây này'
WHERE slug = 'ioc-di-va-application-context';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Giả sử bạn xóa dòng chữ `@Service` ở ngay đầu file `CourseService.java` rồi chạy lại dự án `SpringCourseBE`, chuyện gì sẽ xảy ra?',
    hint = 'Hãy nhớ lại bước 1 và bước 3: Spring làm sao biết phải tạo `CourseService` để đưa cho `CourseController`?',
    answer = 'Ứng dụng sẽ dừng ngay khi khởi động và báo không tìm thấy bean `CourseService` để đưa vào hàm khởi tạo của `CourseController`. Nhờ báo lỗi sớm lúc bật server, bạn sửa được ngay thay vì đợi khách truy cập mới lỗi.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'ioc-di-va-application-context')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Hãy tự diễn đạt lại bằng 1–2 câu đời thường của riêng bạn: vì sao `CourseController` nhận `CourseService` qua hàm khởi tạo lại tốt hơn tự gõ `new CourseService(...)`?',
    hint = 'Gợi ý: thử nghĩ đến việc phải thay `CourseRepository` thật bằng bản giả để test, hoặc lúc `CourseService` cần thêm một phụ thuộc mới.',
    answer = '`CourseController` chỉ cần lo việc nhận yêu cầu web chứ không phải lo cách lắp ráp phía sau. Nhờ Spring tự tạo và truyền vào qua hàm khởi tạo, ta dễ thay thế đồ giả khi kiểm thử và không phải sửa dây chuyền mỗi khi lớp bên trong thay đổi.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'ioc-di-va-application-context')
  AND question_order = 2;

UPDATE lessons
SET title = 'Vòng đời Bean và Scopes: Vì sao đặt biến trạng thái trong Service lại làm lộ dữ liệu?',
    summary = 'Tiếp nối câu chuyện Bài 1.1: Spring chỉ tạo đúng 1 bản CourseService và JwtService dùng chung cho mọi học viên — hiểu rõ rủi ro lộ dữ liệu chéo và cách giữ Service an toàn.',
    teaching_goal = 'Giải thích được vì sao lưu thông tin riêng của một người dùng vào biến cấp lớp của @Service gây lộ dữ liệu, và nắm được các mốc chính từ lúc Spring tạo tới lúc hủy một Bean.',
    problem_statement = 'Nếu tiện tay tạo biến `private String currentLearnerKey;` ngay trong `CourseService`, hai học viên truy cập cùng lúc sẽ ghi đè dữ liệu lên nhau.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
Trong Spring, **mỗi lớp `@Service` hay `@RestController` mặc định chỉ được tạo ra đúng 1 bản duy nhất** để phục vụ tất cả người dùng cùng lúc — chế độ dùng chung này gọi là **phạm vi đơn bản (Singleton Scope)**.

Ở cuối Bài 1.1, chúng ta đã biết `ApplicationContext` tự tạo sẵn `CourseService` và đưa vào `CourseController`. Hôm nay, câu chuyện tiến thêm một bước: **đã có 100 học viên cùng mở trang chủ `SpringLeaf` vào đúng 9 giờ sáng.**

Tomcat (máy chủ web nằm bên trong Spring Boot) sẽ mở nhiều **luồng xử lý (thread)** chạy song song để không bắt ai phải đứng chờ. Vấn đề thú vị là: cả 100 luồng đó đều đang gọi chung vào **cùng một đối tượng `CourseService` duy nhất**!

## 2. Rắc rối thực tế khi chưa có nó
Hãy xem một lỗi rất nhiều bạn mới mắc vì thấy “tiện”. Giả sử một lập trình viên lười truyền tham số `learnerKey` giữa các hàm bên trong `CourseService`, nên kéo nó ra làm một biến chung của cả lớp:

```java
@Service
public class CourseService {

    private String currentLearnerKey;

    public List<CourseResponse> getPublishedCourses(CourseLevel level, String keyword, String learnerKey) {
        this.currentLearnerKey = learnerKey;
        return loadCoursesForCurrentLearner();
    }
}
```

Lúc bạn tự test một mình trên máy cá nhân, code chạy hoàn hảo 100%! Nhưng khi đưa lên mạng cho **An** (`user:1`) và **Bình** (`user:2`) cùng bấm mở trang khóa học đúng cùng một khoảnh khắc:
1. Luồng của **An** chạy vào và gán `this.currentLearnerKey = "user:1"`.
2. Ngay trước khi hàm của **An** kịp đọc lại biến đó để lấy tiến độ, luồng của **Bình** chen vào và ghi đè `this.currentLearnerKey = "user:2"`.
3. Luồng của **An** đọc lại `this.currentLearnerKey` → cầm nhầm `"user:2"`!

Hậu quả cực kỳ nghiêm trọng: **An nhìn thấy toàn bộ tiến độ học của Bình**, còn bạn thì vò đầu không hiểu tại sao chạy thử một mình không bao giờ tái hiện được lỗi!

## 3. Tại sao rắc rối này lại xảy ra?
Trong Java có hai chỗ lưu dữ liệu hoàn toàn khác nhau:
- **Biến cục bộ bên trong hàm** (như tham số `learnerKey` hoặc biến tạo ra trong thân hàm): mỗi người dùng một lượt chạy có một “mặt bàn riêng”, không ai chạm được vào của ai.
- **Biến nằm ở cấp lớp (`this.currentLearnerKey`)**: vì Spring chỉ tạo đúng 1 bản `CourseService` dùng chung (Singleton), nên **mọi luồng đều ghi chung lên đúng một ô nhớ đó**.

Đó là lý do người ta luôn dặn nhau phải giữ các lớp Service ở trạng thái **không lưu thông tin riêng của từng yêu cầu (stateless)**.

## 4. Ví dụ đời thường để dễ hình dung
Hãy tưởng tượng quầy giao dịch ngân hàng chỉ có **một cây bút bi công chứng duy nhất** (`Singleton Bean`) gắn sợi dây để giữa quầy.
- **Cách làm đúng:** Khách nào đến thì lấy **tờ giấy riêng của mình** (biến cục bộ / tham số hàm) rồi mượn cây bút đó ký tên. Ai ký xong trả bút lại, thông tin không bao giờ dính sang người sau.
- **Cách làm sai:** Nhân viên ngân hàng tiện tay **dán tên khách hàng lên thẳng thân cây bút** (`this.currentLearnerKey`). Hai khách cùng cầm bút một lúc là tên bị dán đè, nhầm hồ sơ ngay!

> **Giới hạn của phép ẩn dụ:** Cây bút thật chỉ có một người cầm tại một thời điểm. Còn một `CourseService` trong máy tính thực sự bị **hàng chục luồng chạy xuyên qua cùng một lúc**, nên tốc độ đè dữ liệu xảy ra nhanh đến mức bạn không kịp nhìn thấy bằng mắt.

## 5. Cách dự án SpringCourseBE giải quyết
Hãy mở file thật **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/service/JwtService.java`** để xem dự án giữ an toàn như thế nào:

```java
@Service
public class JwtService {

    private final JwtProperties properties;
    private final SecretKey signingKey;

    public JwtService(JwtProperties properties) {
        this.properties = properties;
        byte[] keyBytes = properties.secret().getBytes(StandardCharsets.UTF_8);
        if (keyBytes.length < 32) {
            throw new IllegalStateException("app.jwt.secret phải dài tối thiểu 32 bytes cho thuật toán HS256");
        }
        this.signingKey = Keys.hmacShaKeyFor(keyBytes);
    }
}
```

Để ý kỹ hai biến ở đầu lớp:
- `properties` và `signingKey` đều là **`private final`**. Chúng được chuẩn bị sẵn đúng **1 lần duy nhất** lúc bật server và **không bao giờ thay đổi** sau đó.
- Vì không bao giờ bị sửa, 1.000 người dùng cùng nhờ `JwtService` tạo mã đăng nhập (token) một lúc vẫn hoàn toàn an toàn, mà lại đỡ tốn công tạo đi tạo lại chìa khóa ký `signingKey`!

Còn với `CourseService.java` của dự án, `learnerKey` luôn được truyền thẳng qua tham số hàm và `Map<Long, Integer> completedByCourse = new HashMap<>();` được tạo mới **ngay bên trong hàm**, nên An và Bình có 2 cái giỏ riêng biệt hoàn toàn.

## 6. Cách hoạt động từng bước
Ngoài việc biết có 1 bản dùng chung, bạn cũng nên hình dung trọn vẹn **vòng đời của một đối tượng do Spring quản lý (Bean Lifecycle)** — từ lúc sinh ra đến lúc tắt server:

1. **Tạo đối tượng:** Spring gọi hàm khởi tạo, ví dụ `new JwtService(properties)`.
2. **Đưa phụ thuộc vào:** Spring truyền đủ các công cụ nó cần (như `JwtProperties` hay `CourseRepository`).
3. **Chuẩn bị lần cuối:** Nếu lớp có hàm gắn nhãn `@PostConstruct`, Spring chạy hàm đó để kiểm tra điều kiện hoặc nạp sẵn dữ liệu cấu hình.
4. **Bọc lớp bảo vệ nếu cần:** Với những lớp có `@Transactional` (như `CourseService` và `AuthService`), Spring bọc thêm một **lớp trung gian (proxy)** ở ngoài để tự mở và đóng giao dịch database.
5. **Làm việc xuyên suốt:** Đối tượng Singleton đứng trực phục vụ tất cả yêu cầu web cho tới khi bạn bấm `Ctrl + C` tắt server.
6. **Dọn dẹp lúc tắt:** Nếu có hàm gắn nhãn `@PreDestroy`, Spring gọi nó để đóng gọn tài nguyên rồi mới tắt hẳn.

## 7. Cạm bẫy hay gặp & Cách tránh
Bạn có thể tự hỏi: “Vậy lỡ một ngày tôi thật sự muốn mỗi lần cần là có một bản mới tinh thì sao?”. Spring có sẵn các **phạm vi (Scope)** khác ngoài `singleton`:
- **Tạo mới mỗi lần gọi (Prototype Scope)**: Mỗi lần xin là Spring tạo một đối tượng mới. Nhưng hãy nhớ Spring **không tự gọi bước dọn dẹp** lúc tắt cho loại này.
- **Riêng cho từng yêu cầu web (Request Scope)**: Mỗi lượt gọi HTTP có một bản riêng rồi tự hủy khi trả lời xong.

Tuy nhiên trong thực tế dự án Spring Boot (như `SpringCourseBE`), cách sạch và nhanh nhất vẫn là **giữ mọi Service ở chế độ Singleton mặc định**, không lưu dữ liệu người dùng vào biến cấp lớp, và chỉ truyền dữ liệu qua tham số hàm.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm lại: **Spring chỉ tạo đúng 1 bản `CourseService` hay `JwtService` dùng chung cho cả ứng dụng nên bạn chỉ được để thứ bất biến (`final`) trên cấp lớp, còn dữ liệu của từng học viên phải đi qua tham số hoặc biến cục bộ trong hàm.** Nhờ hiểu điều này, bạn tránh được một trong những lỗi bảo mật khó tìm nhất trong Java Backend.

Giờ chúng ta đã biết Spring tạo và giữ các đối tượng như thế nào. Nhưng có bao giờ bạn thắc mắc: **vì sao ta chưa từng tự viết `@Bean` nào cho Tomcat, kết nối PostgreSQL, hay bộ chuyển JSON, mà dự án vẫn tự có đủ cả?** Đó chính là câu chuyện **tự động cấu hình (Auto-configuration)** đang chờ bạn ở **Bài 1.3**!',
    key_takeaways = 'Mặc định mọi @Service, @RestController, @Repository chỉ có đúng 1 bản dùng chung cho cả ứng dụng (Singleton)|Vì nhiều người dùng cùng gọi chung 1 bản đó song song, tuyệt đối không lưu dữ liệu riêng của từng người vào biến của Service|Chỉ giữ các công cụ cố định (private final) như signingKey trong JwtService.java|Dữ liệu riêng của từng lượt gọi phải truyền qua tham số hoặc để trong biến cục bộ bên trong hàm'
WHERE slug = 'bean-lifecycle-va-scopes';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `CourseService.getPublishedCourses(...)`, dòng `Map<Long, Integer> completedByCourse = new HashMap<>();` nằm BÊN TRONG thân hàm. Nếu An và Bình cùng gọi API này một lúc, bản đồ tiến độ của hai người có bị lẫn vào nhau không?',
    hint = 'Hãy kiểm tra xem biến `completedByCourse` nằm ở cấp lớp (`this.*`) hay nằm bên trong hàm.',
    answer = 'Hoàn toàn không bị lẫn! Vì mỗi lượt gọi hàm tạo ra một `HashMap` mới riêng biệt cho riêng luồng đó, dùng xong là bỏ. Chỉ khi bạn đưa nó ra làm biến cấp lớp (`this.completedByCourse`) mới bị đè dữ liệu.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'bean-lifecycle-va-scopes')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Trong `JwtService.java`, vì sao việc giữ `signingKey` làm biến `private final` ở cấp lớp lại an toàn dù hàng nghìn học viên cùng gọi đăng nhập một lúc?',
    hint = 'Phân biệt giữa biến **bị ghi thay đổi** sau khi tạo và biến **chỉ đọc mãi mãi** sau khi khởi tạo.',
    answer = 'Vì `signingKey` được tạo đúng một lần lúc bật server và đánh dấu `final` nên không luồng nào sửa được nó nữa. Mọi luồng chỉ đọc cùng một chìa khóa nên vừa an toàn tuyệt đối vừa tiết kiệm công tính toán lại.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'bean-lifecycle-va-scopes')
  AND question_order = 2;

UPDATE lessons
SET title = 'Auto-configuration và cấu trúc Starter dạng module của Spring Boot 4.2',
    summary = 'Giải mã phép màu phía sau 11 dòng code của LmsApplication.java: Spring Boot tự nhìn thư viện bạn cài để dựng sẵn web server, database, Flyway và biết cách nhường chỗ khi bạn tự cấu hình.',
    teaching_goal = 'Hiểu cơ chế tự động cấu hình có điều kiện của Spring Boot, biết cách kiểm tra xem cái gì đã tự bật bằng cờ --debug, và nắm thay đổi tách nhỏ module starter ở Spring Boot 4.2.',
    problem_statement = 'Nếu không có Spring Boot, bạn phải tự tay khai báo hàng chục đối tượng nền (Tomcat, Jackson, DataSource, EntityManager) trước khi viết nổi 1 API đầu tiên.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Tự động cấu hình (Auto-configuration)** là tính năng Spring Boot tự nhìn vào các thư viện bạn đã cài trong `pom.xml`, rồi tự động dựng sẵn các đối tượng nền cần thiết như máy chủ web, kết nối cơ sở dữ liệu hay bộ đọc JSON.

Hãy mở file **`SpringCourseBE/src/main/java/com/springcourse/lms/LmsApplication.java`** — cả điểm khởi động của ứng dụng chỉ có vỏn vẹn khoảng 11 dòng code! Vậy mà ngay khi bạn bấm chạy, nó đã tự mở Tomcat ở cổng `8080`, tự kết nối PostgreSQL cổng `5433`, tự chạy Flyway tạo bảng và tự dựng cả tường lửa đăng nhập JWT.

Tất cả “phép màu” đó thực ra rất có logic, không hề bí ẩn chút nào.

## 2. Rắc rối thực tế khi chưa có nó
Nếu quay về thời dùng Java Spring cũ (chưa có Spring Boot), trước khi viết nổi dòng API `GET /api/v1/courses` đầu tiên, bạn phải tự tay:
- Tải và ghép đúng phiên bản của hàng chục thư viện không bị đụng nhau.
- Tự cài máy chủ Tomcat rời để chạy file ứng dụng.
- Tự viết hàng chục dòng cấu hình để nối `DataSource`, bộ quản lý `JPA`, bộ chuyển JSON `Jackson` và bộ định tuyến web.

Người mới thường tốn cả tuần chỉ để làm cho dự án “chạy được dòng Xin chào”.

## 3. Tại sao rắc rối này lại xảy ra?
Vì đại đa số dự án web đều lặp đi lặp lại cùng một bộ lắp ráp nền giống nhau đến 90%. Nhóm làm Spring nhận ra: thay vì bắt ai cũng tự lắp lại từ đầu, **nếu đã thấy có thư viện web và PostgreSQL trong dự án thì cứ tự lắp sẵn theo chuẩn an toàn nhất trước**, khi nào lập trình viên muốn khác thì tự ghi đè lại sau!

## 4. Ví dụ đời thường để dễ hình dung
Hãy nghĩ đến việc **mua một thùng mì gói hay bộ nồi lẩu đóng sẵn (Starter)**: bạn chỉ cần mua đúng 1 gói “Lẩu Hải Sản”, bên trong đã chia sẵn nước dùng, rau, gia vị hợp vị nhau rồi. Về nhà bật bếp là ăn được ngay.

Nếu bạn thích ăn cay hơn và tự bỏ thêm ớt nhà trồng (`@Bean` của bạn), bộ gia vị mặc định biết điều **không ép bạn phải dùng gói ớt sẵn nữa**.

> **Giới hạn của phép ẩn dụ:** Gói lẩu ngoài chợ không biết trong bếp bạn có sẵn gì. Còn Spring Boot trước khi tự tạo bất kỳ đối tượng nào đều chủ động soi xem **bạn đã tự tạo đối tượng cùng loại hay chưa** (`@ConditionalOnMissingBean`).

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`SpringCourseBE/pom.xml`**, bạn sẽ thấy các **gói thư viện khởi động sẵn (Starter)**:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Mỗi Starter chỉ là một “gói gom tiện lợi”: ví dụ `spring-boot-starter-web` kéo theo cả Tomcat lẫn bộ chuyển JSON Jackson đúng phiên bản ăn khớp nhau.

Còn trong **`SpringCourseBE/src/main/java/com/springcourse/lms/LmsApplication.java`**:

```java
@SpringBootApplication
@ConfigurationPropertiesScan
public class LmsApplication {

    public static void main(String[] args) {
        SpringApplication.run(LmsApplication.class, args);
    }
}
```

Nhãn `@SpringBootApplication` chính là công tắc bật cơ chế tự động cấu hình.

Và đây là màn “nhường chỗ” cực hay ngay trong dự án của bạn: khi ta cài `spring-boot-starter-security`, mặc định Spring Boot sẽ khóa chặt mọi đường dẫn bằng form đăng nhập có sẵn. Nhưng ngay khi **`auth/security/SecurityConfig.java`** tự khai báo `@Bean public SecurityFilterChain securityFilterChain(...)` để dùng JWT, Spring Boot thấy bạn đã tự làm rồi nên **lặng lẽ rút lui và dùng bản cấu hình của bạn**.

## 6. Cách hoạt động từng bước
Mỗi khi dự án khởi động, cơ chế tự động cấu hình chạy qua 4 bước rất gọn:

1. **Đọc danh sách thư viện:** Spring Boot kiểm tra xem trong `pom.xml` có những thư viện nào (ví dụ có PostgreSQL driver, có Flyway, có Security).
2. **Đọc cấu hình có điều kiện:** Với từng tính năng (như tự động tạo Flyway), nó tự hỏi 3 câu: *Có thư viện chưa? Có thông số cấu hình không? Người viết code đã tự tạo chưa?*
3. **Tự tạo nếu còn thiếu:** Chỉ khi cả 3 câu đều khớp, Spring Boot mới tự tạo sẵn Bean tương ứng (ví dụ `DataSource` nối tới cổng `5433`).
4. **In báo cáo nếu bạn muốn xem:** Nếu thêm cờ `--debug` lúc chạy, Spring Boot in ra danh sách dài nói rõ mục nào đã tự bật (*Positive matches*) và mục nào đã bỏ qua (*Negative matches*).

Với **Spring Boot 4.2** (chuẩn mới 2026), các gói Starter và tự động cấu hình vốn gom chung ở bản 3.x nay được **tách nhỏ thành từng gói riêng (module)** — ví dụ `spring-boot-starter-webmvc` cho phần web. Nhờ vậy dự án chỉ kéo đúng thứ mình cần, gọn nhẹ và khởi động nhanh hơn.

## 7. Cạm bẫy hay gặp & Cách tránh
Có bao giờ bạn nhìn log khởi động của `SpringCourseBE` và thấy dòng này chưa?

`Using generated security password: ...`

Đừng hoảng! Đó chính là dấu hiệu một cấu hình tự động mặc định (`UserDetailsServiceAutoConfiguration`) thấy bạn chưa tự khai báo bean `UserDetailsService` nên nó vẫn tự sinh ra một mật khẩu ngẫu nhiên (dù dự án ta đăng nhập bằng JWT nên không dùng đến nó).

Mỗi khi có cấu hình nào không chạy như ý, hãy bật cờ kiểm tra này để xem tận mắt Spring Boot đã bật hay bỏ qua lớp nào:

```bash
./mvnw spring-boot:run -Dspring-boot.run.arguments=--debug
```

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Spring Boot giúp bạn khởi động nhanh bằng cách nhìn các Starter trong `pom.xml` rồi tự lắp sẵn các Bean nền nếu bạn chưa tự viết.** Khi bạn tự định nghĩa `@Bean` riêng (như `SecurityFilterChain`), nó sẽ lịch sự nhường chỗ ngay.

Nhưng trong `SpringCourseBE`, các thông số như địa chỉ PostgreSQL cổng `5433`, thời hạn JWT `15 phút`, hay biến môi trường bí mật lại khác nhau giữa lúc **chạy thật** và lúc **chạy kiểm thử (H2)**. Làm sao quản lý đống cấu hình đó gọn gàng, không gõ nhầm tên biến? Ta bước sang **Bài 1.4: Cấu hình an toàn kiểu với `@ConfigurationProperties` và Profiles**!',
    key_takeaways = 'Các gói thư viện cài sẵn (Starter) trong pom.xml kéo theo đúng bộ công cụ cần dùng|Cơ chế tự động cấu hình (Auto-configuration) kiểm tra 3 điều kiện rồi mới tự tạo Bean giúp bạn|Nếu bạn tự viết @Bean SecurityFilterChain trong SecurityConfig, Spring Boot tự động nhường chỗ|Spring Boot 4.2 tách nhỏ Starter và auto-config thành từng module gọn nhẹ hơn bản 3.x'
WHERE slug = 'auto-configuration-va-starter-boot-4';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu bạn tự tạo một `@Bean SecurityFilterChain` trong `SecurityConfig.java` của dự án `SpringCourseBE`, màn hình đăng nhập mặc định do Spring Boot tự dựng có còn xuất hiện nữa không?',
    hint = 'Nhớ lại điều kiện `@ConditionalOnMissingBean` — Spring Boot xử lý thế nào khi thấy bạn đã tự khai báo?',
    answer = 'Không còn xuất hiện nữa! Spring Boot thấy bạn đã tự định nghĩa `SecurityFilterChain` nên điều kiện “khi chưa có bean này” không còn đúng, và nó tự động nhường chỗ hoàn toàn cho cấu hình JWT của bạn.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'auto-configuration-va-starter-boot-4')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Một bạn đồng đội thêm cấu hình lạ vào `application.yml` nhưng ứng dụng vẫn không có tác dụng. Lệnh nào nhanh nhất để xem Spring Boot có thực sự kích hoạt Auto-configuration đó hay đã bỏ qua?',
    hint = 'Có một cờ khởi động rất quen thuộc giúp in ra *Positive matches* và *Negative matches*.',
    answer = 'Chạy ứng dụng kèm cờ `--debug` (`./mvnw spring-boot:run -Dspring-boot.run.arguments=--debug`). Báo cáo Conditions Evaluation Report sẽ nói rõ auto-config nào đã bật, cái nào bị bỏ qua và lý do chính xác.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'auto-configuration-va-starter-boot-4')
  AND question_order = 2;

UPDATE lessons
SET title = 'Cấu hình type-safe với @ConfigurationProperties, Profiles và Structured Logging',
    summary = 'Cách SpringCourseBE gom trọn cấu hình JWT vào một record JwtProperties gọn gàng, tách riêng PostgreSQL thật và H2 test bằng Profiles mà không bao giờ sợ gõ nhầm chuỗi cấu hình.',
    teaching_goal = 'Gom nhóm cấu hình bằng @ConfigurationProperties trên Java record, tách môi trường chạy thật vs kiểm thử bằng Profiles và hiểu lợi ích của ghi log có cấu trúc (Structured Logging).',
    problem_statement = 'Rải @Value("${app.jwt...}") khắp nhiều file rất dễ gõ sai chính tả chuỗi cấu hình, làm constructor Service phình to và dễ ghi nhầm dữ liệu kiểm thử vào database chạy thật.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Cấu hình an toàn kiểu (`@ConfigurationProperties`)** là cách gom toàn bộ các thông số liên quan nhau trong file `application.yml` vào một lớp Java duy nhất để dễ quản lý và tránh gõ nhầm tên biến. Còn **Hồ sơ môi trường (Profiles)** giống như các bộ cài đặt riêng cho từng nơi chạy (máy cá nhân, môi trường kiểm thử, máy chủ thật).

Hãy nhìn vào bài toán thực tế của dự án `SpringCourseBE`:
- Khi bạn chạy ứng dụng bình thường, nó cần nối tới **PostgreSQL thật ở cổng `5433`**.
- Khi bạn chạy kiểm thử bằng `.\mvnw.cmd test`, nó phải dùng **cơ sở dữ liệu tạm trong RAM (H2)** để không làm hỏng tài khoản thật của bạn.
- Và các file `JwtService`, `AuthController` đều cần đọc cùng một nhóm thông số JWT: khóa bí mật, thời hạn `15 phút`, thời hạn `7 ngày`, tên cookie.

## 2. Rắc rối thực tế khi chưa có nó
Nếu không gom lại, bạn thường phải rải `@Value` khắp nơi như thế này:

```java
public JwtService(
        @Value("${app.jwt.secret}") String secret,
        @Value("${app.jwt.access-token-expiration-ms}") long accessExp,
        @Value("${app.jwt.refresh-token-expiration-ms}") long refreshExp
)
```

Chỉ sau vài ngày, bạn sẽ thấy ngay hai cái bẫy khó chịu:
1. Chỉ cần một nơi gõ nhầm 1 chữ (`expriation` thay vì `expiration`), Java **không hề nhắc lỗi** lúc viết code — đến khi bật server lên mới nổ lỗi.
2. Nếu không tách riêng môi trường kiểm thử, một ngày lỡ tay chạy test là **dữ liệu thật trong PostgreSQL bị xóa hoặc chèn đầy user test**!

## 3. Tại sao rắc rối này lại xảy ra?
Vì `@Value` chỉ đọc **một chuỗi ký tự rời rạc** ở từng chỗ một. Khi cấu hình dự án lớn lên (có 5 thông số JWT, 4 thông số CORS, 4 thông số DB), việc truyền từng chuỗi và con số riêng lẻ làm constructor dài lê thê và rất khó kiểm tra tổng thể.

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung **bảng cầu dao điện ở nhà bạn**:
- Các công tắc được **gom gọn trong một hộp duy nhất** và ghi nhãn rõ ràng: cụm “Điều hòa”, cụm “Đèn bếp” (`@ConfigurationProperties`).
- Bạn có hai chế độ gạt nhanh là **“Ở nhà”** và **“Đi vắng”** (`Profiles`): đổi 1 nút là cả hệ thống tự bật/tắt đúng các thiết bị tương ứng.

> **Giới hạn của phép ẩn dụ:** Cầu dao điện có thể gạt qua lại khi đang dùng. Còn cấu hình `JwtProperties` dạng `record` của Spring được **đọc 1 lần rồi khóa chặt** lúc khởi động để giữ ổn định trong suốt thời gian chạy.

## 5. Cách dự án SpringCourseBE giải quyết
Đầu tiên, mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/JwtProperties.java`**:

```java
@ConfigurationProperties(prefix = "app.jwt")
public record JwtProperties(
        String secret,
        long accessTokenExpirationMs,
        long refreshTokenExpirationMs,
        String refreshCookieName,
        boolean refreshCookieSecure
) {
}
```

Nhãn `@ConfigurationProperties(prefix = "app.jwt")` dặn Spring: “Hãy gom mọi dòng bắt đầu bằng `app.jwt.` trong file YAML đổ thẳng vào 5 ô của bản ghi `JwtProperties` này!”. Và ở `LmsApplication.java`, ta chỉ cần đặt thêm `@ConfigurationPropertiesScan` để Spring tự quét thấy nó.

Tiếp theo là các giá trị thật trong **`SpringCourseBE/src/main/resources/application.yml`**:

```yaml
app:
  jwt:
    secret: ${JWT_SECRET:springLeafCartoonAcademy2026SuperSecretSigningKeyAtLeast64BytesLong!}
    access-token-expiration-ms: ${JWT_ACCESS_EXP_MS:900000}
    refresh-token-expiration-ms: ${JWT_REFRESH_EXP_MS:604800000}
    refresh-cookie-name: ${JWT_REFRESH_COOKIE_NAME:springleaf_refresh_token}
    refresh-cookie-secure: ${JWT_REFRESH_COOKIE_SECURE:false}
```

Để ý cú pháp `${TEN_BIEN:gia_tri_mac_dinh}`: trên máy bạn chưa set biến môi trường thì nó dùng giá trị sau dấu hai chấm để chạy ngay được; nhưng khi lên máy chủ thật, bạn chỉ việc truyền biến môi trường `JWT_SECRET` mới mà **không phải sửa lại một dòng code nào**!

Còn khi chạy test (`@ActiveProfiles("test")`), Spring tự nạp thêm **`src/test/resources/application-test.yml`** để đổi database sang H2 in-memory mà không chạm tới cổng `5433`.

## 6. Cách hoạt động từng bước
1. **Đọc file mặc định:** Khi server bật lên, Spring Boot nạp `application.yml`.
2. **Ghi đè theo môi trường:** Nếu có bật Profile (như `test`), Spring Boot đọc tiếp `application-test.yml` và chỉ ghi đè những dòng trùng tên.
3. **Ưu tiên biến môi trường:** Nếu hệ điều hành có biến `DB_URL` hay `JWT_SECRET`, giá trị đó sẽ thắng giá trị mặc định trong file YAML.
4. **Đổ vào `JwtProperties`:** Toàn bộ nhóm `app.jwt.*` được gom thành 1 đối tượng `record` bất biến rồi tiêm gọn gàng vào `JwtService` và `AuthController`.

## 7. Cạm bẫy hay gặp & Cách tránh
Khi đưa dự án lên mạng thật (có HTTPS), bạn **tuyệt đối không để quên** hai điểm này:
- Luôn truyền **`JWT_SECRET`** riêng dài tối thiểu 64 ký tự và đặt **`JWT_REFRESH_COOKIE_SECURE=true`** để cookie chỉ đi qua kết nối mã hóa HTTPS.
- Với hệ thống đông người dùng, dòng log chữ thuần khó lọc lỗi bằng máy. Spring Boot hỗ trợ **ghi log có cấu trúc (Structured Logging)** dạng JSON chỉ bằng vài dòng cấu hình:

```yaml
logging:
  structured:
    format:
      console: ecs
```

Nhờ xuất ra từng trường rõ ràng (`level`, `logger`, `message`), công cụ theo dõi log sẽ tìm đúng lỗi của một học viên trong tích tắc.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Gói gọn trong 2 câu: **Gom các thông số cùng nhóm vào một `record` có `@ConfigurationProperties` giúp code sạch và tránh gõ sai, còn `Profiles` giúp tách biệt hẳn môi trường chạy thật với kiểm thử.** Mật khẩu và khóa bí mật luôn phải truyền qua biến môi trường khi deploy thật.

Bây giờ bạn đã quen với kiểu `record` dùng cho `JwtProperties` rồi. Nhưng vẫn còn một “kẻ thù âm thầm” hay đánh sập ứng dụng Java nhất: **lỗi truy cập vào giá trị rỗng (`NullPointerException`)**. Làm sao chặn lỗi đó ngay từ lúc viết code? Hẹn gặp bạn ở **Bài 1.5: An toàn với giá trị rỗng bằng JSpecify & Java hiện đại**!',
    key_takeaways = 'Gom các thông số cùng nhóm (như app.jwt.*) vào một Java record có @ConfigurationProperties|Dùng Profiles (default vs test) để tự đổi từ PostgreSQL 5433 sang H2 in-memory khi chạy test|Mật khẩu và khóa bí mật luôn đọc qua biến môi trường (${JWT_SECRET}), không ghi cứng khi lên mạng thật|Structured Logging (JSON) giúp công cụ tìm log đọc được từng trường rõ ràng trên production'
WHERE slug = 'configuration-properties-profiles-logging';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Nếu bạn chạy `SpringCourseBE` trên server production và đặt biến môi trường `DB_URL=jdbc:postgresql://prod-db:5432/lms`, ứng dụng sẽ dùng địa chỉ `prod-db` hay vẫn dùng `localhost:5433` ghi trong `application.yml`?',
    hint = 'Hãy nhớ quy tắc ưu tiên khi có cú pháp `${DB_URL:jdbc:postgresql://localhost:5433/...}`.',
    answer = 'Nó sẽ dùng **`prod-db:5432`**! Giá trị sau dấu hai chấm trong `${DB_URL:...}` chỉ là giá trị dự phòng khi biến môi trường `DB_URL` chưa được thiết lập.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'configuration-properties-profiles-logging')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Khi triển khai `SpringCourseBE` lên tên miền HTTPS thật cho người dùng truy cập, bạn cần đổi giá trị cấu hình nào trong nhóm `app.jwt` để bảo vệ cookie Refresh Token?',
    hint = 'Nghĩ tới việc ngăn trình duyệt gửi cookie qua kết nối HTTP không mã hóa và tránh dùng secret mặc định công khai trên Git.',
    answer = 'Cần đặt **`JWT_REFRESH_COOKIE_SECURE=true`** (chỉ gửi cookie qua HTTPS) và truyền một **`JWT_SECRET`** ngẫu nhiên mới thật dài qua biến môi trường thay cho chuỗi mặc định.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'configuration-properties-profiles-logging')
  AND question_order = 2;

UPDATE lessons
SET title = 'Null Safety với JSpecify và nền tảng Java 21/25 hiện đại trong Spring Boot 4.2',
    summary = 'Khép lại Mô-đun 1 bằng cách hiểu vì sao giá trị rỗng (null) hay gây sập API, và cách record của Java 21 kết hợp nhãn @Nullable của JSpecify giúp bạn chặn lỗi ngay từ khi gõ code.',
    teaching_goal = 'Phân biệt rõ trường nào bắt buộc có dữ liệu và trường nào được phép rỗng (null) trong các record của SpringCourseBE, đồng thời hiểu vai trò của @NullMarked / @Nullable (JSpecify) trên Spring Boot 4.2.',
    problem_statement = 'Trong Java truyền thống, mọi biến đều có thể lén mang giá trị null — chỉ cần quên kiểm tra `user == null` ở một API công khai như GET /api/v1/courses là server nổ lỗi 500 ngay.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**An toàn với giá trị rỗng (Null Safety)** là cách ghi rõ ngay trên code: **ô dữ liệu nào chắc chắn luôn có giá trị**, và **ô nào có thể bị trống (`null`)** — để công cụ lập trình nhắc bạn kiểm tra trước khi ứng dụng chạy thật. Bộ nhãn chuẩn mà Spring Boot 4.2 dùng cho việc này tên là **JSpecify**.

Hãy nhìn thẳng vào file `course/controller/CourseController.java` của dự án `SpringCourseBE`. Ở hàm lấy danh sách khóa học công khai, có tham số `@AuthenticationPrincipal AuthenticatedUser user`:
- Nếu người xem **đã đăng nhập**, `user` có đầy đủ `id`, `email`, `fullName`.
- Nếu người xem **là khách chưa đăng nhập**, `user` sẽ bằng **`null`**!

Chỉ cần một bạn mới sơ ý gõ thẳng `user.learnerKey()` mà quên kiểm tra `user == null`, là trang chủ lập tức nổ lỗi `500`!

## 2. Rắc rối thực tế khi chưa có nó
Mở thêm file `lesson/dto/LessonDetailResponse.java` của dự án bạn sẽ thấy rất nhiều ô “khi có khi không”:
- Ở bài học đầu tiên của khóa, `previousLessonSlug` (bài trước) bằng **`null`** vì làm gì có bài trước!
- Ở bài học cuối cùng của khóa, `nextLessonSlug` (bài sau) cũng bằng **`null`**.
- Một khóa học chưa gắn ảnh riêng có `thumbnailUrl` bằng **`null`**.

Nếu không đánh dấu rõ những ô này, người đọc code sau bạn phải mở từng file, lục từng dòng để đoán mò xem chỗ nào cần viết `if (... != null)` và chỗ nào không.

## 3. Tại sao rắc rối này lại xảy ra?
Trong Java truyền thống, **mọi kiểu đối tượng (`String`, `Course`, `AuthenticatedUser`) đều mặc định cho phép bằng `null`**. Trước đây mỗi thư viện lại tự chế một bộ nhãn riêng gây rối loạn, không thống nhất giữa Spring, Hibernate và các công cụ phân tích code.

Đó là lý do cả hệ sinh thái **Spring Framework 7 / Spring Boot 4.2** đồng loạt chuyển sang một chuẩn chung duy nhất là **JSpecify**.

## 4. Ví dụ đời thường để dễ hình dung
Hãy hình dung **tờ đơn đăng ký học lái xe**:
- Các ô có dấu **sao đỏ (*)** như Họ tên, Số điện thoại là **bắt buộc phải điền** (mặc định không được `null` — `@NullMarked`).
- Ô “Số bằng lái xe cũ” ghi rõ **(nếu có)** — được phép để trống (`@Nullable`).

Nhờ ghi rõ ngay trên tờ đơn, người nhận hồ sơ biết chính xác ô nào phải kiểm tra kỹ, ô nào bỏ qua cũng không sao.

> **Giới hạn của phép ẩn dụ:** Nhãn `@NullMarked` và `@Nullable` của JSpecify là **lời nhắc lúc viết code và biên dịch**. Nếu một dữ liệu từ bên ngoài (JSON từ trình duyệt hoặc bảng database) cố tình lọt `null` vào lúc đang chạy, riêng nhãn JSpecify sẽ **không tự chặn lỗi** — ta vẫn cần kiểm tra lúc chạy bằng `@Valid` và `NOT NULL`.

## 5. Cách dự án SpringCourseBE giải quyết
Trước hết, dự án tận dụng **bản ghi bất biến (`record`)** của Java 21 để làm cho các gói dữ liệu (DTO) cực kỳ ngắn gọn và không bị sửa bậy.

Mở **`SpringCourseBE/src/main/java/com/springcourse/lms/auth/model/AuthenticatedUser.java`**:

```java
public record AuthenticatedUser(
        Long id,
        String email,
        String fullName,
        UserRole role
) {
    public String learnerKey() {
        return "user:" + id;
    }
}
```

Và ngay ở `CourseController.java`, chúng ta kiểm tra tường minh `user == null`:

```java
String learnerKey = user == null ? null : user.learnerKey();
return ApiResponse.ok(courseService.getPublishedCourses(level, keyword, learnerKey));
```

Khi bạn áp dụng chuẩn **JSpecify của Spring Boot 4.2**, bạn đặt `@NullMarked` một lần cho cả thư mục (trong `package-info.java`) để mặc định **không ô nào được null**, rồi chỉ gắn `@Nullable` vào đúng những ô thật sự có thể trống:

```java
public record LessonDetailResponse(
        Long id,
        String slug,
        String title,
        List<String> keyTakeaways,
        @Nullable String previousLessonSlug,
        @Nullable String nextLessonSlug
) {
}
```

Để ý phía Frontend **`SpringCourseFE/src/features/lessons/types.ts`** cũng dùng cách viết tương ứng: `previousLessonSlug: string | null;` — hai bên Backend và Frontend khớp nhau y như hai nửa ổ khóa!

## 6. Cách hoạt động từng bước
1. **Đặt mặc định sạch cho cả package:** Gắn `@NullMarked` để quy ước mọi tham số và kết quả trả về đều phải có giá trị thật.
2. **Đánh dấu ngoại lệ rõ ràng:** Chỉ ô nào thực sự có thể trống (như `previousLessonSlug`, `thumbnailUrl`) mới gắn `@Nullable`.
3. **IDE & công cụ kiểm tra nhắc ngay khi gõ:** Nếu bạn lỡ gọi `lesson.previousLessonSlug().length()` mà chưa kiểm tra `null`, IDE hoặc công cụ kiểm tra lúc biên dịch sẽ gạch vàng/đỏ cảnh báo ngay tại dòng đó.
4. **Kết hợp bảo vệ lúc chạy:** Dữ liệu từ người dùng vẫn đi qua `@Valid` (`@NotBlank`, `@Email`) và database vẫn đặt cột `NOT NULL`.

## 7. Cạm bẫy hay gặp & Cách tránh
Một nhầm lẫn phổ biến là nghĩ rằng “tôi đã gắn `@NullMarked` rồi thì không cần `@NotBlank` trên `RegisterRequest` nữa”. Hãy luôn nhớ:
- **JSpecify (`@NullMarked` / `@Nullable`)**: giúp lập trình viên không viết code ẩu lúc gõ và biên dịch.
- **Jakarta Validation (`@NotBlank`, `@Email`, `@Size`)**: chặn dữ liệu sai do người dùng hoặc kẻ xấu gửi lên lúc server đang chạy.
- **Database `NOT NULL`**: chốt chặn cuối cùng giữ sạch dữ liệu trong PostgreSQL.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Java 21 `record` giúp các gói dữ liệu gọn sạch, còn JSpecify giúp bạn ghi rõ ô nào bắt buộc có và ô nào được phép rỗng (`null`) để chặn lỗi `NullPointerException` sớm ngay từ lúc gõ code.** Khi ghép chung với `@Valid` và `NOT NULL`, dữ liệu được bảo vệ cả lúc viết lẫn lúc chạy.

Xin chúc mừng bạn đã đi trọn **Mô-đun 1**! Giờ chúng ta đã hiểu cách Spring tạo, quản lý, tự cấu hình và bảo vệ kiểu dữ liệu cho các lớp bên trong. Ở **Mô-đun 2**, ta sẽ bước ra cửa trước của ứng dụng để xem **một yêu cầu HTTP từ trình duyệt React bay vào `CourseController` và quay ngược ra JSON như thế nào!**',
    key_takeaways = 'Bản ghi bất biến (record) của Java 21 giúp gom dữ liệu DTO chỉ trong vài dòng ngắn sạch|JSpecify là bộ nhãn chuẩn (@NullMarked, @Nullable) giúp IDE và trình biên dịch cảnh báo sớm chỗ có thể bị rỗng (null)|Nhãn tĩnh chỉ nhắc lúc viết code, nên thực tế vẫn cần kết hợp kiểm tra dữ liệu đầu vào (@Valid) và ràng buộc NOT NULL trong database|Phía TypeScript (SpringCourseFE) cũng khai báo string | null khớp y hệt với Backend'
WHERE slug = 'jspecify-null-safety-va-java-hien-dai';

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Trong `CourseController.getCourses(...)`, giả sử ai đó xóa đoạn kiểm tra `user == null ? null : user.learnerKey()` và gọi thẳng `user.learnerKey()`. Ai sẽ bị dính lỗi `500` ngay lập tức?',
    hint = 'Hãy nghĩ xem lúc nào Spring Security để biến `user` bằng `null` trên endpoint công khai `/api/v1/courses`.',
    answer = 'Mọi **khách chưa đăng nhập** mở trang danh sách khóa học sẽ dính ngay lỗi `500 NullPointerException`! Vì `/api/v1/courses` mở công khai nên khi chưa có JWT, `user` là `null`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jspecify-null-safety-va-java-hien-dai')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Nếu bạn đã gắn `@NullMarked` (JSpecify) cho cả package DTO, bạn có còn cần giữ `@NotBlank` ở `RegisterRequest.java` nữa không? Vì sao?',
    hint = 'Phân biệt giữa việc kiểm tra lúc biên dịch code và việc kiểm tra dữ liệu thật người dùng gửi lên lúc server đang chạy.',
    answer = 'Vẫn **bắt buộc phải giữ `@NotBlank`**! Vì JSpecify chỉ kiểm tra tĩnh lúc viết code/biên dịch, còn kẻ xấu hoặc form lỗi vẫn có thể gửi JSON chứa `"fullName": null` hay `""` vào API lúc đang chạy.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jspecify-null-safety-va-java-hien-dai')
  AND question_order = 2;
