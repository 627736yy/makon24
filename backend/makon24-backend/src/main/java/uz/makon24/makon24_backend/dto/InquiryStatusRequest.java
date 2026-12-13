package uz.makon24.makon24_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record InquiryStatusRequest(
    @NotBlank(message = "Holatni tanlang.")
    String status,

    @Size(max = 1000, message = "Javob 1000 belgidan oshmasin.")
    String reply
) {}
