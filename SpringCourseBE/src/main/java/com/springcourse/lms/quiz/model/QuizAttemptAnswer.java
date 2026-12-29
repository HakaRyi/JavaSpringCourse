package com.springcourse.lms.quiz.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "quiz_attempt_answers")
public class QuizAttemptAnswer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "attempt_id", nullable = false)
    private QuizAttempt attempt;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "question_id", nullable = false)
    private QuizQuestion question;

    @Column(name = "selected_option_key", length = 4)
    private String selectedOptionKey;

    @Column(name = "is_correct", nullable = false)
    private boolean correct;

    protected QuizAttemptAnswer() {
    }

    public QuizAttemptAnswer(
            QuizAttempt attempt,
            QuizQuestion question,
            String selectedOptionKey,
            boolean correct
    ) {
        this.attempt = attempt;
        this.question = question;
        this.selectedOptionKey = selectedOptionKey;
        this.correct = correct;
    }

    public Long getId() {
        return id;
    }

    public QuizAttempt getAttempt() {
        return attempt;
    }

    public QuizQuestion getQuestion() {
        return question;
    }

    public String getSelectedOptionKey() {
        return selectedOptionKey;
    }

    public boolean isCorrect() {
        return correct;
    }
}
