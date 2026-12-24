INSERT INTO courses (
    slug,
    title,
    subtitle,
    description,
    level,
    duration_hours,
    lessons_count,
    instructor_name,
    thumbnail_url,
    published,
    module_order,
    prerequisites,
    learning_outcomes,
    tech_stack
) VALUES (
    'module-0-java-core-va-java-21-25-hien-dai',
    'Mô-đun 0: Java Core & Java 21/25 Hiện đại',
    'Nền tảng vững chắc trước khi bước vào Spring Boot: OOP & Interface, Collections & Generics, Exception & Optional, Lambda/Stream, Records/Pattern Matching và Virtual Threads.',
    'Khóa học mở đường xây dựng dựa trên nguồn chính thống dev.java, inside.java và lộ trình Java 21/25 LTS. Mỗi bài học áp dụng phương pháp Problem-Driven Teaching và lấy trực tiếp mã nguồn thật từ dự án SpringCourseBE để bạn thấy ngay kiến thức Java Core được dùng như thế nào trong một backend Spring Boot thực tế.',
    'BEGINNER',
    7,
    6,
    'Giáo trình Chuẩn 2026',
    NULL,
    TRUE,
    0,
    'Biết cú pháp lập trình cơ bản (biến, vòng lặp, câu lệnh điều kiện, hàm) và có JDK 21+ trên máy.',
    'Thiết kế class sạch bằng Interface, Composition và enum; chọn đúng List/Set/Map/LinkedHashMap và viết Generics như ApiResponse<T>; xử lý lỗi an toàn bằng Optional, Unchecked Exception và try-with-resources; viết Stream API cô đọng; làm chủ Java 21/25 record, Text Blocks, Pattern Matching; hiểu JVM Stack/Heap và Virtual Threads.',
    'Java 21/25 LTS · OOP & Generics · Stream API · Virtual Threads · dev.java'
);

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
) VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'oop-interface-va-composition',
    1,
    'OOP, Interface & Composition: Vì sao Spring ưu tiên Interface thay vì kế thừa sâu?',
    'Hiểu tận gốc đóng gói, đa hình qua interface và ưu tiên composition hơn kế thừa sâu — soi thẳng vào CourseRepository, PasswordEncoder và UserRole của SpringCourseBE.',
    25,
    'Phân biệt rõ khi nào dùng interface vs class kế thừa; áp dụng được đóng gói (encapsulation) và composition đúng như cách kiến trúc 3-layer của SpringCourseBE đang vận hành.',
    'Nếu xây dựng tầng dữ liệu và bảo mật bằng cây kế thừa sâu (BaseEntity -> BaseAuditedService -> BaseCourseService -> ...), chỉ cần đổi cách mã hóa mật khẩu hoặc thêm loại truy vấn là cả cây class vỡ dây chuyền.',
    '## 1. Bối cảnh & Mục tiêu
Theo lộ trình chính thống của **`dev.java`**, trước khi học Spring Boot bạn phải nắm vững tư duy hướng đối tượng (OOP) theo kiểu Java hiện đại: không phải cố nhét mọi thứ vào cây kế thừa `extends` 4–5 tầng, mà là **đóng gói chặt trạng thái** và **ghép nối qua Interface (Composition)**.

Hãy mở ngay 3 file thật trong dự án `SpringCourseBE` của bạn:
- `course/repository/CourseRepository.java` (một `interface`)
- `auth/security/SecurityConfig.java` (trả về `interface PasswordEncoder`)
- `lesson/model/LessonProgress.java` (đóng gói quy tắc trong hàm `update(...)`)

> **Ví dụ đời thường**: Interface giống như **ổ cắm điện chuẩn 2 chấu** — tường (Service) chỉ cần biết ổ cắm cung cấp điện 220V (`PasswordEncoder`), không quan tâm phía sau là điện mặt trời hay thủy điện (`BCryptPasswordEncoder` hay `Argon2PasswordEncoder`). *Ranh giới ẩn dụ*: ổ cắm chỉ định nghĩa 1 loại đầu vào/ra vật lý, còn interface Java còn cho phép 1 class cài đặt nhiều hợp đồng cùng lúc.

## 2. Chướng ngại đầu tiên
Giả sử trong `AuthService.java`, thay vì phụ thuộc vào interface `PasswordEncoder`, bạn khai báo cứng:

```java
public class AuthService {
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
}
```

Hoặc bạn viết một cây kế thừa dài để dùng chung logic:

```java
class BaseEntity { }
class BaseAuditedEntity extends BaseEntity { }
class BaseTimestampedUser extends BaseAuditedEntity { }
class LearnerUser extends BaseTimestampedUser { }
```

Đến ngày công ty muốn đổi sang `Argon2PasswordEncoder` hoặc muốn viết unit test với bộ mã hóa giả chạy nhanh trong 1 ms, bạn buộc phải sửa hàng loạt file đang tham chiếu cứng class cụ thể!

## 3. Tại sao điều đó xảy ra?
Java chỉ cho phép **đơn kế thừa class (`extends` 1 class duy nhất)**, nên kế thừa sâu tạo ra quan hệ gắn chặt (tight coupling): thay đổi 1 dòng ở class cha có thể làm hỏng hành vi của 10 class con mà không ai ngờ tới. Ngược lại, **polymorphism qua interface** giúp code phía trên chỉ phụ thuộc vào **hợp đồng hành vi**, không phụ thuộc chi tiết bên dưới.

## 4. Tìm ra giải pháp
Xem cách `SpringCourseBE` áp dụng Interface + Composition sạch sẽ ngay trong dự án:

File `SpringCourseBE/src/main/java/com/springcourse/lms/auth/security/SecurityConfig.java`:
```java
@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

File `SpringCourseBE/src/main/java/com/springcourse/lms/course/repository/CourseRepository.java`:
```java
public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByPublishedTrueOrderByModuleOrderAsc();

    List<Course> findByPublishedTrueAndLevelOrderByModuleOrderAsc(CourseLevel level);

    Optional<Course> findBySlugAndPublishedTrue(String slug);
}
```

Và xem cách **`LessonProgress.java`** đóng gói quy tắc nghiệp vụ thay vì để Service tự gọi `setCompleted(true)` rồi quên gán `completedAt`:
```java
public void update(boolean completed, String personalNotes) {
    Instant now = Instant.now();
    this.completed = completed;
    this.personalNotes = personalNotes;
    if (completed) {
        if (this.completedAt == null) {
            this.completedAt = now;
        }
    } else {
        this.completedAt = null;
    }
    this.updatedAt = now;
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Kế thừa sâu / phụ thuộc cứng class | Interface & Composition (`SpringCourseBE`) |
| --- | --- | --- |
| Đổi thuật toán mã hóa | Sửa khắp nơi dùng `BCryptPasswordEncoder` | Sửa đúng 1 dòng `@Bean PasswordEncoder` |
| Tái sử dụng logic | Phải nhét vào `Base*` ngày càng phình to | Tiêm dependency cần dùng qua constructor |
| An toàn dữ liệu Entity | `setCompleted(true)` dễ quên `completedAt` | `update(...)` đảm bảo bất biến nghiệp vụ |

Chính nhờ `CourseRepository` là một `interface`, Spring Data JPA mới có thể tự sinh proxy cài đặt toàn bộ SQL lúc runtime mà bạn không cần viết 1 dòng JDBC thủ công nào!

## 6. Chướng ngại tiếp theo
Nếu một domain class chỉ có một số trạng thái hữu hạn (như vai trò `LEARNER` / `ADMIN` hoặc loại câu hỏi Check-in), dùng `String` `"learner"` / `"LEARNER"` rất dễ gõ sai chính tả mà trình biên dịch không hề báo lỗi.

## 7. Tiến hóa giải pháp
Dùng **`enum`** của Java để khóa cứng tập giá trị hợp lệ ngay lúc biên dịch — đúng cách dự án đang làm tại:
- `auth/model/UserRole.java` (`LEARNER`, `ADMIN`)
- `course/model/CourseLevel.java` (`BEGINNER`, `INTERMEDIATE`, `ADVANCED`)
- `lesson/model/CheckinQuestionType.java` (`PREDICTION`, `REFLECTION`, `DEBUGGING`)

## 8. Bức tranh toàn cảnh
Hiểu sâu Interface, Composition, Encapsulation và `enum` theo chuẩn **`dev.java`** giúp bạn đọc hiểu ngay toàn bộ kiến trúc Spring Boot phía sau (vì hầu hết Spring beans đều xoay quanh interface!). Bài 0.2 sẽ giúp bạn chọn đúng `List`, `Set`, `Map` và hiểu cơ chế **Generics** qua chính `ApiResponse<T>` của dự án.',
    'Ưu tiên Composition hơn Inheritance (favor composition over inheritance)|Interface tách rời hợp đồng (what) khỏi cách cài đặt (how)|Đóng gói hành vi thay đổi trạng thái ngay trong Entity (như RefreshToken.revoke() và LessonProgress.update())|Tránh biến mọi class thành túi chứa getter/setter trần trụi',
    TRUE
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'oop-interface-va-composition'),
    1,
    'PREDICTION',
    'Trong AuthService.java, ta khai báo `private final PasswordEncoder passwordEncoder;` thay vì `BCryptPasswordEncoder`. Nếu ngày mai ta đổi bean trong SecurityConfig thành `Argon2PasswordEncoder`, có cần sửa code trong AuthService không?',
    'Hãy nghĩ xem AuthService gọi những phương thức nào trên đối tượng encoder.',
    'Không cần sửa dòng nào trong AuthService.java! Vì AuthService chỉ phụ thuộc vào hợp đồng interface `PasswordEncoder` (`encode`, `matches`), Spring sẽ tự tiêm implementation mới từ `SecurityConfig`.'
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'oop-interface-va-composition'),
    2,
    'REFLECTION',
    'Tại sao `LessonProgress.java` viết hàm `update(completed, personalNotes)` thay vì mở công khai hai hàm `setCompleted(...)` và `setCompletedAt(...)`?',
    'Tưởng tượng chuyện gì xảy ra nếu một caller gọi `setCompleted(true)` nhưng quên cập nhật `completedAt`.',
    'Đóng gói (encapsulation) giúp bảo vệ bất biến nghiệp vụ (invariant): khi `completed = true` thì `completedAt` phải được ghi nhận nếu đang null; khi `completed = false` thì `completedAt` phải reset về null.'
);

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
) VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'collections-framework-va-generics',
    2,
    'Collections Framework & Generics: Chọn đúng List, Set, Map và hiểu ApiResponse<T>',
    'Nắm vững độ phức tạp và trường hợp dùng của ArrayList, HashSet, HashMap, LinkedHashMap cùng sức mạnh type-safety của Generics qua code thật của SpringCourseBE.',
    25,
    'Chọn đúng cấu trúc dữ liệu (List/Set/Map/LinkedHashMap) cho từng bài toán backend thực tế và viết được generic class/record an toàn kiểu như ApiResponse<T>.',
    'Dùng List.contains() lồng trong vòng lặp để kiểm tra bài học đã hoàn thành gây chậm O(n²) khi dữ liệu lớn, còn dùng Object thay cho Generics dễ gây ClassCastException lúc chạy.',
    '## 1. Bối cảnh & Mục tiêu
Trong lập trình backend Java, 80% thời gian bạn làm việc với dữ liệu trong bộ nhớ thông qua **Collections Framework** (`List`, `Set`, `Map`) và **Generics** (`<T>`). Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/common/response/ApiResponse.java` và `lesson/service/LessonService.java` để xem cách chúng hoạt động ngoài đời thực.

> **Ví dụ đời thường**:
> - `List` giống như **danh sách xếp hàng mua trà sữa** (có thứ tự 1, 2, 3 và 2 người có thể trùng tên).
> - `Set` giống như **danh sách điểm danh bằng mã số sinh viên** (không trùng, tra cứu có mặt hay chưa cực nhanh `O(1)`).
> - `Map` giống như **tủ gửi đồ đánh số** (đưa đúng `courseId` lấy ngay số bài đã xong).
> *Ranh giới ẩn dụ*: `HashMap` không giữ thứ tự các ngăn tủ; muốn giữ đúng thứ tự như lúc chèn (Mô-đun 0 → 6), bạn phải dùng `LinkedHashMap`.

## 2. Chướng ngại đầu tiên
Giả sử ở `LessonService.getLessonsForCourseEntity(...)`, bạn có danh sách `lessons` và muốn biết bài nào đã hoàn thành. Nếu bạn giữ ID đã xong trong `List<Long> completedIds` rồi gọi `completedIds.contains(lesson.getId())` bên trong vòng lặp, mỗi lần kiểm tra phải quét lại cả list (`O(n × m)`).

Tương tự, nếu không có Generics và viết `public record ApiResponse(boolean success, Object data)`, mỗi nơi dùng phải tự ép kiểu `(CourseResponse) response.data()` — chỉ cần ép nhầm là sập `ClassCastException` ngay khi gọi API!

## 3. Tại sao điều đó xảy ra?
`ArrayList.contains()` duyệt tuần tự từ phần tử đầu tới cuối. Trong khi đó `HashSet` và `HashMap` dùng **`hashCode()`** để nhảy thẳng tới bucket tương ứng với độ phức tạp trung bình **`O(1)`**. Về Generics, Java kiểm tra ràng buộc kiểu `<T>` ngay ở bước `javac` biên dịch (type erasure giữ tương thích ngược với JVM).

## 4. Tìm ra giải pháp
**Thứ nhất — Generics an toàn kiểu trong `ApiResponse.java` của dự án:**
```java
public record ApiResponse<T>(
        boolean success,
        String message,
        T data,
        Instant timestamp
) {
    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(true, "Success", data, Instant.now());
    }

    public static <T> ApiResponse<T> error(String message) {
        return new ApiResponse<>(false, message, null, Instant.now());
    }
}
```

**Thứ hai — Chọn đúng `Set`, `HashMap` và `LinkedHashMap` trong `CourseService.java` và `LessonService.java`:**
```java
Map<Long, Integer> completedByCourse = new HashMap<>();
for (LessonProgress lp : progressRepository.findAllByLearnerKeyWithLesson(learnerKey)) {
    if (lp.isCompleted()) {
        Long courseId = lp.getLesson().getCourse().getId();
        completedByCourse.merge(courseId, 1, Integer::sum);
    }
}
```

```java
Map<Long, Course> coursesById = new LinkedHashMap<>();
Map<Long, Integer> totalByCourse = new LinkedHashMap<>();
Map<Long, Integer> completedByCourse = new LinkedHashMap<>();
```

Nhờ `LinkedHashMap`, danh sách tiến độ 7 mô-đun trong `GET /api/v1/progress/summary` luôn giữ nguyên đúng thứ tự từ **Mô-đun 0 → Mô-đun 6** mà không cần sort lại!

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Cấu trúc dữ liệu | Thứ tự | Trùng lặp | Tốc độ tìm kiếm | Dùng trong `SpringCourseBE` |
| --- | --- | --- | --- | --- |
| `List` (`ArrayList`) | Có | Có | `O(n)` | Danh sách `CourseResponse`, `LessonSummaryResponse` |
| `Set` (`HashSet`) | Không | Không | `O(1)` | `Set<Long> completedIds` trong `LessonService` |
| `HashMap` | Không | Key duy nhất | `O(1)` | `completedByCourse.merge(...)` |
| `LinkedHashMap` | Giữ thứ tự chèn | Key duy nhất | `O(1)` | Tổng hợp tiến độ 7 mô-đun trong `getProgressSummary` |

## 6. Chướng ngại tiếp theo
Một bẫy cực kỳ phổ biến với `HashSet` và `HashMap`: nếu bạn dùng một object tự định nghĩa làm Key trong `HashMap` nhưng **quên override `equals()` và `hashCode()`** đúng cách (hoặc đổi field dùng để băm sau khi đã đưa vào `Map`), bạn sẽ không bao giờ tìm lại được phần tử đó!

## 7. Tiến hóa giải pháp
- Luôn ưu tiên dùng **kiểu bất biến** làm Key của `Map` (`Long`, `String`, `UUID`, `enum`, hoặc Java `record` vì `record` tự sinh `equals`/`hashCode` chuẩn xác).
- Dùng `Map.merge(key, 1, Integer::sum)` gọn sạch như `CourseService.java` thay vì viết `if (map.containsKey(...)) { put(get + 1); } else { put(1); }`.
- Tài liệu tra cứu chuyên sâu: chuyên mục *Collections Framework* và *Generics* trên **`dev.java/learn`**.

## 8. Bức tranh toàn cảnh
Nắm vững `List`, `Set`, `Map`, `LinkedHashMap` và `<T>` giúp bạn viết tầng Service vừa ngắn vừa chạy nhanh ngay từ đầu. Ở Bài 0.3, ta học cách xử lý lỗi và giá trị vắng mặt thật sạch bằng **Exception, `Optional` và `try-with-resources`**.',
    'List giữ thứ tự và cho phép trùng lặp; Set tra cứu contains() O(1); Map ánh xạ key-value O(1)|LinkedHashMap giữ nguyên thứ tự chèn (dùng trong LessonService.getProgressSummary)|Generics phát hiện lỗi sai kiểu ngay khi biên dịch thay vì ClassCastException ở runtime|Dùng List.of(), Set.of(), Map.of() cho tập hợp bất biến gọn sạch',
    TRUE
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'collections-framework-va-generics'),
    1,
    'DEBUGGING',
    'Nếu đổi `LinkedHashMap` trong `LessonService.getProgressSummary()` thành `HashMap`, lỗi gì có thể xảy ra trên giao diện bảng tiến độ 7 mô-đun?',
    'Hãy nghĩ về sự khác nhau giữa thứ tự duyệt phần tử của HashMap và LinkedHashMap.',
    'Danh sách `courses` trả về từ API có thể bị xáo trộn thứ tự (không còn đúng từ Mô-đun 0 đến Mô-đun 6), khiến UI hiển thị nhảy lộn xộn. `LinkedHashMap` giữ đúng thứ tự chèn ban đầu.'
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'collections-framework-va-generics'),
    2,
    'PREDICTION',
    'Lệnh `completedByCourse.merge(courseId, 1, Integer::sum);` trong `CourseService.java` làm gì khi `courseId` CHƯA từng tồn tại trong Map?',
    'Đọc javadoc/ngữ nghĩa của `Map.merge(key, value, remappingFunction)`.',
    'Nó tự động chèn cặp `(courseId, 1)` vào Map mà không gọi `Integer::sum`. Từ lần thứ 2 trở đi mới cộng dồn giá trị cũ với `1`.'
);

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
) VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'exception-optional-va-try-with-resources',
    3,
    'Exception Handling, Optional và quản lý tài nguyên an toàn (try-with-resources)',
    'Hiểu đúng Checked vs Unchecked Exception, dùng Optional sạch sẽ với orElseThrow() và đóng tài nguyên tự động qua try-with-resources.',
    22,
    'Thiết kế hệ thống ngoại lệ domain rõ ràng (ResourceNotFoundException, UnauthorizedException), dùng Optional đúng chuẩn thay cho null check rối rắm và tránh rò rỉ tài nguyên I/O.',
    'Bắt `catch (Exception e) {}` rồi nuốt mất lỗi, trả về `null` khắp nơi hoặc gọi `.get()` trần trên Optional khiến bug âm thầm biến thành NullPointerException hoặc NoSuchElementException khó truy vết.',
    '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/common/exception/ResourceNotFoundException.java` và `auth/service/AuthService.java`. Trong một ứng dụng backend thật, lỗi là chuyện bình thường (email đã tồn tại, bài học không tìm thấy, sai mật khẩu). Điều phân biệt code nghiệp dư với code chuyên nghiệp là **cách bạn mô hình hóa lỗi bằng Exception và `Optional`**.

> **Ví dụ đời thường**: `Optional<User>` giống như **hộp quà có nhãn ghi rõ “có thể rỗng”** — buộc bạn phải mở đúng cách (`orElseThrow`, `ifPresent`) chứ không thọc tay mù quáng (`.get()`). `try-with-resources` giống như **cửa tự động đóng sau khi bước qua**, dù bạn đi ra bình thường hay vấp ngã (`Exception`). *Ranh giới ẩn dụ*: hộp rỗng không thay thế cho ngoại lệ lỗi hệ thống (mất mạng, lỗi SQL vẫn nên ném exception).

## 2. Chướng ngại đầu tiên
Hai thói quen xấu phổ biến của người mới học Java:

```java
Optional<User> opt = userRepository.findByEmailIgnoreCase(email);
User user = opt.get();
```

Hoặc nuốt lỗi khiến chương trình chạy sai âm thầm:

```java
try {
    readCourseFile();
} catch (Exception e) {
}
```

Khi email không tồn tại, `opt.get()` ném `NoSuchElementException` vô nghĩa (GlobalExceptionHandler không biết đó là `401` hay `404` nên trả nhầm `500`!).

## 3. Tại sao điều đó xảy ra?
Java chia exception thành 2 nhánh:
- **Checked Exception** (`IOException`, `SQLException`): trình biên dịch ép phải `try/catch` hoặc `throws`.
- **Unchecked Exception** (`RuntimeException`): không ép bọc `try/catch` ở mọi tầng trung gian, rất hợp để truyền lỗi nghiệp vụ từ Repository/Service lên `@RestControllerAdvice` — và cũng là điều kiện để `@Transactional` của Spring tự động rollback!

## 4. Tìm ra giải pháp
Xem cách `SpringCourseBE` xử lý `Optional` và ngoại lệ cực sạch tại `AuthService.java`:

```java
User user = userRepository.findByEmailIgnoreCase(email)
        .orElseThrow(() -> new UnauthorizedException("Email hoặc mật khẩu không chính xác"));
```

Và tại `LessonService.java`:
```java
Lesson lesson = lessonRepository.findBySlugWithCourse(lessonSlug)
        .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + lessonSlug));
```

Và khi làm việc với tài nguyên có `AutoCloseable` (đọc file, HTTP stream, JDBC Connection), luôn dùng **`try-with-resources`**:

```java
try (InputStream in = Files.newInputStream(path)) {
    return new String(in.readAllBytes(), StandardCharsets.UTF_8);
}
```

Ngay cả khi `readAllBytes()` ném `IOException`, Java vẫn **đảm bảo gọi `in.close()` tự động** trước khi thoát khỏi khối `try`.

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tình huống | Cách viết dễ gây lỗi | Chuẩn Java hiện đại trong `SpringCourseBE` |
| --- | --- | --- |
| Tra cứu có thể không tồn tại | Trả `null` hoặc gọi `opt.get()` | `Optional.orElseThrow(() -> new ResourceNotFoundException(...))` |
| Hành động khi tồn tại | `if (opt.isPresent()) { opt.get().revoke(); }` | `opt.ifPresent(RefreshToken::revoke)` (trong `AuthService.logout`) |
| Đóng file / stream | Quên `close()` trong `finally` | `try (var in = ...) { ... }` tự động đóng |
| Xử lý lỗi API toàn cục | `try/catch` lặp ở từng Controller | Ném exception domain để `GlobalExceptionHandler` xử lý |

## 6. Chướng ngại tiếp theo
Đừng dùng `Optional` làm **kiểu field trong Entity JPA** hoặc **tham số truyền vào hàm** — nó làm code nặng nề và dễ gây lỗi serialize Jackson.

## 7. Tiến hóa giải pháp
Theo đúng hướng dẫn **`dev.java`** và chuyên gia Java:
- Dùng `Optional<T>` **chỉ làm kiểu trả về** của method tìm kiếm (như `CourseRepository.findBySlugAndPublishedTrue`).
- Tránh lạm dụng `Optional.of(value)` nếu chưa chắc `value != null` (nên dùng `Optional.ofNullable`).
- Chuyển Checked Exception kỹ thuật (`NoSuchAlgorithmException` trong `JwtService.hashRefreshToken`) sang Unchecked (`IllegalStateException`) kèm nguyên nhân gốc `ex` để không mất stacktrace!

## 8. Bức tranh toàn cảnh
Biết dùng `Optional`, Unchecked Domain Exceptions và `try-with-resources` là nền tảng trực tiếp giúp bạn hiểu `GlobalExceptionHandler` và `@Transactional` ở các mô-đun Spring Boot phía sau. Bài 0.4 đi vào **Lambda, Method Reference và Stream API**.',
    'Ưu tiên Unchecked Exception (RuntimeException) mang ý nghĩa nghiệp vụ rõ ràng ở tầng Service|Dùng Optional ở giá trị trả về (như Repository) và mở bằng orElseThrow/map/ifPresent thay vì .get()|Tuyệt đối không nuốt exception bằng catch rỗng|Luôn dùng try-with-resources cho mọi tài nguyên triển khai AutoCloseable (Stream, Connection, Scanner)',
    TRUE
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'exception-optional-va-try-with-resources'),
    1,
    'DEBUGGING',
    'Xem dòng `catch (NoSuchAlgorithmException ex) { throw new IllegalStateException("Không tìm thấy thuật toán SHA-256", ex); }` trong `JwtService.java`. Vì sao nên truyền thêm `ex` vào constructor của `IllegalStateException`?',
    'Nếu lỗi xảy ra trên server thật, điều đầu tiên kỹ sư mở log là gì?',
    'Truyền `ex` giữ lại **root cause và stacktrace gốc**, giúp debug chính xác vấn đề xảy ra ở đâu thay vì mất dấu nguyên nhân.'
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'exception-optional-va-try-with-resources'),
    2,
    'REFLECTION',
    'Vì sao trong Spring, hầu hết custom exception nghiệp vụ (`ResourceNotFoundException`, `EmailAlreadyExistsException`, `UnauthorizedException`) đều kế thừa `RuntimeException` thay vì `Exception`?',
    'Hãy nhớ hai lợi ích: chữ ký phương thức các tầng Service và hành vi mặc định của `@Transactional`.',
    'Kế thừa `RuntimeException` (unchecked) giúp không phải khai báo `throws` tràn lan ở mọi method Controller/Service, dễ dùng trong Lambda/Stream, và mặc định kích hoạt rollback khi đi qua proxy `@Transactional`.'
);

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
) VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'lambda-method-reference-va-stream-api',
    4,
    'Lambda Expressions, Method Reference & Stream API chuẩn sạch',
    'Viết code biến đổi dữ liệu cô đọng, dễ đọc bằng Lambda, Method Reference (`::`) và Stream API — soi thẳng vào CourseService, LessonService và LessonDetailResponse.',
    25,
    'Biến các vòng lặp lồng nhau rối rắm thành pipeline Stream API rõ ràng (filter, map, collect, toList), biết dùng Method Reference đúng chỗ và tránh lạm dụng Stream gây khó debug.',
    'Viết vòng lặp `for` tạo biến tạm, kiểm tra `if`, gọi `trim`, lọc rỗng, rồi add vào list mới khiến logic nghiệp vụ bị chìm trong boilerplate.',
    '## 1. Bối cảnh & Mục tiêu
Hãy mở `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/dto/LessonDetailResponse.java` và `course/service/CourseService.java`. Dự án của bạn sử dụng **Lambda, Method Reference (`::`) và Stream API** ở hầu hết mọi tầng chuyển đổi dữ liệu! Bài học này giúp bạn dùng Stream API thành thạo và tránh các bẫy hiệu năng hoặc khó đọc.

> **Ví dụ đời thường**: Stream API giống như **băng chuyền sơ chế trong xưởng** — trái cây (dữ liệu) đi lần lượt qua trạm rửa (`map(String::trim)`), trạm loại quả hỏng (`filter(item -> !item.isEmpty())`), rồi đóng hộp ở cuối dây chuyền (`toList()`). *Ranh giới ẩn dụ*: băng chuyền Stream **chỉ được dùng 1 lần duy nhất**; nếu chưa gắn hộp đóng gói cuối (terminal operation), băng chuyền không hề quay!

## 2. Chướng ngại đầu tiên
Thử viết hàm tách chuỗi `keyTakeaways` bằng dấu `|` theo cách truyền thống Java 7:

```java
public static List<String> splitTakeaways(String raw) {
    if (raw == null || raw.isBlank()) {
        return List.of();
    }
    String[] parts = raw.split("\|");
    List<String> result = new ArrayList<>();
    for (String part : parts) {
        String trimmed = part.trim();
        if (!trimmed.isEmpty()) {
            result.add(trimmed);
        }
    }
    return result;
}
```

Vẫn đúng, nhưng phải tự quản lý list tạm `result`, biến tạm `trimmed` và lặp lại cấu trúc này ở hàng chục nơi biến đổi DTO.

## 3. Tại sao điều đó xảy ra?
Trước Java 8, muốn truyền một hành vi (như “lấy id từ mỗi `Lesson`” hoặc “lọc khóa học khớp từ khóa”), bạn phải viết Anonymous Inner Class dài dòng. **Lambda + Functional Interface** (`Predicate`, `Function`, `Consumer`, `Supplier`) và **Stream API** cho phép mô tả **cái gì cần làm (declarative)** thay vì từng bước lặp **làm như thế nào (imperative)**.

## 4. Tìm ra giải pháp
Xem trực tiếp code thật của `SpringCourseBE`:

File `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/dto/LessonDetailResponse.java`:
```java
public static List<String> splitTakeaways(String raw) {
    if (raw == null || raw.isBlank()) {
        return List.of();
    }
    return Arrays.stream(raw.split("\|"))
            .map(String::trim)
            .filter(item -> !item.isEmpty())
            .toList();
}
```

File `SpringCourseBE/src/main/java/com/springcourse/lms/lesson/service/LessonService.java`:
```java
completedIds = progressRepository.findByLearnerKeyAndLessonIds(learnerKey, lessonIds).stream()
        .filter(LessonProgress::isCompleted)
        .map(lp -> lp.getLesson().getId())
        .collect(Collectors.toSet());
```

File `SpringCourseBE/src/main/java/com/springcourse/lms/course/service/CourseService.java`:
```java
return courses.stream()
        .filter(course -> normalizedKeyword.isEmpty() || matchesKeyword(course, normalizedKeyword))
        .map(course -> CourseResponse.from(course, completedByCourse.getOrDefault(course.getId(), 0)))
        .toList();
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Thành phần | Ví dụ trong `SpringCourseBE` | Vai trò trong pipeline |
| --- | --- | --- |
| Intermediate (lazy) | `.filter(...)`, `.map(...)` | Chỉ mô tả phép biến đổi, chưa chạy ngay |
| Terminal (eager) | `.toList()`, `.collect(Collectors.toSet())`, `.count()` | Kích hoạt toàn bộ pipeline và trả kết quả |
| Method Reference | `LessonProgress::isCompleted`, `LessonCheckinResponse::from` | Viết tắt lambda khi chỉ gọi lại 1 method sẵn có |

## 6. Chướng ngại tiếp theo
Đừng lạm dụng Stream trong 2 tình huống sau:
1. Gọi `parallelStream()` bừa bãi cho dữ liệu nhỏ hoặc có I/O database (chậm hơn và nguy hiểm với transaction gắn theo thread!).
2. Nhồi `repository.save(...)` hay sửa `List` bên ngoài vào trong `.map(...)` (gây side-effect khó đoán và bug race condition).

## 7. Tiến hóa giải pháp
Quy tắc viết Stream sạch:
- Mỗi bước `.filter` / `.map` xuống 1 dòng riêng.
- **Tách biến hoặc viết method phụ** (`matchesKeyword`) thay vì lambda dài 10 dòng.
- Dùng `.toList()` (có từ Java 16+) khi cần list bất biến gọn nhẹ thay cho `.collect(Collectors.toList())`.

## 8. Bức tranh toàn cảnh
Lambda và Stream API còn là cú pháp giúp bạn đọc mượt cấu hình **Lambda DSL của Spring Security** (`http.authorizeHttpRequests(auth -> ...)` ở Mô-đun 4!). Bài 0.5 bước thẳng vào những tính năng giúp code Java 21/25 gọn đẹp vượt bậc: **`record`, Sealed Types, Pattern Matching và Text Blocks**.',
    'Lambda biểu diễn hành vi gọn nhẹ cho Functional Interface (1 abstract method)|Method Reference (UserResponse::from, String::trim) giúp code đọc như tiếng Anh|Stream mang tính lazy: chỉ chạy khi gặp terminal operation (toList, collect, count)|Không gây side-effect (sửa biến ngoài/ghi DB) bên trong lambda của Stream',
    TRUE
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'lambda-method-reference-va-stream-api'),
    1,
    'PREDICTION',
    'Nếu bạn viết `courses.stream().filter(c -> c.isPublished()).map(c -> logAndConvert(c));` nhưng quên gọi `.toList()` ở cuối, hàm `logAndConvert` có chạy không?',
    'Nhớ lại tính chất lazy của intermediate operations trong Stream API.',
    'Không hề chạy! `filter` và `map` chỉ là bước trung gian (lazy). Pipeline chỉ thực sự xử lý từng phần tử khi gặp một terminal operation như `.toList()`, `.collect(...)`, `.forEach(...)` hoặc `.count()`.'
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'lambda-method-reference-va-stream-api'),
    2,
    'REFLECTION',
    'Trong `LessonService.java`, hàm `getLessonsForCourseEntity` dùng `.collect(Collectors.toSet())` thay vì `.toList()` cho `completedIds`. Lợi ích chính là gì?',
    'Ngay sau đó ta gọi `completedIds.contains(lesson.getId())` trong vòng lặp tạo `LessonSummaryResponse`.',
    'Tìm kiếm `contains()` trên `Set` (HashSet) đạt độ phức tạp trung bình `O(1)` thay vì `O(n)` trên `List`, và đảm bảo không trùng ID bài học.'
);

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
) VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'java-21-25-records-sealed-pattern-matching',
    5,
    'Java 21/25 Hiện đại: record, Sealed Types, Pattern Matching & Text Blocks',
    'Chuyển từ tư duy Java 8 cũ kỹ sang Java 21/25 LTS hiện đại theo inside.java & dev.java — áp dụng thẳng trên các DTO record và Integration Tests của SpringCourseBE.',
    25,
    'Làm chủ Java record, Text Blocks, Pattern Matching cho switch/instanceof và Sealed interface để viết code ngắn, bất biến và an toàn kiểu tuyệt đối.',
    'Code Java 8 cũ phải viết 80 dòng chỉ cho 1 DTO bất biến, nối chuỗi JSON bằng dấu + và \n khó đọc, hoặc chuỗi if-else instanceof thủ công dễ bỏ sót trường hợp.',
    '## 1. Bối cảnh & Mục tiêu
File PDF nghiên cứu giáo trình nhấn mạnh: đừng học và dạy Java bằng cú pháp Java 8 cũ kỹ! Trong `SpringCourseBE` (Java 21 LTS), bạn sẽ thấy toàn bộ tầng DTO và JSON test đều viết theo phong cách **Java hiện đại** (`record`, Text Blocks). Bài học này tổng hợp 4 vũ khí mạnh nhất của **Java 21–25 LTS** theo nguồn **`inside.java`**.

> **Ví dụ đời thường**: Java 21 `record` giống như **thẻ căn cước ép cứng** — in ra 1 lần với đủ họ tên, email, quyền, không ai được cầm bút sửa trực tiếp. `sealed interface` giống như **menu cố định đúng 3 loại phương thức thanh toán** — thu ngân (`switch`) không thể quên xử lý một loại nào vì máy tính kiểm tra ngay lúc biên dịch! *Ranh giới ẩn dụ*: `record` là bất biến nông (shallow immutable) — nếu bên trong chứa `ArrayList` thì vẫn nên copy bằng `List.copyOf(...)`.

## 2. Chướng ngại đầu tiên
So sánh một DTO bất biến theo Java cũ: muốn có `id`, `email`, `fullName`, `role`, bạn phải gõ constructor, 4 getter, `equals()`, `hashCode()`, `toString()` — hơn 50 dòng boilerplate chỉ để chở 4 trường dữ liệu! Tương tự, viết body JSON trong test phải nối chuỗi `"{\n  \"email\": \"" + email + "\"\n}"` rất dễ thiếu dấu nháy.

## 3. Tại sao điều đó xảy ra?
Java ra đời từ 1995 hướng tới sự tường minh tối đa. Các bản LTS hiện đại (**Java 17, 21, 25**) giải quyết dứt điểm bằng cách đưa **data-oriented programming** vào ngôn ngữ: `record` (dữ liệu thuần bất biến), `sealed` (giới hạn nhánh kiểu), **Pattern Matching** (khớp kiểu & rã trường gọn gàng) và **Text Blocks**.

## 4. Tìm ra giải pháp
**`record` thật trong `SpringCourseBE/src/main/java/com/springcourse/lms/auth/model/AuthenticatedUser.java`:**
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

**Text Blocks (`"""`) thật trong `AuthControllerIntegrationTest.java`:**
```java
String registerBody = """
        {
          "fullName": "Nguyen Minh Tuan",
          "email": "%s",
          "password": "password123",
          "learningGoal": "Backend Junior"
        }
        """.formatted(email);
```

**`sealed interface` + Pattern Matching `switch` (Java 21/25):**
```java
public sealed interface AuthOutcome permits AuthSuccess, AuthRejected, AuthLocked {
}

public record AuthSuccess(String accessToken) implements AuthOutcome { }
public record AuthRejected(String reason) implements AuthOutcome { }
public record AuthLocked(Instant until) implements AuthOutcome { }

String toMessage(AuthOutcome outcome) {
    return switch (outcome) {
        case AuthSuccess(String token) -> "OK";
        case AuthRejected(String reason) -> "Từ chối: " + reason;
        case AuthLocked(Instant until) -> "Tạm khóa đến: " + until;
    };
}
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tính năng Java 21/25 | Java 8 cũ | Lợi ích thực tế trong `SpringCourseBE` |
| --- | --- | --- |
| `record` | Class + 50 dòng boilerplate | Mọi DTO (`CourseResponse`, `UserResponse`, `JwtProperties`) chỉ ~10 dòng |
| Text Blocks `"""` | Nối chuỗi `+` & `\n` | Payload JSON trong integration test rõ như file `.json` |
| `sealed` + `switch` | `if-else instanceof` dễ sót nhánh | Exhaustiveness check ngay lúc biên dịch |
| `var` (biến cục bộ) | Lặp kiểu dài dòng | Gọn khi kiểu bên phải đã hiển nhiên |

## 6. Chướng ngại tiếp theo
Có dùng `record` cho **JPA `@Entity`** (`Course`, `Lesson`, `User`, `RefreshToken`) được không?

## 7. Tiến hóa giải pháp
**Không nên!** Hibernate JPA cần constructor không tham số, khả năng thay đổi trạng thái (dirty checking như `RefreshToken.revoke()`) và proxy subclassing — điều mâu thuẫn với tính `final` & bất biến của `record`. Vì vậy `SpringCourseBE` giữ quy tắc vàng:
- **`class` thường** cho `@Entity` (`model/`).
- **`record`** cho toàn bộ DTO (`dto/`), `@ConfigurationProperties` (`JwtProperties`) và value object (`AuthenticatedUser`).

## 8. Bức tranh toàn cảnh
Nắm vững Java 21/25 hiện đại giúp code của bạn ngắn gọn, ít bug và đồng bộ hoàn toàn với **Spring Boot 4.2**. Bài cuối cùng của Mô-đun 0 (Bài 0.6) mở nắp máy **JVM, Concurrency & Virtual Threads** để sẵn sàng bước sang Mô-đun 1 Spring Boot!',
    'record tự sinh constructor, accessor, equals, hashCode, toString bất biến (mọi DTO trong SpringCourseBE đều là record)|Text Blocks (""") giữ nguyên định dạng JSON/SQL/Markdown nhiều dòng sạch sẽ|sealed interface + switch Pattern Matching giúp trình biên dịch kiểm tra đủ mọi nhánh|Tham khảo các tính năng mới nhất (JEP) trên inside.java và dev.java',
    TRUE
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'java-21-25-records-sealed-pattern-matching'),
    1,
    'REFLECTION',
    'Vì sao trong `SpringCourseBE`, các class `Course`, `User`, `RefreshToken` (`@Entity`) là `class` thông thường còn `CourseResponse`, `UserResponse`, `JwtProperties` lại là `record`?',
    'Liên hệ giữa cơ chế proxy/dirty-checking của Hibernate với tính bất biến (`final`) của Java `record`.',
    'JPA/Hibernate yêu cầu constructor không tham số và khả năng cập nhật trạng thái (ví dụ `RefreshToken.revoke()` hay `LessonProgress.update()`) cùng subclass proxy; còn `record` là `final` và bất biến nên sinh ra rất hoàn hảo cho DTO và `@ConfigurationProperties`.'
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'java-21-25-records-sealed-pattern-matching'),
    2,
    'PREDICTION',
    'Với `sealed interface AuthOutcome`, nếu sau này bạn thêm `public record AuthMfaRequired() implements AuthOutcome` mà quên cập nhật `switch (outcome)` thì chuyện gì xảy ra?',
    'Đây chính là ưu điểm lớn nhất của Pattern Matching kết hợp Sealed Types.',
    'Trình biên dịch `javac` sẽ **báo lỗi biên dịch ngay lập tức** (switch expression does not cover all possible input values), giúp bạn không bao giờ bỏ sót nhánh mới ở runtime!'
);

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
) VALUES (
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'jvm-concurrency-va-virtual-threads',
    6,
    'JVM, Concurrency & Virtual Threads (Project Loom): Sức mạnh xử lý đồng thời của Backend Java',
    'Hiểu Stack vs Heap, Garbage Collector, race condition trên đa luồng và lý do Virtual Threads trên Java 21/25 giúp Spring Boot xử lý hàng nghìn request I/O nhẹ nhàng.',
    25,
    'Giải thích được sự khác nhau giữa Stack và Heap, nhận diện lỗi đa luồng (race condition), và hiểu cách Virtual Threads (Project Loom) tăng khả năng chịu tải I/O mà không phải viết code reactive phức tạp.',
    'Mỗi Platform Thread truyền thống tốn khoảng ~1 MB RAM stack và bị block khi chờ PostgreSQL hoặc gọi API ngoài — khi có 5.000 người học truy cập đồng thời, server nhanh chóng nghẽn thread pool.',
    '## 1. Bối cảnh & Mục tiêu
Một máy chủ `SpringCourseBE` dùng Tomcat không phục vụ từng người một — nó xử lý **hàng chục đến hàng nghìn request song song**. Để không bị bỡ ngỡ trước lỗi race condition ở Mô-đun 1 (`Singleton Bean`) hay tối ưu hiệu năng ở Mô-đun 6, bài cuối của Mô-đun 0 giúp bạn hiểu **bộ nhớ JVM (Stack/Heap)**, **an toàn đa luồng** và **Virtual Threads (Project Loom)** từ nguồn **`inside.java`**.

> **Ví dụ đời thường**:
> - **Platform Thread** truyền thống giống như **thuê nguyên 1 nhân viên riêng ngồi đợi máy giặt chạy xong** suốt 30 phút (tốn lương/RAM dù không làm gì).
> - **Virtual Thread** (Java 21/25) giống như **1 người phục vụ thông minh**: bấm máy giặt (gửi SQL sang PostgreSQL) xong liền rời đi phục vụ 100 khách khác, máy báo “ting” thì quay lại đúng việc đang dở!
> *Ranh giới ẩn dụ*: Virtual Thread tăng tốc vượt trội cho tác vụ **I/O-bound** (DB, HTTP), nhưng **không tự làm phép tính CPU-bound** (nén video, hash BCrypt) chạy nhanh hơn số lõi CPU vật lý.

## 2. Chướng ngại đầu tiên
Giả sử trong một backend có bộ đếm lượt xem bài học được viết ngây thơ bằng `int` thường:

```java
public class LessonViewCounter {
    private int count = 0;

    public void increment() {
        count = count + 1;
    }
}
```

Khi 1.000 thread cùng gọi `increment()`, kết quả cuối cùng thường **nhỏ hơn 1.000** (ví dụ `947`) vì 2 thread cùng đọc `count = 10`, cùng tính `11`, rồi cùng ghi đè `11` lên Heap!

## 3. Tại sao điều đó xảy ra?
Trong JVM:
- **Stack (riêng từng thread)**: chứa tham số hàm và biến cục bộ — an toàn tự nhiên giữa các thread.
- **Heap (dùng chung mọi thread)**: chứa mọi object instance (như `LessonViewCounter` hay field của một Spring Singleton Bean). Phép `count = count + 1` thực chất là **3 bước** (đọc → cộng → ghi), không phải nguyên tử (atomic).

## 4. Tìm ra giải pháp
**Bước 1 — Chống race condition bằng lớp bất biến hoặc `AtomicInteger` / `ConcurrentHashMap`:**
```java
public class LessonViewCounter {
    private final AtomicInteger count = new AtomicInteger(0);

    public int increment() {
        return count.incrementAndGet();
    }
}
```

**Bước 2 — Xem cách `SpringCourseBE` an toàn đa luồng tự nhiên:**
Mọi class `CourseService`, `LessonService`, `AuthService`, `JwtService` đều **không chứa field mutable** (`signingKey` trong `JwtService` được khởi tạo 1 lần duy nhất và đánh dấu `final`).

**Bước 3 — Tận dụng Virtual Threads trên Java 21/25 + Spring Boot:**
```java
try (var executor = Executors.newVirtualThreadPerTaskExecutor()) {
    for (int i = 0; i < 10_000; i++) {
        executor.submit(() -> {
            Thread.sleep(Duration.ofMillis(200));
            return "ok";
        });
    }
}
```

Và trong `application.yml` của Spring Boot, chỉ cần đúng 1 dòng cấu hình là Tomcat chuyển sang xử lý request bằng Virtual Threads:

```yaml
spring:
  threads:
    virtual:
      enabled: true
```

## 5. Hiểu sâu cơ chế & So sánh Before/After
| Tiêu chí | Platform Thread (cũ) | Virtual Thread (Java 21/25) |
| --- | --- | --- |
| Ánh xạ tới OS Thread | 1–1 (đắt, ~1 MB stack) | N–M (siêu nhẹ, JVM quản lý) |
| Khi chờ PostgreSQL I/O | Block luôn OS thread | Tự unmount, nhả OS thread cho việc khác |
| Phong cách code | Phải học WebFlux/Reactive nếu muốn scale | Giữ nguyên code đồng bộ quen thuộc của Spring MVC |

## 6. Chướng ngại tiếp theo
Nếu bạn giữ 10.000 Virtual Threads cùng chạy đồng thời nhưng **HikariCP connection pool** tới PostgreSQL chỉ có `10` kết nối, 9.990 thread vẫn phải xếp hàng chờ DB!

## 7. Tiến hóa giải pháp
Luôn hiểu nút thắt cổ chai thực tế: Virtual Threads giải phóng **thread Tomcat**, nhưng bạn vẫn cần **index SQL tốt, `JOIN FETCH` chống N+1** (Mô-đun 3), và **Redis cache** (Mô-đun 6) để PostgreSQL không bị quá tải. Ngoài ra trên Java 21, tránh dùng `synchronized` bao quanh tác vụ I/O dài (gây pinning) — ưu tiên `ReentrantLock` hoặc nâng lên **Java 24/25** (đã gỡ pinning cho `synchronized` theo JEP 491!).

## 8. Bức tranh toàn cảnh
Chúc mừng bạn đã hoàn tất **Mô-đun 0: Java Core & Java 21/25 Hiện đại**! Từ đây bạn đã đủ nền tảng vững chắc để bước sang **Mô-đun 1: Nền tảng & Cơ chế lõi Spring Boot 4.2** — và bạn sẽ thấy mọi thứ từ Constructor Injection, `record` DTO, Stream API, `Optional` đến Singleton Thread-Safety đều khớp nối liền mạch như những mảnh ghép hoàn hảo!

*Nguồn tham khảo chính thống: `dev.java`, `inside.java`, Oracle Java SE Support Roadmap.*',
    'Mỗi thread có Stack riêng (biến cục bộ an toàn), còn Heap dùng chung (nguồn gốc race condition)|Biến chia sẻ giữa nhiều thread phải bất biến (final record) hoặc dùng Atomic/Concurrent/Lock|Virtual Threads (Java 21+) rất nhẹ, tự nhả OS thread khi chờ I/O database/mạng|Bật trong Spring Boot cực gọn với `spring.threads.virtual.enabled: true`',
    TRUE
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'jvm-concurrency-va-virtual-threads'),
    1,
    'PREDICTION',
    'Nếu 2 học viên gọi `GET /api/v1/courses` cùng một mili-giây vào `CourseService`, biến cục bộ `Map<Long, Integer> completedByCourse = new HashMap<>();` bên trong hàm có bị ghi đè lẫn nhau giữa 2 thread không?',
    'Hãy nhớ vùng nhớ nào chứa biến cục bộ của phương thức và vùng nhớ nào chứa field của object.',
    'Không bị ghi đè! Vì `completedByCourse` là **biến cục bộ** tạo mới riêng cho mỗi lời gọi hàm (mỗi thread có vùng Stack và tham chiếu HashMap riêng biệt). Chỉ khi bạn đưa nó lên thành field của class `CourseService` mới bị race condition.'
);

INSERT INTO lesson_checkins (
    lesson_id,
    question_order,
    question_type,
    question,
    hint,
    answer
) VALUES (
    (SELECT id FROM lessons WHERE slug = 'jvm-concurrency-va-virtual-threads'),
    2,
    'REFLECTION',
    'Khi bật `spring.threads.virtual.enabled: true` cho `SpringCourseBE`, việc mã hóa mật khẩu bằng `BCryptPasswordEncoder` (tốn nhiều CPU) có tự động nhanh hơn gấp 10 lần không?',
    'Phân biệt tác vụ I/O-bound và tác vụ CPU-bound.',
    'Không! Virtual Threads tối ưu cho **I/O-bound** (chờ mạng, PostgreSQL, HTTP) nhờ không block OS thread. BCrypt là tác vụ **CPU-bound** nên tốc độ tối đa vẫn bị giới hạn bởi số lõi CPU vật lý.'
);
