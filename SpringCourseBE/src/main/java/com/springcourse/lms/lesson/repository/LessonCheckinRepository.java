package com.springcourse.lms.lesson.repository;


import com.springcourse.lms.lesson.model.LessonCheckin;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LessonCheckinRepository extends JpaRepository<LessonCheckin, Long> {

    List<LessonCheckin> findByLessonIdOrderByQuestionOrderAsc(Long lessonId);
}
