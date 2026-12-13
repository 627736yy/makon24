package uz.makon24.makon24_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RegisterRequest(
    @NotBlank(message = "Ismingizni kiriting.")
    @Size(min = 2, max = 100, message = "Ism 2 tadan 100 tagacha belgidan iborat bo'lsin.")
    String fullName,

    @NotBlank(message = "Telefon raqamni kiriting.")
    @Size(max = 25, message = "Telefon raqam noto'g'ri.")
    String phone,

    @NotBlank(message = "Parolni kiriting.")
    @Size(min = 8, max = 72, message = "Parol 8 tadan 72 tagacha belgidan iborat bo'lsin.")
    String password
) {}
