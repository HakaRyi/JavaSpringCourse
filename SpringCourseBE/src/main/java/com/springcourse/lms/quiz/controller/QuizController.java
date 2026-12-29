package com.springcourse.lms.quiz.controller;

import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.common.response.ApiResponse;
import com.springcourse.lms.quiz.dto.QuizAttemptDetailResponse;
import com.springcourse.lms.quiz.dto.QuizDetailResponse;
import com.springcourse.lms.quiz.dto.QuizSummaryResponse;
import com.springcourse.lms.quiz.dto.SubmitQuizAttemptRequest;
import com.springcourse.lms.quiz.model.QuizType;
import com.springcourse.lms.quiz.service.QuizService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
@Tag(name = "Quizzes", description = "API bài kiểm tra tổng hợp và mini-quiz ôn tập theo cụm bài học")
public class QuizController {

    private final QuizService quizService;

    public QuizController(QuizService quizService) {
        this.quizService = quizService;
    }

    @GetMapping("/quizzes")
    @Operation(summary = "Lấy danh sách bài kiểm tra / mini-quiz kèm điểm cao nhất (nếu đã đăng nhập)")
    public ApiResponse<List<QuizSummaryResponse>> getQuizzes(
            @RequestParam(required = false) QuizType type,
            @RequestParam(required = false) String courseSlug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(quizService.getQuizzes(type, courseSlug, learnerKey));
    }

    @GetMapping("/courses/{courseSlug}/quizzes")
    @Operation(summary = "Lấy danh sách mini-quiz và bài kiểm tra của một khóa học")
    public ApiResponse<List<QuizSummaryResponse>> getCourseQuizzes(
            @PathVariable String courseSlug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        String learnerKey = user == null ? null : user.learnerKey();
        return ApiResponse.ok(quizService.getCourseQuizzes(courseSlug, learnerKey));
    }

    @GetMapping("/quizzes/{slug}")
    @Operation(
            summary = "Lấy chi tiết câu hỏi của bài kiểm tra hoặc mini-quiz (yêu cầu đăng nhập JWT)",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<QuizDetailResponse> getQuizDetail(
            @PathVariable String slug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(quizService.getQuizDetail(slug, user.learnerKey()));
    }

    @PostMapping("/quizzes/{slug}/attempts")
    @Operation(
            summary = "Nộp bài kiểm tra / mini-quiz, chấm điểm và lưu lịch sử làm bài",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<QuizAttemptDetailResponse> submitAttempt(
            @PathVariable String slug,
            @Valid @RequestBody SubmitQuizAttemptRequest request,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(
                "Đã nộp bài và lưu kết quả",
                quizService.submitAttempt(slug, user.learnerKey(), request)
        );
    }

    @GetMapping("/quizzes/{slug}/attempts/{attemptId}")
    @Operation(
            summary = "Xem lại chi tiết một lần làm bài trước đó",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<QuizAttemptDetailResponse> getAttemptDetail(
            @PathVariable String slug,
            @PathVariable Long attemptId,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(quizService.getAttemptDetail(slug, attemptId, user.learnerKey()));
    }
}
