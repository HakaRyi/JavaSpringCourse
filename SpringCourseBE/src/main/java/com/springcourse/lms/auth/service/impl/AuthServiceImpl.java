package com.springcourse.lms.auth.service.impl;

import com.springcourse.lms.auth.dto.AuthResponse;
import com.springcourse.lms.auth.dto.LoginRequest;
import com.springcourse.lms.auth.dto.RegisterRequest;
import com.springcourse.lms.auth.dto.UserResponse;
import com.springcourse.lms.auth.exception.EmailAlreadyExistsException;
import com.springcourse.lms.auth.exception.UnauthorizedException;
import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.auth.model.RefreshToken;
import com.springcourse.lms.auth.model.User;
import com.springcourse.lms.auth.model.UserRole;
import com.springcourse.lms.auth.repository.RefreshTokenRepository;
import com.springcourse.lms.auth.repository.UserRepository;
import com.springcourse.lms.auth.service.AuthService;
import com.springcourse.lms.auth.service.JwtService;
import com.springcourse.lms.common.exception.ResourceNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Locale;

@Service
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthServiceImpl(
            UserRepository userRepository,
            RefreshTokenRepository refreshTokenRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService
    ) {
        this.userRepository = userRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Override
    @Transactional
    public AuthResult register(RegisterRequest request) {
        String email = normalizeEmail(request.email());
        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new EmailAlreadyExistsException("Email này đã được đăng ký. Vui lòng đăng nhập hoặc dùng email khác.");
        }

        String fullName = request.fullName().trim();
        String learningGoal = (request.learningGoal() == null || request.learningGoal().isBlank())
                ? null
                : request.learningGoal().trim();

        User user = new User(
                email,
                fullName,
                passwordEncoder.encode(request.password()),
                learningGoal,
                UserRole.LEARNER
        );
        User saved = userRepository.save(user);
        return issueTokenPair(saved);
    }

    @Override
    @Transactional
    public AuthResult login(LoginRequest request) {
        String email = normalizeEmail(request.email());
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new UnauthorizedException("Email hoặc mật khẩu không chính xác"));

        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new UnauthorizedException("Email hoặc mật khẩu không chính xác");
        }

        return issueTokenPair(user);
    }

    @Override
    @Transactional(noRollbackFor = UnauthorizedException.class)
    public AuthResult refresh(String rawRefreshToken) {
        if (rawRefreshToken == null || rawRefreshToken.isBlank()) {
            throw new UnauthorizedException("Thiếu refresh token");
        }

        String hash = jwtService.hashRefreshToken(rawRefreshToken);
        RefreshToken existing = refreshTokenRepository.findByTokenHashWithUser(hash)
                .orElseThrow(() -> new UnauthorizedException("Refresh token không hợp lệ"));

        if (existing.isRevoked()) {
            // Possible token reuse detected: revoke all active sessions for safety
            refreshTokenRepository.revokeAllActiveByUserId(existing.getUser().getId());
            throw new UnauthorizedException("Refresh token đã bị thu hồi. Vui lòng đăng nhập lại.");
        }

        Instant now = Instant.now();
        if (existing.isExpired(now)) {
            existing.revoke();
            throw new UnauthorizedException("Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.");
        }

        // Rotate: revoke old refresh token and issue a fresh pair
        existing.revoke();
        return issueTokenPair(existing.getUser());
    }

    @Override
    @Transactional
    public void logout(String rawRefreshToken) {
        if (rawRefreshToken == null || rawRefreshToken.isBlank()) {
            return;
        }
        String hash = jwtService.hashRefreshToken(rawRefreshToken);
        refreshTokenRepository.findByTokenHashWithUser(hash).ifPresent(RefreshToken::revoke);
    }

    @Override
    @Transactional(readOnly = true)
    public UserResponse getCurrentUser(AuthenticatedUser principal) {
        User user = userRepository.findById(principal.id())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        return UserResponse.from(user);
    }

    private AuthResult issueTokenPair(User user) {
        String accessToken = jwtService.generateAccessToken(user);
        String rawRefreshToken = jwtService.generateRefreshToken();
        String refreshHash = jwtService.hashRefreshToken(rawRefreshToken);
        Instant expiresAt = Instant.now().plusMillis(jwtService.getRefreshTokenExpirationMs());

        refreshTokenRepository.save(new RefreshToken(user, refreshHash, expiresAt));

        AuthResponse response = new AuthResponse(
                accessToken,
                jwtService.getAccessTokenExpiresInSeconds(),
                UserResponse.from(user)
        );
        return new AuthResult(response, rawRefreshToken);
    }

    private String normalizeEmail(String raw) {
        return raw.trim().toLowerCase(Locale.ROOT);
    }
}
