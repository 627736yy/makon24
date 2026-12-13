package uz.makon24.makon24_backend.dto;

import java.math.BigDecimal;

/** Xarita uchun yengil e'lon ma'lumoti. */
public record MapPropertyResponse(
    Long id,
    String title,
    BigDecimal price,
    String propertyType,
    String category,
    String city,
    String address,
    Double latitude,
    Double longitude,
    String imageUrl
) {}
