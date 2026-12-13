package uz.makon24.makon24_backend.service;

import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import uz.makon24.makon24_backend.common.ApiException;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.UserRepository;

import java.util.Optional;

/** JWT'dan kelgan foydalanuvchini bazadan topadi. Token egasi o'chirilgan/bloklangan bo'lsa ruxsat bermaydi. */
@Service
public class CurrentUserService {

    private final UserRepository userRepository;

    public CurrentUserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public User require(Authentication authentication) {
        User user = find(authentication)
            .orElseThrow(() -> ApiException.unauthorized("Avval tizimga kiring."));
        if (!Boolean.TRUE.equals(user.getIsActive())) {
            throw ApiException.forbidden("Hisobingiz faol emas.");
        }
        return user;
    }

    public Optional<User> find(Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated()
            || authentication instanceof AnonymousAuthenticationToken) {
            return Optional.empty();
        }
        return userRepository.findByPhone(authentication.getName());
    }

    public Long optionalId(Authentication authentication) {
        return find(authentication).map(User::getId).orElse(null);
    }
}
