package uz.makon24.makon24_backend.dto;

import java.time.LocalDateTime;

public record InquiryResponse(
    Long id,
    Long propertyId,
    String propertyTitle,
    String propertyImageUrl,
    Long senderId,
    String senderName,
    String contactPhone,
    Long ownerId,
    String ownerName,
    String message,
    String status,
    String reply,
    LocalDateTime createdAt,
    LocalDateTime updatedAt
) {}
