package com.springcourse.lms.lesson.repository;


import com.springcourse.lms.lesson.model.Lesson;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface LessonRepository extends JpaRepository<Lesson, Long> {

    interface CourseLessonCount {
        Long getCourseId();

        Long getLessonCount();
    }

    interface LessonOrderProjection {
        Long getId();

        Long getCourseId();

        Integer getLessonOrder();
    }

    List<Lesson> findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(Long courseId);

    long countByCourseIdAndPublishedTrue(Long courseId);

    @Query("""
            SELECT l.course.id AS courseId, COUNT(l.id) AS lessonCount
            FROM Lesson l
            WHERE l.published = true AND l.course.id IN :courseIds
            GROUP BY l.course.id
            """)
    List<CourseLessonCount> countPublishedByCourseIds(@Param("courseIds") Collection<Long> courseIds);

    @Query("""
            SELECT l.id AS id, l.course.id AS courseId, l.lessonOrder AS lessonOrder
            FROM Lesson l
            WHERE l.published = true AND l.course.id IN :courseIds
            """)
    List<LessonOrderProjection> findPublishedLessonOrdersByCourseIds(@Param("courseIds") Collection<Long> courseIds);

    @Query("SELECT l FROM Lesson l JOIN FETCH l.course WHERE l.slug = :slug AND l.published = true")
    Optional<Lesson> findBySlugWithCourse(@Param("slug") String slug);

    @Query("SELECT l FROM Lesson l JOIN FETCH l.course c WHERE l.published = true AND c.published = true ORDER BY c.moduleOrder ASC, l.lessonOrder ASC")
    List<Lesson> findAllPublishedWithCourseOrdered();
}
