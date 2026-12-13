package uz.makon24.makon24_backend.repository;

import uz.makon24.makon24_backend.entity.Property;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface PropertyRepository extends JpaRepository<Property, Long>, JpaSpecificationExecutor<Property> {

    List<Property> findByStatusOrderByCreatedAtDesc(String status);

    List<Property> findByOwnerIdOrderByCreatedAtDesc(Long ownerId);

    @Query("select distinct p.city from Property p where p.status = :status order by p.city")
    List<String> findDistinctCitiesByStatus(@Param("status") String status);

    @Query("""
        select p from Property p
        where p.status = :status and p.latitude is not null and p.longitude is not null
          and p.latitude between -90 and 90 and p.longitude between -180 and 180
        order by p.createdAt desc
        """)
    List<Property> findWithCoordinates(@Param("status") String status, org.springframework.data.domain.Pageable pageable);
}
