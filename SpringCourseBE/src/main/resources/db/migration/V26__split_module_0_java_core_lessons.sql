UPDATE courses
SET lessons_count = 11,
    duration_hours = 11
WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai';

UPDATE lessons
SET content_markdown = REPLACE(
        content_markdown,
        'Bài 0.2: Collections Framework & Generics',
        'Bài 0.2: Collections Framework: Chọn đúng List, Set, Map'
    ),
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'oop-interface-va-composition';

UPDATE lessons
SET lesson_order = lesson_order + 100
WHERE course_id = (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai')
  AND lesson_order >= 2;

UPDATE lessons
SET lesson_order = 2,
    title = 'Collections Framework: Chọn đúng List, Set, Map trong thực tế',
    summary = 'Tập trung 100% vào cấu trúc dữ liệu quen thuộc nhất của Java — biết khi nào dùng List, Set hay Map (HashMap, LinkedHashMap) và hiểu vì sao chọn sai lại làm API chậm.',
    estimated_minutes = 20,
    teaching_goal = 'Phân biệt rõ đặc điểm của List, Set và Map, từ đó chọn đúng cấu trúc dữ liệu cho bài toán giữ thứ tự, loại trùng lặp hay tra cứu nhanh O(1).',
    problem_statement = 'Nếu luôn mặc định dùng ArrayList cho mọi thứ, khi kiểm tra trùng lặp hoặc gom số liệu theo khóa bạn sẽ phải lặp lồng nhau rất chậm và code rối rắm.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Collections Framework** là bộ “hộp đựng” có sẵn của Java giúp bạn chứa và thao tác với nhiều phần tử cùng lúc. Ba chiếc hộp bạn sẽ gặp gần như mỗi ngày khi viết Spring Boot là:
- **`List`** (phổ biến nhất: `ArrayList`): giữ đúng thứ tự, cho phép phần tử trùng lặp.
- **`Set`** (phổ biến nhất: `HashSet`): không cho phép trùng lặp, hỏi “có tồn tại không?” cực nhanh.
- **`Map`** (phổ biến nhất: `HashMap`, `LinkedHashMap`): lưu theo cặp `khóa -> giá trị` để tra cứu trực tiếp bằng khóa.

## 2. Rắc rối thực tế khi chưa có nó
Hãy thử hình dung bài toán trong trang tổng quan tiến độ học tập: có danh sách tất cả bài học (`allLessons`) và danh sách các bài học viên đã hoàn thành (`completedLessons`). Nếu bạn chỉ dùng `ArrayList` cho cả hai rồi tự lặp lồng nhau:

```java
for (Lesson lesson : allLessons) {
    boolean done = false;
    for (LessonProgress lp : completedList) {
        if (lp.getLesson().getId().equals(lesson.getId())) {
            done = true;
            break;
        }
    }
}
```

Với 40 bài học thì chưa thấy gì. Nhưng khi hệ thống có 10.000 mục, vòng lặp lồng nhau này chạy tới 100.000.000 phép so sánh! Tương tự, nếu bạn dùng `List` để tự đếm số bài hoàn thành cho từng khóa học, code sẽ đầy những vòng lặp tìm kiếm dài dòng.

## 3. Tại sao rắc rối này lại xảy ra?
`ArrayList` lưu các phần tử nối tiếp nhau như một hàng ghế đánh số `0, 1, 2, ...`. Khi bạn hỏi `list.contains(x)`, Java không biết `x` đang ngồi ghế nào nên phải đi dò từng ghế từ đầu tới cuối (**độ phức tạp O(n)**). Ngược lại, `HashSet` và `HashMap` dùng **bảng băm (hash table)** để tính thẳng ra vị trí ngăn chứa dựa trên `hashCode()`, nên việc tìm kiếm trung bình chỉ mất **O(1)**.

## 4. Ví dụ đời thường để dễ hình dung
- **`List`** giống **danh sách điểm danh lớp học**: thứ tự học sinh quan trọng, và trong lớp có thể có hai bạn trùng tên.
- **`Set`** giống **túi thẻ thành viên không trùng mã**: mỗi mã chỉ xuất hiện đúng một lần, đưa thẻ vào quét là biết ngay đã có mặt chưa.
- **`Map`** giống **tủ gửi đồ đánh số khóa**: đưa đúng số chìa (key) là mở thẳng tới đúng ngăn chứa đồ (value), không cần lục cả trăm ngăn.

> **Giới hạn của phép ẩn dụ:** `HashMap` không giữ thứ tự bạn đã bỏ vào. Nếu vừa cần tra cứu nhanh theo khóa vừa cần giữ đúng thứ tự chèn (như thứ tự Mô-đun 0, 1, 2...), hãy dùng **`LinkedHashMap`**.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`lesson/service/impl/ProgressServiceImpl.java`**:

```java
Map<Long, Course> coursesById = new LinkedHashMap<>();
Map<Long, Integer> totalByCourse = new LinkedHashMap<>();
Map<Long, Integer> completedByCourse = new LinkedHashMap<>();

for (Lesson lesson : allLessons) {
    Course course = lesson.getCourse();
    Long courseId = course.getId();
    coursesById.putIfAbsent(courseId, course);
    totalByCourse.merge(courseId, 1, Integer::sum);
    if (completedIds.contains(lesson.getId())) {
        completedByCourse.merge(courseId, 1, Integer::sum);
    }
}
```

Để ý 3 lựa chọn cực chuẩn:
- `Set<Long> completedIds`: dùng để hỏi `contains(lesson.getId())` ở tốc độ O(1).
- `LinkedHashMap`: vừa tra cứu nhanh theo `courseId`, vừa giữ nguyên thứ tự Mô-đun 0 → 6 khi trả về cho Frontend.
- `merge(courseId, 1, Integer::sum)`: cộng dồn số lượng chỉ trong 1 dòng, khỏi phải viết `if (map.containsKey(...))`.

Và ở **`course/service/impl/CourseServiceImpl.java`**, khi danh sách rỗng hoặc trả về các giá trị cố định, dự án dùng factory bất biến siêu gọn như `List.of()` và `Set.of()`.

## 6. Cách hoạt động từng bước
1. **Xác định nhu cầu chính:** Cần giữ thứ tự & cho phép trùng → `List`. Cần duy nhất & kiểm tra tồn tại nhanh → `Set`. Cần ghép khóa với giá trị → `Map`.
2. **Xác định yêu cầu thứ tự cho `Map`/`Set`:** Không quan tâm thứ tự → `HashMap`/`HashSet`. Giữ thứ tự chèn → `LinkedHashMap`/`LinkedHashSet`.
3. **Chọn phiên bản bất biến nếu không sửa:** `List.of(...)`, `Set.of(...)`, `Map.of(...)` giúp tránh vô tình làm thay đổi dữ liệu.
4. **Dùng các hàm tiện ích hiện đại:** `putIfAbsent`, `getOrDefault`, `merge` giúp code ngắn gọn và ít lỗi hơn.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Gọi `.add()` trên `List.of(...)`:** Sẽ văng `UnsupportedOperationException` vì đây là danh sách bất biến (chỉ đọc).
- **Quên `equals()` và `hashCode()` khi bỏ object tự viết vào `HashSet`/`HashMap`:** Hai object có cùng dữ liệu vẫn bị coi là khác nhau. Trong `SpringCourseBE`, chúng ta luôn dùng `Long` (`courseId`, `lessonId`) làm khóa vì `Long` đã cài sẵn chuẩn xác.
- **Nhầm `HashMap` với `LinkedHashMap`:** Dùng `HashMap` trả dữ liệu lên UI có thể khiến thứ tự các mô-đun bị nhảy lung tung.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Chọn `List` khi cần thứ tự, `Set` khi cần duy nhất và kiểm tra nhanh O(1), `Map` khi cần tra cứu theo khóa, và dùng `LinkedHashMap` khi cần giữ cả thứ tự chèn.**

Nhưng bạn có tự hỏi: trong `List<Course>`, `Set<Long>` hay `Map<Long, Integer>`, cặp dấu ngoặc nhọn `<...>` rốt cuộc là gì và tại sao nó lại bảo vệ code bạn ngay lúc biên dịch? Ta cùng sang **Bài 0.3: Generics trong Java & thiết kế `ApiResponse<T>`** nhé!',
    key_takeaways = 'Dùng List khi cần giữ thứ tự và cho phép trùng lặp|Dùng Set (HashSet) khi cần không trùng lặp và kiểm tra tồn tại O(1)|Dùng Map (HashMap) để tra cứu theo khóa và LinkedHashMap khi cần giữ thứ tự chèn|Tận dụng getOrDefault, putIfAbsent, merge và List.of/Set.of cho code ngắn gọn, an toàn',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'collections-framework-va-generics';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `ProgressServiceImpl.java`, nếu đổi `new LinkedHashMap<>()` thành `new HashMap<>()`, thứ tự danh sách `courses` trả về cho Frontend có còn đảm bảo luôn là Mô-đun 0, 1, 2... 6 không?',
    hint = 'Hãy nhớ điểm khác nhau giữa bảng băm thông thường và bảng băm có danh sách liên kết.',
    answer = 'Không đảm bảo! `HashMap` không cam kết giữ thứ tự chèn nên các khóa học có thể xuất hiện lộn xộn. `LinkedHashMap` giữ nguyên thứ tự các khóa được đưa vào lần đầu tiên.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'collections-framework-va-generics')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Một lập trình viên viết `List<String> tags = List.of("java", "spring"); tags.add("docker");` và gặp lỗi lúc chạy. Vì sao lại lỗi và sửa thế nào?',
    hint = 'Danh sách tạo ra từ `List.of(...)` có cho phép thêm/xóa phần tử không?',
    answer = '`List.of(...)` trả về một danh sách bất biến (immutable), nên gọi `add()` sẽ ném `UnsupportedOperationException`. Nếu thực sự cần thêm/xóa sau đó, hãy bọc nó bằng `new ArrayList<>(List.of("java", "spring"))`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'collections-framework-va-generics')
  AND question_order = 2;

UPDATE lessons
SET lesson_order = 4,
    title = 'Exception Handling & try-with-resources: Kiểm soát lỗi gọn gàng',
    summary = 'Học cách phân biệt Checked/Unchecked Exception, tự tạo ngoại lệ nghiệp vụ rõ nghĩa như ResourceNotFoundException và tự động đóng tài nguyên bằng try-with-resources.',
    estimated_minutes = 20,
    teaching_goal = 'Phân biệt được Checked và Unchecked Exception, thiết kế custom exception theo ngữ cảnh nghiệp vụ và đảm bảo đóng tài nguyên an toàn với try-with-resources.',
    problem_statement = 'Nếu nuốt lỗi bằng catch rỗng hoặc quên đóng file/kết nối database, ứng dụng sẽ âm thầm sai dữ liệu và nhanh chóng cạn kiệt tài nguyên trên server.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Exception Handling** là cơ chế của Java giúp bạn tách rời luồng xử lý bình thường khỏi luồng xử lý sự cố (không tìm thấy dữ liệu, sai mật khẩu, mất mạng...). Còn **`try-with-resources`** là cú pháp tự động đóng các tài nguyên như file, luồng mạng hoặc kết nối database ngay khi khối lệnh kết thúc — kể cả khi có lỗi xảy ra giữa chừng.

## 2. Rắc rối thực tế khi chưa có nó
Hãy xem hai thói quen cực nguy hiểm của người mới:

```java
try {
    FileInputStream stream = new FileInputStream("config.yml");
    readData(stream);
    stream.close();
} catch (Exception ex) {
}
```

Thứ nhất, nếu `readData(stream)` ném lỗi, dòng `stream.close()` sẽ **không bao giờ được chạy** → rò rỉ tài nguyên (resource leak). Thứ hai, khối `catch` rỗng khiến lỗi biến mất hoàn toàn: chương trình chạy sai mà không ai biết vì sao!

## 3. Tại sao rắc rối này lại xảy ra?
Khi một ngoại lệ được ném ra, JVM lập tức nhảy thoát khỏi hàm hiện tại và ngược dần lên các hàm đã gọi nó (stack unwinding). Bất kỳ dòng lệnh dọn dẹp nào viết phía sau chỗ phát sinh lỗi đều bị bỏ qua.

Ngoài ra, Java chia ngoại lệ thành 2 nhóm lớn:
- **Checked Exception** (kế thừa `Exception`, ví dụ `IOException`): compiler bắt bạn phải `try/catch` hoặc khai báo `throws`.
- **Unchecked Exception** (kế thừa `RuntimeException`, ví dụ `IllegalArgumentException`): dùng cho lỗi logic hoặc lỗi nghiệp vụ mà tầng xử lý chung phía trên sẽ bắt gọn.

## 4. Ví dụ đời thường để dễ hình dung
**`try-with-resources`** giống như **phòng họp có cảm biến đèn tự tắt**.

Bạn bước vào bật đèn làm việc (`try`). Dù bạn họp xong bước ra bình thường hay vội chạy ra ngoài vì có báo cháy (văng Exception), hệ thống vẫn chắc chắn tự ngắt điện sau khi bạn rời phòng (`close()`).

> **Giới hạn của phép ẩn dụ:** Java chỉ tự động đóng được những đối tượng cài đặt interface `AutoCloseable` (hoặc `Closeable`).

## 5. Cách dự án SpringCourseBE giải quyết
Dự án sử dụng các **Unchecked Custom Exception** mang đúng ý nghĩa nghiệp vụ:
- `common/exception/ResourceNotFoundException.java` (trả HTTP `404`)
- `auth/exception/UnauthorizedException.java` (trả HTTP `401`)
- `auth/exception/EmailAlreadyExistsException.java` (trả HTTP `409`)

Và gom toàn bộ việc chuyển Exception thành phản hồi JSON về đúng **1 nơi** là **`common/exception/GlobalExceptionHandler.java`**:

```java
@ExceptionHandler(ResourceNotFoundException.class)
public ResponseEntity<ApiResponse<Void>> handleNotFound(ResourceNotFoundException ex) {
    return ResponseEntity.status(HttpStatus.NOT_FOUND)
            .body(ApiResponse.error(ex.getMessage()));
}

@ExceptionHandler(Exception.class)
public ResponseEntity<ApiResponse<Void>> handleUnexpected(Exception ex) {
    log.error("Unhandled exception occurred", ex);
    return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
            .body(ApiResponse.error("Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau."));
}
```

Còn khi làm việc với tài nguyên như file hay JDBC, luôn đặt nó ngay trong ngoặc tròn của `try`:

```java
try (InputStream stream = resource.getInputStream()) {
    return new String(stream.readAllBytes(), StandardCharsets.UTF_8);
}
```

## 6. Cách hoạt động từng bước
1. **Tầng Service phát hiện lỗi nghiệp vụ:** Ném đúng ngoại lệ cụ thể (ví dụ `throw new ResourceNotFoundException(...)`).
2. **Không bắt lỗi bừa bãi ở giữa:** Để ngoại lệ nổi lên `GlobalExceptionHandler`.
3. **Tầng GlobalExceptionHandler chuyển thành HTTP response:** Gán đúng mã trạng thái (`404`, `401`, `409`, `500`) và gói trong `ApiResponse.error(...)`.
4. **Ghi log đầy đủ với lỗi bất ngờ:** Mọi lỗi `500` đều phải gọi `log.error(..., ex)` để giữ lại stack trace phục vụ gỡ lỗi production.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Catch `Exception` rồi trả `null` hoặc im lặng:** Che giấu nguyên nhân gốc, làm lỗi lan sang chỗ khác khó tìm hơn gấp nhiều lần.
- **Lộ stack trace ra API response:** Người dùng cuối không nên thấy tên class nội bộ hay câu SQL trong response JSON; hãy trả thông báo thân thiện và ghi stack trace vào log server.
- **Dùng `try/catch` để điều khiển logic bình thường:** Exception chỉ nên dành cho tình huống bất thường và tốn chi phí dựng stack trace.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Hãy ném custom `RuntimeException` đúng ngữ cảnh nghiệp vụ, gom xử lý lỗi về `@RestControllerAdvice`, luôn log lỗi không mong muốn và luôn dùng `try-with-resources` cho tài nguyên `AutoCloseable`.**

Tuy nhiên, có một trường hợp rất hay gặp **không phải là lỗi**: tìm kiếm một khóa học theo slug có thể *có* hoặc *không có*. Ta có nên trả về `null` rồi rải `if (x != null)` khắp nơi không? Hãy khám phá giải pháp sạch sẽ ở **Bài 0.5: `Optional<T>`: Tư duy xử lý giá trị vắng mặt thay cho `null`** nhé!',
    key_takeaways = 'Phân biệt Checked Exception và Unchecked Exception (RuntimeException)|Luôn dùng try-with-resources với tài nguyên AutoCloseable để tránh rò rỉ|Không bao giờ viết catch rỗng nuốt lỗi; luôn log stack trace với lỗi bất ngờ 500|Gom xử lý lỗi REST API tập trung tại @RestControllerAdvice thay vì try/catch rải rác',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'exception-optional-va-try-with-resources';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Khi dùng `try (BufferedReader reader = ...)`, nếu bên trong khối `try` ném ra `RuntimeException`, hàm `reader.close()` có được Java gọi không?',
    hint = 'Hãy nghĩ tới nguyên lý của `try-with-resources` khi thoát khỏi phạm vi `try`.',
    answer = 'Có! Java luôn tự động gọi `close()` của mọi tài nguyên khai báo trong `try (...)` trước khi ngoại lệ tiếp tục lan ra ngoài.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'exception-optional-va-try-with-resources')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao `GlobalExceptionHandler.handleUnexpected(Exception ex)` trong `SpringCourseBE` lại ghi `log.error(..., ex)` ở server nhưng chỉ trả thông báo chung "Đã xảy ra lỗi hệ thống" về cho người dùng?',
    hint = 'Hãy cân bằng giữa khả năng gỡ lỗi của lập trình viên và bảo mật thông tin hệ thống.',
    answer = 'Để đảm bảo cả hai mục tiêu: lập trình viên có đầy đủ stack trace trên log Render để sửa lỗi nhanh, đồng thời không làm lộ cấu trúc nội bộ, tên bảng SQL hay thư viện ra ngoài cho kẻ xấu.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'exception-optional-va-try-with-resources')
  AND question_order = 2;

UPDATE lessons
SET lesson_order = 6,
    title = 'Lambda Expressions, Functional Interface & Method Reference',
    summary = 'Hiểu bản chất của hàm mũi tên (->), 4 Functional Interface cốt lõi của Java và cú pháp Method Reference (::) xuất hiện khắp nơi trong Spring Security 7.',
    estimated_minutes = 20,
    teaching_goal = 'Viết thành thạo biểu thức Lambda, nhận biết 4 Functional Interface phổ biến và rút gọn code bằng Method Reference (::).',
    problem_statement = 'Trước Java 8, chỉ muốn truyền một đoạn logic ngắn (như lọc danh sách hay cấu hình Spring Security) bạn phải viết cả một lớp nặc danh dài dòng, khó đọc.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**Functional Interface** là một `interface` chỉ có đúng **một hàm trừu tượng duy nhất**. **Lambda Expression** (`thamSo -> bieuThuc`) là cách viết siêu gọn để truyền ngay đoạn logic cho interface đó. Còn **Method Reference** (`TenLop::tenHam`) là dạng rút gọn hơn nữa khi Lambda chỉ gọi thẳng lại một hàm đã có sẵn.

## 2. Rắc rối thực tế khi chưa có nó
Hãy tưởng tượng muốn sắp xếp danh sách bài học theo `lessonOrder` theo kiểu cũ:

```java
lessons.sort(new Comparator<Lesson>() {
    @Override
    public int compare(Lesson a, Lesson b) {
        return Integer.compare(a.getLessonOrder(), b.getLessonOrder());
    }
});
```

Chỉ để diễn đạt một ý đơn giản là *“so sánh `lessonOrder`”*, bạn tốn tới 6 dòng khung sườn rườm rà. Đọc vào rất dễ bị chìm giữa các dấu ngoặc.

## 3. Tại sao rắc rối này lại xảy ra?
Java vốn thiết kế hướng đối tượng: trước Java 8, bạn không thể truyền trực tiếp một hàm như tham số mà buộc phải bọc nó trong một class hoặc anonymous inner class. Lambda không phá vỡ bản chất OOP đó — nó chỉ giúp compiler tự suy luận và rút gọn toàn bộ phần khung lặp đi lặp lại.

## 4. Ví dụ đời thường để dễ hình dung
**Lambda Expression** giống như **dặn dò bằng một câu giấy nhớ** thay vì viết cả một bản hợp đồng dài.

Thay vì thuê riêng một nhân viên mới chỉ để đứng đó chờ làm đúng việc *“ai có vé thì cho vào”*, bạn viết gọn lên giấy nhớ: `người -> người.cóVé()`. Chữ trên giấy nhớ rõ ràng, nhìn là hiểu ngay!

> **Giới hạn của phép ẩn dụ:** Một biểu thức Lambda chỉ truyền được hành vi cho **một hàm duy nhất** (`@FunctionalInterface`). Biến cục bộ bên ngoài mà Lambda sử dụng phải là `final` hoặc không bao giờ bị gán lại giá trị (*effectively final*).

## 5. Cách dự án SpringCourseBE giải quyết
Java tặng sẵn **4 Functional Interface** bạn sẽ gặp hàng ngày:
- **`Predicate<T>`**: nhận `T`, trả `boolean` (kiểm tra điều kiện, dùng trong `filter`).
- **`Function<T, R>`**: nhận `T`, trả `R` (biến đổi dữ liệu, dùng trong `map`).
- **`Consumer<T>`**: nhận `T`, không trả gì (thực hiện hành động, dùng trong `ifPresent`, `forEach`).
- **`Supplier<T>`**: không nhận gì, trả `T` (trì hoãn khởi tạo, dùng trong `orElseGet`).

Trong **`auth/service/impl/AuthServiceImpl.java`**, dự án dùng Method Reference `RefreshToken::revoke` cực gọn:

```java
refreshTokenRepository.findByTokenHashWithUser(hash)
        .ifPresent(RefreshToken::revoke);
```

Và trong **`auth/security/SecurityConfig.java`**, toàn bộ Spring Security 7 đều cấu hình bằng Lambda DSL:

```java
http
    .csrf(AbstractHttpConfigurer::disable)
    .sessionManagement(session ->
        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS));
```

## 6. Cách hoạt động từng bước
1. **Nhận diện vị trí cần `@FunctionalInterface`:** Ví dụ hàm `filter(...)` cần `Predicate`, `map(...)` cần `Function`, `ifPresent(...)` cần `Consumer`.
2. **Viết Lambda ngắn gọn:** `lesson -> lesson.getId()`.
3. **Rút gọn thành Method Reference nếu có thể:** Khi Lambda không làm gì thêm ngoài gọi đúng 1 hàm, đổi thành `Lesson::getId`.
4. **Giữ Lambda ngắn:** Nếu logic dài quá 3–4 dòng, hãy tách thành một method riêng có tên rõ nghĩa rồi gọi bằng Method Reference.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Cố sửa biến cục bộ bên trong Lambda:** Compiler sẽ báo lỗi *“local variables referenced from a lambda expression must be final or effectively final”*.
- **Viết Lambda quá dài nhiều tầng `if/else`:** Làm mất hoàn toàn ưu điểm dễ đọc của Lambda — hãy tách ra private method.
- **Lạm dụng Method Reference khi khó hiểu:** Nếu `this::transform` khiến người đọc phải nhảy file mới hiểu, hãy cân nhắc viết Lambda có tên tham số rõ nghĩa.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Lambda (`->`) và Method Reference (`::`) biến các khối hành vi ngắn gọn thành tham số truyền vào cực sạch, dựa trên 4 trụ cột: `Predicate`, `Function`, `Consumer`, `Supplier`.**

Một khi đã nắm chắc cách truyền hành vi bằng Lambda, chúng ta sẽ lắp chúng lại thành một **dây chuyền xử lý dữ liệu liên hoàn** cực mạnh trong **Bài 0.7: Stream API: Xử lý tập dữ liệu dạng pipeline (`filter`, `map`, `collect`)** nhé!',
    key_takeaways = 'Functional Interface chỉ có đúng 1 hàm trừu tượng duy nhất|Nắm chắc 4 nhóm: Predicate (lọc), Function (biến đổi), Consumer (thực thi), Supplier (cung cấp)|Dùng Method Reference (::) như Lesson::getId, RefreshToken::revoke khi Lambda chỉ gọi lại 1 hàm có sẵn|Spring Security 7 sử dụng Lambda DSL xuyên suốt trong SecurityConfig',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'lambda-method-reference-va-stream-api';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong câu lệnh `lessons.stream().map(lesson -> lesson.getId())`, Lambda `lesson -> lesson.getId()` đang cài đặt Functional Interface nào trong 4 loại (`Predicate`, `Function`, `Consumer`, `Supplier`)?',
    hint = 'Hãy xem nó nhận vào kiểu gì và trả ra kiểu gì.',
    answer = 'Nó cài đặt `Function<Lesson, Long>` vì nhận vào một đối tượng `Lesson` và biến đổi (trả về) một giá trị `Long`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'lambda-method-reference-va-stream-api')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Tại sao đoạn code sau không biên dịch được: `int count = 0; lessons.forEach(l -> count++);`?',
    hint = 'Hãy nhớ quy tắc của biến cục bộ khi được sử dụng bên trong biểu thức Lambda.',
    answer = 'Vì biến cục bộ `count` bị thay đổi giá trị bên trong Lambda, vi phạm quy tắc `final` hoặc `effectively final` của Java. Với nhu cầu đếm, nên dùng `lessons.size()` hoặc `stream().count()`.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'lambda-method-reference-va-stream-api')
  AND question_order = 2;

UPDATE lessons
SET lesson_order = 8,
    title = 'Java record & Text Blocks: Viết DTO bất biến siêu gọn',
    summary = 'Khám phá sức mạnh của Java record (kèm compact constructor) để thay thế hàng chục dòng getter/equals/hashCode trong DTO và Text Blocks (""") cho chuỗi nhiều dòng sạch đẹp.',
    estimated_minutes = 20,
    teaching_goal = 'Sử dụng thành thạo Java record cho DTO/ConfigurationProperties, biết khi nào KHÔNG nên dùng record (như JPA @Entity) và dùng Text Blocks gọn gàng.',
    problem_statement = 'Mỗi lần tạo DTO chứa 5–10 trường bằng class thường, bạn phải viết hàng chục dòng boilerplate (constructor, getter, equals, hashCode, toString) rất dễ sai và rối mắt.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**`record`** là một loại class đặc biệt (chuẩn từ Java 16+, dùng phổ biến trong Java 21/25) sinh ra để **chứa dữ liệu bất biến (immutable data carrier)**. Chỉ với một dòng khai báo, Java tự sinh đầy đủ `final` fields, constructor, accessor (`slug()`, `title()`), `equals()`, `hashCode()` và `toString()`.

Còn **Text Blocks (`"""`)** cho phép bạn viết chuỗi nhiều dòng (như JSON, JPQL, HTML) đúng nguyên dạng trên code mà không cần cộng chuỗi `+\n` hay thoát dấu ngoặc kép `\"`.

## 2. Rắc rối thực tế khi chưa có nó
Để tạo một DTO `AuthResponse` chỉ gồm 3 trường theo kiểu cũ, bạn cần khoảng 45 dòng code chỉ để viết getter, `equals`, `hashCode`, `toString`. Nếu sau này thêm trường thứ 4 mà quên sửa `equals()` thì bug sẽ ẩn rất sâu. Tương tự, chuỗi JSON test theo kiểu cũ trông rất đau mắt:

```java
String json = "{\n  \"email\": \"test@springleaf.dev\",\n  \"password\": \"123456\"\n}";
```

## 3. Tại sao rắc rối này lại xảy ra?
Class thông thường trong Java được thiết kế linh hoạt cho mọi mục đích (có thể kế thừa, thay đổi trạng thái nội bộ liên tục). Vì thế Java không thể tự đoán được trường nào cần so sánh trong `equals()` hay trường nào cần cố định. Với `record`, bạn tuyên bố rõ ràng: *“kiểu này chỉ là một bản ghi dữ liệu bất biến”*, nên compiler hoàn toàn yên tâm tự sinh toàn bộ code phụ trợ.

## 4. Ví dụ đời thường để dễ hình dung
Một **`record`** giống như **hóa đơn đã in ra từ máy tính tiền**.

Sau khi in xong, các con số trên hóa đơn được chốt cố định (`immutable`) — bạn không sửa trực tiếp lên tờ giấy đó. Hai tờ hóa đơn có y hệt mọi dòng số được coi là giống hệt nhau (`equals`).

> **Giới hạn của phép ẩn dụ:** Chính vì bất biến và không có constructor rỗng mặc định, `record` **không dùng được cho JPA `@Entity`** (Hibernate cần class có thể thay đổi trạng thái và không phải `final`).

## 5. Cách dự án SpringCourseBE giải quyết
Hầu hết DTO và cấu hình trong `SpringCourseBE` đều dùng `record`:
- `auth/dto/AuthResponse.java`
- `course/dto/CourseResponse.java`
- `auth/model/AuthenticatedUser.java`

Đặc biệt, xem **compact constructor** trong **`auth/security/JwtProperties.java`** để tự điền giá trị mặc định ngay khi khởi tạo:

```java
@ConfigurationProperties(prefix = "app.jwt")
public record JwtProperties(
        String secret,
        long accessTokenExpirationMs,
        long refreshTokenExpirationMs,
        String refreshCookieName,
        boolean refreshCookieSecure,
        String refreshCookieSameSite
) {
    public JwtProperties {
        if (refreshCookieSameSite == null || refreshCookieSameSite.isBlank()) {
            refreshCookieSameSite = "Lax";
        }
    }
}
```

Và trong các file test (`LessonAndProgressIntegrationTest.java`), JSON được viết cực thoáng bằng **Text Blocks**:

```java
String registerBody = """
        {
          "fullName": "Lesson Test User",
          "email": "%s",
          "password": "password123"
        }
        """.formatted(email);
```

## 6. Cách hoạt động từng bước
1. **Xác định đối tượng chỉ chứa dữ liệu đi qua lại** (API Request/Response DTO, ConfigurationProperties, Event payload, tuple nội bộ như `AdjacentSlugs`).
2. **Khai báo bằng `public record Ten(...) {}`:** Bỏ toàn bộ boilerplate getter/setter.
3. **Kiểm tra dữ liệu hoặc gán mặc định trong compact constructor** (`public Ten { ... }`).
4. **Dùng Text Blocks `"""` cho chuỗi dài từ 2 dòng trở lên** như JSON mẫu trong test hoặc câu query JPQL.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Dùng `record` làm JPA `@Entity`:** Sẽ lỗi khi Hibernate cố tạo proxy hoặc gán giá trị sau khi load từ database. Hãy giữ `@Entity` là class thường và chỉ dùng `record` cho DTO.
- **Đặt `List` có thể sửa được vào trong `record`:** `record` chỉ cố định tham chiếu (*shallow immutability*). Nếu cần bất biến thật, hãy sao chép bằng `List.copyOf(...)` trong compact constructor.
- **Quên xuống dòng sau dấu `"""` mở:** Trong Text Blocks, nội dung chuỗi bắt đầu từ dòng ngay dưới dấu mở `"""`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Hãy dùng `record` cho DTO/cấu hình bất biến (không dùng cho JPA `@Entity`) và dùng Text Blocks `"""` cho mọi chuỗi JSON/SQL nhiều dòng.**

`record` giải quyết cực tốt bài toán *mô hình hóa dữ liệu đơn lẻ*. Nhưng khi một kết quả nghiệp vụ chỉ được phép rơi vào một tập trạng thái hữu hạn (ví dụ Thành công, Hết hạn hoặc Bị khóa), làm sao để compiler tự nhắc nếu ta quên xử lý 1 trường hợp? Hẹn gặp bạn ở **Bài 0.9: Sealed Types & Pattern Matching cho `switch`**!',
    key_takeaways = 'record tự sinh constructor, accessor, equals, hashCode và toString cho dữ liệu bất biến|Dùng compact constructor để validate hoặc gán giá trị mặc định như JwtProperties|Không dùng record cho JPA @Entity vì Hibernate cần class mutable không final|Dùng Text Blocks (""") kết hợp .formatted(...) cho JSON và JPQL nhiều dòng sạch đẹp',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'java-21-25-records-sealed-pattern-matching';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `JwtProperties`, nếu biến môi trường `refreshCookieSameSite` truyền vào là chuỗi rỗng `""`, sau khi khởi tạo xong giá trị `props.refreshCookieSameSite()` sẽ là gì?',
    hint = 'Hãy nhìn vào khối compact constructor `public JwtProperties { ... }`.',
    answer = 'Giá trị sẽ là `"Lax"` vì compact constructor kiểm tra `refreshCookieSameSite == null || refreshCookieSameSite.isBlank()` và gán lại mặc định trước khi lưu vào trường final.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'java-21-25-records-sealed-pattern-matching')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'REFLECTION',
    question = 'Vì sao trong `SpringCourseBE`, các DTO như `CourseResponse` và `AuthResponse` dùng `record`, nhưng `Course` và `Lesson` lại dùng `class` thường?',
    hint = 'Hãy nghĩ tới cách Hibernate/JPA quản lý vòng đời và cập nhật trạng thái của `@Entity`.',
    answer = 'Vì DTO chỉ dùng để truyền dữ liệu một chiều (bất biến), rất hợp với `record`. Ngược lại, JPA `@Entity` cần constructor rỗng, khả năng thay đổi trường (dirty checking) và class không `final` để Hibernate tạo proxy.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'java-21-25-records-sealed-pattern-matching')
  AND question_order = 2;

UPDATE lessons
SET lesson_order = 10,
    title = 'JVM cơ bản: Stack, Heap & Garbage Collection hoạt động ra sao?',
    summary = 'Hiểu cách mã Java biên dịch thành bytecode chạy trên JVM, sự khác nhau giữa vùng nhớ Stack và Heap, cơ chế dọn rác GC và ý nghĩa cờ -XX:MaxRAMPercentage trong Dockerfile.',
    estimated_minutes = 20,
    teaching_goal = 'Phân biệt được vùng nhớ Stack và Heap, hiểu vai trò của Garbage Collection và lý do cần giới hạn bộ nhớ JVM khi đóng gói Docker trên server nhỏ.',
    problem_statement = 'Nếu không hiểu Stack, Heap và GC, bạn sẽ lúng túng khi gặp OutOfMemoryError trên container 512MB RAM hoặc StackOverflowError khi gọi đệ quy vô tận.',
    content_markdown = '## 1. Nó là gì & Câu chuyện mở đầu
**JVM (Java Virtual Machine)** là “máy ảo” đứng giữa mã Java của bạn và hệ điều hành. Khi bạn biên dịch code, file `.java` biến thành **bytecode** (`.class`). Lúc chạy, JVM dịch bytecode đó sang mã máy phù hợp (Linux, Windows, Mac) nhờ trình biên dịch **JIT (Just-In-Time)** và tự động dọn bộ nhớ thông qua **Garbage Collection (GC)**.

## 2. Rắc rối thực tế khi chưa có nó
Hãy xem `SpringCourseBE/Dockerfile` đang chạy trên gói **Render Free 512MB RAM**. Nếu bạn chỉ chạy trần:

```bash
java -jar app.jar
```

Trong nhiều môi trường container cũ hoặc cấu hình RAM nhỏ, nếu JVM không được đặt trần bộ nhớ hợp lý (kèm thêm overhead của Metaspace, thread stack, bộ đệm mạng), container có thể bị hệ điều hành **kill đột ngột (OOMKilled)** ngay lúc tải cao!

Ngược lại, nếu một hàm gọi lại chính nó không có điều kiện dừng, bộ nhớ cho lời gọi hàm sẽ phình đầy ngay và ném **`StackOverflowError`**.

## 3. Tại sao rắc rối này lại xảy ra?
JVM chia bộ nhớ chạy thành 2 khu vực chính bạn cần nhớ rõ:
- **Stack (mỗi thread có 1 Stack riêng):** Lưu các khung gọi hàm (*stack frame*), biến cục bộ kiểu nguyên thủy (`int`, `boolean`) và **địa chỉ tham chiếu** trỏ sang Heap. Rất nhanh, tự giải phóng ngay khi hàm trả về.
- **Heap (dùng chung cho toàn ứng dụng):** Lưu tất cả **object thật** tạo ra bằng `new` (như `User`, `Course`, `List`, `String`). Được **Garbage Collector** quét định kỳ để thu hồi những object không còn ai trỏ tới.

## 4. Ví dụ đời thường để dễ hình dung
- **Stack** giống **xấp giấy nháp trên bàn làm việc của từng nhân viên**: cứ nhận việc mới thì đặt tờ mới lên trên, làm xong thì vứt ngay tờ trên cùng.
- **Heap** giống **nhà kho chung của công ty**: nơi cất các thùng hàng thật (`object`). Trên giấy nháp chỉ ghi mã số kệ hàng (tham chiếu).
- **Garbage Collector** giống **đội dọn kho tự động**: đi kiểm tra thùng nào không còn tờ giấy nháp nào ghi mã số nữa thì dọn đi để lấy chỗ trống.

> **Giới hạn của phép ẩn dụ:** Khi GC thu gom mạnh ở vùng lớn, đôi lúc có thể xảy ra những khoảng dừng cực ngắn (*stop-the-world pause*). Do đó giữ object đúng vòng đời (không nhét vô hạn dữ liệu vào `static List`) vẫn rất quan trọng.

## 5. Cách dự án SpringCourseBE giải quyết
Mở file **`SpringCourseBE/Dockerfile`** đang chạy thật trên Render:

```dockerfile
ENTRYPOINT ["sh", "-c", "java -XX:MaxRAMPercentage=75.0 -Djava.security.egd=file:/dev/./urandom -jar app.jar"]
```

Cờ **`-XX:MaxRAMPercentage=75.0`** dặn JVM: *“chỉ được dùng tối đa 75% dung lượng RAM của container cho Heap”*. Với gói 512MB RAM trên Render, Heap tối đa vào khoảng ~384MB, chừa lại ~128MB cho hệ điều hành, Metaspace, stack của các thread và bộ nhớ ngoài Heap — giúp backend chạy ổn định mà không bị OOMKilled.

## 6. Cách hoạt động từng bước
1. **Biên dịch (`mvn package`):** `javac` biến file `.java` thành file `.class` (bytecode) đóng gói trong `app.jar`.
2. **Khởi động JVM:** JVM đọc `app.jar`, nhận biết giới hạn RAM của container Docker và cấp vùng nhớ theo `MaxRAMPercentage=75.0`.
3. **Chạy thực tế:** Biến cục bộ nằm trên Stack của từng thread; các bean Spring và dữ liệu truy vấn nằm trên Heap.
4. **Dọn rác tự động:** Khi request kết thúc, biến cục bộ trên Stack biến mất, các object DTO tạm thời không còn tham chiếu sẽ được GC thu hồi nhanh ở vùng nhớ trẻ (*Young Generation*).

## 7. Cạm bẫy hay gặp & Cách tránh
- **Giữ dữ liệu người dùng vào `static Map`/`static List` vô hạn:** GC thấy vẫn còn biến `static` trỏ tới nên **không bao giờ thu hồi được** → gây memory leak và `OutOfMemoryError`.
- **Quên phân biệt `StackOverflowError` và `OutOfMemoryError`:** `StackOverflowError` thường do đệ quy vô tận; `OutOfMemoryError` do Heap quá đầy hoặc tạo quá nhiều object/thread cùng lúc.
- **Đặt `-XX:MaxRAMPercentage=100`:** Không chừa RAM cho Metaspace và thread stack nên container vẫn dễ bị kill.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Mỗi thread giữ biến cục bộ và tham chiếu trên Stack; object thật nằm chung trên Heap và do GC dọn dẹp; luôn giới hạn RAM hợp lý (như `75%`) khi chạy Java trong Docker.**

Mỗi request HTTP cần 1 thread, và mỗi thread truyền thống lại chiếm sẵn bộ nhớ Stack riêng trên hệ điều hành. Vậy chuyện gì xảy ra nếu có 10.000 người dùng gọi API cùng lúc? Ta cùng khám phá giải pháp đột phá của Java 21+ ở **Bài 0.11: Concurrency & Virtual Threads (Project Loom)** nhé!',
    key_takeaways = 'JVM chạy bytecode qua JIT và tự dọn vùng nhớ Heap bằng Garbage Collection|Stack riêng theo từng thread (lưu stack frame & tham chiếu); Heap dùng chung (lưu object thật)|Tránh memory leak do lưu dữ liệu vô hạn trong biến static vì GC không thể thu hồi|Luôn cấu hình -XX:MaxRAMPercentage=75.0 trong Docker để chừa RAM cho Metaspace và OS',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'jvm-concurrency-va-virtual-threads';

UPDATE lesson_checkins
SET question_type = 'PREDICTION',
    question = 'Trong `SpringCourseBE/Dockerfile` có cấu hình `-XX:MaxRAMPercentage=75.0`. Nếu chạy trên container 512MB RAM, vì sao ta không đặt `100.0` cho nhiều bộ nhớ nhất?',
    hint = 'Ngoài Heap ra, JVM và hệ điều hành còn cần bộ nhớ cho những gì?',
    answer = 'Vì JVM không chỉ dùng mỗi Heap mà còn cần RAM cho Metaspace, thread stacks, bộ đệm I/O và tiến trình của hệ điều hành. Đặt 75% giúp chừa ~128MB dự phòng, tránh bị Docker/Linux kill vì hết RAM (OOMKilled).'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jvm-concurrency-va-virtual-threads')
  AND question_order = 1;

UPDATE lesson_checkins
SET question_type = 'DEBUGGING',
    question = 'Một developer tạo biến `private static final List<byte[]> CACHE = new ArrayList<>();` và mỗi request lại `.add(new byte[1024 * 1024])` vào đó. Sau vài trăm request server bị `OutOfMemoryError: Java heap space`. Vì sao GC không dọn rác giúp?',
    hint = 'Garbage Collector dựa vào điều gì để biết một object đã là “rác”?',
    answer = 'GC chỉ thu hồi các object không còn bất kỳ tham chiếu sống nào trỏ tới. Vì `CACHE` là `static final`, mọi mảng byte bên trong vẫn luôn có thể truy cập được nên GC không bao giờ được phép xóa chúng.'
WHERE lesson_id = (SELECT id FROM lessons WHERE slug = 'jvm-concurrency-va-virtual-threads')
  AND question_order = 2;

INSERT INTO lessons (course_id, slug, lesson_order, title, summary, estimated_minutes, teaching_goal, problem_statement, content_markdown, key_takeaways)
VALUES
(
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'generics-trong-java-va-api-response',
    3,
    'Generics trong Java: Type Safety, Wildcards và thiết kế ApiResponse<T>',
    'Tách riêng bài Generics để bạn hiểu sâu tham số kiểu <T>, vì sao nó bắt lỗi ngay lúc biên dịch, khái niệm PECS với Wildcards và cách SpringCourseBE thiết kế ApiResponse<T>.',
    25,
    'Giải thích được lợi ích của Generics so với Object, tự viết lớp/hàm generic như ApiResponse<T> và đọc hiểu ký hiệu wildcard ? extends / ? super.',
    'Nếu viết khung bọc API bằng kiểu Object, bạn phải ép kiểu thủ công ở mọi nơi và chỉ phát hiện lỗi sai kiểu dữ liệu khi hệ thống đã chạy thật.',
    '## 1. Nó là gì & Câu chuyện mở đầu
**Generics** cho phép bạn truyền **kiểu dữ liệu làm tham số** cho một lớp, interface hoặc phương thức (ví dụ `ApiResponse<T>`, `List<Course>`, `JpaRepository<Course, Long>`). Nhờ đó, bạn viết **một khung code dùng chung** cho mọi kiểu dữ liệu mà vẫn giữ trọn sự an toàn kiểu (**type safety**) ngay lúc biên dịch.

## 2. Rắc rối thực tế khi chưa có nó
Hãy giả sử `ApiResponse` của dự án không dùng Generics mà dùng kiểu `Object`:

```java
public class RawApiResponse {
    private final Object data;

    public Object getData() {
        return data;
    }
}
```

Khi lấy dữ liệu ra, bạn buộc phải tự ép kiểu:

```java
CourseResponse course = (CourseResponse) response.getData();
```

Nếu ai đó lỡ đặt `String` hoặc `UserResponse` vào `data`, **compiler vẫn im lặng cho qua**. Đến lúc người dùng mở trang khóa học trên production, ứng dụng mới nổ **`ClassCastException`**!

## 3. Tại sao rắc rối này lại xảy ra?
`Object` quá chung chung — compiler không biết bên trong thực sự chứa kiểu gì nên đành phó mặc việc kiểm tra cho thời điểm chạy (runtime). Ngược lại, Generics dùng cơ chế **type erasure**: compiler kiểm tra chặt chẽ toàn bộ kiểu `<T>` ngay lúc bạn viết/biên dịch code, đảm bảo không có ép kiểu sai lọt qua production.

## 4. Ví dụ đời thường để dễ hình dung
**Generics** giống như **chiếc hộp giao hàng có dán nhãn loại hàng bên ngoài**.

Thay vì sản xuất riêng hộp giấy chỉ cho sách, hộp khác chỉ cho cốc thủy tinh, bạn dùng cùng một mẫu hộp carton nhưng dán rõ nhãn `Hộp<Sách>` hoặc `Hộp<Ly>`. Nhân viên kho nhìn nhãn là biết ngay được bỏ gì vào và lấy ra gì — không bao giờ nhầm!

> **Giới hạn của phép ẩn dụ:** Sau khi biên dịch xong, Java thực hiện **type erasure** (gỡ bỏ thông tin kiểu `<T>` khỏi bytecode), nên lúc runtime bạn không thể viết `new T()` hoặc `if (obj instanceof List<String>)`.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`common/response/ApiResponse.java`** trong dự án:

```java
public record ApiResponse<T>(
        boolean success,
        String message,
        T data,
        Instant timestamp
) {
    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(true, "Thành công", data, Instant.now());
    }

    public static <T> ApiResponse<T> ok(String message, T data) {
        return new ApiResponse<>(true, message, data, Instant.now());
    }

    public static ApiResponse<Void> error(String message) {
        return new ApiResponse<>(false, message, null, Instant.now());
    }
}
```

Nhìn xem chỉ 1 record `ApiResponse<T>` nhưng phục vụ được mọi controller trong toàn dự án:
- `ApiResponse<List<CourseResponse>>` ở `CourseController`
- `ApiResponse<LessonDetailResponse>` ở `LessonController`
- `ApiResponse<AuthResponse>` ở `AuthController`
- `ApiResponse<Void>` ở `GlobalExceptionHandler` khi trả lỗi không kèm `data`.

Ngoài ra, Spring Data JPA cũng tận dụng Generics tối đa: `CourseRepository extends JpaRepository<Course, Long>` nói rõ repo này quản lý entity `Course` có khóa chính `Long`.

## 6. Cách hoạt động từng bước
1. **Đặt tham số kiểu ở tên lớp/record:** `public record ApiResponse<T>(..., T data, ...)`.
2. **Dùng lại `<T>` cho hàm static nếu cần:** Viết `public static <T> ApiResponse<T> ok(T data)`.
3. **Giới hạn kiểu khi cần (Bounded Type):** Ví dụ `<T extends Number>` nếu hàm chỉ nhận kiểu số.
4. **Dùng Wildcard theo quy tắc PECS** (*Producer Extends, Consumer Super*):
   - Chỉ **đọc** dữ liệu ra từ tham số: `List<? extends Number>`
   - Chỉ **ghi** dữ liệu vào tham số: `List<? super Integer>`

## 7. Cạm bẫy hay gặp & Cách tránh
- **Dùng Raw Type (`List list = new ArrayList()`)**: Làm mất hoàn toàn lớp bảo vệ của compiler. Luôn ghi rõ kiểu như `List<Course>`.
- **Tưởng `List<Integer>` là lớp con của `List<Number>`:** Trong Java, Generics là **bất biến (invariant)** — bạn không thể gán `List<Integer>` cho `List<Number>`, mà phải dùng `List<? extends Number>`.
- **Cố dùng kiểu nguyên thủy (`List<int>`):** Generics chỉ làm việc với kiểu tham chiếu (wrapper class như `List<Integer>`, `Set<Long>`).

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Generics (`<T>`) giúp tái sử dụng một khung cấu trúc duy nhất (như `ApiResponse<T>`, `JpaRepository<Course, Long>`) mà vẫn phát hiện lỗi sai kiểu ngay lúc biên dịch.**

Bạn đã biết cách giữ code an toàn với kiểu dữ liệu và bộ sưu tập rồi. Ở bài tiếp theo, ta sẽ xử lý các tình huống lỗi và rò rỉ tài nguyên trong **Bài 0.4: Exception Handling & `try-with-resources`: Kiểm soát lỗi gọn gàng** nhé!',
    'Generics (<T>) cho phép viết một lớp/hàm dùng chung mà vẫn đảm bảo an toàn kiểu lúc biên dịch|ApiResponse<T> và JpaRepository<Course, Long> là hai ứng dụng thực tế tiêu biểu trong SpringCourseBE|Generics không chấp nhận kiểu nguyên thủy (dùng List<Integer> thay vì List<int>)|Nhớ type erasure lúc runtime và quy tắc PECS (? extends khi đọc, ? super khi ghi)'
),
(
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'optional-trong-java-va-phong-tranh-npe',
    5,
    'Optional<T>: Tư duy xử lý giá trị vắng mặt thay cho null',
    'Tách riêng bài Optional<T> để nắm trọn cách dùng an toàn: map, flatMap, orElseThrow và phân biệt bẫy hiệu năng kinh điển giữa orElse() với orElseGet().',
    20,
    'Biết cách dùng Optional<T> rõ nghĩa khi giá trị trả về có thể vắng mặt, tránh NullPointerException và tránh hai lỗi phổ biến là .get() trần và nhầm orElse với orElseGet.',
    'Trả về null từ tầng Repository khiến người gọi rất dễ quên kiểm tra và dính NullPointerException ngay giữa giờ cao điểm.',
    '## 1. Nó là gì & Câu chuyện mở đầu
**`Optional<T>`** (từ Java 8) là một chiếc hộp bọc giá trị có thể **có đúng 1 phần tử** hoặc **rỗng**. Mục đích lớn nhất của nó không phải thay thế toàn bộ `null` trong code, mà là **báo hiệu rõ ràng ở kiểu trả về**: *“Hàm này có thể không tìm thấy kết quả, bạn bắt buộc phải xử lý cả hai trường hợp!”*

## 2. Rắc rối thực tế khi chưa có nó
Hãy xem đoạn code tìm khóa học và lấy tên mô-đun theo cách truyền thống:

```java
Course course = courseRepository.findBySlug("khong-ton-tai");
String title = course.getTitle();
```

Dòng `findBySlug` trả về `null`. Nếu lập trình viên quên viết `if (course != null)`, ngay dòng kế tiếp ứng dụng sẽ ném **`NullPointerException`**! Tệ hơn nữa, nhìn vào chữ ký hàm `Course findBySlug(String slug)`, không ai biết được nó có thể trả về `null` hay không nếu không mở mã nguồn ra đọc.

## 3. Tại sao rắc rối này lại xảy ra?
Trong Java, mọi biến tham chiếu đều có thể lén mang giá trị `null`. `null` là một giá trị “tàng hình”: nó không có kiểu riêng, không bắt compiler nhắc bạn kiểm tra, và chỉ lộ diện khi bạn gọi hàm trên nó lúc runtime.

## 4. Ví dụ đời thường để dễ hình dung
**`Optional<Course>`** giống như **phiếu biên nhận tủ đồ thông minh**.

Trên phiếu ghi rõ: *“Ngăn này có thể có đồ hoặc đang trống”*. Trước khi lấy đồ ra dùng, quầy lễ tân bắt buộc bạn chọn cách xử lý: nếu có thì đưa đây (`map`), không có thì dùng đồ dự phòng (`orElseGet`), hoặc báo lỗi ngay (`orElseThrow`).

> **Giới hạn của phép ẩn dụ:** `Optional` sinh ra để làm **kiểu trả về của hàm** (như Repository). Đừng dùng `Optional` làm trường của class/Entity hay tham số truyền vào hàm vì làm code nặng nề và khó serialize JSON.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`course/service/impl/CourseServiceImpl.java`**:

```java
Course course = courseRepository.findBySlugAndPublishedTrue(slug)
        .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học: " + slug));
```

Chỉ 2 dòng cực rõ nghĩa: nếu có khóa học thì lấy ra, nếu rỗng thì ném `ResourceNotFoundException` để `GlobalExceptionHandler` trả đúng HTTP `404`.

Và xem cách **`lesson/service/impl/ProgressServiceImpl.java`** xử lý gợi ý bài học kế tiếp mà không cần `if (x != null)` lồng nhau:

```java
return allLessons.stream()
        .filter(lesson -> !completedIds.contains(lesson.getId()))
        .findFirst()
        .map(lesson -> new RecommendedLesson(
                lesson.getCourse().getSlug(),
                lesson.getSlug(),
                lesson.getTitle()
        ))
        .orElseGet(RecommendedLesson::empty);
```

## 6. Cách hoạt động từng bước
1. **Repository trả về `Optional<T>`:** Ví dụ `findBySlugAndPublishedTrue(slug)` hoặc `findByLessonIdAndLearnerKey(...)`.
2. **Biến đổi giá trị bên trong nếu có:** Dùng `.map(...)` (hoặc `.flatMap(...)` nếu hàm bên trong cũng trả `Optional`).
3. **Chọn lối thoát an toàn:**
   - Thiếu là lỗi → `.orElseThrow(...)`
   - Thiếu thì dùng hằng số có sẵn → `.orElse(DEFAULT_VALUE)`
   - Thiếu thì **tính toán/gọi hàm tạo mới** → `.orElseGet(() -> createDefault())`
   - Chỉ chạy hành động khi có → `.ifPresent(RefreshToken::revoke)`

## 7. Cạm bẫy hay gặp & Cách tránh
- **Gọi `.get()` trực tiếp không kiểm tra:** Khi hộp rỗng sẽ nổ `NoSuchElementException` — chẳng khác gì `NullPointerException` cũ!
- **Nhầm `orElse(...)` với `orElseGet(...)`:** Trong `opt.orElse(createUser())`, hàm `createUser()` **vẫn luôn bị chạy** dù `opt` đang có dữ liệu! Nếu bên trong tốn chi phí (query DB, tạo object mới), bắt buộc phải dùng **`orElseGet(() -> createUser())`**.
- **Dùng `if (opt.isPresent()) { return opt.get(); }`:** Viết vậy vẫn giữ tư duy `if (x != null)` cũ — hãy thay bằng `.map(...)` và `.orElseThrow(...)` / `.orElseGet(...)`.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **`Optional<T>` biến khả năng vắng mặt dữ liệu thành hợp đồng rõ ràng trên kiểu trả về; luôn dùng `orElseThrow`, `orElseGet` và `map` thay vì `.get()` trần.**

Để dùng mượt các hàm như `.map(...)`, `.filter(...)`, `.orElseGet(...)`, bạn đang truyền những **hàm ngắn** làm tham số đấy! Cơ chế phía sau chính là chủ đề của **Bài 0.6: Lambda Expressions, Functional Interface & Method Reference**!',
    'Optional<T> báo hiệu rõ ràng ở kiểu trả về rằng dữ liệu có thể vắng mặt|Không gọi .get() trần — luôn dùng orElseThrow, orElseGet, map hoặc ifPresent|Dùng orElseGet(() -> ...) thay vì orElse(...) khi tạo giá trị dự phòng tốn chi phí|Chỉ dùng Optional cho kiểu trả về; tránh dùng làm trường JPA @Entity hoặc tham số hàm'
),
(
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'stream-api-xu-ly-du-lieu-pipeline',
    7,
    'Stream API: Xử lý tập dữ liệu dạng pipeline (filter, map, collect)',
    'Tách riêng bài Stream API để bạn hiểu rõ luồng dữ liệu 3 chặng (Source → Intermediate → Terminal), cơ chế chạy lười (Lazy Evaluation) và cách thay thế vòng lặp rối rắm.',
    25,
    'Viết được pipeline Stream API sạch sẽ với filter, map, collect/toList và giải thích được vì sao quên terminal operation thì Stream sẽ không chạy.',
    'Khi cần vừa lọc, vừa biến đổi, vừa gom nhóm dữ liệu từ database, viết nhiều vòng for kèm biến tạm khiến logic nghiệp vụ bị chìm giữa các chi tiết kỹ thuật.',
    '## 1. Nó là gì & Câu chuyện mở đầu
**Stream API** biến cách bạn xử lý danh sách từ *“làm thủ công từng bước với biến tạm”* sang *“lắp một dây chuyền xử lý rõ ràng”*. Một Stream luôn đi qua đúng 3 chặng:
1. **Source (Nguồn):** Ví dụ `courses.stream()`
2. **Intermediate Operations (Bước trung gian):** `filter(...)`, `map(...)`, `sorted(...)` — nối tiếp nhau được.
3. **Terminal Operation (Bước kết thúc):** `toList()`, `collect(...)`, `findFirst()`, `count()` — chốt ra kết quả cuối.

## 2. Rắc rối thực tế khi chưa có nó
Hãy xem cách lọc danh sách khóa học theo từ khóa và chuyển sang `CourseResponse` bằng vòng lặp truyền thống:

```java
List<CourseResponse> result = new ArrayList<>();
for (Course course : courses) {
    if (normalizedKeyword.isEmpty() || matchesKeyword(course, normalizedKeyword)) {
        int done = completedByCourse.getOrDefault(course.getId(), 0);
        result.add(CourseResponse.from(course, done));
    }
}
return result;
```

Dù không quá dài, nhưng mỗi lần cần thêm bước mới (sắp xếp, giới hạn 5 kết quả, bỏ trùng), code lại lồng thêm `if`, danh sách tạm và dễ sai sót.

## 3. Tại sao rắc rối này lại xảy ra?
Vòng lặp `for` truyền thống theo phong cách **imperative** (bảo máy từng bước *làm như thế nào* — tạo list, lặp, kiểm tra, add). Khi dữ liệu đi qua nhiều bước xử lý, người đọc phải tự chạy mô phỏng trong đầu để đoán mục đích cuối cùng. Ngược lại, Stream theo phong cách **declarative** (nói rõ *muốn kết quả gì* — lọc, đổi kiểu, gom lại).

## 4. Ví dụ đời thường để dễ hình dung
**Stream API** giống như **băng chuyền đóng hộp trong nhà máy**.

Táo từ rổ đi vào băng chuyền (**Source**). Qua trạm 1 loại quả dập (`filter`), qua trạm 2 rửa sạch & dán nhãn (`map`), cuối cùng đóng vào thùng giao đi (`toList`). Đặc biệt, **băng chuyền chỉ thực sự chạy khi có người bật công tắc ở trạm cuối** (*Lazy Evaluation*)!

> **Giới hạn của phép ẩn dụ:** Mỗi Stream chỉ được sử dụng **đúng một lần**. Sau khi đã chạy bước kết thúc (như `toList()`), gọi lại thao tác trên chính Stream đó sẽ ném `IllegalStateException`.

## 5. Cách dự án SpringCourseBE giải quyết
Mở **`course/service/impl/CourseServiceImpl.java`**:

```java
return courses.stream()
        .filter(course -> normalizedKeyword.isEmpty() || matchesKeyword(course, normalizedKeyword))
        .map(course -> CourseResponse.from(course, completedByCourse.getOrDefault(course.getId(), 0)))
        .toList();
```

Và mở **`lesson/service/impl/ProgressServiceImpl.java`**:

```java
return progressRepository.findByLearnerKeyAndLessonIds(learnerKey, lessonIds).stream()
        .filter(LessonProgress::isCompleted)
        .map(lp -> lp.getLesson().getId())
        .collect(Collectors.toSet());
```

Đọc từ trên xuống dưới gần như tiếng Việt tự nhiên: *lấy tiến độ → lọc bài đã hoàn thành → lấy ID bài học → gom thành `Set`*.

## 6. Cách hoạt động từng bước
1. **Mở luồng dữ liệu:** `list.stream()`.
2. **Nối các bước trung gian (chưa chạy ngay!):** `filter`, `map`, `distinct`, `sorted`, `limit`.
3. **Chạy lười (Lazy Evaluation):** Java chỉ kéo từng phần tử đi qua toàn bộ các trạm khi gặp bước kết thúc. Nếu bạn gọi `findFirst()`, nó **dừng ngay** ở phần tử đầu tiên khớp điều kiện thay vì quét hết danh sách!
4. **Thu hoạch kết quả ở bước kết thúc:** `toList()` (Java 16+), `collect(Collectors.toSet())`, `mapToInt(...).sum()`, `findFirst()`.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Quên Terminal Operation:** Viết `lessons.stream().map(this::save);` mà không có `.toList()` hay `.forEach()` thì đoạn code **không hề chạy một lần nào**!
- **Gây side-effect bên trong `map()`/`filter()`:** Đừng thay đổi biến hoặc ghi vào danh sách bên ngoài từ trong `map()`; hãy dùng kết quả trả về của bước kết thúc.
- **Tái sử dụng Stream đã đóng:** Một Stream không dùng lại lần 2 được — hãy giữ lại `List` gốc và gọi `.stream()` mới khi cần.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Stream API giúp diễn đạt luồng xử lý dữ liệu theo dạng băng chuyền 3 chặng `Source → Intermediate → Terminal`, chạy lười để tiết kiệm tài nguyên và không làm biến đổi nguồn dữ liệu gốc.**

Stream giúp xử lý *tập hợp* dữ liệu rất mượt. Nhưng còn chính bản thân **từng mẫu dữ liệu (DTO)** như `CourseResponse` hay `AuthResponse` thì viết sao cho gọn và không cần 40 dòng getter/setter? Hãy sang **Bài 0.8: Java `record` & Text Blocks** nhé!',
    'Mọi Stream pipeline gồm 3 chặng: Source, Intermediate (lazy) và Terminal|Không có Terminal Operation thì Stream sẽ không thực thi|Mỗi Stream chỉ tiêu thụ đúng 1 lần; không sửa danh sách gốc bên trong filter/map|Kết hợp Stream với Method Reference (như LessonProgress::isCompleted) giúp code đọc như văn xuôi'
),
(
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'sealed-types-va-pattern-matching-switch',
    9,
    'Sealed Types & Pattern Matching: Rẽ nhánh an toàn để compiler kiểm tra giúp bạn',
    'Tập trung hoàn toàn vào bộ đôi tính năng hiện đại của Java 21+: sealed interface giới hạn tập lớp con hợp lệ và pattern matching cho switch đảm bảo không bỏ sót trường hợp.',
    25,
    'Thiết kế được mô hình trạng thái hữu hạn bằng sealed interface/record và viết switch expression đầy đủ (exhaustive) mà không cần nhánh default mù quáng.',
    'Khi dùng chuỗi if/else kết hợp instanceof và ép kiểu thủ công, nếu sau này thêm một trạng thái mới thì bạn rất dễ quên cập nhật ở vài chỗ và gây lỗi âm thầm.',
    '## 1. Nó là gì & Câu chuyện mở đầu
**Sealed Types** (`sealed interface ... permits ...`) cho phép bạn **khóa danh sách lớp con** được phép cài đặt một interface hoặc kế thừa một class. Khi kết hợp với **Pattern Matching cho `switch`** (Java 21+), compiler biết chính xác toàn bộ các trường hợp có thể xảy ra và **báo lỗi biên dịch ngay** nếu bạn lỡ xử lý sót bất kỳ trường hợp nào!

## 2. Rắc rối thực tế khi chưa có nó
Hãy tưởng tượng bạn xử lý kết quả xác thực token có 3 khả năng: thành công, hết hạn, hoặc bị thu hồi. Nếu viết theo kiểu cũ:

```java
if (result instanceof AuthSuccess) {
    AuthSuccess s = (AuthSuccess) result;
    return ok(s.accessToken());
} else if (result instanceof AuthExpired) {
    return error("Token hết hạn");
} else {
    return error("Không hợp lệ");
}
```

Tuần sau, nhóm thêm trường hợp thứ 4 là `AuthRevoked`. Trình biên dịch **hoàn toàn im lặng** vì đã có nhánh `else`, thế là yêu cầu bị thu hồi lại rơi vào thông báo chung chung thay vì thu hồi phiên bảo mật!

## 3. Tại sao rắc rối này lại xảy ra?
Với một `interface` bình thường trong Java, bất kỳ file nào ở bất kỳ package nào cũng có thể `implements` nó. Vì tập lớp con là **mở vô hạn**, compiler không bao giờ biết bạn đã xử lý hết các trường hợp chưa, buộc bạn phải viết nhánh `else` hoặc `default` dự phòng.

## 4. Ví dụ đời thường để dễ hình dung
**Sealed Types + `switch`** giống như **đèn giao thông chỉ cho phép đúng 3 màu: Đỏ, Vàng, Xanh**.

Vì quy định đã khóa cứng chỉ có 3 màu (`permits`), khi viết quy tắc cho tài xế, người kiểm tra chỉ cần nhìn là phát hiện ngay nếu bạn quên ghi luật cho đèn Vàng — không cần thêm dòng *“các màu khác thì làm đại”*!

> **Giới hạn của phép ẩn dụ:** Mọi lớp con liệt kê trong `permits` bắt buộc phải khai báo rõ 1 trong 3 từ khóa: `final`, `sealed` hoặc `non-sealed` (và `record` mặc định là `final`).

## 5. Cách áp dụng thực tế cho bài toán giống SpringCourseBE
Thay vì dựa vào `else` thủ công, ta khóa cứng tập kết quả bằng `sealed interface` kết hợp `record`:

```java
public sealed interface TokenCheckResult
        permits TokenValid, TokenExpired, TokenRevoked {
}

public record TokenValid(Long userId) implements TokenCheckResult {}
public record TokenExpired(Instant expiredAt) implements TokenCheckResult {}
public record TokenRevoked(String reason) implements TokenCheckResult {}
```

Sau đó xử lý bằng **Pattern Matching `switch` expression** (không cần nhánh `default`!):

```java
String message = switch (result) {
    case TokenValid valid -> "Hợp lệ cho user " + valid.userId();
    case TokenExpired expired -> "Hết hạn lúc " + expired.expiredAt();
    case TokenRevoked revoked when revoked.reason().contains("reuse") -> "Phát hiện dùng lại token!";
    case TokenRevoked revoked -> "Đã thu hồi: " + revoked.reason();
};
```

Không có `instanceof` thủ công, không có ép kiểu rườm rà, có thêm điều kiện bảo vệ **`when`**, và **nếu ngày mai thêm `TokenMalformed` vào `permits` thì mọi `switch` chưa xử lý sẽ báo đỏ ngay lúc biên dịch**!

## 6. Cách hoạt động từng bước
1. **Liệt kê hữu hạn các trạng thái:** Tạo `sealed interface` kèm `permits A, B, C`.
2. **Dùng `record` cho từng biến thể dữ liệu:** Gọn gàng và mặc định là `final`.
3. **Dùng `switch` expression (dấu `->`):** Trực tiếp gán giá trị hoặc `return` kết quả.
4. **Cố tình KHÔNG viết `default`:** Để compiler đóng vai người canh gác tự báo lỗi mỗi khi bạn mở rộng `permits`.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Thêm nhánh `default` khi dùng `sealed interface`:** Làm mất đi siêu năng lực **kiểm tra đầy đủ (exhaustiveness check)** của compiler — thêm lớp con mới nó sẽ không nhắc bạn nữa!
- **Quên xử lý `null` nếu dữ liệu đầu vào có thể `null`:** Trong Java 21+, bạn có thể viết rõ `case null -> ...` ngay trong `switch`.
- **Dùng `sealed` cho những mô hình mở rộng liên tục:** Nếu hệ thống cần plugin bên thứ 3 tự cài thêm lớp mới, hãy giữ `interface` thường.

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Khi một khái niệm chỉ có hữu hạn biến thể, hãy kết hợp `sealed interface` với `record` và `switch` pattern matching (không kèm `default`) để compiler bảo vệ bạn trước mọi thay đổi tương lai.**

Chúng ta vừa hoàn tất bộ công cụ viết code Java hiện đại cực sạch. Ở 2 bài cuối của Mô-đun 0, hãy bước xuống bên dưới mặt đất để hiểu cách code Java thực sự chạy trên bộ nhớ và CPU: bắt đầu từ **Bài 0.10: JVM cơ bản: Stack, Heap & Garbage Collection**!',
    'sealed interface ... permits khóa chặt tập lớp con hợp lệ của một mô hình trạng thái|Kết hợp với record và switch pattern matching để bỏ hoàn toàn instanceof và ép kiểu thủ công|Tránh đặt nhánh default khi switch trên sealed type để compiler báo lỗi nếu sót trường hợp mới|Dùng từ khóa when trong case để thêm điều kiện lọc (guarded pattern) gọn gàng'
),
(
    (SELECT id FROM courses WHERE slug = 'module-0-java-core-va-java-21-25-hien-dai'),
    'concurrency-va-virtual-threads-project-loom',
    11,
    'Concurrency & Virtual Threads (Project Loom): Xử lý hàng nghìn request đồng thời',
    'Tách riêng bài Concurrency & Virtual Threads để nắm rõ khác biệt giữa Platform Thread và Virtual Thread, cơ chế unmounting khi chờ I/O và lưu ý pinning khi bật trong Spring Boot.',
    25,
    'Giải thích được vì sao ứng dụng Web chờ I/O lại tốn ít CPU nhưng nghẽn Platform Thread, hiểu cơ chế Virtual Threads của Java 21+ và biết cách bật trong Spring Boot.',
    'Khi server truyền thống giới hạn 200 Platform Thread mà có 1.000 request đồng thời chờ database hoặc gọi API ngoài, 800 request còn lại phải xếp hàng đứng chờ dù CPU gần như rảnh rỗi.',
    '## 1. Nó là gì & Câu chuyện mở đầu
**Concurrency (xử lý đồng thời)** là khả năng giúp server phục vụ nhiều request cùng lúc mà không để chúng chặn nhau. Từ Java 21, **Virtual Threads (Project Loom)** là những luồng siêu nhẹ do chính **JVM quản lý**, cho phép bạn tạo hàng chục nghìn thậm chí hàng trăm nghìn luồng chờ I/O (PostgreSQL, HTTP API) chỉ bằng vài chục MB bộ nhớ!

## 2. Rắc rối thực tế khi chưa có nó
Hãy xem một request bình thường trong `SpringCourseBE`:
1. Đọc token & kiểm tra mật khẩu (mất ~2ms CPU).
2. Query PostgreSQL để lấy bài học và tiến độ (chờ mạng ~30–80ms).
3. Trả JSON về cho trình duyệt.

Trong hơn **95% thời gian sống của request**, thread gần như chẳng tính toán gì — nó chỉ ngồi chờ database trả lời! Với **Platform Thread** truyền thống (ánh xạ 1-1 với thread của hệ điều hành, mặc định khoảng ~1MB stack mỗi thread), Tomcat chỉ tạo mặc định ~200 thread. Khi có 1.000 người mở bài học cùng lúc, 800 người sau bị kẹt ở hàng đợi!

## 3. Tại sao rắc rối này lại xảy ra?
Thread truyền thống thuộc quyền quản lý của **hệ điều hành (OS Thread)**. Chúng rất đắt đỏ cả về RAM lẫn chi phí chuyển đổi ngữ cảnh (context switching), nên ta không thể cứ mỗi request lại tạo thoải mái 10.000 OS thread được.

## 4. Ví dụ đời thường để dễ hình dung
- **Platform Thread** giống **đầu bếp chuyên trách 1 món**: trong lúc chờ nồi nước sôi 5 phút, đầu bếp đứng khoanh tay nhìn nồi, không đi thái rau cho bàn khác được.
- **Virtual Thread** giống **phiếu gọi món gắn trên từng nồi**: khi vừa bỏ nồi lên bếp chờ sôi (**blocking I/O**), JVM tạm **nhấc (unmount)** Virtual Thread ra khỏi OS thread để OS thread đi làm việc khác. Khi nước sôi (database trả kết quả), JVM lại gắn nó vào bất kỳ OS thread rảnh nào để làm tiếp!

> **Giới hạn của phép ẩn dụ:** Virtual Threads chỉ tăng tốc cho tác vụ **chờ I/O** (DB, REST API, đọc file). Nếu bài toán tốn **100% CPU** (nén video, tính toán nặng liên tục), Virtual Threads không làm CPU chạy nhanh hơn.

## 5. Cách kích hoạt và viết code với Virtual Threads
Trong Java 21+, tạo Virtual Thread cực dễ bằng API chuẩn:

```java
try (ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor()) {
    executor.submit(() -> loadCourseData("java-core"));
    executor.submit(() -> loadProgressSummary("user:1"));
}
```

Còn trong **Spring Boot 3.2+ / 4.x**, bạn thậm chí không cần viết code phức tạp — chỉ cần bật **1 dòng** trong `application.yml`:

```yaml
spring:
  threads:
    virtual:
      enabled: true
```

Spring Boot sẽ tự động cho Tomcat và các tác vụ `@Async` chạy trên Virtual Threads!

## 6. Cách hoạt động từng bước
1. **Request HTTP đi vào:** JVM gán một Virtual Thread riêng (cực nhẹ, chỉ vài KB khi ngủ) cho request đó.
2. **Đụng tác vụ blocking I/O (như JDBC query PostgreSQL):** JVM tự động **unmount** Virtual Thread ra khỏi Carrier Thread (OS thread).
3. **Carrier Thread được giải phóng:** Nó lập tức đi phục vụ request của người dùng khác mà không bị lãng phí CPU.
4. **Database trả dữ liệu:** JVM **mount** lại Virtual Thread vào một Carrier Thread rảnh để đóng gói JSON trả về client.

## 7. Cạm bẫy hay gặp & Cách tránh
- **Thread Pinning trên Java 21:** Nếu Virtual Thread thực hiện blocking I/O bên trong khối `synchronized`, trên Java 21 nó có thể bị **ghim (pin)** chặt vào OS thread làm mất lợi thế. Hãy dùng **`ReentrantLock`** thay thế (hoặc nâng lên Java 24+ đã gỡ bỏ giới hạn này).
- **Lạm dụng `ThreadLocal` với dữ liệu nặng:** Nếu bạn tạo 100.000 Virtual Threads, mỗi cái giữ một bản sao `ThreadLocal` to lớn sẽ tốn rất nhiều RAM Heap.
- **Tạo connection pool quá nhỏ hoặc không giới hạn DB:** Virtual Threads cho phép nhận 10.000 request cùng lúc, nhưng PostgreSQL vẫn chỉ chịu nổi một số lượng kết nối HikariCP nhất định — đừng quên cấu hình kích thước pool hợp lý!

## 8. Chốt ý chính & Chuyện gì xảy ra ở bài tiếp theo?
Tóm gọn lại: **Platform Thread đắt đỏ khi chờ I/O; Virtual Threads (Project Loom) giải phóng OS thread nhờ cơ chế unmount khi chờ database/mạng, giúp Spring Boot xử lý đồng thời quy mô lớn với code đồng bộ đơn giản.**

Chúc mừng bạn đã hoàn thành trọn vẹn **Mô-đun 0 (11 bài chuyên sâu)**! Giờ bạn đã có đầy đủ hành trang Java Core vững chắc để bước thẳng sang **Mô-đun 1: Nền tảng & Cơ chế lõi Spring Boot** (IoC, DI, ApplicationContext và Bean Lifecycle)!',
    'Platform Thread ánh xạ 1-1 với OS thread nên đắt đỏ và dễ nghẽn khi chờ I/O|Virtual Threads (Project Loom) do JVM quản lý, tự unmount khi chờ DB/HTTP để giải phóng OS thread|Bật nhanh trong Spring Boot chỉ với 1 dòng spring.threads.virtual.enabled=true|Chú ý tránh pinning với synchronized (dùng ReentrantLock trên Java 21) và giới hạn DB connection pool'
);

INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
VALUES
(
    (SELECT id FROM lessons WHERE slug = 'generics-trong-java-va-api-response'),
    1,
    'PREDICTION',
    'Nếu bạn khai báo một hàm nhận `List<Number> numbers`, bạn có truyền thẳng một biến kiểu `List<Integer>` vào hàm đó được không?',
    'Hãy nhớ tính bất biến (invariant) của Generics trong Java.',
    'Không được! Trong Java, `List<Integer>` không phải lớp con của `List<Number>`. Để chỉ đọc các phần tử số từ cả `List<Integer>` lẫn `List<Double>`, hãy khai báo tham số là `List<? extends Number>`.'
),
(
    (SELECT id FROM lessons WHERE slug = 'generics-trong-java-va-api-response'),
    2,
    'REFLECTION',
    'Trong `SpringCourseBE`, vì sao `ApiResponse.error(String message)` lại trả về kiểu `ApiResponse<Void>` thay vì `ApiResponse<Object>`?',
    'Khi trả về lỗi, trường `data` luôn mang giá trị `null`.',
    'Vì `ApiResponse<Void>` khẳng định rõ ràng ở mức kiểu dữ liệu rằng phản hồi lỗi không chứa payload `data` nào (`null`), giúp code phía controller và tài liệu OpenAPI chính xác, tự giải thích hơn.'
),
(
    (SELECT id FROM lessons WHERE slug = 'optional-trong-java-va-phong-tranh-npe'),
    1,
    'PREDICTION',
    'Trong câu lệnh `String name = Optional.of("An").orElse(queryDefaultNameFromDb());`, hàm `queryDefaultNameFromDb()` có bị gọi không dù Optional đã có sẵn giá trị `"An"`?',
    'Hãy nhớ cơ chế đánh giá đối số truyền vào phương thức trong Java.',
    'Có! Java luôn tính toán xong đối số trước khi truyền vào `orElse(...)`, nên hàm query DB vẫn bị chạy lãng phí. Phải đổi sang `orElseGet(() -> queryDefaultNameFromDb())` thì nó mới chỉ chạy khi Optional rỗng.'
),
(
    (SELECT id FROM lessons WHERE slug = 'optional-trong-java-va-phong-tranh-npe'),
    2,
    'DEBUGGING',
    'Một developer viết `Course c = courseRepository.findBySlugAndPublishedTrue(slug).get();` và gặp `NoSuchElementException` khi client gọi slug sai. Nên sửa thế nào cho chuẩn `SpringCourseBE`?',
    'Thay `.get()` bằng hàm ném đúng ngoại lệ nghiệp vụ để `GlobalExceptionHandler` trả mã 404.',
    'Dùng `.orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học: " + slug))`. Khi không tìm thấy khóa học, `GlobalExceptionHandler` sẽ tự bắt và trả HTTP 404 gọn gàng thay vì lỗi 500.'
),
(
    (SELECT id FROM lessons WHERE slug = 'stream-api-xu-ly-du-lieu-pipeline'),
    1,
    'DEBUGGING',
    'Một developer viết `courses.stream().filter(Course::isPublished).map(Course::getTitle);` để xử lý dữ liệu nhưng chẳng thấy gì xảy ra. Thiếu chặng nào?',
    'Hãy nhớ nguyên tắc Lazy Evaluation của Stream API.',
    'Thiếu **Terminal Operation** (bước kết thúc) như `.toList()`, `.collect(...)` hoặc `.forEach(...)`. Vì các bước trung gian chạy lười, không có bước kết thúc thì toàn bộ pipeline sẽ không bao giờ thực thi.'
),
(
    (SELECT id FROM lessons WHERE slug = 'stream-api-xu-ly-du-lieu-pipeline'),
    2,
    'PREDICTION',
    'Nếu một Stream có 10.000 bài học và bạn viết `.filter(...).map(...).findFirst()`, Stream có luôn phải chạy `map(...)` cho đủ cả 10.000 bài học không?',
    'Hãy nhớ cách băng chuyền kéo từng phần tử một.',
    'Không! Nhờ cơ chế Lazy Evaluation kết hợp short-circuit của `findFirst()`, Stream dừng lại ngay lập tức ngay khi tìm thấy bài học đầu tiên vượt qua được `filter(...)`.'
),
(
    (SELECT id FROM lessons WHERE slug = 'sealed-types-va-pattern-matching-switch'),
    1,
    'PREDICTION',
    'Nếu bạn thêm một record mới `TokenMalformed` vào danh sách `permits` của `sealed interface TokenCheckResult`, chuyện gì xảy ra với các khối `switch (result)` không có nhánh `default`?',
    'Hãy nghĩ về kiểm tra tính đầy đủ (exhaustiveness check) của compiler.',
    'Trình biên dịch Java sẽ báo lỗi đỏ ngay lập tức tại mọi `switch` chưa xử lý `case TokenMalformed`, giúp bạn không thể bỏ sót trạng thái mới khi lên production.'
),
(
    (SELECT id FROM lessons WHERE slug = 'sealed-types-va-pattern-matching-switch'),
    2,
    'REFLECTION',
    'Vì sao khi viết `switch` trên `sealed interface`, ta nên tránh thêm nhánh `default` vô tội vạ?',
    'Hãy liên hệ với lợi ích khi mở rộng hệ thống vài tháng sau.',
    'Nhánh `default` sẽ nuốt luôn các trường hợp mới được thêm vào `permits`, làm tắt cảnh báo của compiler và dễ tạo ra bug âm thầm.'
),
(
    (SELECT id FROM lessons WHERE slug = 'concurrency-va-virtual-threads-project-loom'),
    1,
    'PREDICTION',
    'Ứng dụng của bạn đang phải thực hiện một thuật toán tính số nguyên tố tốn 100% CPU liên tục trong 5 giây. Chuyển từ Platform Thread sang Virtual Thread có giúp phép tính này nhanh hơn đáng kể không?',
    'Virtual Threads giải quyết nút thắt nào — CPU hay chờ I/O?',
    'Không! Virtual Threads tối ưu cho tác vụ **chờ I/O** (DB, mạng, đọc file) nhờ unmount khi chờ. Với tác vụ ngốn 100% CPU liên tục, tốc độ vẫn bị giới hạn bởi số lõi CPU vật lý.'
),
(
    (SELECT id FROM lessons WHERE slug = 'concurrency-va-virtual-threads-project-loom'),
    2,
    'REFLECTION',
    'Trên Java 21, nếu ứng dụng bật Virtual Threads nhưng bên trong khối `synchronized` lại gọi query database, vấn đề gì có thể xảy ra và nên đổi sang công cụ nào?',
    'Hãy nhớ khái niệm thread pinning.',
    'Virtual Thread có thể bị ghim (**pinned**) vào Carrier Thread (OS thread), làm OS thread không thể giải phóng cho request khác trong lúc chờ DB. Trên Java 21 nên đổi sang `ReentrantLock` (hoặc nâng cấp lên Java 24+).'
);
