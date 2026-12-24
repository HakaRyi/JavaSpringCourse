package com.springcourse.lms.course.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "courses")
public class Course {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 150)
    private String slug;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, length = 300)
    private String subtitle;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private CourseLevel level;

    @Column(name = "duration_hours", nullable = false)
    private Integer durationHours;

    @Column(name = "lessons_count", nullable = false)
    private Integer lessonsCount;

    @Column(name = "instructor_name", nullable = false, length = 120)
    private String instructorName;

    @Column(name = "thumbnail_url", length = 500)
    private String thumbnailUrl;

    @Column(name = "module_order", nullable = false)
    private Integer moduleOrder;

    @Column(columnDefinition = "TEXT")
    private String prerequisites;

    @Column(name = "learning_outcomes", columnDefinition = "TEXT")
    private String learningOutcomes;

    @Column(name = "tech_stack", nullable = false, length = 200)
    private String techStack;

    @Column(nullable = false)
    private boolean published = true;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected Course() {
    }

    public Long getId() {
        return id;
    }

    public String getSlug() {
        return slug;
    }

    public String getTitle() {
        return title;
    }

    public String getSubtitle() {
        return subtitle;
    }

    public String getDescription() {
        return description;
    }

    public CourseLevel getLevel() {
        return level;
    }

    public Integer getDurationHours() {
        return durationHours;
    }

    public Integer getLessonsCount() {
        return lessonsCount;
    }

    public String getInstructorName() {
        return instructorName;
    }

    public String getThumbnailUrl() {
        return thumbnailUrl;
    }

    public Integer getModuleOrder() {
        return moduleOrder;
    }

    public String getPrerequisites() {
        return prerequisites;
    }

    public String getLearningOutcomes() {
        return learningOutcomes;
    }

    public String getTechStack() {
        return techStack;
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
