package com.springcourse.lms.quiz.model;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "quiz_attempts")
public class QuizAttempt {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "quiz_id", nullable = false)
    private Quiz quiz;

    @Column(name = "learner_key", nullable = false, length = 100)
    private String learnerKey;

    @Column(name = "total_questions", nullable = false)
    private Integer totalQuestions;

    @Column(name = "correct_count", nullable = false)
    private Integer correctCount;

    @Column(name = "score_percent", nullable = false)
    private Integer scorePercent;

    @Column(nullable = false)
    private boolean passed;

    @Column(name = "duration_seconds", nullable = false)
    private Integer durationSeconds;

    @Column(name = "submitted_at", nullable = false)
    private Instant submittedAt;

    @OneToMany(mappedBy = "attempt", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private List<QuizAttemptAnswer> answers = new ArrayList<>();

    protected QuizAttempt() {
    }

    public QuizAttempt(
            Quiz quiz,
            String learnerKey,
            int totalQuestions,
            int correctCount,
            int scorePercent,
            boolean passed,
            int durationSeconds
    ) {
        this.quiz = quiz;
        this.learnerKey = learnerKey;
        this.totalQuestions = totalQuestions;
        this.correctCount = correctCount;
        this.scorePercent = scorePercent;
        this.passed = passed;
        this.durationSeconds = Math.max(0, durationSeconds);
        this.submittedAt = Instant.now();
    }

    public void addAnswer(QuizAttemptAnswer answer) {
        this.answers.add(answer);
    }

    public Long getId() {
        return id;
    }

    public Quiz getQuiz() {
        return quiz;
    }

    public String getLearnerKey() {
        return learnerKey;
    }

    public Integer getTotalQuestions() {
        return totalQuestions;
    }

    public Integer getCorrectCount() {
        return correctCount;
    }

    public Integer getScorePercent() {
        return scorePercent;
    }

    public boolean isPassed() {
        return passed;
    }

    public Integer getDurationSeconds() {
        return durationSeconds;
    }

    public Instant getSubmittedAt() {
        return submittedAt;
    }

    public List<QuizAttemptAnswer> getAnswers() {
        return answers;
    }
}
