package com.springcourse.lms.lesson.service.impl;

import com.springcourse.lms.common.exception.ResourceNotFoundException;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.lesson.dto.CourseProgressItem;
import com.springcourse.lms.lesson.dto.LearningProgressSummaryResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.dto.UpdateLessonProgressRequest;
import com.springcourse.lms.lesson.model.Lesson;
import com.springcourse.lms.lesson.model.LessonProgress;
import com.springcourse.lms.lesson.repository.LessonProgressRepository;
import com.springcourse.lms.lesson.repository.LessonRepository;
import com.springcourse.lms.lesson.service.ProgressService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class ProgressServiceImpl implements ProgressService {

    private static final String DEFAULT_LEARNER_KEY = "default-learner";

    private record CourseTotals(
            Map<Long, Course> coursesById,
            Map<Long, Integer> totalByCourse,
            Map<Long, Integer> completedByCourse
    ) {
    }

    private record RecommendedLesson(String courseSlug, String lessonSlug, String lessonTitle) {
        static RecommendedLesson empty() {
            return new RecommendedLesson(null, null, null);
        }
    }

    private final LessonRepository lessonRepository;
    private final LessonProgressRepository progressRepository;

    public ProgressServiceImpl(
            LessonRepository lessonRepository,
            LessonProgressRepository progressRepository
    ) {
        this.lessonRepository = lessonRepository;
        this.progressRepository = progressRepository;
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
    public LessonProgressResponse getLessonProgress(Long lessonId, String lessonSlug, String learnerKey) {
        String key = normalizeLearnerKey(learnerKey);
        return progressRepository.findByLessonIdAndLearnerKey(lessonId, key)
                .map(LessonProgressResponse::from)
                .orElseGet(() -> LessonProgressResponse.empty(lessonSlug, key));
    }

    @Override
    public Set<Long> getCompletedLessonIds(String learnerKey, List<Long> lessonIds) {
        if (learnerKey == null || learnerKey.isBlank() || lessonIds.isEmpty()) {
            return Set.of();
        }
        return progressRepository.findByLearnerKeyAndLessonIds(learnerKey, lessonIds).stream()
                .filter(LessonProgress::isCompleted)
                .map(lp -> lp.getLesson().getId())
                .collect(Collectors.toSet());
    }

    @Override
    public Map<Long, Integer> getCompletedCountsByCourse(String learnerKey) {
        Map<Long, Integer> completedByCourse = new HashMap<>();
        if (learnerKey == null || learnerKey.isBlank()) {
            return completedByCourse;
        }
        for (LessonProgress lp : progressRepository.findAllByLearnerKeyWithLesson(learnerKey)) {
            if (lp.isCompleted()) {
                Long courseId = lp.getLesson().getCourse().getId();
                completedByCourse.merge(courseId, 1, Integer::sum);
            }
        }
        return completedByCourse;
    }

    @Override
    public LearningProgressSummaryResponse getProgressSummary(String learnerKey) {
        String key = normalizeLearnerKey(learnerKey);
        List<Lesson> allLessons = lessonRepository.findAllPublishedWithCourseOrdered();
        Set<Long> completedIds = loadAllCompletedLessonIds(key);

        CourseTotals totals = aggregateCourseTotals(allLessons, completedIds);
        RecommendedLesson recommended = findNextRecommendedLesson(allLessons, completedIds);
        List<CourseProgressItem> courseItems = buildCourseProgressItems(totals);

        int totalLessons = allLessons.size();
        int totalCompleted = courseItems.stream().mapToInt(CourseProgressItem::completedLessons).sum();
        int overallPercent = calculatePercentage(totalCompleted, totalLessons);

        return new LearningProgressSummaryResponse(
                key,
                courseItems.size(),
                totalLessons,
                totalCompleted,
                overallPercent,
                recommended.courseSlug(),
                recommended.lessonSlug(),
                recommended.lessonTitle(),
                courseItems
        );
    }

    private Set<Long> loadAllCompletedLessonIds(String learnerKey) {
        return progressRepository.findAllByLearnerKeyWithLesson(learnerKey).stream()
                .filter(LessonProgress::isCompleted)
                .map(lp -> lp.getLesson().getId())
                .collect(Collectors.toSet());
    }

    private CourseTotals aggregateCourseTotals(List<Lesson> allLessons, Set<Long> completedIds) {
        Map<Long, Course> coursesById = new LinkedHashMap<>();
        Map<Long, Integer> totalByCourse = new LinkedHashMap<>();
        Map<Long, Integer> completedByCourse = new LinkedHashMap<>();

        for (Lesson lesson : allLessons) {
            Course course = lesson.getCourse();
            Long courseId = course.getId();
            coursesById.putIfAbsent(courseId, course);
            totalByCourse.merge(courseId, 1, Integer::sum);
            if (completedIds.contains(lesson.getId())) {
                completedByCourse.merge(courseId, 1, Integer::sum);
            }
        }
        return new CourseTotals(coursesById, totalByCourse, completedByCourse);
    }

    private RecommendedLesson findNextRecommendedLesson(List<Lesson> allLessons, Set<Long> completedIds) {
        return allLessons.stream()
                .filter(lesson -> !completedIds.contains(lesson.getId()))
                .findFirst()
                .map(lesson -> new RecommendedLesson(
                        lesson.getCourse().getSlug(),
                        lesson.getSlug(),
                        lesson.getTitle()
                ))
                .orElseGet(RecommendedLesson::empty);
    }

    private List<CourseProgressItem> buildCourseProgressItems(CourseTotals totals) {
        List<CourseProgressItem> courseItems = new ArrayList<>();
        for (Map.Entry<Long, Course> entry : totals.coursesById().entrySet()) {
            Long courseId = entry.getKey();
            Course course = entry.getValue();
            int total = totals.totalByCourse().getOrDefault(courseId, 0);
            int done = totals.completedByCourse().getOrDefault(courseId, 0);
            courseItems.add(new CourseProgressItem(
                    course.getSlug(),
                    course.getTitle(),
                    course.getModuleOrder(),
                    total,
                    done,
                    calculatePercentage(done, total)
            ));
        }
        return courseItems;
    }

    private int calculatePercentage(int completed, int total) {
        return total == 0 ? 0 : (int) Math.round((completed * 100.0) / total);
    }

    private String normalizeLearnerKey(String learnerKey) {
        return (learnerKey == null || learnerKey.isBlank()) ? DEFAULT_LEARNER_KEY : learnerKey.trim();
    }
}
