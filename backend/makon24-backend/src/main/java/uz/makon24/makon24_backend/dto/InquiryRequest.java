package uz.makon24.makon24_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record InquiryRequest(
    @NotNull(message = "E'lon tanlanmagan.")
    Long propertyId,

    @NotBlank(message = "Xabar matnini kiriting.")
    @Size(min = 5, max = 1000, message = "Xabar 5 tadan 1000 tagacha belgidan iborat bo'lsin.")
    String message,

    @Size(max = 25, message = "Telefon raqam noto'g'ri.")
    String contactPhone
) {}
