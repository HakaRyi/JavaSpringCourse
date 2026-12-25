package com.springcourse.lms.course.service.impl;

import com.springcourse.lms.common.exception.ResourceNotFoundException;
import com.springcourse.lms.course.dto.CourseDetailResponse;
import com.springcourse.lms.course.dto.CourseResponse;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.model.CourseLevel;
import com.springcourse.lms.course.repository.CourseRepository;
import com.springcourse.lms.course.service.CourseService;
import com.springcourse.lms.lesson.dto.LessonSummaryResponse;
import com.springcourse.lms.lesson.model.LessonProgress;
import com.springcourse.lms.lesson.repository.LessonProgressRepository;
import com.springcourse.lms.lesson.service.LessonService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
@Transactional(readOnly = true)
public class CourseServiceImpl implements CourseService {

    private final CourseRepository courseRepository;
    private final LessonProgressRepository progressRepository;
    private final LessonService lessonService;

    public CourseServiceImpl(
            CourseRepository courseRepository,
            LessonProgressRepository progressRepository,
            LessonService lessonService
    ) {
        this.courseRepository = courseRepository;
        this.progressRepository = progressRepository;
        this.lessonService = lessonService;
    }

    @Override
    public List<CourseResponse> getPublishedCourses(CourseLevel level, String keyword, String learnerKey) {
        List<Course> courses = (level != null)
                ? courseRepository.findByPublishedTrueAndLevelOrderByModuleOrderAsc(level)
                : courseRepository.findByPublishedTrueOrderByModuleOrderAsc();

        String normalizedKeyword = (keyword == null) ? "" : keyword.trim().toLowerCase(Locale.ROOT);

        Map<Long, Integer> completedByCourse = new HashMap<>();
        if (learnerKey != null && !learnerKey.isBlank()) {
            for (LessonProgress lp : progressRepository.findAllByLearnerKeyWithLesson(learnerKey)) {
                if (lp.isCompleted()) {
                    Long courseId = lp.getLesson().getCourse().getId();
                    completedByCourse.merge(courseId, 1, Integer::sum);
                }
            }
        }

        return courses.stream()
                .filter(course -> normalizedKeyword.isEmpty() || matchesKeyword(course, normalizedKeyword))
                .map(course -> CourseResponse.from(course, completedByCourse.getOrDefault(course.getId(), 0)))
                .toList();
    }

    @Override
    public CourseDetailResponse getCourseBySlug(String slug, String learnerKey) {
        Course course = courseRepository.findBySlugAndPublishedTrue(slug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học: " + slug));
        List<LessonSummaryResponse> lessons = lessonService.getLessonsForCourseEntity(course.getId(), learnerKey);
        return CourseDetailResponse.from(course, lessons);
    }

    private boolean matchesKeyword(Course course, String normalizedKeyword) {
        return course.getTitle().toLowerCase(Locale.ROOT).contains(normalizedKeyword)
                || course.getSubtitle().toLowerCase(Locale.ROOT).contains(normalizedKeyword);
    }
}
