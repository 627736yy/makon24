package uz.makon24.makon24_backend.controller;

import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import uz.makon24.makon24_backend.dto.PropertyImageResponse;
import uz.makon24.makon24_backend.service.PropertyImageService;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/properties/{propertyId}/images")
public class PropertyImageController {

    private final PropertyImageService imageService;

    public PropertyImageController(PropertyImageService imageService) {
        this.imageService = imageService;
    }

    @GetMapping
    public List<PropertyImageResponse> list(@PathVariable Long propertyId) {
        return imageService.list(propertyId);
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public List<PropertyImageResponse> upload(@PathVariable Long propertyId,
                                              @RequestParam("files") List<MultipartFile> files,
                                              Authentication authentication) {
        return imageService.upload(propertyId, files, authentication);
    }

    @DeleteMapping("/{imageId}")
    public Map<String, Object> delete(@PathVariable Long propertyId, @PathVariable Long imageId,
                                      Authentication authentication) {
        imageService.delete(propertyId, imageId, authentication);
        return Map.of("success", true, "message", "Rasm o'chirildi.");
    }
}
