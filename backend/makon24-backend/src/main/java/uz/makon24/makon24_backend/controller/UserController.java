package uz.makon24.makon24_backend.controller;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import uz.makon24.makon24_backend.dto.UpdateProfileRequest;
import uz.makon24.makon24_backend.dto.UserResponse;
import uz.makon24.makon24_backend.service.UserService;

import java.util.Map;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/me")
    public ResponseEntity<?> getMe(Authentication authentication) {
        return ResponseEntity.ok(Map.of("success", true, "user", UserResponse.from(userService.me(authentication))));
    }

    @PutMapping("/me")
    public ResponseEntity<?> updateMe(@Valid @RequestBody UpdateProfileRequest request, Authentication authentication) {
        return ResponseEntity.ok(Map.of(
            "success", true,
            "message", "Profil yangilandi.",
            "user", UserResponse.from(userService.updateProfile(authentication, request))
        ));
    }
}
