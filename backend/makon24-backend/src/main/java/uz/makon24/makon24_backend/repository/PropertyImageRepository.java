package uz.makon24.makon24_backend.repository;

import uz.makon24.makon24_backend.entity.PropertyImage;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Collection;
import java.util.List;

public interface PropertyImageRepository extends JpaRepository<PropertyImage, Long> {

    List<PropertyImage> findByPropertyIdOrderByIdAsc(Long propertyId);

    List<PropertyImage> findByPropertyIdInOrderByIdAsc(Collection<Long> propertyIds);

    long countByPropertyId(Long propertyId);
}
