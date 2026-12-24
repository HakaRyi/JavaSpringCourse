package com.springcourse.lms.course.repository;


import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.model.CourseLevel;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByPublishedTrueOrderByModuleOrderAsc();

    List<Course> findByPublishedTrueAndLevelOrderByModuleOrderAsc(CourseLevel level);

    Optional<Course> findBySlugAndPublishedTrue(String slug);
}
