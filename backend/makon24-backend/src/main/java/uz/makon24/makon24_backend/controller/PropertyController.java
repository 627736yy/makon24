package uz.makon24.makon24_backend.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import uz.makon24.makon24_backend.dto.*;
import uz.makon24.makon24_backend.service.PropertyService;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/properties")
public class PropertyController {

    private final PropertyService propertyService;

    public PropertyController(PropertyService propertyService) {
        this.propertyService = propertyService;
    }

    /** Ommaviy: faol e'lonlar, filtr, saralash va sahifalash bilan. */
    @GetMapping
    public PageResponse<PropertyResponse> search(
        @RequestParam(required = false) String q,
        @RequestParam(required = false) String city,
        @RequestParam(required = false) String propertyType,
        @RequestParam(required = false) String category,
        @RequestParam(required = false) BigDecimal minPrice,
        @RequestParam(required = false) BigDecimal maxPrice,
        @RequestParam(required = false) Integer minRooms,
        @RequestParam(required = false) Integer maxRooms,
        @RequestParam(required = false) Double minArea,
        @RequestParam(required = false) Double maxArea,
        @RequestParam(required = false) String sort,
        @RequestParam(required = false) Integer page,
        @RequestParam(required = false) Integer size,
        Authentication authentication
    ) {
        return propertyService.search(new PropertySearchCriteria(q, city, propertyType, category, minPrice, maxPrice,
            minRooms, maxRooms, minArea, maxArea, sort, page, size), authentication);
    }

    @GetMapping("/cities")
    public List<String> cities() {
        return propertyService.activeCities();
    }

    @GetMapping("/map")
    public List<MapPropertyResponse> map() {
        return propertyService.mapItems();
    }

    @GetMapping("/my")
    public List<PropertyResponse> my(Authentication authentication) {
        return propertyService.my(authentication);
    }

    @GetMapping("/{id}")
    public PropertyResponse get(@PathVariable Long id, Authentication authentication) {
        return propertyService.get(id, authentication);
    }

    @PostMapping
    public ResponseEntity<PropertyResponse> create(@Valid @RequestBody PropertyRequest request, Authentication authentication) {
        return ResponseEntity.status(HttpStatus.CREATED).body(propertyService.create(request, authentication));
    }

    @PutMapping("/{id}")
    public PropertyResponse update(@PathVariable Long id, @Valid @RequestBody PropertyRequest request,
                                   Authentication authentication) {
        return propertyService.update(id, request, authentication);
    }

    @PatchMapping("/{id}/status")
    public PropertyResponse updateStatus(@PathVariable Long id, @Valid @RequestBody PropertyStatusRequest request,
                                         Authentication authentication) {
        return propertyService.updateStatus(id, request, authentication);
    }

    @DeleteMapping("/{id}")
    public Map<String, Object> delete(@PathVariable Long id, Authentication authentication) {
        propertyService.delete(id, authentication);
        return Map.of("success", true, "message", "E'lon o'chirildi.");
    }
}
