package com.springcourse.lms.quiz.repository;

import com.springcourse.lms.quiz.model.QuizQuestion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface QuizQuestionRepository extends JpaRepository<QuizQuestion, Long> {

    interface QuizQuestionCount {
        Long getQuizId();
        Long getQuestionCount();
    }

    @Query("""
            SELECT DISTINCT q FROM QuizQuestion q
            LEFT JOIN FETCH q.options
            WHERE q.quiz.id = :quizId
            ORDER BY q.questionOrder ASC
            """)
    List<QuizQuestion> findAllByQuizIdWithOptionsOrdered(@Param("quizId") Long quizId);

    @Query("""
            SELECT q.quiz.id AS quizId, COUNT(q.id) AS questionCount
            FROM QuizQuestion q
            WHERE q.quiz.id IN :quizIds
            GROUP BY q.quiz.id
            """)
    List<QuizQuestionCount> countByQuizIds(@Param("quizIds") Collection<Long> quizIds);
}
