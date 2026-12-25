package com.springcourse.lms.auth.service;

import com.springcourse.lms.auth.dto.AuthResponse;
import com.springcourse.lms.auth.dto.LoginRequest;
import com.springcourse.lms.auth.dto.RegisterRequest;
import com.springcourse.lms.auth.dto.UserResponse;
import com.springcourse.lms.auth.model.AuthenticatedUser;

public interface AuthService {

    record AuthResult(AuthResponse response, String rawRefreshToken) {
    }

    AuthResult register(RegisterRequest request);

    AuthResult login(LoginRequest request);

    AuthResult refresh(String rawRefreshToken);

    void logout(String rawRefreshToken);

    UserResponse getCurrentUser(AuthenticatedUser principal);
}
