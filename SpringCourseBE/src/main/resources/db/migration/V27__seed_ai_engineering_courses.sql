INSERT INTO courses (
    slug, title, subtitle, description, level, duration_hours, lessons_count,
    instructor_name, thumbnail_url, published, module_order, prerequisites,
    learning_outcomes, tech_stack
) VALUES (
    'l2c-l3a-ai-roadmap',
    'Lộ trình kỹ thuật AI L2c → L3a: 9 tầng kiến trúc từ Prompt đến Harness',
    'Bản đồ tổng thể kết nối Prompting, Skill, Tool Calling/MCP, RAG, Agent, Multi-Agent, Orchestrator, Workflow và Harness cùng các chuẩn kiểm soát rủi ro.',
    'Khóa học hệ thống hóa toàn bộ lộ trình kỹ thuật GIF.NTG L2c → L3a v1.1 gồm 13 bài học bằng phương pháp học từ vấn đề (Problem-Driven Teaching) kết hợp giải thích đời thường (Simple Explanation). Học viên nắm được cách 9 tầng kiến trúc phối hợp, ranh giới giữa từng thành phần, cây quyết định chọn mẫu tối giản và chuẩn cổng đánh giá cùng bảng quyết định retry.',
    'INTERMEDIATE',
    8,
    13,
    'AI Engineering Curriculum Team',
    NULL,
    TRUE,
    7,
    'Có kinh nghiệm lập trình cơ bản và từng sử dụng mô hình ngôn ngữ lớn (LLM) qua giao diện chat hoặc API.',
    'Nắm vững 9 tầng kiến trúc AI từ nền tảng đến hạ tầng; biết cách chọn mẫu thiết kế đơn giản nhất đủ dùng; thiết kế được cổng đánh giá (gateway), chống lặp vô hạn, chống bịa đặt và giới hạn thử lại.',
    'Prompting · SKILL.md · MCP · RAG · Bounded Agent · Multi-Agent · Orchestrator · Workflow · Harness'
);

INSERT INTO courses (
    slug, title, subtitle, description, level, duration_hours, lessons_count,
    instructor_name, thumbnail_url, published, module_order, prerequisites,
    learning_outcomes, tech_stack
) VALUES (
    'production-ai-agents',
    'AI Agents Thực Chiến: Từ Vòng Lặp Có Giới Hạn đến Hệ Thống Đa Tác Tử',
    'Học cách quyết định khi nào nên dùng quy trình cố định (workflow) hay tác tử tự chủ (agent), thiết kế vòng lặp, gọi công cụ, bộ nhớ, chạy bền vững và các mẫu điều phối.',
    'Khóa học tổng hợp 15 bài từ bộ cẩm nang AI Agents — The Production Cheatsheet, đi từ núm xoay tự chủ L0–L4, vòng lặp Observe-Think-Act đa cửa thoát, hợp đồng gọi công cụ tool_use/tool_result, lập kế hoạch, kiểm chứng, bộ nhớ 5 tầng, thực thi bền vững (checkpoints & idempotency), đến giao thức A2A và 3 tác tử chuyên biệt (coding, computer-use, research).',
    'ADVANCED',
    6,
    15,
    'AI Engineering Curriculum Team',
    NULL,
    TRUE,
    8,
    'Đã nắm vững cơ bản về Prompt Engineering, API gọi LLM và đọc hiểu bản đồ L2c → L3a Roadmap.',
    'Biết phân biệt mức độ tự chủ của AI; xây dựng vòng lặp agent có điều kiện dừng rõ ràng; thiết kế cơ chế lập kế hoạch, tự kiểm tra, lưu bộ nhớ, chạy lại an toàn sau sự cố và giao tiếp giữa các agent (A2A).',
    'Agent Loop · tool_use/tool_result · Planning · Reflection · Memory · Durable Execution · A2A · Coding/Computer/Research Agents'
);

INSERT INTO courses (
    slug, title, subtitle, description, level, duration_hours, lessons_count,
    instructor_name, thumbnail_url, published, module_order, prerequisites,
    learning_outcomes, tech_stack
) VALUES (
    'production-rag-systems',
    'Hệ Thống RAG Thực Chiến: Truy Xuất Đúng, Trích Dẫn Chuẩn, Biết Từ Chối',
    'Đi trọn hai đường ống nạp dữ liệu và truy xuất để giúp AI trả lời dựa trên tài liệu riêng của bạn thay vì đoán mò.',
    'Khóa học gồm 19 bài đi sâu từ kiến trúc hai đường ống offline/online, tách văn bản giữ cấu trúc & khử trùng lặp, cắt đoạn & metadata, embedding & chỉ mục ANN/HNSW, chọn Vector DB thực dụng, tìm kiếm lai (Dense + BM25 + RRF), xếp hạng lại (re-ranking), biến đổi câu hỏi, phân quyền pre-filter ACL, lắp ráp ngữ cảnh chống lạc ở giữa, kiểm chứng trích dẫn đến Small-to-big, GraphRAG và Agentic RAG.',
    'INTERMEDIATE',
    7,
    19,
    'AI Engineering Curriculum Team',
    NULL,
    TRUE,
    9,
    'Hiểu cơ bản về JSON, HTTP API và cách gọi mô hình ngôn ngữ lớn (LLM).',
    'Thiết kế được kiến trúc RAG hoàn chỉnh từ đọc tài liệu, cắt đoạn, nhúng vector, lập chỉ mục, tìm kiếm lai (hybrid search), xếp hạng lại, phân quyền truy cập đến trích dẫn nguồn chuẩn xác và biết nâng cấp lên GraphRAG hoặc Agentic RAG khi cần.',
    'Parsing · Chunking · Embeddings · ANN/HNSW · Vector DB · Hybrid Search · Re-ranking · ACL · Grounded Citations · GraphRAG · Agentic RAG'
);

INSERT INTO courses (
    slug, title, subtitle, description, level, duration_hours, lessons_count,
    instructor_name, thumbnail_url, published, module_order, prerequisites,
    learning_outcomes, tech_stack
) VALUES (
    'production-prompt-engineering',
    'Kỹ Thuật Viết Prompt Thực Chiến (Production Prompt Engineering)',
    'Từ câu lệnh rõ ràng, thẻ XML, suy luận từng bước, đầu ra có cấu trúc đến mẫu prompt dùng lại như mã nguồn trong hệ thống thật.',
    'Khóa học gồm 19 bài hiện đại hóa tư duy viết prompt năm 2026: giải phẫu 6 phần chuẩn cache, 3 mức tin cậy system/user/data, chỉ dẫn cụ thể kèm lý do, few-shot từ ma trận nhầm lẫn, thẻ XML & thoát ký tự, Chain-of-thought, adaptive thinking & mức effort, chia chuỗi có cổng kiểm tra, self-consistency, ReAct, structured output, persona, long context, RAG prompts, 5 lớp chống bịa đặt, đa phương thức và templates Jinja StrictUndefined.',
    'BEGINNER',
    7,
    19,
    'AI Engineering Curriculum Team',
    NULL,
    TRUE,
    10,
    'Không yêu cầu kiến thức AI trước đó; biết đọc code cơ bản (JSON, Python/Java) là đủ.',
    'Viết được prompt có cấu trúc 6 phần ổn định, tách biệt chỉ dẫn với dữ liệu người dùng, ép đầu ra JSON chuẩn cho code xử lý, giảm bịa đặt, khai thác ngữ cảnh dài, ảnh/đa phương thức và quản lý prompt như mã nguồn bằng template.',
    'System/User Prompts · Few-shot · XML Delimiters · CoT · Thinking Effort · Prompt Chaining · ReAct · Structured Output · Multimodal · Templates'
);
