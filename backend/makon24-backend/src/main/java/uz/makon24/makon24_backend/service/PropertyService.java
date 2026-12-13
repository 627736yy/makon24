package uz.makon24.makon24_backend.service;

import jakarta.persistence.criteria.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.makon24.makon24_backend.common.ApiException;
import uz.makon24.makon24_backend.domain.Enums;
import uz.makon24.makon24_backend.domain.PropertyCategory;
import uz.makon24.makon24_backend.domain.PropertyStatus;
import uz.makon24.makon24_backend.domain.PropertyType;
import uz.makon24.makon24_backend.dto.*;
import uz.makon24.makon24_backend.entity.Property;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.FavoriteRepository;
import uz.makon24.makon24_backend.repository.InquiryRepository;
import uz.makon24.makon24_backend.repository.PropertyRepository;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Objects;

@Service
public class PropertyService {

    static final int DEFAULT_PAGE_SIZE = 20;
    static final int MAX_PAGE_SIZE = 50;
    static final int MAX_MAP_ITEMS = 500;

    private static final String TYPE_ERROR = "E'lon turi noto'g'ri. SALE yoki RENT bo'lishi kerak.";
    private static final String CATEGORY_ERROR = "Mulk turi noto'g'ri.";
    private static final String STATUS_ERROR = "E'lon holati noto'g'ri.";

    private final PropertyRepository propertyRepository;
    private final FavoriteRepository favoriteRepository;
    private final InquiryRepository inquiryRepository;
    private final PropertyImageService imageService;
    private final CurrentUserService currentUserService;
    private final PropertyMapper mapper;

    public PropertyService(PropertyRepository propertyRepository, FavoriteRepository favoriteRepository,
                           InquiryRepository inquiryRepository, PropertyImageService imageService,
                           CurrentUserService currentUserService, PropertyMapper mapper) {
        this.propertyRepository = propertyRepository;
        this.favoriteRepository = favoriteRepository;
        this.inquiryRepository = inquiryRepository;
        this.imageService = imageService;
        this.currentUserService = currentUserService;
        this.mapper = mapper;
    }

    // ---------- O'qish ----------

    @Transactional(readOnly = true)
    public PageResponse<PropertyResponse> search(PropertySearchCriteria c, Authentication authentication) {
        PropertyType type = Enums.parseOptional(PropertyType.class, c.propertyType(), TYPE_ERROR);
        PropertyCategory category = Enums.parseOptional(PropertyCategory.class, c.category(), CATEGORY_ERROR);

        if (c.minPrice() != null && c.maxPrice() != null && c.minPrice().compareTo(c.maxPrice()) > 0) {
            throw ApiException.badRequest("Minimal narx maksimal narxdan katta bo'lmasin.");
        }

        int page = c.page() == null || c.page() < 0 ? 0 : c.page();
        int size = c.size() == null || c.size() <= 0 ? DEFAULT_PAGE_SIZE : Math.min(c.size(), MAX_PAGE_SIZE);
        PageRequest pageable = PageRequest.of(page, size, sortOf(c.sort()));

        Specification<Property> spec = (root, query, cb) -> {
            List<Predicate> p = new ArrayList<>();
            p.add(cb.equal(root.get("status"), PropertyStatus.ACTIVE.name()));
            if (c.q() != null && !c.q().isBlank()) {
                String like = "%" + escapeLike(c.q().trim().toLowerCase(Locale.ROOT)) + "%";
                p.add(cb.or(
                    cb.like(cb.lower(root.get("title")), like, '\\'),
                    cb.like(cb.lower(root.get("city")), like, '\\'),
                    cb.like(cb.lower(root.get("address")), like, '\\'),
                    cb.like(cb.lower(root.get("description")), like, '\\')
                ));
            }
            if (c.city() != null && !c.city().isBlank()) {
                p.add(cb.equal(cb.lower(root.get("city")), c.city().trim().toLowerCase(Locale.ROOT)));
            }
            if (type != null) p.add(cb.equal(root.get("propertyType"), type.name()));
            if (category != null) p.add(cb.equal(root.get("category"), category.name()));
            if (c.minPrice() != null) p.add(cb.greaterThanOrEqualTo(root.get("price"), c.minPrice()));
            if (c.maxPrice() != null) p.add(cb.lessThanOrEqualTo(root.get("price"), c.maxPrice()));
            if (c.minRooms() != null) p.add(cb.greaterThanOrEqualTo(root.get("rooms"), c.minRooms()));
            if (c.maxRooms() != null) p.add(cb.lessThanOrEqualTo(root.get("rooms"), c.maxRooms()));
            if (c.minArea() != null) p.add(cb.greaterThanOrEqualTo(root.get("area"), c.minArea()));
            if (c.maxArea() != null) p.add(cb.lessThanOrEqualTo(root.get("area"), c.maxArea()));
            return cb.and(p.toArray(new Predicate[0]));
        };

        Page<Property> result = propertyRepository.findAll(spec, pageable);
        Long userId = currentUserService.optionalId(authentication);
        return PageResponse.of(result, mapper.toResponses(result.getContent(), userId));
    }

    @Transactional(readOnly = true)
    public List<String> activeCities() {
        return propertyRepository.findDistinctCitiesByStatus(PropertyStatus.ACTIVE.name());
    }

    @Transactional(readOnly = true)
    public List<MapPropertyResponse> mapItems() {
        return mapper.toMapResponses(
            propertyRepository.findWithCoordinates(PropertyStatus.ACTIVE.name(), PageRequest.of(0, MAX_MAP_ITEMS)));
    }

    /** Faol e'lon hammaga ko'rinadi; nofaol/sotilgan e'lonni faqat egasi ko'radi. */
    @Transactional(readOnly = true)
    public PropertyResponse get(Long id, Authentication authentication) {
        Property property = findOrThrow(id);
        Long userId = currentUserService.optionalId(authentication);
        boolean isOwner = Objects.equals(property.getOwnerId(), userId);
        if (!PropertyStatus.ACTIVE.name().equals(property.getStatus()) && !isOwner) {
            throw ApiException.notFound("E'lon topilmadi yoki faol emas.");
        }
        return mapper.toResponse(property, userId);
    }

    @Transactional(readOnly = true)
    public List<PropertyResponse> my(Authentication authentication) {
        User user = currentUserService.require(authentication);
        return mapper.toResponses(propertyRepository.findByOwnerIdOrderByCreatedAtDesc(user.getId()), user.getId());
    }

    // ---------- Yozish ----------

    @Transactional
    public PropertyResponse create(PropertyRequest request, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Property property = new Property();
        fill(property, request);
        property.setOwnerId(user.getId());
        property.setStatus(PropertyStatus.ACTIVE.name());
        return mapper.toResponse(propertyRepository.save(property), user.getId());
    }

    @Transactional
    public PropertyResponse update(Long id, PropertyRequest request, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Property property = requireOwned(id, user, "Bu e'lonni tahrirlash huquqingiz yo'q.");
        fill(property, request);
        return mapper.toResponse(propertyRepository.save(property), user.getId());
    }

    @Transactional
    public PropertyResponse updateStatus(Long id, PropertyStatusRequest request, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Property property = requireOwned(id, user, "Bu e'lon holatini o'zgartirish huquqingiz yo'q.");
        property.setStatus(Enums.parse(PropertyStatus.class, request.status(), STATUS_ERROR).name());
        return mapper.toResponse(propertyRepository.save(property), user.getId());
    }

    /** E'lon bilan birga uning rasmlari (fayl + yozuv), sevimlilari va murojaatlari ham o'chiriladi. */
    @Transactional
    public void delete(Long id, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Property property = requireOwned(id, user, "Bu e'lonni o'chirish huquqingiz yo'q.");
        favoriteRepository.deleteByPropertyId(property.getId());
        inquiryRepository.deleteByPropertyId(property.getId());
        imageService.deleteAllForProperty(property.getId());
        propertyRepository.delete(property);
    }

    // ---------- Yordamchi ----------

    Property findOrThrow(Long id) {
        return propertyRepository.findById(id)
            .orElseThrow(() -> ApiException.notFound("E'lon topilmadi."));
    }

    Property requireOwned(Long id, User user, String forbiddenMessage) {
        Property property = findOrThrow(id);
        if (!Objects.equals(property.getOwnerId(), user.getId())) {
            throw ApiException.forbidden(forbiddenMessage);
        }
        return property;
    }

    private void fill(Property p, PropertyRequest r) {
        p.setTitle(r.title().trim());
        p.setDescription(r.description().trim());
        p.setPrice(r.price());
        p.setPropertyType(Enums.parse(PropertyType.class, r.propertyType(), TYPE_ERROR).name());
        p.setCategory(Enums.parse(PropertyCategory.class, r.category(), CATEGORY_ERROR).name());
        p.setAddress(r.address().trim());
        p.setCity(r.city().trim());
        p.setRooms(r.rooms());
        p.setArea(r.area());
        if ((r.latitude() == null) != (r.longitude() == null)) {
            throw ApiException.badRequest("Joylashuv uchun kenglik va uzunlik birga kiritilsin.");
        }
        p.setLatitude(r.latitude());
        p.setLongitude(r.longitude());
    }

    private static Sort sortOf(String sort) {
        String value = sort == null ? "newest" : sort.trim().toLowerCase(Locale.ROOT);
        return switch (value) {
            case "price_asc" -> Sort.by(Sort.Order.asc("price"), Sort.Order.desc("id"));
            case "price_desc" -> Sort.by(Sort.Order.desc("price"), Sort.Order.desc("id"));
            case "newest", "" -> Sort.by(Sort.Order.desc("createdAt"), Sort.Order.desc("id"));
            default -> throw ApiException.badRequest("Saralash turi noto'g'ri: newest, price_asc yoki price_desc.");
        };
    }

    private static String escapeLike(String value) {
        return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }
}
