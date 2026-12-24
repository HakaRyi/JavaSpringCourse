package com.springcourse.lms.lesson.repository;


import com.springcourse.lms.lesson.model.Lesson;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface LessonRepository extends JpaRepository<Lesson, Long> {

    List<Lesson> findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(Long courseId);

    @Query("SELECT l FROM Lesson l JOIN FETCH l.course WHERE l.slug = :slug AND l.published = true")
    Optional<Lesson> findBySlugWithCourse(@Param("slug") String slug);

    @Query("SELECT l FROM Lesson l JOIN FETCH l.course c WHERE l.published = true AND c.published = true ORDER BY c.moduleOrder ASC, l.lessonOrder ASC")
    List<Lesson> findAllPublishedWithCourseOrdered();
}
