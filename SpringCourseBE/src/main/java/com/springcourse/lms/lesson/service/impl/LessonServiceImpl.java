package com.springcourse.lms.lesson.service.impl;

import com.springcourse.lms.common.exception.ResourceNotFoundException;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.repository.CourseRepository;
import com.springcourse.lms.lesson.dto.CourseProgressItem;
import com.springcourse.lms.lesson.dto.LearningProgressSummaryResponse;
import com.springcourse.lms.lesson.dto.LessonCheckinResponse;
import com.springcourse.lms.lesson.dto.LessonDetailResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.dto.LessonSummaryResponse;
import com.springcourse.lms.lesson.dto.UpdateLessonProgressRequest;
import com.springcourse.lms.lesson.model.Lesson;
import com.springcourse.lms.lesson.model.LessonProgress;
import com.springcourse.lms.lesson.repository.LessonCheckinRepository;
import com.springcourse.lms.lesson.repository.LessonProgressRepository;
import com.springcourse.lms.lesson.repository.LessonRepository;
import com.springcourse.lms.lesson.service.LessonService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class LessonServiceImpl implements LessonService {

    private static final String DEFAULT_LEARNER_KEY = "default-learner";

    private final CourseRepository courseRepository;
    private final LessonRepository lessonRepository;
    private final LessonCheckinRepository checkinRepository;
    private final LessonProgressRepository progressRepository;

    public LessonServiceImpl(
            CourseRepository courseRepository,
            LessonRepository lessonRepository,
            LessonCheckinRepository checkinRepository,
            LessonProgressRepository progressRepository
    ) {
        this.courseRepository = courseRepository;
        this.lessonRepository = lessonRepository;
        this.checkinRepository = checkinRepository;
        this.progressRepository = progressRepository;
    }

    @Override
    public List<LessonSummaryResponse> getLessonsForCourse(String courseSlug, String learnerKey) {
        Course course = courseRepository.findBySlugAndPublishedTrue(courseSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học: " + courseSlug));
        return getLessonsForCourseEntity(course.getId(), learnerKey);
    }

    @Override
    public List<LessonSummaryResponse> getLessonsForCourseEntity(Long courseId, String learnerKey) {
        List<Lesson> lessons = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(courseId);
        if (lessons.isEmpty()) {
            return List.of();
        }
        Set<Long> completedIds = Set.of();
        if (learnerKey != null && !learnerKey.isBlank()) {
            List<Long> lessonIds = lessons.stream().map(Lesson::getId).toList();
            completedIds = progressRepository.findByLearnerKeyAndLessonIds(learnerKey, lessonIds).stream()
                    .filter(LessonProgress::isCompleted)
                    .map(lp -> lp.getLesson().getId())
                    .collect(Collectors.toSet());
        }

        Set<Long> finalCompletedIds = completedIds;
        return lessons.stream()
                .map(lesson -> LessonSummaryResponse.from(lesson, finalCompletedIds.contains(lesson.getId())))
                .toList();
    }

    @Override
    public LessonDetailResponse getLessonDetail(String lessonSlug, String learnerKey) {
        String key = normalizeLearnerKey(learnerKey);
        Lesson lesson = lessonRepository.findBySlugWithCourse(lessonSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + lessonSlug));
        Course course = lesson.getCourse();

        List<Lesson> siblings = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(course.getId());
        String previousSlug = null;
        String nextSlug = null;
        for (int i = 0; i < siblings.size(); i++) {
            if (siblings.get(i).getId().equals(lesson.getId())) {
                if (i > 0) {
                    previousSlug = siblings.get(i - 1).getSlug();
                }
                if (i + 1 < siblings.size()) {
                    nextSlug = siblings.get(i + 1).getSlug();
                }
                break;
            }
        }

        List<LessonCheckinResponse> checkins = checkinRepository
                .findByLessonIdOrderByQuestionOrderAsc(lesson.getId()).stream()
                .map(LessonCheckinResponse::from)
                .toList();

        LessonProgressResponse progress = progressRepository
                .findByLessonIdAndLearnerKey(lesson.getId(), key)
                .map(LessonProgressResponse::from)
                .orElseGet(() -> LessonProgressResponse.empty(lesson.getSlug(), key));

        return new LessonDetailResponse(
                lesson.getId(),
                lesson.getSlug(),
                course.getSlug(),
                course.getTitle(),
                course.getModuleOrder(),
                lesson.getLessonOrder(),
                lesson.getTitle(),
                lesson.getSummary(),
                lesson.getEstimatedMinutes(),
                lesson.getTeachingGoal(),
                lesson.getProblemStatement(),
                lesson.getContentMarkdown(),
                LessonDetailResponse.splitTakeaways(lesson.getKeyTakeaways()),
                checkins,
                progress,
                previousSlug,
                nextSlug
        );
    }

    @Override
    @Transactional
    public LessonProgressResponse updateProgress(
            String lessonSlug,
            String learnerKey,
            UpdateLessonProgressRequest request
    ) {
        String key = normalizeLearnerKey(learnerKey);
        Lesson lesson = lessonRepository.findBySlugWithCourse(lessonSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + lessonSlug));

        LessonProgress progress = progressRepository.findByLessonIdAndLearnerKey(lesson.getId(), key)
                .orElseGet(() -> new LessonProgress(lesson, key));

        progress.update(request.completed(), request.personalNotes());
        LessonProgress saved = progressRepository.save(progress);
        return LessonProgressResponse.from(saved);
    }

    @Override
    public LearningProgressSummaryResponse getProgressSummary(String learnerKey) {
        String key = normalizeLearnerKey(learnerKey);
        List<Lesson> allLessons = lessonRepository.findAllPublishedWithCourseOrdered();
        Set<Long> completedIds = progressRepository.findAllByLearnerKeyWithLesson(key).stream()
                .filter(LessonProgress::isCompleted)
                .map(lp -> lp.getLesson().getId())
                .collect(Collectors.toSet());

        Map<Long, Course> coursesById = new LinkedHashMap<>();
        Map<Long, Integer> totalByCourse = new LinkedHashMap<>();
        Map<Long, Integer> completedByCourse = new LinkedHashMap<>();

        String nextCourseSlug = null;
        String nextLessonSlug = null;
        String nextLessonTitle = null;

        for (Lesson lesson : allLessons) {
            Course course = lesson.getCourse();
            Long courseId = course.getId();
            coursesById.putIfAbsent(courseId, course);
            totalByCourse.merge(courseId, 1, Integer::sum);
            boolean done = completedIds.contains(lesson.getId());
            if (done) {
                completedByCourse.merge(courseId, 1, Integer::sum);
            } else if (nextLessonSlug == null) {
                nextCourseSlug = course.getSlug();
                nextLessonSlug = lesson.getSlug();
                nextLessonTitle = lesson.getTitle();
            }
        }

        List<CourseProgressItem> courseItems = new ArrayList<>();
        int totalLessons = 0;
        int totalCompleted = 0;
        for (Map.Entry<Long, Course> entry : coursesById.entrySet()) {
            Long courseId = entry.getKey();
            Course course = entry.getValue();
            int total = totalByCourse.getOrDefault(courseId, 0);
            int done = completedByCourse.getOrDefault(courseId, 0);
            int percent = total == 0 ? 0 : (int) Math.round((done * 100.0) / total);
            courseItems.add(new CourseProgressItem(
                    course.getSlug(),
                    course.getTitle(),
                    course.getModuleOrder(),
                    total,
                    done,
                    percent
            ));
            totalLessons += total;
            totalCompleted += done;
        }

        int overallPercent = totalLessons == 0 ? 0 : (int) Math.round((totalCompleted * 100.0) / totalLessons);

        return new LearningProgressSummaryResponse(
                key,
                courseItems.size(),
                totalLessons,
                totalCompleted,
                overallPercent,
                nextCourseSlug,
                nextLessonSlug,
                nextLessonTitle,
                courseItems
        );
    }

    private String normalizeLearnerKey(String learnerKey) {
        return (learnerKey == null || learnerKey.isBlank()) ? DEFAULT_LEARNER_KEY : learnerKey.trim();
    }
}
