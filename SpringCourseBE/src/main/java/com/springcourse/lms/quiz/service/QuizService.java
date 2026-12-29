package com.springcourse.lms.quiz.service;

import com.springcourse.lms.quiz.dto.QuizAttemptDetailResponse;
import com.springcourse.lms.quiz.dto.QuizDetailResponse;
import com.springcourse.lms.quiz.dto.QuizSummaryResponse;
import com.springcourse.lms.quiz.dto.SubmitQuizAttemptRequest;
import com.springcourse.lms.quiz.model.QuizType;

import java.util.List;

public interface QuizService {

    List<QuizSummaryResponse> getQuizzes(QuizType type, String courseSlug, String learnerKey);

    List<QuizSummaryResponse> getCourseQuizzes(String courseSlug, String learnerKey);

    QuizDetailResponse getQuizDetail(String slug, String learnerKey);

    QuizAttemptDetailResponse submitAttempt(String slug, String learnerKey, SubmitQuizAttemptRequest request);

    QuizAttemptDetailResponse getAttemptDetail(String slug, Long attemptId, String learnerKey);
}
