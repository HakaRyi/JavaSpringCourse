package com.springcourse.lms.course.controller;


import com.springcourse.lms.course.dto.CourseDetailResponse;
import com.springcourse.lms.course.dto.CourseResponse;
import com.springcourse.lms.course.model.CourseLevel;
import com.springcourse.lms.course.service.CourseService;
import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/courses")
@Tag(name = "Courses", description = "API quản lý và tra cứu khóa học Java & Spring Boot 4.2")
public class CourseController {

    private final CourseService courseService;

    public CourseController(CourseService courseService) {
        this.courseService = courseService;
    }

    @GetMapping
    @Operation(summary = "Lấy danh sách 6 khóa học theo thứ tự mô-đun kèm tiến độ hoàn thành (nếu đã đăng nhập)")
    public ApiResponse<List<CourseResponse>> getCourses(
            @RequestParam(required = false) CourseLevel level,
            @RequestParam(required = false, name = "q") String keyword,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(courseService.getPublishedCourses(level, keyword, learnerKey));
    }

    @GetMapping("/{slug}")
    @Operation(summary = "Lấy chi tiết khóa học kèm danh sách bài học theo slug")
    public ApiResponse<CourseDetailResponse> getCourseBySlug(
            @PathVariable String slug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(courseService.getCourseBySlug(slug, learnerKey));
    }
}
