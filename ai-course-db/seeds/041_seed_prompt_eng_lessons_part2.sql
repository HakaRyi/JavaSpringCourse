WITH l56 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t09-decomposition-chaining', '#prompt-engineering-t09', 56, 10,
        '09 · Chia nhỏ & Nối chuỗi prompt (Decomposition & prompt chaining)',
        'Case rà soát hợp đồng 80 trang bắt 96% điều khoản rủi ro ở chi phí thấp hơn 40%, quy tắc chia theo công việc nhận thức (extract → analyze → draft → review) và mẫu cổng Pydantic retry 1 lần.',
        20,
        'Tách tác vụ phức tạp thành chuỗi bước tập trung có model/effort/eval riêng từng bước và cổng kiểm tra schema giữa các chặng.',
        'Một công ty thẩm định (`due-diligence`) nhồi cả hợp đồng nhà cung cấp dài `80` trang vào 1 prompt duy nhất nên bỏ sót **`1/5`** điều khoản rủi ro và tốn kém vì phải dùng model đắt nhất cho cả việc trích xuất cơ bản.',
        'Chia nhỏ & nối chuỗi (`Prompt chaining`) tách một việc khó thành chuỗi các prompt nhỏ, **mỗi prompt làm đúng 1 công việc nhận thức**, có **cổng kiểm tra code (`gate`)** trước khi chuyền sang bước sau.',
        'Giống như văn phòng luật: trợ lý trẻ (**`Haiku` / `low`**) bóc tách điều khoản thành danh sách chuẩn (`Extract`), kiểm tra đủ bảng rồi mới đưa luật sư trưởng (**`Opus` / `high`**) phân tích rủi ro (`Analyze`), thư ký (`Sonnet`) soạn bản ghi nhớ (`Draft`), và biên tập viên (`Sonnet`) rà soát sửa lỗi lần cuối (`Review`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Công ty thẩm định hợp đồng `80` trang: dùng 1 prompt đơn bỏ sót **`20%`** điều khoản rủi ro. Đổi sang **chuỗi 4 bước** (trích xuất bằng `Haiku` → phân tích rủi ro bằng `Opus` → soạn memo bằng `Sonnet` → tự review bằng `Sonnet`): **bắt trúng `96%` điều khoản rủi ro** với **chi phí thấp hơn `40%`**!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu nhồi cả trích xuất, phân tích, soạn thảo và tự sửa lỗi vào cùng một prompt khổng lồ: khó kiểm thử xem khâu nào hỏng, không tận dụng được model rẻ cho bước dễ, và đầu ra lỗi ở bước đầu âm thầm đầu độc các bước sau.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì mỗi công đoạn đòi hỏi một **loại năng lực nhận thức** và **mức `effort`** khác nhau. Gom tất cả vào 1 lượt gọi duy nhất làm giảm sự tập trung và mất cơ hội kiểm tra từng chặng bằng code.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung dây chuyền làm sách: người gõ bản thảo → cổng soi lỗi chính tả → biên tập viên phân tích nội dung → họa sĩ dàn trang → tổng biên tập duyệt cuối. Mỗi người nhận đầu ra đã được kiểm đạt chuẩn từ khâu trước chứ không chờ tới lúc in xong mới phát hiện sai!

> **Giới hạn của phép ẩn dụ:** Chain là đường đi cố định **do bạn viết sẵn trong code** — khi đường đi chưa biết trước (phải linh hoạt rẽ nhánh theo kết quả tool), hãy chuyển sang **Agent** (bài 11).

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Chuỗi 4 bước trên sơ đồ:**
1. **`1 Extract` (sự kiện dạng JSON · `Haiku` / `low`)** → **`Gate`: schema hợp lệ?**
   - Nếu `fail` → **`Retry with error`** (thử lại **1 lần** kèm thông báo lỗi cụ thể).
2. **`2 Analyze` (rủi ro từng điều khoản · `Opus` / `high`).**
3. **`3 Draft` (bản ghi nhớ khách hàng · `Sonnet`).**
4. **`4 Review` (phê bình + sửa · `Sonnet`)** → **`Final output`**.

**Quy tắc thiết kế chuỗi:**
- Chia theo **công việc nhận thức tách biệt**: `extract`, `analyze`, `generate`, `review`.
- Truyền đầu ra qua **thẻ XML hoặc JSON** và kiểm tra ở từng gate bằng code.
- Chạy **song song** các bước độc lập; chạy **tuần tự** các bước phụ thuộc.
- Bước **tự rà soát cuối** (*"kiểm tra bản nháp với quy tắc, liệt kê lỗi rồi sửa"*) bắt được lỗi rất rẻ.
- Mỗi bước có **1 prompt, 1 việc, 1 eval, 1 model và 1 mức effort riêng**.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Mẫu `Chain with a validation gate` (không chú thích trong code):**
- Định nghĩa `Clause { id, kind, text }` bằng Pydantic.
- `raw = step(haiku, EXTRACT, "low")`; lặp `for attempt in range(2)`: parse & validate; nếu gặp `ValidationError` hoặc `JSONDecodeError`, retry đúng 1 lần kèm `FIX.format(output, error)`.
- Sau đó chạy tuần tự `risks = step(opus, ANALYZE, "high")` → `draft = step(sonnet, DRAFT)` → `memo = step(sonnet, REVIEW)`.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Với bài toán đầu ra là một con số hay một nhãn phân loại duy nhất (như mã bệnh án thanh toán y tế), ngay cả một chuỗi tốt vẫn có lúc trượt ngẫu nhiên. Làm sao **tăng độ chính xác ngay lập tức mà không cần thiết kế lại prompt**? Hãy sang bài **10 · Tự nhất quán & Bỏ phiếu (`Self-consistency & ensembles`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Tách **`Extract (rẻ) → Gate (Pydantic, retry 1 kèm lỗi) → Analyze (mạnh) → Draft → Review`** giúp tăng chất lượng (`80% → 96%`) và **giảm `40%` chi phí**.
$md$,
        E'- Case hợp đồng 80 trang: chuỗi 4 bước (Haiku extract → Opus analyze → Sonnet draft/review) bắt 96% rủi ro, rẻ hơn 40%.\n- Chia theo cognitive jobs; mỗi bước 1 prompt, 1 model, 1 effort, 1 eval riêng.\n- Cổng kiểm tra Pydantic giữa các chặng; lỗi schema retry đúng 1 lần kèm validation error.',
        'Với bài toán có đáp án rời rạc (số, nhãn, có/không), lấy mẫu độc lập rồi bỏ phiếu đa số (self-consistency) cho độ chính xác cao hơn kèm điểm tự tin miễn phí.',
        '{"lanes":["01 / Chain","EX / Gate failure"],"nodes":["1 Extract (Haiku)","Gate (schema valid?)","2 Analyze (Opus)","3 Draft (Sonnet)","4 Review (Sonnet)","Final output","Retry with error"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-workflows'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c56 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l56, (VALUES
        ('PE-09-1', 'Cognitive-job decomposition', 'Chia nhỏ theo công việc nhận thức', 'Tách riêng extract, analyze, draft và review thành từng bước nhỏ với model/effort tối ưu riêng.', 'Dùng 1 prompt khổng lồ dễ sót ý và tốn phí model lớn cho việc dễ.', 'Tài liệu dài hoặc quy trình nhiều bước biết trước.', 'Model rẻ trích xuất JSON, model mạnh phân tích, gate bằng Pydantic.', 'Dùng 1 model đắt nhất làm tất cả trong 1 lần gọi.', 1),
        ('PE-09-2', 'Error-fed validation gate', 'Cổng kiểm tra trả lỗi ngược lại', 'Kiểm schema giữa hai chặng; nếu fail thì retry 1 lần kèm đúng thông báo lỗi thay vì truyền rác xuống sau.', 'Chặn lỗi lan truyền xuống các bước sau tốn phí.', 'Mọi chuỗi prompt có JSON/XML trung gian.', 'Chạy song song các bước độc lập để giảm độ trễ.', 'Đẩy chuỗi lỗi parse thẳng sang bước Analyze.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l56, (VALUES
    (1, 'REFLECTION', 'Vì sao trong chuỗi 4 bước xử lý hợp đồng, ta chọn model rẻ (Haiku, effort low) cho bước Extract và model mạnh (Opus, effort high) cho bước Analyze?', 'So sánh độ khó nhận thức của hai bước.', 'Trích xuất điều khoản là việc cơ học có schema rõ nên model rẻ làm nhanh và chuẩn; phân tích rủi ro pháp lý cần suy luận sâu mới đáng dùng model mạnh.'),
    (2, 'PREDICTION', 'Trong `Chain`, khi nào bạn nên chuyển từ chuỗi cố định sang `Agent`?', 'Xem mục Rules bài 09.', 'Khi các bước tiếp theo không biết trước mà phụ thuộc hoàn toàn vào kết quả trung gian vừa tìm được. Khi đường đi đã biết rõ, chain luôn rẻ và dễ kiểm hơn.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l57 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t10-self-consistency', '#prompt-engineering-t10', 57, 11,
        '10 · Self-consistency & Ensembles: Lấy mẫu nhiều đường suy luận và bỏ phiếu đa số',
        'Case mã hóa y tế tăng 88% → 94% (và bắt 70% lỗi còn lại nhờ ngưỡng <3/5 chuyển người), cách tạo đa dạng khi model mới bỏ override temperature, và giới hạn 3–5 mẫu.',
        20,
        'Dùng bỏ phiếu đa số để nâng độ chính xác cho đầu ra rời rạc kèm điểm tự tin miễn phí và biết lúc nào cần LLM judge hoặc bỏ qua.',
        'Một đường suy luận đơn lẻ đôi khi rẽ nhầm ở bước trung gian và trả sai đáp án — nhưng với các bài toán mã hóa y tế hay tính toán, sai một lần đơn là thiệt hại lớn.',
        '**Self-consistency** lấy **`3–5` câu trả lời độc lập** rồi **chọn đáp án đa số (`majority vote`)** — các lỗi suy luận ngẫu nhiên hiếm khi trùng nhau nên đáp án đúng thường thắng, và **tỷ lệ đồng thuận chính là điểm tự tin miễn phí**!',
        'Giống như **hội chẩn 5 bác sĩ độc lập** đọc cùng một hồ sơ bệnh án: 3 người ra mã A, 1 người ra mã B, 1 người ra mã C → chọn A; nếu ý kiến chia rẽ **`< 3/5`** thì chuyển ngay sang bác sĩ trưởng duyệt tay!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Một công ty gán mã thanh toán y tế (`medical-coding`) cho giấy ra viện.
- Trả lời 1 lần đơn: đúng **`88%`**.
- Lấy **`5` mẫu độc lập bỏ phiếu đa số**: đạt **`94%`**; riêng **`9%`** ca có đồng thuận **`< 3/5`** được chuyển chuyên viên mã hóa duyệt — **bắt trúng `70%` số lỗi còn lại**!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Chi phí và rate-limit nhân lên `N` lần.**
2. **Không dùng thẳng cho văn bản tự do:** bỏ phiếu đa số vô nghĩa nếu mỗi mẫu viết một câu văn dài khác nhau (lúc đó cần **`LLM judge`** chọn bản tốt nhất).
3. Quá `5` mẫu → lợi ích thêm rất nhỏ nhưng chi phí tăng tuyến tính.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì các đường suy luận sai thường sai theo **nhiều kiểu khác nhau**, còn đường suy luận đúng lại **cùng hội tụ về một đáp án**. Lưu ý quan trọng cho năm 2026: **các mô hình Claude hiện tại không còn chấp nhận ghi đè `temperature`**, nên độ đa dạng đến từ **sampling mặc định cộng biến thể prompt** (đổi thứ tự ví dụ, diễn đạt lại câu hỏi).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung nhờ 3–5 đồng nghiệp kiểm tra độc lập kết quả tính tổng hóa đơn trước khi gửi khách: nếu cả 5 đều ra `$42` thì rất yên tâm; nếu chỉ 2 người ra `$42`, 2 người ra `$38`, 1 người ra `$45` thì dừng lại kiểm tra kỹ!

> **Giới hạn của phép ẩn dụ:** Chỉ dùng được khi đầu ra **rời rạc và so sánh được** (con số, nhãn phân loại, `yes/no`); nếu là bài viết tự do thì phải thay bước `Vote` bằng một **LLM judge**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- Phát **`3–5` luồng độc lập** qua `VARIANTS` (các cách diễn đạt prompt khác nhau, đổi thứ tự ví dụ).
- Dùng **`Vote`**:
  - Đầu ra rời rạc: **`Counter.most_common(1)`** trả về `(label, count / n)` — chính **`count / n`** là **điểm tự tin miễn phí**.
  - Ví dụ: `42 · 3 of 5`; nếu **`< 3 of 5`** → đẩy sang **con người (`Low agreement → human`)**.
  - Văn bản mở: thay `Vote` bằng **`LLM judge`** chọn ứng viên tốt nhất.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- **Mẫu code `vote(note, n=5)`:** gọi bất đồng bộ `sample()` với `claude-sonnet-5-5` ở mức `effort: medium`, xoay vòng 3 `VARIANTS` prompt và trích `<answer>`; đếm `Counter.most_common(1)` trả kèm tỷ lệ đồng thuận.
- **Nên dùng khi:** muốn tăng độ chính xác nhanh không cần viết lại prompt; cần tín hiệu tự tin để định tuyến người duyệt.
- **Nên tránh khi:** nhạy cảm chi phí/rate-limit (`×N`), hoặc đầu ra là văn tự do thiếu judge.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Đến đây ta đã biết suy luận, effort, chain và vote. Nhưng khi mô hình phải **tự gọi công cụ lấy dữ liệu thật giữa lúc suy luận**, làm sao viết mô tả công cụ để nó không gọi lặp vô ích tới 9 lần mỗi câu hỏi? Mời sang bài **11 · ReAct & Tool-use prompting**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **`3–5` mẫu đa dạng (biến thể prompt, không override temperature trên Claude mới) → `majority vote` → tỷ lệ đồng thuận = điểm tự tin miễn phí (`< 3/5 → human`).**
$md$,
        E'- Case y tế: 1 mẫu 88% → 5 mẫu vote đạt 94%, 9% ca đồng thuận <3/5 chuyển người bắt 70% lỗi còn lại.\n- Dùng 3–5 mẫu (hơn nữa lợi ít, phí nhân tuyến tính); độ đa dạng lấy từ prompt variants vì Claude mới không nhận override temperature.\n- Agreement rate là điểm tự tin miễn phí; với văn bản mở phải thay vote bằng LLM judge.',
        'Khi suy luận cần xen kẽ hành động gọi công cụ bên ngoài, mô tả công cụ chính là prompt quyết định số lượt gọi và độ trễ: bài 11 ReAct & tool-use prompting.',
        '{"lanes":["01 / Five independent reasoning paths","02 / Vote"],"nodes":["Path 1..5","Question (same prompt)","Vote (majority or judge)","42 · 3 of 5","Low agreement → human"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-workflows'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c57 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l57, (VALUES
        ('PE-10-1', 'Self-consistency & agreement confidence', 'Tự nhất quán & Điểm tự tin miễn phí', 'Lấy 3–5 mẫu suy luận độc lập rồi bỏ phiếu đa số; tỷ lệ đồng thuận quyết định có chuyển người duyệt không.', 'Các đường suy luận sai hiếm khi trùng đáp án.', 'Đáp án rời rạc: số, nhãn phân loại, yes/no.', 'Dùng prompt variants để tạo đa dạng và chuyển ca <3/5 cho người.', 'Cố override temperature trên model Claude mới hoặc lấy quá 5 mẫu gây tốn kém.', 1),
        ('PE-10-2', 'Discrete vote vs LLM judge', 'Bỏ phiếu rời rạc vs Trọng tài LLM', 'Dùng đếm đa số (Counter.most_common) cho số/nhãn; thay bằng LLM judge cho văn bản tự do.', 'Không thể bỏ phiếu đa số trực tiếp trên hai đoạn văn diễn đạt khác chữ.', 'Khi muốn áp dụng ensemble cho đầu ra mở như tóm tắt hay viết email.', 'Cân nhắc chi phí ×N và giới hạn rate-limit trước khi bật.', 'Bỏ phiếu chuỗi văn bản dài dẫn đến mọi đáp án đều khác nhau 1/5.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l57, (VALUES
    (1, 'REFLECTION', 'Vì sao trên các mô hình Claude hiện nay, ta tạo độ đa dạng cho self-consistency bằng biến thể prompt (reordered examples / rephrased questions) thay vì tăng `temperature`?', 'Xem mục Rules bài 10.', 'Vì các model Claude hiện tại không còn cho phép override temperature; dùng prompt variants kết hợp sampling mặc định mới tạo được các đường suy luận khác nhau.'),
    (2, 'PREDICTION', 'Trong 5 lần chạy bỏ phiếu phân loại hóa đơn, kết quả lần lượt là `A, A, B, B, C`. Hệ thống nên làm gì?', 'Áp dụng ngưỡng < 3/5.', 'Độ đồng thuận chỉ đạt 2/5 (< 3/5) — đây là ca không chắc chắn, cần tự động chuyển sang người duyệt thay vì đoán bừa.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l58 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t11-react-tool-use', '#prompt-engineering-t11', 58, 12,
        '11 · ReAct & Tool-use prompting: Mô tả công cụ chính là Prompt quyết định tốc độ',
        'Case đặt vé máy bay giảm từ 9 → 2.3 lời gọi/request (p95: 31s → 12s), cách viết mô tả tool 3–4 câu, lưu ý Claude mới từ chối forced tool_choice và giới hạn vòng lặp 10–20 lượt.',
        20,
        'Viết mô tả công cụ rõ nghĩa (làm gì, khi nào dùng/không dùng, trả gì, kết quả rỗng nghĩa là gì) để cắt mạnh số lượt gọi thừa và biết khi nào chọn vòng lặp vs chuỗi cố định.',
        'Một trợ lý đặt vé gọi tool tìm chuyến bay tới **`9` lần/yêu cầu** (nhiều lần trùng tham số) khiến độ trễ `p95` kéo lên **`31` giây** chỉ vì mô tả tool sơ sài một dòng và không giải thích kết quả rỗng nghĩa là gì!',
        '**ReAct** xen kẽ **suy nghĩ (`Think`) → hành động (`Act`) → quan sát (`Observe`)** cho tới khi đủ bằng chứng (`end_turn`) — trong đó **mô tả công cụ chính là prompt** quan trọng nhất.',
        'Giống như dán nhãn lên hộp dụng cụ trong xưởng: ghi cộc lốc *"Tìm đơn"* thì thợ lục tung 9 lần; ghi rõ *"Tìm tối đa 5 đơn mới nhất theo email hoặc mã đơn; trả rỗng nghĩa là không khớp — hãy hỏi lại khách xác nhận email chứ đừng tìm lại!"* thì thợ làm đúng 1 lần là xong!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Trợ lý đặt vé máy bay từng gọi tool tìm chuyến bay **`9` lần mỗi request**, hay lặp cùng tham số. Sau khi viết lại mô tả tool rõ ràng (*khi nào dùng, trường bắt buộc, kết quả rỗng nghĩa là gì*) và thêm câu ***"tìm 1 lần cho mỗi chặng rồi so sánh"***: số lượt gọi giảm xuống còn **`2.3` lần/request** và độ trễ **`p95` giảm từ `31s` xuống `12s`**!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. Mô tả công cụ 1 dòng cộc lốc → mô hình đoán mò khi nào gọi, gọi trùng khi thấy danh sách rỗng.
2. **Dùng `tool_choice` bị ép buộc (`any` hoặc `tool`) trên Claude mới:** các model Claude hiện tại **từ chối forced `tool_choice`** — phải chuyển sang **`auto` + chỉ dẫn rõ + `strict: true`**.
3. Quên khóa trần số lượt → code mất quyền kiểm soát cạnh `Act → Observe`.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì **mô tả công cụ được nhét thẳng vào ngữ cảnh của mô hình như một phần prompt**. Mô tả thiếu hướng dẫn về *ý nghĩa của kết quả rỗng* hoặc *khi nào dừng* sẽ khiến mô hình cứ thử đi thử lại mãi.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung nhân viên kho tra hàng: báo cáo *"không tìm thấy mã X"* kèm ghi chú *"nghĩa là sai email, hãy hỏi lại khách"* khiến nhân viên dừng ngay; chỉ trả về một ô trống `[]` khiến nhân viên tưởng máy lỗi rồi bấm tìm lại thêm 4 lần!

> **Giới hạn của phép ẩn dụ:** Code của bạn luôn **sở hữu** cạnh `Act → Observe`, trần số lượt (**`10–20` lượt**) và đường xử lý lỗi (`is_error: true`) — mô hình không bao giờ tự sở hữu vòng lặp.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- **Vòng lặp:** `Think` (lập kế hoạch) → `Act` (phát `tool_use`) → `Observe` (đọc `tool_result`) → đủ bằng chứng thì `Answer` (`stop_reason: end_turn`); tool lỗi thì `Recover` (`is_error: true`, retry có giới hạn).
- **5 quy tắc vàng viết Tool-use prompt:**
  1. **Mô tả tool là prompt:** viết **`3–4` câu** (làm gì, khi nào dùng, khi nào KHÔNG dùng, trả gì) tốt hơn hẳn 1 dòng ngắn.
  2. **Hướng dẫn trong `system prompt`:** tool nào gọi trước, khi nào dừng tìm, khi nào hỏi người.
  3. **Trả kết quả gọn, dễ đọc kèm ID**; thông báo lỗi phải chỉ **cách sửa lời gọi**.
  4. **Gọi song song** cho các tra cứu độc lập; trả **tất cả kết quả trong 1 tin nhắn**.
  5. **Claude hiện tại từ chối forced `tool_choice` (`any` / `tool`):** dùng **`auto` + chỉ dẫn rõ** và **`strict: true`** để đảm bảo tham số đúng schema.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- **Trần vòng lặp:** tối đa **`10–20` lượt**, hết trần thì trả lời với những gì đang có.
- **Cho model tự lặp khi:** đường đi phụ thuộc kết quả tìm thấy (search, debug); tool rẻ, chỉ đọc hoặc dễ hoàn tác; có thể cap lượt và log mọi call.
- **Dùng chuỗi cố định (`fixed chain`) khi:** các bước biết trước (rẻ hơn); tool có tác dụng phụ không xác nhận/rollback được; ngân sách độ trễ chỉ vài giây.
- **Mẫu mô tả `search_orders`:** nêu rõ tìm bằng email/mã đơn, dùng trước khi trả lời giao hàng/hoàn tiền, trả tối đa 5 đơn mới nhất kèm `id, status, items, dates`, **mảng rỗng nghĩa là không khớp → hỏi lại khách xác nhận email thay vì tìm lại**; đặt `strict: true`, `additionalProperties: false`, `required: ["query"]`.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã hoàn tất **Phần II (Suy luận & Quy trình)**! Giờ bước sang **Phần III (Đầu ra, Ngữ cảnh & Căn cứ)** — nơi câu hỏi đầu tiên là: **Khi code phải đọc câu trả lời của AI, làm sao đảm bảo JSON hợp lệ 100% không cần 400 dòng code sửa regex?** Hãy sang bài **12 · Structured output**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Mô tả tool 3–4 câu chính là prompt**: nêu rõ cả ý nghĩa kết quả rỗng để giảm mạnh số lượt gọi thừa (`9 → 2.3`).
- Dùng **`auto` + `strict: true`** thay vì forced `tool_choice`; **giới hạn `10–20` lượt** và giữ quyền kiểm soát `Act → Observe` trong code.
$md$,
        E'- Case đặt vé: viết rõ tool description + giải thích kết quả rỗng giúp giảm 9 → 2.3 calls/request, p95 từ 31s → 12s.\n- Mô tả tool là prompt (3–4 câu); Claude hiện tại từ chối forced tool_choice (any/tool) → dùng auto + hướng dẫn rõ + strict: true.\n- Trần vòng lặp 10–20 lượt; ưu tiên fixed chain nếu bước biết trước, tool có side effects khó rollback hoặc độ trễ vài giây.',
        'Bước sang Phần III (Đầu ra, Ngữ cảnh & Căn cứ), bài đầu tiên đảm bảo JSON chuẩn 100% bằng Structured output thay vì sửa lỗi regex.',
        '{"lanes":["01 / ReAct loop","EX / Failure path"],"nodes":["Think","Act (tool_use)","Observe (tool_result)","Answer (end_turn)","Recover (is_error: true)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-workflows'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c58 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l58, (VALUES
        ('PE-11-1', 'Tool descriptions as prompts', 'Mô tả công cụ chính là Prompt', 'Viết 3–4 câu nêu công dụng, khi nào dùng/không dùng, kiểu trả về và ý nghĩa kết quả rỗng.', 'Mô tả cộc lốc khiến agent gọi lặp lại vô ích khi nhận mảng rỗng.', 'Mọi tool gắn cho model.', 'Giải thích rõ rỗng = không khớp, hãy hỏi user thay vì search lại.', 'Chỉ viết mô tả 5 chữ như "Search orders".', 1),
        ('PE-11-2', 'auto + strict: true on modern Claude', 'Dùng auto + strict thay forced tool_choice', 'Các model Claude mới từ chối tool_choice any/tool ép buộc; chuyển sang auto + hướng dẫn rõ + strict: true.', 'Tránh lỗi API và vẫn đảm bảo schema tham số chuẩn.', 'Tất cả agent dùng Claude hiện tại.', 'Khóa trần 10–20 lượt trong code.', 'Dùng forced tool_choice any hoặc thiếu giới hạn lượt lặp.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l58, (VALUES
    (1, 'DEBUGGING', 'Agent tìm đơn hàng nhận kết quả `[]` liền gọi lại đúng tool đó 5 lần nữa với cùng email. Nên sửa chỗ nào đầu tiên?', 'Nhớ case đặt vé máy bay.', 'Sửa mô tả tool: ghi rõ "danh sách rỗng nghĩa là không khớp, hãy hỏi người dùng xác nhận lại email thay vì tìm lại".'),
    (2, 'REFLECTION', 'Khi nào nên dùng chuỗi cố định (fixed chain) thay vì vòng lặp ReAct?', 'Xem 3 điều kiện cuối bài 11.', 'Khi các bước biết trước, công cụ có tác dụng phụ khó xác nhận/hoàn tác, hoặc ngân sách độ trễ chỉ vài giây.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l59 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t12-structured-output', '#prompt-engineering-t12', 59, 13,
        '12 · Structured output: Đừng "nhờ khéo" trả JSON — hãy khóa bằng Schema!',
        'Case logistics 50.000 vận đơn/tháng xóa bỏ 400 dòng code sửa JSON, dùng output_config.format / messages.parse() / strict: true, lối thoát cannot_extract và cảnh báo hình dạng ≠ sự thật.',
        20,
        'Ép đầu ra JSON hợp lệ 100% bằng Pydantic/Zod/JSON Schema, thêm escape hatch cannot_extract và vẫn kiểm tra logic nghiệp vụ bằng code.',
        'Một công ty logistics bóc `50.000` vận đơn/tháng bằng câu *"Respond in JSON"* — lỗi parse `1.8%` buộc phải nuôi cả `400` dòng code sửa regex và hàng đợi khắc phục!',
        '**Structured output** (`output_config.format` hoặc `messages.parse()` với Pydantic/Zod) dùng **giải mã có ràng buộc (`constrained decoding`)** để đảm bảo JSON luôn khớp schema **100%**, không bao giờ sai cú pháp.',
        'Giống như **biểu mẫu điện tử có ô kiểm bắt buộc** thay vì tờ giấy trắng: điền giấy trắng nhờ khách *"viết gọn gàng nhé"* (`prose "reply in JSON"`) thì kiểu gì cũng có người viết thiếu dấu phẩy; còn biểu mẫu có sẵn khuôn ô nhập (`schema-enforced`) thì dữ liệu chảy thẳng vào code không cần dọn!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Công ty logistics trích xuất **`50.000` vận đơn/tháng**. Câu *"Respond in JSON"* fail parse **`1.8%`**. Khi chuyển sang **Pydantic schema với `messages.parse()`**: **lỗi parse giảm về `0`**, xóa gọn **`400` dòng code sửa lỗi**, và trường `confidence` tự định tuyến **`4%`** tài liệu khó sang người duyệt!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. Nhờ bằng lời *"trả JSON đi"* + regex repair + prefill `{` (giờ còn trả **lỗi `400`** trên model Claude mới!).
2. **Hiểu lầm nguy hiểm:** tưởng schema đúng là **dữ liệu đúng sự thật** — thực tế **schema chỉ khóa *hình dạng*, KHÔNG khóa *sự thật***!
3. Ép mô hình luôn phải điền giá trị bắt buộc mà không có lối thoát → nó đành **bịa số** khi tài liệu mờ.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì ràng buộc ở tầng giải mã chỉ ép cấu trúc trường/kiểu JSON hợp lệ (`string`, `number`, `array`); nó không tự biết trọng lượng lô hàng `99999999 kg` có vô lý với nghiệp vụ thực tế hay không.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung khuôn làm bánh quy: cái khuôn đảm bảo bánh luôn ra **đúng hình ngôi sao** (`shape guaranteed`), nhưng nếu bạn quên bỏ đường hoặc bỏ thừa muối thì chiếc bánh vẫn... không ăn được (`correctness is not`) — vẫn cần **kiểm tra chất lượng nghiệp vụ** sau khi ra lò!

> **Giới hạn của phép ẩn dụ:** Một lưu ý kỹ thuật quan trọng: **trích dẫn gốc (`citations`) không thể kết hợp chung với `structured outputs`** trong cùng một lời gọi; và schema quá lớn hoặc lồng quá sâu sẽ **tăng độ trễ ở lần dùng đầu tiên**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- **Câu trả lời cuối (`final answer`):** dùng **`output_config.format`** (JSON schema) hoặc **`messages.parse()`** (Pydantic / Zod) → JSON hợp lệ đảm bảo.
- **Tham số công cụ (`tool arguments`):** dùng **`strict: true`** → input công cụ hợp lệ trước khi chạy hàm.
- Luôn đặt **`additionalProperties: false`** và danh sách **`required`** đầy đủ; kiểm tra tài liệu API các từ khóa JSON Schema chưa hỗ trợ.
- Thêm **lối thoát (`escape hatch`)**, ví dụ **`"status": "cannot_extract"`**, để mô hình không bao giờ bị ép bịa giá trị.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Mẫu `BillOfLading` (Pydantic):**
- Trường dữ liệu: `status: Literal["ok", "cannot_extract"]`, `shipper`, `container_ids`, `gross_weight_kg`, `confidence` (`0 → 1`).
- Gọi `client.messages.parse(model, output_format=BillOfLading)` → đọc `resp.parsed_output`.
- Nếu `status == "cannot_extract"` **hoặc `confidence < 0.8`** → đẩy hồ sơ sang hàng đợi người duyệt.
- **Nhớ:** vẫn kiểm tra miền giá trị (`ranges`) và quy tắc nghiệp vụ bằng code phía sau!

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Code đã nhận JSON sạch 100%, nhưng với chatbot đối thoại trực tiếp cùng khách hàng đang lo lắng vì bị từ chối bảo hiểm, giọng văn cứng nhắc khiến CSAT rất thấp. Mời sang bài **13 · Role & Persona prompting**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Schema cho đầu ra (`output_config.format` / `messages.parse`) + `strict: true` cho tool args + lối thoát `cannot_extract` + kiểm tra nghiệp vụ bằng code.**
- **Shape ≠ Truth**; không kết hợp `citations` với `structured outputs`.
$md$,
        E'- Case logistics 50k vận đơn/tháng: messages.parse() + Pydantic đưa lỗi parse 1.8% → 0, xóa 400 dòng repair code.\n- Luôn đặt additionalProperties: false, required list, và escape hatch ("status": "cannot_extract").\n- Schema chỉ khóa HÌNH DẠNG, không khóa SỰ THẬT — vẫn validate ranges/business rules trong code.\n- Lưu ý: citations KHÔNG kết hợp được với structured outputs; schema quá lớn/lồng sâu làm chậm lần đầu.',
        'Đảm bảo xong cấu trúc máy đọc, bài tiếp theo tối ưu giọng văn và góc nhìn cho người đọc thông qua Role & persona prompting.',
        '{"lanes":["01 / Schema-enforced","EX / Not schema-enforced"],"nodes":["output_config.format","strict: true on tool args","Valid JSON (Pydantic)","Valid tool input","Prose JSON + repair (400)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'output-context-grounding'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c59 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l59, (VALUES
        ('PE-12-1', 'Shape vs truth guarantee', 'Schema khóa hình dạng, không khóa sự thật', 'Structured output đảm bảo JSON đúng kiểu nhưng không đảm bảo giá trị đúng nghiệp vụ.', 'Tránh lọt dữ liệu sai logic vào DB dù parse JSON xanh.', 'Mọi luồng trích xuất tự động.', 'Thêm validate range/rule bằng code và escape hatch cannot_extract.', 'Bỏ hết business validation sau khi chuyển sang Pydantic.', 1),
        ('PE-12-2', 'Escape hatch (cannot_extract)', 'Lối thoát tránh ép bịa giá trị', 'Cho phép trạng thái cannot_extract khi trường bắt buộc không có trong tài liệu.', 'Không có lối thoát thì model buộc phải đoán để làm thỏa schema.', 'Mọi schema trích xuất chứng từ/ảnh mờ.', 'Đẩy cannot_extract hoặc confidence < 0.8 sang hàng đợi người duyệt.', 'Đặt mọi trường required mà không có giá trị null/cannot_extract.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l59, (VALUES
    (1, 'DEBUGGING', 'Model trả JSON đúng schema `BillOfLading` nhưng điền `gross_weight_kg: -500` và tự bịa `shipper` khi hóa đơn bị mờ. Bạn thiếu 2 lớp nào?', 'Xem Rules bài 12.', '(1) Thiếu validate nghiệp vụ trong code (trọng lượng không thể âm). (2) Thiếu lối thoát (`status: "cannot_extract"`) để model không bị ép bịa giá trị khi ảnh mờ.'),
    (2, 'REFLECTION', 'Khi nào không thể dùng `structured outputs` cùng một tính năng API khác trong Claude?', 'Xem câu cuối mục Rules.', 'Citations (trích dẫn gốc của API) không thể kết hợp chung với structured outputs trong cùng một lượt gọi.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l60 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t13-role-persona', '#prompt-engineering-t13', 60, 14,
        '13 · Role & Persona prompting: Đổi giọng văn rất tốt, nhưng KHÔNG tự thêm kiến thức',
        'Case bảo hiểm sức khỏe tăng CSAT 3.6 → 4.4, khác biệt giữa vai trò cụ thể kèm người đọc vs nhãn chung chung "You are an expert", và nguyên tắc tách persona khỏi policy.',
        20,
        'Viết persona cụ thể gồm công việc, người đọc, giọng văn và ranh giới không bao giờ vượt qua — không trông mong chức danh làm câu trả lời đúng hơn.',
        'Nhãn sáo rỗng *"You are an expert"* chỉ làm văn phong trang trọng, dài dòng hơn và **tăng sự tự tin quá mức**, hầu như không làm câu trả lời chính xác hơn.',
        '**Vai trò (`Role / Persona`)** trong `system prompt` định hình **góc nhìn, từ vựng và giọng văn** cho đúng người đọc — nó **không hề thêm kiến thức mới** (kiến thức vẫn phải đến từ context/RAG).',
        'Giống như **diễn viên mặc đúng bộ đồng phục nhân viên tư vấn**: bộ đồng phục giúp thái độ ấm áp, nói dễ hiểu đúng đối tượng bệnh nhân lo lắng (`CSAT 3.6 → 4.4`), nhưng diễn viên vẫn cần **tờ kịch bản thông tin đúng** để không bịa chính sách!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Chatbot bảo hiểm sức khỏe dùng câu *"You are a helpful assistant"* khiến hội viên thấy lạnh lùng, đầy thuật ngữ khó hiểu. Khi viết **`persona brief` cụ thể** (*chuyên viên tư vấn quyền lợi, ngôn ngữ bình dân lớp 7, đồng cảm khi bị từ chối bồi thường, luôn đưa số tổng đài*): **điểm hài lòng CSAT vọt từ `3.6` lên `4.4`** — dù độ chính xác không hề thay đổi!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
- **Nhãn chung chung (*"You are an expert"*):** giọng văn: cải thiện rất ít (trang trọng, dài dòng hơn); độ chính xác: **gần như bằng 0**, lại thêm **tự tin thái quá (`overconfidence`)**!
- **Để persona làm mềm luật bảo mật:** nhập vai quá nhiệt tình dẫn tới vượt rào chính sách (`role-play past policy`).

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì vai trò điều khiển **phong cách viết và thứ được nhấn mạnh**, không bổ sung dữ kiện thật vào trọng số mô hình.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung câu nói *"Bạn là nhà khoa học dữ liệu"* (yếu) so với ***"Bạn là trưởng nhóm phân tích giải thích nguyên nhân rời bỏ khách hàng cho hội đồng quản trị không chuyên kỹ thuật đang cân nhắc quyết định ngân sách"*** (rất mạnh!).

> **Giới hạn của phép ẩn dụ:** Dù đóng vai gì, **persona và policy phải tách biệt nhau** — giọng văn thân thiện không bao giờ được làm mờ các giới hạn an toàn như *"không tư vấn y khoa"*.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- **Specific role (`audience + context`):** **Giọng văn = thắng lớn** (khớp người đọc); **Độ chính xác = tăng nhẹ** (chọn đúng góc độ cần nhấn).
- **Generic label (`"You are an expert"`):** Giọng văn = tăng ít; Độ chính xác = **gần như không**.
- **Mẫu Persona chuẩn (trong `system`):**
  - **`<role>`:** Maya, tư vấn viên gói bảo hiểm ở Northwind Health; hội viên thường căng thẳng/bối rối, nhiều người đọc ở mức cơ bản, có người vừa bị từ chối hồ sơ.
  - **`<voice>`:** từ ngữ bình dân, câu ngắn, không dùng thuật ngữ khi chưa giải thích 1 dòng; ấm áp nhưng đi thẳng vào bước tiếp theo.
  - **`<boundaries>`:** không tư vấn y khoa hay hứa hẹn kết quả bồi thường; ca khiếu nại/khẩn cấp mời gọi đường dây 24/7 — **luật áp dụng bất kể người dùng hỏi gì**.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- **Nên dùng khi:** bot hướng tới khách hàng cần giọng thương hiệu nhất quán; giải thích cùng 1 chủ đề cho nhiều đối tượng khác nhau; mô phỏng (phỏng vấn, đàm phán, nghiên cứu người dùng).
- **Nên tránh khi:** hy vọng chức danh làm câu trả lời đúng hơn; persona có nguy cơ khiến model nhập vai vượt rào policy; app đa khách hàng (multi-tenant) nơi 1 giọng không hợp tất cả.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Khi phải dán nguyên cả bộ hồ sơ mua bán sáp nhập (`M&A`) dày **`600k` tokens** vào cửa sổ ngữ cảnh `1M` tokens, đặt tài liệu ở đâu và bắt AI trích câu gốc thế nào để giảm thời gian kiểm duyệt từ `6` phút xuống dưới `1` phút? Mời sang bài **14 · Long-context prompting**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Vai trò cụ thể + người đọc + tình huống = thắng lớn về giọng văn (`CSAT 3.6 → 4.4`)**; bỏ nhãn chung chung `"You are an expert"`.
- **Tách riêng `<voice>` và `<boundaries>`** — sự thật vẫn phải đến từ context/RAG.
$md$,
        E'- Case bảo hiểm: persona cụ thể + ngôn ngữ đơn giản nâng CSAT 3.6 → 4.4 dù accuracy không đổi.\n- "You are an expert" chỉ làm văn dài dòng/tự tin quá mức, KHÔNG tăng độ chính xác; luôn nêu rõ công việc, người đọc và bối cảnh.\n- Tách riêng persona và policy (<role>, <voice>, <boundaries>); dữ kiện thật vẫn phải lấy từ context/RAG.',
        'Khi đưa hàng trăm nghìn token tài liệu thẳng vào prompt (lên tới 1M token), thứ tự đặt tài liệu và yêu cầu trích dẫn gốc quyết định cả độ chính xác lẫn tốc độ review.',
        '{"lanes":["01 / Specific role + audience + context","EX / Generic label"],"nodes":["Specific role → Tone: large win","Generic label → Overconfidence"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'output-context-grounding'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c60 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l60, (VALUES
        ('PE-13-1', 'Specific persona vs generic label', 'Persona cụ thể vs nhãn chung chung', 'Mô tả rõ công việc + người đọc + bối cảnh thay vì chỉ ghi "You are an expert".', 'Persona chỉ đổi giọng văn và góc nhấn mạnh, không thêm tri thức mới.', 'Bot chăm sóc khách hàng, giải thích đa đối tượng, mô phỏng.', 'Tách bạch <role>, <voice> và <boundaries>.', 'Kỳ vọng chức danh "chuyên gia" tự làm tăng độ chính xác dữ kiện.', 1),
        ('PE-13-2', 'Persona–policy separation', 'Tách biệt Persona khỏi Chính sách', 'Giữ quy tắc an toàn và điều khoản leo thang tách riêng khỏi giọng văn thân thiện.', 'Tránh việc nhập vai quá nhiệt tình làm mềm hoặc vượt rào chính sách.', 'Mọi chatbot đối thoại trực tiếp với khách hàng.', 'Đưa rõ điều cấm và số hỗ trợ khẩn cấp trong thẻ <boundaries>.', 'Cho phép persona chiều khách bất kể quy tắc công ty.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l60, (VALUES
    (1, 'REFLECTION', 'Đội bạn muốn bot trả lời chính xác hơn các câu hỏi thuế nên thêm dòng "Bạn là chuyên gia thuế hàng đầu thế giới với 30 năm kinh nghiệm". Có giải quyết được lỗi sai số liệu không?', 'Xem Rules bài 13.', 'Không. Persona giúp phong cách/khung giải thích tốt hơn nhưng không thêm kiến thức hay dữ liệu mới; phải nạp nguồn bằng RAG/context.'),
    (2, 'DEBUGGING', 'Vì persona quá "nhiệt tình chiều khách", bot lại đồng ý tư vấn y khoa ngoài phạm vi cho phép. Cách tổ chức prompt nào tránh lỗi này?', 'Xem <boundaries> bài 13.', 'Tách riêng persona (<voice>) và chính sách an toàn (<boundaries>), ghi rõ ranh giới áp dụng bất kể người dùng hỏi gì — đồng thời khóa các hành động nhạy cảm trong code.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l61 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t14-long-context', '#prompt-engineering-t14', 61, 15,
        '14 · Long-context prompting: Đặt tài liệu lên đầu, câu hỏi cuối & trích dẫn trước khi trả lời',
        'Case M&A 600k tokens nâng độ chính xác 81% → 93% và cắt thời gian kiểm duyệt 6 phút → <1 phút, tiến hóa lost-in-the-middle 2023 → 2026 và tiêu chí chọn Long context vs Retrieval.',
        20,
        'Bố trí đúng prompt ngữ cảnh dài (system → documents → instructions quotes-first → question) và biết khi nào nên dùng long context thay vì RAG.',
        'Một nhóm tư vấn M&A nhét `40` tài liệu phòng dữ liệu (`600k` tokens) dưới câu hỏi — reviewer mất tới `6` phút để tìm kiểm chứng cho từng nhận định và độ chính xác chỉ đạt `81%`.',
        'Với cửa sổ ngữ cảnh tới `1M` tokens, **vị trí và cấu trúc vẫn rất quan trọng**: đặt **tài liệu dài lên TRÊN**, hướng dẫn và câu hỏi đặt **CUỐI**, và bắt AI **trích `<quotes>` trước khi viết `<answer>`**.',
        'Giống như **đọc sách trước rồi mới đọc câu hỏi kiểm tra ở cuối trang**: bạn đánh dấu lại các câu bằng chứng nguyên văn (`<quotes>`) rồi chỉ viết đáp án dựa trên chính những dòng đã gạch chân đó!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Một đội tư vấn `M&A` nạp `40` tài liệu (`600k` tokens) mỗi thương vụ. Chỉ bằng việc **chuyển tài liệu lên TRÊN chỉ dẫn** và yêu cầu xuất **`<quotes>` trước từng phát hiện**: **độ chính xác được reviewer xác minh tăng từ `81%` lên `93%`**, còn **thời gian kiểm tra mỗi phát hiện giảm từ `6` phút xuống dưới `1` phút**!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Đặt câu hỏi trước đống tài liệu 500k tokens:** làm giảm tới **`30%`** chất lượng câu trả lời (theo báo cáo của Anthropic).
2. **Dữ liệu bị chìm giữa các đoạn gần giống nhau:** dù hiệu ứng *lost in the middle* đã giảm mạnh (`~70%` năm 2023 → gần `100%` minh họa năm 2026), recall vẫn có thể tụt với chi tiết chôn trong nhiều văn bản na ná nhau.
3. **Ngữ cảnh dài không miễn phí:** tốn tiền input và tăng thời gian phản hồi ký tự đầu tiên (`TTFT`), đồng thời **tăng bề mặt tiêm lệnh (`injection surface`)**.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì cách tổ chức `documents → instructions → question` giúp mô hình đọc xuyên suốt toàn bộ kho dữ liệu trước khi khóa tiêu chí trích xuất `<quotes>` ở cuối, đồng thời giúp người duyệt kiểm chứng ngay trong vài giây.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung trao tập hồ sơ thẩm định dày 500 trang cho luật sư: đưa tập tài liệu trước, đặt tờ câu hỏi ghi rõ *"hãy chép nguyên câu bằng chứng kèm số tài liệu rồi mới kết luận"* ngay ở mặt trên cùng trước khi anh ta viết báo cáo!

> **Giới hạn của phép ẩn dụ:** Nhớ **test bằng dữ kiện cài cắm (`planted facts`)** ở nhiều độ sâu khác nhau trong ngữ cảnh nếu bạn dùng tài liệu dài chứa nhiều đoạn na ná nhau.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Bố cục chuẩn từ trên xuống dưới:**
1. **`system`:** vai trò và luật cố định.
2. **`<documents>`:** `20k–500k` tokens đặt ở **trên**, mỗi tài liệu bọc `<document>` kèm `<source>` và ngày tháng (`date`).
3. **`instructions`:** yêu cầu **trích `<quotes>` trước, sau đó mới trả lời**.
4. **`question`:** đặt ở **cuối cùng**.
5. **Đầu ra:** `<quotes>` (chép nguyên câu + chỉ số tài liệu) → **`<answer>`** (chỉ từ các câu quotes đó).

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)

| Nên dùng Long context khi | Ưu tiên Retrieval (RAG) khi |
| --- | --- |
| Suy luận **nguyên tài liệu**: hợp đồng, codebase, transcript | Kho **lớn hoặc đang tăng trưởng** (rẻ và nhanh hơn) |
| Kho **nhỏ hay thay đổi** (khỏi tốn công rebuild index) | Chat **nhạy cảm độ trễ** (`TTFT` tăng theo input) |
| So sánh chéo nhiều tài liệu nơi cắt chunk làm vỡ ngữ cảnh | Tài liệu **không tin cậy** (nhiều chữ = tăng diện tích bị injection) |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Khi kho lên lớn hơn vài chục tài liệu, bạn phải chuyển sang RAG — và **prompt cho RAG có những quy tắc riêng để ép trích dẫn gốc và đường `"not found"`** ở bài **15 · RAG prompts and citations**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **`system → <documents> (lên đầu, có source + date) → instructions (quotes trước) → question (cuối)`**.
- Dùng `quotes-first` để tăng độ chính xác (`81% → 93%`) và rút thời gian kiểm tra (`6p → <1p`).
$md$,
        E'- Case M&A 600k tokens: đặt docs trên instructions + yêu cầu <quotes> trước tăng accuracy 81% → 93%, giảm thời gian check từ 6p xuống <1p.\n- Thứ tự chuẩn: system → <documents> (kèm source & date) → instructions (quotes trước) → question cuối (tốt hơn tới 30%).\n- Long context cho suy luận nguyên file/kho nhỏ hay đổi; RAG cho kho lớn, chat nhạy độ trễ và tài liệu không tin cậy.',
        'Khi kho vượt ngưỡng long context và dùng RAG, ta cần mẫu prompt chuyên dụng tận dụng native citations và đường "not found" chuẩn.',
        '{"lanes":["01 / Prompt layout, top to bottom"],"nodes":["system","<documents> (20k–500k tok, top)","instructions (quotes first)","question (last)","<quotes>","<answer>"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'output-context-grounding'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c61 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l61, (VALUES
        ('PE-14-1', 'Docs-top, question-last + quotes-first', 'Tài liệu trên, câu hỏi dưới, trích dẫn trước', 'Đặt tài liệu 20k–500k token phía trên hướng dẫn và câu hỏi; trích <quotes> trước khi viết <answer>.', 'Anthropic ghi nhận tốt hơn tới 30% và giúp người duyệt kiểm chứng cực nhanh.', 'Khi nạp hợp đồng, codebase hoặc transcript lớn.', 'Bọc <document> kèm metadata nguồn + ngày và test với planted facts.', 'Đặt câu hỏi ở dòng đầu trên 500k token tài liệu.', 1),
        ('PE-14-2', 'Long context vs Retrieval trade-off', 'Đánh đổi Ngữ cảnh dài vs Truy xuất RAG', 'Long context hợp phân tích nguyên tài liệu và kho nhỏ hay đổi; RAG hợp kho lớn, nhạy độ trễ TTFT và tài liệu lạ.', 'Đưa quá nhiều văn bản thừa làm tăng chi phí, độ trễ và diện tích prompt injection.', 'Khi quyết định kiến trúc cho bộ tài liệu lớn.', 'Kiểm thử dữ kiện cài cắm ở nhiều độ sâu nếu dùng long context.', 'Nhét cả kho hàng nghìn tài liệu không tin cậy thẳng vào context.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l61, (VALUES
    (1, 'REFLECTION', 'Tại sao dán 500k token tài liệu không đáng tin cậy vào long context lại rủi ro hơn dùng RAG lấy đúng 5 đoạn nhỏ?', 'Xem mục Prefer retrieval for.', 'Nhiều văn bản hơn đồng nghĩa tăng bề mặt tấn công tiêm lệnh gián tiếp (injection surface), đồng thời tăng độ trễ TTFT và chi phí input mỗi lượt.'),
    (2, 'PREDICTION', 'Trong bố cục long-context chuẩn, bạn đặt `<question>` ở ngay dưới `system` hay ở cuối cùng sau `<documents>`?', 'Nhớ báo cáo tăng tới 30%.', 'Đặt ở cuối cùng sau `<documents>` và `<instructions>`, đồng thời yêu cầu trích `<quotes>` trước khi sinh `<answer>`.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l62 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t15-rag-prompts-citations', '#prompt-engineering-t15', 62, 16,
        '15 · RAG prompts & Citations: Trích dẫn gốc nguyên văn và câu từ chối chuẩn xác',
        'Case trợ lý chính sách HR (12.000 nhân viên) giảm leo thang 30% → 11% và nhận định thiếu căn cứ 9% → 1.5%, bảng ánh xạ 4 lỗi → cách sửa prompt và API native citations.',
        20,
        'Cấu hình đúng RAG prompt với native citations (citations: {enabled: true}), câu "not found" chuẩn đo được và giữ tài liệu ở lượt user chứ không đặt vào system.',
        'Một trợ lý chính sách nhân sự cho công ty `12.000` người khiến nhân viên không kiểm chứng nổi câu trả lời nên chuyển **`30%`** cuộc chat sang người thật và **`9%`** phát ngôn thiếu căn cứ!',
        'Prompt cho RAG biến các đoạn chunk tìm được thành câu trả lời **bám sát 100% tài liệu**, có **trích dẫn gốc (`native citations`) trả nguyên văn chữ** và câu trả lời **`"not found"` cố định** để đo lường.',
        'Giống như giao vụ tra cứu nội quy công ty cho thực tập viên: dặn rõ *"chỉ đọc đúng 5 tờ photocopy anh đưa ở đây (`user turn`), trích nguyên văn dòng điều khoản có số tờ và ngày ban hành, không thấy thì trả lời đúng câu: Không có trong sổ tay, vui lòng liên hệ phòng Nhân sự"*.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Trợ lý chính sách HR cho **`12.000`** nhân viên tra trên `900` trang sổ tay. Khi bật **trích dẫn gốc (`native citations`)** + **đường `"not in the handbook"`**: lượt chuyển sang người thật giảm từ **`30%` xuống `11%`**, và nhận định không có căn cứ giảm từ **`9%` xuống `1.5%`**!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu thiếu ràng buộc chặt trong RAG prompt: AI trả lời từ trí nhớ huấn luyện, trích nhầm chunk, trộn lẫn chính sách cũ với chính sách mới, hoặc viết dài dòng lan man.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì không có metadata `id`, `title`, `date` và không dùng `native citations`, mô hình phải tự đánh số nguồn bằng tay nên rất dễ lệch. Đồng thời nếu đặt dữ liệu truy xuất vào `system prompt` sẽ phá vỡ thứ bậc tin cậy!

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung **dấu bút dạ quang (`native citations`)**: thay vì để học sinh tự chép lại số trang dễ sai, API tự bôi sáng nguyên văn câu chữ gốc kèm tên tài liệu — nên **không thể trỏ vào câu trích dẫn tự bịa**!

> **Giới hạn của phép ẩn dụ:** Nhắc lại từ bài 12 — **`native citations` không kết hợp chung với `structured outputs`** trong cùng lượt gọi.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- **5 quy tắc vàng của RAG prompt:**
  1. Gắn cho mỗi chunk **`id`, `title` và `date`** (kiểm tra được & phân giải bản mới hơn).
  2. Nêu thẳng quy tắc: **chỉ trả lời từ tài liệu đã cung cấp; nếu mâu thuẫn thì nói rõ ra**.
  3. Định nghĩa đường **`"not found"` với câu chữ cố định chính xác** để dễ đo lường và định tuyến.
  4. Ưu tiên **API `native citations`** (`citations: {enabled: true}` trên các khối document): văn bản trích dẫn được trả nguyên văn.
  5. **Đặt nội dung truy xuất ở lượt `user`, TUYỆT ĐỐI không đặt trong `system`** — vì nó là dữ liệu không đáng tin cậy.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Bảng sửa nhanh (`Failure → prompt fix`):**

| Lỗi thường gặp | Cách sửa trong prompt |
| --- | --- |
| Trả lời từ **trí nhớ mô hình** | *"Chỉ dùng tài liệu đã cấp"* + đường `"not found"` có đo lường |
| **Trích nhầm** chunk | Dùng **`native citations`** hoặc `quote-then-answer` kèm ID |
| Lấy cả chính sách **cũ lẫn mới** | Thêm **`date` trong metadata** + *"ưu tiên bản mới nhất"* |
| Câu trả lời **dài dòng độn chữ** | Đặt giới hạn độ dài + *"đưa câu trả lời lên đầu (`lead with the answer`)"* |

**Cấu trúc gọi `native citations`:**
`docs = [{type: "document", title, citations: {enabled: true}, source: {type: "text", media_type: "text/plain", data: chunk_text}}]` kèm `system`: *"chỉ trả lời từ tài liệu đã cấp; nếu không có thì trả lời chính xác: `Not in the handbook. Please contact ...`"*.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Trích dẫn là một lớp quan trọng, nhưng để **kéo tỷ lệ bịa đặt xuống gần mức thấp nhất có thể**, ta cần xếp chồng **5 lớp phòng thủ** — hãy sang bài **16 · Giảm bịa đặt (`Reducing hallucinations`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Gắn **`id + title + date`**, dùng **`native citations`**, định nghĩa câu **`"not found"` chính xác**, và luôn đặt tài liệu ở **`user turn`** (không bao giờ ở `system`).
$md$,
        E'- Case HR 12k nhân viên: native citations + câu "not in the handbook" cố định giảm leo thang 30% → 11% và lỗi thiếu căn cứ 9% → 1.5%.\n- Gắn id/title/date; chỉ dùng tài liệu đã cấp; nêu mâu thuẫn & ưu tiên mới nhất; đặt tài liệu ở USER turn.\n- Bật native citations (citations: {enabled: true}) để không thể chỉ vào câu trích tự bịa.',
        'Để kéo tỷ lệ nhận định vô căn cứ xuống sát 0%, bài 16 trình bày mô hình xếp chồng 5 lớp phòng thủ chống bịa đặt.',
        '{"lanes":["01 / Retrieve","02 / Prompt assembler","03 / Generate and check"],"nodes":["User query","Retriever (hybrid + rerank)","top 5–20 chunks","grounding rules","<document> blocks + ids","not found path","LLM answer + citations","Citation check"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'output-context-grounding'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c62 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l62, (VALUES
        ('PE-15-1', 'Native citations API', 'Trích dẫn gốc (Native citations)', 'Bật citations: {enabled: true} trên document blocks để API trả nguyên văn đoạn nguồn được trích.', 'Loại bỏ khả năng mô hình tự bịa ra câu trích dẫn không có thật.', 'Hỏi đáp tài liệu nội bộ, chính sách HR, pháp lý.', 'Kèm id, title, date và đặt document blocks ở lượt user.', 'Nhét tài liệu truy xuất vào system prompt.', 1),
        ('PE-15-2', 'Fixed not-found path & recency', 'Đường từ chối cố định & ưu tiên bản mới', 'Dùng đúng một câu "not found" chuẩn để đo/route và kèm date trong metadata để ưu tiên chính sách mới nhất.', 'Ngăn mô hình tự trả lời bằng trí nhớ hoặc trộn chính sách cũ với mới.', 'Mọi trợ lý hỏi đáp kho tài liệu sống.', 'Đo tỷ lệ từ chối định kỳ và thêm luật "nêu rõ nếu tài liệu mâu thuẫn".', 'Viết câu từ chối tùy hứng khó tự động phát hiện.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l62, (VALUES
    (1, 'DEBUGGING', 'RAG tìm ra cả chính sách nghỉ phép bản năm 2022 lẫn bản 2026 nên AI trộn lẫn số ngày nghỉ của hai bản. Nên sửa prompt + metadata thế nào?', 'Xem bảng Failure → prompt fix.', 'Thêm trường `date` vào metadata mỗi chunk và bổ sung chỉ dẫn: "nếu tài liệu mâu thuẫn, hãy nêu rõ sự khác biệt và ưu tiên bản mới nhất".'),
    (2, 'REFLECTION', 'Tại sao câu trả lời "không tìm thấy" nên dùng một cụm từ cố định chính xác thay vì viết tùy hứng?', 'Nghĩ tới đo lường và định tuyến.', 'Để code dễ phát hiện, đo lường chính xác tỷ lệ từ chối (abstention rate) và định tuyến người dùng sang đúng kênh hỗ trợ.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l63 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t16-reducing-hallucinations', '#prompt-engineering-t16', 63, 17,
        '16 · Giảm bịa đặt (Reducing hallucinations): Xếp chồng 5 lớp phòng thủ từ 18% xuống 2.5%',
        'Case dược phẩm giảm nhận định thiếu căn cứ 7.5% → 0.6%, 5 lớp phòng thủ xếp chồng (ground → permit unknown → quote first → cite → verify/retract), bảng nguyên nhân→biện pháp và theo dõi abstention rate.',
        20,
        'Xây được hàng rào đa lớp kéo giảm bịa đặt và biết theo dõi song song độ chính xác với tỷ lệ từ chối (abstention rate).',
        'Trong ngành dược phẩm hay tài chính, chỉ một con số tự bịa nghe tự tin cũng đủ gây hậu quả nghiêm trọng — nhưng không một câu dặn đơn lẻ nào có thể xóa sạch bịa đặt về 0.',
        '**Bịa đặt (`Hallucination`)** là những khẳng định nghe rất tự tin nhưng **không có trong đầu vào lẫn sự thật**. Cách giảm hiệu quả nhất là **xếp chồng 5 lớp phòng thủ** thay vì trông cậy vào một mẹo duy nhất.',
        'Giống như **hệ thống lọc nước 5 lõi**: lõi 1 lọc cát thô (`ground in sources`), lõi 2 mở đường xả (`allow "I don''t know"`), lõi 3 soi mẫu gốc (`quote first`), lõi 4 gắn nhãn kiểm định (`cite`), lõi 5 xét nghiệm lại rút bỏ giọt không đạt (`verify & retract`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Đội thông tin y khoa của hãng dược soạn câu trả lời cho bác sĩ từ `3.000` tài liệu sản phẩm. Khi thêm bước **trích câu gốc trước**, lối thoát **`"insufficient evidence"`** và **prompt kiểm chứng rút bỏ câu không nguồn**: tỷ lệ phát ngôn không có căn cứ giảm từ **`7.5%` xuống `0.6%`** qua `1.000` câu duyệt bởi dược sĩ!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Không thể prompt cho bịa đặt xuống đúng `0`, nhưng nếu bỏ lỡ từng lớp phòng thủ (hoặc không theo dõi **tỷ lệ từ chối `abstention rate`**):
- Tỷ lệ từ chối tăng vọt → prompt chỉ trở nên *nhát hơn*, **không hề thông minh hơn**.
- Tỷ lệ từ chối tụt về `0` → mô hình gần như chắc chắn **đang đoán mò trở lại**!

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bịa đặt có 4 nguyên nhân gốc rõ ràng — mỗi nguyên nhân cần đúng một đối sách riêng (xem bảng dưới).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung biên tập viên tòa soạn chạy **lượt rà thứ hai (`verifier pass`)**: cầm bút đỏ gạch đi từng câu trong bản nháp mà **không tìm thấy câu gốc tương ứng trong tài liệu**; gạch xong mà tờ giấy trắng trơn thì ghi đúng một dòng: **`Insufficient evidence`**.

> **Giới hạn của phép ẩn dụ:** Mọi lớp phòng thủ đều đánh đổi độ trễ và chi phí — đặc biệt là lượt `verify in a second pass`; hãy cân nhắc theo mức rủi ro của từng sản phẩm.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**5 lớp phòng thủ xếp chồng (tỷ lệ nhận định thiếu căn cứ minh họa sau mỗi lớp):**
1. **Bám nguồn ngữ cảnh (`Ground in sources`, không dùng trí nhớ):** còn **`18%`**.
2. **Cho phép nói `"I don't know"` (`not-found path`):** còn **`12%`**.
3. **Trích dẫn nguyên văn trước khi trả lời (`Quote before answering`):** còn **`8%`**.
4. **Trích dẫn mọi nhận định (`Cite every claim` — native/ID):** còn **`5%`**.
5. **Kiểm chứng lượt 2 & rút bỏ câu thiếu nguồn (`Verify in a second pass`):** còn **`2.5%`** (nếu không còn câu nào → **`Insufficient evidence`**).

*(Thêm 2 kỹ thuật bổ trợ: dùng **`enum/schema`** giới hạn không gian bịa đặt; và bảo agent **đọc file/gọi tool trước** khi nhận xét về chúng.)*

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Bảng `Nguyên nhân → Triệu chứng → Biện pháp`:**

| Nguyên nhân | Triệu chứng | Biện pháp đối phó |
| --- | --- | --- |
| Thiếu ngữ cảnh | Sự kiện nghe hợp lý, sai con số | Truy xuất hoặc dán nguồn vào context |
| Áp lực phải trả lời | Tự bịa thay vì từ chối | Thêm đầu ra rõ ràng `"insufficient evidence"` |
| Sinh văn bản quá dài | Trôi dạt sai ở đoạn cuối | Quote-first, chia mục ngắn, verify pass |
| Câu hỏi dẫn dắt sai | Hùa theo tiền đề sai | Thêm *"sửa lại tiền đề nếu nó sai"* |

**Mẫu `Verifier prompt`:** yêu cầu với từng câu trong `<draft>`, tìm câu gốc hỗ trợ trong `<documents>`: thấy thì giữ lại + gắn `[doc_index]`; không thấy thì **xóa bỏ**; trả kết quả trong `<final>`, nếu trống thì ghi **`Insufficient evidence`**.

**Mẹo sản xuất:** Luôn theo dõi **`abstention rate` cạnh `accuracy`**!

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Mọi nguyên tắc chống bịa đặt trên đều dùng được cho chữ — nhưng với **ảnh chụp màn hình, hóa đơn scan, biểu đồ hay ảnh hiện trường mái nhà hư hỏng**, còn những luật riêng nào để giảm bịa thị giác? Mời sang bài **17 · Image & multimodal prompts**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Xếp chồng 5 lớp:** `Ground (18%) → Permit IDK (12%) → Quote first (8%) → Cite (5%) → Verify & retract (2.5%)`.
- **Luôn đo `abstention rate` song song `accuracy`** để biết mô hình khôn lên hay chỉ nhát hơn / đoán bừa lại.
$md$,
        E'- Case dược phẩm: quote-first + "insufficient evidence" + verifier rút câu vô căn cứ giảm 7.5% → 0.6%.\n- 5 lớp xếp chồng (minh họa): Ground (18%) → Permit IDK (12%) → Quote first (8%) → Cite (5%) → Verify/retract (2.5%).\n- Luôn theo dõi abstention rate cạnh accuracy: tăng quá cao = chỉ nhát hơn; rơi về 0 = đang đoán mò.',
        'Các nguyên tắc mô tả trước rồi mới phân tích cũng áp dụng trực tiếp cho ảnh và PDF trực quan ở bài 17: Image & multimodal prompts.',
        '{"lanes":["01 / Stacked defenses"],"nodes":["Ground (18%)","Permit I don''t know (12%)","Quote before answering (8%)","Cite every claim (5%)","Verify second pass (2.5%)","Insufficient evidence"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'output-context-grounding'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c63 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l63, (VALUES
        ('PE-16-1', 'Five stacked grounding layers', '5 lớp phòng thủ chống bịa đặt', 'Ground in sources → Allow "I don''t know" → Quote first → Cite every claim → Verify & retract unsupported sentences.', 'Không một câu dặn đơn lẻ nào xóa sạch hallucination.', 'Hệ thống y tế, pháp lý, tài chính, CSKH.', 'Càng rủi ro cao càng bật thêm lớp (kèm verifier pass).', 'Tin rằng chỉ cần dặn "do not hallucinate" là đủ.', 1),
        ('PE-16-2', 'Abstention rate monitoring', 'Theo dõi tỷ lệ từ chối cạnh độ chính xác', 'Đo song song tỷ lệ "insufficient evidence" và accuracy sau mỗi lần đổi prompt.', 'Abstention tăng = mô hình quá rụt rè; về 0 = mô hình đang đoán lại.', 'Bắt buộc trong đánh giá chất lượng chống bịa đặt.', 'Đưa cả câu hỏi không có đáp án vào eval.', 'Chỉ nhìn điểm từ chối tăng mà tưởng độ chính xác đã tăng.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l63, (VALUES
    (1, 'DEBUGGING', 'Sau khi sửa prompt, tỷ lệ trả lời "Insufficient evidence" giảm từ 12% xuống còn 0%. Bạn có nên ăn mừng ngay không?', 'Xem Production tip bài 16.', 'Không! Khi abstention rate rơi về 0%, khả năng cao là mô hình đã quay lại đoán mò khi thiếu bằng chứng. Phải đo lại song song accuracy và faithfulness trên cả các ca không có đáp án.'),
    (2, 'REFLECTION', 'Người dùng đặt câu hỏi dẫn dắt sai: "Theo chính sách, phí phạt hủy gói miễn phí phải không?" (thực tế có phí 10%). Cần thêm câu nào trong prompt?', 'Xem dòng cuối bảng Cause → countermeasure.', 'Thêm chỉ dẫn: "nếu câu hỏi chứa tiền đề sai so với tài liệu, hãy chỉnh lại tiền đề đó thay vì hùa theo".')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l64 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t17-multimodal-prompts', '#prompt-engineering-t17', 64, 18,
        '17 · Image & multimodal prompts: Mô tả trước, đánh giá sau & xử lý vùng mờ',
        'Case bảo hiểm nhà tăng đồng thuận với giám định viên 68% → 87%, quy trình tiền xử lý (Resize ~1.500px, Crop, Label), yêu cầu ghi [illegible] thay vì đoán và điểm mạnh/yếu của vision.',
        20,
        'Tối ưu prompt đa phương thức bằng tiền xử lý ảnh đúng kích thước/vùng cắt, dán nhãn từng ảnh, yêu cầu mô tả trước khi chấm điểm và dùng [illegible] khi mờ.',
        'Đưa ảnh gốc quá lớn hoặc chưa cắt vào vùng cần xem rồi bắt AI chấm điểm ngay khiến nó đọc nhầm chữ số nhỏ (**visual hallucination**) và đoán bừa cả chỗ ảnh bị lóa/mờ.',
        'Prompt đa phương thức (**image & multimodal**) đặt **ảnh đã tiền xử lý + dán nhãn lên trước câu hỏi**, bắt mô hình **mô tả / phiên âm trước rồi mới phân tích**, và ghi **`[illegible]` / `[unclear]`** ở chỗ không nhìn rõ.',
        'Giống như gửi ảnh chụp hiện trường mái nhà bị dột cho thợ giám định: bạn **zoom/cắt đúng phần mái** (`Crop`), dán nhãn *"Ảnh 1: mặt Bắc"*, *"Ảnh 2: mặt Nam"*, nhờ thợ **tả những chỗ nhìn thấy trước** rồi mới chấm mức độ hư hại `1–5` — chỗ nào tối quá thì ghi *"không rõ"* chứ đừng đoán!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Một hãng bảo hiểm tài sản đánh giá hư hại mái nhà từ ảnh khách gửi. Khi **cắt đúng vùng mái nhà** và yêu cầu **mô tả hư hại trên từng ảnh đã dán nhãn TRƯỚC khi chấm mức độ nghiêm trọng**: mức đồng thuận với giám định viên thực địa vọt từ **`68%` lên `87%`**, và **`35%`** hồ sơ đi thẳng sang bước chi trả!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Chữ nhỏ trên ảnh quá lớn:** bị nén vỡ mất chi tiết.
2. **Đọc nhầm con số / bịa thị giác (`visual hallucinations`)** khi nhảy thẳng vào kết luận mà không mô tả trước.
3. **Bắt mô hình vision đếm hoặc đo chính xác** → rất dễ lệch!

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì mô hình thị giác hoạt động rất giỏi với bố cục trực quan (`screenshots, charts, forms, photos`), nhưng độ phân giải vùng quan trọng và việc tách bước *nhìn/đọc* khỏi bước *suy đoán* quyết định trực tiếp độ chính xác.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung nhờ người thân đọc giúp hóa đơn chụp từ xa: đưa cả bức ảnh bàn ăn rộng mênh mông thì dễ đọc nhầm số `8` thành số `3`; **chụp cận cảnh đúng tờ hóa đơn** (`Crop`), đặt câu hỏi ngay dưới ảnh và dặn *"số nào nhòe thì ghi `[không đọc được]`"* là chuẩn ngay!

> **Giới hạn của phép ẩn dụ:** Với tài liệu PDF, đừng chuyển thành ảnh rời — hãy gửi dạng **`document blocks`** để mô hình nhận được **cả văn bản lẫn bố cục hình ảnh cùng lúc**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Tiền xử lý (`Preprocess`):**
- **`Resize`:** cạnh dài khoảng **`~1.500 px`**.
- **`Crop`:** zoom cắt đúng vùng quan trọng.
- **`Label`:** dán nhãn từng ảnh rõ ràng, vd **`"Image 1: invoice page 2"`**.

**Thứ tự trong 1 lượt `user`:**
`Text label 1 → Image 1 → Text label 2 → Image 2 → Text prompt (describe, extract, then judge)`.

**Ví dụ đánh giá mái nhà (`Roof assessment`):**
- Mã hóa base64 JPEG cho từng ảnh; ghép nhãn *"Image 1: roof, north side"* + ảnh + nhãn *"Image 2: roof, south side"* + ảnh.
- Nhiệm vụ: mô tả hư hại nhìn thấy cho từng ảnh trong `<observations>` trước → rồi mới chấm điểm mức độ nghiêm trọng tổng thể `1–5` trong `<severity>`; vùng nào không nhìn rõ thì ghi **`[unclear]`**.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- **Rất mạnh ở:** ảnh chụp màn hình, biểu đồ, biểu mẫu, ảnh thực tế **không cần dựng OCR pipeline riêng**, bố cục hỗn hợp nơi vị trí chữ mang ý nghĩa.
- **Yếu ở:** **đếm hoặc đo kích thước chính xác** (hãy kiểm chứng bằng code/tool); **chữ tí hon trong ảnh khổng lồ** (bắt buộc crop trước).

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã xong **Phần III**! Chỉ còn đúng **1 bài cuối cùng (`18 / 18`) của toàn bộ kho 66 bài học**: biến hàng chục chuỗi prompt rải rác trong code thành **file template có kiểm soát phiên bản, `StrictUndefined`, thoát ký tự và log hash** ở bài **18 · Prompt templates & variables**!

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Resize `~1.500px` → Crop vùng quan trọng → Dán nhãn trước từng ảnh → Mô tả/phiên âm trước rồi mới kết luận → Ghi `[illegible]` khi mờ.**
- Dùng `document blocks` cho PDF; **không nhờ vision đếm/đo chính xác** mà không có code kiểm tra.
$md$,
        E'- Case bảo hiểm mái nhà: crop + label + mô tả trước khi chấm điểm giúp đồng thuận giám định viên 68% → 87%.\n- Tiền xử lý: resize cạnh dài ~1.500 px, crop vùng quan trọng, dán nhãn rõ từng ảnh, đặt ảnh TRƯỚC câu hỏi.\n- Luôn yêu cầu mô tả/transcribe trước khi phân tích và ghi [illegible]/[unclear] nếu mờ; PDF gửi dạng document blocks.\n- Vision yếu ở đếm/đo chính xác (hãy dùng code/tool) và chữ quá nhỏ trong ảnh lớn.',
        'Bài cuối cùng của toàn bộ kho 66 bài học gói gọn mọi prompt thành mã nguồn an toàn bằng Prompt templates & variables.',
        '{"lanes":["01 / Preprocess","02 / One user turn, in order"],"nodes":["Resize (~1,500 px)","Crop","Label","Image 1","Image 2","Text prompt (describe, extract, then judge)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'output-context-grounding'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c64 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l64, (VALUES
        ('PE-17-1', 'Describe-before-judge multimodal', 'Mô tả trước, đánh giá sau', 'Yêu cầu model liệt kê quan sát hoặc phiên âm chữ trước khi chấm điểm hay phân tích.', 'Giảm mạnh bịa đặt thị giác như đọc nhầm số.', 'Mọi tác vụ kiểm tra ảnh, hóa đơn, biểu đồ.', 'Thêm nhãn từng ảnh, crop vùng chính và dùng [illegible] khi mờ.', 'Hỏi thẳng điểm 1–5 trên ảnh gốc chưa cắt.', 1),
        ('PE-17-2', 'Vision preprocessing & document blocks', 'Tiền xử lý ảnh & khối PDF document', 'Resize cạnh dài ~1.500 px, crop vùng cần xem, dùng document blocks cho PDF và dùng code khi cần đếm/đo chính xác.', 'Chữ nhỏ trên ảnh lớn bị vỡ chi tiết và vision model yếu khi đếm/đo chính xác.', 'Khi xử lý hóa đơn scan, bảng giá, báo cáo nhiều trang.', 'Kết hợp đọc trực quan với bước tính toán bằng code.', 'Đưa ảnh nguyên trang không cắt và nhờ vision tự đếm 200 dòng.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l64, (VALUES
    (1, 'DEBUGGING', 'Bạn đưa ảnh bảng giá chụp xa có 200 dòng chữ nhỏ vào vision model và nhận kết quả sai số lượng mặt hàng lẫn giá tiền. Nên sửa thế nào?', 'Xem mục Weak at và Preprocess.', 'Crop từng vùng bảng giá quan trọng (cạnh dài ~1.500 px), yêu cầu phiên âm nguyên văn trước khi phân tích, và dùng code tính tổng/đếm thay vì bắt vision tự đếm.'),
    (2, 'REFLECTION', 'Nếu hóa đơn có góc bị mờ không đọc được tổng tiền, nên dặn model làm gì thay vì cố đoán?', 'Xem quy tắc cuối bài 17.', 'Dặn ghi rõ `[illegible]` (hoặc `[unclear]`) để kích hoạt luồng kiểm tra thủ công thay vì đoán mò ra một con số sai.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l65 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'prompt-eng-t18-prompt-templates-variables', '#prompt-engineering-t18', 65, 19,
        '18 · Prompt templates & variables: Quản lý Prompt như mã nguồn thực thụ',
        'Case nền tảng B2B bắt 14 biến lỗi trước khi release trong 1 quý nhờ Jinja StrictUndefined + CI tests, đường ống render fails-loudly 5 bước, autoescape và nên/không nên đặt gì trong template.',
        20,
        'Đưa toàn bộ prompt ra khỏi string literal rải rác trong code vào các file template có quản lý phiên bản, kiểm tra biến nghiêm ngặt (StrictUndefined), escape tự động và ghi log template_id + version + hash.',
        'Một nền tảng B2B để **`60` chuỗi prompt nằm rải rác khắp các dịch vụ**; một lỗi gõ nhầm tên biến đã **âm thầm gửi dữ liệu sản phẩm rỗng suốt một tuần** mà không ai hay biết!',
        'Mẫu prompt (**Prompt template**) tách riêng **phần prompt cố định** khỏi **các biến theo từng request**, được lưu thành file trong Git và render nghiêm ngặt — **mọi cổng kiểm tra đều phải báo lỗi to (`fail loudly`)**.',
        'Giống như **tạo giao diện web bằng file template HTML có tự động escape và kiểm thử**: không ai viết nối chuỗi `<div>` rải rác khắp 60 file backend; bạn giữ riêng file `prompts/triage.j2` (phiên bản `v14`), thiếu biến là **báo lỗi sập ngay lúc test** chứ không in ra trang trắng cho khách xem!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Tình huống thực tế:** Một nền tảng marketing B2B có `60` chuỗi prompt rải rác trong code; một lỗi chính tả tên biến đã **âm thầm gửi chuỗi rỗng suốt 1 tuần**. Khi chuyển sang **Jinja templates với `StrictUndefined`** và **bài test render trong CI**: họ **bắt gọn `14` biến hỏng ngay trước lúc release chỉ trong 1 quý**!

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Thiếu biến âm thầm biến thành `""`:** đầu ra trông vẫn bình thường nên lỗi ẩn cả tuần.
2. **Biến người dùng không được escape hoặc quá dài:** phá vỡ thẻ XML hoặc làm tràn ngân sách token.
3. **Không ghi `template_id`, `version`, `hash`:** khi khách báo lỗi tuần trước, không ai tái hiện nổi đúng prompt đã gửi lúc đó!

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta đối xử với prompt như chuỗi văn bản tạm bợ thay vì **tài sản mã nguồn cần quản lý phiên bản, kiểm thử CI và truy vết**.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung in hàng nghìn thiệp mời theo mẫu: người in tách **bản thiết kế cố định (`triage.j2 v14`)** khỏi **danh sách tên khách (`vars`)**. Máy in kiểm tra: tên nào bỏ trống (`StrictUndefined`) hoặc dài quá 5 dòng (`length caps`) là **bật còi dừng lại ngay**, không bao giờ in ra thiệp ghi *"Kính mời ông/bà [trống]"*!

> **Giới hạn của phép ẩn dụ:** Không nên lạm dụng **kế thừa template quá sâu (`deep template inheritance`)** — nếu một prompt phải lắp qua 5 tầng `extends/include`, chẳng ai đọc được prompt cuối cùng trông thực sự ra sao!

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Đường ống Render 5 bước (mọi cổng đều *fail loudly*):**
1. **`Template file`:** `prompts/triage.j2 · v14` (nằm trong Git).
2. **`Validate vars`:** kiểm tra kiểu dữ liệu, trần độ dài (vd từ chối chuỗi **`> 20.000` ký tự**) và escape.
3. **`Render`:** bật **`StrictUndefined`** — **thiếu biến = ném lỗi ngay**, không bao giờ thành chuỗi rỗng!
4. **`Budget check`:** chạy `count_tokens` kiểm tra dưới giới hạn cho phép.
5. **`Call model`:** ghi log **`template_id + version + hash + input_tokens + vars`** để tái hiện lại được mọi đầu ra.

**Hàm `render` chuẩn (Jinja, không chú thích trong code):**
- Khởi tạo `Environment` với `FileSystemLoader("prompts")`, **`undefined=StrictUndefined`**, **`autoescape=True`** (tự thoát `<` và `&` bên trong biến).
- Hàm `render(name, **vars)`: chặn chuỗi biến vượt `20.000` ký tự, render `{name}.j2`, trả về **văn bản đã render + `12` ký tự hex đầu của `sha256`**.
- Sau đó chạy `count_tokens` và ghi log `template, version, hash, input_tokens`.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)

| NÊN đặt trong template | KHÔNG đặt trong template |
| --- | --- |
| Chỉ dẫn, quy tắc, ví dụ, định dạng đầu ra (phần ổn định) | **Logic nghiệp vụ** (hãy tính sẵn trong code rồi truyền kết quả vào) |
| Khe trống (`slots`) cho input người dùng, tài liệu RAG, cài đặt tenant | **Secrets, API keys** và các ID nội bộ mô hình không cần |
| Đoạn điều kiện nhỏ (vd quy tắc riêng cho gói Enterprise) | **Kế thừa template sâu** (khiến không ai đọc nổi prompt cuối) |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Chúc mừng bạn đã đi trọn **66 / 66 bài học** của kho khóa học AI (4 khóa: `L2c → L3a Roadmap`, `AI Agents`, `RAG`, `Prompt Engineering`)! Kho dữ liệu PostgreSQL này đã sẵn sàng để bạn mở rộng thêm các khóa học AI chuyên sâu tiếp theo (như `Evaluation Pipelines`, `Security & Guardrails`, `Cost & Latency Ops`, `Fine-tuning`, hoặc `Spring AI`).

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Mỗi prompt là 1 file trong Git + `StrictUndefined` + `autoescape=True` + giới hạn độ dài biến + `count_tokens` + log `template_id/version/sha256`.**
- Giữ business logic, secrets và kế thừa sâu **bên ngoài template**.
$md$,
        E'- Case B2B: Jinja StrictUndefined + CI render tests bắt 14 biến hỏng trước release trong 1 quý.\n- Đường ống 5 bước fail loudly: template file (Git) → validate vars (type/length ≤20k/escape) → StrictUndefined render → count_tokens budget check → log template_id + version + sha256.\n- Để trong template: phần ổn định + slots + điều kiện nhỏ; giữ ngoài: business logic, secrets/API keys, kế thừa sâu.',
        'Bạn đã hoàn tất cả 66 bài học của lộ trình AI Engineering từ nguồn roadmap-knowledge-flow.vercel.app; kho dữ liệu đã sẵn sàng để tích hợp Spring AI hoặc thêm các khóa học AI tiếp theo.',
        '{"lanes":["01 / Render pipeline · every gate fails loudly","02 / Inputs"],"nodes":["Template file (v14)","Validate vars","Render (StrictUndefined)","Budget check (count_tokens)","Call model (log id + hash)","Variables"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'prompts-as-code'
    WHERE c.slug = 'production-prompt-engineering'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c65 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l65, (VALUES
        ('PE-18-1', 'StrictUndefined + autoescape templates', 'Template chặt chẽ & tự động thoát ký tự', 'Lưu mỗi prompt 1 file riêng trong Git, dùng StrictUndefined (thiếu biến báo lỗi ngay) và autoescape=True (thoát < và &).', 'Chặn lỗi gửi chuỗi rỗng âm thầm và ngăn biến phá vỡ thẻ XML.', 'Mọi ứng dụng gọi prompt trên production.', 'Thêm test render trong CI, kiểm độ dài biến (≤20k) và count_tokens.', 'Nối string literal rải rác khắp codebase hoặc cho missing var thành chuỗi rỗng.', 1),
        ('PE-18-2', 'Prompt provenance logging', 'Ghi vết phiên bản & hash của prompt', 'Ghi lại template_id, version, 12 ký tự đầu sha256 và input_tokens ở mỗi lượt gọi model.', 'Cho phép tái hiện chính xác mọi đầu ra khi xảy ra sự cố.', 'Vận hành & audit hệ thống AI production.', 'Không đưa secrets hay logic nghiệp vụ vào file template.', 'Lạm dụng kế thừa template nhiều tầng khiến không ai đọc nổi prompt cuối.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l65, (VALUES
    (1, 'DEBUGGING', 'Một lập trình viên đổi tên biến `product_info` thành `product_details` trong code nhưng quên sửa file prompt `.j2`. Cơ chế nào bắt lỗi này ngay thay vì gửi dữ liệu rỗng cả tuần?', 'Xem đường ống render 5 bước.', 'Bật `StrictUndefined` trong Jinja kết hợp bài test render trong CI — thiếu biến sẽ raise exception ngay lập tức thay vì lặng lẽ render ra chuỗi rỗng.'),
    (2, 'REFLECTION', 'Vì sao ta không nên nhét logic tính toán nghiệp vụ phức tạp hoặc `API key` vào trong file template prompt?', 'Xem bảng Put in vs Keep out.', 'Logic nghiệp vụ nên tính sẵn trong code để dễ unit test và giữ template đọc được; còn secrets/API keys không bao giờ được đưa vào prompt vì nguy cơ rò rỉ ra log hoặc model.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;
