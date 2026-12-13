package uz.makon24.makon24_backend.repository;

import uz.makon24.makon24_backend.entity.Favorite;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface FavoriteRepository extends JpaRepository<Favorite, Long> {

    List<Favorite> findByUserIdOrderByCreatedAtDesc(Long userId);

    boolean existsByUserIdAndPropertyId(Long userId, Long propertyId);

    List<Favorite> findByUserIdAndPropertyIdIn(Long userId, Collection<Long> propertyIds);

    @Modifying
    @Query("delete from Favorite f where f.userId = :userId and f.propertyId = :propertyId")
    int deleteByUserIdAndPropertyId(@Param("userId") Long userId, @Param("propertyId") Long propertyId);

    @Modifying
    @Query("delete from Favorite f where f.propertyId = :propertyId")
    int deleteByPropertyId(@Param("propertyId") Long propertyId);
}
