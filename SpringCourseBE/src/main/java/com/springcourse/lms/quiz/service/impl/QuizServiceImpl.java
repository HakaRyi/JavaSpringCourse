package com.springcourse.lms.quiz.service.impl;

import com.springcourse.lms.common.exception.ResourceNotFoundException;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.repository.CourseRepository;
import com.springcourse.lms.quiz.dto.QuizAttemptAnswerReviewResponse;
import com.springcourse.lms.quiz.dto.QuizAttemptDetailResponse;
import com.springcourse.lms.quiz.dto.QuizAttemptSummaryResponse;
import com.springcourse.lms.quiz.dto.QuizDetailResponse;
import com.springcourse.lms.quiz.dto.QuizOptionResponse;
import com.springcourse.lms.quiz.dto.QuizQuestionResponse;
import com.springcourse.lms.quiz.dto.QuizSummaryResponse;
import com.springcourse.lms.quiz.dto.SubmitQuizAttemptRequest;
import com.springcourse.lms.quiz.model.Quiz;
import com.springcourse.lms.quiz.model.QuizAttempt;
import com.springcourse.lms.quiz.model.QuizAttemptAnswer;
import com.springcourse.lms.quiz.model.QuizOption;
import com.springcourse.lms.quiz.model.QuizQuestion;
import com.springcourse.lms.quiz.model.QuizType;
import com.springcourse.lms.quiz.repository.QuizAttemptRepository;
import com.springcourse.lms.quiz.repository.QuizQuestionRepository;
import com.springcourse.lms.quiz.repository.QuizRepository;
import com.springcourse.lms.quiz.service.QuizService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@Transactional(readOnly = true)
public class QuizServiceImpl implements QuizService {

    private record AttemptStats(int count, Integer bestScore, boolean passed, Instant lastAttemptAt) {
        static AttemptStats empty() {
            return new AttemptStats(0, null, false, null);
        }
    }

    private final QuizRepository quizRepository;
    private final QuizQuestionRepository questionRepository;
    private final QuizAttemptRepository attemptRepository;
    private final CourseRepository courseRepository;

    public QuizServiceImpl(
            QuizRepository quizRepository,
            QuizQuestionRepository questionRepository,
            QuizAttemptRepository attemptRepository,
            CourseRepository courseRepository
    ) {
        this.quizRepository = quizRepository;
        this.questionRepository = questionRepository;
        this.attemptRepository = attemptRepository;
        this.courseRepository = courseRepository;
    }

    @Override
    public List<QuizSummaryResponse> getQuizzes(QuizType type, String courseSlug, String learnerKey) {
        String normalizedSlug = (courseSlug == null || courseSlug.isBlank()) ? null : courseSlug.trim();
        List<Quiz> quizzes = quizRepository.findAllPublishedFiltered(type, normalizedSlug);
        return toSummaryResponses(quizzes, learnerKey);
    }

    @Override
    public List<QuizSummaryResponse> getCourseQuizzes(String courseSlug, String learnerKey) {
        courseRepository.findBySlugAndPublishedTrue(courseSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học: " + courseSlug));
        List<Quiz> quizzes = quizRepository.findPublishedByCourseSlugOrdered(courseSlug);
        return toSummaryResponses(quizzes, learnerKey);
    }

    @Override
    public QuizDetailResponse getQuizDetail(String slug, String learnerKey) {
        Quiz quiz = quizRepository.findBySlugAndPublishedTrueWithCourse(slug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài kiểm tra: " + slug));

        List<QuizQuestion> questions = questionRepository.findAllByQuizIdWithOptionsOrdered(quiz.getId());
        boolean exposeAnswers = quiz.getQuizType() == QuizType.MINI_QUIZ;

        List<QuizQuestionResponse> questionResponses = questions.stream()
                .map(q -> toQuestionResponse(q, exposeAnswers))
                .toList();

        List<QuizAttempt> attempts = (learnerKey == null || learnerKey.isBlank())
                ? List.of()
                : attemptRepository.findByQuizIdAndLearnerKeyOrderBySubmittedAtDescIdDesc(quiz.getId(), learnerKey.trim());

        AttemptStats stats = computeStats(attempts);
        List<QuizAttemptSummaryResponse> recentAttempts = attempts.stream()
                .limit(10)
                .map(this::toAttemptSummary)
                .toList();

        Course course = quiz.getCourse();
        return new QuizDetailResponse(
                quiz.getId(),
                quiz.getSlug(),
                quiz.getQuizType(),
                quiz.getTitle(),
                quiz.getDescription(),
                course.getId(),
                course.getSlug(),
                course.getTitle(),
                course.getModuleOrder(),
                course.getLevel(),
                quiz.getAfterLessonOrder(),
                quiz.getTimeLimitMinutes(),
                quiz.getPassScorePercent(),
                questionResponses.size(),
                stats.count(),
                stats.bestScore(),
                stats.passed(),
                questionResponses,
                recentAttempts
        );
    }

    @Override
    @Transactional
    public QuizAttemptDetailResponse submitAttempt(
            String slug,
            String learnerKey,
            SubmitQuizAttemptRequest request
    ) {
        Quiz quiz = quizRepository.findBySlugAndPublishedTrueWithCourse(slug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài kiểm tra: " + slug));

        List<QuizQuestion> questions = questionRepository.findAllByQuizIdWithOptionsOrdered(quiz.getId());
        if (questions.isEmpty()) {
            throw new IllegalStateException("Bài kiểm tra chưa có câu hỏi nào.");
        }

        Map<Long, String> submittedByQuestionId = new HashMap<>();
        if (request.answers() != null) {
            for (SubmitQuizAttemptRequest.QuizAnswerSubmission submission : request.answers()) {
                if (submission.questionId() != null) {
                    String normalizedKey = normalizeOptionKey(submission.selectedOptionKey());
                    submittedByQuestionId.put(submission.questionId(), normalizedKey);
                }
            }
        }

        int correctCount = 0;
        List<QuizAttemptAnswer> pendingAnswers = new ArrayList<>();
        Map<Long, String> selectedMap = new HashMap<>();
        Map<Long, Boolean> correctMap = new HashMap<>();

        for (QuizQuestion question : questions) {
            String correctKey = findCorrectOptionKey(question);
            String selectedKey = submittedByQuestionId.get(question.getId());
            boolean isCorrect = selectedKey != null && selectedKey.equals(correctKey);
            if (isCorrect) {
                correctCount++;
            }
            selectedMap.put(question.getId(), selectedKey);
            correctMap.put(question.getId(), isCorrect);
        }

        int totalQuestions = questions.size();
        int scorePercent = (int) Math.round((correctCount * 100.0) / totalQuestions);
        boolean passed = scorePercent >= quiz.getPassScorePercent();
        int durationSeconds = request.durationSeconds() == null ? 0 : Math.max(0, request.durationSeconds());

        QuizAttempt attempt = new QuizAttempt(
                quiz,
                learnerKey.trim(),
                totalQuestions,
                correctCount,
                scorePercent,
                passed,
                durationSeconds
        );

        for (QuizQuestion question : questions) {
            QuizAttemptAnswer answer = new QuizAttemptAnswer(
                    attempt,
                    question,
                    selectedMap.get(question.getId()),
                    Boolean.TRUE.equals(correctMap.get(question.getId()))
            );
            pendingAnswers.add(answer);
            attempt.addAnswer(answer);
        }

        QuizAttempt saved = attemptRepository.save(attempt);
        return buildAttemptDetail(saved, questions, selectedMap, correctMap);
    }

    @Override
    public QuizAttemptDetailResponse getAttemptDetail(String slug, Long attemptId, String learnerKey) {
        QuizAttempt attempt = attemptRepository
                .findDetailByIdAndQuizSlugAndLearnerKey(attemptId, slug, learnerKey.trim())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy lịch sử làm bài: " + attemptId));

        List<QuizQuestion> questions = questionRepository.findAllByQuizIdWithOptionsOrdered(attempt.getQuiz().getId());
        Map<Long, String> selectedMap = new HashMap<>();
        Map<Long, Boolean> correctMap = new HashMap<>();
        for (QuizAttemptAnswer ans : attempt.getAnswers()) {
            selectedMap.put(ans.getQuestion().getId(), ans.getSelectedOptionKey());
            correctMap.put(ans.getQuestion().getId(), ans.isCorrect());
        }

        return buildAttemptDetail(attempt, questions, selectedMap, correctMap);
    }

    private List<QuizSummaryResponse> toSummaryResponses(List<Quiz> quizzes, String learnerKey) {
        if (quizzes.isEmpty()) {
            return List.of();
        }
        List<Long> quizIds = quizzes.stream().map(Quiz::getId).toList();

        Map<Long, Integer> questionCounts = new HashMap<>();
        for (QuizQuestionRepository.QuizQuestionCount row : questionRepository.countByQuizIds(quizIds)) {
            questionCounts.put(row.getQuizId(), row.getQuestionCount().intValue());
        }

        Map<Long, List<QuizAttempt>> attemptsByQuiz = new HashMap<>();
        if (learnerKey != null && !learnerKey.isBlank()) {
            for (QuizAttempt attempt : attemptRepository.findByLearnerKeyAndQuizIds(learnerKey.trim(), quizIds)) {
                attemptsByQuiz.computeIfAbsent(attempt.getQuiz().getId(), k -> new ArrayList<>()).add(attempt);
            }
        }

        return quizzes.stream().map(quiz -> {
            Course course = quiz.getCourse();
            AttemptStats stats = computeStats(attemptsByQuiz.getOrDefault(quiz.getId(), List.of()));
            return new QuizSummaryResponse(
                    quiz.getId(),
                    quiz.getSlug(),
                    quiz.getQuizType(),
                    quiz.getTitle(),
                    quiz.getDescription(),
                    course.getId(),
                    course.getSlug(),
                    course.getTitle(),
                    course.getModuleOrder(),
                    course.getLevel(),
                    quiz.getAfterLessonOrder(),
                    quiz.getTimeLimitMinutes(),
                    quiz.getPassScorePercent(),
                    questionCounts.getOrDefault(quiz.getId(), 0),
                    stats.count(),
                    stats.bestScore(),
                    stats.passed(),
                    stats.lastAttemptAt()
            );
        }).toList();
    }

    private AttemptStats computeStats(List<QuizAttempt> attempts) {
        if (attempts.isEmpty()) {
            return AttemptStats.empty();
        }
        int best = attempts.stream().mapToInt(QuizAttempt::getScorePercent).max().orElse(0);
        boolean passed = attempts.stream().anyMatch(QuizAttempt::isPassed);
        Instant latest = attempts.stream()
                .map(QuizAttempt::getSubmittedAt)
                .max(Comparator.naturalOrder())
                .orElse(null);
        return new AttemptStats(attempts.size(), best, passed, latest);
    }

    private QuizQuestionResponse toQuestionResponse(QuizQuestion question, boolean exposeAnswer) {
        List<QuizOptionResponse> options = question.getOptions().stream()
                .sorted(Comparator.comparing(QuizOption::getOptionKey))
                .map(opt -> new QuizOptionResponse(opt.getOptionKey(), opt.getContentMarkdown()))
                .toList();
        return new QuizQuestionResponse(
                question.getId(),
                question.getQuestionOrder(),
                question.getPromptMarkdown(),
                options,
                exposeAnswer ? findCorrectOptionKey(question) : null,
                exposeAnswer ? question.getExplanationMarkdown() : null
        );
    }

    private QuizAttemptSummaryResponse toAttemptSummary(QuizAttempt attempt) {
        return new QuizAttemptSummaryResponse(
                attempt.getId(),
                attempt.getTotalQuestions(),
                attempt.getCorrectCount(),
                attempt.getScorePercent(),
                attempt.isPassed(),
                attempt.getDurationSeconds(),
                attempt.getSubmittedAt()
        );
    }

    private QuizAttemptDetailResponse buildAttemptDetail(
            QuizAttempt attempt,
            List<QuizQuestion> questions,
            Map<Long, String> selectedMap,
            Map<Long, Boolean> correctMap
    ) {
        Quiz quiz = attempt.getQuiz();
        Course course = quiz.getCourse();
        List<QuizAttemptAnswerReviewResponse> reviews = questions.stream().map(q -> {
            List<QuizOptionResponse> options = q.getOptions().stream()
                    .sorted(Comparator.comparing(QuizOption::getOptionKey))
                    .map(opt -> new QuizOptionResponse(opt.getOptionKey(), opt.getContentMarkdown()))
                    .toList();
            return new QuizAttemptAnswerReviewResponse(
                    q.getId(),
                    q.getQuestionOrder(),
                    q.getPromptMarkdown(),
                    options,
                    selectedMap.get(q.getId()),
                    findCorrectOptionKey(q),
                    Boolean.TRUE.equals(correctMap.get(q.getId())),
                    q.getExplanationMarkdown()
            );
        }).toList();

        return new QuizAttemptDetailResponse(
                attempt.getId(),
                quiz.getSlug(),
                quiz.getTitle(),
                quiz.getQuizType(),
                course.getSlug(),
                course.getTitle(),
                course.getModuleOrder(),
                quiz.getAfterLessonOrder(),
                quiz.getPassScorePercent(),
                attempt.getTotalQuestions(),
                attempt.getCorrectCount(),
                attempt.getScorePercent(),
                attempt.isPassed(),
                attempt.getDurationSeconds(),
                attempt.getSubmittedAt(),
                reviews
        );
    }

    private String findCorrectOptionKey(QuizQuestion question) {
        return question.getOptions().stream()
                .filter(QuizOption::isCorrect)
                .map(QuizOption::getOptionKey)
                .findFirst()
                .orElse(null);
    }

    private String normalizeOptionKey(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String trimmed = raw.trim().toUpperCase();
        return switch (trimmed) {
            case "A", "B", "C", "D" -> trimmed;
            default -> null;
        };
    }
}
