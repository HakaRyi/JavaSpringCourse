package com.springcourse.lms.lesson.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "lesson_progress")
public class LessonProgress {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lesson_id", nullable = false)
    private Lesson lesson;

    @Column(name = "learner_key", nullable = false, length = 100)
    private String learnerKey;

    @Column(nullable = false)
    private boolean completed;

    @Column(name = "personal_notes", columnDefinition = "TEXT")
    private String personalNotes;

    @Column(name = "completed_at")
    private Instant completedAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected LessonProgress() {
    }

    public LessonProgress(Lesson lesson, String learnerKey) {
        this.lesson = lesson;
        this.learnerKey = learnerKey;
        this.completed = false;
        this.updatedAt = Instant.now();
    }

    public void update(boolean completed, String personalNotes) {
        Instant now = Instant.now();
        this.completed = completed;
        this.personalNotes = personalNotes;
        if (completed) {
            if (this.completedAt == null) {
                this.completedAt = now;
            }
        } else {
            this.completedAt = null;
        }
        this.updatedAt = now;
    }

    public Long getId() {
        return id;
    }

    public Lesson getLesson() {
        return lesson;
    }

    public String getLearnerKey() {
        return learnerKey;
    }

    public boolean isCompleted() {
        return completed;
    }

    public String getPersonalNotes() {
        return personalNotes;
    }

    public Instant getCompletedAt() {
        return completedAt;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }
}
