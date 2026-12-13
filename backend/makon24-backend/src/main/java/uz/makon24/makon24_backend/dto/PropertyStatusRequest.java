package uz.makon24.makon24_backend.dto;

import jakarta.validation.constraints.NotBlank;

public record PropertyStatusRequest(@NotBlank(message = "Holatni tanlang.") String status) {}
