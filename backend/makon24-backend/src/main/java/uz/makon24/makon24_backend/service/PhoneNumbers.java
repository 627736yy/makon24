package uz.makon24.makon24_backend.service;

import uz.makon24.makon24_backend.common.ApiException;

/** Telefon raqamni yagona ko'rinishga keltiradi: faqat raqamlar, O'zbekiston uchun 998XXXXXXXXX. */
public final class PhoneNumbers {

    private PhoneNumbers() {}

    public static String normalize(String raw) {
        if (raw == null) {
            throw ApiException.badRequest("Telefon raqamni kiriting.");
        }
        String digits = raw.replaceAll("\\D", "");
        if (digits.length() == 9) {
            digits = "998" + digits;
        }
        if (digits.length() < 9 || digits.length() > 15) {
            throw ApiException.badRequest("Telefon raqamni to'g'ri kiriting (masalan, 998901234567).");
        }
        return digits;
    }
}
