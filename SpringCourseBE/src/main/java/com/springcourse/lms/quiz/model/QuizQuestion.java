package com.springcourse.lms.quiz.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "quiz_questions")
public class QuizQuestion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "quiz_id", nullable = false)
    private Quiz quiz;

    @Column(name = "question_order", nullable = false)
    private Integer questionOrder;

    @Column(name = "prompt_markdown", nullable = false, columnDefinition = "TEXT")
    private String promptMarkdown;

    @Column(name = "explanation_markdown", nullable = false, columnDefinition = "TEXT")
    private String explanationMarkdown;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @OneToMany(mappedBy = "question", fetch = FetchType.LAZY)
    @OrderBy("optionKey ASC")
    private List<QuizOption> options = new ArrayList<>();

    protected QuizQuestion() {
    }

    public Long getId() {
        return id;
    }

    public Quiz getQuiz() {
        return quiz;
    }

    public Integer getQuestionOrder() {
        return questionOrder;
    }

    public String getPromptMarkdown() {
        return promptMarkdown;
    }

    public String getExplanationMarkdown() {
        return explanationMarkdown;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public List<QuizOption> getOptions() {
        return options;
    }
}
