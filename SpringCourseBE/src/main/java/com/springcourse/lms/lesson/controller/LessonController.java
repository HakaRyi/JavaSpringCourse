package com.springcourse.lms.lesson.controller;


import com.springcourse.lms.lesson.dto.LessonDetailResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.dto.LessonSummaryResponse;
import com.springcourse.lms.lesson.dto.UpdateLessonProgressRequest;
import com.springcourse.lms.lesson.service.LessonService;
import com.springcourse.lms.lesson.service.ProgressService;
import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
@Tag(name = "Lessons", description = "API bài học theo phương pháp Problem-Driven Teaching và lưu tiến độ học")
public class LessonController {

    private final LessonService lessonService;
    private final ProgressService progressService;

    public LessonController(LessonService lessonService, ProgressService progressService) {
        this.lessonService = lessonService;
        this.progressService = progressService;
    }

    @GetMapping("/courses/{courseSlug}/lessons")
    @Operation(summary = "Lấy danh sách bài học của một khóa học kèm trạng thái hoàn thành (nếu đã đăng nhập)")
    public ApiResponse<List<LessonSummaryResponse>> getCourseLessons(
            @PathVariable String courseSlug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(lessonService.getLessonsForCourse(courseSlug, learnerKey));
    }

    @GetMapping("/lessons/{slug}")
    @Operation(
            summary = "Lấy chi tiết bài học 8 phần Problem-Driven Teaching (yêu cầu đăng nhập JWT)",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<LessonDetailResponse> getLessonDetail(
            @PathVariable String slug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(lessonService.getLessonDetail(slug, user.learnerKey()));
    }

    @PutMapping("/lessons/{slug}/progress")
    @Operation(
            summary = "Đánh dấu hoàn thành hoặc cập nhật ghi chú cá nhân cho bài học (yêu cầu đăng nhập JWT)",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<LessonProgressResponse> updateLessonProgress(
            @PathVariable String slug,
            @Valid @RequestBody UpdateLessonProgressRequest request,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(
                "Đã cập nhật tiến độ học tập",
                progressService.updateProgress(slug, user.learnerKey(), request)
        );
    }
}
