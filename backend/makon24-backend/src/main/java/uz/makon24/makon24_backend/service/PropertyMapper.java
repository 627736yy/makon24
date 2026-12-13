package uz.makon24.makon24_backend.service;

import org.springframework.stereotype.Component;
import uz.makon24.makon24_backend.dto.MapPropertyResponse;
import uz.makon24.makon24_backend.dto.PropertyImageResponse;
import uz.makon24.makon24_backend.dto.PropertyResponse;
import uz.makon24.makon24_backend.entity.Favorite;
import uz.makon24.makon24_backend.entity.Property;
import uz.makon24.makon24_backend.entity.PropertyImage;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.FavoriteRepository;
import uz.makon24.makon24_backend.repository.PropertyImageRepository;
import uz.makon24.makon24_backend.repository.UserRepository;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/** Entity -> DTO. Rasmlar, egalar va sevimlilar bitta so'rov bilan to'planadi (N+1 yo'q). */
@Component
public class PropertyMapper {

    private final PropertyImageRepository imageRepository;
    private final UserRepository userRepository;
    private final FavoriteRepository favoriteRepository;
    private final MediaUrlService mediaUrlService;

    public PropertyMapper(PropertyImageRepository imageRepository, UserRepository userRepository,
                          FavoriteRepository favoriteRepository, MediaUrlService mediaUrlService) {
        this.imageRepository = imageRepository;
        this.userRepository = userRepository;
        this.favoriteRepository = favoriteRepository;
        this.mediaUrlService = mediaUrlService;
    }

    public PropertyResponse toResponse(Property property, Long currentUserId) {
        return toResponses(List.of(property), currentUserId).get(0);
    }

    public List<PropertyResponse> toResponses(List<Property> properties, Long currentUserId) {
        if (properties.isEmpty()) {
            return List.of();
        }
        List<Long> ids = properties.stream().map(Property::getId).toList();

        Map<Long, List<PropertyImage>> imagesByProperty = imageRepository.findByPropertyIdInOrderByIdAsc(ids)
            .stream().collect(Collectors.groupingBy(PropertyImage::getPropertyId, LinkedHashMap::new, Collectors.toList()));

        Set<Long> ownerIds = properties.stream().map(Property::getOwnerId).collect(Collectors.toSet());
        Map<Long, User> owners = userRepository.findAllById(ownerIds).stream()
            .collect(Collectors.toMap(User::getId, Function.identity()));

        Set<Long> favoriteIds = currentUserId == null ? Set.of()
            : favoriteRepository.findByUserIdAndPropertyIdIn(currentUserId, ids).stream()
                .map(Favorite::getPropertyId).collect(Collectors.toSet());

        List<PropertyResponse> result = new ArrayList<>(properties.size());
        for (Property p : properties) {
            List<PropertyImageResponse> images = imagesByProperty.getOrDefault(p.getId(), List.of()).stream()
                .map(this::toImageResponse)
                .toList();
            User owner = owners.get(p.getOwnerId());
            result.add(new PropertyResponse(
                p.getId(), p.getTitle(), p.getDescription(), p.getPrice(), p.getPropertyType(), p.getCategory(),
                p.getAddress(), p.getCity(), p.getRooms(), p.getArea(), p.getLatitude(), p.getLongitude(),
                p.getStatus(), p.getOwnerId(), owner == null ? null : owner.getFullName(),
                p.getCreatedAt(), p.getUpdatedAt(),
                images.isEmpty() ? null : images.get(0).url(),
                images,
                favoriteIds.contains(p.getId())
            ));
        }
        return result;
    }

    public List<MapPropertyResponse> toMapResponses(List<Property> properties) {
        if (properties.isEmpty()) {
            return List.of();
        }
        Map<Long, String> firstImage = new HashMap<>();
        imageRepository.findByPropertyIdInOrderByIdAsc(properties.stream().map(Property::getId).toList())
            .forEach(img -> firstImage.putIfAbsent(img.getPropertyId(), mediaUrlService.toPublicUrl(img.getImageUrl())));
        return properties.stream().map(p -> new MapPropertyResponse(
            p.getId(), p.getTitle(), p.getPrice(), p.getPropertyType(), p.getCategory(), p.getCity(),
            p.getAddress(), p.getLatitude(), p.getLongitude(), firstImage.get(p.getId())
        )).toList();
    }

    public PropertyImageResponse toImageResponse(PropertyImage image) {
        return new PropertyImageResponse(image.getId(), mediaUrlService.toPublicUrl(image.getImageUrl()));
    }

    public String firstImageUrl(Long propertyId) {
        return imageRepository.findByPropertyIdOrderByIdAsc(propertyId).stream()
            .findFirst()
            .map(img -> mediaUrlService.toPublicUrl(img.getImageUrl()))
            .orElse(null);
    }
}
