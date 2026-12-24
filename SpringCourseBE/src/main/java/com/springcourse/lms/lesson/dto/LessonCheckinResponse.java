package com.springcourse.lms.lesson.dto;


import com.springcourse.lms.lesson.model.CheckinQuestionType;
import com.springcourse.lms.lesson.model.LessonCheckin;
public record LessonCheckinResponse(
        Long id,
        Integer questionOrder,
        CheckinQuestionType questionType,
        String question,
        String hint,
        String answer
) {
    public static LessonCheckinResponse from(LessonCheckin checkin) {
        return new LessonCheckinResponse(
                checkin.getId(),
                checkin.getQuestionOrder(),
                checkin.getQuestionType(),
                checkin.getQuestion(),
                checkin.getHint(),
                checkin.getAnswer()
        );
    }
}
