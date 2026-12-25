INSERT INTO learning_tracks (
    slug,
    title,
    subtitle,
    description,
    source_name,
    source_url,
    display_order,
    published
) VALUES (
    'ai-engineering',
    'Lộ trình AI Engineering Thực Chiến (L2c → L3a & Production AI)',
    'Hệ thống hóa kiến thức từ Prompting, Skill, Tool Calling/MCP, RAG đến AI Agents, Multi-Agent, Orchestrator, Workflow và Harness.',
    'Kho khóa học tiếng Việt biên soạn lại theo phương pháp học từ vấn đề (Problem-Driven Teaching) kết hợp giải thích đời thường (Simple Explanation). Mỗi bài học đi từ mục tiêu thực tế, rắc rối phát sinh, nguyên nhân gốc rễ, phép ẩn dụ gần gũi, cơ chế vận hành, lưu ý triển khai thật (production) cho tới vấn đề tiếp theo mở ra bài học kế tiếp.',
    'GIF.NTG L2c → L3a Technical Roadmap v1.1 & The Production Cheatsheets (PracticAI)',
    'https://roadmap-knowledge-flow.vercel.app/',
    1,
    TRUE
)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO courses (
    track_id,
    slug,
    code,
    title,
    subtitle,
    description,
    level,
    module_order,
    duration_hours,
    lessons_count,
    instructor_name,
    tech_stack,
    prerequisites,
    learning_outcomes,
    source_url,
    tags,
    published
)
SELECT
    t.id,
    v.slug,
    v.code,
    v.title,
    v.subtitle,
    v.description,
    v.level,
    v.module_order,
    v.duration_hours,
    v.lessons_count,
    v.instructor_name,
    v.tech_stack,
    v.prerequisites,
    v.learning_outcomes,
    v.source_url,
    v.tags,
    TRUE
FROM learning_tracks t
CROSS JOIN (
    VALUES
        (
            'l2c-l3a-ai-roadmap',
            'AI-ROADMAP',
            'Lộ trình kỹ thuật AI L2c → L3a: 9 tầng kiến trúc từ Prompt đến Harness',
            'Bản đồ tổng thể kết nối Prompting, Skill, Tool Calling/MCP, RAG, Agent, Multi-Agent, Orchestrator, Workflow và Harness cùng các chuẩn kiểm soát rủi ro.',
            'Khóa học hệ thống hóa toàn bộ lộ trình kỹ thuật GIF.NTG L2c → L3a v1.1 gồm 13 bài học bằng phương pháp học từ vấn đề (Problem-Driven Teaching) kết hợp giải thích đời thường (Simple Explanation). Học viên nắm được cách 9 tầng kiến trúc phối hợp, ranh giới giữa từng thành phần, cây quyết định chọn mẫu tối giản và chuẩn cổng đánh giá cùng bảng quyết định retry.',
            'INTERMEDIATE',
            1,
            6,
            13,
            'AI Engineering Curriculum Team',
            'Prompting · SKILL.md · MCP · RAG · Bounded Agent · Multi-Agent · Orchestrator · Workflow · Harness',
            'Có kinh nghiệm lập trình cơ bản và từng sử dụng mô hình ngôn ngữ lớn (LLM) qua giao diện chat hoặc API.',
            'Nắm vững 9 tầng kiến trúc AI từ nền tảng đến hạ tầng; biết cách chọn mẫu thiết kế đơn giản nhất đủ dùng; thiết kế được cổng đánh giá (gateway), chống lặp vô hạn, chống bịa đặt và giới hạn thử lại.',
            'https://roadmap-knowledge-flow.vercel.app/#roadmap-overview',
            ARRAY['roadmap', 'architecture', 'mcp', 'skill', 'harness', 'agent', 'rag', 'gateway']
        ),
        (
            'production-ai-agents',
            'AI-AGENTS',
            'AI Agents Thực Chiến: Từ Vòng Lặp Có Giới Hạn đến Hệ Thống Đa Tác Tử',
            'Học cách quyết định khi nào nên dùng quy trình cố định (workflow) hay tác tử tự chủ (agent), thiết kế vòng lặp, gọi công cụ, bộ nhớ, chạy bền vững và các mẫu điều phối.',
            'Khóa học tổng hợp 15 bài từ bộ cẩm nang AI Agents — The Production Cheatsheet, đi từ núm xoay tự chủ L0–L4, vòng lặp Observe-Think-Act đa cửa thoát, hợp đồng gọi công cụ tool_use/tool_result, lập kế hoạch, kiểm chứng, bộ nhớ 5 tầng, thực thi bền vững (checkpoints & idempotency), đến giao thức A2A và 3 tác tử chuyên biệt (coding, computer-use, research).',
            'ADVANCED',
            2,
            7,
            15,
            'AI Engineering Curriculum Team',
            'Agent Loop · tool_use/tool_result · Planning · Reflection · Memory · Durable Execution · A2A · Coding/Computer/Research Agents',
            'Đã nắm vững cơ bản về Prompt Engineering, API gọi LLM và đọc hiểu bản đồ L2c → L3a Roadmap.',
            'Biết phân biệt mức độ tự chủ của AI; xây dựng vòng lặp agent có điều kiện dừng rõ ràng; thiết kế cơ chế lập kế hoạch, tự kiểm tra, lưu bộ nhớ, chạy lại an toàn sau sự cố và giao tiếp giữa các agent (A2A).',
            'https://roadmap-knowledge-flow.vercel.app/#ai-agents-overview',
            ARRAY['ai-agents', 'agent-loop', 'tool-calling', 'memory', 'durable-execution', 'a2a', 'orchestration']
        ),
        (
            'production-rag-systems',
            'AI-RAG',
            'Hệ Thống RAG Thực Chiến: Truy Xuất Đúng, Trích Dẫn Chuẩn, Biết Từ Chối',
            'Đi trọn hai đường ống nạp dữ liệu và truy xuất để giúp AI trả lời dựa trên tài liệu riêng của bạn thay vì đoán mò.',
            'Khóa học gồm 19 bài đi sâu từ kiến trúc hai đường ống offline/online, tách văn bản giữ cấu trúc & khử trùng lặp, cắt đoạn & metadata, embedding & chỉ mục ANN/HNSW, chọn Vector DB thực dụng, tìm kiếm lai (Dense + BM25 + RRF), xếp hạng lại (re-ranking), biến đổi câu hỏi, phân quyền pre-filter ACL, lắp ráp ngữ cảnh chống lạc ở giữa, kiểm chứng trích dẫn đến Small-to-big, GraphRAG và Agentic RAG.',
            'INTERMEDIATE',
            3,
            8,
            19,
            'AI Engineering Curriculum Team',
            'Parsing · Chunking · Embeddings · ANN/HNSW · Vector DB · Hybrid Search · Re-ranking · ACL · Grounded Citations · GraphRAG · Agentic RAG',
            'Hiểu cơ bản về JSON, HTTP API và cách gọi mô hình ngôn ngữ lớn (LLM).',
            'Thiết kế được kiến trúc RAG hoàn chỉnh từ đọc tài liệu, cắt đoạn, nhúng vector, lập chỉ mục, tìm kiếm lai (hybrid search), xếp hạng lại, phân quyền truy cập đến trích dẫn nguồn chuẩn xác và biết nâng cấp lên GraphRAG hoặc Agentic RAG khi cần.',
            'https://roadmap-knowledge-flow.vercel.app/#rag-overview',
            ARRAY['rag', 'embeddings', 'vector-db', 'hybrid-search', 'reranking', 'chunking', 'graphrag', 'agentic-rag']
        ),
        (
            'production-prompt-engineering',
            'AI-PROMPT',
            'Kỹ Thuật Viết Prompt Thực Chiến (Production Prompt Engineering)',
            'Từ câu lệnh rõ ràng, thẻ XML, suy luận từng bước, đầu ra có cấu trúc đến mẫu prompt dùng lại như mã nguồn trong hệ thống thật.',
            'Khóa học gồm 19 bài hiện đại hóa tư duy viết prompt năm 2026: giải phẫu 6 phần chuẩn cache, 3 mức tin cậy system/user/data, chỉ dẫn cụ thể kèm lý do, few-shot từ ma trận nhầm lẫn, thẻ XML & thoát ký tự, Chain-of-thought, adaptive thinking & mức effort, chia chuỗi có cổng kiểm tra, self-consistency, ReAct, structured output, persona, long context, RAG prompts, 5 lớp chống bịa đặt, đa phương thức và templates Jinja StrictUndefined.',
            'BEGINNER',
            4,
            7,
            19,
            'AI Engineering Curriculum Team',
            'System/User Prompts · Few-shot · XML Delimiters · CoT · Thinking Effort · Prompt Chaining · ReAct · Structured Output · Multimodal · Templates',
            'Không yêu cầu kiến thức AI trước đó; biết đọc code cơ bản (JSON, Python/Java) là đủ.',
            'Viết được prompt có cấu trúc 6 phần ổn định, tách biệt chỉ dẫn với dữ liệu người dùng, ép đầu ra JSON chuẩn cho code xử lý, giảm bịa đặt, khai thác ngữ cảnh dài, ảnh/đa phương thức và quản lý prompt như mã nguồn bằng template.',
            'https://roadmap-knowledge-flow.vercel.app/#prompt-engineering-overview',
            ARRAY['prompt-engineering', 'structured-output', 'cot', 'xml', 'few-shot', 'react', 'hallucination', 'templates']
        )
) AS v(
    slug,
    code,
    title,
    subtitle,
    description,
    level,
    module_order,
    duration_hours,
    lessons_count,
    instructor_name,
    tech_stack,
    prerequisites,
    learning_outcomes,
    source_url,
    tags
)
WHERE t.slug = 'ai-engineering'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO course_sections (course_id, slug, title, subtitle, section_order)
SELECT
    c.id,
    s.slug,
    s.title,
    s.subtitle,
    s.section_order
FROM (
    VALUES
        ('l2c-l3a-ai-roadmap', 'overview', 'Tổng quan lộ trình', 'Bức tranh toàn cảnh 9 mô-đun và các chuẩn kỹ thuật', 1),
        ('l2c-l3a-ai-roadmap', 'building-blocks', 'Khối nền tảng (Building blocks)', 'Prompting, Skill, Tool Calling/MCP và RAG', 2),
        ('l2c-l3a-ai-roadmap', 'runtime-patterns', 'Mẫu vận hành (Runtime patterns)', 'Agent, Multi-agent, Orchestrator và Workflow', 3),
        ('l2c-l3a-ai-roadmap', 'infrastructure', 'Hạ tầng thực thi (Infrastructure)', 'Harness — lớp môi trường chạy bao quanh mô hình', 4),
        ('l2c-l3a-ai-roadmap', 'cross-cutting', 'Chuẩn áp dụng cho mọi mô-đun', 'Kiến trúc đầu-cuối, cách chọn mẫu và chuẩn cổng đánh giá', 5),

        ('production-ai-agents', 'overview', 'Tổng quan AI Agents', 'Bản đồ toàn bộ chủ đề trong bộ cẩm nang AI Agents', 1),
        ('production-ai-agents', 'foundations', 'Phần I · Nền tảng (Foundations)', 'Mức độ tự chủ, vòng lặp tác tử và hợp đồng gọi công cụ', 2),
        ('production-ai-agents', 'reasoning-and-memory', 'Phần II · Suy luận & Bộ nhớ (Reasoning & memory)', 'Lập kế hoạch, tự phản chiếu, bộ nhớ và thực thi bền vững', 3),
        ('production-ai-agents', 'agent-patterns', 'Phần III · Các mẫu kiến trúc (Agent patterns)', 'Chuỗi & định tuyến, điều phối-thợ, đánh giá-tối ưu và A2A', 4),
        ('production-ai-agents', 'specialised-agents', 'Phần IV · Tác tử chuyên biệt (Specialised agents)', 'Tác tử lập trình, điều khiển máy tính và nghiên cứu chuyên sâu', 5),

        ('production-rag-systems', 'overview', 'Tổng quan RAG', 'Bức tranh toàn bộ 18 chủ đề của hệ thống RAG thực chiến', 1),
        ('production-rag-systems', 'foundations', 'Phần I · Nền tảng (Foundations)', 'RAG trên một trang và kiến trúc tham chiếu hai đường ống', 2),
        ('production-rag-systems', 'ingestion-and-indexing', 'Phần II · Nạp dữ liệu & Lập chỉ mục (Ingestion & indexing)', 'Đọc tài liệu, cắt đoạn, nhúng vector, chỉ mục ANN và Vector DB', 3),
        ('production-rag-systems', 'retrieval', 'Phần III · Truy xuất (Retrieval)', 'Nguyên lý truy xuất, tìm kiếm lai, xếp hạng lại, biến đổi câu hỏi và phân quyền', 4),
        ('production-rag-systems', 'generation', 'Phần IV · Sinh câu trả lời (Generation)', 'Lắp ráp ngữ cảnh, câu trả lời có căn cứ và trích dẫn nguồn', 5),
        ('production-rag-systems', 'advanced-patterns', 'Phần V · Mẫu nâng cao (Advanced patterns)', 'Truy xuất nhỏ-lên-lớn, GraphRAG và Agentic RAG', 6),

        ('production-prompt-engineering', 'overview', 'Tổng quan Prompt Engineering', 'Bản đồ 18 chủ đề cốt lõi trong khóa học', 1),
        ('production-prompt-engineering', 'foundations', 'Phần I · Nền tảng (Foundations)', 'Cấu trúc prompt, system/user, chỉ dẫn rõ ràng, ví dụ mẫu và thẻ XML', 2),
        ('production-prompt-engineering', 'reasoning-and-workflows', 'Phần II · Suy luận & Quy trình (Reasoning & workflows)', 'Chain-of-thought, thinking models, chia nhỏ bài toán, bỏ phiếu và ReAct', 3),
        ('production-prompt-engineering', 'output-context-grounding', 'Phần III · Đầu ra, Ngữ cảnh & Căn cứ (Output, context & grounding)', 'Structured output, vai trò, ngữ cảnh dài, RAG prompt, chống bịa đặt và đa phương thức', 4),
        ('production-prompt-engineering', 'prompts-as-code', 'Phần IV · Prompt như mã nguồn (Prompts as code)', 'Mẫu prompt (template) và tách biến đầu vào an toàn', 5)
) AS s(course_slug, slug, title, subtitle, section_order)
JOIN courses c ON c.slug = s.course_slug
ON CONFLICT (course_id, slug) DO NOTHING;
