package uz.makon24.makon24_backend.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/** Foydalanuvchining sevimli e'loni (user_id + property_id yagona). */
@Entity
@Table(
    name = "favorites",
    uniqueConstraints = @UniqueConstraint(name = "uk_favorites_user_property", columnNames = {"user_id", "property_id"})
)
public class Favorite {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "property_id", nullable = false)
    private Long propertyId;

    private LocalDateTime createdAt;

    protected Favorite() {}

    public Favorite(Long userId, Long propertyId) {
        this.userId = userId;
        this.propertyId = propertyId;
    }

    @PrePersist
    public void prePersist() {
        createdAt = LocalDateTime.now();
    }

    public Long getId() { return id; }
    public Long getUserId() { return userId; }
    public Long getPropertyId() { return propertyId; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
