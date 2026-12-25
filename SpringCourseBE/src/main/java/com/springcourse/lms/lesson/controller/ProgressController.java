package com.springcourse.lms.lesson.controller;


import com.springcourse.lms.lesson.dto.LearningProgressSummaryResponse;
import com.springcourse.lms.lesson.service.ProgressService;
import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/progress")
@Tag(name = "Progress", description = "API thống kê tiến độ lộ trình 6 mô-đun")
public class ProgressController {

    private final ProgressService progressService;

    public ProgressController(ProgressService progressService) {
        this.progressService = progressService;
    }

    @GetMapping("/summary")
    @Operation(
            summary = "Tổng hợp tiến độ học xuyên suốt 6 khóa học và gợi ý bài học tiếp theo (yêu cầu đăng nhập JWT)",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<LearningProgressSummaryResponse> getSummary(
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(progressService.getProgressSummary(user.learnerKey()));
    }
}
