package uz.makon24.makon24_backend.dto;

import java.math.BigDecimal;

/** GET /api/properties filtr parametrlari (hammasi ixtiyoriy). */
public record PropertySearchCriteria(
    String q,
    String city,
    String propertyType,
    String category,
    BigDecimal minPrice,
    BigDecimal maxPrice,
    Integer minRooms,
    Integer maxRooms,
    Double minArea,
    Double maxArea,
    String sort,
    Integer page,
    Integer size
) {}
