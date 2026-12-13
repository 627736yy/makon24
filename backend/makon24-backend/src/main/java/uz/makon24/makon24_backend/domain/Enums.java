package uz.makon24.makon24_backend.domain;

import uz.makon24.makon24_backend.common.ApiException;

import java.util.Locale;

/** Satrdan enum qiymatini xavfsiz o'qish (noto'g'ri qiymatda o'zbekcha 400 xato). */
public final class Enums {

    private Enums() {}

    public static <E extends Enum<E>> E parse(Class<E> type, String raw, String errorMessage) {
        if (raw == null || raw.isBlank()) {
            throw ApiException.badRequest(errorMessage);
        }
        try {
            return Enum.valueOf(type, raw.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw ApiException.badRequest(errorMessage);
        }
    }

    public static <E extends Enum<E>> E parseOptional(Class<E> type, String raw, String errorMessage) {
        if (raw == null || raw.isBlank() || raw.equalsIgnoreCase("ALL")) {
            return null;
        }
        return parse(type, raw, errorMessage);
    }
}
