package uz.makon24.makon24_backend.service;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.makon24.makon24_backend.common.ApiException;
import uz.makon24.makon24_backend.dto.PropertyResponse;
import uz.makon24.makon24_backend.entity.Favorite;
import uz.makon24.makon24_backend.entity.Property;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.FavoriteRepository;
import uz.makon24.makon24_backend.repository.PropertyRepository;

import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.function.Function;
import java.util.stream.Collectors;

/** Sevimlilar foydalanuvchi akkauntiga bog'langan holda serverda saqlanadi. */
@Service
public class FavoriteService {

    private final FavoriteRepository favoriteRepository;
    private final PropertyRepository propertyRepository;
    private final CurrentUserService currentUserService;
    private final PropertyMapper mapper;

    public FavoriteService(FavoriteRepository favoriteRepository, PropertyRepository propertyRepository,
                           CurrentUserService currentUserService, PropertyMapper mapper) {
        this.favoriteRepository = favoriteRepository;
        this.propertyRepository = propertyRepository;
        this.currentUserService = currentUserService;
        this.mapper = mapper;
    }

    /** Sevimlilar (eng oxirgi qo'shilgani birinchi). Nofaol e'lon ham ko'rinadi — holati bilan. */
    @Transactional(readOnly = true)
    public List<PropertyResponse> list(Authentication authentication) {
        User user = currentUserService.require(authentication);
        List<Long> ids = favoriteRepository.findByUserIdOrderByCreatedAtDesc(user.getId()).stream()
            .map(Favorite::getPropertyId).toList();
        Map<Long, Property> byId = propertyRepository.findAllById(ids).stream()
            .collect(Collectors.toMap(Property::getId, Function.identity()));
        List<Property> ordered = ids.stream().map(byId::get).filter(Objects::nonNull).toList();
        return mapper.toResponses(ordered, user.getId());
    }

    @Transactional(readOnly = true)
    public List<Long> ids(Authentication authentication) {
        User user = currentUserService.require(authentication);
        return favoriteRepository.findByUserIdOrderByCreatedAtDesc(user.getId()).stream()
            .map(Favorite::getPropertyId).toList();
    }

    /** Idempotent: allaqachon sevimli bo'lsa xato bermaydi. */
    @Transactional
    public void add(Long propertyId, Authentication authentication) {
        User user = currentUserService.require(authentication);
        if (!propertyRepository.existsById(propertyId)) {
            throw ApiException.notFound("E'lon topilmadi.");
        }
        if (favoriteRepository.existsByUserIdAndPropertyId(user.getId(), propertyId)) {
            return;
        }
        try {
            favoriteRepository.saveAndFlush(new Favorite(user.getId(), propertyId));
        } catch (DataIntegrityViolationException ignored) {
            // Parallel so'rov allaqachon qo'shgan — natija bir xil.
        }
    }

    /** Idempotent: sevimli bo'lmasa ham xato bermaydi. */
    @Transactional
    public void remove(Long propertyId, Authentication authentication) {
        User user = currentUserService.require(authentication);
        favoriteRepository.deleteByUserIdAndPropertyId(user.getId(), propertyId);
    }
}
