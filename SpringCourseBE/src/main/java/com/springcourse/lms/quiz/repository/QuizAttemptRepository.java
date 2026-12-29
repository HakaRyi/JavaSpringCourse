package com.springcourse.lms.quiz.repository;

import com.springcourse.lms.quiz.model.QuizAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface QuizAttemptRepository extends JpaRepository<QuizAttempt, Long> {

    @Query("""
            SELECT a FROM QuizAttempt a
            JOIN FETCH a.quiz q
            WHERE a.learnerKey = :learnerKey AND q.id IN :quizIds
            ORDER BY a.submittedAt DESC, a.id DESC
            """)
    List<QuizAttempt> findByLearnerKeyAndQuizIds(
            @Param("learnerKey") String learnerKey,
            @Param("quizIds") Collection<Long> quizIds
    );

    List<QuizAttempt> findByQuizIdAndLearnerKeyOrderBySubmittedAtDescIdDesc(Long quizId, String learnerKey);

    @Query("""
            SELECT DISTINCT a FROM QuizAttempt a
            JOIN FETCH a.quiz q
            LEFT JOIN FETCH a.answers ans
            LEFT JOIN FETCH ans.question qq
            WHERE a.id = :attemptId AND q.slug = :quizSlug AND a.learnerKey = :learnerKey
            """)
    Optional<QuizAttempt> findDetailByIdAndQuizSlugAndLearnerKey(
            @Param("attemptId") Long attemptId,
            @Param("quizSlug") String quizSlug,
            @Param("learnerKey") String learnerKey
    );
}
