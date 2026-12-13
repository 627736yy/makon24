package uz.makon24.makon24_backend.security;

import uz.makon24.makon24_backend.service.JwtService;
import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * "Authorization: Bearer ..." sarlavhasidagi JWT'ni tekshiradi.
 * Token yaroqsiz yoki muddati o'tgan bo'lsa, so'rov anonim sifatida davom etadi:
 * ommaviy endpointlar ishlayveradi, himoyalanganlari esa 401 qaytaradi.
 */
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;

    public JwtAuthenticationFilter(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
        throws ServletException, IOException {

        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            try {
                Claims claims = jwtService.extractClaims(header.substring(7).trim());
                String phone = claims.getSubject();
                String role = claims.get("role", String.class);
                if (phone != null && !phone.isBlank()) {
                    var authentication = new UsernamePasswordAuthenticationToken(
                        phone, null, List.of(new SimpleGrantedAuthority("ROLE_" + (role == null ? "CLIENT" : role))));
                    SecurityContextHolder.getContext().setAuthentication(authentication);
                }
            } catch (Exception exception) {
                SecurityContextHolder.clearContext();
            }
        }
        filterChain.doFilter(request, response);
    }
}
