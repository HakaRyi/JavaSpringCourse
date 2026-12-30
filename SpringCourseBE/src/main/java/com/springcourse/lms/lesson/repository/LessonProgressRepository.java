package com.springcourse.lms.lesson.repository;


import com.springcourse.lms.lesson.model.LessonProgress;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;

public interface LessonProgressRepository extends JpaRepository<LessonProgress, Long> {

    interface CourseCompletedCount {
        Long getCourseId();

        Long getCompletedCount();
    }

    Optional<LessonProgress> findByLessonIdAndLearnerKey(Long lessonId, String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l JOIN FETCH l.course WHERE lp.learnerKey = :learnerKey")
    List<LessonProgress> findAllByLearnerKeyWithLesson(@Param("learnerKey") String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l WHERE lp.learnerKey = :learnerKey AND l.id IN :lessonIds")
    List<LessonProgress> findByLearnerKeyAndLessonIds(
            @Param("learnerKey") String learnerKey,
            @Param("lessonIds") Collection<Long> lessonIds
    );

    @Query("""
            SELECT COUNT(lp.id)
            FROM LessonProgress lp
            WHERE lp.learnerKey = :learnerKey
              AND lp.completed = true
              AND lp.lesson.course.id = :courseId
              AND lp.lesson.published = true
            """)
    long countCompletedPublishedByCourseIdAndLearnerKey(
            @Param("courseId") Long courseId,
            @Param("learnerKey") String learnerKey
    );

    @Query("""
            SELECT lp.lesson.course.id AS courseId, COUNT(lp.id) AS completedCount
            FROM LessonProgress lp
            WHERE lp.learnerKey = :learnerKey
              AND lp.completed = true
              AND lp.lesson.published = true
              AND lp.lesson.course.id IN :courseIds
            GROUP BY lp.lesson.course.id
            """)
    List<CourseCompletedCount> countCompletedPublishedByCourseIdsAndLearnerKey(
            @Param("learnerKey") String learnerKey,
            @Param("courseIds") Collection<Long> courseIds
    );

    @Query("""
            SELECT lp.lesson.id
            FROM LessonProgress lp
            WHERE lp.learnerKey = :learnerKey
              AND lp.completed = true
              AND lp.lesson.published = true
              AND lp.lesson.course.id IN :courseIds
            """)
    Set<Long> findCompletedPublishedLessonIdsByCourseIdsAndLearnerKey(
            @Param("learnerKey") String learnerKey,
            @Param("courseIds") Collection<Long> courseIds
    );
}
