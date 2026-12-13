package uz.makon24.makon24_backend.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;
import uz.makon24.makon24_backend.common.ApiException;
import uz.makon24.makon24_backend.dto.PropertyImageResponse;
import uz.makon24.makon24_backend.entity.Property;
import uz.makon24.makon24_backend.entity.PropertyImage;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.PropertyImageRepository;
import uz.makon24.makon24_backend.repository.PropertyRepository;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;

@Service
public class PropertyImageService {

    private static final Logger log = LoggerFactory.getLogger(PropertyImageService.class);
    static final long MAX_FILE_SIZE = 10L * 1024 * 1024;
    static final String URL_PREFIX = "/uploads/properties/";

    private final PropertyImageRepository imageRepository;
    private final PropertyRepository propertyRepository;
    private final CurrentUserService currentUserService;
    private final PropertyMapper mapper;
    private final Path uploadPath;
    private final int maxImagesPerProperty;

    public PropertyImageService(PropertyImageRepository imageRepository, PropertyRepository propertyRepository,
                                CurrentUserService currentUserService, PropertyMapper mapper,
                                @Value("${app.upload.dir:uploads}") String uploadDir,
                                @Value("${app.upload.max-images-per-property:10}") int maxImagesPerProperty) {
        this.imageRepository = imageRepository;
        this.propertyRepository = propertyRepository;
        this.currentUserService = currentUserService;
        this.mapper = mapper;
        this.uploadPath = Paths.get(uploadDir, "properties").toAbsolutePath().normalize();
        this.maxImagesPerProperty = maxImagesPerProperty;
    }

    @Transactional(readOnly = true)
    public List<PropertyImageResponse> list(Long propertyId) {
        if (!propertyRepository.existsById(propertyId)) {
            throw ApiException.notFound("E'lon topilmadi.");
        }
        return imageRepository.findByPropertyIdOrderByIdAsc(propertyId).stream()
            .map(mapper::toImageResponse).toList();
    }

    @Transactional
    public List<PropertyImageResponse> upload(Long propertyId, List<MultipartFile> files, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Property property = propertyRepository.findById(propertyId)
            .orElseThrow(() -> ApiException.notFound("E'lon topilmadi."));
        if (!Objects.equals(property.getOwnerId(), user.getId())) {
            throw ApiException.forbidden("Bu e'longa rasm yuklash huquqingiz yo'q.");
        }

        List<MultipartFile> nonEmpty = files == null ? List.of()
            : files.stream().filter(f -> f != null && !f.isEmpty()).toList();
        if (nonEmpty.isEmpty()) {
            throw ApiException.badRequest("Kamida bitta rasm tanlang.");
        }
        long existing = imageRepository.countByPropertyId(propertyId);
        if (existing + nonEmpty.size() > maxImagesPerProperty) {
            throw ApiException.badRequest("Bitta e'longa ko'pi bilan " + maxImagesPerProperty
                + " ta rasm yuklash mumkin. Hozir " + existing + " ta rasm bor.");
        }

        // 1) Avval hammasini tekshiramiz — bitta yaroqsiz fayl bo'lsa, hech narsa saqlanmaydi.
        List<String> extensions = new ArrayList<>();
        for (MultipartFile file : nonEmpty) {
            if (file.getSize() > MAX_FILE_SIZE) {
                throw ApiException.badRequest("\"" + safeName(file) + "\" 10 MB dan katta.");
            }
            extensions.add(detectExtension(file));
        }

        // 2) Fayllarni yozamiz; xatolik bo'lsa yozilganlarini qaytarib o'chiramiz.
        List<Path> written = new ArrayList<>();
        try {
            Files.createDirectories(uploadPath);
            List<PropertyImage> saved = new ArrayList<>();
            for (int i = 0; i < nonEmpty.size(); i++) {
                String filename = UUID.randomUUID() + extensions.get(i);
                Path destination = uploadPath.resolve(filename).normalize();
                if (!destination.startsWith(uploadPath)) {
                    throw ApiException.badRequest("Fayl nomi noto'g'ri.");
                }
                try (InputStream in = nonEmpty.get(i).getInputStream()) {
                    Files.copy(in, destination);
                }
                written.add(destination);

                PropertyImage image = new PropertyImage();
                image.setPropertyId(propertyId);
                image.setImageUrl(URL_PREFIX + filename);
                saved.add(imageRepository.save(image));
            }
            rollbackFilesOnFailure(written);
            return saved.stream().map(mapper::toImageResponse).toList();
        } catch (IOException e) {
            deleteQuietly(written);
            log.error("Rasmlarni saqlashda xatolik", e);
            throw new ApiException(org.springframework.http.HttpStatus.INTERNAL_SERVER_ERROR,
                "Rasmlarni saqlashda xatolik yuz berdi.");
        } catch (RuntimeException e) {
            deleteQuietly(written);
            throw e;
        }
    }

    @Transactional
    public void delete(Long propertyId, Long imageId, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Property property = propertyRepository.findById(propertyId)
            .orElseThrow(() -> ApiException.notFound("E'lon topilmadi."));
        if (!Objects.equals(property.getOwnerId(), user.getId())) {
            throw ApiException.forbidden("Bu rasmni o'chirish huquqingiz yo'q.");
        }
        PropertyImage image = imageRepository.findById(imageId)
            .filter(img -> Objects.equals(img.getPropertyId(), propertyId))
            .orElseThrow(() -> ApiException.notFound("Rasm topilmadi."));
        imageRepository.delete(image);
        deleteFilesAfterCommit(List.of(image));
    }

    /** E'lon o'chirilganda chaqiriladi (tranzaksiya ichida). Fayllar commit'dan keyin o'chiriladi. */
    @Transactional
    public void deleteAllForProperty(Long propertyId) {
        List<PropertyImage> images = imageRepository.findByPropertyIdOrderByIdAsc(propertyId);
        imageRepository.deleteAll(images);
        deleteFilesAfterCommit(images);
    }

    // ---------- Yordamchi ----------

    /** Fayl turini mijoz yuborgan Content-Type'ga emas, fayl boshidagi imzoga qarab aniqlaydi. */
    static String detectExtension(MultipartFile file) {
        byte[] head = new byte[12];
        int read;
        try (InputStream in = file.getInputStream()) {
            read = in.readNBytes(head, 0, head.length);
        } catch (IOException e) {
            throw ApiException.badRequest("Rasmni o'qib bo'lmadi.");
        }
        if (read >= 3 && (head[0] & 0xFF) == 0xFF && (head[1] & 0xFF) == 0xD8 && (head[2] & 0xFF) == 0xFF) {
            return ".jpg";
        }
        if (read >= 8 && (head[0] & 0xFF) == 0x89 && head[1] == 'P' && head[2] == 'N' && head[3] == 'G'
            && head[4] == 0x0D && head[5] == 0x0A && head[6] == 0x1A && head[7] == 0x0A) {
            return ".png";
        }
        if (read >= 12 && head[0] == 'R' && head[1] == 'I' && head[2] == 'F' && head[3] == 'F'
            && head[8] == 'W' && head[9] == 'E' && head[10] == 'B' && head[11] == 'P') {
            return ".webp";
        }
        throw ApiException.badRequest("\"" + safeName(file) + "\" rasm emas. Faqat JPG, PNG yoki WEBP mumkin.");
    }

    private static String safeName(MultipartFile file) {
        String name = file.getOriginalFilename();
        if (name == null || name.isBlank()) return "Fayl";
        name = name.replaceAll("[\\r\\n\"]", "");
        return name.length() > 60 ? name.substring(0, 60) : name;
    }

    private void rollbackFilesOnFailure(List<Path> written) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) return;
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCompletion(int status) {
                if (status != STATUS_COMMITTED) deleteQuietly(written);
            }
        });
    }

    private void deleteFilesAfterCommit(List<PropertyImage> images) {
        List<Path> paths = images.stream().map(img -> fileOf(img.getImageUrl())).filter(Objects::nonNull).toList();
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            deleteQuietly(paths);
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                deleteQuietly(paths);
            }
        });
    }

    private Path fileOf(String imageUrl) {
        if (imageUrl == null || imageUrl.isBlank()) return null;
        String filename = imageUrl.substring(imageUrl.lastIndexOf('/') + 1);
        if (filename.isBlank() || filename.contains("\\") || filename.contains(":")) return null;
        Path file = uploadPath.resolve(filename).normalize();
        return file.startsWith(uploadPath) ? file : null;
    }

    private static void deleteQuietly(List<Path> paths) {
        for (Path path : paths) {
            try {
                Files.deleteIfExists(path);
            } catch (IOException e) {
                log.warn("Faylni o'chirib bo'lmadi: {}", path.getFileName());
            }
        }
    }
}
