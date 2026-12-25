INSERT INTO lesson_prerequisites (lesson_id, prerequisite_lesson_id, relation_type, rationale)
SELECT
    curr.id,
    prev.id,
    'BUILDS_ON',
    'Tiến trình tuần tự trong cùng khóa học: mỗi bài giải quyết vấn đề nảy sinh sau bài trước.'
FROM lessons curr
JOIN lessons prev
  ON prev.course_id = curr.course_id
 AND prev.lesson_order = curr.lesson_order - 1
ON CONFLICT (lesson_id, prerequisite_lesson_id) DO NOTHING;

INSERT INTO lesson_prerequisites (lesson_id, prerequisite_lesson_id, relation_type, rationale)
SELECT
    target.id,
    src.id,
    v.rel_type,
    v.rationale
FROM (
    VALUES
        ('roadmap-m1-prompting', 'prompt-eng-t01-prompting-in-2026', 'RELATED_TO', 'Mở rộng thực chiến về kỹ thuật Prompt Engineering hiện đại cho mô-đun 1 · Prompting.'),
        ('prompt-eng-t06-delimiters-xml-tags', 'roadmap-m1-prompting', 'BUILDS_ON', 'Đào sâu cách dùng thẻ XML và escape dữ liệu đã giới thiệu trong P01 và P03.'),
        ('prompt-eng-t12-structured-output', 'roadmap-m1-prompting', 'SOLVES_PROBLEM_FROM', 'Giải quyết dứt điểm lỗi JSON sai định dạng bằng schema cưỡng chế ở mức API.'),
        ('roadmap-m4-agent', 'ai-agents-t02-agent-loop', 'RELATED_TO', 'Bổ sung chi tiết thực chiến về 6 điều kiện dừng và sự tiến hóa từ ReAct cũ lên native tool calling.'),
        ('ai-agents-t03-tool-calling-mechanics', 'roadmap-m3-tool-calling-mcp', 'BUILDS_ON', 'Đi sâu vào trình tự 6 bước tool_use ↔ tool_result và các chế độ tool_choice.'),
        ('ai-agents-t14-a2a-lifecycle', 'roadmap-m3-tool-calling-mcp', 'SOLVES_PROBLEM_FROM', 'Giải quyết bài toán kết nối agent-tới-agent liên tổ chức nơi MCP (agent-tới-tool) chưa đủ.'),
        ('ai-agents-t17-research-agents', 'rag-t18-agentic-rag', 'RELATED_TO', 'Cùng áp dụng mô hình tác tử tự viết lại truy vấn, kiểm chứng lỗ hổng bằng chứng và trích dẫn nguồn.'),
        ('rag-t01-rag-in-one-page', 'roadmap-m9-rag', 'BUILDS_ON', 'Đi sâu so sánh RAG vs Long context vs Fine-tuning từ nền tảng mô-đun 9 · RAG.'),
        ('rag-t14-context-assembly-prompting', 'prompt-eng-t14-long-context', 'RELATED_TO', 'Cùng áp dụng quy tắc đặt tài liệu trước, câu hỏi sau và tránh hiệu ứng lạc ở giữa.'),
        ('rag-t15-grounded-generation-citations', 'prompt-eng-t15-rag-prompts-citations', 'RELATED_TO', 'Kết hợp mô hình dữ liệu Claim/Answer với API native citations.'),
        ('prompt-eng-t16-reducing-hallucinations', 'roadmap-x1-gateway-standard', 'SOLVES_PROBLEM_FROM', 'Triển khai chi tiết 5 lớp phòng thủ chống bịa đặt đáp ứng chuẩn Evaluation Gateway.'),
        ('ai-agents-t09-durable-execution', 'roadmap-m6-orchestrator', 'SOLVES_PROBLEM_FROM', 'Hiện thực hóa cơ chế checkpoint, deterministic replay và idempotency key run_id:step khi worker chết.')
) AS v(target_slug, src_slug, rel_type, rationale)
JOIN lessons target ON target.slug = v.target_slug
JOIN lessons src ON src.slug = v.src_slug
ON CONFLICT (lesson_id, prerequisite_lesson_id) DO NOTHING;

UPDATE courses c
SET
    lessons_count = sub.cnt,
    duration_hours = GREATEST(1, CEIL(sub.total_minutes / 60.0)::INTEGER),
    updated_at = NOW()
FROM (
    SELECT
        course_id,
        COUNT(*) AS cnt,
        COALESCE(SUM(estimated_minutes), 0) AS total_minutes
    FROM lessons
    GROUP BY course_id
) sub
WHERE c.id = sub.course_id;
