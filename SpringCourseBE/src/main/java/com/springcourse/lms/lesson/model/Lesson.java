package com.springcourse.lms.lesson.model;

import com.springcourse.lms.course.model.Course;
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
@Table(name = "lessons")
public class Lesson {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @Column(nullable = false, unique = true, length = 160)
    private String slug;

    @Column(name = "lesson_order", nullable = false)
    private Integer lessonOrder;

    @Column(nullable = false, length = 250)
    private String title;

    @Column(nullable = false, length = 500)
    private String summary;

    @Column(name = "estimated_minutes", nullable = false)
    private Integer estimatedMinutes;

    @Column(name = "teaching_goal", nullable = false, columnDefinition = "TEXT")
    private String teachingGoal;

    @Column(name = "problem_statement", nullable = false, columnDefinition = "TEXT")
    private String problemStatement;

    @Column(name = "content_markdown", nullable = false, columnDefinition = "TEXT")
    private String contentMarkdown;

    @Column(name = "key_takeaways", nullable = false, columnDefinition = "TEXT")
    private String keyTakeaways;

    @Column(nullable = false)
    private boolean published = true;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected Lesson() {
    }

    public Long getId() {
        return id;
    }

    public Course getCourse() {
        return course;
    }

    public String getSlug() {
        return slug;
    }

    public Integer getLessonOrder() {
        return lessonOrder;
    }

    public String getTitle() {
        return title;
    }

    public String getSummary() {
        return summary;
    }

    public Integer getEstimatedMinutes() {
        return estimatedMinutes;
    }

    public String getTeachingGoal() {
        return teachingGoal;
    }

    public String getProblemStatement() {
        return problemStatement;
    }

    public String getContentMarkdown() {
        return contentMarkdown;
    }

    public String getKeyTakeaways() {
        return keyTakeaways;
    }

    public boolean isPublished() {
        return published;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }
}
