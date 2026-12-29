-- Standalone Exams for Modules 7..10 (AI Engineering) — 4 exams, 10 questions each

-- ============================================================
-- MODULE 7: Lộ trình kỹ thuật AI L2c → L3a
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'l2c-l3a-ai-roadmap'),
    'exam-module-7-ai-roadmap',
    'EXAM',
    'Bài kiểm tra Mô-đun 7: Lộ trình kỹ thuật AI L2c → L3a',
    'Đánh giá tổng quan 9 tầng kiến trúc AI (Prompting, Skill, Tool/MCP, RAG, Agent, Multi-Agent, Orchestrator, Workflow, Harness), cách chọn mẫu tối giản và chuẩn cổng đánh giá/retry.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 1,
 'Nguyên tắc cốt lõi khi **chọn mẫu kiến trúc AI** trong lộ trình L2c → L3a là gì?',
 'Luôn **bắt đầu từ giải pháp đơn giản nhất đủ dùng** (Prompt → Skill/RAG → Workflow) và chỉ leo thang lên Agent hay Multi-Agent khi có bằng chứng thực tế là mẫu đơn giản không giải quyết được.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 2,
 'Vai trò khác biệt chính của **Skill** (`SKILL.md`) so với một prompt ad-hoc dùng một lần là gì?',
 'Skill **đóng gói quy trình chuyên môn, ràng buộc, tài liệu tham chiếu** thành đơn vị có phiên bản, tái sử dụng gọn gàng và có ranh giới an toàn rõ ràng.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 3,
 'Khi cho phép AI gọi công cụ bên ngoài thông qua **Tool Calling & MCP**, nguyên tắc bảo mật quan trọng nhất là gì?',
 'Áp dụng **đặc quyền tối thiểu (least privilege)**: chỉ cấp đúng tool cần thiết, kiểm tra schema/quyền ở phía server và yêu cầu xác nhận con người cho hành động rủi ro cao.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 4,
 'Ví von nào mô tả đúng nhất bản chất của **RAG** trong hệ thống AI?',
 'RAG giống **bài thi mở sách**: AI được tìm đúng đoạn tài liệu liên quan mới nhất trước khi trả lời, phải trích dẫn rõ nguồn và biết nói "không có dữ liệu" để từ chối thay vì bịa.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 5,
 'Điều kiện bắt buộc để một **Bounded Agent** không biến thành "hố đen đốt tiền" khi chạy tự chủ là gì?',
 'Mọi vòng lặp Agent phải có **hàng rào an toàn (guardrails)**: giới hạn số bước, ngân sách token/chi phí, timeout và điều kiện dừng rõ ràng.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 6,
 'Khi nào bạn **NÊN** cân nhắc mô hình **Multi-agent** thay vì một Agent đơn lẻ?',
 'Chỉ khi bài toán có các **nhánh độc lập thực sự chạy song song được**, cần ngữ cảnh/tool tách biệt và lợi ích tốc độ hoặc chất lượng bù đắp được chi phí điều phối.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 7,
 'Trách nhiệm chính của tầng **Orchestrator** trong kiến trúc nhiều thành phần là gì?',
 'Orchestrator **phân rã nhiệm vụ, phân phối cho worker/agent con, quản lý ngân sách, tổng hợp kết quả có kiểm chứng** và đảm bảo không vượt ranh giới cho phép.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 8,
 'Điểm mạnh nhất của **Workflow** so với Agent tự chủ hoàn toàn khi đưa vào sản xuất (production) là gì?',
 'Workflow có luồng đi **xác định trước, dễ đoán, dễ kiểm thử, dễ đặt cổng kiểm tra và công tắc ngắt (kill switch)**.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 9,
 '**Harness** (tầng 8) trong bản đồ 9 tầng đảm nhận vai trò gì?',
 'Harness là **bộ khung chạy (runtime)** bọc quanh LLM: quản lý vòng lặp, bộ nhớ/ngữ cảnh, gọi công cụ an toàn, lưu trạng thái, giới hạn thời gian/chi phí và ghi log quan sát.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap'), 10,
 'Theo **bảng quyết định Retry** ở chuẩn cổng đánh giá (Gateway), loại lỗi nào **KHÔNG NÊN** tự động retry ngay?',
 'Các lỗi **tất định/lỗi dữ liệu hoặc chính sách** (ví dụ prompt sai schema, vi phạm quyền 403, hết ngân sách) retry y nguyên sẽ luôn fail giống nhau và chỉ tốn tiền; chỉ nên retry lỗi tạm thời (429/503/timeout) có backoff và giới hạn.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 1), 'A', 'Luôn bắt đầu bằng Multi-Agent để trông hiện đại nhất.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 1), 'B', 'Bắt đầu đơn giản nhất đủ dùng, chỉ leo thang độ phức tạp khi có bằng chứng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 1), 'C', 'Tránh tuyệt đối mọi Workflow cố định.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 1), 'D', 'Thay thế toàn bộ code backend bằng prompt.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 2), 'A', 'Đóng gói quy trình chuyên môn có cấu trúc, tái sử dụng gọn gàng và an toàn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 2), 'B', 'Là một loại database vector thay cho PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 2), 'C', 'Tự động huấn luyện lại trọng số LLM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 2), 'D', 'Tắt toàn bộ giới hạn token của mô hình.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 3), 'A', 'Cấp full quyền admin DB cho AI tự xử lý cho nhanh.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 3), 'B', 'Tin tưởng tuyệt đối vào mọi tham số AI sinh ra không cần validate.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 3), 'C', 'Khóa chặt quyền hạn (least privilege), kiểm tra schema phía server và duyệt bước rủi ro cao.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 3), 'D', 'Ẩn toàn bộ log gọi tool để tiết kiệm ổ cứng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 4), 'A', 'Học thuộc lòng toàn bộ internet rồi thi đóng sách.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 4), 'B', 'Thi mở sách — tìm đúng đoạn, trích dẫn rõ và biết từ chối khi thiếu bằng chứng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 4), 'C', 'Thay đổi kiến trúc mạng TCP/IP.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 4), 'D', 'Loại bỏ hoàn toàn system prompt.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 5), 'A', 'Cho vòng lặp chạy `while(true)` không giới hạn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 5), 'B', 'Tắt toàn bộ timeout HTTP.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 5), 'C', 'Bỏ qua mã lỗi từ tool để AI tự đoán.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 5), 'D', 'Đặt giới hạn số bước, ngân sách chi phí/token, timeout và điều kiện thoát rõ ràng.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 6), 'A', 'Khi có các nhánh độc lập chạy song song được và lợi ích vượt chi phí điều phối.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 6), 'B', 'Khi chỉ cần tóm tắt một đoạn văn 3 dòng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 6), 'C', 'Khi muốn giảm độ trễ mà không cần đo đạc.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 6), 'D', 'Khi không có cách nào viết unit test.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 7), 'A', 'Tự lưu mật khẩu người dùng dạng rõ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 7), 'B', 'Điều phối nhiệm vụ, quản lý ngân sách, gom và kiểm chứng kết quả từ các agent con.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 7), 'C', 'Thay thế bộ nhớ RAM của GPU.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 7), 'D', 'Chỉ chuyển tiếp nguyên văn câu hỏi của user không kiểm tra.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 8), 'A', 'Cho phép AI tự viết lại luồng xử lý mỗi khi có khách hàng mới.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 8), 'B', 'Không bao giờ gọi LLM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 8), 'C', 'Dễ đoán, dễ kiểm thử, kiểm soát chi phí và có công tắc ngắt rõ ràng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 8), 'D', 'Luôn rẻ hơn code `if/else` thông thường.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 9), 'A', 'Thư viện vẽ giao diện HTML.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 9), 'B', 'Công cụ nén ảnh PNG.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 9), 'C', 'Tên gọi khác của file JSON cấu hình.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 9), 'D', 'Bộ khung runtime bọc quanh mô hình (vòng lặp, tool, bộ nhớ, giới hạn, quan sát).', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 10), 'A', 'Lỗi tất định do **sai quyền (403), sai schema hoặc vượt ngân sách**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 10), 'B', 'Lỗi `429 Too Many Requests` tạm thời có backoff.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 10), 'C', 'Lỗi `503 Service Unavailable` thoáng qua.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-7-ai-roadmap') AND question_order = 10), 'D', 'Lỗi đứt mạng timeout tạm thời ở lần thử đầu.', FALSE);


-- ============================================================
-- MODULE 8: AI Agents Thực Chiến
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'production-ai-agents'),
    'exam-module-8-ai-agents',
    'EXAM',
    'Bài kiểm tra Mô-đun 8: AI Agents Thực Chiến',
    'Kiểm tra về Autonomy Dial, Agent Loop & 6 cửa thoát, hợp đồng tool_use/tool_result, Planning, Reflection, Memory, Durable Execution, Orchestrator-Workers, A2A và 3 loại Agent chuyên biệt.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 1,
 'Trên **Núm xoay tự chủ (Autonomy dial)**, khi luồng nghiệp vụ đã biết trước rõ ràng (ví dụ: đọc hóa đơn → trích xuất JSON → ghi DB), nên chọn mức nào?',
 'Ưu tiên mức tự chủ **thấp / workflow cố định** vì rẻ hơn, nhanh hơn, dễ test và đáng tin hơn. Chỉ tăng mức tự chủ khi đường đi thực sự phụ thuộc động vào phản hồi ở từng bước.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 2,
 'Trong **vòng lặp tác tử (The agent loop)**, lý do cần thiết kế **nhiều cửa thoát (exit conditions)** là gì?',
 'Ngoài việc LLM tự trả lời xong (`stop_reason = end_turn`), hệ thống cần cửa thoát khi: chạm giới hạn số bước, hết ngân sách token/tiền, timeout, lặp lại cùng một hành động/lỗi, hoặc cần con người duyệt (human-in-the-loop).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 3,
 'Khi thực thi hợp đồng **`tool_use` ↔ `tool_result`**, nếu công cụ trả về lỗi (ví dụ API tìm kiếm timeout), cách xử lý **tốt nhất** là gì?',
 'Gửi trả `tool_result` kèm cờ lỗi (`is_error: true`) và mô tả lỗi ngắn gọn, an toàn để mô hình biết công cụ gặp sự cố và quyết định cách khắc phục hoặc báo lại trung thực thay vì treo vòng lặp.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 4,
 'Trong mô hình **Reflection & Verification**, bộ kiểm tra (verifier) nào **mạnh và đáng tin cậy nhất**?',
 'Bộ kiểm tra **tất định/bên ngoài** (chạy unit tests, compiler, type checker, schema validator) đáng tin hơn nhiều so với việc chỉ hỏi lại chính LLM "bạn thấy câu trả lời đã tốt chưa?".'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 5,
 'Vì sao trong thiết kế **Bộ nhớ Agent (Memory)** người ta nói **"đường ghi (write path) quan trọng hơn đường đọc"**?',
 'Nếu đường ghi tống mọi rác, phỏng đoán chưa kiểm chứng hay thông tin hết hạn vào bộ nhớ dài hạn, thì dù thuật toán tìm kiếm (đường đọc) có xịn đến đâu vẫn sẽ truy xuất ra dữ liệu sai làm hỏng suy luận về sau.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 6,
 'Cặp kỹ thuật nào là nền tảng của **Thực thi bền vững (Durable Execution)** giúp Agent sống sót sau khi server restart giữa chừng?',
 '**Checkpoints** (lưu trạng thái sau mỗi bước) kết hợp **Idempotency keys** (đảm bảo khi chạy lại bước đã hoàn tất trước khi crash sẽ không tạo tác dụng phụ hai lần như gửi 2 email hay thanh toán đúp).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 7,
 'Trong mẫu **Evaluator-Optimizer**, nguyên tắc quan trọng nào giúp chất lượng không bị đi lùi sau nhiều vòng sửa?',
 'Dùng thang chấm rõ ràng, giới hạn số vòng lặp tối đa và **luôn giữ lại phiên bản có điểm cao nhất (best-so-far)** thay vì mặc định lấy bản cuối cùng.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 8,
 'Khi nào nên dùng giao thức **A2A (Agent-to-Agent)** thay vì **MCP**?',
 '**MCP** kết nối Agent tới **công cụ/dữ liệu** (hàm, DB, API). **A2A** dành cho giao tiếp cộng tác **giữa hai Agent độc lập** (có vòng đời tác vụ dài, năng lực riêng, trao đổi artifact/trạng thái).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 9,
 'Lý do **Coding Agents** thường đạt độ tin cậy cao nhất trong các loại tác tử chuyên biệt là gì?',
 'Chúng chạy trong **sandbox cô lập** nơi trình biên dịch, linter và **bộ test tự động khép kín vòng phản hồi** bằng tín hiệu đúng/sai khách quan.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents'), 10,
 'Trong **Research Agents / Agentic RAG**, mô hình phối hợp **Lead + Sub-agents** giải quyết vấn đề gì?',
 'Giúp tách các nhánh tìm kiếm vào từng cửa sổ ngữ cảnh (context window) riêng sạch sẽ, chạy song song nhanh hơn và chỉ gửi phần tóm tắt kèm **trích dẫn bằng chứng** về Lead Agent để tránh loãng ngữ cảnh.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 1), 'A', 'Mức tự chủ thấp (Workflow cố định theo các bước xác định trước).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 1), 'B', 'Multi-agent tự lập kế hoạch vô hạn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 1), 'C', 'Computer-use agent tự click chuột trên GUI.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 1), 'D', 'Cho AI tự viết lại ứng dụng mỗi lần chạy.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 2), 'A', 'Để ứng dụng tốn nhiều token hơn nhằm tăng độ chính xác.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 2), 'B', 'Ngăn lặp vô hạn, kiểm soát chi phí/thời gian, phát hiện hành động lặp và chuyển sang người duyệt khi cần.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 2), 'C', 'Vì LLM không bao giờ biết tự kết thúc câu trả lời.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 2), 'D', 'Để thay thế hoàn toàn hệ thống xác thực người dùng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 3), 'A', 'Bỏ qua không gửi `tool_result` nào cả.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 3), 'B', 'Giả vờ thành công và trả chuỗi rỗng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 3), 'C', 'Trả `tool_result` với trạng thái lỗi rõ ràng (`is_error`) để Agent biết cách xử lý hoặc báo lại trung thực.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 3), 'D', 'In toàn bộ biến môi trường và API key vào `tool_result`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 4), 'A', 'Hỏi lại chính LLM: "Bạn chắc chắn đúng 100% chứ?"', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 4), 'B', 'Đếm số lượng emoji trong câu trả lời.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 4), 'C', 'Chọn câu trả lời dài nhất.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 4), 'D', 'Bộ kiểm tra **tất định bên ngoài** (unit tests, compiler, schema validator).', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 5), 'A', 'Vì ghi rác/thông tin sai vào bộ nhớ sẽ làm ô nhiễm mọi lần suy luận về sau dù tìm kiếm giỏi đến đâu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 5), 'B', 'Vì đọc dữ liệu từ database luôn chậm hơn ghi 100 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 5), 'C', 'Vì Agent không bao giờ cần đọc lại bộ nhớ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 5), 'D', 'Vì ghi dữ liệu không tốn chi phí lưu trữ.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 6), 'A', 'Dùng `Thread.sleep()` và tăng RAM server.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 6), 'B', '**Checkpoints** (lưu trạng thái từng bước) và **Idempotency keys** (tránh thực hiện trùng tác dụng phụ).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 6), 'C', 'Chỉ lưu lịch sử trong biến cục bộ trên RAM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 6), 'D', 'Tắt toàn bộ logging khi xảy ra ngoại lệ.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 7), 'A', 'Lặp cho đến khi người dùng tắt trình duyệt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 7), 'B', 'Bỏ qua thang điểm và chỉ tin cảm giác.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 7), 'C', 'Chấm theo tiêu chí rõ, giới hạn số vòng và **luôn giữ bản tốt nhất (best-so-far)**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 7), 'D', 'Luôn dùng cùng 1 câu prompt mà không truyền feedback.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 8), 'A', 'Khi thay thế SQL trong PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 8), 'B', 'Khi gọi 1 hàm tính tổng 2 số nguyên đơn giản.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 8), 'C', 'Khi không có mạng Internet.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 8), 'D', 'Khi **2 Agent độc lập** cần cộng tác, giao nhận tác vụ dài hạn và artifact với nhau.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 9), 'A', 'Vì sandbox cung cấp **compiler, linter và unit tests khép kín vòng phản hồi** khách quan.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 9), 'B', 'Vì code không bao giờ có bug.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 9), 'C', 'Vì Coding Agent chạy thẳng quyền root trên máy chủ production.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 9), 'D', 'Vì lập trình không cần đọc yêu cầu.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 10), 'A', 'Ép toàn bộ sub-agent dùng chung 1 biến global không khóa.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 10), 'B', 'Cô lập ngữ cảnh tìm kiếm từng nhánh, chạy song song và tổng hợp kèm trích dẫn gọn về Lead Agent.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 10), 'C', 'Gửi toàn bộ 50 trang HTML thô không lọc thẳng vào prompt cuối.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-8-ai-agents') AND question_order = 10), 'D', 'Loại bỏ hoàn toàn nguồn trích dẫn để báo cáo ngắn hơn.', FALSE);


-- ============================================================
-- MODULE 9: Hệ Thống RAG Thực Chiến
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'production-rag-systems'),
    'exam-module-9-rag-systems',
    'EXAM',
    'Bài kiểm tra Mô-đun 9: Hệ Thống RAG Thực Chiến',
    'Kiểm tra kiến trúc hai đường ống offline/online, parsing, chunking & metadata, embeddings, ANN/HNSW, hybrid search + RRF, re-ranking, ACL pre-filtering, trích dẫn, GraphRAG và Agentic RAG.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 1,
 'Hai đường ống (pipelines) chính trong kiến trúc tham chiếu của một hệ thống **RAG** là gì?',
 'Đường ống **Offline (Ingestion/Indexing)**: đọc, tách, cắt đoạn, nhúng vector, lưu index. Đường ống **Online (Retrieval/Generation)**: nhận câu hỏi, tìm kiếm, xếp hạng lại, lắp ráp ngữ cảnh và sinh câu trả lời có trích dẫn.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 2,
 'Trong thực tế vận hành RAG, nguyên nhân **phổ biến nhất** dẫn đến hiện tượng "mô hình trả lời sai dựa trên tài liệu" là gì?',
 'Đa số lỗi bắt nguồn từ **tầng Ingestion & Parsing** (lỗi đọc bảng PDF, mất tiêu đề cấu trúc, OCR sai, dữ liệu trùng lặp/cũ) trước cả khi câu hỏi tới được mô hình.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 3,
 'Vì sao trong Embedding cho RAG bạn **BẮT BUỘC** phải dùng cùng một model embedding (và cùng phiên bản) cho cả tài liệu (offline) lẫn câu hỏi (online)?',
 'Mỗi model embedding tạo ra một **không gian vector tọa độ riêng biệt**. So sánh vector từ 2 model khác nhau giống như so khoảng cách giữa hai bản đồ khác hệ quy chiếu — hoàn toàn vô nghĩa.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 4,
 'Ý nghĩa của chỉ mục **ANN (như HNSW)** trong Vector Database là gì?',
 'Tìm chính xác 100% (brute-force) trên hàng triệu vector rất chậm; ANN (Approximate Nearest Neighbor) chấp nhận đánh đổi một chút độ chính xác nhỏ để **tăng tốc độ tìm kiếm lên hàng trăm lần (vài ms)**.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 5,
 'Tại sao **Hybrid Search** (Dense vector + **BM25** ghép bằng **RRF**) lại vượt trội hơn chỉ dùng Vector Search thuần túy?',
 'Vector search hiểu ngữ nghĩa tốt nhưng hay trượt **từ khóa chính xác** (mã lỗi `ERR-4091`, mã sản phẩm, tên riêng). Kết hợp BM25 và trộn hạng bằng RRF (Reciprocal Rank Fusion) tận dụng điểm mạnh của cả hai mà không phụ thuộc thang điểm gốc.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 6,
 'Bước nào thường được xem là nâng cấp chất lượng có **ROI cao nhất** trong pipeline RAG?',
 '**Re-ranking** (dùng Cross-Encoder đọc cùng lúc cặp câu hỏi + ứng viên): lấy rộng top 20–50 ở bước tìm kiếm nhanh, rồi chấm lại chính xác để giữ top 5–8 đoạn chất lượng nhất cho LLM.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 7,
 'Khi xử lý **phân quyền truy cập (ACL)** trong RAG doanh nghiệp, cách nào là **an toàn và đúng chuẩn**?',
 'Áp dụng **pre-filtering** (lọc quyền người dùng ngay trong câu truy vấn/index trước hoặc trong bước tìm kiếm). Tuyệt đối không để LLM đọc tài liệu mật rồi mới dặn "đừng tiết lộ".'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 8,
 'Hiệu ứng **"lạc ở giữa" (lost in the middle)** nhắc chúng ta điều gì khi lắp ráp ngữ cảnh (context assembly)?',
 'LLM thường chú ý tốt hơn ở **phần đầu và phần cuối** ngữ cảnh dài, và dễ bỏ sót thông tin nằm lọt thỏm ở giữa. Nên đặt đoạn liên quan nhất ở vị trí thuận lợi và giữ ngữ cảnh gọn sạch.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 9,
 'Chiến lược **Small-to-big Retrieval** giải quyết mâu thuẫn nào?',
 'Nó tách riêng **"cái dùng để tìm"** (đoạn nhỏ sắc nét để vector embedding khớp chính xác) và **"cái dùng để đọc"** (mở rộng sang đoạn cha/section đầy đủ khi đưa vào LLM).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems'), 10,
 'Khi nào bạn **NÊN** cân nhắc nâng cấp lên **GraphRAG** thay vì RAG vector tiêu chuẩn?',
 'Khi câu hỏi đòi hỏi **suy luận đa bước qua mối quan hệ giữa nhiều thực thể** hoặc **tổng hợp chủ đề toàn cục** trên toàn kho tài liệu mà vài đoạn chunk rời rạc không đủ trả lời.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 1), 'A', 'Đường ống **Offline (Ingestion/Indexing)** và **Online (Retrieval/Generation)**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 1), 'B', 'Đường ống CSS và Đường ống JavaScript.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 1), 'C', 'Đường ống Fine-tuning và Đường ống Pre-training.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 1), 'D', 'Đường ống Backup và Đường ống Billing.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 2), 'A', 'Font chữ của giao diện chat.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 2), 'B', 'Lỗi ở **Ingestion & Parsing** (vỡ bảng PDF, mất cấu trúc tiêu đề, OCR sai, tài liệu trùng/cũ).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 2), 'C', 'Tên biến JavaScript trong React.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 2), 'D', 'Kích thước màn hình người dùng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 3), 'A', 'Chỉ để giảm dung lượng ổ cứng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 3), 'B', 'Vì quy định bản quyền API cấm trộn tên model.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 3), 'C', 'Vì mỗi model tạo một không gian tọa độ khác nhau; so chéo sẽ làm điểm tương đồng vô nghĩa.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 3), 'D', 'Vì LLM chỉ chấp nhận file JSON.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 4), 'A', 'Chuyển đổi toàn bộ ảnh sang văn bản.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 4), 'B', 'Xóa tự động tài liệu trùng lặp.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 4), 'C', 'Mã hóa vector bằng thuật toán RSA.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 4), 'D', 'Tìm láng giềng gần đúng siêu nhanh (vài ms) trên hàng triệu vector thay vì quét chậm brute-force.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 5), 'A', 'Kết hợp hiểu ngữ nghĩa (Dense) với bắt chính xác mã lỗi/từ khóa hiếm (BM25) qua RRF.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 5), 'B', 'Loại bỏ hoàn toàn nhu cầu dùng embedding.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 5), 'C', 'Giúp model không cần sinh câu trả lời.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 5), 'D', 'Bắt buộc người dùng viết truy vấn SQL.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 6), 'A', 'Đổi màu nút Gửi câu hỏi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 6), 'B', '**Re-ranking** bằng Cross-Encoder trên tập ứng viên lấy rộng (ví dụ top 30 → top 5).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 6), 'C', 'Tăng `temperature` lên 2.0.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 6), 'D', 'Bỏ hết metadata khỏi chunk.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 7), 'A', 'Đưa cả tài liệu mật vào prompt rồi dặn AI "đừng nói cho user nhé".', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 7), 'B', 'Ẩn nút trích dẫn trên giao diện nhưng vẫn trả văn bản.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 7), 'C', 'Áp dụng **pre-filtering ACL** ngay ở tầng tìm kiếm/index để chỉ lấy đoạn user được phép xem.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 7), 'D', 'Chỉ kiểm tra quyền ở phía trình duyệt bằng JavaScript.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 8), 'A', 'LLM luôn quên hoàn toàn đoạn đầu tiên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 8), 'B', 'Không được đưa quá 2 câu vào prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 8), 'C', 'LLM chỉ đọc được văn bản tiếng Anh.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 8), 'D', 'Thông tin nằm lọt ở giữa ngữ cảnh dài dễ bị bỏ sót hơn phần đầu và phần cuối.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 9), 'A', 'Tách riêng chunk nhỏ sắc nét **để tìm** và mở rộng sang ngữ cảnh cha đầy đủ **để đọc**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 9), 'B', 'Nén tất cả PDF xuống 10 KB.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 9), 'C', 'Chuyển đổi câu hỏi ngắn thành đoạn văn 10.000 từ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 9), 'D', 'Bỏ qua bước tìm kiếm vector.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 10), 'A', 'Khi chỉ cần tra đúng 1 câu FAQ duy nhất.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 10), 'B', 'Khi cần suy luận **mối quan hệ đa bước** hoặc **tổng hợp chủ đề toàn kho tài liệu**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 10), 'C', 'Khi kho dữ liệu chỉ có 5 dòng text.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-9-rag-systems') AND question_order = 10), 'D', 'Khi muốn tránh lưu metadata.', FALSE);


-- ============================================================
-- MODULE 10: Kỹ Thuật Viết Prompt Thực Chiến
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published)
VALUES (
    (SELECT id FROM courses WHERE slug = 'production-prompt-engineering'),
    'exam-module-10-prompt-engineering',
    'EXAM',
    'Bài kiểm tra Mô-đun 10: Kỹ Thuật Viết Prompt Thực Chiến',
    'Kiểm tra cấu trúc prompt 6 phần chuẩn cache, mức tin cậy system/user/data, few-shot, XML delimiters, CoT, adaptive thinking/effort, prompt chaining, structured output, chống bịa đặt, multimodal và templates.',
    NULL, 15, 70, TRUE
);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 1,
 'Để tối ưu **Prompt Caching** (có thể giảm ~70% chi phí token lặp lại), bạn nên sắp xếp các phần trong prompt theo thứ tự nào?',
 'Đặt phần **ổn định/ít thay đổi lên đầu** (system prompt, quy tắc, tool definitions, ví dụ mẫu cố định, tài liệu tham chiếu) và đặt phần **biến thiên theo từng request xuống cuối** (câu hỏi người dùng mới nhất).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 2,
 'Khi xây ứng dụng có 3 nguồn văn bản: **System Prompt**, **User Message** và **Tài liệu bên ngoài (RAG/email)**, mức độ tin cậy nên được đối xử ra sao?',
 'System Prompt có mức tin cậy cao nhất (chỉ dẫn gốc); User Message là yêu cầu đầu vào cần kiểm soát; **Dữ liệu bên ngoài** là **không đáng tin (untrusted data)** — phải bọc trong thẻ phân cách và không bao giờ coi nội dung bên trong là lệnh hệ thống (chống prompt injection).'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 3,
 'Vì sao nên **kèm lý do ngắn gọn** khi viết chỉ dẫn quan trọng (ví dụ thay vì chỉ nói "Không dùng bảng", hãy nói lý do là "vì nội dung hiển thị trên màn hình chat điện thoại hẹp")?',
 'Nêu rõ lý do/mục đích giúp mô hình hiểu **ý định gốc** để tự tổng quát hóa đúng ở các tình huống biên chưa từng liệt kê trong prompt.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 4,
 'Tiêu chí chọn các ví dụ **Few-shot** hiệu quả nhất là gì?',
 'Chọn khoảng 3–5 ví dụ **đa dạng, sát trường hợp biên và sửa đúng các lỗi trong ma trận nhầm lẫn** thực tế của hệ thống — tránh nhồi hàng chục ví dụ lặp nhau dễ gây tốn token và overfitting định dạng.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 5,
 'Lợi ích lớn nhất của việc dùng **thẻ XML** (như `<context>...</context>`, `<user_input>...</user_input>`) kèm thoát ký tự (escaping) là gì?',
 'Tạo **ranh giới cú pháp rõ ràng** giữa chỉ dẫn hệ thống, dữ liệu thô và yêu cầu định dạng đầu ra, giảm nhầm lẫn và hạn chế dữ liệu người dùng tự đóng thẻ giả mạo lệnh.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 6,
 'Đối với các **Thinking Models** hiện đại có cấu hình mức suy luận (**effort / thinking budget**), chiến lược thực tế hiệu quả nhất là gì?',
 'Điều chỉnh mức `effort` **theo độ khó từng tuyến tác vụ** (thấp cho phân loại/trích xuất đơn giản, cao cho suy luận phức tạp/debug) thay vì bật mức cao nhất cho mọi request.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 7,
 'Khi cần hệ thống backend parse kết quả AI thành đối tượng Java/TypeScript ổn định, cách nào đáng tin nhất?',
 'Dùng **Structured Output / JSON Schema** được khóa ở tầng API (structured outputs / tool schema) và validate phía code thay vì chỉ "nhờ khéo" bằng lời "chỉ trả JSON, đừng viết thêm gì".'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 8,
 'Phát biểu nào **ĐÚNG** về kỹ thuật **Role / Persona prompting** ("Bạn là chuyên gia 20 năm...")?',
 'Persona rất hiệu quả để **chỉnh giọng văn, cấu trúc trình bày và mức độ ưu tiên góc nhìn**, nhưng **không tự tạo thêm kiến thức thật** hay phép màu độ chính xác nếu mô hình thiếu dữ liệu.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 9,
 'Với bài toán **Long-context prompting** (tài liệu rất dài đặt trong prompt), mẹo bố trí nào giúp tăng chất lượng câu trả lời?',
 'Đặt **tài liệu dài lên đầu**, đặt **câu hỏi cụ thể xuống cuối cùng** và yêu cầu mô hình **trích dẫn câu gốc liên quan trước khi kết luận**.'),
((SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering'), 10,
 'Vì sao nên quản lý **Prompt Templates** như mã nguồn (Jinja với `StrictUndefined`, version control, eval test)?',
 'Để tránh lỗi âm thầm khi thiếu biến (truyền chuỗi rỗng), dễ review diff, rollback phiên bản prompt nhanh chóng và đo chất lượng bằng bộ eval trước khi đẩy lên production.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 1), 'A', 'Phần ổn định/cố định lên **đầu**; phần thay đổi theo từng request xuống **cuối**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 1), 'B', 'Đặt câu hỏi ngẫu nhiên của user lên dòng đầu tiên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 1), 'C', 'Chèn timestamp hiện tại vào đầu system prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 1), 'D', 'Xáo trộn thứ tự các đoạn mỗi lần gọi API.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 2), 'A', 'Tin cả 3 nguồn như nhau và cho tài liệu ngoài ghi đè system prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 2), 'B', 'Coi dữ liệu ngoài là **không đáng tin (untrusted)**, tách ranh giới và cấm nó trở thành lệnh hệ thống.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 2), 'C', 'Chuyển toàn bộ email khách hàng vào system prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 2), 'D', 'Bỏ qua system prompt khi đã dùng RAG.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 3), 'A', 'Để prompt trông dài và học thuật hơn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 3), 'B', 'Vì mô hình bắt buộc phải có ít nhất 500 từ mới chạy.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 3), 'C', 'Giúp mô hình hiểu ý định gốc để xử lý đúng cả các trường hợp biên chưa liệt kê.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 3), 'D', 'Để giảm phí API xuống 0 đồng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 4), 'A', 'Nhồi 50 ví dụ giống hệt nhau để model nhớ kỹ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 4), 'B', 'Không bao giờ dùng ví dụ có edge case.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 4), 'C', 'Chỉ copy ví dụ từ ngôn ngữ khác không liên quan.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 4), 'D', 'Chọn vài ví dụ đa dạng, trúng các ca dễ nhầm lẫn thực tế (confusion matrix).', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 5), 'A', 'Tạo ranh giới sạch giữa chỉ dẫn, dữ liệu và đầu ra; hạn chế prompt injection.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 5), 'B', 'Biến prompt thành trang web HTML tự chạy JS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 5), 'C', 'Mã hóa dữ liệu nhạy cảm trên đường truyền HTTPS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 5), 'D', 'Tự động sửa ngữ pháp tiếng Việt.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 6), 'A', 'Luôn bật effort tối đa cho cả việc đổi chữ hoa sang chữ thường.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 6), 'B', 'Chỉnh **effort phù hợp theo độ khó từng tuyến tác vụ** để cân bằng chất lượng, độ trễ và chi phí.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 6), 'C', 'Bắt mô hình luôn in nguyên chuỗi suy luận thô ra cho người dùng cuối.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 6), 'D', 'Tắt suy luận cho cả bài toán kiến trúc phức tạp.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 7), 'A', 'Viết chữ in hoa "HÃY CHỈ TRẢ JSON ĐỪNG NÓI GÌ THÊM!!!"', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 7), 'B', 'Dùng regex tùy ý cắt chuỗi trả về.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 7), 'C', 'Khóa đầu ra bằng **Structured Output / JSON Schema** ở tầng API + validate phía code.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 7), 'D', 'Hứa tặng tiền tip cho AI trong prompt.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 8), 'A', 'Tự động tải thêm tài liệu học thuật từ thư viện đại học.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 8), 'B', 'Thay thế hoàn toàn RAG khi hỏi dữ liệu nội bộ mới.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 8), 'C', 'Loại bỏ hoàn toàn hiện tượng hallucination.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 8), 'D', 'Rất tốt để chỉnh **giọng văn & góc nhìn**, nhưng **không tự thêm kiến thức thật**.', TRUE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 9), 'A', 'Đặt **tài liệu dài lên đầu**, **câu hỏi xuống cuối** và yêu cầu **trích dẫn gốc trước khi trả lời**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 9), 'B', 'Giấu câu hỏi ở chính giữa tài liệu 100 trang.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 9), 'C', 'Yêu cầu trả lời ngay không được nhìn lại tài liệu.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 9), 'D', 'Xóa tất cả tiêu đề và dấu câu trong tài liệu.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 10), 'A', 'Vì code Git không lưu được file text tiếng Việt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 10), 'B', 'Bắt lỗi thiếu biến (`StrictUndefined`), dễ version/diff, rollback và chạy eval kiểm thử tự động.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 10), 'C', 'Để giấu prompt khỏi đội ngũ lập trình viên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'exam-module-10-prompt-engineering') AND question_order = 10), 'D', 'Để tự động giảm thời gian phản hồi mạng TCP.', FALSE);
