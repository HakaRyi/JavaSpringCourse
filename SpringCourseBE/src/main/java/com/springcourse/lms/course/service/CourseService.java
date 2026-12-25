package com.springcourse.lms.course.service;

import com.springcourse.lms.course.dto.CourseDetailResponse;
import com.springcourse.lms.course.dto.CourseResponse;
import com.springcourse.lms.course.model.CourseLevel;

import java.util.List;

public interface CourseService {

    List<CourseResponse> getPublishedCourses(CourseLevel level, String keyword, String learnerKey);

    CourseDetailResponse getCourseBySlug(String slug, String learnerKey);
}
