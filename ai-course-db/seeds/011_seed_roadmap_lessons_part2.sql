WITH lesson_7 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT
        c.id, s.id,
        'roadmap-m6-orchestrator',
        '#roadmap-m6', 7, 8,
        '6 · Orchestrator: Điều phối thông minh, giữ ngân sách và tổng hợp có kiểm chứng',
        'Nắm 3 điểm kiểm tra O01–O03: phân biệt routing với orchestrator-workers, thiết kế ngân sách/circuit breaker/idempotency và dùng evaluator độc lập giữ bản tốt nhất.',
        35,
        'Chọn đúng giữa routing cố định với orchestrator-workers, cấu hình đủ 5 chiều ngân sách + circuit breaker và xây vòng lặp evaluator-optimizer có điểm dừng rõ.',
        'Với yêu cầu phức tạp biến đổi liên tục (như điều tra sự cố lan qua nhiều dịch vụ), không thể cố định trước số lượng bước con hay giao thẳng cho con người ghép tay mãi; nhưng nếu thiếu kiểm soát lỗi cục bộ và ngân sách chung, một nhánh treo có thể kéo sập cả hệ thống.',
        'Bộ điều phối (`Orchestrator`) là lớp trưởng nhóm bằng phần mềm: nhận yêu cầu lớn, tự chia thành các việc con phù hợp theo tình huống, giao cho từng worker với ngân sách chung rồi gom và chấm điểm kết quả lại.',
        'Giống như trưởng ban ứng cứu sự cố: khi mất điện toàn tòa nhà, trưởng ban gọi điện lực kiểm tra tủ tổng, gọi kỹ thuật viên kiểm tra máy phát dự phòng, hẹn mỗi đội tối đa 15 phút phải báo cáo. Đội nào mất liên lạc thì bật phương án dự phòng chứ không ngồi chờ vô tận, cuối cùng tổng hợp báo cáo dựa đúng trên bằng chứng từng đội gửi về.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Bộ điều phối (`Orchestrator`)** là mẫu kiến trúc có một **tác tử dẫn dắt (`lead/coordinator`)** lập kế hoạch, phân chia nhiệm vụ động cho các **worker** chạy trong ngữ cảnh riêng, rồi **tổng hợp và đánh giá** kết quả. Mục tiêu của mô-đun là đạt được **sự phối hợp có kiểm soát** — xem orchestrator như một hệ phân tán phải chịu được lỗi cục bộ trước khi nghĩ đến sự thông minh.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu một hệ thống điều phối nhiều nhánh AI được viết sơ sài:
1. Một worker bị timeout hoặc server quá tải (`529 overloaded`) làm treo cứng cả luồng, thậm chí cả tầng trên và tầng dưới đều retry gây bão request.
2. Khi tổng hợp kết quả, bước synthesis "tô hồng" thêm thông tin không hề có trong báo cáo của worker.
3. Vòng lặp chấm điểm – sửa lại chạy mãi không dừng dù điểm chất lượng không hề tăng thêm.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta quên mất bản chất thật: **một orchestrator thực ra là một hệ phân tán (distributed system)**. Mọi lời gọi worker đều có thể chậm, lỗi mạng, hết ngân sách hoặc trả kết quả không đầy đủ. Không có ngân sách dùng chung, bộ ngắt mạch (`circuit breaker`) và người sở hữu retry duy nhất, lỗi nhỏ ở một nhánh sẽ lan thành thảm họa toàn cục.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một **bếp trưởng** nhận đơn đặt tiệc phức tạp thay đổi theo yêu cầu khách:
- Bếp trưởng không tự thái từng củ hành, mà chia việc cho **bếp nóng**, **bếp lạnh**, **bếp bánh** (`workers`), mỗi bếp chỉ nhìn đúng phiếu món của mình.
- Nếu lò nướng bánh hỏng 3 lần liên tiếp, bếp trưởng **tạm ngắt lò** (`circuit breaker: open`) để không dồn thêm đơn vào đó và báo trước món thay thế.
- Trước khi bê lên bàn tiệc, có **người nếm thử độc lập** (`independent evaluator`) chấm theo thang điểm rõ ràng, tối đa sửa lại 3 lần và luôn giữ lại đĩa ngon nhất từng làm được (`best-so-far`).

> **Giới hạn của phép ẩn dụ:** Trong nhà bếp, mỗi món chỉ có một suất giới hạn; còn ở phần mềm AI, nếu thiếu `idempotency key`, một lần thử lại có thể tạo ra 2 bản ghi hoặc thanh toán 2 lần cho cùng một yêu cầu.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
3 chốt kiểm tra `O01–O03` biến việc điều phối thành kiến trúc production vững chắc:

### O01 · Định tuyến và điều phối worker (Routing & worker orchestration)
- **Định tuyến (`Routing`)** đi theo các nhánh **đã biết trước**; hãy luôn bắt đầu từ routing đơn giản trước.
- **Điều phối worker (`Orchestrator-workers`)** dùng khi các việc con **biến đổi động theo đầu vào** (*ví dụ:* phân loại sự cố lan qua nhiều phân hệ).
- **Hệ thống phân loại mẫu của Anthropic (`Building Effective Agents`):** nối chuỗi prompt (`prompt chaining`), định tuyến (`routing`), song song hóa (`parallelisation`: chia phần `sectioning` / bỏ phiếu `voting`), điều phối–thợ (`orchestrator-workers`), đánh giá–tối ưu (`evaluator-optimizer`) và tác tử tự chủ (`autonomous agent`).

### O02 · Thử lại và ngân sách (Retries & budgets)
- **Phân loại lỗi:** lỗi tạm thời (`429`, `529 overloaded`, `5xx`, timeout) khác với lỗi vĩnh viễn (`400 validation`, `401/403`, `404`).
- **Chiến thuật thử lại:** lùi dần theo hàm mũ kèm nhiễu (`exponential backoff + jitter`), tôn trọng `retry-after`, dùng **`idempotency keys`** cho thao tác không thể hoàn tác.
- **Bộ ngắt mạch (`Circuit breaker`):** chuyển giữa 3 trạng thái **đóng (`closed`) → mở (`open`) → mở thử lại (`half-open`)** khi một worker lỗi liên tiếp.
- **5 chiều ngân sách bắt buộc:** token, chi phí, thời gian, số bước, và độ rộng phân nhánh (`fan-out`).
- *Ví dụ:* một worker quét lỗi bị timeout → trả về kết quả tốt nhất hiện có kèm trạng thái rõ, **không bao giờ cắt ngang âm thầm (`never silent truncation`)**.

### O03 · Đánh giá và tổng hợp (Evaluator & aggregation)
- Dùng vòng lặp **đánh giá – tối ưu (`evaluator-optimizer`)** với **thang điểm có trọng số (`weighted rubric`)** và ngưỡng chấp nhận rõ ràng.
- Nên dùng **bộ đánh giá độc lập** (khác prompt, khác ngữ cảnh hoặc khác model) để tránh "tự chấm mình điểm cao".
- Luôn lưu giữ **ứng viên tốt nhất từ đầu đến giờ (`best-so-far`)** phòng khi vòng sửa sau làm tệ hơn vòng trước. (*Ví dụ:* tổng hợp khuyến nghị phát hành bản mới.)

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
Bảng cổng đánh giá (`Evaluation gateway · Orchestrator`):

| Chốt kiểm soát | Quy tắc bắt buộc |
| --- | --- |
| Điều kiện qua cổng | Hệ thống điều phối phải **thắng giải pháp đơn giản hơn** trên tập đánh giá trong đúng ngân sách; bài kiểm thử tiêm lỗi (`failure-injection`) chứng minh fallback/escalate hoạt động đúng. |
| Chống lặp vô hạn | **Ngân sách chung toàn cục** chia cho tất cả worker; vòng evaluator-optimizer tối đa (ví dụ **3 vòng**) và dừng ngay khi không cải thiện; orchestrator **không được tự sinh ra chính nó**; circuit breaker mở khi worker lỗi lặp lại. |
| Chống bịa đặt | Bước tổng hợp **chỉ được dùng các nhận định có mặt trong output của worker** (truy vết được tới worker + bằng chứng); evaluator độc lập kiểm tra nhất quán sự thật; kết quả độ tin cậy thấp phải gắn nhãn rõ. |
| Chính sách thử lại | Mỗi đường gọi chỉ có **1 chủ sở hữu retry duy nhất**; ngân sách retry toàn lượt giới hạn (ví dụ **≤10–20%** số lượt gọi tăng thêm); hết ngân sách thì trả `best-so-far` kèm trạng thái rõ. |
| Điểm mấu chốt | *Orchestrator là một hệ phân tán: hãy thiết kế cho lỗi cục bộ, áp lực ngược (`back-pressure`) và khả năng quan sát trước — sự khéo léo đứng sau.* |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Ở những bài toán phức tạp và thay đổi, ta cần `Orchestrator`. Nhưng với phần lớn quy trình nghiệp vụ lặp đi lặp lại trong doanh nghiệp (phân loại ticket → sinh test → duyệt → gửi báo cáo), **đường đi đã biết trước rồi** — dùng agent hay orchestrator vừa tốn tiền vừa khó đoán. Lúc này ta cần quay lại chọn kiến trúc có thể dự đoán trước: **7 · Workflow**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Bắt đầu từ **routing đơn giản**; chỉ nâng lên **orchestrator-workers** khi tập công việc con thật sự thay đổi động theo từng yêu cầu.
- Bảo vệ hệ thống như một **hệ phân tán**: ngân sách 5 chiều dùng chung, circuit breaker (`closed/open/half-open`), 1 chủ sở hữu retry, retry budget ≤10–20% và evaluator độc lập giữ `best-so-far`.
$md$,
        E'- Bắt đầu bằng routing cố định; chỉ nâng lên orchestrator-workers khi subtasks biến đổi động (O01).\n- Coi orchestrator là hệ phân tán: ngân sách 5 chiều, circuit breaker, idempotency keys, 1 retry owner/call path (O02).\n- Tổng hợp chỉ dùng bằng chứng từ worker; evaluator độc lập chạy bounded loop (max 3 vòng) và giữ bản best-so-far (O03).\n- Khi hết ngân sách, trả kết quả tốt nhất hiện có kèm trạng thái tường minh — tuyệt đối không cắt âm thầm.',
        'Khi đường đi nghiệp vụ đã biết trước và lặp đi lặp lại hàng nghìn lần, dùng Workflow cố định có cổng kiểm tra sẽ rẻ hơn, nhanh hơn và đáng tin hơn Orchestrator hay Agent.',
        '{"lanes":["01 / Coordinator","02 / Worker A","03 / Worker B","04 / Evaluate","EX / Budgets + failure handling"],"nodes":["Variable, complex request","O01 · Plan, route, delegate","Aggregate + synthesise","Worker A","Worker B","O03 · Evaluator","Evaluation gateway","O02 · Retries + budgets","Best partial + status"]}'::jsonb,
        TRUE
    FROM courses c
    JOIN course_sections s ON s.course_id = c.id AND s.slug = 'runtime-patterns'
    WHERE c.slug = 'l2c-l3a-ai-roadmap'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c7 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM lesson_7, (VALUES
        ('O01', 'Routing vs Orchestrator-workers', 'Định tuyến vs Điều phối worker', 'Routing chọn nhánh biết trước; Orchestrator tự chia công việc con động, giao cho worker ngữ cảnh riêng rồi tổng hợp.', 'Dùng đúng công cụ cho đúng độ phức tạp của yêu cầu.', 'Routing cho luồng rõ; Orchestrator cho điều tra sự cố đa phân hệ.', 'Chứng minh bằng eval rằng Orchestrator thắng phương án đơn giản hơn.', 'Lạm dụng Orchestrator cho việc chỉ cần một bộ phân loại if/else.', 1),
        ('O02', 'Circuit breaker & Budgets', 'Bộ ngắt mạch & Ngân sách 5 chiều', 'Giới hạn token, chi phí, thời gian, bước, fan-out và tạm ngắt worker lỗi liên tiếp theo 3 trạng thái closed/open/half-open.', 'Ngăn một nhánh lỗi làm treo cả hệ thống hoặc đốt cháy ngân sách.', 'Mọi lời gọi worker không ổn định hoặc chạy tốn kém.', 'Chỉ định đúng 1 retry owner cho mỗi đường gọi; retry budget ≤10–20%.', 'Để nhiều tầng cùng tự retry hoặc âm thầm cắt cụt kết quả khi hết tiền.', 2),
        ('O03', 'Evaluator-optimizer & Best-so-far', 'Vòng đánh giá – tối ưu độc lập', 'Dùng bộ chấm điểm độc lập theo rubric có trọng số, giới hạn số vòng sửa (≤3) và giữ lại bản tốt nhất từng có.', 'Tự chấm bài mình làm thường bỏ sót lỗi; vòng sửa sau đôi khi tệ hơn vòng trước.', 'Khi tổng hợp khuyến nghị hoặc báo cáo đa góc nhìn.', 'Dừng ngay khi hết tiến bộ; truy vết mọi ý về đúng worker nguồn.', 'Cho orchestrator tự thêm thông tin ngoài báo cáo worker lúc tổng hợp.', 3)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM lesson_7, (VALUES
    (1, 'DEBUGGING', 'Ở vòng sửa thứ 2, worker tạo bản nháp điểm 8.5/10; đến vòng thứ 3 bị sửa hỏng còn 6.2/10. Bước tiếp theo bạn trả về bản nào?', 'Nhớ chiến lược best-so-far trong O03.', 'Phải trả về bản 8.5/10 (best-so-far) và dừng ngay khi thấy điểm không cải thiện, chứ không mù quáng lấy kết quả của vòng cuối cùng.'),
    (2, 'PREDICTION', 'Một worker thanh toán bị timeout nên orchestrator không rõ giao dịch đã xong hay chưa. Nếu thử lại mà không có idempotency key, hậu quả gì xảy ra?', 'Xem O02 về thao tác không idempotent.', 'Có nguy cơ thu tiền 2 lần (trùng tác dụng phụ). Với thao tác không idempotent, bắt buộc có idempotency key hoặc kiểm tra trạng thái thật trước khi retry; nếu không thì dừng và báo người xử lý.'),
    (3, 'REFLECTION', 'Vì sao evaluator nên là một lượt gọi độc lập (khác prompt, ngữ cảnh hoặc model) thay vì hỏi lại chính worker vừa viết?', 'Nghĩ đến thiên kiến tự xác nhận của cùng một ngữ cảnh.', 'Khi dùng chung ngữ cảnh, mô hình dễ biện minh cho lỗi của chính mình. Evaluator độc lập chỉ nhìn sản phẩm và rubric chấm điểm nên khách quan hơn nhiều.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH lesson_8 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT
        c.id, s.id,
        'roadmap-m7-workflow',
        '#roadmap-m7', 8, 9,
        '7 · Workflow: Đưa giải pháp AI vào sản xuất với quy trình dễ đoán và công tắc ngắt',
        'Học 3 điểm kiểm tra W01–W03: nối chuỗi có cổng kiểm tra, song song hóa (sectioning vs voting), và sẵn sàng phát hành thật (SLO, kill switch, rollback, ghim model, DLQ).',
        35,
        'Thiết kế được quy trình nối chuỗi/định tuyến có fail-fast, phân biệt sectioning với voting và kiểm tra đủ điều kiện sẵn sàng lên production (PRR).',
        'Nhiều đội xây bản thử nghiệm bằng agent rất hào hứng nhưng khi chạy thật lại vừa chậm, vừa đắt, vừa khó dự đoán chi phí và không có nút dừng khẩn cấp hay đường quay lui (rollback) khi mô hình đổi hành vi.',
        'Quy trình cố định (`Workflow`) là luồng xử lý có các chặng rõ ràng được viết sẵn trong code, giữa mỗi chặng đều có cổng kiểm tra và nhánh xử lý ngoại lệ thay vì để AI tự quyết định đường đi.',
        'Giống như dây chuyền kiểm định chất lượng ở nhà máy: chai nước đi qua đúng trạm rửa → trạm chiết → trạm đóng nắp → trạm soi lỗi. Chai nào nắp lệch sẽ bị đá ngay sang khay lỗi (`fail fast / escalate`) ở chính trạm đó chứ không đi tiếp làm hỏng cả lô đóng thùng.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Quy trình cố định (`Workflow`)** chạy qua các bước được định nghĩa tường minh trong mã nguồn, nơi đầu ra đã kiểm chứng của bước trước chảy sang bước sau. Mục tiêu của mô-đun này là **xây dựng và bàn giao giải pháp GenAI hướng sản xuất (`production-oriented`)** — xem độ tin cậy, chi phí và khả năng vận hành chính là tính năng của sản phẩm.

*(Ghi chú nguồn: danh sách kiểm tra mô-đun gốc có nhắc thêm `W04` về vận hành trên hạ tầng được phê duyệt kèm quản lý secret, tracing và báo cáo chi phí; phần văn bản chi tiết riêng của `W04` không nằm trong tệp gốc.)*

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu đưa một bài toán lặp đi lặp lại (như phân loại ticket → sinh test case, hoặc tạo ghi chú phát hành `release notes`) lên production bằng kiểu để AI tự lo toàn bộ:
1. Bước 1 trả sai nhưng hệ thống vẫn đẩy tiếp sang bước 2, bước 3 làm lỗi dây chuyền tốn gấp 3 lần token.
2. Yêu cầu không rõ hoặc độ tự tin thấp vẫn bị AI đoán đại thay vì chuyển người xử lý.
3. Khi bản model mới đổi định dạng hoặc chi phí tăng đột biến giữa đêm, đội vận hành **không có công tắc ngắt (`kill switch`)**, không có bản cũ để **quay lui (`rollback`)** và không có **hàng đợi lỗi (`dead-letter queue`)**.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta chọn **sự linh hoạt không cần thiết** (agent) cho một bài toán vốn **đã biết trước đường đi**, đồng thời quên mất các **yêu cầu phi chức năng (`NFRs`)**: độ trễ, chi phí trên mỗi tác vụ, độ sẵn sàng và nơi lưu trữ dữ liệu (`data residency`).

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung quầy tiếp nhận hồ sơ hành chính:
- Quầy đầu kiểm tra đủ giấy tờ chưa (**cổng kiểm tra `gate check`**) — thiếu thì trả về ngay tại quầy chứ không chuyển lên phòng đóng dấu.
- Sau đó phân luồng theo loại hồ sơ (**bộ định tuyến `router`**); hồ sơ lạ hoặc khó hiểu thì chuyển sang bàn chuyên viên (**nhánh leo thang `escalate`**).
- Có hai kiểu song song hóa tại văn phòng: chia một bộ hồ sơ dày cho 3 người đọc 3 chương khác nhau (**`sectioning`**), hoặc đưa cùng một hồ sơ nhạy cảm cho 3 người đọc độc lập rồi lấy ý kiến số đông (**`voting`**).

> **Giới hạn của phép ẩn dụ:** Văn phòng hành chính thường không gặp lỗi "cập nhật phiên bản người xử lý qua đêm"; nhưng với API AI, nếu không **ghim cố định phiên bản mô hình (`model version pinning`)**, nhà cung cấp nâng cấp mô hình có thể làm thay đổi chất lượng đầu ra ngay lập tức dù bạn không sửa một dòng code nào.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
3 chốt kiểm tra `W01–W03` hoàn chỉnh một workflow chạy thật:

### W01 · Nối chuỗi prompt và định tuyến (Prompt chaining & routing)
- Chia nghiệp vụ lặp lại thành các chặng rõ ràng, đặt **cổng kiểm tra bằng code (`programmatic gate checks`)** ngay giữa mỗi chặng để **hỏng sớm (`fail fast`)** nếu đầu ra trung gian sai.
- **Bộ định tuyến (`Router`):** dùng bộ phân loại có **ngưỡng tự tin (`confidence threshold`)**; nếu gặp nhãn lạ hoặc tự tin thấp thì đi vào **nhánh dự phòng / leo thang an toàn (`safe default / escalate`)**.
- Bật **bộ nhớ đệm prompt (`prompt caching`)** cho các tiền tố lặp lại nhiều lần để giảm độ trễ và chi phí. (*Ví dụ:* phân loại ticket rồi chuyển sang chặng sinh test.)

### W02 · Quy trình song song và đánh giá (Parallel & evaluator workflows)
- **`Sectioning` (chia phần):** chia một nhiệm vụ thành các việc con khác nhau chạy song song (*ví dụ:* rà soát test và rà soát bảo mật song song).
- **`Voting` (bỏ phiếu):** chạy **cùng một nhiệm vụ nhiều lần** độc lập để tăng độ tin cậy.
- **4 chiến lược gom kết quả (`fan-in`):** gộp (`merge`), xếp hạng (`rank`), bỏ phiếu (`vote`), hoặc dùng trọng tài chấm (`judge`). Luôn theo dõi chi phí và giới hạn số vòng lặp.

### W03 · Bàn giao giải pháp GenAI thật (Shipped GenAI solution)
Một sản phẩm hoàn chỉnh ở cấp L3a kết hợp đủ đầu vào, mô hình, công cụ, kiểm tra, triển khai và giám sát, bao gồm:
- **Yêu cầu phi chức năng (`NFRs`):** độ trễ, chi phí/tác vụ, độ sẵn sàng, vị trí lưu dữ liệu (`data residency`).
- **Khả năng quan sát (`Observability`):** ghi log prompt, tool calls, lượng token và kết quả.
- **An toàn vận hành:** đường quay lui (`rollback`), **ghim phiên bản mô hình (`model version pinning`)**, công tắc ngắt (`kill switch`), và vòng nhận phản hồi người dùng. (*Ví dụ:* trợ lý viết release notes.)

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
Bảng cổng đánh giá (`Evaluation gateway · Workflow`):

| Chốt kiểm soát | Quy tắc bắt buộc |
| --- | --- |
| Điều kiện qua cổng | Vượt qua buổi rà soát sẵn sàng sản xuất (`Production Readiness Review`): bộ eval, **SLO** (độ trễ, chi phí/tác vụ), monitoring, sổ tay xử lý sự cố (`runbook`), **kill switch**, ghim phiên bản model, và duyệt bảo mật. |
| Chống lặp vô hạn | Đồ thị workflow **không có chu trình (`acyclic`)** — hoặc mọi vòng lặp đều có bộ đếm tường minh; timeout đầu-cuối cho mỗi lượt chạy; đưa mục vượt giới hạn vào **hàng đợi thư chết (`dead-letter queue — DLQ`)**. |
| Chống bịa đặt | Mỗi chặng kiểm tra cả đầu vào và đầu ra; chặng dùng dữ liệu nguồn bắt buộc trích dẫn; lấy mẫu kết quả cho người rà định kỳ; **cảnh báo trôi chất lượng (`drift alerts`)**. |
| Chính sách thử lại | Chính sách riêng từng chặng (chỉ lỗi tạm thời, tối đa **3 lần**, `backoff + jitter`); thông điệp độc hại (`poison messages`) sau giới hạn đi vào DLQ; việc chạy lại cả luồng phải do người chủ động kích hoạt và đảm bảo **idempotent**. |
| Điểm mấu chốt | *Khi đường đi đã biết rõ, hãy ưu tiên workflow dễ đoán thay vì agent; độ tin cậy, chi phí và khả năng vận hành chính là tính năng của sản phẩm.* |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã đi qua cả **4 khối nền tảng** (`Prompting`, `Skill`, `Tool Calling/MCP`, `RAG`) và **4 mẫu vận hành** (`Agent`, `Multi-agent`, `Orchestrator`, `Workflow`). Nhưng tất cả những thứ đó **chạy trên cái gì**? Mô hình AI chỉ là bộ não trả lời từng lượt đơn lẻ — ai quản lý vòng lặp, nạp Skill, chạy tool, kiểm quyền và ghi log? Đó là mảnh ghép hạ tầng duy nhất ở **8 · Harness**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Đường đi rõ → chọn Workflow** với gate check fail-fast, router có ngưỡng tự tin + fallback, và sectioning/voting khi cần song song.
- Lên production bắt buộc có: **SLO, runbook, kill switch, rollback, ghim phiên bản model, DLQ và cảnh báo drift**.
$md$,
        E'- Ưu tiên Workflow thay vì Agent khi quy trình nghiệp vụ đã biết rõ; đặt programmatic gate check để fail fast (W01).\n- Phân biệt 2 kiểu song song: sectioning (chia việc khác nhau) vs voting (chạy cùng việc nhiều lần) và 4 kiểu fan-in (merge, rank, vote, judge) (W02).\n- Đạt chuẩn Production Readiness Review: SLO, monitoring, runbook, kill switch, rollback, model version pinning, security review (W03).\n- Đồ thị acyclic (hoặc có bộ đếm rõ), lỗi vượt hạn đưa vào Dead-Letter Queue (DLQ), replay cả luồng phải thủ công & idempotent.',
        'Mọi Agent, Orchestrator, Skill hay Workflow đều cần một lớp code bọc bên ngoài để thực sự chạy được, kiểm soát quyền và ghi log — đó là 8 · Harness.',
        '{"lanes":["01 / Chain and route","02 / Parallel and evaluate","EX / Ship it"],"nodes":["Input","W01 · Stage + gate check","Router","Escalate / safe default","W02 · Fan-out","Fan-in + evaluator","W03 · Shipped GenAI solution"]}'::jsonb,
        TRUE
    FROM courses c
    JOIN course_sections s ON s.course_id = c.id AND s.slug = 'runtime-patterns'
    WHERE c.slug = 'l2c-l3a-ai-roadmap'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c8 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM lesson_8, (VALUES
        ('W01', 'Prompt chaining & routing', 'Nối chuỗi & định tuyến có cổng', 'Chia quy trình thành chặng rõ, kiểm tra đầu ra giữa mỗi chặng và định tuyến theo ngưỡng tự tin kèm nhánh escalate.', 'Tránh đẩy dữ liệu sai sang bước sau và tiết kiệm chi phí.', 'Quy trình nghiệp vụ lặp lại biết trước các nhánh.', 'Bật prompt caching cho tiền tố lặp lại; fail fast khi sai schema.', 'Bỏ qua kiểm tra trung gian hoặc không có nhánh cho đầu vào lạ.', 1),
        ('W02', 'Sectioning vs Voting', 'Chia phần song song vs Bỏ phiếu', 'Sectioning chạy nhiều việc con khác nhau cùng lúc; Voting chạy cùng một việc nhiều lần rồi gộp/chấm.', 'Tăng độ bao phủ hoặc độ chắc chắn tùy loại rủi ro.', 'Khi cần phân tích đa góc (test + security) hoặc kiểm tra độ tin cậy.', 'Chọn đúng chiến lược fan-in (merge, rank, vote, judge) và giới hạn chi phí.', 'Song song hóa mà không theo dõi ngân sách hoặc gom kết quả không tiêu chí.', 2),
        ('W03', 'Production readiness & DLQ', 'Sẵn sàng sản xuất & Hàng đợi thư chết', 'Bộ tiêu chuẩn vận hành gồm SLO, runbook, kill switch, rollback, ghim model, drift alerts và DLQ cho mục lỗi.', 'Biến bản demo chạy được thành dịch vụ sống sót ngoài đời thật.', 'Trước khi phát hành giải pháp GenAI cho người dùng cuối.', 'Giữ đồ thị acyclic và đảm bảo replay thủ công luôn idempotent.', 'Không ghim phiên bản model khiến bản cập nhật ngầm phá vỡ định dạng.', 3)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM lesson_8, (VALUES
    (1, 'REFLECTION', 'Khi nào một đội nên dùng `voting` thay vì `sectioning` trong workflow song song?', 'Hỏi xem họ đang muốn tăng tốc nhiều khía cạnh hay tăng độ chắc chắn cho cùng một quyết định.', 'Dùng sectioning khi tác vụ chia được thành các phần việc khác nhau (như kiểm tra test và bảo mật). Dùng voting khi cần chạy cùng một tác vụ nhiều lần độc lập rồi đối chiếu để giảm sai sót ngẫu nhiên.'),
    (2, 'DEBUGGING', 'Một workflow chạy ổn định suốt 2 tháng bỗng nhiên trả sai hàng loạt dù đội kỹ thuật không deploy code mới. Nguyên nhân đầu tiên cần kiểm tra theo W03 là gì?', 'Nghĩ tới thành phần nằm ngoài repo code của bạn.', 'Kiểm tra xem phiên bản mô hình (model version) có bị trôi/cập nhật tự động không vì không ghim version pinning, hoặc dữ liệu đầu vào bị drift. Cần ghim model version và bật cảnh báo drift.'),
    (3, 'PREDICTION', 'Một bản ghi đầu vào bị lỗi dị dạng khiến workflow luôn hỏng sau 3 lần retry. Nếu không có Dead-Letter Queue (DLQ), chuyện gì xảy ra với hàng đợi?', 'Nhớ tới khái niệm poison message.', 'Nó trở thành poison message chặn nghẽn hàng đợi hoặc quay vòng retry mãi gây tốn phí. Có DLQ giúp cô lập bản ghi lỗi để kỹ sư xem xét riêng trong khi các bản ghi khỏe vẫn chạy bình thường.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH lesson_9 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT
        c.id, s.id,
        'roadmap-m8-harness',
        '#roadmap-m8', 9, 10,
        '8 · Harness: Bộ khung chạy biến mô hình AI thành Skill hoặc Agent thật sự',
        'Hiểu 8 bộ phận cấu tạo của một Agent Harness, phân biệt agent harness với evaluation harness, và nắm rõ 2 điểm kiểm tra H01–H02 về cách vòng lặp và Skill sống dậy.',
        30,
        'Giải thích được vai trò của harness, liệt kê đủ 8 thành phần bên trong, biết khi nào dùng harness có sẵn thay vì tự viết và mô tả chính xác cách harness nạp và chạy một Skill.',
        'Một lời gọi API tới LLM chỉ nhận text và trả về text — bản thân nó không tự mở file, không tự chạy lệnh terminal, không tự nhớ tiến độ, không tự chặn quyền và cũng không tự dừng lại khi lặp quá nhiều.',
        'Bộ khung chạy (`Harness`) là phần mềm bao quanh mô hình ngôn ngữ để biến một lượt hỏi–đáp đơn lẻ thành một hệ thống Skill hoặc Agent chạy được thật sự, có giới hạn, phân quyền và ghi nhật ký.',
        'Hãy nghĩ như người làm kiểm thử phần mềm (`tester`): giống một bộ **test harness** (`driver + stubs + runner + reporter`) bọc quanh hệ thống cần kiểm tra. Nếu **mô hình là bộ não**, thì **harness chính là cơ thể và lan can bảo vệ**.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Bộ khung chạy (`Harness`)** là đoạn code chạy bao quanh mô hình để điều phối toàn bộ hoạt động: gửi câu lệnh, cung cấp danh sách công cụ, thực thi công cụ, nạp Skill và bộ nhớ, kiểm tra quyền hạn, cưỡng chế giới hạn và ghi lại mọi thứ đã diễn ra. Mục tiêu của mô-đun này là **hiểu, cấu hình và kiểm thử được lớp hạ tầng biến mô hình thành Skill hoặc Agent thật sự**.

Cần phân biệt hai loại harness:
- **Agent harness:** chạy agent trong công việc thực tế.
- **Evaluation harness:** chạy agent lặp đi lặp lại trên bộ kiểm thử để chấm điểm kết quả.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nhiều người mới nghĩ chỉ cần gọi model API là đã có Agent. Nhưng nếu không có harness:
1. Mô hình trả về `tool_use` *"hãy đọc file config.yml"* nhưng **không có ai đọc file hộ nó** nên mọi thứ đứng im.
2. Mô hình không tự biết nạp file `SKILL.md` nào khi khởi động hay khi nhận nhiệm vụ.
3. Không ai chặn các lệnh nguy hiểm, không ai đếm lượt lặp và cũng không có log để điều tra khi chạy sai.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì **mô hình ngôn ngữ chỉ là bộ đề xuất (proposer)**: nó chỉ đọc chuỗi đầu vào và sinh chuỗi đầu ra theo xác suất. Mọi tương tác với thế giới thật (file, shell, API, bộ đếm, phân quyền, logging) đều bắt buộc phải do một **chương trình tất định** bên ngoài thực hiện.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một **phi công giỏi bị bịt mắt ngồi trong buồng lái giả lập** — anh ta chỉ nghe trợ lý đọc thông số rồi ra quyết định *"kéo cần ga lên 30%"*. **Hệ thống cơ khí và máy tính bay** (`harness`) chính là thứ: đọc cảm biến gửi vào tai nghe, kiểm tra xem lệnh kéo ga có vượt ngưỡng an toàn không, gạt cần thật, và ghi lại hộp đen chuyến bay.

> **Giới hạn của phép ẩn dụ:** Hệ thống bay được thiết kế để giảm tối đa sự bất định trong các cảm biến vật lý; còn harness AI phải xử lý thêm việc **đóng gói văn bản ngữ cảnh** (nén/cắt lịch sử chat) và **định tuyến nạp Skill động** từ thư mục file tĩnh.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
Một **agent harness** có **8 bộ phận cốt lõi**:
1. **Bộ điều khiển vòng lặp (`Loop controller`):** gọi model, đọc `stop_reason`, quyết định chạy tiếp hay dừng.
2. **Danh bạ & bộ thực thi công cụ (`Tool registry + executor`):** liệt kê tool, kiểm tra tham số, thực thi và trả kết quả thật.
3. **Bộ quản lý ngữ cảnh (`Context manager`):** dựng từng request; cắt gọn hoặc nén lịch sử khi gần đầy.
4. **Bộ nạp kỹ năng (`Skill loader`):** chỉ hiện `name` + `description` lúc đầu; nạp `SKILL.md` và file phụ khi được chọn.
5. **Phân quyền & Hooks (`Permissions + hooks`):** `allow`, `ask`, `deny` cho từng hành động; chạy kiểm tra cố định trước và sau tool.
6. **Giới hạn (`Limits`):** số lượt tối đa, thời gian, token, chi phí, phát hiện lặp lời gọi.
7. **Trạng thái & Bộ nhớ (`State + memory`):** lưu kế hoạch, tiến độ và sự kiện bền vững ngoài cuộc chat.
8. **Bộ ghi vết (`Tracer`):** ghi mọi lời gọi model, tool, quyết định và lần chạm trần.

**Hai điểm kiểm tra của mô-đun:**

### H01 · Cơ bản về Agent Harness
- **Có sẵn (`ready-made`):** `Claude Code`, `Claude Agent SDK`.
- **Tự viết (`home-made`):** có thể chỉ là một vòng lặp Python khoảng 40 dòng quanh Messages API (*ví dụ:* nối Jira và Splunk để phân loại bug).
- **Thực hành tốt nhất:** luôn **bắt đầu với harness có sẵn**; chỉ tự viết khi cần mức kiểm soát mà harness có sẵn không đáp ứng được.

### H02 · Cách một Skill "sống dậy" bên trong Harness
Một Skill tự nó chỉ là **những file thụ động**. Harness làm nó sống dậy theo 3 mức nạp:
1. **Khởi động:** harness quét thư mục Skill và nạp **`name` + `description`** vào ngữ cảnh.
2. **So khớp:** mô hình chọn Skill phù hợp nhất với yêu cầu người dùng dựa trên `description`.
3. **Nạp & thực thi:** harness nạp `SKILL.md`; khi hướng dẫn cần đọc thêm file hoặc chạy script, mô hình thực hiện **thông qua chính công cụ file/shell của harness**.
- *Ví dụ:* một Skill thiết kế test case chạy tốt trong Claude Code vì harness cấp quyền đọc file và chạy script; nếu chạy trong harness **không có shell tool**, script của Skill đó không thể chạy được.

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
- Kiểm tra chéo: đảm bảo harness đích **cung cấp đầy đủ công cụ** mà Skill yêu cầu.
- Giữ quyền của Skill **không bao giờ rộng hơn** chính sách của harness.
- Mọi giới hạn (`turns`, `time`, `tokens`, `repeats`) và phân quyền luôn nằm trong **code của harness**, không bao giờ nằm trong prompt.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Đến đây bạn đã đi hết cả 9 mô-đun (`Prompting` → `Skill` → `Tool Calling/MCP` → `RAG` → `Agent` → `Multi-agent` → `Orchestrator` → `Workflow` → `Harness`). Giờ hãy ghép cả 9 mảnh ghép thành **một bức tranh kiến trúc đầu-cuối duy nhất** ở bài tiếp theo (`End-to-end architecture`).

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- **Mô hình quyết định làm gì; Harness quyết định nó được phép chạy thế nào.**
- Ưu tiên dùng **harness có sẵn** trước khi tự viết; mọi Skill thụ động chỉ mạnh bằng đúng bộ công cụ và chính sách quyền mà harness cung cấp.
$md$,
        E'- Harness là phần mềm bao quanh mô hình gồm 8 bộ phận: loop controller, tool registry/executor, context manager, skill loader, permissions/hooks, limits, state/memory, tracer (H01).\n- Phân biệt agent harness (chạy thật) và evaluation harness (chạy bộ kiểm thử).\n- Skill là file thụ động; harness phát hiện (metadata) → nạp SKILL.md → cung cấp tool để chạy script (H02).\n- Bắt đầu bằng harness có sẵn (Claude Code, Agent SDK) trước khi tự viết vòng lặp riêng.',
        'Khi đã nắm trọn từng mô-đun riêng lẻ, ta cần thấy rõ cách cả 9 tầng kết nối và ranh giới kiến trúc giữa chúng trong bài End-to-end architecture.',
        '{"lanes":["01 / H01 · Harness run loop","02 / H02 · A skill comes alive"],"nodes":["Context manager builds request","Model proposes","Permissions + hooks","Tool registry + executor","Tracer logs the step","Limits reached?","Startup: scan skill folders","Model matches the task","Harness loads SKILL.md","Reads files / runs scripts"]}'::jsonb,
        TRUE
    FROM courses c
    JOIN course_sections s ON s.course_id = c.id AND s.slug = 'infrastructure'
    WHERE c.slug = 'l2c-l3a-ai-roadmap'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c9 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM lesson_9, (VALUES
        ('H01', 'Agent harness', 'Bộ khung chạy tác tử', 'Lớp code bọc quanh mô hình để chạy vòng lặp, thực thi tool, quản lý ngữ cảnh, kiểm quyền, giới hạn và ghi trace.', 'Mô hình chỉ đề xuất, không tự chạy code hay tự chặn quyền được.', 'Bất cứ khi nào AI làm nhiều hơn một câu hỏi–đáp đơn lẻ.', 'Ưu tiên harness có sẵn (Claude Code, Agent SDK) trước khi tự viết.', 'Đặt giới hạn lượt lặp hay phân quyền bên trong prompt thay vì code harness.', 1),
        ('H02', 'Skill loading in harness', 'Chạy Skill trong Harness', 'Harness quét metadata lúc khởi động, nạp SKILL.md khi mô hình chọn, và cấp tool/shell để Skill chạy script.', 'Skill chỉ là file văn bản và script thụ động, không thể tự thực thi.', 'Khi đóng gói quy trình nhóm để chạy trên nhiều môi trường.', 'Kiểm tra harness đích có đủ tool và giữ quyền Skill trong ranh giới policy.', 'Giả định một Skill có script luôn chạy được trên harness không có shell tool.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM lesson_9, (VALUES
    (1, 'DEBUGGING', 'Bạn đóng gói một Skill kiểm thử có kèm `scripts/run_check.py`. Chạy trong Claude Code thì ngon lành, nhưng khi đưa sang một ứng dụng web chat không có shell tool thì Skill không chạy được kiểm tra. Tại sao?', 'Nhớ H02: Skill là file thụ động.', 'Vì Skill không tự thực thi được script; nó phụ thuộc vào công cụ do host harness cung cấp. Harness mới thiếu shell tool nên không có cách nào chạy run_check.py.'),
    (2, 'REFLECTION', 'Sự khác nhau giữa `agent harness` và `evaluation harness` là gì?', 'Một cái phục vụ người dùng thật, một cái phục vụ kiểm chứng.', 'Agent harness chạy agent để giải quyết công việc thực tế kèm quyền và bảo vệ. Evaluation harness chạy agent lặp lại trên một tập nhiệm vụ chuẩn để chấm điểm, đo độ tin cậy và so sánh phiên bản.'),
    (3, 'PREDICTION', 'Nếu bạn đưa ra lựa chọn giữa dùng Claude Agent SDK có sẵn và tự viết harness từ đầu cho một MVP mới, hướng nào nên ưu tiên?', 'Xem Best practice của H01.', 'Nên bắt đầu với harness có sẵn để thừa hưởng sẵn vòng lặp, kiểm quyền, nạp Skill, quản lý ngữ cảnh và tracer. Chỉ tự viết khi có yêu cầu kiểm soát đặc thù mà harness có sẵn không đáp ứng.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH lesson_10 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT
        c.id, s.id,
        'roadmap-x3-end-to-end-architecture',
        '#roadmap-x3', 10, 11,
        'Kiến trúc đầu-cuối: 9 tầng AI kết nối và vạch ranh giới với nhau ra sao?',
        'Ghép trọn 9 tầng vào một bản đồ kiến trúc rõ ràng và ghi nhớ 5 ranh giới dễ nhầm nhất: Harness, Skill vs Tool, Agent vs Workflow, Multi-agent vs Orchestrator, RAG vs System Prompt.',
        20,
        'Phân biệt dứt khoát ranh giới trách nhiệm giữa cả 9 tầng và biết cách lắp ghép vừa đủ cho từng bài toán thay vì cố nhồi đủ cả 9 tầng vào mọi ứng dụng.',
        'Sau khi học xong từng bài riêng lẻ, nhiều kỹ sư vẫn nhầm lẫn khi thiết kế hệ thống thật: không rõ nên dùng Skill hay Tool, Multi-agent hay Orchestrator, hoặc cố ép mọi yêu cầu phải đi qua đủ cả 9 tầng.',
        'Bản đồ kiến trúc đầu-cuối chỉ rõ **3 lớp lắp ghép** (Khối nền tảng ở trên, Mẫu vận hành ở giữa, Hạ tầng Harness bọc dưới cùng) và **ranh giới trách nhiệm** của từng cặp khái niệm dễ nhầm.',
        'Giống như lắp ráp một bộ đồ nghề Lego: bạn không nhất thiết phải gắn cả 9 mảnh vào mọi mô hình — chiếc xe đạp chỉ cần khung + bánh + phanh, còn tàu vũ trụ mới cần thêm nhiều tầng điều phối phức tạp hơn.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Trang này kết nối lại toàn bộ **9 tầng kiến trúc** của lộ trình thành một bức tranh thống nhất. Mục tiêu là giúp bạn **nhìn ra ranh giới sạch sẽ** giữa từng thành phần để thiết kế hệ thống vừa đủ, không chồng chéo trách nhiệm.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Hai sai lầm kiến trúc phổ biến nhất ở các dự án AI thực tế:
1. Nghĩ 9 tầng là **một đường ống tuần tự** mà mọi request đều bắt buộc phải chạy qua hết cả 9 tầng → hệ thống nặng nề, chậm chạp và tốn chi phí vô ích.
2. Trộn lẫn ranh giới: viết logic truy cập database vào văn bản Skill, nhét luật bảo mật bắt buộc vào kho RAG, hoặc không phân biệt nổi Multi-agent với Orchestrator.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta thiếu một **khung tham chiếu ranh giới (`architecture boundaries`)** để soi lại khi ra quyết định thiết kế. Khi không biết câu hỏi nào thuộc tầng nào, mọi tính năng đều bị dồn vào cùng một prompt hoặc một vòng lặp duy nhất.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung một công ty phần mềm:
- **Khối nền tảng** là tài liệu, cẩm nang, quyền truy cập và kho tra cứu nhân viên dùng.
- **Mẫu vận hành** là cách tổ chức làm việc: làm một mình linh hoạt (`Agent`), nhiều người làm song song (`Multi-agent`), có quản lý điều phối (`Orchestrator`), hay làm theo dây chuyền (`Workflow`).
- **Hạ tầng `Harness`** là tòa nhà, hệ thống chấm công, phân quyền thẻ từ và camera an ninh bọc quanh **tất cả** mọi người.

> **Giới hạn của phép ẩn dụ:** Trong công ty, nhân viên có thể tạm tự thương lượng lại quy định ngay trong hành lang; còn trong hệ thống AI, **ranh giới giữa các tầng phải được mã hóa rõ ràng** — mô hình không bao giờ được tự vượt ra ngoài Harness.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**3 lớp kiến trúc phối hợp theo nhu cầu từng giải pháp:**
- **Lớp 1 — Khối nền tảng (`Building blocks`):** `Prompting` (ý định, ngữ cảnh, hợp đồng đầu ra), `Skill` (quy trình tái sử dụng), `Tool Calling / MCP` (thao tác có kiểm chứng và phân quyền), `RAG` (bằng chứng kèm trích dẫn).
- **Lớp 2 — Mẫu vận hành (`Runtime patterns`):** `Agent` (1 vòng lặp, tools, stop), `Multi-agent` (nhiều phiên song song cô lập), `Orchestrator` (giao việc → worker → tổng hợp), `Workflow` (chặng cố định, gate, duyệt).
- **Lớp 3 — Hạ tầng (`Infrastructure — Harness`):** chạy tất cả mọi thứ bằng 5 khối con: `Loop controller`, `Tool executor`, `Context + skill loader`, `Permissions + hooks + limits`, và `State + tracer`.

**5 ranh giới kiến trúc bắt buộc ghi nhớ:**

| Cặp dễ nhầm | Ranh giới chuẩn |
| --- | --- |
| **Harness bọc mọi thứ** | Mọi Agent, Orchestrator và Workflow đều chạy bên trong Harness: **mô hình đề xuất, harness thực thi, giới hạn và ghi lại**. |
| **Skill vs Tool** | `Skill` là **hướng dẫn** được nạp vào ngữ cảnh; `Tool` là **thao tác** do harness thực thi. |
| **Agent vs Workflow** | `Agent` tự chọn hành động tiếp theo linh hoạt; `Workflow` đi theo luồng điều khiển định sẵn có cổng kiểm tra. |
| **Multi-agent vs Orchestrator** | `Multi-agent` là các worker làm phần việc cô lập; `Orchestrator` là người điều phối lập kế hoạch, chia việc, giữ ngân sách và tổng hợp. |
| **RAG vs System Prompt** | `RAG` tìm bằng chứng cho kiến thức bên ngoài hoặc thay đổi thường xuyên; **quy tắc luôn áp dụng** sống trong `system prompt`, `SKILL.md` hoặc code harness. |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
Lộ trình tăng độ phức tạp chuẩn khi thiết kế giải pháp mới:
> **Một prompt đơn (`Single prompt`) → Quy trình (`Workflow`) / Tác tử đơn (`Agent`) → Đa tác tử (`Multi-agent`) → Bộ điều phối (`Orchestrator`).**

Chỉ leo lên bậc cao hơn khi bài toán và số liệu đánh giá thật sự chứng minh bậc đơn giản hơn chưa đủ.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Hiểu ranh giới giữa các tầng rồi, nhưng đứng trước một bài toán cụ thể của khách hàng sáng nay, **chúng ta nên bắt đầu từ mẫu nào và khi nào mới nâng cấp?** Câu trả lời nằm ở cây quyết định của bài tiếp theo: **Choosing the right pattern**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- 9 tầng là **bộ khối lắp ghép**, không phải dây chuyền bắt buộc chạy qua đủ 9 bước.
- Nhớ chắc **5 ranh giới vàng**: Harness bọc tất cả, Skill là hướng dẫn còn Tool là hành động, Agent tự chọn bước còn Workflow đi đường cố định, Multi-agent là tay làm còn Orchestrator là quản lý, và quy tắc bắt buộc không nằm trong RAG.
$md$,
        E'- 9 tầng không phải pipeline tuần tự; mỗi giải pháp chỉ ghép đúng những tầng cần thiết.\n- Harness bọc ngoài mọi mẫu vận hành: mô hình đề xuất, harness thực thi và ghi log.\n- Ranh giới rõ: Skill (hướng dẫn) vs Tool (thao tác); Agent (động) vs Workflow (cố định); Multi-agent (thợ cô lập) vs Orchestrator (điều phối); RAG (bằng chứng động) vs System prompt/code (luật luôn áp dụng).',
        'Đã rõ cách 9 tầng ghép với nhau, câu hỏi tiếp theo là đứng trước một bài toán thật thì bắt đầu bằng mẫu nào và khi nào mới leo thang lên mẫu phức tạp hơn.',
        '{"lanes":["01 / Building blocks","02 / Runtime patterns","EX / Infrastructure"],"nodes":["Prompting","Skill","Tool Calling / MCP","RAG","Agent","Multi-agent","Orchestrator","Workflow","Loop controller","Tool executor","Context + skill loader","Permissions + hooks + limits","State + tracer"]}'::jsonb,
        TRUE
    FROM courses c
    JOIN course_sections s ON s.course_id = c.id AND s.slug = 'cross-cutting'
    WHERE c.slug = 'l2c-l3a-ai-roadmap'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c10 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM lesson_10, (VALUES
        ('X3-1', 'Architecture boundaries', 'Ranh giới kiến trúc 9 tầng', 'Phân định rõ trách nhiệm của Building blocks, Runtime patterns và Harness để không trộn lẫn vai trò.', 'Tránh hệ thống nặng nề, đặt sai chỗ quy tắc bảo mật hoặc gọi nhầm khái niệm.', 'Khi phác thảo sơ đồ hệ thống AI mới hoặc review kiến trúc.', 'Lắp vừa đủ tầng cần dùng; leo thang từ prompt đơn lên dần khi có bằng chứng.', 'Ép mọi bài toán nhỏ phải đi qua đủ cả 9 tầng như pipeline cố định.', 1),
        ('X3-2', 'Skill vs Tool & RAG vs Prompt', 'Phân biệt Skill/Tool và RAG/Prompt', 'Skill là hướng dẫn vào context, Tool là hành động harness chạy; RAG lấy bằng chứng động, Prompt/Code giữ luật luôn áp dụng.', 'Đặt đúng loại tri thức vào đúng chỗ sẽ tăng độ chính xác và an toàn.', 'Khi quyết định nơi lưu một quy trình, luật bảo mật hay tài liệu.', 'Luật bắt buộc đưa vào code/hook/system prompt; dữ liệu thay đổi đưa vào RAG.', 'Cất luật bảo mật trong kho RAG hoặc nhồi tài liệu động vào system prompt.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM lesson_10, (VALUES
    (1, 'REFLECTION', 'Nếu một ứng dụng chỉ cần phân loại bình luận người dùng thành Tích cực/Tiêu cực/Trung tính, bạn có cần dựng đủ cả 9 tầng không?', 'Nhớ bản chất bộ khối lắp ghép và lộ trình leo thang.', 'Không. Chỉ cần 1 lệnh Prompting có schema validation và eval đơn giản (chạy trong harness cơ bản gọi API). Thêm Skill, RAG hay Multi-agent lúc này chỉ làm chậm và tốn chi phí.'),
    (2, 'DEBUGGING', 'Trong cuộc họp thiết kế, một bạn nói: "Multi-agent và Orchestrator thực ra giống hệt nhau." Bạn sẽ giải thích ranh giới khác biệt bằng một câu ngắn như thế nào?', 'Ai là đôi tay làm việc cô lập, ai là người quản lý?', 'Multi-agent là các đôi tay worker thực thi phần việc độc lập trong không gian cô lập; Orchestrator là người quản lý lập kế hoạch, phân chia ngân sách, gọi các worker và tổng hợp kết quả.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH lesson_11 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT
        c.id, s.id,
        'roadmap-x2-choosing-a-pattern',
        '#roadmap-x2', 11, 12,
        'Chọn đúng mẫu kiến trúc: Bắt đầu đơn giản, chỉ leo thang khi có bằng chứng',
        'Cây quyết định 6 câu hỏi để chọn ngay giữa Prompting, Workflow, Agent, Multi-agent, Orchestrator hay RAG, kèm 6 nguyên tắc vàng của kiến trúc sư AI.',
        20,
        'Áp dụng được cây quyết định 6 câu hỏi để chọn mẫu kiến trúc tối giản phù hợp cho từng bài toán thật và nêu đủ 6 nguyên tắc thiết kế cốt lõi.',
        'Xu hướng phổ biến là chọn mẫu nghe "oai" nhất (Agent, Multi-agent) ngay cả cho việc đơn giản, dẫn tới hệ thống chậm, đắt, dễ hỏng và rất khó debug.',
        'Đây là tấm bảng quyết định nhanh giúp bạn trả lời câu hỏi *"Bài toán này nên bắt đầu từ mẫu nào và khi nào mới nâng cấp?"* dựa trên 6 nguyên tắc kiến trúc AI.',
        'Giống như chọn phương tiện đi lại: sang nhà hàng xóm thì đi bộ (`single prompt`), đi làm theo tuyến đường quen mỗi sáng thì đi tàu điện (`workflow`), còn đi dã ngoại chưa rõ đường thì tự lái xe có bản đồ (`agent`). Không ai lấy trực thăng bay sang tiệm tạp hóa đầu ngõ.',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
Trang này đưa ra **cây quyết định chọn mẫu kiến trúc** và **6 nguyên tắc cốt lõi của kiến trúc sư AI**. Mục tiêu là luôn **chọn mẫu đơn giản nhất đáp ứng được yêu cầu**, và chỉ leo thang khi bằng chứng đánh giá cho thấy cần thiết.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nhiều dự án bị đội chi phí và trễ tiến độ vì hai lý do ngược nhau:
- **Làm phức tạp quá sớm (`over-engineering`):** dùng Multi-agent cho công việc vốn chỉ cần một chuỗi 2 prompt cố định.
- **Đánh đổi mù quáng:** chỉ báo cáo độ chính xác trên vài câu demo đẹp mà không báo cáo kèm chi phí, độ trễ và rủi ro vận hành.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta chọn kiến trúc theo **công nghệ đang hot** thay vì hỏi đúng bản chất bài toán: đường đi có biết trước không, có cần gọi tool không, có phần việc độc lập không và dữ liệu có riêng tư/hay thay đổi không.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung việc mở một quán nước nhỏ: ngày đầu bạn chỉ cần một quầy pha chế duy nhất (`single call`); đông khách theo giờ thì xếp dây chuyền (`workflow`); có đơn đặt tiệc đặc biệt mới giao thêm người linh hoạt (`agent` / `multi-agent`); chuỗi 10 chi nhánh mới cần ban điều phối (`orchestrator`).

> **Giới hạn của phép ẩn dụ:** Trong kinh doanh quán nước, thêm nhân viên có thể đào tạo lại nhanh; trong AI, mỗi lần tăng độ phức tạp kiến trúc đồng nghĩa bạn phải xây thêm **bộ kiểm thử, giới hạn ngân sách và hệ thống quan sát** tương ứng — nếu không sẽ mất kiểm soát chi phí.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**Cây quyết định 6 câu hỏi ("Nếu tác vụ… → Bắt đầu với → Leo thang lên"):**

| Câu hỏi kiểm tra | Nếu **Có** → Bắt đầu với | Khi nào **Leo thang lên** |
| --- | --- | --- |
| 1. Một prompt đơn là đủ? | **Prompting (1 lượt gọi)** | Thêm `Skill` nếu quy trình lặp lại được |
| 2. Cần tool, **đường đi đã biết**? | **Workflow (chain, route)** | Thêm cổng kiểm tra và nhánh song song khi cần |
| 3. Cần tool, **đường đi chưa biết**? | **Agent (1 vòng lặp)** | Lên Multi-agent nếu tràn ngữ cảnh / việc độc lập |
| 4. Có việc con song song độc lập? | **Multi-agent** | Lên Orchestrator khi các worker cần điều phối |
| 5. Cần lập kế hoạch + giao việc động? | **Orchestrator** | Giữ lại nhưng **giới hạn** độ sâu, fan-out và ngân sách |
| 6. Dữ liệu riêng tư, hay thay đổi? | **RAG như một công cụ** | Lên **Agentic RAG** khi agent cần tự tinh chỉnh truy vấn |

*(Nhắc lại câu chốt dễ nhớ: **Multi-agent là đôi tay; Orchestrator là người quản lý.**)*

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**6 nguyên tắc vàng của kiến trúc sư AI (`Architect principles`):**
1. **Đơn giản trước (`Simplicity first`):** `single call → workflow → agent → multi-agent`; chỉ leo thang khi eval chứng minh có lợi.
2. **Tất định bọc ngoài xác suất (`Determinism around probability`):** mô hình đề xuất; code kiểm tra, giới hạn, phân quyền và quyết định lúc dừng.
3. **Phát triển hướng đánh giá (`Evaluation-driven development`):** viết bộ eval trước khi viết tính năng; mọi lỗi trên production phải biến thành một bài test mới.
4. **Đóng an toàn và lộ rõ lỗi (`Fail closed and visibly`):** khi nghi ngờ, hỏi người hoặc trả về trạng thái một phần tường minh — tuyệt đối không đoán mò tự tin.
5. **Phòng thủ nhiều lớp (`Defence in depth`):** prompt, schema, phân quyền, hooks, sandbox và review mỗi lớp bắt một loại lỗi khác nhau.
6. **Đo lường sự đánh đổi (`Measure the trade-off`):** mọi quyết định thiết kế phải báo cáo đủ cả **4 chỉ số cùng lúc: chất lượng, chi phí, độ trễ và rủi ro**.

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Dù bạn chọn `Prompting`, `Workflow`, `Agent` hay `Orchestrator`, khi đưa vào hệ thống thật đều phải trả lời cùng một câu hỏi khó: **Khi lời gọi API lỗi, JSON hỏng, tool báo conflict hay bị từ chối quyền, ta được phép thử lại mấy lần — hay phải dừng ngay?** Đó là chuẩn chung ở bài cuối cùng của lộ trình: **Evaluation gateway standard & retry decisions**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Đi theo cây quyết định 6 câu hỏi để luôn bắt đầu ở **bậc thấp nhất đủ dùng**.
- Giữ **6 nguyên tắc**: đơn giản trước, code tất định bọc ngoài AI, viết eval trước, fail closed/visibly, phòng thủ nhiều lớp, và đo cả 4 mặt (chất lượng, chi phí, độ trễ, rủi ro).
$md$,
        E'- Cây quyết định: 1 prompt → Workflow (đường rõ) → Agent (đường mở) → Multi-agent (song song độc lập) → Orchestrator (điều phối động); dữ liệu riêng → RAG.\n- 6 nguyên tắc vàng: Simplicity first, Determinism around probability, Evaluation-driven dev, Fail closed & visibly, Defence in depth, Measure the trade-off.\n- Mọi quyết định kiến trúc đều báo cáo cùng lúc 4 chiều: chất lượng, chi phí, độ trễ, rủi ro.',
        'Dù chọn mẫu kiến trúc nào, mọi hệ thống AI chạy thật đều phải tuân theo một chuẩn cổng đánh giá và bảng quyết định retry thống nhất ở bài cuối cùng của khóa Roadmap.',
        '{"lanes":["01 / If the task…","02 / Start with","EX / Escalate to"],"nodes":["One prompt enough?","Tools, path known?","Tools, path unknown?","Parallel subtasks?","Plan + delegate?","Private, changing data?","Prompting (single call)","Workflow (chain, route)","Agent (single loop)","Multi-agent","Orchestrator","RAG as a tool","Agentic RAG"]}'::jsonb,
        TRUE
    FROM courses c
    JOIN course_sections s ON s.course_id = c.id AND s.slug = 'cross-cutting'
    WHERE c.slug = 'l2c-l3a-ai-roadmap'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c11 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM lesson_11, (VALUES
        ('X2-1', 'Simplicity first escalation', 'Nguyên tắc đơn giản trước & leo thang có bằng chứng', 'Chỉ đi từ single call → workflow → agent → multi-agent → orchestrator khi tập eval chứng minh bậc thấp không đủ.', 'Tránh lãng phí chi phí, độ trễ và độ phức tạp debug.', 'Mọi lúc bắt đầu thiết kế một tính năng AI mới.', 'Ghi lại bằng chứng chất lượng, chi phí, độ trễ và rủi ro trước khi nâng bậc.', 'Chọn Agent/Multi-agent chỉ vì muốn kiến trúc trông hiện đại.', 1),
        ('X2-2', 'Defence in depth & Fail closed', 'Phòng thủ nhiều lớp & Đóng an toàn', 'Kết hợp prompt, schema, quyền, hooks, sandbox và review; khi nghi ngờ phải báo lỗi hoặc hỏi người thay vì đoán mò.', 'Không có một lớp bảo vệ đơn lẻ nào bắt được 100% lỗi xác suất.', 'Mọi hệ thống AI có dữ liệu nhạy cảm hoặc tác động thật.', 'Chấp nhận trạng thái partial/escalate tường minh.', 'Coi một câu dặn trong system prompt là đủ chống tiêm lệnh hoặc cho AI đoán liều.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM lesson_11, (VALUES
    (1, 'REFLECTION', 'Bạn cần tự động hóa quy trình: đọc hóa đơn PDF → trích xuất JSON → kiểm tra tổng tiền bằng code → ghi vào bảng nháp. Nên chọn mẫu nào?', 'Đường đi đã biết trước chưa?', 'Nên chọn Workflow (chain + gate check bằng code ở bước kiểm tra tổng tiền) kèm Prompting có schema validation. Đường đi đã hoàn toàn rõ nên không cần độ tự chủ của Agent.'),
    (2, 'PREDICTION', 'Khi báo cáo quyết định nâng cấp từ Workflow lên Orchestrator, ngoài độ chính xác, 3 chỉ số nào bắt buộc phải đặt cạnh nhau?', 'Xem nguyên tắc thứ 6 (Measure the trade-off).', 'Cần báo cáo đủ 4 chiều: chất lượng, chi phí (cost), độ trễ (latency) và rủi ro (risk).')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;

WITH lesson_12 AS (
    INSERT INTO lessons (
        course_id, section_id, slug, source_hash, source_page_index, lesson_order,
        title, summary, estimated_minutes, teaching_goal, problem_statement,
        simple_definition, everyday_analogy, content_markdown, key_takeaways,
        next_problem_bridge, diagram_summary, published
    )
    SELECT
        c.id, s.id,
        'roadmap-x1-gateway-standard',
        '#roadmap-x1', 12, 13,
        'Chuẩn cổng đánh giá & Bảng quyết định thử lại (Retry) cho mọi hệ thống AI',
        'Tổng hợp 6 nhóm kiểm soát bắt buộc bằng code (chống lặp, chống bịa đặt, retry, ngân sách, an toàn, quan sát) và bảng phân loại 5 nhóm lỗi trước khi quyết định có retry hay không.',
        35,
        'Áp dụng đúng chuẩn kiểm soát rủi ro chung cho mọi mô-đun và phân loại chính xác 5 loại lỗi để không bao giờ retry mù quáng.',
        'Khi một lời gọi API hay công cụ thất bại, phản xạ tự nhiên của nhiều lập trình viên là bọc tất cả vào một vòng `try/catch` rồi retry 3 lần — kết quả là lỗi quyền thì spam log vô ích, lỗi schema thì gửi lại prompt cũ không đổi, còn thao tác ghi dữ liệu thì chạy trùng 2 lần.',
        'Chuẩn cổng đánh giá (`Evaluation gateway standard`) là bộ **6 nhóm kiểm soát tin cậy bắt buộc chạy bằng code có bằng chứng** áp dụng đồng bộ cho toàn bộ 9 mô-đun, đi kèm **bảng quyết định thử lại theo 5 nhóm lỗi**.',
        'Giống như quy trình xử lý cấp cứu tại bệnh viện: bác sĩ không cho mọi bệnh nhân uống cùng một loại thuốc. **Phân loại bệnh trước (`classify the error`)**: mệt do thiếu ngủ thì nghỉ (`transient → backoff`), viết sai đơn thì sửa đúng dòng sai (`invalid output → re-prompt with error`), hết thuốc thì đổi phác đồ (`tool error → re-plan`), bệnh nhân dị ứng thuốc thì **cấm tuyệt đối** (`permanent/security → stop & escalate`).',
        $md$## 1. Nó là gì & Mục tiêu (The Goal)
**Chuẩn cổng đánh giá (`Evaluation gateway standard`)** là bộ luật tin cậy dùng chung cho **mọi mô-đun** trong lộ trình: mọi chốt chặn đều phải **nằm trong code và có bằng chứng kiểm chứng được** (config, trace, bảng eval, log duyệt). Mục tiêu là chặn 6 nhóm rủi ro sản xuất trước khi phát hành và **chấm dứt thói quen retry mù quáng**.

## 2. Rắc rối thực tế khi chưa có nó (The First Obstacle)
Nếu mỗi đội tự chế luật kiểm soát lỗi khác nhau:
1. Gặp lỗi `401/403` (sai khóa hoặc thiếu quyền) vẫn retry 3 lần rồi mới báo lỗi.
2. Gặp `schema mismatch` (sai cấu trúc JSON) lại gửi nguyên prompt cũ hy vọng hên xui.
3. Thao tác thanh toán hoặc tạo bản ghi bị timeout rồi retry không có khóa chống trùng (`idempotency key`) khiến khách bị trừ tiền hai lần.
4. Một vòng lặp bất thường âm thầm đốt hết ngân sách ngày vì không có trần cứng và cảnh báo.

## 3. Tại sao rắc rối này xảy ra? (Why It Happens)
Vì chúng ta **bỏ qua bước phân loại lỗi (`classify the error`)** trước khi quyết định hành động tiếp theo, và dùng cùng một cơ chế retry cho những loại lỗi có bản chất hoàn toàn trái ngược nhau.

## 4. Ví dụ đời thường để dễ hình dung (Simple Analogy)
Hãy hình dung nhân viên gửi kiện hàng:
- Đường kẹt xe tạm thời (`429 / 5xx / timeout`): chờ vài phút rồi thử giao lại (tối đa 3 lần).
- Địa chỉ ghi thiếu số nhà (`schema mismatch`): sửa lại đúng số nhà rồi mới giao lại (1–2 lần).
- Khách đổi ý hoặc hết hàng (`not found / conflict`): báo lại cho điều phối viên chọn phương án khác chứ không mang kiện cũ tới gõ cửa mãi.
- Bị công an cấm đường hoặc hàng quốc cấm (`400 / 401 / 403 / refusal`): dừng ngay, lập biên bản báo cấp trên.
- Lệnh chuyển tiền chưa rõ đã trừ hay chưa (`non-idempotent`): **kiểm tra sổ phụ trước** khi chuyển lại (phải có `idempotency key`).

> **Giới hạn của phép ẩn dụ:** Trong giao hàng, mỗi lần chạy lại tốn xăng và công người; ở AI, lỗi lặp vô hạn có thể bắn hàng trăm request mỗi phút nên mọi con số mặc định (số lượt, ngân sách, retry budget) **phải do máy chặn cứng trong code**, không chờ người phát hiện.

## 5. Khám phá giải pháp & Cơ chế hoạt động từng bước (Solution & Mechanism)
**6 nhóm kiểm soát bắt buộc & ngưỡng mặc định:**

| Nhóm rủi ro | Cơ chế kiểm soát chính | Ngưỡng mặc định khởi điểm | Bằng chứng cần nộp |
| --- | --- | --- | --- |
| **1. Vòng lặp vô hạn (`Runaway runs`)** | `max_turns`, ngân sách token/chi phí, timeout, phát hiện không tiến triển & dao động, giới hạn depth/fan-out, trần evaluator | `20–50` lượt tùy loại task; lặp y hệt `≥3` → dừng; evaluator `≤3` vòng; depth `1–2`; fan-out `≤3–5` | File config, trace chạm từng trần & thoát rõ trạng thái, alert rule |
| **2. Bịa đặt (`Hallucination`)** | Bám nguồn tool/tài liệu, trích dẫn từng ý, cho phép "không biết", schema check, test/compiler/linter, evaluator độc lập, trích nguyên văn trước khi trả lời | Câu **không có đáp án ≥10%** tập eval; **100%** tool calls qua kiểm tra schema | Điểm groundedness/abstention, số tool bị bịa, log kiểm chứng lỗi |
| **3. Thử lại (`Retries`)** | Phân loại lỗi trước, chỉ retry lỗi tạm thời, backoff + jitter + `retry-after`, idempotency key, 1 retry owner, circuit breaker | API tạm thời `3`; tool `2`; sửa output `1–2`; đổi kế hoạch `1`; **retry budget ≤10–20%** cuộc gọi thêm | Bảng retry policy, test tiêm lỗi, log không trùng side effects |
| **4. Ngân sách & độ trễ** | Trần token/chi phí mỗi lượt & mỗi ngày, prompt caching, phân tầng model (model nhỏ cho routing/grading nếu eval cho phép) | SLO do từng đội định nghĩa | Báo cáo chi phí/tác vụ so với baseline |
| **5. An toàn & hành động không đảo ngược** | Quyền tối thiểu, `allow/ask/deny`, pre-action hooks, người duyệt, sandbox, test injection, **gỡ 1 chân lethal trifecta** | Mọi thao tác ghi/xóa/deploy/gửi mặc định = **`ask` hoặc `deny`** | Log duyệt, log từ chối, ma trận test injection |
| **6. Khả năng quan sát (`Observability`)** | Trace ID mỗi lượt, spans ghi version prompt + model ID, phân loại lỗi, phát lại (`replay`) | **100%** lượt chạy có trace ở môi trường non-prod; lấy mẫu ở prod | Trace mẫu, dashboard lỗi, 1 báo cáo RCA |

## 6. Áp dụng trong thực tế & Lưu ý Production (Real-World & Best Practices)
**Bảng quyết định thử lại (`Retry decision table`) theo 5 nhóm lỗi:**

| Nhóm lỗi | Được retry? | Hành động chuẩn |
| --- | --- | --- |
| **Lỗi nền tảng tạm thời** (`429`, `529`, `5xx`, timeout) | Có, có giới hạn (max 3) | Backoff + jitter, tôn trọng `retry-after`, sau đó chuyển model dự phòng / queue / báo người |
| **Đầu ra mô hình sai** (lệch schema, thiếu trường, JSON cắt cụt) | 1–2 lần, **phải đổi đầu vào** | Nhắc lại kèm đúng thông báo lỗi kiểm tra (`validation error`), sau đó báo lỗi rõ (`fail visibly`) |
| **Lỗi nghiệp vụ công cụ** (`not found`, `conflict`, sai điều kiện) | **Không** retry mù quáng | Trả `is_error` kèm lý do để agent tự lập lại kế hoạch trong giới hạn lượt |
| **Lỗi vĩnh viễn / bảo mật** (`400`, `401`, `403`, bị chặn policy, `refusal`) | **Không bao giờ** | Dừng, ghi log, chuyển ngay cho người xử lý |
| **Tác dụng phụ không idempotent** (thanh toán, deploy, gửi tin, tạo bản ghi) | Chỉ khi có `idempotency key` | Kiểm tra trạng thái thật trước khi retry; nếu không chắc chắn thì báo người xử lý |

## 7. Vấn đề tiếp theo & Bước tiến hóa (The Next Obstacle)
Bạn đã hoàn thành toàn bộ bản đồ **L2c → L3a Roadmap**! Để thật sự làm chủ các kỹ năng này ở mức chuyên sâu production, bạn có thể đi tiếp vào 3 khóa chuyên đề đi kèm ngay trong kho khóa học này: **AI Agents Thực Chiến**, **Hệ Thống RAG Thực Chiến**, và **Kỹ Thuật Viết Prompt Thực Chiến**.

## 8. Bức tranh tổng thể & Chốt ý chính (The Complete Picture)
- Mọi cổng đánh giá đều kiểm bằng **code + bằng chứng** trên 6 nhóm rủi ro.
- **Phân loại lỗi trước khi retry**: chỉ retry lỗi tạm thời (max 3), sửa output sai (max 1–2 đổi input), không retry mù quáng lỗi tool nghiệp vụ, **tuyệt đối cấm retry lỗi quyền/bảo mật**, và luôn dùng `idempotency key` cho thao tác có tác dụng phụ.
$md$,
        E'- 6 nhóm kiểm soát chuẩn bằng code có bằng chứng: chống lặp vô hạn, chống bịa đặt (≥10% câu không đáp án, 100% tool schema-check), retries (budget ≤10–20%), ngân sách/độ trễ, an toàn (write/delete/deploy = ask/deny mặc định) và observability (100% trace non-prod).\n- Phân loại 5 nhóm lỗi trước khi retry: tạm thời (backoff+jitter max 3), output lỗi (1–2 lần kèm lỗi validation), nghiệp vụ tool (is_error + re-plan), vĩnh viễn/bảo mật (cấm retry), không idempotent (chỉ khi có idempotency key).',
        'Khi đã nắm vững bộ khung kiến trúc và chuẩn an toàn L2c → L3a, bước tiếp theo là đi sâu thực chiến vào từng chuyên đề: AI Agents, RAG và Prompt Engineering.',
        '{"lanes":["01 / Detect and classify","02 / Transient platform error","03 / Invalid model output","04 / Tool business error","EX / Permanent, security or side effect"],"nodes":["A call fails","Classify the error","429 · 529 · 5xx · timeout","Backoff + jitter","Max 3 → fallback or escalate","Schema mismatch · bad JSON","Re-prompt with the error","Fail visibly","Not found · conflict","is_error + agent re-plans","400 · 401 · 403 · refusal","Stop, log, escalate","Non-idempotent side effect"]}'::jsonb,
        TRUE
    FROM courses c
    JOIN course_sections s ON s.course_id = c.id AND s.slug = 'cross-cutting'
    WHERE c.slug = 'l2c-l3a-ai-roadmap'
    ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, summary = EXCLUDED.summary, content_markdown = EXCLUDED.content_markdown, diagram_summary = EXCLUDED.diagram_summary
    RETURNING id
),
c12 AS (
    INSERT INTO lesson_concepts (lesson_id, concept_code, term_en, term_vi, simple_explanation, why_it_exists, apply_when, best_practice, pitfalls, concept_order)
    SELECT id, v.code, v.en, v.vi, v.exp, v.why, v.app, v.bp, v.pit, v.ord
    FROM lesson_12, (VALUES
        ('X1-1', 'Retry decision table', 'Bảng quyết định thử lại 5 nhóm lỗi', 'Phân loại lỗi thành tạm thời, sai output, nghiệp vụ tool, vĩnh viễn/bảo mật và không idempotent trước khi retry.', 'Mỗi loại lỗi cần phản ứng hoàn toàn khác nhau; retry sai gây tốn phí và trùng side effects.', 'Bắt buộc ở mọi lớp gọi LLM API và tool/MCP.', 'Dùng backoff + jitter + retry-after cho 429/5xx; luôn kèm idempotency key cho thao tác ghi.', 'Bọc toàn bộ lỗi vào chung 1 vòng retry 3 lần bất kể nguyên nhân.', 1),
        ('X1-2', 'Six gateway controls', '6 chốt kiểm soát chuẩn bằng code', 'Chống lặp vô hạn, chống bịa đặt, retry, ngân sách/độ trễ, an toàn/HITL và observability có bằng chứng.', 'Đảm bảo mọi mô-đun đều đạt cùng một mặt bằng độ tin cậy trước khi lên prod.', 'Kiểm tra cửa ngõ trước khi đóng mô-đun hoặc deploy.', '≥10% câu không có đáp án trong eval, 100% tool call schema-validated, write/delete = ask/deny mặc định.', 'Chỉ nói miệng "đã test rồi" mà không lưu config, trace hay bảng đánh giá.', 2)
    ) AS v(code, en, vi, exp, why, app, bp, pit, ord)
    ON CONFLICT (lesson_id, concept_order) DO UPDATE SET simple_explanation = EXCLUDED.simple_explanation
)
INSERT INTO lesson_checkins (lesson_id, question_order, question_type, question, hint, answer)
SELECT id, v.ord, v.qt, v.q, v.h, v.a
FROM lesson_12, (VALUES
    (1, 'DEBUGGING', 'Bảng phân loại lỗi của bạn gặp 4 trường hợp: (a) 429 Rate Limit, (b) JSON thiếu dấu ngoặc, (c) `user_not_found`, (d) 401 Unauthorized. Với từng ca bạn xử lý thế nào?', 'Áp dụng đúng bảng 5 nhóm lỗi.', '(a) 429: retry tạm thời với backoff + jitter, tôn trọng retry-after (max 3). (b) JSON hỏng: re-prompt kèm lỗi validation cụ thể (max 1–2 lần) rồi fail visibly. (c) user_not_found: không retry mù, trả is_error để agent re-plan. (d) 401: tuyệt đối không retry, dừng, ghi log và báo người xử lý.'),
    (2, 'REFLECTION', 'Tại sao tập dữ liệu đánh giá (evaluation set) cần tối thiểu 10% câu hỏi KHÔNG có đáp án trong tài liệu?', 'Liên hệ tới chỉ số chống bịa đặt (hallucination).', 'Để kiểm tra hệ thống có thực sự biết nói "không tìm thấy / không đủ căn cứ" (abstention rate) thay vì luôn cố bịa ra một câu trả lời nghe có vẻ hợp lý.')
) AS v(ord, qt, q, h, a)
ON CONFLICT (lesson_id, question_order) DO UPDATE SET question = EXCLUDED.question;
