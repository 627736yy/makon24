package uz.makon24.makon24_backend.repository;

import uz.makon24.makon24_backend.entity.Inquiry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface InquiryRepository extends JpaRepository<Inquiry, Long> {

    List<Inquiry> findBySenderIdOrderByCreatedAtDesc(Long senderId);

    List<Inquiry> findByOwnerIdOrderByCreatedAtDesc(Long ownerId);

    long countByOwnerIdAndStatus(Long ownerId, String status);

    @Modifying
    @Query("delete from Inquiry i where i.propertyId = :propertyId")
    int deleteByPropertyId(@Param("propertyId") Long propertyId);
}
