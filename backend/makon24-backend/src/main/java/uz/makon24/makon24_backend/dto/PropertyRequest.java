package uz.makon24.makon24_backend.dto;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record PropertyRequest(
    @NotBlank(message = "Sarlavhani kiriting.")
    @Size(max = 150, message = "Sarlavha 150 belgidan oshmasin.")
    String title,

    @NotBlank(message = "Tavsifni kiriting.")
    @Size(max = 3000, message = "Tavsif 3000 belgidan oshmasin.")
    String description,

    @NotNull(message = "Narxni kiriting.")
    @Positive(message = "Narx musbat bo'lishi kerak.")
    @Digits(integer = 13, fraction = 2, message = "Narx juda katta yoki noto'g'ri.")
    BigDecimal price,

    @NotBlank(message = "E'lon turini tanlang (sotuv yoki ijara).")
    String propertyType,

    @NotBlank(message = "Mulk turini tanlang.")
    String category,

    @NotBlank(message = "Manzilni kiriting.")
    @Size(max = 200, message = "Manzil 200 belgidan oshmasin.")
    String address,

    @NotBlank(message = "Shahar yoki tumanni kiriting.")
    @Size(max = 100, message = "Shahar nomi 100 belgidan oshmasin.")
    String city,

    @Min(value = 0, message = "Xonalar soni manfiy bo'lmasin.")
    @Max(value = 100, message = "Xonalar soni juda katta.")
    Integer rooms,

    @Positive(message = "Maydon musbat bo'lishi kerak.")
    @Max(value = 1_000_000, message = "Maydon juda katta.")
    Double area,

    @DecimalMin(value = "-90.0", message = "Kenglik -90 va 90 oralig'ida bo'lsin.")
    @DecimalMax(value = "90.0", message = "Kenglik -90 va 90 oralig'ida bo'lsin.")
    Double latitude,

    @DecimalMin(value = "-180.0", message = "Uzunlik -180 va 180 oralig'ida bo'lsin.")
    @DecimalMax(value = "180.0", message = "Uzunlik -180 va 180 oralig'ida bo'lsin.")
    Double longitude
) {}
