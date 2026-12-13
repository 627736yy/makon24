package uz.makon24.makon24_backend.controller;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import uz.makon24.makon24_backend.dto.PropertyResponse;
import uz.makon24.makon24_backend.service.FavoriteService;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/favorites")
public class FavoriteController {

    private final FavoriteService favoriteService;

    public FavoriteController(FavoriteService favoriteService) {
        this.favoriteService = favoriteService;
    }

    @GetMapping
    public List<PropertyResponse> list(Authentication authentication) {
        return favoriteService.list(authentication);
    }

    @GetMapping("/ids")
    public List<Long> ids(Authentication authentication) {
        return favoriteService.ids(authentication);
    }

    @PutMapping("/{propertyId}")
    public Map<String, Object> add(@PathVariable Long propertyId, Authentication authentication) {
        favoriteService.add(propertyId, authentication);
        return Map.of("success", true, "favorite", true, "message", "Sevimlilarga qo'shildi.");
    }

    @DeleteMapping("/{propertyId}")
    public Map<String, Object> remove(@PathVariable Long propertyId, Authentication authentication) {
        favoriteService.remove(propertyId, authentication);
        return Map.of("success", true, "favorite", false, "message", "Sevimlilardan olib tashlandi.");
    }
}
