package com.springcourse.lms.auth.model;

public record AuthenticatedUser(
        Long id,
        String email,
        String fullName,
        UserRole role
) {
    public String learnerKey() {
        return "user:" + id;
    }
}
