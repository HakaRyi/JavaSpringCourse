package com.springcourse.lms.quiz.exception;

public class QuizLockedException extends RuntimeException {

    public QuizLockedException(String message) {
        super(message);
    }
}
