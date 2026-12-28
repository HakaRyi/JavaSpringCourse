package com.springcourse.lms.chat.service.impl;

import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.chat.client.AiModelClient;
import com.springcourse.lms.chat.dto.ChatMessageResponse;
import com.springcourse.lms.chat.dto.SendChatMessageRequest;
import com.springcourse.lms.chat.dto.SendChatMessageResponse;
import com.springcourse.lms.chat.exception.AiServiceException;
import com.springcourse.lms.chat.model.AiChatMessage;
import com.springcourse.lms.chat.model.ChatMessageRole;
import com.springcourse.lms.chat.repository.AiChatMessageRepository;
import com.springcourse.lms.chat.service.AiChatService;
import com.springcourse.lms.common.exception.ResourceNotFoundException;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.model.Lesson;
import com.springcourse.lms.lesson.model.LessonProgress;
import com.springcourse.lms.lesson.repository.LessonProgressRepository;
import com.springcourse.lms.lesson.repository.LessonRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Optional;

@Service
public class AiChatServiceImpl implements AiChatService {

    private static final String GLOBAL_CONTEXT_KEY = "global";
    private static final String LESSON_CONTEXT_PREFIX = "lesson:";
    private static final int MAX_LESSON_MARKDOWN_CHARS = 8000;
    private static final int MAX_PERSONAL_NOTES_CHARS = 5000;
    private static final String NOTE_SEPARATOR = "\n\n---\n\n";

    private final AiChatMessageRepository chatMessageRepository;
    private final LessonRepository lessonRepository;
    private final LessonProgressRepository progressRepository;
    private final AiModelClient aiModelClient;

    public AiChatServiceImpl(
            AiChatMessageRepository chatMessageRepository,
            LessonRepository lessonRepository,
            LessonProgressRepository progressRepository,
            AiModelClient aiModelClient
    ) {
        this.chatMessageRepository = chatMessageRepository;
        this.lessonRepository = lessonRepository;
        this.progressRepository = progressRepository;
        this.aiModelClient = aiModelClient;
    }

    @Override
    @Transactional(readOnly = true)
    public List<ChatMessageResponse> getHistory(AuthenticatedUser user, String lessonSlug) {
        String contextKey = resolveContextKey(lessonSlug);
        return chatMessageRepository
                .findTop50ByUserIdAndContextKeyOrderByCreatedAtAscIdAsc(user.id(), contextKey)
                .stream()
                .map(ChatMessageResponse::from)
                .toList();
    }

    @Override
    @Transactional
    public SendChatMessageResponse sendMessage(AuthenticatedUser user, SendChatMessageRequest request) {
        String normalizedSlug = normalizeLessonSlug(request.lessonSlug());
        String contextKey = normalizedSlug == null ? GLOBAL_CONTEXT_KEY : LESSON_CONTEXT_PREFIX + normalizedSlug;
        String userText = request.message().trim();

        Optional<Lesson> lessonOpt = normalizedSlug == null
                ? Optional.empty()
                : lessonRepository.findBySlugWithCourse(normalizedSlug);

        Optional<LessonProgress> progressOpt = lessonOpt
                .flatMap(lesson -> progressRepository.findByLessonIdAndLearnerKey(lesson.getId(), user.learnerKey()));

        String systemInstruction = buildSystemInstruction(
                user,
                lessonOpt.orElse(null),
                progressOpt.orElse(null),
                request.mode()
        );

        List<AiChatMessage> recentDesc = chatMessageRepository
                .findTop16ByUserIdAndContextKeyOrderByCreatedAtDescIdDesc(user.id(), contextKey);
        List<AiChatMessage> recentChronological = new ArrayList<>(recentDesc);
        Collections.reverse(recentChronological);

        List<AiModelClient.ChatTurn> turns = new ArrayList<>();
        for (AiChatMessage msg : recentChronological) {
            turns.add(new AiModelClient.ChatTurn(msg.getRole(), msg.getContent()));
        }
        turns.add(new AiModelClient.ChatTurn(ChatMessageRole.USER, userText));

        String assistantReply = aiModelClient.generateReply(systemInstruction, turns);

        AiChatMessage savedUserMsg = chatMessageRepository.save(
                new AiChatMessage(user.id(), contextKey, normalizedSlug, ChatMessageRole.USER, userText)
        );
        AiChatMessage savedAssistantMsg = chatMessageRepository.save(
                new AiChatMessage(user.id(), contextKey, normalizedSlug, ChatMessageRole.ASSISTANT, assistantReply)
        );

        return new SendChatMessageResponse(
                ChatMessageResponse.from(savedUserMsg),
                ChatMessageResponse.from(savedAssistantMsg)
        );
    }

    @Override
    @Transactional
    public void clearHistory(AuthenticatedUser user, String lessonSlug) {
        String contextKey = resolveContextKey(lessonSlug);
        chatMessageRepository.deleteByUserIdAndContextKey(user.id(), contextKey);
    }

    @Override
    @Transactional
    public LessonProgressResponse appendNoteToLesson(AuthenticatedUser user, String lessonSlug, String noteContent) {
        String trimmedSlug = normalizeLessonSlug(lessonSlug);
        if (trimmedSlug == null) {
            throw new ResourceNotFoundException("Thiếu mã bài học để lưu ghi chú.");
        }

        Lesson lesson = lessonRepository.findBySlugWithCourse(trimmedSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + trimmedSlug));

        LessonProgress progress = progressRepository
                .findByLessonIdAndLearnerKey(lesson.getId(), user.learnerKey())
                .orElseGet(() -> new LessonProgress(lesson, user.learnerKey()));

        String addition = noteContent.trim();
        String existing = progress.getPersonalNotes();
        String combined = (existing == null || existing.isBlank())
                ? addition
                : existing.trim() + NOTE_SEPARATOR + addition;

        if (combined.length() > MAX_PERSONAL_NOTES_CHARS) {
            throw new AiServiceException(
                    HttpStatus.BAD_REQUEST,
                    "Ghi chú bài học vượt quá giới hạn 5.000 ký tự. Vui lòng rút gọn ghi chú hiện tại trước khi lưu thêm."
            );
        }

        progress.update(progress.isCompleted(), combined);
        LessonProgress saved = progressRepository.save(progress);
        return LessonProgressResponse.from(saved);
    }

    private String buildSystemInstruction(
            AuthenticatedUser user,
            Lesson lesson,
            LessonProgress progress,
            String mode
    ) {
        String normalizedMode = mode == null ? "qa" : mode.trim().toLowerCase(Locale.ROOT);
        StringBuilder sb = new StringBuilder();

        sb.append("Bạn là SpringLeaf AI Tutor — trợ lý học tập thân thiện, súc tích trên nền tảng SpringLeaf Academy ")
                .append("(Java Core, Spring Boot 4, AI Engineering: Roadmap, Agents, RAG, Prompt Engineering).\n")
                .append("Học viên hiện tại: ").append(user.fullName()).append(".\n")
                .append("Quy tắc trả lời:\n")
                .append("- Luôn trả lời bằng tiếng Việt tự nhiên, dễ hiểu, có cấu trúc Markdown gọn gàng.\n")
                .append("- Ưu tiên giải thích từ bản chất vấn đề trước, sau đó mới đưa cú pháp hoặc ví dụ code ngắn gọn.\n")
                .append("- Nếu người dùng hỏi ngoài ngữ cảnh bài học, vẫn hỗ trợ tận tình nhưng liên hệ về Java/Spring/AI nếu phù hợp.\n");

        if ("note".equals(normalizedMode) || "summarize".equals(normalizedMode)) {
            sb.append("- CHẾ ĐỘ TẠO NOTE: Trả lời dưới dạng ghi chú học tập Markdown súc tích, sẵn sàng lưu trực tiếp vào sổ tay cá nhân. ")
                    .append("Tập trung vào: (1) Ý chính cốt lõi dạng gạch đầu dòng, (2) Ví dụ/cú pháp ngắn nếu cần, (3) Lỗi hay gặp hoặc mẹo nhớ nhanh. ")
                    .append("Không viết lời chào dài dòng.\n");
        } else if ("quiz".equals(normalizedMode)) {
            sb.append("- CHẾ ĐỘ ÔN TẬP: Tạo 2–3 câu hỏi kiểm chứng tư duy (active recall) bám sát bài học để học viên tự kiểm tra. ")
                    .append("Mỗi câu gồm câu hỏi rõ ràng và phần gợi ý ngắn gọn ở cuối (không lộ đáp án ngay trước câu hỏi).\n");
        } else {
            sb.append("- CHẾ ĐỘ HỎI ĐÁP: Giải đáp rõ ràng, đi thẳng vào trọng tâm, ví dụ đời thường hoặc code minh họa dễ chạy.\n");
        }

        if (lesson != null) {
            sb.append("\n--- NGỮ CẢNH BÀI HỌC ĐANG XEM ---\n");
            sb.append("Khóa học: ").append(lesson.getCourse().getTitle()).append('\n');
            sb.append("Bài học: Bài ").append(lesson.getLessonOrder()).append(" - ").append(lesson.getTitle()).append('\n');
            sb.append("Tóm tắt: ").append(lesson.getSummary()).append('\n');
            sb.append("Mục tiêu: ").append(lesson.getTeachingGoal()).append('\n');
            sb.append("Vấn đề đặt ra: ").append(lesson.getProblemStatement()).append('\n');

            if (lesson.getKeyTakeaways() != null && !lesson.getKeyTakeaways().isBlank()) {
                sb.append("Điểm cốt lõi:\n").append(lesson.getKeyTakeaways()).append('\n');
            }

            if (lesson.getContentMarkdown() != null && !lesson.getContentMarkdown().isBlank()) {
                String content = lesson.getContentMarkdown();
                if (content.length() > MAX_LESSON_MARKDOWN_CHARS) {
                    content = content.substring(0, MAX_LESSON_MARKDOWN_CHARS) + "\n...[đã rút gọn]";
                }
                sb.append("Nội dung bài học:\n").append(content).append('\n');
            }

            if (progress != null && progress.getPersonalNotes() != null && !progress.getPersonalNotes().isBlank()) {
                sb.append("Ghi chú cá nhân hiện tại của học viên:\n").append(progress.getPersonalNotes()).append('\n');
            }
        }

        return sb.toString();
    }

    private String resolveContextKey(String lessonSlug) {
        String normalized = normalizeLessonSlug(lessonSlug);
        return normalized == null ? GLOBAL_CONTEXT_KEY : LESSON_CONTEXT_PREFIX + normalized;
    }

    private String normalizeLessonSlug(String lessonSlug) {
        if (lessonSlug == null || lessonSlug.isBlank()) {
            return null;
        }
        return lessonSlug.trim();
    }
}
