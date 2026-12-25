WITH l28 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-overview', '#rag-overview', 28, 1,
        'Tổng quan Hệ Thống RAG Thực Chiến: Toàn cảnh 18 chủ đề từ đọc file đến Agentic RAG',
        'Bản đồ 5 phần của khóa RAG (Foundations, Ingestion & indexing, Retrieval, Generation, Advanced patterns) cùng lưu ý về các chủ đề 19–26 không có trong tệp gốc.',
        15,
        'Nắm cấu trúc 5 phần của một hệ thống RAG sản xuất và hiểu mối quan hệ nhân–quả giữa chất lượng nạp dữ liệu, chất lượng truy xuất và chất lượng câu trả lời.',
        'Nhiều người xây RAG thất bại vì chỉ lo chọn Vector DB nào xịn hoặc chỉnh prompt cho hay, trong khi bỏ qua lỗi đọc PDF, cắt đoạn hỏng, thiếu tìm kiếm từ khóa hay quên phân quyền dữ liệu.',
        'Khóa **RAG Thực Chiến** dẫn bạn đi trọn 18 bước: biến tài liệu thô thành chỉ mục sạch (ngoại tuyến) và biến câu hỏi thành câu trả lời có bằng chứng, có trích dẫn, đúng quyền hạn (trực tuyến).',
        'Giống như vận hành một thư viện hiện đại: nếu khâu nhập sách và đánh mục lục làm ẩu (Phần II), thì dù thủ thư có thông minh tới đâu (Phần IV) cũng không tìm ra đúng trang sách để trả lời độc giả (Phần III).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Khóa **Hệ Thống RAG Thực Chiến** là cẩm nang toàn diện gồm **18 chủ đề chia làm 5 phần** giúp bạn xây dựng hệ thống tìm kiếm và trả lời từ dữ liệu riêng đạt chuẩn chạy thật. Mục tiêu của trang tổng quan là định vị rõ từng mảnh ghép trước khi đi vào chi tiết.

*(Ghi chú nguồn trung thực: mục lục gốc liệt kê 26 chủ đề, nhưng tệp nguồn chỉ chứa **01–18**. Các chủ đề `19 Multimodal & structured data`, `20–21 Evaluation`, `22 Latency & cost`, `23 Freshness & data ops`, `24 Observability`, `25 Security & guardrails`, và `26 Debugging playbook` không nằm trong tệp gốc.)*

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Khi gặp câu trả lời RAG kém, phản xạ sai lầm phổ biến nhất là ngồi sửa prompt liên tục. Thực tế, **chất lượng truy xuất bị chặn trần bởi chất lượng tách văn bản (`parsing`)**, và **chất lượng câu trả lời bị chặn trần bởi những gì bước truy xuất tìm về**.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì RAG là **hai đường ống phối hợp**: lỗi ở khâu đọc PDF hay cắt đoạn sẽ âm thầm đầu độc toàn bộ kho vector mà prompt không bao giờ cứu nổi.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một nhà hàng:
- **Nền tảng (`Phần I`):** hiểu rõ khi nào nên mở nhà hàng riêng (RAG) thay vì nấu sẵn đóng hộp (fine-tuning).
- **Sơ chế & xếp kho (`Phần II`):** rửa sạch rau, cắt miếng vừa ăn, dán nhãn hạn sử dụng và xếp đúng kệ.
- **Lấy đúng nguyên liệu (`Phần III`):** tìm vừa đúng ý khách, không lấy thừa đồ không được phép bán cho bàn đó.
- **Nấu & trình bày (`Phần IV`):** bày món đúng thứ tự và ghi rõ nguồn gốc nguyên liệu.
- **Kỹ thuật nâng cao (`Phần V`):** công thức đặc biệt cho món khó (`Small-to-big`, `GraphRAG`, `Agentic RAG`).

> **Giới hạn của phép ẩn dụ:** Nguyên liệu bếp hết thì nhìn thấy ngay; còn trong RAG, nếu dữ liệu bị trùng lặp hoặc mất tiêu đề khi tách file PDF, hệ thống vẫn trả kết quả trông bình thường nhưng sai bản chất.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Bản đồ 18 chủ đề của khóa học:**
- **Phần I · Nền tảng (`01–02`):** RAG trên một trang & kiến trúc tham chiếu hai đường ống.
- **Phần II · Nạp dữ liệu & Lập chỉ mục (`03–08`):** parsing, chiến lược cắt đoạn, kích thước/overlap/metadata, embeddings, chỉ mục vector (`ANN`), và chọn Vector DB.
- **Phần III · Truy xuất (`09–13`):** nguyên lý truy xuất, tìm kiếm lai (`hybrid search`), xếp hạng lại (`re-ranking`), biến đổi câu hỏi, lọc/định tuyến/phân quyền (`ACL`).
- **Phần IV · Sinh câu trả lời (`14–15`):** lắp ráp ngữ cảnh/prompting và trả lời có căn cứ kèm trích dẫn.
- **Phần V · Mẫu nâng cao (`16–18`):** `Small-to-big & contextual retrieval`, `GraphRAG`, và `Agentic RAG`.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- Nếu mới tiếp cận RAG: học chắc **Phần I (`01–02`)**, rồi ưu tiên **bài `03`, `04`, `06` và `09`**.
- Mọi nâng cấp lớn về chi phí (như Vector DB mới) thường **ít tạo khác biệt hơn** các bước cơ bản: tách file sạch, metadata tốt, tìm kiếm lai và **re-ranking**.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Trước khi lao vào kỹ thuật cắt đoạn hay chọn model embedding, hãy nắm chắc **bản chất RAG trong 1 trang** và so sánh thẳng thắn với **ngữ cảnh dài (`long context`)** cùng **tinh chỉnh mô hình (`fine-tuning`)** ở bài **01 · RAG in one page**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- 18 bài chia thành 5 tầng nối tiếp nhau rõ ràng từ tài liệu thô tới câu trả lời có bằng chứng.
- Nhớ nguyên lý vàng: **sửa dữ liệu và truy xuất trước khi sửa prompt**.
$md$,
        E'- 5 phần gồm 18 chủ đề: Foundations (01–02), Ingestion & Indexing (03–08), Retrieval (09–13), Generation (14–15), Advanced Patterns (16–18).\n- Người mới học ưu tiên Phần I và các bài 03, 04, 06, 09.\n- Sửa parsing, chunking và retrieval trước khi chỉnh prompt mù quáng.',
        'Bước đầu tiên là hiểu rõ vì sao đội ngũ chọn RAG, những gì RAG KHÔNG sửa được, và cách chọn giữa RAG, long context và fine-tuning.',
        '{"lanes":["01 / Foundations","02 / Ingestion & indexing","03 / Retrieval","04 / Generation","05 / Advanced patterns"],"nodes":["01–02 Foundations","03–08 Ingestion & indexing","09–13 Retrieval","14–15 Generation","16–18 Advanced patterns"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'overview'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c28 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l28, (VALUES
        ('RAG-OV-1', 'Five-part RAG map', 'Bản đồ 5 phần của RAG', 'Chia hệ thống RAG thành Foundations, Ingestion/Indexing, Retrieval, Generation và Advanced patterns.', 'Giúp cô lập đúng khâu bị lỗi thay vì đổ lỗi hết cho LLM.', 'Khi thiết kế hoặc chẩn đoán lỗi hệ thống RAG.', 'Bắt đầu từ bài 01–02 rồi đọc 03, 04, 06, 09.', 'Cố sửa prompt khi lỗi thật nằm ở bước đọc PDF hoặc thiếu metadata.', 1),
        ('RAG-OV-2', 'Retrieval quality ceiling', 'Trần chất lượng từ truy xuất', 'Chất lượng câu trả lời bị chặn trần bởi độ sạch parsing và chất lượng các đoạn tìm về.', 'Mô hình không thể dùng đúng thông tin nó chưa từng được đọc.', 'Mọi quyết định tối ưu RAG.', 'Đo riêng recall trước rồi mới đo faithfulness.', 'Chi nhiều tiền đổi LLM lớn hơn trong khi retriever đang bỏ sót đoạn đúng.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l28, (VALUES
    (1, 'REFLECTION', 'Nếu câu trả lời RAG sai sự thật, vì sao không nên nhảy vào sửa prompt ngay lập tức?', 'Nghĩ tới chuỗi parsing → chunking → retrieval → generation.', 'Vì lỗi có thể xuất phát từ văn bản tách sai, cắt đoạn mất nghĩa hoặc tìm thiếu chunk đúng. Cần kiểm tra từng khâu trước rồi mới chỉnh prompt.'),
    (2, 'PREDICTION', 'Một người mới học RAG chỉ có 1 tiếng buổi tối để nắm khung cốt lõi. Theo hướng dẫn trên trang tổng quan, họ nên đọc những bài nào?', 'Xem mục How to use the cheatsheet.', 'Đọc Phần I (bài 01–02), sau đó tới các bài 03 (parsing), 04 (chunking), 06 (embeddings) và 09 (retrieval fundamentals).')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l29 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t01-rag-in-one-page', '#rag-t01', 29, 2,
        '01 · RAG trên một trang: Vì sao dùng RAG, nó KHÔNG sửa được gì & so với Fine-tuning',
        'Hiểu 4 lý do cốt lõi dùng RAG, 4 giới hạn RAG không chữa được và bảng so sánh thực dụng giữa RAG, Long context, Fine-tuning và kết hợp RAG + Fine-tune.',
        20,
        'Biết chọn chính xác giữa RAG, long context và fine-tuning cho từng bài toán thật thay vì nhét kiến thức hay đổi hằng ngày vào quá trình huấn luyện lại mô hình.',
        'Nếu gọi thẳng một LLM "đóng băng trọng số", nó trả lời nghe rất xuôi tai nhưng lại lỗi thời hoặc tự bịa sự kiện nội bộ. Nhưng nếu vội chọn fine-tuning chỉ để nạp kiến thức mới thay đổi hàng tuần, chi phí huấn luyện lại sẽ cực đắt mà vẫn không trích dẫn được nguồn.',
        'RAG là cách để LLM **tra cứu dữ liệu riêng của bạn trước khi trả lời**, giúp câu trả lời luôn mới, hiểu dữ liệu nội bộ và chỉ rõ nguồn gốc từng nhận định.',
        'Giống như thuê luật sư tư vấn: thay vì bắt luật sư học thuộc lòng lại từ đầu mỗi khi có văn bản sửa đổi (**fine-tuning**) hay bắt vác nguyên cả chồng hồ sơ nặng lên bàn mỗi câu hỏi (**long context**), luật sư chỉ tra đúng vài điều khoản liên quan rồi trích dẫn rõ số điều (**RAG**).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Không có retrieval:** Câu hỏi → LLM (trọng số đóng băng) → câu trả lời *"nghe có vẻ hợp lý"* nhưng có thể lỗi thời hoặc bịa đặt.
**Có RAG:** Câu hỏi → `Retriever` tìm trong dữ liệu của bạn (`docs · DB · APIs`) → gửi **câu hỏi + ngữ cảnh `top-k`** vào LLM → **câu trả lời có căn cứ kèm trích dẫn**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
4 vấn đề khiến các đội buộc phải dùng RAG:
1. Kiến thức **thay đổi thường xuyên** — không thể huấn luyện lại mô hình mỗi tuần.
2. **Dữ liệu riêng tư** (wiki, ticket, hợp đồng, code) cần nằm lại trong hệ thống của bạn.
3. Cần **truy vết nguồn (`traceability`)** cho từng khẳng định quan trọng.
4. **Chi phí:** nạp kiến thức bằng RAG rẻ hơn rất nhiều so với fine-tuning.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì trọng số (`weights`) của LLM bị **đóng băng** sau khi huấn luyện. Muốn mô hình cập nhật sự thật mới mà không sửa trọng số, cách duy nhất là **đưa sự thật đó vào ngữ cảnh ngay lúc trả lời**.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung 3 cách dạy nhân viên trả lời chính sách công ty:
- **`RAG`:** cho sổ tay tra cứu nhanh để tìm đúng đoạn rồi trả lời có số trang.
- **`Long context`:** đưa thẳng 3 tập tài liệu mỏng cho đọc hết một lần rồi tóm tắt.
- **`Fine-tuning`:** huấn luyện lại **thói quen hành xử, giọng văn, định dạng** của nhân viên.

> **Giới hạn của phép ẩn dụ:** Fine-tuning giúp đổi phong cách và kỹ năng chuyên biệt rất tốt, nhưng **rất yếu khi giữ sự thật hay thay đổi và trích dẫn nguồn** — còn RAG ngược lại, không tự sửa được giọng văn tệ hay tài liệu gốc mâu thuẫn.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**4 điều RAG KHÔNG sửa được (`What RAG does not fix`):**
1. **Tài liệu nguồn xấu hoặc mâu thuẫn** (*rác vào, rác ra — garbage in, garbage out*).
2. **Câu hỏi cần suy luận trên toàn bộ kho tài liệu** (xem thêm `GraphRAG` ở bài 17).
3. **Hành vi giọng văn / định dạng:** đó là việc của **prompting** hoặc **fine-tuning**.
4. **Truy xuất yếu:** nếu không tìm ra đúng chunk, LLM không có cách nào dùng nó được.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**So sánh `RAG` vs `Long context` vs `Fine-tuning` vs `Kết hợp`:**

| Phương pháp | Phù hợp nhất khi | Điểm yếu | Chi phí cập nhật |
| --- | --- | --- | --- |
| **RAG** | Kho tri thức **lớn, hay thay đổi, riêng tư**, cần trích dẫn | Yếu khi suy luận toàn kho tài liệu | Đánh chỉ mục lại tài liệu đã đổi |
| **Long context** | Phân tích **một lần** vài tài liệu | Đắt và chậm khi mở rộng; giảm khả năng nhớ ở **giữa ngữ cảnh** | Không tốn phí index, nhưng **mỗi lượt gọi đều phải trả tiền** |
| **Fine-tuning** | **Giọng văn, định dạng, kỹ năng chuyên ngành** | Yếu với sự thật hay đổi & trích dẫn nguồn | Phải chạy đợt huấn luyện mới |
| **RAG + Fine-tune** | Trợ lý chuyên sâu đặc thù ngành | Phức tạp cao | Gánh cả **hai loại chi phí** |

**Quy tắc nhớ nhanh (`Rule of thumb`):** Luôn bắt đầu bằng **RAG và một prompt tốt**. Chỉ nghĩ đến fine-tuning khi mô hình **đã biết sự thật (đã nằm sẵn trong context)** mà vẫn trả lời sai cách.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Đã quyết định dùng RAG rồi, nhưng một hệ thống RAG chạy thật trông ra sao từ đầu đến cuối để khi tụt chất lượng ta biết hỏng ở đâu? Hãy xem **02 · Kiến trúc tham chiếu hai đường ống**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **RAG** giải bài toán **kiến thức mới, riêng tư, có trích dẫn, chi phí rẻ**; không giải bài toán tài liệu mâu thuẫn hay giọng văn.
- Chỉ cân nhắc **fine-tuning** khi sự thật đã có sẵn trong ngữ cảnh nhưng AI vẫn trả lời sai phong cách/kỹ năng.
$md$,
        E'- 4 lý do chọn RAG: kiến thức mới không cần retrain, dữ liệu riêng tư ở lại hệ thống bạn, truy vết nguồn rõ, rẻ hơn fine-tuning.\n- 4 việc RAG không cứu được: tài liệu xấu/mâu thuẫn, suy luận toàn kho (→ GraphRAG), giọng văn/format (→ prompt/fine-tune), retriever yếu.\n- Bắt đầu bằng RAG + prompt mạnh; chỉ fine-tune khi facts đã có trong context nhưng vẫn trả lời sai cách.',
        'Khi đã chọn RAG, ta cần nhìn kiến trúc chuẩn 2 đường ống (offline & online) để đo lường riêng từng chặng.',
        '{"lanes":["EX / Without retrieval","02 / With RAG","03 / Your data"],"nodes":["User question","LLM (frozen weights)","Plausible answer","Retriever","LLM (question + context)","Grounded answer + citations","Knowledge (docs · DB · APIs)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'foundations'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c29 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l29, (VALUES
        ('RAG-01-1', 'RAG vs Fine-tuning vs Long context', 'Chọn RAG, Long context hay Fine-tuning', 'RAG cho tri thức lớn/hay đổi cần trích dẫn; Long context cho phân tích vài file 1 lần; Fine-tuning cho giọng văn/format/kỹ năng.', 'Chọn sai kỹ thuật làm đội chi phí mà vẫn sai nguồn.', 'Lúc khởi động dự án trợ lý tri thức.', 'Bắt đầu với RAG + prompt mạnh trước.', 'Fine-tune mô hình chỉ để nhét chính sách thay đổi hàng tháng.', 1),
        ('RAG-01-2', 'Garbage in, garbage out', 'Giới hạn dữ liệu nguồn RAG', 'RAG không sửa được tài liệu mâu thuẫn, lỗi thời hay suy luận toàn kho.', 'Nhầm tưởng RAG tự làm sạch thông tin gốc.', 'Khi đánh giá tính khả thi của kho tài liệu.', 'Làm sạch nguồn trước và chuyển GraphRAG cho câu hỏi toàn cục.', 'Đổ cả tài liệu nháp cũ mâu thuẫn với bản mới vào chung index.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l29, (VALUES
    (1, 'REFLECTION', 'Đoạn chính sách đúng đã nằm ngay trong prompt nhưng trợ lý AI vẫn trả lời sai giọng văn chuyên môn và lệch định dạng. Bạn nên sửa RAG hay cân nhắc prompt/fine-tuning?', 'Xem Rule of thumb bài 01.', 'Sửa prompt trước; nếu vẫn chưa đạt thì cân nhắc fine-tuning — vì sự thật đã nằm sẵn trong ngữ cảnh, RAG đã làm xong việc của nó.'),
    (2, 'PREDICTION', 'Một nhóm muốn phân tích đúng 1 lần duy nhất 2 bản hợp đồng PDF ngắn 15 trang. Họ có bắt buộc phải dựng nguyên pipeline RAG không?', 'So sánh cột Long context.', 'Không cần. Với phân tích một lần trên vài tài liệu, Long context đơn giản và không tốn chi phí xây index.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l30 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t02-reference-architecture', '#rag-t02', 30, 3,
        '02 · Kiến trúc tham chiếu RAG: Hai đường ống chia sẻ một kho lưu trữ',
        'Hiểu rành mạch đường ống ngoại tuyến (Parse → Chunk → Embed → Index) và đường ống trực tuyến (Rewrite → Retrieve top-50 → Rerank top-5 → Prompt → Generate), kèm công cụ và chỉ số đo riêng từng chặng.',
        20,
        'Vẽ được đủ 7 chặng của kiến trúc RAG chuẩn và gắn đúng chỉ số đo lường cho từng chặng để cô lập lỗi nhanh chóng.',
        'Nếu coi cả hệ thống RAG là một hộp đen duy nhất, mỗi lần chất lượng tụt bạn sẽ chỉ biết "sửa prompt mò" thay vì biết chính xác khâu Parse, Chunk, Embed, Retrieve hay Rerank đang hỏng.',
        'Mọi hệ thống RAG sản xuất đều gồm **2 đường ống dùng chung 1 kho dữ liệu**: đường ống **ngoại tuyến (`offline`)** biến tài liệu thành các đoạn tìm được, và đường ống **trực tuyến (`online`)** biến câu hỏi thành câu trả lời có căn cứ.',
        'Giống như sản xuất và bán hàng tại siêu thị: đội hậu cần ban đêm nhập hàng, chia gói, dán mã vạch lên kệ (`offline indexing`); ban ngày thu ngân và nhân viên chỉ việc tra mã, lấy đồ ra gói cho khách (`online query`). Hai khâu khác nhịp nhưng dùng chung đúng một kho hàng.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Kiến trúc tham chiếu RAG** chia hệ thống thành hai đường ống độc lập dùng chung một kho (`Store`), kèm chặng phản hồi/quan sát (`Observe`). Mục tiêu là **biến mỗi chặng thành một thành phần kiểm thử riêng biệt với chỉ số đo riêng**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Không tách chặng và không gắn metric riêng từng chặng dẫn đến kiểu debug mù: khách báo *"AI trả lời sai rồi"*, kỹ sư lập tức sửa prompt — trong khi lỗi thật nằm ở bước `Parse` làm mất bảng biểu hoặc `Retrieve` không kéo được đoạn đúng vào `top-50`.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì 7 công đoạn (`Parse → Chunk → Embed → Index → Retrieve → Rerank → Generate`) nối tiếp nhau; chỉ cần **một mắt xích yếu**, kết quả cuối cùng sẽ hỏng dù 6 mắt xích kia rất tốt.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung dây chuyền làm ảnh thẻ: chụp ảnh (`Parse`) → cắt khung (`Chunk`) → phân loại hồ sơ (`Embed/Index`) → tìm đúng bộ hồ sơ (`Retrieve`) → chọn tấm nét nhất (`Rerank`) → in ảnh trao khách (`Generate`). Tấm ảnh mờ thì kiểm tra ngay xem lỗi ở máy chụp hay máy in chứ không thay mực bừa.

> **Giới hạn của phép ẩn dụ:** Trong ảnh thẻ, mắt người dễ soi ra lỗi ngay ở từng tấm; trong RAG, bạn cần các **con số đo tự động (`parse error rate`, `Recall@50`, `nDCG@5`, `faithfulness`)** để phát hiện hỏng ngầm ở quy mô hàng nghìn tài liệu.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
- **Đường ống ngoại tuyến (`Offline · indexing pipeline`):** `Sources (PDF · HTML · DB)` → `Parse + clean` → `Chunk (+ metadata)` → `Embed (batch)` → `Index (vectors + BM25)` → **`Store`**.
- **Đường ống trực tuyến (`Online · query pipeline`):** `Query` → `Rewrite (expand · route)` → `Retrieve (hybrid top-50)` → `Rerank (top-5)` → `Prompt (context pack)` → `LLM (generate)` → **`Answer + citations` (guardrails · streaming)**.
- **Đầu ra & Phản hồi:** ghi vào **`Observe` (`traces · evals · feedback`)**.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Bảng 7 chặng, công cụ tham khảo và chỉ số đo riêng:**

| Chặng | Nhiệm vụ chính | Công cụ tiêu biểu | Chỉ số đo riêng |
| --- | --- | --- | --- |
| **Parse** | Biến file thành văn bản sạch + cấu trúc | `PyMuPDF`, `Docling`, `Unstructured`, `OCR` | `parse error rate` |
| **Chunk** | Cắt thành đơn vị truy xuất được | `recursive`, `heading-aware`, `semantic` | `chunk recall` |
| **Embed** | Ánh xạ văn bản thành vector | `OpenAI`, `Cohere`, `Voyage`, `BGE`, `E5` | `Recall@k` |
| **Index** | Lưu & tìm nhanh vector + từ khóa | `pgvector`, `Qdrant`, `OpenSearch` | `p95 latency` |
| **Retrieve** | Lấy ứng viên (tìm kiếm lai) | `dense + BM25 + filters` | **`Recall@50`** |
| **Rerank** | Sắp xếp lại ứng viên chính xác | `cross-encoder`, `Cohere/Voyage rerank` | **`nDCG@5`** |
| **Generate** | Trả lời từ ngữ cảnh, trích dẫn | `Claude`, `GPT`, `Llama`, `Qwen` | **`faithfulness`** |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Giờ ta bắt tay đi sâu vào từng chặng của đường ống **ngoại tuyến (`Phần II`)**! Và chặng đầu tiên lại chính là nơi gây ra nhiều lỗi ngầm nhất mà ít người ngờ tới: **03 · Nạp dữ liệu & Tách văn bản (`Ingestion & parsing`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Hai đường ống tách biệt (**offline indexing** và **online query**) gặp nhau tại **`Store`**.
- Gắn metric riêng cho cả **7 chặng** để khi tụt chất lượng biết ngay **đứt ở khâu nào** thay vì sửa prompt mù quáng.
$md$,
        E'- Hai đường ống chia sẻ một kho: Offline (Parse → Chunk → Embed → Index) và Online (Rewrite → Retrieve top-50 → Rerank top-5 → Prompt → Generate).\n- Gắn metric riêng cho từng chặng: parse error rate, chunk recall, Recall@50, p95 latency, nDCG@5, faithfulness.\n- Lưu trace + eval + feedback để cô lập chính xác chặng bị lỗi.',
        'Đi sâu vào chặng đầu tiên của đường ống offline: biến PDF/HTML/DOCX thô thành văn bản sạch giữ nguyên cấu trúc và khử trùng lặp.',
        '{"lanes":["01 / Offline · indexing pipeline","02 / Shared store","03 / Online · query pipeline","EX / Output and feedback"],"nodes":["Sources","Parse + clean","Chunk","Embed","Index","Store","Query","Rewrite","Retrieve top-50","Rerank top-5","Prompt","LLM","Observe","Answer + citations"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'foundations'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c30 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l30, (VALUES
        ('RAG-02-1', 'Two-pipeline architecture', 'Kiến trúc hai đường ống RAG', 'Offline lo Parse/Chunk/Embed/Index; Online lo Rewrite/Retrieve/Rerank/Prompt/Generate; dùng chung một Store.', 'Tách việc xử lý nặng khỏi thời gian chờ câu trả lời của người dùng.', 'Thiết kế mọi hệ thống RAG chạy thật.', 'Retrieve diện rộng (top-50) rồi rerank còn nhỏ (top-5) đưa cho LLM.', 'Chạy parsing hay embedding lại lúc người dùng vừa bấm gửi câu hỏi.', 1),
        ('RAG-02-2', 'Per-stage metrics', 'Chỉ số đo riêng từng chặng', 'Mỗi chặng có 1 thước đo riêng (parse error rate, Recall@50, nDCG@5, p95 latency, faithfulness).', 'Cô lập ngay lỗi nằm ở khâu nào thay vì đoán mò.', 'Kiểm thử và vận hành RAG production.', 'Theo dõi từ Parse tới Observe.', 'Chỉ chấm điểm cuối cùng mà không log kết quả trung gian.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l30, (VALUES
    (1, 'REFLECTION', 'Vì sao đường ống online thường lấy tới `top-50` ở bước Retrieve rồi mới lọc xuống `top-5` ở bước Rerank?', 'Xem vai trò hai chặng này.', 'Retriever ưu tiên độ phủ nhanh (Recall@50) để không sót đáp án; Reranker chính xác hơn nhưng chậm hơn nên chỉ chấm kỹ 50 ứng viên rồi đẩy 5 đoạn tốt nhất (nDCG@5) cho LLM đọc.'),
    (2, 'DEBUGGING', 'Nếu `Recall@50` rất cao (0.95) nhưng `nDCG@5` thấp (0.40), bạn nên tập trung sửa khâu nào?', 'Xem bảng 7 chặng.', 'Khâu Retrieve đã lấy được đáp án vào nhóm 50 ứng viên rồi, nhưng nó nằm quá sâu phía dưới — cần cải thiện khâu Rerank (hoặc kết hợp hybrid search/xếp hạng) thay vì đổi chunking hay embedding ngay.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l31 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t03-ingestion-and-parsing', '#rag-t03', 31, 4,
        '03 · Nạp dữ liệu & Tách văn bản (Ingestion & parsing): Đa số lỗi "mô hình sai" là lỗi trích xuất',
        'Checklist 7 bước tách tài liệu giữ nguyên tiêu đề và bảng biểu, công cụ chọn theo từng loại file, quy trình khử trùng lặp bằng normalize + sha256 và MinHash/SimHash.',
        25,
        'Xây dựng bước trích xuất tài liệu sạch sẽ giữ nguyên cấu trúc bảng/tiêu đề và loại bỏ tài liệu trùng lặp trước khi tốn tiền tạo embedding.',
        'Trải phẳng bảng giá trong PDF thành một dãy chữ lộn xộn hoặc nạp hàng chục bản sao của cùng một trang web khiến LLM hiểu sai số liệu và top-k bị lấp đầy bởi cùng một đoạn lặp lại.',
        'Nạp dữ liệu & tách văn bản (`Ingestion & parsing`) là bước chuyển các nguồn thô (`PDF`, `HTML`, `DOCX`, `tickets`) thành văn bản sạch có **cấu trúc (tiêu đề, bảng, số trang)** và **đã khử trùng lặp**.',
        'Giống như photo lại một cuốn từ điển cũ bị rách gáy để đem đi tra cứu: nếu bản photo mất hết kẻ bảng và dán dính header/footer của từng trang vào giữa câu văn, thì người đọc sau có giỏi đến mấy cũng hiểu sai.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Chất lượng truy xuất bị **chặn trần bởi chất lượng tách văn bản (`parsing`)**. Đa số lỗi *"mô hình trả lời sai rồi!"* thực chất là lỗi ***"văn bản đã bị trích xuất sai ngay từ đầu"***. Mục tiêu là biến tài liệu thô thành **`Document` sạch = văn bản + cấu trúc + metadata**, đã loại trùng lặp.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. Bảng biểu bị ép phẳng thành chữ liên tục làm mất liên kết giữa tên cột và con số.
2. Đầu trang, chân trang, menu điều hướng và banner cookie lặp lại trên mọi trang làm nhiễu embedding.
3. Tài liệu **trùng lặp (`duplicates`)** lấp kín toàn bộ `top-k`, khiến LLM thiếu bằng chứng đa dạng từ các tài liệu khác.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì file PDF/HTML được thiết kế cho **mắt người nhìn** chứ không phải cho máy tìm kiếm; nếu không chủ động giữ lại tiêu đề (`#`, `##`), chuyển bảng sang Markdown/HTML, và băm khử trùng trước khi embed, thông tin cấu trúc quý giá sẽ bốc hơi.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung biên tập lại sách giáo khoa từ bản scan: bạn giữ nguyên mục lục lớn nhỏ, kẻ lại bảng số liệu ngay ngắn, cắt bỏ dòng *"Bản quyền © 2024"* ở đáy mỗi trang, và loại bỏ những tờ photo bị in trùng hai lần.

> **Giới hạn của phép ẩn dụ:** Không cần chạy OCR cho mọi trang như photo lại toàn bộ — chỉ chạy OCR trên **những trang scan thiếu lớp văn bản (`missing text layer`)** để tiết kiệm chi phí và tránh sai chính tả.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng 4 bước:** `Sources (PDF · HTML · DOCX · tickets)` → **`Extract` (tables · OCR)** → **`Clean` (bỏ boilerplate)** → **`Dedupe` (hash · near-dup)** → **`Document` (text + structure + metadata)**.

**Checklist 7 mục khi parse:**
1. Giữ tiêu đề dạng Markdown (`#`, `##`) để bước chunking cắt theo cấu trúc được.
2. Chuyển **bảng** sang **Markdown hoặc HTML**, **tuyệt đối không làm phẳng thành text trơn**.
3. Chỉ chạy **OCR** trên trang scan (nhận biết bằng việc thiếu lớp text).
4. Loại bỏ **header, footer, menu điều hướng và banner cookie**.
5. Chuẩn hóa **Unicode (`NFKC`)**, khoảng trắng và từ bị gạch nối xuống dòng (`hyphenated line breaks`).
6. Ghi lại **`source`, `page`, `section`, `updated_at`** cho từng phần tử.
7. Giữ nguyên **cấu trúc** (tiêu đề, danh sách, bảng, số trang) vì chúng chính là tín hiệu truy xuất quý giá.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Chọn công cụ theo loại file:**
- PDF văn bản nhanh → **`PyMuPDF`**.
- PDF có bố cục + bảng biểu → **`Docling`**, **`Unstructured`**.
- Tài liệu scan → **`Tesseract`**, cloud OCR.
- Trang web → **`trafilatura`**.
- File Office → **`python-docx`**, **`MarkItDown`**.

**Khử trùng lặp trước khi embed (`Dedupe before you embed`):**
- Hàm `normalize()`: chuẩn hóa `NFKC`, nối lại các từ bị ngắt dòng bằng dấu gạch nối, gộp gọn khoảng trắng và dòng trống.
- Hàm `content_hash()`: tính `sha256` trên văn bản đã chuẩn hóa và chuyển chữ thường.
- Giữ một tập `seen-set`; bỏ qua bản trùng hệt và lưu `content_hash` trên mỗi tài liệu.
- Với tài liệu **gần giống nhau (`near-duplicates`**, ví dụ trang nhiều boilerplate), bổ sung **`MinHash / SimHash`** lên trên băm chính xác `sha256`.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Đã có văn bản sạch, đủ tiêu đề, bảng biểu và không còn bản sao trùng lặp. Giờ làm sao **cắt tài liệu dài thành các mảnh nhỏ (`chunks`)** sao cho mỗi mảnh đều tự đứng được một mình mà không đứt gãy bảng biểu hay câu văn? Hãy sang bài **04 · Chiến lược cắt đoạn (`Chunking strategies`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Parsing sạch** = giữ tiêu đề Markdown + giữ bảng Markdown/HTML + OCR đúng trang scan + bỏ boilerplate + chuẩn hóa `NFKC` + gắn `source/page/section/updated_at`.
- Luôn **khử trùng lặp (`sha256` + `MinHash/SimHash`)** trước khi embed để tránh lãng phí tiền và chiếm chỗ `top-k`.
$md$,
        E'- Parsing chặn trần chất lượng RAG: giữ heading (#/##), giữ bảng dạng Markdown/HTML, chỉ OCR trang thiếu text layer, bỏ header/footer/nav/cookie.\n- Chuẩn hóa NFKC, nối từ gạch nối xuống dòng và lưu source/page/section/updated_at.\n- Khử trùng lặp bằng sha256 (trùng hệt) và MinHash/SimHash (gần trùng) TRƯỚC khi embed.',
        'Khi đã có tài liệu sạch giữ nguyên cấu trúc, bước kế tiếp là cắt tài liệu thành các chunk tự trọn nghĩa.',
        '{"lanes":["01 / Ingestion"],"nodes":["Sources","Extract (tables · OCR)","Clean (boilerplate)","Dedupe (hash · near-dup)","Document (text + structure + metadata)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'ingestion-and-indexing'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c31 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l31, (VALUES
        ('RAG-03-1', 'Structure-preserving parsing', 'Tách văn bản giữ nguyên cấu trúc', 'Giữ heading Markdown, bảng Markdown/HTML, số trang và bỏ boilerplate khi trích xuất file thô.', 'Đa số lỗi RAG bắt nguồn từ text trích xuất hỏng hoặc mất bảng.', 'Bước đầu tiên của mọi đường ống ingestion.', 'PyMuPDF cho PDF nhanh, Docling/Unstructured cho bố cục/bảng, trafilatura cho web.', 'Trải phẳng bảng thành văn bản thô hoặc chạy OCR tốn kém trên PDF đã có text layer.', 1),
        ('RAG-03-2', 'Exact & near-dup deduplication', 'Khử trùng lặp trước khi embed', 'Dùng normalize(NFKC) + sha256 lọc bản trùng hệt, thêm MinHash/SimHash cho bản gần trùng.', 'Bản trùng làm đầy top-k bằng cùng một đoạn và lãng phí tiền embedding.', 'Trước chặng embedding.', 'Lưu content_hash trên document để tái sử dụng về sau.', 'Embed 10 bản copy của cùng trang FAQ rồi thắc mắc vì sao kết quả thiếu đa dạng.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l31, (VALUES
    (1, 'DEBUGGING', 'Truy vấn "Phí gói Pro năm 2026" lấy về đúng trang PDF bảng giá nhưng LLM lại đọc nhầm số của gói Basic sang gói Pro. Nguyên nhân phổ biến nhất là gì?', 'Xem mục 2 của Parsing checklist.', 'Bảng giá đã bị công cụ parse ép phẳng thành văn bản trơn nên mất ranh giới cột/dòng. Cần dùng công cụ giữ layout (Docling/Unstructured) và chuyển bảng sang Markdown hoặc HTML.'),
    (2, 'PREDICTION', 'Một hệ thống lưu 40 bản email thông báo gần giống hệt nhau (chỉ khác tên người nhận) mà không khử trùng lặp. Top-5 trả về sẽ bị hiện tượng gì?', 'Xem Pitfall bài 03.', 'Top-5 sẽ bị chiếm kín bởi các bản gần trùng giống hệt nhau, đẩy mất các tài liệu khác có bằng chứng bổ sung. Cần thêm MinHash/SimHash dedup.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l32 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t04-chunking-strategies', '#rag-t04', 32, 5,
        '04 · Chiến lược cắt đoạn (Chunking strategies): 5 cách cắt để mỗi mảnh tự trọn nghĩa',
        'So sánh 5 chiến lược cắt (Fixed size, Recursive, Structure-aware, Semantic, Agentic/LLM) và hiểu logic bộ tách đệ quy 15 dòng bằng tiktoken.',
        20,
        'Chọn đúng chiến lược cắt đoạn theo loại tài liệu để tạo ra các chunk tự trọn nghĩa (self-contained chunks).',
        'Cắt máy móc cứ đúng N ký tự sẽ chém đôi câu văn và xé rách bảng biểu, khiến đoạn tìm về mất đầu mất đuôi và embedding lệch nghĩa.',
        'Một **đoạn (`chunk`)** là đơn vị nhỏ nhất bạn tìm kiếm, xếp hạng và đưa cho LLM đọc — chunk tốt là chunk **tự trọn nghĩa**, trả lời được câu hỏi mà không cần liếc đoạn trước hay đoạn sau.',
        'Giống như cắt một tờ báo dài thành các mẩu tin lưu trữ: cắt ngang đúng mỗi 10 cm (`Fixed size`) sẽ chém đôi bài viết; tốt hơn là cắt theo **đoạn văn rồi mới tới câu** (`Recursive`) hoặc cắt theo **đề mục bài báo** (`Structure-aware`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Chiến lược cắt đoạn (`Chunking`)** quyết định ranh giới từng đơn vị kiến thức lưu trong chỉ mục. Mục tiêu là tạo ra **`Self-contained chunks`** phù hợp với đúng loại tài liệu của bạn.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu dùng kéo cắt cứng theo số lượng token cố định trên một hợp đồng pháp lý hoặc sổ tay kỹ thuật:
1. Bảng điều kiện hoặc câu kết luận bị chặt làm đôi.
2. Mẩu sau chỉ còn câu *"Ngoại trừ trường hợp trên"* mà không có chủ ngữ để hiểu *"trường hợp trên"* là gì.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì cách cắt cứng bỏ qua **ranh giới ngữ nghĩa tự nhiên** của văn bản (tiêu đề, đoạn văn, dòng, câu).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung chia nhỏ một cuốn sách dạy nấu ăn:
- **Cắt theo kích thước cố định (`Fixed size`):** cứ đếm đủ 20 dòng là xé trang.
- **Đệ quy (`Recursive`):** ưu tiên cắt giữa các công thức (`\n## `), rồi giữa các đoạn (`\n\n`), dòng (`\n`), câu (`. `), cuối cùng mới cắt theo khoảng trắng.
- **Theo cấu trúc (`Structure-aware`):** cắt đúng theo từng mục và ghi nhớ đường dẫn mục lục (`Món nước > Phở bò`).

> **Giới hạn của phép ẩn dụ:** Ngay cả khi cắt theo đề mục (`Structure-aware`), một mục quá dài vẫn cần **cắt phụ (`sub-splitting`)** để không vượt trần kích thước tối ưu cho tìm kiếm vector.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**So sánh 5 chiến lược cắt đoạn (nhóm theo quy tắc vs nhóm theo mô hình):**

| Chiến lược | Cách hoạt động | Hợp nhất khi | Hạn chế cần nhớ |
| --- | --- | --- | --- |
| **Fixed size** (quy tắc) | Cắt đều mỗi `N` tokens + overlap | Văn bản đồng đều, làm **baseline nhanh** | Cắt ngang câu và bảng |
| **Recursive** (quy tắc) | Thử tách theo đoạn → dòng → câu → từ | **Mặc định cho văn xuôi (`prose`)** | Bỏ qua phân cấp tiêu đề tài liệu |
| **Structure-aware** (quy tắc) | Cắt theo tiêu đề, **giữ đường dẫn mục (`section path`)** | Tài liệu kỹ thuật, wiki, hướng dẫn, pháp lý | Mục rất dài vẫn cần chia nhỏ thêm |
| **Semantic** (mô hình) | Nhúng từng câu, cắt chỗ **độ tương đồng tụt mạnh** | Ghi chú, bản ghi cuộc họp nhiều chủ đề trộn lẫn | Chậm khi index; phải tinh chỉnh ngưỡng |
| **Agentic / LLM** (mô hình) | LLM tự đề xuất ranh giới + tiêu đề đoạn | Kho **giá trị cao, khối lượng nhỏ** | Tốn chi phí; không tất định (`non-deterministic`) |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Cách hoạt động của bộ tách đệ quy 15 dòng (`Recursive splitter`):**
- Dùng `tiktoken` với bộ mã hóa `cl100k_base`.
- Thứ tự dấu phân tách ưu tiên từ thô đến mịn: `"\n## "`, `"\n\n"`, `"\n"`, `". "`, `" "`.
- Nếu đoạn văn đã nằm gọn trong `max_tokens` (ví dụ `400`) thì trả về ngay; nếu dài hơn thì tách theo dấu phân tách đầu tiên rồi gom lại thành các buffer tối đa `max_tokens`.
- Phần nào sau khi tách vẫn còn dài quá `max_tokens` thì gọi đệ quy với các dấu phân tách mịn hơn còn lại.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Chọn được cách cắt rồi, giờ đối mặt 3 câu hỏi thực tế: **Nên cắt bao nhiêu token (`200`, `400` hay `800`)? Chồng lấn (`overlap`) bao nhiêu? Và cần gắn thêm dữ liệu phụ (`metadata` + tiêu đề ngữ cảnh) gì vào mỗi đoạn?** Đó là bài **05 · Kích thước chunk, Overlap & Metadata**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Bắt đầu mặc định với **`Recursive`** (văn xuôi) hoặc **`Structure-aware`** (wiki/docs/pháp lý).
- Chỉ nâng lên **`Semantic`** hoặc **`Agentic/LLM`** khi tài liệu trộn lẫn nhiều chủ đề hoặc khối lượng nhỏ giá trị cao.
$md$,
        E'- 5 chiến lược: Fixed size (baseline nhanh), Recursive (mặc định văn xuôi), Structure-aware (docs/wiki/legal, giữ section path), Semantic (transcript trộn chủ đề), Agentic/LLM (ít nhưng giá trị cao).\n- Recursive splitter tách ưu tiên theo thứ tự: "\\n## ", "\\n\\n", "\\n", ". ", " " với max_tokens ~400.',
        'Sau khi chọn chiến lược cắt, ta cần chốt kích thước, tỷ lệ overlap, metadata lọc/trích dẫn và contextual chunk headers.',
        '{"lanes":["01 / Input","02 / Rule-based splitters","03 / Model-based splitters","EX / Output"],"nodes":["Parsed document","Fixed size","Recursive (default for prose)","Structure-aware","Semantic","Agentic / LLM","Self-contained chunks"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'ingestion-and-indexing'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c32 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l32, (VALUES
        ('RAG-04-1', 'Self-contained chunks', 'Đoạn văn tự trọn nghĩa', 'Đơn vị truy xuất trả lời được câu hỏi mà không phải đọc thêm đoạn trước hay sau.', 'Chunk cắt cụt làm giảm độ chính xác embedding và khiến LLM hiểu sai.', 'Mọi kho tri thức RAG.', 'Dùng Recursive cho văn xuôi và Structure-aware cho wiki/pháp lý.', 'Dùng Fixed size cắt đứt giữa bảng biểu hoặc giữa câu.', 1),
        ('RAG-04-2', 'Rule-based vs Model-based splitting', 'Cắt theo quy tắc vs theo mô hình', 'Quy tắc (Fixed/Recursive/Structure) nhanh và tất định; Mô hình (Semantic/LLM) tốn hơn nhưng xử lý văn bản trộn chủ đề.', 'Cân bằng tốc độ đánh chỉ mục và chất lượng ranh giới đoạn.', 'Chọn theo loại tài liệu đầu vào.', 'Bắt đầu với Recursive/Structure-aware trước khi tốn phí chạy LLM chunking.', 'Dùng Agentic/LLM chunking cho hàng triệu trang log giá trị thấp.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l32, (VALUES
    (1, 'REFLECTION', 'Bạn cần cắt một bộ tài liệu nội bộ gồm wiki kỹ thuật có cấu trúc heading rõ ràng và một file bản ghi cuộc họp dài không có đề mục. Bạn chọn chiến lược nào cho mỗi loại?', 'Tra bảng 5 chiến lược.', 'Wiki kỹ thuật dùng Structure-aware (giữ section path). Bản ghi cuộc họp trộn nhiều chủ đề không có heading dùng Semantic (hoặc speaker-turn ở bài 05).'),
    (2, 'PREDICTION', 'Vì sao trong bộ tách đệ quy ta đặt `"\n## "` và `"\n\n"` trước `". "` và `" "`?', 'Ưu tiên giữ cấu trúc lớn trước.', 'Để giữ nguyên vẹn cả mục hoặc đoạn văn bất cứ khi nào chúng còn vừa trong giới hạn token; chỉ khi quá dài mới phải hạ xuống cắt theo câu hoặc từ.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l33 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t05-chunk-size-overlap-metadata', '#rag-t05', 33, 6,
        '05 · Kích thước Chunk, Overlap & Metadata: Cân bằng độ sắc nét và ngữ cảnh',
        'Bảng kích thước khởi điểm cho 6 loại nội dung, quy trình thử 200/400/800 bằng bộ eval 50 câu, 10 trường metadata bắt buộc và mẹo contextual chunk header.',
        25,
        'Biết cách chọn kích thước chunk dựa trên recall@5 thay vì cảm tính, thiết kế schema metadata lưu ngay cạnh vector và áp dụng contextual chunk header.',
        'Chọn chunk quá nhỏ (`128` token) thì khớp sắc nhưng cụt mất ngữ cảnh; quá lớn (`1.200` token) thì giàu ngữ cảnh nhưng vector bị "pha loãng"; còn thiếu tiêu đề ngữ cảnh khiến đoạn "trong vòng 14 ngày" trở nên vô hình khi tìm kiếm.',
        'Kích thước chunk là sự đánh đổi giữa **độ chính xác khớp câu hỏi** và **độ đầy đủ ngữ cảnh** — kết hợp cùng **metadata** (chiếm một nửa sức mạnh truy xuất) và **tiêu đề ngữ cảnh** gắn lên đầu mỗi đoạn trước khi embed.',
        'Giống như ghi chú trên tờ giấy nhớ: viết 1 mẩu giấy quá ngắn kiểu *"trong vòng 14 ngày"* chẳng ai biết đang nói về hoàn tiền hay nghỉ phép; chỉ cần thêm dòng đầu **`[Hướng dẫn giá > Hoàn tiền > Khách hàng EU]`** là tờ giấy tìm ra ngay lập tức!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Bài này giải 3 thông số thực chiến nhất sau khi chọn chiến lược cắt: **kích thước chunk (`size`)**, **độ chồng lấn (`overlap`)** và **metadata + tiêu đề ngữ cảnh (`contextual chunk headers`)**. Mục tiêu là **chọn bằng số liệu (`best recall@5`)**, không chọn theo cảm giác *"nhìn có vẻ ổn"*.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Nhỏ (`128 tok`):** khớp câu hỏi sắc nét nhưng thiếu ý xung quanh.
2. **Lớn (`1.200 tok`):** giữ nhiều ý nhưng vector bị **pha loãng (`diluted vector`)** vì trộn quá nhiều chủ đề.
3. **Overlap quá nhiều:** làm tăng chi phí lưu trữ/token và sinh bản trùng lặp.
4. **Mất ngữ cảnh đầu đoạn:** một chunk chỉ viết *"trong vòng 14 ngày"* thì **không thể tìm được** khi người dùng hỏi *"thời hạn hoàn tiền ở EU"*.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì mô hình embedding chỉ nén **toàn bộ nội dung của chunk đó** vào **một vector duy nhất**. Nếu chunk dài chứa 5 ý thì vector đứng lưng chừng giữa 5 ý; nếu chunk thiếu tiêu đề mục thì vector không biết nó thuộc chủ đề nào.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung mỗi chunk như một **tờ hồ sơ bệnh án**: ngoài nội dung khám bệnh, góc trên tờ giấy **luôn ghi rõ họ tên, khoa, ngày cập nhật, và ai được phép xem (`metadata`)**. Nếu tách riêng thông tin đó vào một ngăn tủ khác phải mở tra chéo mỗi lần đọc thì cực kỳ chậm!

> **Giới hạn của phép ẩn dụ:** Trong RAG, ta phân biệt rõ **`text`** (phần văn bản gốc LLM sẽ đọc) và **`embed_text`** (`text + contextual header` dùng để tạo vector tìm kiếm).

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Quy trình tinh chỉnh chuẩn (`Tune it`):**
1. Xác định loại nội dung (`FAQ, docs, legal, code...`).
2. Bắt đầu với mặc định: **`~400` tokens và `10%` overlap**.
3. Dựng bộ đánh giá **`50` câu hỏi có gán nhãn**.
4. Quét thử 3 mức: **`200 / 400 / 800`** tokens.
5. Chọn kích thước có **`recall@5` cao nhất** (*không chọn bằng mắt*).
6. Gắn đầy đủ **metadata + contextual header**.

**Kích thước khởi điểm theo 6 loại nội dung:**

| Loại nội dung | Kích thước (tokens) | Overlap | Ghi chú cấu trúc |
| --- | --- | --- | --- |
| **FAQ, support macros** | `100–250` | `0` | 1 cặp hỏi–đáp / chunk |
| **Product docs, wikis** | `300–500` | `10–15%` | Theo heading rồi tới đoạn văn |
| **Legal, policy, contracts** | `400–800` | `10–20%` | Giữ số điều / khoản |
| **Research papers** | `400–600` | `10%` | Theo mục, giữ chú thích hình |
| **Code** | Theo hàm hoặc lớp | Chữ ký + docstring | Dùng **AST nodes**, không cắt theo dòng |
| **Chat / transcripts** | `200–400` | `1` lượt nói | Theo lượt người nói / đổi chủ đề |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**10 trường Metadata nên lưu NGAY CẠNH vector** (tránh phải JOIN sang DB phụ lúc truy vấn):
- `id` (`doc_id:chunk_no` — ổn định qua các lần re-index)
- `doc_id`
- `text` (phần LLM đọc)
- `embed_text` (`text` + tiêu đề ngữ cảnh)
- `source_url`
- `title`
- `section_path`
- `updated_at`
- `acl` (danh sách nhóm được phép xem)
- `content_hash` (bỏ qua re-embed những chunk không đổi)

**Contextual chunk header ví dụ:**
Ghép tiêu đề tài liệu và đường dẫn mục lên trước khi embed:
> `"Pricing Guide > Refunds > EU customers: Refunds are issued within 14 days..."`

Nhờ dòng tiêu đề đó, câu *"trong vòng 14 ngày"* nay khớp trực tiếp với truy vấn *"EU refund window"*.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Chunk và metadata đã sẵn sàng! Giờ đến bước biến những đoạn chữ đó thành **tọa độ số học (`vectors`)** để máy tìm kiếm theo ý nghĩa được — mời bạn sang bài **06 · Embeddings**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Bắt đầu ở **`400` tokens / `10%` overlap**, đo bằng **50 câu hỏi**, quét `200 / 400 / 800` và chọn theo **`recall@5`**.
- **Metadata chiếm một nửa sức mạnh retrieval**; luôn lưu 10 trường cạnh vector và **thêm tiêu đề ngữ cảnh (`contextual header`) vào `embed_text`**.
$md$,
        E'- Mặc định: ~400 tokens, overlap 10%; dựng bộ 50 câu hỏi và quét 200 / 400 / 800 chọn theo recall@5.\n- Nhỏ (128 tok) khớp sắc nhưng mất ngữ cảnh; lớn (1.200 tok) nhiều ngữ cảnh nhưng loãng vector.\n- Lưu 10 trường metadata ngay cạnh vector (id, doc_id, text, embed_text, source_url, title, section_path, updated_at, acl, content_hash).\n- Contextual chunk header biến đoạn mơ hồ ("trong 14 ngày") thành đoạn tìm được ("Pricing Guide > Refunds > EU...").',
        'Khi từng chunk đã gọn gàng và đầy đủ ngữ cảnh đầu đoạn, ta cần biến văn bản thành vector để tìm kiếm theo ngữ nghĩa.',
        '{"lanes":["01 / Tune it"],"nodes":["Content type","Start: ~400 tok, 10%","50-question eval set","Sweep 200 / 400 / 800","Best recall@5 wins","Metadata + header"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'ingestion-and-indexing'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c33 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l33, (VALUES
        ('RAG-05-1', 'Size vs context trade-off', 'Đánh đổi kích thước chunk', 'Chunk nhỏ khớp sắc nhưng thiếu ý; chunk lớn giàu ý nhưng loãng vector.', 'Chọn bừa kích thước làm tụt recall.', 'Khi cấu hình pipeline RAG mới.', 'Thử nghiệm 200/400/800 trên bộ 50 câu hỏi và chọn theo recall@5.', 'Chọn số 1.000 token theo cảm tính hoặc dùng overlap 50% gây tốn tiền.', 1),
        ('RAG-05-2', 'Contextual chunk header & Metadata', 'Tiêu đề ngữ cảnh & Metadata cạnh vector', 'Ghép title + section_path vào embed_text và lưu acl, updated_at, content_hash ngay cạnh vector.', 'Giúp chunk tìm ra được dù câu văn dùng đại từ mơ hồ và lọc quyền nhanh không cần JOIN.', 'Bắt buộc cho mọi hệ thống RAG production.', 'Tách riêng text (LLM đọc) và embed_text (dùng embed).', 'Lưu metadata ACL ở DB phụ khiến lúc truy vấn chậm hoặc dễ quên lọc.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l33, (VALUES
    (1, 'DEBUGGING', 'Một chunk trong tài liệu hoàn tiền chỉ ghi: "Sẽ xử lý trong vòng 14 ngày." Khi người dùng hỏi "EU refund window", retriever không tìm thấy chunk này. Cách sửa đơn giản nhất là gì?', 'Xem mục Contextual chunk headers.', 'Ghép tiêu đề tài liệu và đường dẫn mục vào embed_text trước khi tạo vector, ví dụ: "Pricing Guide > Refunds > EU customers: ...".'),
    (2, 'REFLECTION', 'Vì sao trường `content_hash` nên được lưu trên mỗi chunk?', 'Nghĩ đến lúc re-index tài liệu khi chỉ sửa 1 đoạn nhỏ.', 'Để phát hiện những chunk KHÔNG thay đổi nội dung và bỏ qua bước gọi API re-embedding cho chúng, tiết kiệm đáng kể thời gian và chi phí.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l34 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t06-embeddings', '#rag-t06', 34, 7,
        '06 · Embeddings: Biến văn bản thành tọa độ ý nghĩa và 4 nguyên tắc bất di bất dịch',
        'Hiểu cách chọn model embedding (đa ngôn ngữ, max input, Matryoshka, API vs self-host), 4 quy tắc không thể thỏa hiệp và mẹo batch/retry/cache bằng content_hash.',
        20,
        'Tránh được những lỗi "vỡ ngầm" nghiêm trọng khi dùng embedding như trộn model/version, quên tiền tố query:/passage: hoặc quên re-embed khi đổi mô hình.',
        'Nếu dùng mô hình A để tạo vector tài liệu nhưng dùng mô hình B (hoặc khác version) cho câu hỏi, hai hệ tọa độ hoàn toàn khác nhau khiến kết quả tìm kiếm biến thành ngẫu nhiên dù không hề báo lỗi.',
        'Mô hình **Embedding** biến một đoạn văn bản thành một **dãy số (`vector`)** sao cho những câu **cùng ý nghĩa** sẽ đứng **gần nhau** trong không gian nhiều chiều.',
        'Giống như xếp sách vào một căn phòng 3D theo **chủ đề ý nghĩa** thay vì theo bảng chữ cái: sách *"dạy nuôi mèo"* và *"chăm sóc thú cưng"* sẽ đứng sát cạnh nhau dù chẳng trùng từ nào! Nhưng nhớ là **cả thủ thư lẫn khách đều phải dùng đúng CÙNG một bản đồ phòng**.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Embedding** ánh xạ văn bản thành **vector** để việc tìm kiếm theo nghĩa trở thành bài toán **tìm hàng xóm gần nhất (`nearest neighbours` — góc nhỏ = giống nhau)**. Mục tiêu là chọn đúng mô hình và giữ chặt **4 quy tắc bất di bất dịch**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
3 lỗi thầm lặng cực dễ gặp ở dự án thật:
1. Dùng nhầm model A cho tài liệu và model B (hoặc version mới) cho câu hỏi → kết quả tìm kiếm loạn xạ.
2. Dùng model tiếng Anh cho kho tài liệu tiếng Việt / đa ngôn ngữ → bỏ sót rất nhiều nghĩa.
3. Mỗi lần re-index lại trả tiền embed lại toàn bộ các đoạn chẳng hề sửa đổi.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì tọa độ vector của mỗi model (và thậm chí mỗi version) nằm trong **một không gian toán học riêng biệt** — không thể trộn chung với nhau. Ngoài ra, một số model (như `E5`) được huấn luyện với tiền tố phân biệt câu hỏi (`query:`) và đoạn văn (`passage:`).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung 2 người hẹn nhau qua kinh độ/vĩ độ, nhưng người này dùng hệ GPS Trái Đất còn người kia dùng hệ tọa độ... Sao Hỏa! Cả hai con số đều trông hợp lệ nhưng chỉ đến hai nơi chẳng liên quan gì nhau.

> **Giới hạn của phép ẩn dụ:** Bản đồ Trái Đất chỉ có 2–3 chiều; còn vector embedding có hàng trăm đến hàng nghìn chiều (`dim`), ảnh hưởng trực tiếp tới dung lượng RAM và độ trễ tìm kiếm.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng embedding chuẩn:** `Text (question or chunk)` → **`Batch + retry` (`128` đoạn/lượt, backoff)** → **`Embedding model` (cùng model + version)** → **`Normalise` (đưa về độ dài đơn vị `unit length`)** → **`Vectors` (lưu kèm `model_name + dim`)** → **`Nearest neighbours`**.

**5 tiêu chí chọn mô hình:**
1. **Đo trên chính dữ liệu của bạn:** thứ hạng `MTEB` chỉ là gợi ý, **không phải phán quyết cuối**.
2. **Độ phủ ngôn ngữ:** kho đa ngôn ngữ bắt buộc dùng model đa ngôn ngữ.
3. **Độ dài đầu vào tối đa (`max input length`):** phải **lớn hơn** kích thước chunk + header của bạn.
4. **Số chiều (`dimensions`):** quyết định dung lượng lưu trữ & độ trễ; model hỗ trợ **`Matryoshka`** có thể cắt ngắn bớt chiều.
5. **Cách triển khai:** dùng API (`OpenAI`, `Cohere`, `Voyage`) hay tự host (`BGE-M3`, `E5`, `GTE`).

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**4 quy tắc bất di bất dịch (`Non-negotiables`):**
1. Dùng **cùng một model và version** cho cả tài liệu và câu hỏi.
2. Áp dụng đúng **tiền tố query/document** mà model yêu cầu (ví dụ `E5`: `query:` / `passage:`).
3. **Chuẩn hóa độ dài vector (`Normalise`)** nếu chỉ mục dùng tích vô hướng (`dot product`).
4. Luôn **lưu `model_name + dim` kèm chỉ mục**; đổi bất kỳ thứ nào đều phải **re-embed toàn bộ**.

**Mẹo sản xuất (`Batch embedding & Cache`):**
- Gọi batch cỡ **`128`** với `retry` lùi dần theo hàm mũ (`1–30s`, tối đa `6` lần thử) và chia cho chuẩn `L2 norm` về độ dài đơn vị (ví dụ `text-embedding-3-small`).
- **Cache embedding theo `content_hash + model_name`** để khi re-index chỉ trả tiền cho những chunk thực sự thay đổi.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bây giờ bạn có **hàng triệu vector**. Nếu câu hỏi nào cũng đem đi so sánh từng cái một với cả 10 triệu vector thì cực chậm! Làm sao tìm gần đúng trong **vài mili giây**? Hãy sang bài **07 · Chỉ mục Vector (`ANN`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Đo model trên **dữ liệu thật** (MTEB chỉ là gợi ý), chọn đúng ngôn ngữ và `max input > chunk + header`.
- Giữ **4 luật cứng**: cùng model/version, đúng prefix, normalize cho dot product, lưu `model_name + dim`, và **cache theo `content_hash + model_name`**.
$md$,
        E'- MTEB chỉ là gợi ý — luôn benchmark trên dữ liệu thật của bạn; chú ý ngôn ngữ, max input (> chunk + header), Matryoshka dims.\n- 4 luật cứng: cùng model+version cho docs & queries, đúng prefix (vd E5 query:/passage:), normalize về unit length cho dot product, lưu model_name+dim.\n- Gọi batch (vd 128) kèm retry backoff và cache embedding theo content_hash + model_name.',
        'Khi kho vector phình lên hàng trăm nghìn tới hàng chục triệu đoạn, so sánh từng vector (exact search) sẽ quá chậm — ta cần chỉ mục ANN.',
        '{"lanes":["01 / Embedding pipeline"],"nodes":["Text","Batch + retry (128 per call)","Embedding model (same model + version)","Normalise (unit length)","Vectors (model_name + dim)","Nearest neighbours"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'ingestion-and-indexing'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c34 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l34, (VALUES
        ('RAG-06-1', 'Embedding non-negotiables', '4 quy tắc cứng của Embedding', 'Cùng model+version, đúng query/passage prefix, chuẩn hóa độ dài cho dot product và lưu model_name+dim kèm index.', 'Vi phạm 1 quy tắc làm tọa độ lệch hoàn toàn mà không hề bắn lỗi.', 'Mọi pipeline RAG dùng dense vectors.', 'Đổi model hoặc số chiều là bắt buộc re-embed toàn bộ kho.', 'Trộn lẫn vector từ 2 phiên bản model khác nhau trong cùng bảng.', 1),
        ('RAG-06-2', 'Content-hash embedding cache', 'Cache embedding theo hash nội dung', 'Lưu khóa cache content_hash + model_name để bỏ qua re-embed những chunk không đổi.', 'Tiết kiệm đáng kể chi phí API và thời gian re-index.', 'Khi tài liệu cập nhật thường xuyên.', 'Chạy batch ~128 kèm exponential backoff.', 'Trả tiền embed lại cả 100.000 chunk chỉ vì sửa 2 dòng tài liệu.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l34, (VALUES
    (1, 'DEBUGGING', 'Đội bạn đổi model embedding cho bước truy vấn sang model mới hơn trên bảng MTEB nhưng giữ nguyên vector tài liệu cũ để "đỡ tốn tiền re-index". Chuyện gì xảy ra?', 'Xem Non-negotiables.', 'Hai model tạo ra hai không gian tọa độ khác nhau nên tìm hàng xóm gần nhất hoàn toàn vô nghĩa. Bắt buộc phải dùng cùng model + version và re-embed lại toàn bộ tài liệu.'),
    (2, 'REFLECTION', 'Tại sao thứ hạng trên bảng xếp hạng `MTEB` chưa đủ để chốt model embedding cho dự án của bạn?', 'Xem tiêu chí chọn model số 1.', 'Vì dữ liệu MTEB tổng quát có thể rất khác ngôn ngữ, thuật ngữ chuyên ngành và dạng câu hỏi thật của bạn. MTEB chỉ là gợi ý ban đầu; luôn phải đo trên dữ liệu thật.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l35 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t07-vector-indexes-ann', '#rag-t07', 35, 8,
        '07 · Chỉ mục Vector (ANN): Tìm trong hàng triệu đoạn chỉ bằng vài mili giây',
        'Cây quyết định chọn Flat, HNSW, IVF, IVF-PQ hay DiskANN, 3 núm vặn của HNSW (M, ef_construction, ef_search), cách đo ANN recall so với Flat và mẹo nén int8/binary.',
        25,
        'Chọn đúng loại chỉ mục ANN theo quy mô dữ liệu và biết nâng ef_search trước khi đổi mô hình embedding khi ANN recall@10 tụt dưới 0.95.',
        'Tìm kiếm chính xác (`Flat`) so sánh câu hỏi với từng vector một — chính xác 100% nhưng chậm dần tuyến tính `O(N)`. Lên vài triệu đoạn là độ trễ tăng vọt không thể phục vụ trực tuyến.',
        'Chỉ mục tìm hàng xóm gần đúng (**ANN — Approximate Nearest Neighbour**) đánh đổi **một chút xíu độ bao phủ (`recall`)** để lấy **tốc độ nhanh hơn hàng trăm lần**.',
        'Giống như đi tìm một quán ăn ngon ở thành phố lạ bằng **bản đồ phân tầng**: tầng trên cùng nhảy nhanh từ quận này sang quận kia (`sparse top layers`), xuống tầng dưới cùng mới rà kỹ từng con hẻm nhỏ (`dense bottom layers`) — thay vì gõ cửa hỏi từng căn nhà trong thành phố.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Chỉ mục vector ANN** giúp tìm kiếm hàng triệu đoạn trong **vài mili giây** bằng cách chấp nhận sai số rất nhỏ. Mục tiêu là **chọn đúng chỉ mục theo quy mô** và **biết cách kiểm tra xem chỉ mục có đang làm rơi mất tài liệu đúng không**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. Dưới 100k vector thì `Flat` vẫn chạy khỏe, nhưng lên hàng triệu vector là CPU quá tải.
2. Ngược lại, dùng `HNSW` với `ef_search` quá thấp khiến **tìm hụt tài liệu dù model embedding thực ra đã đặt nó ngay cạnh câu hỏi** — khiến kỹ sư tốn công đi đổi chunking và model oan!

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì **chỉ mục gần đúng (`ANN`)** là bước đánh đổi giữa **tốc độ**, **RAM** và **`recall`**. Nếu bạn không bao giờ đo chéo với **`Flat` (đáp án chuẩn tuyệt đối)**, bạn không hề biết mình đang đánh rơi bao nhiêu tài liệu.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung **HNSW trong một câu**:
> *Các tầng thưa ở trên giúp nhảy xa xuyên không gian; các tầng dày ở dưới tinh chỉnh cục bộ. Tìm kiếm đi tham lam từng tầng một nên chi phí tăng xấp xỉ **`log(N)`** thay vì `N`.*

> **Giới hạn của phép ẩn dụ:** Bản đồ thành phố chỉ có 2 chiều nên bạn luôn chắc chắn hướng đi; còn trong không gian vector nhiều chiều, tìm kiếm tham lam có thể lỡ rẽ nhầm nhánh — đó là lý do cần đo **`ANN recall@10`** so với `Flat`.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**So sánh 5 loại chỉ mục theo quy mô (`How big is it?`):**

| Chỉ mục | Cơ chế | RAM ước tính | Tốc độ | Phù hợp khi |
| --- | --- | --- | --- | --- |
| **`Flat`** | Duyệt hết, chính xác 100% | `1×` | Chậm ở quy mô lớn | **`< 100k` vectors**, làm ground truth eval |
| **`HNSW`** | Đồ thị lân cận nhiều tầng | **`1.5–2×`** | Rất nhanh | **Mặc định** cho đa số RAG tới **`~100M`** |
| **`IVF`** | Gom cụm, chỉ dò cụm gần | `~1×` | Nhanh | Tập rất lớn, **GPU (`FAISS`)** |
| **`IVF-PQ`** | IVF + mã lượng tử hóa tích | **`0.05–0.1×`** | Nhanh | **Hàng tỷ vectors**, RAM chật |
| **`DiskANN`** | Đồ thị đặt trên **SSD** | RAM thấp | Nhanh | Kho khổng lồ, ngân sách tiết kiệm |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**3 núm vặn quan trọng của `HNSW`:**
- **`M`:** số cạnh mỗi nút — cao hơn = recall tốt hơn, tốn RAM hơn (**bắt đầu từ `16`**, `32` nếu số chiều cao / cần recall cao).
- **`ef_construction`:** bề rộng tìm kiếm lúc **xây chỉ mục** — cao hơn = đồ thị tốt hơn, build chậm hơn (**`100–200`**).
- **`ef_search` / `ef`:** bề rộng tìm kiếm lúc **truy vấn** — núm chính cân bằng recall vs độ trễ (**`64–128`**, bắt buộc **`≥ k`**).

**Mẹo sản xuất & Quy tắc nhớ nhanh:**
- Đo **`ANN recall`** so với chỉ mục `Flat` trên **`1.000` câu hỏi mẫu**. Nếu **`ANN recall@10 < ~0.95`**, hãy **tăng `ef_search` TRƯỚC khi đụng vào chunking hay model**!
- **Lượng tử hóa (`int8` / `binary`)** giúp cắt **`4–32×` RAM** với chút giảm recall; có thể lấy lại độ chính xác bằng cách **chấm điểm lại (`re-score`) các ứng viên top đầu bằng vector đầy đủ**.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Hiểu loại chỉ mục rồi, giờ câu hỏi thực tế nhất của mọi đội kỹ thuật là: **Nên chọn cơ sở dữ liệu vector nào (`pgvector`, `Qdrant`, `Weaviate`, `Milvus`, `Pinecone`, `OpenSearch` hay `Chroma`)?** Hãy sang bài **08 · Vector databases**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **`< 100k`: `Flat`**; **đa số RAG tới `~100M`: `HNSW`** (`M=16`, `ef_construction=100–200`, `ef_search=64–128`).
- Luôn đo `ANN recall@10` với `Flat` trên 1.000 câu; **`< 0.95` thì tăng `ef_search` trước khi đổi model hay chunking**.
$md$,
        E'- Flat (<100k, ground truth) · HNSW (mặc định tới ~100M, RAM 1.5–2×) · IVF (GPU/FAISS) · IVF-PQ (hàng tỷ, RAM 0.05–0.1×) · DiskANN (SSD, RAM thấp).\n- 3 núm HNSW: M (16/32), ef_construction (100–200), ef_search (64–128, phải ≥ k).\n- Đo ANN recall@10 so với Flat trên 1.000 truy vấn: nếu < 0.95, tăng ef_search TRƯỚC khi sửa chunking hay embedding.\n- Quantisation int8/binary giảm 4–32× RAM; re-score top đầu bằng full-precision vectors.',
        'Khi đã chọn được chỉ mục ANN phù hợp, ta sẽ chọn Vector DB dễ vận hành nhất với năng lực lọc metadata và tìm kiếm lai của đội.',
        '{"lanes":["01 / How big is it?","02 / Use this index"],"nodes":["< 100k vectors?","Up to ~100M?","Very large / GPU?","Billions, tight RAM?","Flat","HNSW","IVF","IVF-PQ","DiskANN","Measure recall vs flat"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'ingestion-and-indexing'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c35 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l35, (VALUES
        ('RAG-07-1', 'HNSW tuning knobs', '3 thông số HNSW (M, ef_construction, ef_search)', 'M (16/32) quyết định cạnh/nút, ef_construction (100–200) lúc dựng đồ thị, ef_search (64–128, ≥k) lúc truy vấn.', 'Giúp điều chỉnh cân bằng giữa tốc độ, RAM và độ bao phủ.', 'Khi dùng HNSW trong pgvector, Qdrant, Milvus...', 'Đo với Flat trên 1.000 câu; tăng ef_search nếu recall@10 < 0.95.', 'Để ef_search nhỏ hơn k hoặc đổi model embedding khi lỗi nằm ở chỉ mục.', 1),
        ('RAG-07-2', 'Quantisation & re-scoring', 'Nén int8/binary & chấm lại', 'Nén vector xuống int8/binary cắt 4–32× RAM rồi chấm lại nhóm top bằng vector full-precision.', 'Giảm mạnh chi phí RAM ở kho dữ liệu lớn.', 'Khi chi phí RAM cho HNSW tăng cao.', 'Luôn re-score top candidates để phục hồi recall.', 'Chỉ dùng vector nén thô không re-score khiến tụt độ chính xác top-5.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l35, (VALUES
    (1, 'DEBUGGING', 'Bạn đo trên 1.000 truy vấn mẫu và thấy chỉ mục HNSW chỉ đạt `ANN recall@10 = 0.87` so với `Flat`. Bạn nên làm gì đầu tiên?', 'Xem Production tip bài 07.', 'Tăng `ef_search` (và kiểm tra `ef_search >= k`) trước khi động chạm đến chunking hay đổi model embedding — vì embedding có thể đã tìm đúng nhưng ANN bỏ sót.'),
    (2, 'REFLECTION', 'Khi nào nên dùng `Flat` ngay trên production thay vì HNSW?', 'Xem bảng so sánh 5 chỉ mục.', 'Khi kho dưới ~100k vectors (hoặc cần làm đáp án chuẩn ground truth cho bộ eval), vì Flat chính xác 100%, không tốn thêm RAM đồ thị và đủ nhanh ở quy mô nhỏ.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l36 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'rag-t08-vector-databases', '#rag-t08', 36, 9,
        '08 · Vector Databases: Cơ sở dữ liệu ít quan trọng hơn bạn nghĩ, nhưng index lọc cực quan trọng',
        'Cây quyết định nhanh chọn pgvector, Pinecone, Qdrant/Milvus, OpenSearch/Elastic hay Chroma/LanceDB, quy trình Qdrant có payload index và lỗi quét chậm ngầm.',
        20,
        'Chọn được Vector DB đội bạn vận hành ổn định nhất và tránh lỗi chí mạng là quên đánh payload index cho các trường lọc (tenant, acl, lang, date).',
        'Nhiều đội mất hàng tuần tranh cãi nên chọn Vector DB nào hot nhất, nhưng khi lên production lại bị chậm nghiêm trọng chỉ vì quên đánh chỉ mục cho trường lọc `acl` / `tenant` khiến hệ thống âm thầm quét toàn bộ dữ liệu.',
        'Cơ sở dữ liệu vector (`Vector DB`) là kho lưu trữ vector kèm metadata để tìm kiếm kết hợp lọc quyền; thực tế **năng lực lọc, hybrid search, vận hành và chi phí** quan trọng hơn tên thương hiệu DB.',
        'Giống như chọn tủ hồ sơ văn phòng: nếu công ty đã sẵn tủ **PostgreSQL** ngăn nắp (`pgvector`) cho dưới 10 triệu hồ sơ thì tận dụng ngay khỏi thuê thêm kho riêng. Dù chọn tủ nào, điều sống còn là phải **dán nhãn ngăn (`payload index`)** cho mọi cột bạn hay lọc — không thì mở tủ nào cũng phải bới từng tờ!',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Vector DB** là kho chứa chung của cả đường ống offline và online. Mục tiêu của bài là **chọn DB đội bạn vận hành tin cậy nhất** (*mọi lựa chọn dưới đây đều chạy tốt production!*) và **nhớ đánh chỉ mục cho mọi trường lọc**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
1. **Chạy theo công nghệ mới (`resume-driven DB`):** đang dùng sẵn Postgres ngon lành với 500k chunk nhưng lại dựng thêm cụm DB vector mới tốn thêm người trực.
2. **Quên `payload index`:** lọc theo `tenant`, `acl`, `lang`, `date` mà không đánh index khiến chỉ mục `ANN` siêu nhanh **âm thầm biến thành quét chậm toàn bảng (`slow scans`)**.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta hay nghĩ tốc độ chỉ do vector index (`HNSW`) quyết định, mà quên mất các truy vấn sản xuất **luôn đi kèm điều kiện lọc metadata** (`WHERE acl && user.groups`).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một chiếc xe thể thao động cơ siêu mạnh (**HNSW**) nhưng phải chạy qua trạm thu phí không có làn tự động (**bộ lọc không đánh index**): cả tuyến đường vẫn kẹt cứng đúng ở trạm thu phí!

> **Giới hạn của phép ẩn dụ:** Không phải mọi bài toán đều dùng `pgvector` được mãi — khi vượt ngưỡng `~10M` vectors hoặc lọc payload cực nặng, các engine chuyên dụng (`Qdrant`, `Milvus`) hay engine tìm kiếm (`OpenSearch`) sẽ tỏa sáng hơn.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Cây quyết định nhanh (`Your situation → Pick`):**
- **Đã chạy sẵn Postgres?** → **`pgvector`** (dưới `~10M` vectors, lọc SQL đầy đủ).
- **Cần không phải vận hành (`zero ops`)?** → **`Pinecone` / managed** (tính phí serverless).
- **Lọc nặng / quy mô lớn?** → **`Qdrant` / `Milvus`**.
- **Tìm từ khóa là cốt lõi / đã có stack search?** → **`OpenSearch` / `Elastic`**.

**Bảng so sánh đầy đủ 7 lựa chọn:**

| Lựa chọn | Loại | Hybrid / Lọc | Phù hợp nhất khi |
| --- | --- | --- | --- |
| **`pgvector`** | Extension Postgres | Hybrid với `tsvector`/`pg_search`; **full SQL filtering** | Đã dùng Postgres; **`< ~10M`** vectors |
| **`Qdrant`** | OSS + cloud | Sparse + dense; **payload filters cực giàu** | Lọc nặng, dễ tự host |
| **`Weaviate`** | OSS + cloud | Tích hợp sẵn `BM25F`; lọc tốt | Muốn trọn gói (`batteries-included`) |
| **`Milvus / Zilliz`** | OSS + cloud | Sparse + dense; lọc tốt | Quy mô cực lớn, GPU indexes |
| **`Pinecone`** | Managed | Sparse + dense; metadata filters | Zero-ops, giá serverless |
| **`OpenSearch / Elastic`** | Search engine | **BM25 tốt nhất nhóm**; lọc xuất sắc | Đã có search stack / logs |
| **`Chroma / LanceDB`** | Embedded | Cơ bản | **Prototype**, app local / edge |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Quy trình chuẩn trên Qdrant (minh họa không chú thích trong code):**
1. Tạo collection với `VectorParams(size=1536, COSINE)` và `HNSW m=16, ef_construct=128`.
2. **Tạo payload index** cho trường **`acl`** (kiểu `keyword`).
3. Upsert `PointStruct(id, vector, payload)` cho từng chunk.
4. Gọi `query_points` với `limit=20` kèm bộ lọc `must`: `acl` khớp bất kỳ nhóm nào trong `user.groups`.

**Mẹo sản xuất:** Hãy tạo **payload index trên TẤT CẢ các trường bạn dùng để lọc** (`tenant`, `acl`, `lang`, `date`).

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã hoàn tất toàn bộ **Phần II (Nạp dữ liệu & Lập chỉ mục)**! Từ bài **09 · Nguyên lý truy xuất**, ta chính thức bước sang **Phần III (Truy xuất trực tuyến)** — nơi quyết định LLM **được phép biết những gì** để trả lời câu hỏi của người dùng.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Đừng chọn DB theo trào lưu**: đã có Postgres (`<10M`) thì dùng `pgvector`; cần zero-ops dùng `Pinecone`; lọc nặng dùng `Qdrant`; quy mô cực lớn dùng `Milvus`; keyword cốt lõi dùng `OpenSearch/Elastic`.
- **Luôn đánh payload index** cho mọi cột lọc (`tenant`, `acl`, `lang`, `date`).
$md$,
        E'- Chọn DB đội bạn vận hành tin cậy nhất: pgvector (sẵn Postgres, <10M), Pinecone (zero-ops), Qdrant/Milvus (lọc nặng/scale lớn), OpenSearch/Elastic (BM25 mạnh), Chroma/LanceDB (prototype/local).\n- Bắt buộc tạo payload index trên MỌI trường lọc (tenant, acl, lang, date) để tránh biến ANN thành quét chậm.\n- Mọi lựa chọn trên đều phục vụ được RAG production.',
        'Xong Phần II (nạp dữ liệu & lập chỉ mục), ta bước sang Phần III để tối ưu bước Truy xuất trực tuyến (recall trước, precision sau).',
        '{"lanes":["01 / Your situation","02 / Pick"],"nodes":["Already run Postgres?","Need zero ops?","Heavy filters / scale?","pgvector","Pinecone / managed","Qdrant / Milvus","OpenSearch / Elastic"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'ingestion-and-indexing'
    WHERE c.slug = 'production-rag-systems'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c36 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l36, (VALUES
        ('RAG-08-1', 'Pragmatic Vector DB selection', 'Chọn Vector DB thực dụng', 'Ưu tiên DB đội bạn đã quen và vận hành ổn (pgvector, Qdrant, Pinecone, Milvus, OpenSearch) theo đúng nhu cầu lọc và quy mô.', 'Tên thương hiệu DB ít quyết định chất lượng RAG hơn parsing, chunking và hybrid/rerank.', 'Lúc chọn hạ tầng lưu trữ RAG.', 'Nếu đã có Postgres và <10M vectors, bắt đầu với pgvector.', 'Thêm một cụm DB mới phức tạp khi chưa hề cần thiết.', 1),
        ('RAG-08-2', 'Payload filtering indexes', 'Chỉ mục trên trường lọc metadata', 'Đánh payload index cho tenant, acl, lang, date trước khi chạy truy vấn lọc.', 'Không có index, lọc metadata sẽ biến ANN nhanh thành slow scan.', 'Bắt buộc trên mọi Vector DB chạy thật.', 'Kiểm tra index trên tất cả các cột xuất hiện trong must-filter.', 'Tạo xong collection và HNSW nhưng quên đánh index cho trường acl/tenant.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l36, (VALUES
    (1, 'DEBUGGING', 'Một dịch vụ RAG trên Qdrant chạy nhanh 15ms khi không lọc, nhưng vọt lên 900ms khi thêm bộ lọc theo `acl` và `tenant`. Lỗi cấu hình nào khả năng cao bị bỏ sót?', 'Xem Production tip bài 08.', 'Quên tạo payload index (ví dụ keyword index) trên các trường `acl` và `tenant`, khiến tìm kiếm ANN biến thành quét chậm.'),
    (2, 'REFLECTION', 'Dự án Spring Boot của bạn đang dùng PostgreSQL 16 sẵn và có khoảng 200.000 chunk tài liệu. Bạn chọn Vector DB nào để bắt đầu?', 'Xem cây quyết định bài 08.', 'Chọn `pgvector` ngay trong PostgreSQL hiện có (hỗ trợ hybrid với tsvector và full SQL filtering, vận hành đơn giản, đủ sức tới ~10M vectors).')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;
