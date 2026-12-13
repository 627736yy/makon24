package uz.makon24.makon24_backend;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import uz.makon24.makon24_backend.support.ApiTestSupport;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class AuthIntegrationTest extends ApiTestSupport {

    @Test
    void registerValidatesInputInUzbek() throws Exception {
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("{\"fullName\":\"A\",\"phone\":\"998901112233\",\"password\":\"123\"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.success").value(false))
            .andExpect(jsonPath("$.errors.password").value(containsString("Parol")))
            .andExpect(jsonPath("$.errors.fullName").exists());
    }

    @Test
    void registerNormalizesPhoneAndRejectsDuplicate() throws Exception {
        String digits = uniquePhone();
        String pretty = "+" + digits.substring(0, 3) + " " + digits.substring(3, 5) + " " + digits.substring(5);
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("{\"fullName\":\"Ali Valiyev\",\"phone\":\"" + pretty + "\",\"password\":\"parol12345\"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.user.phone").value(digits))
            .andExpect(jsonPath("$.user.role").value("CLIENT"))
            .andExpect(jsonPath("$.user.password").doesNotExist());

        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("{\"fullName\":\"Boshqa\",\"phone\":\"" + digits + "\",\"password\":\"parol12345\"}"))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.message").value(containsString("allaqachon")));

        // 9 xonali raqam bilan kirish ham ishlaydi (998 avtomatik qo'shiladi).
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("{\"phone\":\"" + digits.substring(3) + "\",\"password\":\"parol12345\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.token").isNotEmpty());
    }

    @Test
    void loginWithWrongPasswordReturns401() throws Exception {
        TestUser user = newUser("Kirish Test");
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("{\"phone\":\"" + user.phone() + "\",\"password\":\"notogri123\"}"))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.message").value("Telefon raqam yoki parol noto'g'ri."));
    }

    @Test
    void meRequiresTokenAndReturnsJson401() throws Exception {
        mvc.perform(get("/api/users/me"))
            .andExpect(status().isUnauthorized())
            .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON))
            .andExpect(jsonPath("$.success").value(false));

        TestUser user = newUser("Profil Test");
        mvc.perform(auth(get("/api/users/me"), user))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.user.id").value(user.id()))
            .andExpect(jsonPath("$.user.fullName").value("Profil Test"));

        mvc.perform(auth(put("/api/users/me"), user).contentType(MediaType.APPLICATION_JSON)
                .content("{\"fullName\":\"  Yangi Ism  \"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.user.fullName").value("Yangi Ism"));
    }

    @Test
    void invalidTokenDoesNotBlockPublicEndpointsButBlocksProtected() throws Exception {
        mvc.perform(get("/api/properties").header("Authorization", "Bearer buzilgan.token.qiymat"))
            .andExpect(status().isOk());
        mvc.perform(get("/api/properties/my").header("Authorization", "Bearer buzilgan.token.qiymat"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void malformedJsonReturnsFriendly400() throws Exception {
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON).content("{buzilgan"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.message").value(containsString("JSON")));
    }
}
