package uz.makon24.makon24backend.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.Map;

@RestController
public class TestController {

    @GetMapping("/api/test")
    public Map<String, Object> test() {
        return Map.of(
            "success", true,
            "message", "Makon24 Backend ishlayapti!"
        );
    }
}
