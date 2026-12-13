package uz.makon24.makon24_backend.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

/**
 * Bazada rasm nisbiy yo'l sifatida saqlanadi (/uploads/properties/uuid.jpg).
 * Javobda absolyut URL yasaladi: app.public-base-url berilgan bo'lsa o'sha, aks holda
 * so'rov kelgan host (emulator uchun 10.0.2.2, telefon uchun LAN IP, web uchun localhost).
 * Shu sababli "localhost" boshqa qurilmaga noto'g'ri yuborilmaydi.
 */
@Service
public class MediaUrlService {

    private final String publicBaseUrl;

    public MediaUrlService(@Value("${app.public-base-url:}") String publicBaseUrl) {
        String value = publicBaseUrl == null ? "" : publicBaseUrl.trim();
        this.publicBaseUrl = value.endsWith("/") ? value.substring(0, value.length() - 1) : value;
    }

    public String toPublicUrl(String storedPath) {
        if (storedPath == null || storedPath.isBlank()) {
            return null;
        }
        if (storedPath.startsWith("http://") || storedPath.startsWith("https://")) {
            return storedPath;
        }
        String path = storedPath.startsWith("/") ? storedPath : "/" + storedPath;
        if (!publicBaseUrl.isEmpty()) {
            return publicBaseUrl + path;
        }
        if (RequestContextHolder.getRequestAttributes() == null) {
            return path;
        }
        return ServletUriComponentsBuilder.fromCurrentContextPath().path(path).toUriString();
    }
}
