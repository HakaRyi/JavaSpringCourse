package com.springcourse.lms.auth.service;

import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.auth.model.User;

public interface JwtService {

    String generateAccessToken(User user);

    AuthenticatedUser parseAccessToken(String token);

    String generateRefreshToken();

    String hashRefreshToken(String rawToken);

    long getAccessTokenExpiresInSeconds();

    long getRefreshTokenExpirationMs();
}
