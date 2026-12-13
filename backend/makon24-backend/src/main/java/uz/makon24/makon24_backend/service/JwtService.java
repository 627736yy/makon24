package uz.makon24.makon24_backend.service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.util.Base64;
import java.util.Date;

@Service
public class JwtService {

    private final SecretKey key;
    private final long expiration;

    public JwtService(
        @Value("${app.jwt.secret:}") String secret,
        @Value("${app.jwt.expiration-ms:86400000}") long expiration
    ) {
        if (secret == null || secret.isBlank()) {
            throw new IllegalStateException(
                "JWT kaliti sozlanmagan. JWT_SECRET muhit o'zgaruvchisini yoki application-local.properties faylini sozlang.");
        }
        this.key = Keys.hmacShaKeyFor(Base64.getDecoder().decode(secret.trim()));
        this.expiration = expiration;
    }

    public String generateToken(String phone, String role) {
        Date now = new Date();
        return Jwts.builder()
            .subject(phone)
            .claim("role", role)
            .issuedAt(now)
            .expiration(new Date(now.getTime() + expiration))
            .signWith(key)
            .compact();
    }

    public Claims extractClaims(String token) {
        return Jwts.parser()
            .verifyWith(key)
            .build()
            .parseSignedClaims(token)
            .getPayload();
    }
}
