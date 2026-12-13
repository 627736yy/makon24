package uz.makon24.makon24_backend.dto;

import jakarta.validation.constraints.NotBlank;

public record LoginRequest(
    @NotBlank(message = "Telefon raqamni kiriting.") String phone,
    @NotBlank(message = "Parolni kiriting.") String password
) {}
