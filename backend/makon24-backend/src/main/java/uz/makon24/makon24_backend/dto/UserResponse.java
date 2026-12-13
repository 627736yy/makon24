package uz.makon24.makon24_backend.dto;

import uz.makon24.makon24_backend.entity.User;

import java.time.LocalDateTime;

public record UserResponse(Long id, String fullName, String phone, String role, LocalDateTime createdAt) {

    public static UserResponse from(User user) {
        return new UserResponse(user.getId(), user.getFullName(), user.getPhone(), user.getRole(), user.getCreatedAt());
    }
}
