package uz.makon24.makon24_backend.service;

import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.makon24.makon24_backend.dto.UpdateProfileRequest;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.UserRepository;

@Service
public class UserService {

    private final CurrentUserService currentUserService;
    private final UserRepository userRepository;

    public UserService(CurrentUserService currentUserService, UserRepository userRepository) {
        this.currentUserService = currentUserService;
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public User me(Authentication authentication) {
        return currentUserService.require(authentication);
    }

    @Transactional
    public User updateProfile(Authentication authentication, UpdateProfileRequest request) {
        User user = currentUserService.require(authentication);
        user.setFullName(request.fullName().trim());
        return userRepository.save(user);
    }
}
