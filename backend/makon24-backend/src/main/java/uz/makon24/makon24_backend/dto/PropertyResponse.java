package uz.makon24.makon24_backend.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * E'lon javobi. imageUrl — asosiy (birinchi yuklangan) rasm, images — to'liq galereya.
 * Egasi haqida faqat ommaviy ma'lumot (ism) qaytariladi; telefon raqami murojaat orqali ochiladi.
 */
public record PropertyResponse(
    Long id,
    String title,
    String description,
    BigDecimal price,
    String propertyType,
    String category,
    String address,
    String city,
    Integer rooms,
    Double area,
    Double latitude,
    Double longitude,
    String status,
    Long ownerId,
    String ownerName,
    LocalDateTime createdAt,
    LocalDateTime updatedAt,
    String imageUrl,
    List<PropertyImageResponse> images,
    boolean favorite
) {}
