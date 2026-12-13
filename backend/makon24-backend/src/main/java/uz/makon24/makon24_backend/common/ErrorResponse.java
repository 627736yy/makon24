package uz.makon24.makon24_backend.common;

import java.util.Map;

/** Barcha xato javoblari uchun yagona format. */
public record ErrorResponse(
    boolean success,
    int status,
    String message,
    Map<String, String> errors
) {
    public static ErrorResponse of(int status, String message) {
        return new ErrorResponse(false, status, message, null);
    }

    public static ErrorResponse of(int status, String message, Map<String, String> errors) {
        return new ErrorResponse(false, status, message, errors);
    }
}
