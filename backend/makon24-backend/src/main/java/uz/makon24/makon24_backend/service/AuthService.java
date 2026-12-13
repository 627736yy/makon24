package uz.makon24.makon24_backend.service;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.makon24.makon24_backend.common.ApiException;
import uz.makon24.makon24_backend.dto.LoginRequest;
import uz.makon24.makon24_backend.dto.RegisterRequest;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.UserRepository;

@Service
public class AuthService {

    public record LoginResult(String token, User user) {}

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(UserRepository userRepository, PasswordEncoder passwordEncoder, JwtService jwtService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional
    public User register(RegisterRequest request) {
        String phone = PhoneNumbers.normalize(request.phone());
        if (userRepository.existsByPhone(phone)) {
            throw ApiException.conflict("Bu telefon raqami allaqachon ro'yxatdan o'tgan.");
        }
        User user = new User();
        user.setFullName(request.fullName().trim());
        user.setPhone(phone);
        user.setPassword(passwordEncoder.encode(request.password()));
        user.setRole("CLIENT");
        user.setIsActive(true);
        return userRepository.save(user);
    }

    @Transactional(readOnly = true)
    public LoginResult login(LoginRequest request) {
        String phone = PhoneNumbers.normalize(request.phone());
        User user = userRepository.findByPhone(phone).orElse(null);
        if (user == null || !passwordEncoder.matches(request.password(), user.getPassword())) {
            throw ApiException.unauthorized("Telefon raqam yoki parol noto'g'ri.");
        }
        if (!Boolean.TRUE.equals(user.getIsActive())) {
            throw ApiException.forbidden("Hisobingiz faol emas.");
        }
        return new LoginResult(jwtService.generateToken(user.getPhone(), user.getRole()), user);
    }
}
