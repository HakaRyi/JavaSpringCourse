WITH l13 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-overview', '#ai-agents-overview', 13, 1,
        'Tổng quan AI Agents Thực Chiến: Bản đồ từ nền tảng đến tác tử chuyên biệt',
        'Toàn cảnh bộ cẩm nang AI Agents (14 trang chủ đề có mặt trên hệ thống, bỏ qua 04, 05, 13, 18 và 19–29 không nằm trong tệp gốc) cùng 4 nguyên tắc sống còn.',
        15,
        'Hiểu rõ thứ tự học Phần I–IV của khóa AI Agents và ghi nhớ 4 luật vàng áp dụng cho mọi tác tử chạy thật.',
        'Xây dựng agent mà không có bản đồ tiến hóa khiến bạn dễ nhầm giữa vòng lặp cơ bản, bộ nhớ dài hạn, điều phối đa tác tử và tác tử chuyên biệt — dẫn đến thiết kế thừa thãi hoặc thiếu an toàn.',
        'Bộ cẩm nang AI Agents sắp xếp kiến thức từ mức tự chủ cơ bản (`autonomy dial`), cơ chế vòng lặp/gọi công cụ, suy luận/bộ nhớ/bền vững, các mẫu kiến trúc tới những tác tử chuyên biệt (lập trình, dùng máy tính, nghiên cứu).',
        'Giống như mục lục sách hướng dẫn lái xe: chương đầu dạy đạp phanh và vặn vô lăng (nền tảng), chương sau dạy đọc bản đồ và nhớ đường (suy luận & bộ nhớ), rồi mới tới đi đường cao tốc hay chở hàng chuyên dụng (mẫu & chuyên biệt).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Khóa **AI Agents Thực Chiến** tóm lược toàn bộ kỹ thuật cốt lõi để xây dựng các tác tử AI đáng tin cậy trong sản xuất. Mục tiêu của bài tổng quan là giúp bạn biết cách đọc bản đồ và ghi nhớ **4 nguyên tắc xuyên suốt** mọi bài học phía sau.

*(Ghi chú nguồn trung thực: trên sơ đồ tổng quan có nhắc đủ mục 01–18, nhưng tệp nguồn gốc không bao gồm các trang chi tiết `04 Designing tools`, `05 Context engineering`, `13 Multi-agent`, `18 Framework landscape` và phần `19–29` về build, safety, evals, ops. Tất cả 14 chủ đề có mặt sẽ được biên soạn đầy đủ.)*

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nhiều kỹ sư mới nhảy thẳng vào dựng hệ thống đa agent hoặc dùng framework lớn mà chưa nắm chắc vòng lặp gốc (`agent loop`), hợp đồng gọi công cụ (`tool_use ↔ tool_result`) hay cơ chế điểm khôi phục (`checkpoint`). Khi có lỗi, họ không biết gỡ từ đâu vì mọi thứ bị giấu sau lớp wrapper.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì mọi framework AI hiện đại thực chất đều bọc quanh **cùng một vòng lặp cốt lõi**. Học ngược từ framework xuống sẽ khiến bạn thuộc tên hàm thay vì hiểu cơ chế điều khiển, chi phí và rủi ro bên dưới.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung học nấu món phở: bạn phải nắm cách hầm xương và cân gia vị (Phần I–II) trước khi học cách điều phối cả một bếp 5 người (Phần III) hay mở xe phở lưu động (Phần IV).

> **Giới hạn của phép ẩn dụ:** Đầu bếp có thể nếm thử ngay bằng lưỡi; còn AI agent chỉ đáng tin khi có **kiểm tra ngoài đời thật** (test tự động, lược đồ JSON, trích dẫn nguồn) thay vì tự khen bài mình làm.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
Khóa học được chia làm **4 phần rõ rệt**:
- **Phần I · Nền tảng (`Foundations`):** `01` mức độ tự chủ, `02` vòng lặp agent, `03` cơ chế gọi công cụ (`tool_use ↔ tool_result`).
- **Phần II · Suy luận & Bộ nhớ (`Reasoning & memory`):** `06` lập kế hoạch, `07` tự phản chiếu & kiểm chứng, `08` bộ nhớ (đường ghi & đường đọc), `09` thực thi bền vững (checkpoints & idempotency).
- **Phần III · Các mẫu kiến trúc (`Agent patterns`):** `10` nối chuỗi & định tuyến, `11` song song & orchestrator-workers, `12` evaluator-optimizer, `14` giao thức agent-tới-agent (`A2A`).
- **Phần IV · Tác tử chuyên biệt (`Specialised agents`):** `15` coding agents, `16` computer-use & browser agents, `17` research agents & agentic RAG.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**4 quy tắc vàng áp dụng cho MỌI bài học trong khóa:**
1. **Bắt đầu từ thiết kế đơn giản nhất:** chỉ thêm một tầng phức tạp mới khi bộ đánh giá (`eval`) cho thấy cách đơn giản hơn bị lỗi.
2. **Mọi vòng lặp phải có nhiều cửa thoát:** trần số bước (`step cap`), ngân sách (`budget`), phát hiện không tiến triển (`no-progress`), và chuyển người (`human`).
3. **Ưu tiên kiểm chứng từ thế giới thật:** dùng test, schema, trích dẫn nguồn thay vì để mô hình tự chấm điểm chính mình.
4. **Coi mọi dữ liệu bên ngoài là không đáng tin cậy:** đầu ra công cụ, trang web, bộ nhớ đã lưu và thông điệp từ agent khác đều có thể chứa lệnh độc hại.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Câu hỏi đầu tiên trước khi viết bất kỳ dòng code agent nào là: **Bài toán này có thật sự cần agent không, hay một lượt gọi API cố định đã giải quyết xong 90% trường hợp?** Hãy tìm câu trả lời ở bài **01 · Mức độ tự chủ (`Autonomy dial`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Đọc theo thứ tự Phần I → IV để xây chắc nền tảng trước khi lên mẫu điều phối và agent chuyên biệt.
- Luôn giữ 4 chốt: **đơn giản trước**, **nhiều cửa thoát**, **kiểm chứng thật**, và **không tin dữ liệu ngoài**.
$md$,
        E'- 4 quy tắc xuyên suốt: đơn giản trước, mỗi vòng lặp nhiều cửa thoát, ưu tiên kiểm chứng thật (test/schema/source), coi mọi input ngoài (tool, web, memory, agent khác) là không đáng tin.\n- Người mới nên học tuần tự Phần I → II rồi mới sang Phần III → IV.',
        'Trước khi xây bất kỳ vòng lặp nào, ta cần biết cách vặn "núm xoay tự chủ" để quyết định bài toán nên dùng prompt đơn, workflow cố định hay agent.',
        '{"lanes":["01 / I · Foundations","02 / II · Reasoning & memory","03 / III · Agent patterns","04 / IV · Specialised agents","05 / V–VI · Building & production"],"nodes":["01 What an agent is","02 The agent loop","03 Tool calling","06 Planning","07 Reflection","08 Memory","09 Durable execution","10 Chaining & routing","11 Orchestrator-workers","12 Evaluator-optimizer","14 Agent-to-agent","15 Coding agents","16 Computer use","17 Research & agentic RAG"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'overview'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c13 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l13, (VALUES
        ('AG-OV-1', 'Real-world checks over self-grading', 'Ưu tiên kiểm chứng thật hơn tự chấm điểm', 'Dùng unit test, schema JSON và trích dẫn nguồn thay vì hỏi AI "bạn thấy câu trả lời ổn chưa?".', 'Mô hình rất dễ tự tin sai khi tự đánh giá chính mình.', 'Mọi vòng lặp có bước kiểm tra chất lượng.', 'Kết nối bộ kiểm chứng tất định trước khi dùng LLM judge.', 'Tin tưởng hoàn toàn vào bước tự phản chiếu không có bằng chứng ngoài.', 1),
        ('AG-OV-2', 'Untrusted external inputs', 'Nguyên tắc không tin dữ liệu bên ngoài', 'Coi output công cụ, trang web, bộ nhớ và lời agent khác là dữ liệu có thể chứa lệnh độc hại.', 'Tiêm lệnh gián tiếp có thể lan qua web, file hay cả memory dài hạn.', 'Mọi agent kết nối thế giới ngoài hoặc dùng memory.', 'Phân quyền chặt, tách biệt lệnh và dữ liệu, kiểm tra đầu ra trước khi thực thi.', 'Chấp nhận thẳng dữ liệu từ tool hay agent khác làm chỉ dẫn hệ thống.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l13, (VALUES
    (1, 'REFLECTION', 'Vì sao các nguồn dữ liệu từ "bộ nhớ dài hạn" (memory) cũng phải bị xem là đầu vào không đáng tin cậy?', 'Nhớ tới nguy cơ tiêm lệnh tồn lưu dài hạn.', 'Vì một nội dung độc hại từ phiên làm việc trước có thể đã được ghi vào memory. Nếu phiên sau đọc lại mà coi như chỉ dẫn tin cậy, cuộc tấn công sẽ tồn tại lâu dài (persistent injection).'),
    (2, 'PREDICTION', 'Một vòng lặp AI chỉ có duy nhất một điều kiện dừng là "mô hình tự nói đã xong". Điều gì chắc chắn sẽ xảy ra vào một ngày xấu trời?', 'Liên hệ tới quy tắc cửa thoát.', 'Mô hình sẽ lặp mãi không dừng cho đến khi chạm timeout hoặc đốt sạch hóa đơn API. Luôn cần step cap, budget, no-progress và escalate.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l14 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t01-autonomy-dial', '#ai-agents-t01', 14, 2,
        '01 · Agent là gì: Núm xoay tự chủ (Autonomy dial) — khi nào nên và không nên xây Agent?',
        'Phân biệt workflow (code chọn đường) với agent (mô hình chọn đường), nắm 5 mức tự chủ L0–L4 và danh sách tiêu chí rõ ràng để quyết định có xây agent hay không.',
        20,
        'Định vị chính xác mức tự chủ phù hợp cho từng bài toán từ L0 đến L4 và tránh xây agent ở nơi một quy trình cố định đã làm tốt hơn.',
        'Hiện nay dự án nào cũng thích gắn mác "AI Agent", nhưng dùng agent cho bài toán cần độ trễ dưới 2 giây hoặc đã có quy trình cố định 90% sẽ khiến hệ thống chậm, đắt gấp 10–100 lần token và khó kiểm soát.',
        'Mức độ tự chủ của AI là một **núm xoay liên tục** từ chỗ con người tự làm hết (`L0`) → code chọn đường (`Workflow`: single call, chain, router) → mô hình tự chọn công cụ theo vòng lặp (`Agent`: L2–L4).',
        'Giống như hộp số ô tô và chế độ lái: đường thẳng cao tốc quen thuộc bật giữ làn cố định (workflow) vừa êm vừa tiết kiệm xăng; chỉ khi chạy vào địa hình gồ ghề chưa biết trước mới cần tài xế linh hoạt xoay vô lăng liên tục (agent).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Hiểu đúng **tác tử (agent)** không phải là câu hỏi có/không cứng nhắc, mà là một **núm xoay tự chủ (`autonomy dial`)**. Mục tiêu của bài này là giúp bạn chọn đúng mức tự chủ: khi nào **code chọn đường (`Workflow`)** và khi nào **mô hình tự chọn đường (`Agent`)**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu vội vàng vặn núm tự chủ lên mức cao nhất cho mọi tính năng:
1. Hóa đơn token phình lên **gấp 10–100 lần** so với một lượt gọi API có cấu trúc.
2. Thời gian phản hồi kéo dài hàng chục giây trong khi giao diện chỉ cho phép **dưới ~2 giây**.
3. Không thể bảo vệ được hành động không thể hoàn tác nếu thiếu bộ kiểm thử (`eval set`) và quy trình duyệt của con người.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì mỗi bước tự chọn của mô hình đều đi kèm một lượt gọi LLM mới, mang theo toàn bộ lịch sử công cụ trước đó và mang tính xác suất. Tự chủ càng cao thì độ bất định, độ trễ và chi phí kiểm soát càng lớn.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung 5 cấp độ tự lái trong một đội giao hàng:
- **L0 — Hỗ trợ (`Assist`):** bạn tự lái xe, bản đồ chỉ gợi ý đường.
- **L1 — Quy trình (`Workflow`):** tàu điện chạy đúng đường ray cố định do kỹ sư vẽ sẵn.
- **L2 — Tác tử công cụ (`Tool agent`):** trợ lý tự tìm đồ vài bước nhưng muốn quẹt thẻ tiền lớn phải hỏi bạn duyệt.
- **L3 — Tác tử nhiệm vụ (`Task agent`):** thực tập sinh làm việc độc lập trong phòng thí nghiệm riêng (`sandbox`), xong việc nộp báo cáo (`PR`) để bạn duyệt.
- **L4 — Chạy nền (`Background`):** hệ thống tự kích hoạt khi có sự kiện, bạn định kỳ hậu kiểm kết quả (`audit`).

> **Giới hạn của phép ẩn dụ:** Khi xe đi chệch đường, tài xế có thể nhìn thấy ngay qua kính chắn gió; với agent AI, nếu bạn không có bộ **đánh giá (`eval`)** và cách **hoàn tác rẻ tiền**, bạn thậm chí không nhận ra agent đang chạy sai cho tới khi khách hàng phàn nàn.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
Tiến hóa trên sơ đồ đi từ trái sang phải (chỉ sang bước kế tiếp **khi eval chứng minh bước trước thất bại**):
1. **Một lượt gọi (`Single call`):** 1 prompt, có thể kèm RAG.
2. **Nối chuỗi (`Prompt chain`):** các bước cố định có cổng kiểm tra.
3. **Định tuyến (`Router`):** phân loại đầu vào rồi chuyển sang bộ xử lý cố định.
4. **Vòng lặp tác tử (`Agent loop`):** đường đi không đoán trước được — LLM tự chọn tool cho đến khi xong.
5. **Đa tác tử (`Multi-agent`):** cần độ rộng lớn — các agent giao việc cho nhau.

**5 mức độ tự chủ (`L0 → L4`):**
- `L0 Assist`: con người tự làm việc.
- `L1 Workflow`: code quyết định luồng, con người thiết kế đường đi.
- `L2 Tool agent`: mô hình chạy vòng lặp ngắn, người duyệt hành động rủi ro.
- `L3 Task agent`: vòng lặp dài trong sandbox, người review PR.
- `L4 Background`: kích hoạt theo sự kiện, người hậu kiểm kết quả.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)

| Nên xây Agent khi | KHÔNG nên xây Agent khi |
| --- | --- |
| Đường đi phụ thuộc vào kết quả từng bước trung gian | Một pipeline cố định đã giải quyết được **90%** trường hợp |
| Kết quả thành công **kiểm chứng được**; lỗi dễ phát hiện và **hoàn tác rẻ** | Ngân sách độ trễ **dưới ~2 giây** |
| Giá trị công việc bù đắp được chi phí **10–100× token** | Hành động **không thể đảo ngược** mà không có người duyệt, hoặc **chưa có bộ eval** |

**Quy tắc nhớ nhanh (`Rule of thumb`):** Bắt đầu bằng **1 prompt viết tốt + retrieval**; chỉ nâng cấp lên chuỗi → router → vòng lặp khi kết quả đánh giá chỉ ra thiết kế đơn giản hơn đang thất bại.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Giả sử bài toán của bạn thật sự vượt qua bộ lọc trên — đường đi phụ thuộc kết quả từng bước và đáng giá 10–100× token. Vậy **bên trong vòng lặp của một Agent thực sự chạy những bước nào và thoát ra bằng những cửa nào?** Đó là bài **02 · Vòng lặp tác tử (`Agent loop`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- `Workflow` = code chọn đường; `Agent` = mô hình chọn đường.
- Luôn đi từ **Single call → Chain → Router → Agent → Multi-agent** và chỉ leo lên khi **eval chứng minh thất bại**.
$md$,
        E'- 5 mức tự chủ L0 (Assist) → L1 (Workflow) → L2 (Tool agent) → L3 (Task agent) → L4 (Background).\n- Chỉ xây Agent khi đường đi động, kiểm chứng được, hoàn tác rẻ và đáng giá 10–100× token.\n- Đừng xây Agent nếu pipeline cố định phủ 90% ca, cần độ trễ < ~2s, hành động không đảo ngược thiếu người duyệt hoặc chưa có eval set.',
        'Khi đã xác nhận bài toán thật sự cần Agent, bước tiếp theo là mổ xẻ bên trong vòng lặp Quan sát → Suy nghĩ → Hành động và 6 điều kiện dừng bắt buộc.',
        '{"lanes":["01 / Workflows: your code chooses the path","02 / Agents: the model chooses"],"nodes":["Single call","Prompt chain","Router","Agent loop","Multi-agent"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'foundations'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c14 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l14, (VALUES
        ('AG-01-1', 'Autonomy dial (L0–L4)', 'Núm xoay tự chủ L0–L4', 'Thang đo từ người tự làm (L0), workflow cố định (L1) đến agent vòng ngắn (L2), sandbox dài (L3) và chạy nền theo sự kiện (L4).', 'Giúp chọn đúng mức kiểm soát của con người thay vì chọn cực đoan.', 'Khi khởi động mọi dự án tính năng AI mới.', 'Leo từng bậc chỉ khi có bằng chứng eval.', 'Nhảy thẳng lên L3/L4 khi chưa có eval set và cơ chế hoàn tác.', 1),
        ('AG-01-2', 'Workflow vs Agent trade-off', 'Đánh đổi Workflow vs Agent', 'Agent đổi tính linh hoạt lấy chi phí 10–100× token, độ trễ cao hơn và độ bất định lớn hơn.', 'Tránh đốt tiền và thời gian cho bài toán vốn có thể giải bằng code cố định.', 'Lúc xét duyệt kiến trúc giải pháp.', 'Nếu pipeline cố định phủ 90% trường hợp hoặc SLA < ~2s thì chọn Workflow.', 'Xây agent cho yêu cầu đơn giản vì chạy theo xu hướng.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l14, (VALUES
    (1, 'REFLECTION', 'Một tính năng gợi ý phân loại ticket phải phản hồi trong dưới 1,2 giây và 92% ticket rơi vào 6 nhóm rõ ràng. Bạn chọn Agent hay Router?', 'Kiểm tra bảng "Không nên xây Agent khi".', 'Chọn Router (L1 Workflow) với model nhỏ hoặc rules/classifier. SLA dưới ~2 giây và 92% trường hợp cố định khiến Agent vừa chậm vừa đắt vô ích.'),
    (2, 'PREDICTION', 'Một nhóm muốn cho agent tự hoàn tiền cho khách hàng (không đảo ngược) khi chưa có eval set. Rủi ro lớn nhất là gì?', 'Xem 3 điều kiện cấm xây agent.', 'Lỗi không dễ hoàn tác và không có bộ đánh giá đo lường tỷ lệ sai. Bắt buộc phải có bước người duyệt (human approval) hoặc thu hẹp về L2 với hạn mức chặt sau khi đã có eval.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l15 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t02-agent-loop', '#ai-agents-t02', 15, 3,
        '02 · Vòng lặp tác tử (The agent loop): Quan sát, suy nghĩ, hành động và 6 cửa thoát',
        'Hiểu trọn vẹn vòng lặp lõi Observe → Think → Act → Append result, cách ReAct tiến hóa lên native tool calling và 5–6 điều kiện dừng mặc định để không bao giờ quay vô tận.',
        20,
        'Xây dựng được vòng lặp agent sạch sẽ không dựa vào regex parse chữ và thiết lập đầy đủ các cửa thoát cứng.',
        'Nếu vòng lặp agent chỉ có một điều kiện thoát là "mô hình nói đã xong", nó sẽ quay vòng cho đến khi hết giờ hoặc làm cháy sạch ngân sách API.',
        'Vòng lặp tác tử (`Agent loop`) là vòng lặp cơ bản nơi mô hình quan sát mục tiêu + ngữ cảnh, suy nghĩ chọn hành động, gọi công cụ lên môi trường thật, nhận kết quả nối ngược lại ngữ cảnh và lặp cho tới khi chạm một trong các điều kiện dừng.',
        'Giống như trò chơi "nóng – lạnh" tìm đồ vật bị giấu: bạn nhìn gợi ý (`Observe`), đoán bước kế tiếp (`Think`), bước thử một bước (`Act`), nghe báo "gần hơn/xa hơn" (`Append result`), và luôn có đồng hồ bấm giờ + giới hạn số bước để hết lượt thì dừng.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Vòng lặp tác tử (`Agent loop`)** là trái tim vận hành của mọi tác tử AI: liên tục lặp **Quan sát → Suy nghĩ → Hành động → Ghi nhận kết quả** cho tới khi hoàn thành nhiệm vụ hoặc chạm chốt an toàn. Mục tiêu của bài là nắm chắc **cơ chế thoát đa cửa** và **sự khác biệt giữa ReAct cũ với tool calling hiện đại**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Cạm bẫy kinh điển nhất (`Pitfall`): viết một vòng lặp mà lối thoát duy nhất là *"mô hình nói rằng nó đã làm xong"*. Khi gặp một công cụ trả lỗi khó hiểu hoặc thiếu quyền, mô hình cứ loay hoay thử lại mãi cho tới lúc server timeout hoặc hóa đơn API tăng vọt.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì mô hình ngôn ngữ không tự theo dõi tổng số lượt đã lặp, tiền đã tiêu hay thời gian trôi qua; và ở thời kỳ đầu (`ReAct 2022`), người ta còn phải dùng biểu thức chính quy (**regex**) để bóc chữ `Thought / Action / Observation` từ văn bản tự do — chỉ cần mô hình viết lệch một dấu hai chấm là cả vòng lặp sập.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một người thợ dò tìm rò rỉ đường ống nước trong nhà: anh ta quan sát vết ẩm, nghĩ xem nên mở van nào thử, mở van xem kết quả, ghi nhận lại — và **luôn mang theo đồng hồ hẹn giờ**: quá 30 phút chưa tìm ra, hoặc kiểm tra cùng một cái van 3 lần vẫn không có manh mối thì phải dừng lại gọi kỹ sư trưởng.

> **Giới hạn của phép ẩn dụ:** Người thợ mở van chỉ thấy nước chảy ra trực tiếp; còn ở AI agent, **mọi quan sát (`observation`) đều được nhét thêm vào cửa sổ ngữ cảnh**, nên càng nhiều vòng lặp thì mỗi lượt gọi LLM sau càng đắt hơn.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
6 bước của vòng lặp trên sơ đồ:
1. **Quan sát (`Observe`):** đọc mục tiêu + ngữ cảnh + kết quả các bước trước.
2. **Suy nghĩ (`Think — LLM`):** suy luận và chọn hành động tiếp theo.
3. **Xong chưa? (`Done?`):** kiểm tra tất cả các luật dừng (`stop rules`). Nếu đạt thì **Dừng (`Stop`)**.
4. **Hành động (`Act`):** phát ra lời gọi công cụ (`tool call`).
5. **Môi trường (`Environment`):** code của bạn chạy công cụ và làm thay đổi trạng thái thật.
6. **Gắn kết quả (`Append result`):** đưa quan sát mới vào ngữ cảnh rồi quay về bước 1.

**5 điều kiện dừng khởi điểm (`Stop conditions — start with`):**
- **Hoàn thành tự nhiên (`Natural finish`):** mô hình không yêu cầu gọi công cụ nào nữa.
- **Trần số bước (`Step cap`):** khoảng **15 lượt** cho tác vụ chat, **100+ lượt** cho tác vụ chạy nền.
- **Ngân sách (`Budget`):** ví dụ **$0.50/tác vụ**; thời gian thực khoảng **60 giây** cho chat, **30 phút** cho job nền.
- **Không tiến triển (`No progress`):** lặp cùng một lệnh + cùng tham số **3 lần liên tiếp**.
- **Leo thang (`Escalate`):** mô hình gọi `ask_human` hoặc chạm luật chính sách (`policy hit`).
*(Trên sơ đồ tổng hợp còn thêm lỗi nghiêm trọng `fatal` là cửa thoát thứ 6.)*

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**ReAct xưa và nay:**
- **Năm 2022 (`ReAct`):** code phải dùng `regex` cắt văn bản tự do dạng `Thought / Action / Observation` — rất dễ vỡ.
- **Ngày nay:** dùng **gọi công cụ gốc (`native tool calling`)**; phần suy luận nằm gọn trong khối suy nghĩ riêng (`thinking blocks`); **code không bao giờ phải parse văn bản tự do để tìm lệnh gọi tool**.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Ở bước 4 và bước 6 của vòng lặp, mô hình và ứng dụng của bạn phải trao đổi liên tục bằng các khối `tool_use` và `tool_result`. Nếu trả thiếu ID, tách kết quả gọi song song thành nhiều tin nhắn hay ném exception khi tool lỗi, API sẽ từ chối ngay! Hãy sang bài **03 · Cơ chế gọi công cụ (`Tool calling mechanics`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Vòng lặp chuẩn luôn là **Observe → Think → Done? → Act → Environment → Append result**, dùng **native tool calling** thay cho regex.
- Luôn trang bị đủ cửa thoát: **không còn tool call, step cap, budget/wall-clock, no-progress (3 lần lặp), escalate/policy, fatal**.
$md$,
        E'- Luôn đặt nhiều cửa thoát: natural finish, step cap (15 chat / 100+ nền), budget ($0.50 / 60s / 30m), no-progress (3 lần trùng), escalate/policy và fatal.\n- Ngày nay dùng native tool calling + thinking blocks; code không còn parse text ReAct bằng regex.\n- Không bao giờ để "mô hình nói xong" là cửa thoát duy nhất.',
        'Khi vòng lặp đã có cửa thoát rõ ràng, ta cần nắm chính xác hợp đồng dữ liệu giữa harness và model API trong mỗi lượt gọi tool (tool_use ↔ tool_result).',
        '{"lanes":["01 / Decide","02 / Act and observe","EX / Ways to stop"],"nodes":["Observe","Think (LLM)","Done?","Append result","Environment","Act","Stop (answer · step cap · budget · human · no progress · fatal)"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'foundations'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c15 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l15, (VALUES
        ('AG-02-1', 'Multi-exit stop conditions', 'Nhiều điều kiện dừng vòng lặp', 'Kết hợp dừng tự nhiên, trần bước, trần tiền/thời gian, phát hiện lặp 3 lần và gọi người duyệt.', 'Tránh vòng lặp vô hạn làm treo app và cháy ngân sách.', 'Mọi agent loop ở môi trường chat lẫn chạy nền.', 'Chat ~15 bước / 60s; background ~100+ bước / 30 phút; dừng khi lặp cùng args 3 lần.', 'Chỉ tin vào việc mô hình tự dừng khi hoàn tất.', 1),
        ('AG-02-2', 'Native tool calling vs ReAct regex', 'Tool calling gốc vs ReAct cũ', 'Dùng cấu trúc tool_use/tool_result gốc của API và thinking blocks thay vì bóc chữ Thought/Action bằng regex.', 'Tránh lỗi hỏng parser chỉ vì mô hình đổi dấu câu.', 'Tất cả hệ thống agent xây mới hiện nay.', 'Luôn đọc trường có cấu trúc từ phản hồi API.', 'Còn copy mẫu regex Thought/Action cũ từ năm 2022.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l15, (VALUES
    (1, 'DEBUGGING', 'Agent chat của bạn bị kẹt: gọi `search_docs("timeout")` lần 1, 2, 3 đều trả rỗng rồi vẫn gọi tiếp lần 4, 5. Chốt kiểm soát nào đang thiếu?', 'Xem 5 điều kiện dừng khởi điểm.', 'Thiếu bộ phát hiện không tiến triển (no-progress): khi thấy cùng tool + cùng tham số lặp lại 3 lần liên tiếp, vòng lặp phải dừng hoặc chuyển chiến lược/báo người.'),
    (2, 'REFLECTION', 'Tại sao hướng dẫn năm 2022 (dùng regex cắt chuỗi Thought/Action/Observation) lại không còn nên dùng ngày nay?', 'So sánh độ bền vững giữa chữ tự do và native tool calling.', 'Vì bóc văn bản tự do bằng regex cực kỳ mong manh trước khác biệt nhỏ về định dạng. Ngày nay API hỗ trợ sẵn native tool calling và thinking blocks riêng biệt, giúp code an toàn và sạch hơn.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l16 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t03-tool-calling-mechanics', '#ai-agents-t03', 16, 4,
        '03 · Cơ chế gọi công cụ: Hợp đồng tool_use ↔ tool_result và tùy chọn tool_choice',
        'Hiểu chính xác luồng 6 bước giữa ứng dụng (harness), Model API và công cụ thật, 4 quy tắc hợp đồng bắt buộc và 5 chế độ tool_choice.',
        20,
        'Cài đặt đúng giao thức trao đổi tool_use/tool_result song song, biến lỗi công cụ thành quan sát (is_error) thay vì exception làm sập luồng và chọn đúng tool_choice.',
        'Nhiều lập trình viên nhầm lẫn ném exception khi một công cụ bị timeout hoặc trả từng tool_result rời rạc trong nhiều tin nhắn — khiến toàn bộ phiên API gãy vụn dù mô hình lẽ ra có thể tự xử lý lỗi đó.',
        'Hợp đồng gọi công cụ là **luật bắt tay chặt chẽ**: Model API không bao giờ tự chạy gì cả; ứng dụng của bạn chạy công cụ, kiểm tra tham số và trả đủ `tool_result` khớp đúng ID trong ngay tin nhắn `user` tiếp theo.',
        'Giống như gửi 2 phiếu yêu cầu photo song song cho văn thư: nhân viên văn thư nhận cả 2 phiếu (`id` khác nhau), làm xong 1 phiếu và phiếu kia máy kẹt giấy (`is_error`), rồi trả cả 2 kết quả **cùng một lượt trên một khay** kèm đúng mã phiếu để bạn biết nên làm gì tiếp.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Bài này đi thẳng vào **cơ chế tuần tự từng bước (`sequence`)** giữa **Ứng dụng của bạn (`harness`)**, **Model API** (không bao giờ tự chạy gì) và **Các công cụ (`tools`)** (chính code của bạn thực thi). Mục tiêu là nắm vững **hợp đồng `tool_use ↔ tool_result`** và cách điều khiển hành vi chọn công cụ bằng **`tool_choice`**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
3 lỗi code cực hay gặp khi mới viết vòng lặp agent:
1. Gặp 1 công cụ lỗi timeout liền `throw Exception` làm sập toàn bộ phiên làm việc của người dùng.
2. Khi mô hình gọi song song 2 công cụ A và B, lập trình viên gửi kết quả A ở một tin nhắn `user` rồi gửi B ở một tin nhắn `user` khác — API từ chối ngay vì sai cấu trúc cặp ID.
3. Chạy thẳng tham số mô hình sinh ra mà không kiểm tra lược đồ JSON (`JSON Schema`) trước.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì **lỗi nghiệp vụ hay timeout của công cụ là một "quan sát" (`observation`)**, không phải lỗi sập chương trình (`exception`). Nếu giấu lỗi hoặc làm đứt cặp ID giữa `tool_use` và `tool_result`, mô hình mất khả năng suy luận để thử cách khác hoặc sửa tham số.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung bạn (Model API) ngồi trong phòng chỉ có giấy bút, còn trợ lý (`harness`) cầm điện thoại gọi ra ngoài (`tools`). Bạn viết 2 tờ giấy: *"Gọi A hỏi tồn kho"* (mã #1) và *"Gọi B hỏi giá vận chuyển"* (mã #2). Trợ lý gọi song song cả hai: A trả lời được, B máy bận. Trợ lý ghi cả kết quả #1 lẫn dòng *"máy bận"* của #2 vào cùng một tờ phản hồi rồi đưa lại cho bạn quyết định bước tiếp.

> **Giới hạn của phép ẩn dụ:** Trợ lý người có thể quên mã phiếu mà bạn vẫn đoán được; còn Model API kiểm tra cấu trúc máy móc cực kỳ khắt khe — **mọi `tool_use` đều phải có `tool_result` trùng khít ID ngay ở lượt `user` kế tiếp**.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng 6 bước trên sơ đồ tuần tự (`sequence diagram`):**
1. Ứng dụng gửi `messages + tools[]` (mô tả bằng `JSON Schema`) tới Model API.
2. Model API trả về `stop_reason: tool_use` kèm **2 khối `tool_use`**.
3. Ứng dụng **kiểm tra tham số theo schema trước**, rồi chạy đồng thời cả 2 lời gọi.
4. Nhận về `result A` và `error B (timeout)`.
5. Ứng dụng trả **cả 2 `tool_result` trong cùng 1 tin nhắn `user`**, giữ nguyên ID khớp cặp, đặt **`is_error` cho B** (*lỗi là quan sát, không phải exception*).
6. Model API đọc cả hai và trả về `stop_reason: end_turn` kèm câu trả lời cuối.

**4 quy tắc vàng của hợp đồng:**
1. Mọi `tool_use` phải có một `tool_result` khớp **cùng `id`** ngay trong tin nhắn `user` kế tiếp.
2. Trả **tất cả** kết quả song song **cùng nhau trong một tin nhắn `user`**.
3. Công cụ lỗi: bật `is_error` kèm thông báo có thể hành động được; **chỉ lỗi bug của harness mới được ném exception**.
4. Luôn kiểm tra dữ liệu đầu vào trước khi thực thi; bật `strict schema mode` ở nơi nền tảng hỗ trợ.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Các chế độ `tool_choice`:**
- **`auto` (mặc định):** mô hình tự quyết định gọi hay không — dùng cho các lượt bình thường.
- **`any`:** bắt buộc gọi ít nhất một công cụ — dùng cho bước phải hành động.
- **`tool + name`:** ép gọi đúng công cụ cụ thể — dùng để trích xuất dữ liệu có cấu trúc.
- **`none`:** chỉ trả văn bản — dùng cho lượt tóm tắt cuối cùng.
- **Tắt chạy song song (`parallel off`):** ép chỉ 1 lời gọi mỗi lượt — dùng cho công cụ nhạy cảm thứ tự hoặc bị giới hạn tốc độ (`rate-limited`).

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã xong **Phần I (Nền tảng)**: hiểu núm xoay tự chủ, vòng lặp và hợp đồng gọi tool. Nhưng với các tác vụ lớn kéo dài 15–30 bước, nếu agent cứ "nghĩ tới đâu làm tới đó" thì rất dễ đi lạc hoặc bỏ sót bước cuối. Chúng ta cần chuyển sang **Phần II (Suy luận & Bộ nhớ)**, bắt đầu bằng **06 · Lập kế hoạch (`Planning`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Model API không bao giờ tự chạy công cụ**; code của bạn kiểm tra schema, chạy song song (nếu an toàn) và trả lại toàn bộ `tool_result` cùng ID trong 1 message.
- Hãy coi **lỗi công cụ là `is_error` (quan sát)** để mô hình xử lý, chỉ bug của harness mới raise exception.
$md$,
        E'- Model API không bao giờ tự thực thi; ứng dụng validate schema rồi chạy và trả toàn bộ parallel tool_result (khớp id) trong CÙNG 1 user message kế tiếp.\n- Lỗi tool → is_error kèm message rõ ràng (là observation); chỉ lỗi bug của harness mới raise exception.\n- Hiểu 5 chế độ tool_choice: auto, any, tool+name, none, và parallel off.',
        'Khi bài toán dài hơn vài bước, làm mò từng bước một rất dễ lạc hướng — ta cần cơ chế lập kế hoạch và tiêu chí done_when rõ ràng.',
        '{"lanes":["Model requests tools","Run tools","Return results"],"nodes":["Your app (harness)","Model API (never runs anything)","Tools (your code executes)","tool_use x2","validate schema + run concurrently","tool_result x2 (same ids, is_error on B)","end_turn"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'foundations'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c16 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l16, (VALUES
        ('AG-03-1', 'tool_use ↔ tool_result contract', 'Hợp đồng tool_use ↔ tool_result', 'Mọi khối tool_use phải có tool_result trùng ID nằm ngay trong một tin nhắn user kế tiếp, gom chung nếu gọi song song.', 'Giữ trạng thái đồng bộ tuyệt đối giữa API và harness.', 'Mọi vòng lặp gọi công cụ.', 'Validate schema trước khi chạy; dùng is_error thay vì raise exception cho lỗi tool.', 'Gửi rời rạc từng kết quả song song hoặc nuốt lỗi không báo is_error.', 1),
        ('AG-03-2', 'tool_choice modes', 'Các chế độ chọn công cụ', 'auto (tự do), any (phải gọi), tool+name (ép gọi 1 tool), none (chỉ text), parallel off (1 tool/lượt).', 'Kiểm soát chính xác bước nào bắt buộc hành động hay chỉ tóm tắt.', 'Khi cần ép trích xuất có cấu trúc hoặc giới hạn tốc độ tool.', 'Dùng none ở lượt chốt báo cáo cuối và parallel off cho tool phụ thuộc thứ tự.', 'Để chế độ auto ở lượt bắt buộc chỉ xuất text hoặc chạy song song tool có race condition.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l16, (VALUES
    (1, 'DEBUGGING', 'Model trả về 2 tool_use cùng lúc (tìm user và tìm đơn hàng). Code của bạn chạy tìm user xong gửi 1 user message, rồi chạy tìm đơn hàng gửi thêm 1 user message nữa. Chuyện gì xảy ra?', 'Xem quy tắc thứ 2 của hợp đồng.', 'API sẽ báo lỗi vi phạm cấu trúc hội thoại vì mọi tool_result của các lời gọi song song phải trả về cùng nhau trong MỘT tin nhắn user duy nhất kèm đúng id khớp cặp.'),
    (2, 'REFLECTION', 'Nên dùng chế độ `tool_choice` nào khi muốn (a) ép mô hình trích xuất dữ liệu bằng tool `save_invoice` và (b) buộc mô hình chỉ viết câu trả lời tóm tắt cuối cùng?', 'Tra 5 tùy chọn tool_choice.', '(a) Dùng `tool + name` (`save_invoice`). (b) Dùng `none` để chỉ trả văn bản.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l17 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t06-planning', '#ai-agents-t06', 17, 5,
        '06 · Lập kế hoạch & Chia nhỏ nhiệm vụ (Plan-and-execute)',
        'So sánh 5 cách lập kế hoạch từ rẻ đến đắt (Implicit ReAct, Todo list, Plan-and-execute, Hierarchical, Search/ToT/LATS) và vai trò sống còn của tiêu chí done_when.',
        20,
        'Chọn đúng chiến lược lập kế hoạch tương xứng chi phí và viết được các bước kế hoạch có tiêu chí done_when kiểm chứng được.',
        'Nếu giao việc dài với những bước mơ hồ kiểu "cải thiện hiệu năng hệ thống", agent sẽ hoặc không bao giờ chịu dừng, hoặc dừng sớm khi mới sửa được một nửa.',
        'Mô hình **Lập kế hoạch & Thực thi (`Plan-and-execute`)** tách riêng người vẽ kế hoạch (model mạnh ghi danh sách bước có `done_when`) khỏi người làm (model rẻ chạy từng bước và kiểm chứng).',
        'Giống như sửa nhà: kiến trúc sư trưởng (model mạnh) vẽ bảng tiến độ từng hạng mục kèm tiêu chí nghiệm thu rõ ràng (ví dụ "đèn phòng khách sáng khi bật công tắc"), còn thợ thi công (model rẻ hơn) cứ làm theo từng gạch đầu dòng. Gặp tường mục bất ngờ thì báo lại kiến trúc sư sửa kế hoạch (`Replan`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Lập kế hoạch & Chia nhỏ nhiệm vụ (`Planning & task decomposition`)** là kỹ thuật giúp agent xử lý các công việc dài mà không lạc hướng. Mục tiêu của bài là nắm chắc **5 mức tiếp cận theo chi phí** và nguyên tắc gắn **tiêu chí hoàn thành `done_when`** cho mọi bước.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu chỉ để agent tự ứng biến từng bước một trên một mục tiêu lớn:
1. Gặp thông tin bất ngờ giữa chừng, agent quên mất bức tranh tổng thể.
2. Không có thước đo hoàn thành từng bước (`done_when`) nên agent **kết thúc non** hoặc **làm mãi không dứt**.
3. Dùng mô hình đắt tiền nhất cho cả 20 bước thực thi lặt vặt gây lãng phí lớn.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì **lập kế hoạch chiến lược** và **thực thi chi tiết** đòi hỏi hai mức năng lực khác nhau. Gộp chung cả hai vào một mô hình tự ứng biến với mô tả mơ hồ khiến agent thiếu cột mốc kiểm chứng khách quan.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung chuyến leo núi dài: trưởng đoàn vạch sẵn các chặng kèm dấu hiệu nhận biết rõ ràng (*"đến mốc đá có biển đỏ 1.200m"*). Nếu gặp sạt lở giữa đường (`step failed` / `new facts`), cả đoàn dừng lại **cập nhật lại tuyến (`Replan`)** thay vì cứ cắm đầu đi tiếp theo bản đồ cũ.

> **Giới hạn của phép ẩn dụ:** Khi đi lạc ngoài đời, con người nhận ra sự khác biệt địa hình ngay; còn agent chỉ biết bước đã xong khi **`done_when` là điều kiện kiểm chứng được bằng code/tool** chứ không phải câu cảm tính.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng `Plan-and-execute` + `Replan` trên sơ đồ:**
1. Nhận **`Task`** từ người dùng.
2. **`Planner`** (model mạnh) viết ra **`Plan (state)`** gồm các bước có kiểu dữ liệu rõ ràng kèm tiêu chí **`done_when`**.
3. **`Executor`** (vòng ReAct, có thể dùng model rẻ hơn) thực thi từng bước.
4. **`Check`:** kiểm tra xem `done_when` đã đạt chưa?
   - Đạt → đánh dấu bước xong và chuyển sang bước kế tiếp (hết bước thì `Plan complete`).
   - Thất bại, xuất hiện dữ kiện mới, hoặc kết thúc sớm → kích hoạt **`Replan`** để sửa lại kế hoạch.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**5 cách tiếp cận xếp theo chi phí:**

| Cách tiếp cận | Đặc điểm & khi nào dùng | Chi phí |
| --- | --- | --- |
| **Implicit ReAct** | Nghĩ tới đâu làm tới đó; tác vụ ngắn **dưới ~10 bước** | Thấp |
| **Todo list tool** | Checklist tự đọc lại; lập trình, sửa nhiều file | Thấp |
| **Plan-and-execute** | Tác vụ dài, dùng **model rẻ làm executor** | Trung bình |
| **Hierarchical** | Chia mục tiêu con giao cho sub-agents; nghiên cứu, refactor lớn | Cao |
| **Search (ToT, LATS)** | Phân nhánh, chấm điểm, quay lui; câu đố khó, job chạy offline | Rất cao |

**Quy tắc nhớ nhanh (`Rule of thumb`):** Luôn gắn cho mỗi bước một điều kiện **`done_when`** mà executor có thể tự kiểm chứng; bước mơ hồ khiến agent không bao giờ xong hoặc xong non.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Lập kế hoạch tốt rồi, nhưng sau khi Executor làm xong một bước và nghĩ là ổn, **làm sao chắc chắn bản nháp hay đoạn code đó thật sự đạt chuẩn trước khi trả ra ngoài?** Ta cần vòng lặp kiểm chứng ở bài **07 · Tự phản chiếu & kiểm chứng (`Reflection & verification`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Tách **Planner mạnh** (viết kế hoạch có `done_when`) với **Executor rẻ** (chạy từng bước) và **Replan** khi lỗi hoặc có dữ kiện mới.
- Chọn đúng cấp lập kế hoạch trong 5 bậc chi phí từ `Implicit ReAct` đến `ToT/LATS`.
$md$,
        E'- 5 mức lập kế hoạch: Implicit ReAct (<10 bước, rẻ) → Todo list (rẻ) → Plan-and-execute (TB) → Hierarchical (cao) → Search/ToT/LATS (rất cao).\n- Tách Planner mạnh khỏi Executor rẻ và kích hoạt Replan khi lỗi hoặc xuất hiện dữ kiện mới.\n- Mọi bước trong kế hoạch bắt buộc có tiêu chí done_when kiểm chứng được.',
        'Sau khi agent thực thi xong một bước trong kế hoạch, cần có bước kiểm chứng độc lập để chắc chắn kết quả đạt chuẩn trước khi bàn giao.',
        '{"lanes":["01 / Plan and execute","EX / Replan"],"nodes":["Task","Planner","Plan (state)","Executor","Check (done_when met?)","Plan complete","Replan"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-memory'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c17 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l17, (VALUES
        ('AG-06-1', 'Plan-and-execute + Replan', 'Lập kế hoạch & Thực thi có điều chỉnh', 'Model mạnh viết kế hoạch gồm các bước kèm done_when; model rẻ thực thi và báo Replan khi lỗi hoặc đổi dữ kiện.', 'Tiết kiệm chi phí cho tác vụ dài mà vẫn giữ được hướng đi tổng thể.', 'Công việc nhiều bước kéo dài.', 'Dùng typed steps với done_when kiểm chứng được.', 'Giữ cứng kế hoạch cũ dù môi trường thực tế đã khác.', 1),
        ('AG-06-2', 'Planning cost ladder', 'Thang chi phí 5 kiểu lập kế hoạch', 'Đi từ Implicit ReAct, Todo list, Plan-and-execute, Hierarchical đến Search (ToT/LATS).', 'Tránh trả chi phí Search/Hierarchical cho bài toán ngắn dưới 10 bước.', 'Lúc chọn kiến trúc suy luận cho agent.', 'Dùng Todo list cho coding nhiều file; để ToT/LATS cho job offline.', 'Viết kế hoạch mơ hồ khiến executor không biết lúc nào xong.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l17, (VALUES
    (1, 'REFLECTION', 'Tại sao bước "Tối ưu module thanh toán" là một bước tệ trong Plan-and-execute, và bạn sẽ viết lại `done_when` thế nào?', 'Executor cần cách tự kiểm chứng khách quan.', 'Nó quá mơ hồ khiến agent không biết khi nào dừng. Nên viết lại rõ ràng, ví dụ: `done_when: benchmark API thanh toán p95 < 150ms và toàn bộ test tích hợp xanh`.'),
    (2, 'PREDICTION', 'Một tác vụ sửa bug nhỏ chỉ tốn 4 bước đọc file và chạy test. Có nên dùng Hierarchical hay Tree-of-Thoughts (ToT) không?', 'Xem thang chi phí 5 mức.', 'Không. Chi phí quá cao không cần thiết; với tác vụ dưới ~10 bước chỉ cần Implicit ReAct hoặc một Todo list đơn giản.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l18 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t07-reflection-verification', '#ai-agents-t07', 18, 6,
        '07 · Tự phản chiếu & Kiểm chứng (Reflection): Xếp hạng độ mạnh của bộ kiểm tra',
        'Hiểu 4 cấp độ mạnh của verifier (tất định → tham chiếu → trọng tài khác model → tự phê bình), 7 tín hiệu kiểm chứng và cách tránh vòng lặp dao động vô tận.',
        20,
        'Chọn được bộ kiểm chứng mạnh nhất có thể cho từng loại đầu ra và thiết kế vòng lặp sửa lỗi có trần (tối đa 3 vòng, dừng khi danh sách lỗi không giảm).',
        'Câu nói quen thuộc "hãy tự kiểm tra và làm lại cho tốt hơn" thường khiến AI quay vòng sửa đi sửa lại vô ích hoặc tự khen bản nháp lỗi là đã hoàn hảo.',
        'Vòng lặp phản chiếu (`Verify loop`) kiểm tra sản phẩm AI bằng tín hiệu cụ thể (test, schema, trích dẫn) rồi đưa **đúng danh sách lỗi chi tiết** quay lại sửa tối đa 3 vòng — hết lượt mà vẫn lỗi thì chuyển cho người (`NeedsHuman`), **không bao giờ xuất bản nháp hỏng**. ',
        'Giống như kiểm tra một bài toán lập trình: chạy trình biên dịch và bộ test (`deterministic`) đáng tin gấp trăm lần việc hỏi chính người vừa viết code *"bạn đọc lại thấy ổn chưa?"* (`self-critique`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Phản chiếu và kiểm chứng (`Reflection & verification`)** biến bước kiểm tra chất lượng từ lời khuyên mơ hồ thành **vòng lặp có giới hạn (`Generate → Verify → Pass?`)**. Mục tiêu là luôn chọn **bộ kiểm chứng mạnh nhất** và không bao giờ giao nộp một bản nháp chưa vượt qua kiểm tra.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu cho AI tự phê bình không giới hạn:
1. Vòng lặp bị **dao động (`oscillation`)**: sửa lỗi A lại làm hỏng B, sửa B lại làm hỏng A.
2. Phản hồi kiểu *"cố gắng làm lại nhé"* không giúp AI biết phải sửa dòng nào.
3. Hết lượt thử nhưng hệ thống vẫn âm thầm trả về bản nháp lỗi cho người dùng.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì **tự phê bình (`self-critique`: cùng model, cùng ngữ cảnh)** là bộ kiểm chứng **yếu nhất**: mô hình dễ lặp lại đúng điểm mù đã khiến nó sai ở lượt đầu.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung thi lấy bằng lái xe:
- Cảm biến chấm điểm đè vạch (**tất định**): chính xác tuyệt đối.
- So với đáp án mẫu (**tham chiếu**): rõ ràng đúng/sai.
- Giám khảo khác ngồi ghế phụ chấm theo thang điểm (**trọng tài độc lập**): khách quan.
- Thí sinh tự nghĩ trong đầu *"mình lái chắc ổn"* (**tự phê bình**): đáng tin thấp nhất!

> **Giới hạn của phép ẩn dụ:** Không phải tác vụ nào (như văn phong email) cũng có cảm biến tất định; lúc đó bạn mới hạ dần xuống trọng tài LLM khác model theo rubric hoặc con người.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Luồng vòng lặp trên sơ đồ:** `Generate` (viết nháp/hành động) → `Verify` (test, schema, trích dẫn) → `Pass?` (danh sách lỗi trống?) → Nếu **Có**: `Return` (xuất bản). Nếu **Không**: gửi **phê bình cụ thể**, tối đa **3 vòng**. Hết 3 vòng vẫn fail → chuyển sang **`NeedsHuman`** (*tuyệt đối không giao bản nháp fail*).

**4 cấp độ mạnh của bộ kiểm chứng (`Verifier strength`, mạnh nhất đứng đầu):**
1. **Tất định (`Deterministic`):** tests, schema, linter, thực thi code.
2. **Dựa trên tham chiếu (`Reference-based`):** so khớp với đáp án chuẩn đã biết.
3. **Trọng tài tách biệt (`Separate judge`):** model khác + bảng tiêu chí (`rubric`).
4. **Tự phê bình (`Self-critique`):** cùng model, cùng ngữ cảnh (**yếu nhất**).

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Các bộ kiểm chứng và tín hiệu tương ứng:**
- **Chạy thử thật (`Execute it`)** → sự thật gốc (`ground truth`).
- **Kiểm tra schema/kiểu (`Schema/type check`)** → cấu trúc.
- **Kiểm tra quy tắc (`Rule check`)** → chính sách (PII, tên miền, trích dẫn).
- **Đọc lại nguồn gốc (`Re-read the source`)** → độ trung thực (`faithfulness`).
- **Trọng tài LLM (`LLM judge`)** → chất lượng (3–5 tiêu chí, **dùng model khác**).
- **Đọc ngược lại (`Read-back`)** → xác nhận trạng thái; **tự nhất quán (`self-consistency`)** → phát hiện độ bất định; **con người (`human`)** → mọi trường hợp còn lại.

**Mẹo & Cạm bẫy:**
- Luôn giới hạn số vòng và **dừng sớm nếu danh sách lỗi không còn co lại**.
- Trả lại **lỗi cụ thể** (tên test, assertion, số dòng) chứ đừng bao giờ nhắn *"thử lại đi"*.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Agent đã biết lập kế hoạch và tự kiểm chứng trong **một phiên làm việc**. Nhưng khi đóng cửa sổ chat, ngày mai người dùng quay lại — **làm sao agent nhớ khách hàng vừa chuyển nhà sang Berlin hay nhớ bài học từ lần chạy trước mà không nhét toàn bộ lịch sử vào prompt?** Đó là bài **08 · Bộ nhớ (`Memory`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Dùng bộ kiểm chứng mạnh nhất có thể theo thứ tự: **tất định > tham chiếu > judge độc lập > tự phê bình**.
- Phản hồi **lỗi cụ thể**, giới hạn tối đa **3 vòng**, dừng khi lỗi hết giảm, và chuyển **`NeedsHuman`** thay vì xuất bản nháp fail.
$md$,
        E'- Độ mạnh verifier giảm dần: Deterministic (test/schema/lint) → Reference-based → Separate judge (model khác + rubric) → Self-critique (yếu nhất).\n- Luôn truyền lại lỗi cụ thể (test, assertion, dòng); dừng khi hết 3 vòng hoặc danh sách lỗi không co lại.\n- Hết vòng vẫn fail thì chuyển NeedsHuman — không bao giờ xuất bản nháp hỏng.',
        'Trong một phiên agent đã biết sửa lỗi; bước tiếp theo là giải quyết bài toán nhớ sự kiện và kinh nghiệm qua nhiều phiên làm việc bằng kiến trúc Memory.',
        '{"lanes":["01 / Verify loop","EX / Escalation"],"nodes":["Generate","Verify","Pass?","Return","NeedsHuman"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-memory'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c18 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l18, (VALUES
        ('AG-07-1', 'Verifier strength ladder', 'Thang độ mạnh bộ kiểm chứng', 'Xếp từ tất định (test/schema) → tham chiếu → judge khác model → tự phê bình cùng ngữ cảnh (yếu nhất).', 'Chọn verifier yếu khiến agent tự tin giữ nguyên lỗi.', 'Mỗi khi thiết kế bước kiểm tra chất lượng.', 'Kết hợp thực thi thật cho code và judge 3–5 tiêu chí cho nội dung mở.', 'Chỉ bảo cùng một model "tự review lại đi" rồi tin ngay.', 1),
        ('AG-07-2', 'Bounded critique & NeedsHuman', 'Vòng sửa có giới hạn & Chuyển người', 'Gửi lỗi cụ thể tối đa 3 vòng, dừng khi danh sách lỗi hết thu hẹp, fail thì chuyển NeedsHuman.', 'Tránh dao động vô hạn và xuất bản nháp hỏng.', 'Tất cả luồng reflection chạy production.', 'Đính kèm tên test, assertion, dòng lỗi chính xác.', 'Phản hồi chung chung "try again" hoặc vẫn trả draft fail khi hết vòng.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l18, (VALUES
    (1, 'DEBUGGING', 'Agent viết SQL sai tên cột nhưng dùng self-critique thì báo "SQL trông hợp lệ". Bạn nên nâng cấp verifier thế nào?', 'Xem nấc mạnh nhất của thang verifier.', 'Dùng kiểm chứng tất định (deterministic): chạy EXPLAIN hoặc thực thi dry-run trên schema thật rồi truyền thông báo lỗi database cụ thể lại cho agent sửa.'),
    (2, 'PREDICTION', 'Ở vòng 1 có 3 lỗi, vòng 2 vẫn 3 lỗi, vòng 3 vẫn 3 lỗi. Hệ thống có nên trả bản nháp vòng 3 cho người dùng không?', 'Nhớ quy tắc NeedsHuman.', 'Không. Phải dừng ngay khi danh sách lỗi không giảm (hoặc hết 3 vòng) và chuyển sang trạng thái NeedsHuman kèm báo cáo lỗi — tuyệt đối không ship bản nháp đã fail.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l19 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t08-memory', '#ai-agents-t08', 19, 7,
        '08 · Bộ nhớ Agent (Memory): Đường ghi quan trọng hơn đường đọc',
        'Phân biệt 5 loại bộ nhớ (working, short-term, semantic, episodic, procedural), 4 quy tắc đường ghi (write path) để không lưu rác và bảo mật chống tiêm lệnh qua memory.',
        25,
        'Thiết kế đúng kho lưu trữ cho từng loại bộ nhớ, biết cách cập nhật đè thông tin cũ thay vì nối thêm mù quáng và bảo vệ ranh giới tenant/user.',
        'Nhiều hệ thống chỉ lo cách *tìm* trong bộ nhớ (`read path`) mà ghi bừa mọi câu chat vào vector DB (`write path`), khiến dữ liệu mâu thuẫn chồng chất (vừa sống ở Hà Nội vừa sống ở Berlin), làm chậm phản hồi và mở cửa cho tấn công tồn lưu.',
        'Bộ nhớ của agent là kiến trúc **5 tầng lưu trữ** (ngắn hạn trong phiên + dài hạn ngoài mô hình), trong đó **đường ghi (`write path`)** quyết định xem trí nhớ sạch hay đầy rác.',
        'Giống như hồ sơ y tế điện tử: bác sĩ nhớ câu vừa nói trong buổi khám (`working`), ghi chú trên bảng kẹp (`short-term`), còn hồ sơ lưu viện tách rõ **thông tin cá nhân mới nhất** (`semantic` — chuyển nhà thì *sửa* địa chỉ cũ chứ không ghi 2 địa chỉ song song), **lịch sử các lần khám trước** (`episodic`), và **phác đồ chuẩn** (`procedural`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Bộ nhớ (`Memory`)** giải quyết việc giữ lại sự kiện, sở thích, kinh nghiệm và quy trình vượt ra ngoài một lượt gọi đơn lẻ. Mục tiêu của bài là nắm rõ **5 loại bộ nhớ**, **4 quy tắc đường ghi (`write path`)** và **yêu cầu bảo mật** khi lưu trí nhớ bền vững.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu chỉ biết *nối thêm (append)* mọi dữ kiện vào bộ nhớ:
1. Người dùng từng sống ở Hà Nội, nay báo *"tôi chuyển sang Berlin rồi"* — nếu không cập nhật đè, lần sau AI đọc thấy cả hai và trả lời sai.
2. Trích xuất bộ nhớ ngay giữa lượt trả lời làm tăng độ trễ người dùng phải chờ.
3. Kẻ xấu chèn một chỉ dẫn độc hại vào cuộc chat hôm nay, nó được lưu vào memory và **tấn công lại mọi phiên làm việc sau này**.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta coi bộ nhớ như một cái thùng đổ rác không có **nhãn thời gian, nguồn gốc, cơ chế khử trùng lặp (`dedupe`) và phạm vi phân quyền (`tenant + user namespace`)**.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung cuốn sổ danh bạ thông minh của thư ký: mỗi khi khách đổi số điện thoại, thư ký **cập nhật số mới đè lên số cũ** kèm ngày cập nhật (chứ không viết nối thêm 5 số cũ vào dưới), việc cập nhật làm **sau khi gác máy** để khách không phải chờ, và tuyệt đối **không ghi mật khẩu thẻ ngân hàng** vào sổ tay.

> **Giới hạn của phép ẩn dụ:** Danh bạ cá nhân chỉ có một người đọc; còn memory AI phục vụ nhiều khách hàng nên bắt buộc phải **gắn phạm vi `tenant + user namespace`** và cho phép người dùng **xem và xóa** dữ liệu về chính mình.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**5 loại bộ nhớ (trong prompt & ngoài mô hình):**

| Loại bộ nhớ | Nơi lưu trữ | Khi nào ghi / dùng |
| --- | --- | --- |
| **Làm việc (`Working`)** | Cửa sổ ngữ cảnh hiện tại | Mỗi lượt gọi (mất khi hết phiên) |
| **Ngắn hạn (`Short-term`)** | Checkpointer (`Postgres`, `Redis`): thread, scratchpad, plan | Mỗi bước chạy |
| **Ngữ nghĩa (`Semantic`)** | KV/document + vector index: sự kiện, sở thích, hồ sơ | Khi có sự kiện/thông tin thay đổi |
| **Sự kiện (`Episodic`)** | Vector index trên tóm tắt các lần chạy cũ | Cuối mỗi lần chạy (`end of run`) |
| **Quy trình (`Procedural`)** | File prompt, thư mục `skills/` | Sau khi con người duyệt (`after review`) |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**4 quy tắc vàng của đường ghi (`Write-path rules`):**
1. **Trích xuất sau lượt trả lời** (hoặc job nền) để không cộng thêm độ trễ cho người dùng.
2. **Cập nhật đè thay vì nối thêm (`Update instead of append`):** *"chuyển sang Berlin"* phải **thay thế** thành phố cũ.
3. **Gắn nhãn thời gian + lần chạy nguồn (`Timestamp + source run`):** cho hết hạn hoặc xác nhận lại các sự kiện cũ.
4. **Công cụ `remember/recall` phải bị khóa phạm vi** theo `tenant + user namespace`.

**Bảo mật bộ nhớ (`Security`):**
> *Bộ nhớ là một kênh lưu trữ lâu dài cho các cuộc tấn công.* Luôn kiểm tra dữ liệu ghi vào, lưu nguồn gốc (`provenance`), cho phép người dùng **xem và xóa**, và **tuyệt đối không lưu mật khẩu / credentials** trong memory.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bộ nhớ giải quyết việc nhớ thông tin qua nhiều cuộc hội thoại. Nhưng nếu một tác vụ đang chạy dở đến **bước 4/6 (vừa trừ tiền thẻ xong)** thì server sập hoặc bị deploy khởi động lại — làm sao chạy tiếp từ bước 4 mà **không trừ tiền khách hàng lần thứ hai**? Mời bạn sang bài **09 · Trạng thái, điểm khôi phục & thực thi bền vững (`Durable execution`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Chất lượng bộ nhớ do đường ghi quyết định**: chạy nền sau lượt, cập nhật đè + khử trùng lặp, gắn thời gian/nguồn gốc, cô lập theo `tenant + user`.
- Xem memory là bề mặt bảo mật: không lưu secrets, cho người dùng xem và xóa.
$md$,
        E'- 5 loại memory: Working (context), Short-term (Postgres/Redis), Semantic (KV/doc + vector), Episodic (run summaries), Procedural (prompts/skills sau review).\n- Write path: trích xuất nền sau lượt, cập nhật đè thay vì append, gắn timestamp + source run, khóa theo tenant + user namespace.\n- Bảo mật: validate khi ghi, lưu provenance, cho người dùng xem/xóa, cấm lưu credentials.',
        'Khi một tác vụ dài có thao tác ghi thật (trừ tiền, gửi email) bị crash giữa chừng, ta cần cơ chế checkpoint và thực thi bền vững để chạy tiếp an toàn.',
        '{"lanes":["01 / In the prompt","02 / Write path","03 / Long-term stores"],"nodes":["Working memory","Short-term","Extract + dedupe","Semantic","Episodic","Procedural"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-memory'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c19 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l19, (VALUES
        ('AG-08-1', 'Five memory types', '5 loại bộ nhớ Agent', 'Working (trong prompt), Short-term (checkpointer), Semantic (sự kiện/hồ sơ), Episodic (tóm tắt run cũ) và Procedural (prompts/skills).', 'Mỗi loại dữ liệu cần chu kỳ sống và kho lưu trữ phù hợp riêng.', 'Khi thiết kế agent chạy nhiều phiên.', 'Chỉ ghi Procedural memory sau khi con người review.', 'Dồn mọi thứ vào một vector DB duy nhất.', 1),
        ('AG-08-2', 'Write-path hygiene & security', 'Vệ sinh & bảo mật đường ghi bộ nhớ', 'Trích xuất sau lượt, cập nhật đè (update thay append), gắn timestamp/nguồn, namespace tenant+user và cấm lưu secrets.', 'Memory là kênh tấn công tồn lưu nếu ghi bừa hoặc thiếu kiểm tra.', 'Mọi tính năng remember/recall của agent.', 'Cho người dùng xem và xóa memory của chính mình.', 'Chỉ nối thêm mù quáng khiến thông tin cũ và mới đá nhau.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l19, (VALUES
    (1, 'DEBUGGING', 'Người dùng từng nói "tôi ở Tokyo" hồi tháng 1, tháng 12 nói "tôi chuyển sang Berlin". Agent vẫn nhắc tới Tokyo vì kho memory chỉ dùng append. Nên sửa write path thế nào?', 'Xem quy tắc số 2 và 3 của write path.', 'Cần trích xuất + khử trùng lặp sau lượt, cập nhật đè (update) địa điểm cũ bằng Berlin kèm timestamp và source run mới.'),
    (2, 'REFLECTION', 'Vì sao KHÔNG được lưu API key hoặc mật khẩu của người dùng vào semantic memory?', 'Nhớ rủi ro bảo mật memory.', 'Vì memory có thể bị đọc lại vào prompt, chia sẻ nhầm giữa tenant nếu cấu hình lỗi, hoặc bị rò rỉ qua prompt injection. Tuyệt đối không lưu credentials trong memory.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH l20 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT c.id, s.id, 'ai-agents-t09-durable-execution', '#ai-agents-t09', 20, 8,
        '09 · Trạng thái, Checkpoints & Thực thi bền vững (Durable execution)',
        'Học cách lưu checkpoint sau mỗi bước để khi worker chết giữa chừng (deploy, timeout, rate limit), hệ thống chạy lại từ đúng bước dở dang mà không trừ tiền khách hai lần.',
        25,
        'Liệt kê đúng 5 nhóm dữ liệu cần lưu trữ, hiểu nguyên tắc replay tất định (deterministic replay) + khóa chống trùng và phân biệt các công cụ (LangGraph, Temporal, Restate/DBOS/Inngest, Agent SDK).',
        'Trong sản xuất, server luôn có lúc khởi động lại, deploy mới hoặc timeout. Nếu agent vừa trừ tiền xong ở bước 4/6 rồi sập mà chạy lại từ bước 1, khách hàng sẽ bị trừ tiền lần hai và các lời gọi LLM trước đó rẽ sang nhánh hoàn toàn khác.',
        'Thực thi bền vững (`Durable execution`) là cơ chế ghi lại **điểm khôi phục (`checkpoint`)** sau mỗi bước cùng **khóa chống trùng (`idempotency key`)**, giúp tác tử sống sót qua sự cố crash và tiếp tục đúng chỗ đang dừng.',
        'Giống như nút **lưu tự động (`autosave`)** trong trò chơi nhập vai kết hợp với **biên lai có mã giao dịch duy nhất**: lỡ cúp điện thì bạn chơi tiếp đúng màn trước trạm boss chứ không phải chơi lại từ đầu, và quầy đổi vật phẩm nhìn mã biên lai biết bạn đã trả tiền rồi nên không thu tiền lần nữa.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Thực thi bền vững (`Durable execution`)** bảo vệ các luồng agent chạy dài khỏi các sự cố đời thường (deploy mới, timeout, rate limit, sập worker). Mục tiêu là đảm bảo **mọi bước đã xong được ghi nhớ lại** và **khi chạy tiếp sẽ không lặp lại tác dụng phụ nguy hiểm**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Hãy xem tình huống kinh điển trên sơ đồ: chuỗi gồm 6 bước `plan → search → fetch → charge card → email → report`. Worker bị chết ngay sau khi gửi lệnh **`charge card`** vì deploy hoặc timeout:
1. Không có checkpoint → phải chạy lại từ `plan`, tốn lại toàn bộ token.
2. Không có **`idempotency key`** → chạy lại bước 4 sẽ **trừ tiền thẻ khách 2 lần**.
3. Khi phát lại (`replay`), nếu gọi lại LLM ở bước trước thay vì đọc kết quả đã ghi, LLM trả ra nội dung khác và **kéo luồng đi sang nhánh khác hẳn**.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Bởi vì **lời gọi LLM có tính xác suất** (không đảm bảo 2 lần trả giống hệt nhau) và **môi trường cloud luôn có lỗi cục bộ**. Nếu chỉ lưu trạng thái trong bộ nhớ RAM của process, một lần restart nhỏ sẽ xóa sạch dấu vết tiến độ.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một **sổ kế toán ghi từng dòng có đánh số (`event history`)**: kế toán ghi lại kết quả từng bước đã duyệt (`key = run_id:step4`). Nếu người làm trước xin nghỉ đột ngột, người thay ca chỉ việc **đọc lại sổ** thay vì gọi điện hỏi lại khách hàng từ câu đầu tiên, và khi tới bước chuyển tiền thấy số phiếu `run_id:step4` đã đóng dấu "ĐÃ THU" thì bỏ qua an toàn.

> **Giới hạn của phép ẩn dụ:** Kế toán viên có thể gọi điện hỏi ngân hàng khi nghi ngờ; còn trong code replay tự động, bạn **phải khóa cứng nguyên tắc** không bao giờ gọi lại LLM cho bước đã hoàn tất trong nhật ký.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**5 nhóm dữ liệu bắt buộc lưu bền (`What to persist`):**
1. **Tin nhắn và kết quả công cụ** (`transcript`).
2. **Trạng thái kế hoạch / todo** và các bộ đếm bước (`step counters`).
3. **Đầu ra của mọi lời gọi có tác dụng phụ** (`side-effecting calls`).
4. **Ngân sách đã tiêu**, **phiên bản mô hình** và **phiên bản prompt**.
5. **Các yêu cầu đang chờ duyệt** (`pending approvals` — lượt chạy chỉ đang *tạm dừng*, không phải *chết*).

**3 quy tắc cho mỗi bước (`Rules for steps`):**
1. **Phát lại tất định (`Deterministic replay`):** bọc các lời gọi LLM và tool bên trong các bước đã ghi log (`recorded steps`).
2. **Khóa chống trùng (`Idempotency keys`)** trên mọi thao tác ghi theo mẫu **`run_id:step`**.
3. **Timeout theo từng bước**; retry có backoff nằm trong **runtime**, không nằm trong prompt.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Các lựa chọn công cụ hiện có (`Options`):**
- **`LangGraph checkpointers`:** chụp nhanh trạng thái (`snapshot`) sau mỗi bước đồ thị.
- **`Temporal`:** mô hình `workflow + activities` kèm lịch sử sự kiện đầy đủ.
- **`Restate`, `DBOS`, `Inngest`:** các hàm/bước thực thi bền vững (`durable functions/steps`).
- **`Agent SDK sessions`:** khôi phục lại hội thoại (`transcript`), **NHƯNG không tự bảo vệ các tác dụng phụ (`side effects`)** — bạn vẫn phải tự lo idempotency cho thao tác ghi!

**Cạm bẫy (`Pitfall`):** Khi replay, một bước LLM đã hoàn tất **bắt buộc phải trả lại kết quả đã lưu**; gọi mới lại sẽ sinh mẫu khác và rẽ nhánh sai lệch.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã đi hết **Phần II (Suy luận, kiểm chứng, bộ nhớ, thực thi bền vững)** cho một agent đơn lẻ. Bây giờ hãy bước sang **Phần III (Các mẫu kiến trúc Agent)** để nối nhiều bước, nhiều nhánh và nhiều agent lại với nhau — bắt đầu từ **10 · Nối chuỗi & định tuyến (`Prompt chaining & routing`)**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Checkpoint + `run_id:step` idempotency key + deterministic replay** là bộ ba giúp agent sống sót qua crash mà không trừ tiền hay gửi email trùng.
- Luôn nhớ phân biệt: khôi phục transcript ≠ tự động khôi phục an toàn các tác dụng phụ.
$md$,
        E'- Lưu bền 5 thứ: transcript, plan/counters, output của side-effect calls, budget/versions, và pending approvals.\n- Deterministic replay: bước LLM đã xong khi replay phải trả kết quả đã ghi, KHÔNG gọi lại LLM.\n- Mọi thao tác ghi phải có idempotency key dạng run_id:step; lưu ý Agent SDK sessions chỉ resume transcript, không bảo vệ side effects.',
        'Khi một agent đơn lẻ đã bền vững, ta bước sang Phần III để học cách phối hợp các bước và các nhánh: bắt đầu với Prompt chaining & routing.',
        '{"lanes":["01 / Run with a checkpoint after every step","EX / Crash and resume"],"nodes":["plan","search","fetch","charge card (key = run_id:step4)","email","report","Worker dies","Resume at step 4"]}'::jsonb,
        TRUE
    FROM courses c JOIN course_sections s ON s.course_id = c.id AND s.slug = 'reasoning-and-memory'
    WHERE c.slug = 'production-ai-agents'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c20 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM l20, (VALUES
        ('AG-09-1', 'Deterministic replay', 'Phát lại tất định', 'Khi khôi phục sau crash, mọi bước LLM/tool đã hoàn thành trả lại đúng kết quả đã lưu thay vì gọi lại.', 'Gọi lại LLM có thể sinh câu trả lời khác làm lệch nhánh xử lý.', 'Mọi luồng agent nhiều bước có thể bị restart giữa chừng.', 'Bọc từng lời gọi LLM/tool trong recorded step.', 'Replay bằng cách chạy lại từ đầu hàm LLM chưa lưu kết quả.', 1),
        ('AG-09-2', 'Idempotency key (run_id:step)', 'Khóa chống trùng tác dụng phụ', 'Gắn mã duy nhất run_id:step cho mỗi thao tác ghi (trừ tiền, gửi email) để retry không thực hiện 2 lần.', 'Ngăn lỗi nhân đôi giao dịch khi worker chết đúng sau khi gọi API.', 'Mọi bước ghi DB, thanh toán, gửi email, deploy.', 'Chọn Temporal / Restate / DBOS / Inngest hoặc checkpointer phù hợp.', 'Tưởng rằng resume transcript của SDK là đủ bảo vệ side effects.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM l20, (VALUES
    (1, 'DEBUGGING', 'Agent đang chạy dở thì worker bị deploy lại. Khi replay, bước 2 gọi lại LLM thay vì dùng bản ghi cũ, khiến danh sách sản phẩm khác hẳn trước khi crash. Lỗi gì đang xảy ra?', 'Xem Pitfall của bài 09.', 'Vi phạm nguyên tắc phát lại tất định (deterministic replay). Mọi lời gọi LLM đã hoàn thành phải nằm trong recorded step và trả lại đúng output đã checkpoint lúc replay.'),
    (2, 'REFLECTION', 'Trạng thái "pending approval" (chờ người duyệt) nên được coi là lỗi chết (dead) hay đang tạm dừng (paused)?', 'Xem mục 5 của What to persist.', 'Là đang tạm dừng (paused), không phải chết! Hệ thống lưu checkpoint lại, giải phóng worker và khi người duyệt bấm đồng ý mới tiếp tục từ đúng bước đó.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;
