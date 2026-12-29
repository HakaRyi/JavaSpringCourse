-- In-course Checkpoint Mini-Quizzes for Modules 7..10 (AI Engineering)

-- ============================================================
-- MODULE 7: L2c -> L3a AI Roadmap (13 lessons): after 3, 6, 9, 13
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'l2c-l3a-ai-roadmap'), 'quiz-m7-c1-overview-prompt-skill', 'MINI_QUIZ',
 'Mini-quiz: Tổng quan, Prompting & Skill', 'Ôn nhanh cụm bài 7.1–7.3 về bản đồ 9 tầng, chỉ dẫn đáng tin và đóng gói SKILL.md.', 3, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'l2c-l3a-ai-roadmap'), 'quiz-m7-c2-mcp-rag-agent', 'MINI_QUIZ',
 'Mini-quiz: Tool/MCP, RAG & Agent', 'Ôn nhanh cụm bài 7.4–7.6 về khóa quyền tool, RAG mở sách và hàng rào cho Agent.', 6, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'l2c-l3a-ai-roadmap'), 'quiz-m7-c3-multi-orch-workflow', 'MINI_QUIZ',
 'Mini-quiz: Multi-agent, Orchestrator & Workflow', 'Ôn nhanh cụm bài 7.7–7.9 về chạy song song an toàn, điều phối và quy trình sản xuất.', 9, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'l2c-l3a-ai-roadmap'), 'quiz-m7-c4-harness-arch-gateway', 'MINI_QUIZ',
 'Mini-quiz: Harness, Chọn mẫu & Gateway Retry', 'Ôn nhanh cụm bài 7.10–7.13 về bộ khung runtime, kiến trúc đầu-cuối và bảng quyết định retry.', 13, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill'), 1,
 'Trong bản đồ L2c → L3a, thành phần nào biến kiến thức/quy trình lặp lại của đội ngũ thành gói tái sử dụng được?',
 '`Skill` (`SKILL.md`) đóng gói hướng dẫn, ràng buộc, bước làm chuẩn để AI dùng lại nhất quán.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill'), 2,
 'Nguy cơ lớn nhất khi nhét thẳng dữ liệu người dùng chưa lọc vào chung đoạn chỉ dẫn Prompting là gì?',
 'Nguy cơ **Prompt Injection** — kẻ xấu chèn câu lệnh giả mạo để đánh lừa mô hình bỏ qua quy tắc gốc.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill'), 3,
 'Vì sao không nên dồn mọi hướng dẫn dài 50 trang vào 1 prompt chung cho mọi tác vụ?',
 'Làm loãng sự chú ý của mô hình, tốn token không cần thiết và khó bảo trì — nên tách theo từng **Skill** nhỏ gọn nạp đúng lúc.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 1), 'A', '**Skill** (`SKILL.md`)', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 1), 'B', 'Ảnh thumbnail.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 1), 'C', 'Temperature = 1.0.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 1), 'D', 'CSS stylesheet.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 2), 'A', 'File log ngắn đi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 2), 'B', '**Prompt Injection** — dữ liệu giả làm lệnh hệ thống để thao túng AI.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 2), 'C', 'Màu chữ giao diện đổi sang đỏ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 2), 'D', 'Mô hình tự tắt máy.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 3), 'A', 'Vì LLM không hỗ trợ chữ in thường.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 3), 'B', 'Vì làm loãng ngữ cảnh, tốn tiền và khó bảo trì — nên tách thành các Skill chuyên biệt.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 3), 'C', 'Vì JSON chỉ dài tối đa 100 ký tự.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c1-overview-prompt-skill') AND question_order = 3), 'D', 'Vì Skill không cần kiểm thử.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent'), 1,
 'Giao thức **MCP** đóng vai trò giống cái gì khi kết nối AI với công cụ và nguồn dữ liệu?',
 'Giống cổng cắm chuẩn (như USB-C cho AI): giúp kết nối mô hình với nhiều tool/data source qua một hợp đồng thống nhất và kiểm soát quyền rõ ràng.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent'), 2,
 'Trong RAG, khi không tìm thấy đoạn tài liệu nào đủ liên quan để trả lời câu hỏi, hành vi đúng là gì?',
 'Nói rõ **không tìm thấy thông tin trong nguồn dữ liệu** (từ chối an toàn) thay vì cố bịa câu trả lời trôi chảy.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent'), 3,
 'Điểm khác nhau giữa một lần gọi LLM đơn lẻ và một **Agent** là gì?',
 'Agent chạy trong **vòng lặp** (gọi LLM → gọi tool → đọc kết quả → suy luận tiếp) cho tới khi đạt mục tiêu hoặc chạm điều kiện dừng.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 1), 'A', 'Chuẩn kết nối thống nhất (như USB-C) giữa AI và các tool/nguồn dữ liệu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 1), 'B', 'Trình duyệt web thay thế Chrome.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 1), 'C', 'Cơ sở dữ liệu SQL thay cho PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 1), 'D', 'Phần mềm nén file ZIP.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 2), 'A', 'Tự bịa ra số liệu nghe có vẻ hợp lý.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 2), 'B', 'Trả lời "từ chối có căn cứ" — báo chưa đủ dữ liệu trong tài liệu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 2), 'C', 'Trả mã HTTP 200 kèm chuỗi ngẫu nhiên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 2), 'D', 'Bỏ qua kiểm tra quyền người dùng để lục thêm.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 3), 'A', 'Agent luôn chạy nhanh hơn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 3), 'B', 'Agent không dùng System Prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 3), 'C', 'Agent chạy vòng lặp quan sát–hành động qua tool có giới hạn dừng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c2-mcp-rag-agent') AND question_order = 3), 'D', 'Agent chỉ trả lời đúng/sai.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow'), 1,
 'Rủi ro lớn nhất khi chạy nhiều Agent song song trên **cùng một trạng thái/tệp tin** mà không phân vùng là gì?',
 'Các agent dễ **giẫm chân, ghi đè kết quả** hoặc tạo ra quyết định mâu thuẫn nhau.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow'), 2,
 'Khi thiết kế **Workflow** cho production, **công tắc ngắt (kill switch)** có vai trò gì?',
 'Cho phép dừng ngay luồng tự động hóa khi phát hiện lỗi, chi phí tăng bất thường hoặc hành vi lệch chuẩn.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow'), 3,
 'Trách nhiệm của Orchestrator **sau khi** nhận kết quả từ các agent con là gì?',
 'Đối chiếu, **kiểm chứng** (phát hiện mâu thuẫn/thiếu bằng chứng) và tổng hợp lại trước khi trả cho người dùng.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 1), 'A', 'Xung đột ghi đè, giẫm chân nhau và kết quả mâu thuẫn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 1), 'B', 'Độ trễ mạng tự động giảm về 0.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 1), 'C', 'Mô hình tự giảm giá API.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 1), 'D', 'Không có rủi ro nào.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 2), 'A', 'Tự động tạo thêm 10 agent con khi gặp lỗi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 2), 'B', 'Ngắt khẩn cấp quy trình khi có sự cố hoặc vượt ngưỡng rủi ro/chi phí.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 2), 'C', 'Xóa sạch Git history.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 2), 'D', 'Tắt toàn bộ mã hóa HTTPS.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 3), 'A', 'Chuyển thẳng log thô không lọc cho khách hàng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 3), 'B', 'Bỏ qua kết quả nếu agent con trả lời ngắn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 3), 'C', 'Kiểm chứng, giải quyết mâu thuẫn và tổng hợp thành đầu ra đáng tin.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c3-multi-orch-workflow') AND question_order = 3), 'D', 'Lưu mật khẩu vào prompt.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway'), 1,
 'Đâu là yếu tố phân biệt **mẫu kiến trúc đơn giản** (Prompt/Workflow) với **Agent tự chủ** trong cây quyết định?',
 'Chỉ nâng lên Agent khi các bước tiếp theo **không thể viết cố định trước** mà phải tự thích nghi theo phản hồi thực tế.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway'), 2,
 'Khi retry một lỗi tạm thời (như HTTP `429`), kỹ thuật chuẩn nào tránh dội bão request vào server?',
 '**Exponential backoff kèm jitter** và luôn có giới hạn số lần thử tối đa (max retries).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway'), 3,
 'Nếu không có **Harness** kiểm soát, mô hình LLM thuần túy có tự thực thi code hay lưu bộ nhớ bền vững được không?',
 'Không. LLM chỉ dự đoán token văn bản; Harness mới là lớp runtime thực thi tool, giữ state và kiểm soát an toàn.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 1), 'A', 'Số bước tiếp theo phụ thuộc động vào phản hồi và không viết trước được cố định.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 1), 'B', 'Có hơn 2 dev trong team.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 1), 'C', 'Giao diện có dark mode.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 1), 'D', 'Dùng ngôn ngữ tiếng Việt.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 2), 'A', 'Retry liên tục không chờ trong vòng `while(true)`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 2), 'B', '**Exponential backoff kèm jitter** và giới hạn số lần thử.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 2), 'C', 'Nhân đôi kích thước prompt mỗi lần retry.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 2), 'D', 'Gửi thêm 50 request song song.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 3), 'A', 'Có, LLM tự chạy mọi file `.java` trong đầu.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 3), 'B', 'Không — Harness là runtime bọc ngoài chịu trách nhiệm gọi tool, state và giới hạn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 3), 'C', 'Có nếu đặt `temperature = 0`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m7-c4-harness-arch-gateway') AND question_order = 3), 'D', 'Chỉ cần đổi sang JSON.', FALSE);


-- ============================================================
-- MODULE 8: AI Agents (15 lessons): after 4, 8, 12, 15
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'production-ai-agents'), 'quiz-m8-c1-autonomy-loop-tools', 'MINI_QUIZ',
 'Mini-quiz: Tự chủ, Vòng lặp & Tool Calling', 'Ôn nhanh bài 8.1–8.4 về Autonomy dial, 6 cửa thoát và hợp đồng tool_use/tool_result.', 4, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-ai-agents'), 'quiz-m8-c2-plan-reflect-memory-durable', 'MINI_QUIZ',
 'Mini-quiz: Planning, Reflection, Memory & Durable', 'Ôn nhanh bài 8.5–8.8 về lập kế hoạch, tự kiểm chứng, đường ghi bộ nhớ và checkpoints.', 8, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-ai-agents'), 'quiz-m8-c3-patterns-a2a', 'MINI_QUIZ',
 'Mini-quiz: Điều phối & Giao thức A2A', 'Ôn nhanh bài 8.9–8.12 về Chaining/Routing, Orchestrator, Evaluator và A2A.', 12, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-ai-agents'), 'quiz-m8-c4-specialized-agents', 'MINI_QUIZ',
 'Mini-quiz: Coding, Computer-use & Research Agents', 'Ôn nhanh bài 8.13–8.15 về 3 tác tử chuyên biệt trong thực tế.', 15, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools'), 1,
 'Tùy chọn **`tool_choice`** nào ép mô hình **bắt buộc phải gọi đúng một công cụ cụ thể** (ví dụ `submit_classification`)?',
 'Đặt `tool_choice` chỉ định trực tiếp tên tool (`{ type: "tool", name: "..." }`) để ép đầu ra theo schema đó thay vì trả văn bản tự do.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools'), 2,
 'Cửa thoát (exit condition) nào giúp phát hiện Agent bị "kẹt" gọi đi gọi lại cùng một tool với cùng tham số?',
 'Bộ phát hiện **loop/repetition detection** — dừng và chuyển sang xử lý ngoại lệ hoặc hỏi người dùng khi lặp vô ích.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools'), 3,
 'Vì sao mỗi khối `tool_use` do mô hình phát ra phải được ghép đúng `tool_use_id` khi trả `tool_result`?',
 'Hợp đồng API yêu cầu khớp ID 1-1 để mô hình biết chính xác kết quả nào thuộc lời gọi công cụ nào (đặc biệt khi gọi nhiều tool song song).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 1), 'A', '`tool_choice` ép tên tool cụ thể (forced tool).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 1), 'B', '`tool_choice: none`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 1), 'C', 'Tắt schema validation.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 1), 'D', 'Tăng `max_tokens`.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 2), 'A', 'Tăng gấp đôi `temperature`.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 2), 'B', 'Bộ phát hiện **lặp hành động giống hệt (loop detection)** + giới hạn max steps.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 2), 'C', 'Tắt log console.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 2), 'D', 'Bỏ qua giá trị trả về của tool.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 3), 'A', 'Để đổi màu nút trên UI.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 3), 'B', 'Để giảm 50% RAM server.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 3), 'C', 'Để ánh xạ chính xác kết quả về đúng lời gọi tool (đặc biệt khi chạy song song).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c1-autonomy-loop-tools') AND question_order = 3), 'D', 'Không cần gửi `tool_use_id`.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable'), 1,
 'Điểm yếu chính của **Plan-and-execute** thuần cứng nếu không cho phép cập nhật lại kế hoạch (re-plan) là gì?',
 'Khi bước 2 trả về dữ liệu bất ngờ khác giả định ban đầu, kế hoạch cũ trở nên lỗi thời và cần cơ chế **re-plan**.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable'), 2,
 'Trong **Durable Execution**, khi gửi email thông báo hoặc tạo giao dịch thanh toán, khóa nào ngăn chạy trùng khi retry sau crash?',
 '**Idempotency key** gắn riêng cho từng thao tác có tác dụng phụ (side effect).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable'), 3,
 'Kiểm chứng nào nên ưu tiên trước khi hỏi một LLM thứ hai đánh giá câu trả lời?',
 'Kiểm tra tất định bằng code trước (JSON schema, regex, unit test, compiler) vì nhanh, rẻ và chắc chắn 100%.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 1), 'A', 'Kế hoạch trở nên lỗi thời khi môi trường trả kết quả khác giả định ban đầu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 1), 'B', 'Không thể chia nhỏ công việc thành danh sách.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 1), 'C', 'Chạy nhanh hơn gọi 1 câu prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 1), 'D', 'Tự động xóa checkpoints.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 2), 'A', '`api_key`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 2), 'B', '**Idempotency key**', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 2), 'C', '`primary_color`', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 2), 'D', '`temperature`', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 3), 'A', 'Hỏi 5 LLM khác nhau cùng lúc cho mọi lỗi cú pháp JSON.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 3), 'B', 'Đọc lướt bằng mắt người dùng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 3), 'C', 'Kiểm tra tất định bằng code (schema validator, compiler, unit tests).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c2-plan-reflect-memory-durable') AND question_order = 3), 'D', 'Bỏ qua kiểm chứng.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a'), 1,
 'Mẫu **Routing** (định tuyến) giúp tối ưu chi phí bằng cách nào?',
 'Phân loại yêu cầu dễ/khó ngay từ đầu để đẩy câu đơn giản vào model nhỏ/rẻ/nhanh và chỉ dùng model mạnh cho ca phức tạp.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a'), 2,
 'Khi dùng **Orchestrator-workers**, nên giới hạn yếu tố nào để tránh bùng nổ chi phí?',
 'Giới hạn **số lượng worker tối đa (fan-out limit)**, độ sâu đệ quy và tổng ngân sách token.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a'), 3,
 'Cặp so sánh nào đúng giữa **MCP** và **A2A**?',
 'MCP: Agent ↔ Tool/Data. A2A: Agent ↔ Agent độc lập.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 1), 'A', 'Đẩy câu hỏi đơn giản sang model rẻ/nhanh, câu khó sang model mạnh.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 1), 'B', 'Luôn chạy model đắt nhất cho mọi câu chào hỏi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 1), 'C', 'Tắt toàn bộ cache.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 1), 'D', 'Tạo thêm nhiều vòng lặp dư thừa.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 2), 'A', 'Số dòng comment trong README.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 2), 'B', '**Fan-out limit** (số worker tối đa), độ sâu và ngân sách token.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 2), 'C', 'Kích thước font chữ UI.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 2), 'D', 'Số lượng màu trên biểu đồ.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 3), 'A', 'MCP nối Agent với Agent; A2A nối DB với CSS.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 3), 'B', 'Hai chuẩn dùng chung cho đúng 1 mục đích duy nhất.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 3), 'C', 'MCP: Agent ↔ Tool/Data; A2A: Agent ↔ Agent độc lập.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c3-patterns-a2a') AND question_order = 3), 'D', 'A2A chỉ dùng khi không có mạng.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents'), 1,
 'Biện pháp an toàn **bắt buộc** trước khi cho **Computer-use / Browser Agent** nhấn nút "Thanh toán" hoặc "Xóa tài khoản" là gì?',
 'Yêu cầu **con người xác nhận (human-in-the-loop approval)** đối với các hành động không thể hoàn tác hoặc rủi ro cao.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents'), 2,
 'Tại sao **Coding Agent** nên chạy lệnh terminal/test trong **sandbox cô lập**?',
 'Để giới hạn phạm vi thiệt hại (filesystem, network, credentials) nếu agent chạy nhầm lệnh nguy hiểm hoặc gặp prompt injection.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents'), 3,
 'Đầu ra chuẩn mực của một **Research Agent** cần có yếu tố nào để người đọc tin tưởng?',
 'Báo cáo tổng hợp có **trích dẫn nguồn kiểm chứng được** cho từng nhận định quan trọng.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 1), 'A', 'Cho tự bấm ngay không hỏi gì cho mượt UX.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 1), 'B', 'Yêu cầu **con người xác nhận (human-in-the-loop)** trước hành động rủi ro cao.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 1), 'C', 'Lưu số thẻ tín dụng vào system prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 1), 'D', 'Tắt toàn bộ log hành động.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 2), 'A', 'Cô lập rủi ro nếu agent chạy lệnh phá hoại hoặc dính prompt injection.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 2), 'B', 'Để agent có thể truy cập trực tiếp database production.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 2), 'C', 'Để bỏ qua unit tests.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 2), 'D', 'Vì JVM bắt buộc phải chạy trong container.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 3), 'A', 'Không cần nguồn để đọc cho gọn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 3), 'B', 'Chỉ cần viết thật dài.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 3), 'C', 'Các nhận định gắn kèm **trích dẫn nguồn gốc kiểm chứng được**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m8-c4-specialized-agents') AND question_order = 3), 'D', 'Chỉ trả JSON thô không có URL.', FALSE);


-- ============================================================
-- MODULE 9: RAG Systems (19 lessons): after 4, 8, 12, 16, 19
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'production-rag-systems'), 'quiz-m9-c1-arch-ingestion', 'MINI_QUIZ',
 'Mini-quiz: Kiến trúc RAG & Ingestion', 'Ôn nhanh bài 9.1–9.4 về hai đường ống và tầm quan trọng của parsing.', 4, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-rag-systems'), 'quiz-m9-c2-chunking-embed-ann', 'MINI_QUIZ',
 'Mini-quiz: Chunking, Embeddings & ANN', 'Ôn nhanh bài 9.5–9.8 về cắt đoạn giữ nghĩa, metadata và chỉ mục HNSW.', 8, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-rag-systems'), 'quiz-m9-c3-vectordb-hybrid-rerank', 'MINI_QUIZ',
 'Mini-quiz: Hybrid Search & Re-ranking', 'Ôn nhanh bài 9.9–9.12 về truy xuất lai Dense + BM25 + RRF và re-ranking.', 12, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-rag-systems'), 'quiz-m9-c4-query-acl-context-cite', 'MINI_QUIZ',
 'Mini-quiz: ACL, Ngữ cảnh & Trích dẫn', 'Ôn nhanh bài 9.13–9.16 về biến đổi câu hỏi, pre-filter ACL và chống lạc ở giữa.', 16, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-rag-systems'), 'quiz-m9-c5-advanced-rag', 'MINI_QUIZ',
 'Mini-quiz: Small-to-big, GraphRAG & Agentic RAG', 'Ôn nhanh bài 9.17–9.19 về các kiến trúc RAG nâng cao.', 19, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion'), 1,
 'Khi cần dạy LLM cách **trả lời theo giọng văn mới** thay vì cập nhật tài liệu thay đổi hằng ngày, ta nên chọn phương pháp nào?',
 '**RAG** hợp cho tri thức động/riêng tư cần trích dẫn nguồn; **Fine-tuning** hợp hơn cho thay đổi phong cách, định dạng hoặc hành vi đặc thù.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion'), 2,
 'Tại sao bước **khử trùng lặp (deduplication)** rất quan trọng trong Ingestion?',
 'Tài liệu trùng lặp làm Top-K kết quả bị chiếm toàn bản sao giống hệt nhau, lãng phí ngữ cảnh và giảm độ đa dạng bằng chứng.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion'), 3,
 'Khi tách PDF có chứa bảng biểu phức tạp, mất cấu trúc cột sẽ gây hại gì?',
 'Số liệu lệch cột khiến LLM đọc sai mối liên hệ giữa tiêu đề cột và giá trị ngay cả khi retrieval lấy đúng đoạn.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 1), 'A', '**Fine-tuning** cho phong cách/hành vi; **RAG** cho dữ liệu mới/cần trích dẫn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 1), 'B', 'Fine-tuning để lưu bảng giá cập nhật mỗi phút.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 1), 'C', 'RAG không hỗ trợ tài liệu nội bộ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 1), 'D', 'Tự sửa trọng số tay bằng Excel.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 2), 'A', 'Vì file trùng làm Top-K đầy bản sao giống nhau, mất chỗ cho bằng chứng hữu ích khác.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 2), 'B', 'Vì vector database không lưu được 2 câu giống nhau.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 2), 'C', 'Để giảm độ chính xác xuống một nửa.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 2), 'D', 'Không có lợi ích gì.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 3), 'A', 'Tăng tốc truy xuất gấp 5 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 3), 'B', 'Làm lệch nghĩa giữa nhãn cột và số liệu dù retrieval tìm đúng trang.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 3), 'C', 'Tự sửa lỗi chính tả PDF.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c1-arch-ingestion') AND question_order = 3), 'D', 'Không ảnh hưởng vì LLM tự đoán được mọi bảng vỡ.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann'), 1,
 'Mục đích của **overlap** (gối đầu) giữa 2 chunk liền kề là gì?',
 'Giữ liên kết ngữ cảnh để một câu hoặc ý quan trọng không bị cắt đứt làm đôi mất nghĩa ngay tại ranh giới chunk.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann'), 2,
 'Gắn **metadata** (như `document_id`, `section_title`, `updated_at`, `acl_roles`) vào mỗi chunk giúp ích gì?',
 'Hỗ trợ lọc chính xác theo phòng ban, ngày hiệu lực, phân quyền truy cập và tạo trích dẫn nguồn rõ ràng.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann'), 3,
 'Vì sao chiến lược cắt đoạn **theo cấu trúc (Markdown heading / section)** thường tốt hơn cắt cứng theo đúng N ký tự?',
 'Giữ mỗi chunk trọn vẹn một ý/mục logic thay vì chặt ngang câu văn hoặc đoạn code.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 1), 'A', 'Làm tăng dung lượng database cho vui.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 1), 'B', 'Tránh chặt đứt ý quan trọng ngay tại ranh giới giữa hai chunk.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 1), 'C', 'Xóa bớt các tiêu đề cũ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 1), 'D', 'Thay thế hoàn toàn embedding model.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 2), 'A', 'Hỗ trợ lọc theo nguồn/thời gian/quyền ACL và trích dẫn chính xác.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 2), 'B', 'Tự sửa lỗi OCR.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 2), 'C', 'Giảm số chiều của vector embedding.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 2), 'D', 'Bỏ qua bước xếp hạng lại.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 3), 'A', 'Cắt theo ký tự luôn giữ trọn đoạn code hơn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 3), 'B', 'Không có sự khác biệt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 3), 'C', 'Giữ trọn một mục/ý logic thay vì chặt ngang câu hoặc bảng.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c2-chunking-embed-ann') AND question_order = 3), 'D', 'Giảm thời gian compile Java.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank'), 1,
 'Vì sao **RRF (Reciprocal Rank Fusion)** rất được ưa chuộng khi gộp kết quả BM25 và Vector Search?',
 'RRF trộn dựa trên **thứ hạng (rank)** thay vì điểm số thô khác thang đo (BM25 không bị giới hạn 0..1 như cosine similarity).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank'), 2,
 'Tại sao **không nên** chép nguyên một ngưỡng similarity threshold (ví dụ `score > 0.8`) từ bài blog trên mạng?',
 'Phân phối điểm cosine khác nhau tùy **model embedding, ngôn ngữ và tập dữ liệu** của bạn — bắt buộc phải đo và hiệu chỉnh trên bộ eval riêng.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank'), 3,
 'Vì sao không dùng **Cross-Encoder Re-ranker** để quét thẳng toàn bộ 1 triệu tài liệu ngay từ đầu?',
 'Cross-Encoder chính xác nhưng chậm/tốn compute vì phải xử lý từng cặp `(query, doc)`. Chỉ chạy nó trên top 20–50 ứng viên sau bước tìm kiếm nhanh.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 1), 'A', 'Vì trộn theo **thứ hạng**, không bị lệch thang điểm giữa BM25 và cosine similarity.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 1), 'B', 'Vì xóa sạch metadata trước khi xếp hạng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 1), 'C', 'Vì không cần chạy tìm kiếm vector nữa.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 1), 'D', 'Vì chỉ chạy được trên GPU H100.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 2), 'A', 'Vì ngưỡng `0.8` là sai trên mọi model.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 2), 'B', 'Vì phân phối điểm phụ thuộc model embedding & dữ liệu riêng — phải hiệu chỉnh trên eval set.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 2), 'C', 'Vì vector database không trả điểm số.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 2), 'D', 'Vì điểm cosine luôn âm.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 3), 'A', 'Vì Cross-Encoder không hiểu câu hỏi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 3), 'B', 'Vì quá chậm/đắt trên triệu bản ghi; chỉ nên chạy trên top ứng viên đã lọc nhanh.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 3), 'C', 'Vì nó chỉ hỗ trợ tối đa 3 từ khóa.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c3-vectordb-hybrid-rerank') AND question_order = 3), 'D', 'Vì nó làm mất kết quả chính xác.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite'), 1,
 'Kỹ thuật **Query Rewriting** hữu ích nhất trong cuộc trò chuyện nhiều lượt (multi-turn chat) khi nào?',
 'Khi user hỏi tiếp câu mơ hồ dựa trên ngữ cảnh trước (ví dụ "Thế còn gói Pro thì sao?"), ta viết lại thành câu truy vấn đầy đủ trước khi tìm kiếm.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite'), 2,
 'Công thức một câu trả lời đáng tin trong **Grounded Generation** là gì?',
 '**Nhận định + Bằng chứng (trích dẫn đúng đoạn/nguồn)** — và từ chối khi thiếu bằng chứng.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite'), 3,
 'Vì sao **post-filtering** ACL (lấy Top-10 toàn cục rồi mới loại bỏ tài liệu mật) đôi khi làm kết quả bị rỗng?',
 'Nếu cả 10 kết quả đầu đều là tài liệu người dùng không có quyền xem, sau khi lọc sẽ còn 0 đoạn dù thực tế vẫn còn tài liệu công khai phù hợp ở hạng 11–20.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 1), 'A', 'Khi user hỏi nối tiếp mơ hồ ("Thế còn nó thì sao?") cần làm rõ trước khi retrieval.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 1), 'B', 'Khi muốn tắt hoàn toàn bộ nhớ chat.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 1), 'C', 'Khi câu hỏi đã là mã lỗi chính xác.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 1), 'D', 'Khi muốn bỏ qua index BM25.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 2), 'A', 'Nhận định dài + lời hứa độ chính xác 100%.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 2), 'B', '**Nhận định + Bằng chứng (trích dẫn nguồn xác thực)**.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 2), 'C', 'Chỉ đưa link trang chủ công ty.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 2), 'D', 'Không cần trích dẫn để câu văn tự nhiên.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 3), 'A', 'Không bao giờ bị rỗng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 3), 'B', 'Nếu top-K ban đầu toàn tài liệu mật, lọc sau sẽ còn 0 kết quả hợp lệ cho user.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 3), 'C', 'Làm lộ tên bảng SQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c4-query-acl-context-cite') AND question_order = 3), 'D', 'Gây crash JVM.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag'), 1,
 '**Contextual Retrieval** (bổ sung vài câu ngữ cảnh tài liệu/mục vào đầu mỗi chunk trước khi embed) giải quyết vấn đề gì?',
 'Giúp những chunk ngắn đứng lẻ (như "Doanh thu tăng 12% quý này") không bị mất thông tin "công ty nào, năm nào" khi tìm kiếm.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag'), 2,
 'Khi xây **Agentic RAG**, vì sao vẫn nên **"giữ đường nhanh" (fast path)**?',
 'Đa số câu hỏi dễ chỉ cần 1 lượt tìm kiếm + trả lời nhanh rẻ; không nên bắt mọi câu đi qua vòng lặp Agent nhiều bước chậm và tốn tiền.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag'), 3,
 'Điểm bất lợi chính của **GraphRAG** khi triển khai thực tế là gì?',
 'Chi phí xây dựng, duy trì đồ thị tri thức (entity/relation extraction) và độ trễ/độ phức tạp vận hành cao hơn nhiều so với RAG chuẩn.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 1), 'A', 'Giữ ngữ cảnh (tài liệu nào, mục nào, thời gian nào) cho các chunk ngắn đứng lẻ.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 1), 'B', 'Xóa bớt nội dung tài liệu cho ngắn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 1), 'C', 'Bỏ qua embedding hoàn toàn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 1), 'D', 'Tăng kích thước font PDF.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 2), 'A', 'Để câu hỏi đơn giản vẫn được trả lời nhanh và rẻ qua 1 lượt retrieval chuẩn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 2), 'B', 'Để tắt tính năng trích dẫn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 2), 'C', 'Để ép mọi câu phải chạy 10 vòng Agent.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 2), 'D', 'Không cần lưu lịch sử.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 3), 'A', 'Không thể lưu trữ quan hệ giữa các thực thể.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 3), 'B', 'Chi phí trích xuất, cập nhật đồ thị và độ phức tạp vận hành cao hơn RAG chuẩn.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 3), 'C', 'Không chạy được với tiếng Việt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m9-c5-advanced-rag') AND question_order = 3), 'D', 'Tự động xóa vector DB.', FALSE);


-- ============================================================
-- MODULE 10: Prompt Engineering (19 lessons): after 4, 8, 12, 16, 19
-- ============================================================
INSERT INTO quizzes (course_id, slug, quiz_type, title, description, after_lesson_order, time_limit_minutes, pass_score_percent, published) VALUES
((SELECT id FROM courses WHERE slug = 'production-prompt-engineering'), 'quiz-m10-c1-anatomy-trust', 'MINI_QUIZ',
 'Mini-quiz: Tư duy 2026, Giải phẫu & Tin cậy', 'Ôn nhanh bài 10.1–10.4 về 6 phần chuẩn cache và 3 mức tin cậy.', 4, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-prompt-engineering'), 'quiz-m10-c2-instructions-fewshot-xml-cot', 'MINI_QUIZ',
 'Mini-quiz: Chỉ dẫn, Few-shot, XML & CoT', 'Ôn nhanh bài 10.5–10.8 về viết rõ ràng, ví dụ mẫu, phân cách và suy luận.', 8, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-prompt-engineering'), 'quiz-m10-c3-thinking-chain-react', 'MINI_QUIZ',
 'Mini-quiz: Effort, Chaining & ReAct', 'Ôn nhanh bài 10.9–10.12 về mức suy luận, chia chuỗi và mô tả tool.', 12, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-prompt-engineering'), 'quiz-m10-c4-structured-long-rag', 'MINI_QUIZ',
 'Mini-quiz: Structured Output, Persona & Long Context', 'Ôn nhanh bài 10.13–10.16 về khóa JSON Schema, bối cảnh dài và prompt RAG.', 16, NULL, 70, TRUE),
((SELECT id FROM courses WHERE slug = 'production-prompt-engineering'), 'quiz-m10-c5-hallucination-multimodal-tpl', 'MINI_QUIZ',
 'Mini-quiz: Chống bịa đặt, Đa phương thức & Templates', 'Ôn nhanh bài 10.17–10.19 về quản lý Prompt như mã nguồn thực thụ.', 19, NULL, 70, TRUE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust'), 1,
 'Thói quen viết prompt kiểu cũ năm 2023 nào **KHÔNG còn hiệu quả/nên bỏ** trong năm 2026?',
 'Các mẹo cảm tính như "hãy hít thở sâu", "tôi sẽ tip $200" hay copy nguyên chuỗi thần chú cố định không bằng chỉ dẫn rõ ràng + schema + eval thực nghiệm.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust'), 2,
 'Điều gì làm **vỡ cache (cache miss)** toàn bộ phần prompt phía sau?',
 'Thay đổi dù chỉ vài ký tự ở **phần đầu** prompt (như chèn timestamp hiện tại vào system prompt).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust'), 3,
 'Khi xử lý dữ liệu email từ khách hàng, nó thuộc mức độ tin cậy nào?',
 'Mức **thấp nhất (untrusted data)** — chỉ xem là dữ liệu cần đọc/phân tích, tuyệt đối không thi hành lệnh nằm trong đó.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 1), 'A', 'Dùng câu "tôi sẽ thưởng $200" thay cho tiêu chí rõ ràng và eval.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 1), 'B', 'Đánh giá prompt bằng bộ test case (eval).', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 1), 'C', 'Dùng JSON Schema cho đầu ra cấu trúc.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 1), 'D', 'Tách system prompt với dữ liệu người dùng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 2), 'A', 'Giữ cố định system prompt ở đầu.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 2), 'B', 'Chèn timestamp thay đổi liên tục ngay đầu system prompt.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 2), 'C', 'Đặt câu hỏi mới của người dùng ở cuối cùng.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 2), 'D', 'Tái sử dụng tool definitions.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 3), 'A', 'Cao hơn system prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 3), 'B', 'Tin cậy ngang config backend.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 3), 'C', '**Untrusted data** — phải tách ranh giới và không thi hành lệnh bên trong.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c1-anatomy-trust') AND question_order = 3), 'D', 'Bỏ qua không cần validate.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot'), 1,
 'Khi viết hướng dẫn, tại sao câu khẳng định ("Trả lời ngắn gọn 3 gạch đầu dòng") thường hiệu quả hơn chỉ liệt kê toàn câu cấm ("Đừng viết dài, đừng lan man")?',
 'Nói rõ **điều muốn đạt được** cho mô hình mục tiêu cụ thể hơn là chỉ cấm chung chung.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot'), 2,
 'Rủi ro nếu đầu vào người dùng chứa sẵn chuỗi `</document>` khi bạn bọc dữ liệu bằng thẻ `<document>...</document>` là gì?',
 'Người dùng có thể **phá vỡ thẻ phân cách (tag breakout / injection)** để chèn lệnh mới — cần escape/loại bỏ hoặc dùng delimiter ngẫu nhiên.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot'), 3,
 'Ý tưởng cốt lõi của **Chain-of-Thought (CoT)** là gì?',
 'Cho phép mô hình viết ra các bước suy luận trung gian ("nháp") trước khi chốt đáp án cuối, giảm lỗi nhảy cóc với bài toán logic/nhiều bước.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 1), 'A', 'Vì mô hình nắm rõ hành vi mong muốn cụ thể hơn so với chỉ cấm mơ hồ.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 1), 'B', 'Vì mô hình không hiểu từ "không".', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 1), 'C', 'Vì câu khẳng định luôn tốn gấp đôi token.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 1), 'D', 'Không có lý do kỹ thuật nào.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 2), 'A', 'Tự động sửa định dạng XML.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 2), 'B', 'Phá vỡ ranh giới thẻ để giả mạo chỉ dẫn (prompt injection).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 2), 'C', 'Làm server hết RAM.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 2), 'D', 'Làm JSON parser bị chậm.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 3), 'A', 'Bỏ qua câu hỏi và trả ngẫu nhiên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 3), 'B', 'Lưu lịch sử vĩnh viễn vào DB.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 3), 'C', 'Suy luận từng bước trung gian trước khi đưa kết luận cuối.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c2-instructions-fewshot-xml-cot') AND question_order = 3), 'D', 'Chỉ dùng cho bài toán vẽ ảnh.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react'), 1,
 'Khi chia nhỏ 1 tác vụ phức tạp thành **Prompt Chaining** có cổng kiểm tra giữa các bước, lợi ích lớn nhất là gì?',
 'Giảm tải cho từng lần gọi, dễ kiểm tra/sửa đúng bước bị lỗi bằng code và cô lập failure thay vì bắt 1 prompt làm tất cả.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react'), 2,
 '**Self-consistency** hoạt động theo nguyên lý nào?',
 'Lấy mẫu nhiều đường suy luận độc lập rồi chọn **đáp án chiếm đa số (majority vote)** để tăng độ tin cậy cho bài toán suy luận khó.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react'), 3,
 'Trong **ReAct / Tool-use**, phần nào thực sự quyết định mô hình gọi **đúng** công cụ?',
 '**Tên và mô tả rõ ràng của tool + từng tham số schema** (bao gồm khi nào NÊN và KHÔNG NÊN gọi).');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 1), 'A', 'Dễ kiểm soát, debug và đặt cổng kiểm chứng tại từng bước nhỏ.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 1), 'B', 'Đảm bảo không bao giờ gọi API quá 1 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 1), 'C', 'Thay thế hoàn toàn database.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 1), 'D', 'Giảm cần thiết của validation.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 2), 'A', 'Chỉ chạy 1 lần với prompt thật ngắn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 2), 'B', 'Chạy nhiều đường suy luận và chọn đáp án theo đa số phiếu.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 2), 'C', 'Luôn lấy đáp án của lần chạy đầu tiên.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 2), 'D', 'Xóa bớt context của câu hỏi.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 3), 'A', 'Font chữ trong IDE.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 3), 'B', 'Số dòng code bên trong hàm thực thi.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 3), 'C', 'Tên, mô tả công cụ và mô tả schema từng tham số (chính là prompt).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c3-thinking-chain-react') AND question_order = 3), 'D', 'Thứ tự import package.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag'), 1,
 'Khi định nghĩa JSON Schema cho **Structured Output**, vì sao đặt **mô tả ngắn gọn** trên từng field (và enum hợp lệ) lại giúp mô hình trả đúng hơn?',
 'Giúp mô hình hiểu rõ ngữ nghĩa và tập giá trị cho phép của từng trường, giảm nhầm kiểu hoặc tự đặt tên enum mới.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag'), 2,
 'Trong **RAG prompt**, yêu cầu trích dẫn **nguyên văn đoạn ngắn (verbatim quote)** trước khi diễn giải giúp gì?',
 'Giảm hiện tượng mô hình "bịa nguồn" hoặc ghép ý không có trong tài liệu, đồng thời dễ kiểm chứng tự động bằng code (`contains`).'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag'), 3,
 'Khi dùng **Role/Persona**, câu nào là hiểu đúng?',
 'Dùng persona để chỉnh giọng điệu, đối tượng độc giả và format trình bày — không thay thế được tài liệu nguồn thật.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 1), 'A', 'Làm rõ ngữ nghĩa và tập giá trị enum hợp lệ cho mô hình.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 1), 'B', 'Để tự động tạo bảng PostgreSQL.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 1), 'C', 'Giảm cần thiết của parse JSON.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 1), 'D', 'Tự sửa lỗi mạng.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 2), 'A', 'Để câu trả lời khó đọc hơn.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 2), 'B', 'Giảm bịa nguồn và dễ đối chiếu kiểm chứng bằng code xem trích dẫn có thật không.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 2), 'C', 'Tự tăng độ phân giải ảnh.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 2), 'D', 'Bỏ qua bước retrieval.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 3), 'A', 'Ghi "Bạn là bác sĩ" sẽ làm AI tự có hồ sơ bệnh án của user.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 3), 'B', 'Persona giúp không cần RAG nữa.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 3), 'C', 'Chỉnh giọng điệu/đối tượng trình bày tốt, nhưng không tự sinh thêm dữ kiện thật.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c4-structured-long-rag') AND question_order = 3), 'D', 'Persona luôn làm tăng token vô ích.', FALSE);

INSERT INTO quiz_questions (quiz_id, question_order, prompt_markdown, explanation_markdown) VALUES
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl'), 1,
 'Khi thiết kế **Image/Multimodal prompt**, hướng dẫn nào giúp giảm đoán mò trên ảnh mờ hoặc thiếu chi tiết?',
 'Yêu cầu **mô tả những gì thực sự thấy trước**, đánh giá sau và **cho phép ghi rõ "không đọc rõ/mờ"** thay vì ép đoán.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl'), 2,
 'Chế độ **`StrictUndefined`** trong Jinja Prompt Template ngăn chặn lỗi nguy hiểm nào?',
 'Nó báo lỗi ngay khi code quên truyền biến bắt buộc thay vì âm thầm thay bằng chuỗi rỗng `""` gửi cho LLM.'),
((SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl'), 3,
 'Để giảm bịa đặt (hallucination) bền vững trên production, cách nào hiệu quả nhất?',
 'Kết hợp **nhiều lớp phòng thủ (defense in depth)**: chỉ dẫn cho phép từ chối + RAG nguồn chuẩn + trích dẫn nguyên văn + kiểm chứng đầu ra + eval định kỳ.');

INSERT INTO quiz_options (question_id, option_key, content_markdown, is_correct) VALUES
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 1), 'A', 'Mô tả trung thực trước, đánh giá sau và cho phép báo "mờ/không đọc rõ".', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 1), 'B', 'Ép mô hình luôn đoán bằng được con số trên ảnh mờ.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 1), 'C', 'Giảm độ phân giải ảnh xuống 10x10 pixel.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 1), 'D', 'Tắt system prompt khi gửi ảnh.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 2), 'A', 'Ngăn render âm thầm chuỗi rỗng khi quên truyền biến bắt buộc vào template.', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 2), 'B', 'Tự động dịch prompt sang tiếng Anh.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 2), 'C', 'Nén prompt nhỏ lại 10 lần.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 2), 'D', 'Cho phép bỏ qua thẻ XML.', FALSE),

((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 3), 'A', 'Chỉ thêm 1 dòng "hãy trung thực tuyệt đối" vào đầu prompt.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 3), 'B', 'Tăng `temperature` lên 1.8.', FALSE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 3), 'C', 'Xếp chồng **nhiều lớp phòng thủ** (quyền từ chối, RAG nguồn, trích dẫn nguyên văn, kiểm chứng, eval).', TRUE),
((SELECT id FROM quiz_questions WHERE quiz_id = (SELECT id FROM quizzes WHERE slug = 'quiz-m10-c5-hallucination-multimodal-tpl') AND question_order = 3), 'D', 'Xóa bộ test eval để tiết kiệm thời gian.', FALSE);
