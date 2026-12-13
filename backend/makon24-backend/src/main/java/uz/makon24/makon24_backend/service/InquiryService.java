package uz.makon24.makon24_backend.service;

import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.makon24.makon24_backend.common.ApiException;
import uz.makon24.makon24_backend.domain.Enums;
import uz.makon24.makon24_backend.domain.InquiryStatus;
import uz.makon24.makon24_backend.domain.PropertyStatus;
import uz.makon24.makon24_backend.dto.InquiryRequest;
import uz.makon24.makon24_backend.dto.InquiryResponse;
import uz.makon24.makon24_backend.dto.InquiryStatusRequest;
import uz.makon24.makon24_backend.entity.Inquiry;
import uz.makon24.makon24_backend.entity.Property;
import uz.makon24.makon24_backend.entity.PropertyImage;
import uz.makon24.makon24_backend.entity.User;
import uz.makon24.makon24_backend.repository.InquiryRepository;
import uz.makon24.makon24_backend.repository.PropertyImageRepository;
import uz.makon24.makon24_backend.repository.PropertyRepository;
import uz.makon24.makon24_backend.repository.UserRepository;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * Murojaatlar: mijoz yuboradi, e'lon egasi ko'radi va holatini yangilaydi.
 * Har bir murojaatni faqat uning yuboruvchisi va e'lon egasi ko'ra oladi.
 */
@Service
public class InquiryService {

    private static final String STATUS_ERROR = "Murojaat holati noto'g'ri.";

    private final InquiryRepository inquiryRepository;
    private final PropertyRepository propertyRepository;
    private final PropertyImageRepository imageRepository;
    private final UserRepository userRepository;
    private final CurrentUserService currentUserService;
    private final MediaUrlService mediaUrlService;

    public InquiryService(InquiryRepository inquiryRepository, PropertyRepository propertyRepository,
                          PropertyImageRepository imageRepository, UserRepository userRepository,
                          CurrentUserService currentUserService, MediaUrlService mediaUrlService) {
        this.inquiryRepository = inquiryRepository;
        this.propertyRepository = propertyRepository;
        this.imageRepository = imageRepository;
        this.userRepository = userRepository;
        this.currentUserService = currentUserService;
        this.mediaUrlService = mediaUrlService;
    }

    @Transactional
    public InquiryResponse create(InquiryRequest request, Authentication authentication) {
        User sender = currentUserService.require(authentication);
        Property property = propertyRepository.findById(request.propertyId())
            .orElseThrow(() -> ApiException.notFound("E'lon topilmadi."));
        if (!PropertyStatus.ACTIVE.name().equals(property.getStatus())) {
            throw ApiException.badRequest("Bu e'lon faol emas, murojaat yuborib bo'lmaydi.");
        }
        if (Objects.equals(property.getOwnerId(), sender.getId())) {
            throw ApiException.badRequest("O'z e'loningizga murojaat yubora olmaysiz.");
        }
        String phone = request.contactPhone() == null || request.contactPhone().isBlank()
            ? sender.getPhone()
            : PhoneNumbers.normalize(request.contactPhone());

        Inquiry inquiry = new Inquiry();
        inquiry.setPropertyId(property.getId());
        inquiry.setSenderId(sender.getId());
        inquiry.setOwnerId(property.getOwnerId());
        inquiry.setMessage(request.message().trim());
        inquiry.setContactPhone(phone);
        inquiry.setStatus(InquiryStatus.NEW.name());
        return toResponses(List.of(inquiryRepository.save(inquiry))).get(0);
    }

    @Transactional(readOnly = true)
    public List<InquiryResponse> sent(Authentication authentication) {
        User user = currentUserService.require(authentication);
        return toResponses(inquiryRepository.findBySenderIdOrderByCreatedAtDesc(user.getId()));
    }

    @Transactional(readOnly = true)
    public List<InquiryResponse> received(Authentication authentication) {
        User user = currentUserService.require(authentication);
        return toResponses(inquiryRepository.findByOwnerIdOrderByCreatedAtDesc(user.getId()));
    }

    @Transactional(readOnly = true)
    public long newReceivedCount(Authentication authentication) {
        User user = currentUserService.require(authentication);
        return inquiryRepository.countByOwnerIdAndStatus(user.getId(), InquiryStatus.NEW.name());
    }

    @Transactional(readOnly = true)
    public InquiryResponse get(Long id, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Inquiry inquiry = findVisible(id, user);
        return toResponses(List.of(inquiry)).get(0);
    }

    /** Holatni faqat e'lon egasi o'zgartiradi; ixtiyoriy javob matni bilan. */
    @Transactional
    public InquiryResponse updateStatus(Long id, InquiryStatusRequest request, Authentication authentication) {
        User user = currentUserService.require(authentication);
        Inquiry inquiry = findVisible(id, user);
        if (!Objects.equals(inquiry.getOwnerId(), user.getId())) {
            throw ApiException.forbidden("Murojaat holatini faqat e'lon egasi o'zgartira oladi.");
        }
        inquiry.setStatus(Enums.parse(InquiryStatus.class, request.status(), STATUS_ERROR).name());
        if (request.reply() != null) {
            String reply = request.reply().trim();
            inquiry.setReply(reply.isEmpty() ? null : reply);
        }
        return toResponses(List.of(inquiryRepository.save(inquiry))).get(0);
    }

    private Inquiry findVisible(Long id, User user) {
        Inquiry inquiry = inquiryRepository.findById(id)
            .orElseThrow(() -> ApiException.notFound("Murojaat topilmadi."));
        boolean visible = Objects.equals(inquiry.getSenderId(), user.getId())
            || Objects.equals(inquiry.getOwnerId(), user.getId());
        if (!visible) {
            // Begona murojaat borligini ham oshkor qilmaymiz.
            throw ApiException.notFound("Murojaat topilmadi.");
        }
        return inquiry;
    }

    private List<InquiryResponse> toResponses(List<Inquiry> inquiries) {
        if (inquiries.isEmpty()) return List.of();
        Set<Long> propertyIds = inquiries.stream().map(Inquiry::getPropertyId).collect(Collectors.toSet());
        Set<Long> userIds = new HashSet<>();
        inquiries.forEach(i -> { userIds.add(i.getSenderId()); userIds.add(i.getOwnerId()); });

        Map<Long, Property> properties = propertyRepository.findAllById(propertyIds).stream()
            .collect(Collectors.toMap(Property::getId, Function.identity()));
        Map<Long, User> users = userRepository.findAllById(userIds).stream()
            .collect(Collectors.toMap(User::getId, Function.identity()));
        Map<Long, String> firstImage = new HashMap<>();
        for (PropertyImage img : imageRepository.findByPropertyIdInOrderByIdAsc(propertyIds)) {
            firstImage.putIfAbsent(img.getPropertyId(), mediaUrlService.toPublicUrl(img.getImageUrl()));
        }

        return inquiries.stream().map(i -> {
            Property p = properties.get(i.getPropertyId());
            User sender = users.get(i.getSenderId());
            User owner = users.get(i.getOwnerId());
            return new InquiryResponse(
                i.getId(), i.getPropertyId(), p == null ? null : p.getTitle(), firstImage.get(i.getPropertyId()),
                i.getSenderId(), sender == null ? null : sender.getFullName(), i.getContactPhone(),
                i.getOwnerId(), owner == null ? null : owner.getFullName(),
                i.getMessage(), i.getStatus(), i.getReply(), i.getCreatedAt(), i.getUpdatedAt());
        }).toList();
    }
}
