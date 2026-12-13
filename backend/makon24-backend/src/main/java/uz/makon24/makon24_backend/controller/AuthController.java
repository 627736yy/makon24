package uz.makon24.makon24_backend.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import uz.makon24.makon24_backend.dto.LoginRequest;
import uz.makon24.makon24_backend.dto.RegisterRequest;
import uz.makon24.makon24_backend.dto.UserResponse;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.service.AuthService;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@Valid @RequestBody RegisterRequest request) {
        User saved = authService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
            "success", true,
            "message", "Ro'yxatdan o'tish muvaffaqiyatli!",
            "user", UserResponse.from(saved)
        ));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequest request) {
        AuthService.LoginResult result = authService.login(request);
        return ResponseEntity.ok(Map.of(
            "success", true,
            "message", "Tizimga muvaffaqiyatli kirdingiz!",
            "token", result.token(),
            "user", UserResponse.from(result.user())
        ));
    }
}
