package com.springcourse.lms.quiz.repository;

import com.springcourse.lms.quiz.model.Quiz;
import com.springcourse.lms.quiz.model.QuizType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface QuizRepository extends JpaRepository<Quiz, Long> {

    @Query("""
            SELECT q FROM Quiz q
            JOIN FETCH q.course c
            WHERE q.published = true AND c.published = true
              AND (:type IS NULL OR q.quizType = :type)
              AND (:courseSlug IS NULL OR c.slug = :courseSlug)
            ORDER BY c.moduleOrder ASC,
                     CASE WHEN q.quizType = 'MINI_QUIZ' THEN 0 ELSE 1 END ASC,
                     COALESCE(q.afterLessonOrder, 9999) ASC,
                     q.id ASC
            """)
    List<Quiz> findAllPublishedFiltered(
            @Param("type") QuizType type,
            @Param("courseSlug") String courseSlug
    );

    @Query("""
            SELECT q FROM Quiz q
            JOIN FETCH q.course c
            WHERE q.published = true AND c.published = true
              AND c.slug = :courseSlug
            ORDER BY CASE WHEN q.quizType = 'MINI_QUIZ' THEN 0 ELSE 1 END ASC,
                     COALESCE(q.afterLessonOrder, 9999) ASC,
                     q.id ASC
            """)
    List<Quiz> findPublishedByCourseSlugOrdered(@Param("courseSlug") String courseSlug);

    @Query("""
            SELECT q FROM Quiz q
            JOIN FETCH q.course c
            WHERE q.slug = :slug AND q.published = true AND c.published = true
            """)
    Optional<Quiz> findBySlugAndPublishedTrueWithCourse(@Param("slug") String slug);
}
