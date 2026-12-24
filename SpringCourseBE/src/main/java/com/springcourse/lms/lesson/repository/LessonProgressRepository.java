package com.springcourse.lms.lesson.repository;


import com.springcourse.lms.lesson.model.LessonProgress;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface LessonProgressRepository extends JpaRepository<LessonProgress, Long> {

    Optional<LessonProgress> findByLessonIdAndLearnerKey(Long lessonId, String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l JOIN FETCH l.course WHERE lp.learnerKey = :learnerKey")
    List<LessonProgress> findAllByLearnerKeyWithLesson(@Param("learnerKey") String learnerKey);

    @Query("SELECT lp FROM LessonProgress lp JOIN FETCH lp.lesson l WHERE lp.learnerKey = :learnerKey AND l.id IN :lessonIds")
    List<LessonProgress> findByLearnerKeyAndLessonIds(
            @Param("learnerKey") String learnerKey,
            @Param("lessonIds") Collection<Long> lessonIds
    );
}
