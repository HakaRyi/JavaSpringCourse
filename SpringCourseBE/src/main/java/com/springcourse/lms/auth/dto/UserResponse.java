package com.springcourse.lms.auth.dto;


import com.springcourse.lms.auth.model.User;
import com.springcourse.lms.auth.model.UserRole;
import java.time.Instant;

public record UserResponse(
        Long id,
        String email,
        String fullName,
        String learningGoal,
        UserRole role,
        Instant createdAt
) {
    public static UserResponse from(User user) {
        return new UserResponse(
                user.getId(),
                user.getEmail(),
                user.getFullName(),
                user.getLearningGoal(),
                user.getRole(),
                user.getCreatedAt()
        );
    }
}
