\echo '=== 1. TỔNG QUAN KHO KHÓA HỌC (v_catalog_overview) ==='
SELECT
    course_code,
    course_slug,
    actual_lessons_count,
    total_estimated_minutes,
    total_estimated_hours,
    concepts_count,
    checkins_count
FROM v_catalog_overview
ORDER BY module_order;

\echo '=== 2. KIỂM TRA SỐ LƯỢNG CHÍNH ==='
SELECT
    (SELECT COUNT(*) FROM learning_tracks) AS learning_tracks_count,
    (SELECT COUNT(*) FROM courses) AS courses_count,
    (SELECT COUNT(*) FROM course_sections) AS sections_count,
    (SELECT COUNT(*) FROM lessons) AS lessons_count,
    (SELECT COUNT(*) FROM lesson_concepts) AS concepts_count,
    (SELECT COUNT(*) FROM lesson_checkins) AS checkins_count,
    (SELECT COUNT(*) FROM lesson_prerequisites) AS prerequisites_count;

\echo '=== 3. KIỂM TRA ĐỦ source_page_index TỪ 0 ĐẾN 65 ==='
SELECT expected_idx AS missing_source_page_index
FROM generate_series(0, 65) AS expected_idx
WHERE NOT EXISTS (
    SELECT 1 FROM lessons l WHERE l.source_page_index = expected_idx
)
ORDER BY expected_idx;

\echo '=== 4. KIỂM TRA BÀI HỌC NGẮN (< 1500 KÝ TỰ) ==='
SELECT source_page_index, slug, LENGTH(content_markdown) AS content_len
FROM lessons
WHERE LENGTH(content_markdown) < 1500
ORDER BY source_page_index;

\echo '=== 5. KIỂM TRA BÀI HỌC THIẾU CONCEPT (< 2) HOẶC CHECKIN (< 2) ==='
SELECT
    l.source_page_index,
    l.slug,
    (SELECT COUNT(*) FROM lesson_concepts lc WHERE lc.lesson_id = l.id) AS concepts_cnt,
    (SELECT COUNT(*) FROM lesson_checkins chk WHERE chk.lesson_id = l.id) AS checkins_cnt
FROM lessons l
WHERE (SELECT COUNT(*) FROM lesson_concepts lc WHERE lc.lesson_id = l.id) < 2
   OR (SELECT COUNT(*) FROM lesson_checkins chk WHERE chk.lesson_id = l.id) < 2
ORDER BY l.source_page_index;

\echo '=== 6. KIỂM TRA FOREIGN KEY THIẾU INDEX ==='
SELECT
    c.conrelid::regclass AS table_name,
    a.attname AS fk_column
FROM pg_constraint c
JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY(c.conkey)
WHERE c.contype = 'f'
  AND NOT EXISTS (
      SELECT 1
      FROM pg_index i
      WHERE i.indrelid = c.conrelid
        AND i.indkey[0] = a.attnum
  );

\echo '=== 7. KIỂM TRA FULL-TEXT SEARCH ==='
SELECT 'hallucination' AS keyword, COUNT(*) AS matched_lessons
FROM lessons
WHERE search_vector @@ plainto_tsquery('simple', 'hallucination')
UNION ALL
SELECT 'agent' AS keyword, COUNT(*) AS matched_lessons
FROM lessons
WHERE search_vector @@ plainto_tsquery('simple', 'agent')
UNION ALL
SELECT 'vector' AS keyword, COUNT(*) AS matched_lessons
FROM lessons
WHERE search_vector @@ plainto_tsquery('simple', 'vector');

\echo '=== 8. KIỂM TRA COMPATIBILITY VIEWS CHO SpringCourseBE ==='
SELECT COUNT(*) AS v_spring_lms_courses_cnt FROM v_spring_lms_courses;
SELECT COUNT(*) AS v_spring_lms_lessons_cnt FROM v_spring_lms_lessons;

\echo '=== 9. ASSERTION TỔNG HỢP (FAIL NẾU KHÔNG ĐẠT) ==='
DO $$
DECLARE
    v_tracks INT;
    v_courses INT;
    v_lessons INT;
    v_missing_idx INT;
    v_short_lessons INT;
    v_concepts INT;
    v_checkins INT;
    v_missing_fk_idx INT;
BEGIN
    SELECT COUNT(*) INTO v_tracks FROM learning_tracks;
    SELECT COUNT(*) INTO v_courses FROM courses;
    SELECT COUNT(*) INTO v_lessons FROM lessons;
    SELECT COUNT(*) INTO v_missing_idx
      FROM generate_series(0, 65) AS g
      WHERE NOT EXISTS (SELECT 1 FROM lessons l WHERE l.source_page_index = g);
    SELECT COUNT(*) INTO v_short_lessons FROM lessons WHERE LENGTH(content_markdown) < 1500;
    SELECT COUNT(*) INTO v_concepts FROM lesson_concepts;
    SELECT COUNT(*) INTO v_checkins FROM lesson_checkins;
    SELECT COUNT(*) INTO v_missing_fk_idx
      FROM pg_constraint c
      JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY(c.conkey)
      WHERE c.contype = 'f'
        AND NOT EXISTS (
            SELECT 1 FROM pg_index i
            WHERE i.indrelid = c.conrelid AND i.indkey[0] = a.attnum
        );

    IF v_tracks < 1 THEN RAISE EXCEPTION 'Thiếu learning_tracks'; END IF;
    IF v_courses <> 4 THEN RAISE EXCEPTION 'Số lượng courses mong đợi 4, thực tế %', v_courses; END IF;
    IF v_lessons <> 66 THEN RAISE EXCEPTION 'Số lượng lessons mong đợi 66, thực tế %', v_lessons; END IF;
    IF v_missing_idx > 0 THEN RAISE EXCEPTION 'Còn thiếu % source_page_index trong 0..65', v_missing_idx; END IF;
    IF v_short_lessons > 0 THEN RAISE EXCEPTION 'Có % bài học quá ngắn (< 1500 ký tự)', v_short_lessons; END IF;
    IF v_concepts < 132 THEN RAISE EXCEPTION 'lesson_concepts mong đợi >= 132, thực tế %', v_concepts; END IF;
    IF v_checkins < 132 THEN RAISE EXCEPTION 'lesson_checkins mong đợi >= 132, thực tế %', v_checkins; END IF;
    IF v_missing_fk_idx > 0 THEN RAISE EXCEPTION 'Có % khóa ngoại thiếu index', v_missing_fk_idx; END IF;

    RAISE NOTICE 'PASSED: Toàn bộ kiểm tra kho khóa học ai_course_catalog đều ĐẠT!';
END $$;
