CREATE OR REPLACE VIEW v_spring_lms_courses AS
SELECT
    c.id,
    c.slug,
    c.title,
    c.subtitle,
    c.description,
    c.level,
    c.duration_hours,
    c.lessons_count,
    c.instructor_name,
    c.thumbnail_url,
    c.published,
    c.module_order,
    c.prerequisites,
    c.learning_outcomes,
    c.tech_stack,
    c.created_at,
    c.updated_at
FROM courses c;

CREATE OR REPLACE VIEW v_spring_lms_lessons AS
SELECT
    l.id,
    l.course_id,
    l.slug,
    l.lesson_order,
    l.title,
    l.summary,
    l.estimated_minutes,
    l.teaching_goal,
    l.problem_statement,
    l.content_markdown,
    l.key_takeaways,
    l.published,
    l.created_at,
    l.updated_at
FROM lessons l;

CREATE OR REPLACE VIEW v_catalog_overview AS
SELECT
    t.slug AS track_slug,
    t.title AS track_title,
    c.code AS course_code,
    c.slug AS course_slug,
    c.title AS course_title,
    c.level,
    c.module_order,
    COUNT(DISTINCT l.id) AS actual_lessons_count,
    COALESCE(SUM(l.estimated_minutes), 0) AS total_estimated_minutes,
    ROUND(COALESCE(SUM(l.estimated_minutes), 0) / 60.0, 2) AS total_estimated_hours,
    (
        SELECT COUNT(*)
        FROM lesson_concepts lc
        JOIN lessons l2 ON l2.id = lc.lesson_id
        WHERE l2.course_id = c.id
    ) AS concepts_count,
    (
        SELECT COUNT(*)
        FROM lesson_checkins chk
        JOIN lessons l3 ON l3.id = chk.lesson_id
        WHERE l3.course_id = c.id
    ) AS checkins_count
FROM learning_tracks t
JOIN courses c ON c.track_id = t.id
LEFT JOIN lessons l ON l.course_id = c.id
GROUP BY
    t.id,
    t.slug,
    t.title,
    c.id,
    c.code,
    c.slug,
    c.title,
    c.level,
    c.module_order
ORDER BY t.display_order, c.module_order;
