package uz.makon24.makon24_backend.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import uz.makon24.makon24_backend.dto.InquiryRequest;
import uz.makon24.makon24_backend.dto.InquiryResponse;
import uz.makon24.makon24_backend.dto.InquiryStatusRequest;
import uz.makon24.makon24_backend.service.InquiryService;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/inquiries")
public class InquiryController {

    private final InquiryService inquiryService;

    public InquiryController(InquiryService inquiryService) {
        this.inquiryService = inquiryService;
    }

    @PostMapping
    public ResponseEntity<InquiryResponse> create(@Valid @RequestBody InquiryRequest request, Authentication authentication) {
        return ResponseEntity.status(HttpStatus.CREATED).body(inquiryService.create(request, authentication));
    }

    @GetMapping("/sent")
    public List<InquiryResponse> sent(Authentication authentication) {
        return inquiryService.sent(authentication);
    }

    @GetMapping("/received")
    public List<InquiryResponse> received(Authentication authentication) {
        return inquiryService.received(authentication);
    }

    @GetMapping("/received/new-count")
    public Map<String, Long> newCount(Authentication authentication) {
        return Map.of("count", inquiryService.newReceivedCount(authentication));
    }

    @GetMapping("/{id}")
    public InquiryResponse get(@PathVariable Long id, Authentication authentication) {
        return inquiryService.get(id, authentication);
    }

    @PatchMapping("/{id}/status")
    public InquiryResponse updateStatus(@PathVariable Long id, @Valid @RequestBody InquiryStatusRequest request,
                                        Authentication authentication) {
        return inquiryService.updateStatus(id, request, authentication);
    }
}
