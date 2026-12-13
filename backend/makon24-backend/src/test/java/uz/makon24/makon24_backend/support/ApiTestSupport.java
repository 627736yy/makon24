package uz.makon24.makon24_backend.support;

import com.jayway.jsonpath.JsonPath;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.request.AbstractMockHttpServletRequestBuilder;

import java.util.concurrent.atomic.AtomicLong;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** Testlar uchun umumiy yordamchi: foydalanuvchi yaratish, e'lon yaratish, rasm yuklash. */
public abstract class ApiTestSupport {

    private static final AtomicLong PHONE_SEQ = new AtomicLong(998_770_000_000L);

    @Autowired
    protected MockMvc mvc;

    public record TestUser(long id, String phone, String token) {}

    protected static String uniquePhone() {
        return Long.toString(PHONE_SEQ.incrementAndGet());
    }

    protected TestUser newUser(String name) throws Exception {
        String phone = uniquePhone();
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("{\"fullName\":\"" + name + "\",\"phone\":\"" + phone + "\",\"password\":\"parol12345\"}"))
            .andExpect(status().isCreated());
        MvcResult login = mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("{\"phone\":\"" + phone + "\",\"password\":\"parol12345\"}"))
            .andExpect(status().isOk()).andReturn();
        String body = login.getResponse().getContentAsString();
        return new TestUser(((Number) JsonPath.read(body, "$.user.id")).longValue(), phone, JsonPath.read(body, "$.token"));
    }

    protected static <B extends AbstractMockHttpServletRequestBuilder<B>> B auth(B builder, TestUser user) {
        return builder.header("Authorization", "Bearer " + user.token());
    }

    protected static String propertyJson(String title, String type, String category, String city, long price,
                                         Integer rooms, Double area, Double lat, Double lng) {
        return """
            {"title":"%s","description":"Yaxshi ta'mirlangan, quyoshli uy.","price":%d,
             "propertyType":"%s","category":"%s","address":"Markaziy ko'cha 1","city":"%s",
             "rooms":%s,"area":%s,"latitude":%s,"longitude":%s}
            """.formatted(title, price, type, category, city, rooms, area, lat, lng);
    }

    protected long createProperty(TestUser owner, String json) throws Exception {
        MvcResult r = mvc.perform(auth(post("/api/properties"), owner)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated()).andReturn();
        return ((Number) JsonPath.read(r.getResponse().getContentAsString(), "$.id")).longValue();
    }

    protected long createDefaultProperty(TestUser owner, String title) throws Exception {
        return createProperty(owner, propertyJson(title, "SALE", "APARTMENT", "Urganch", 500_000_000L, 3, 80.0, 41.55, 60.63));
    }

    /** Haqiqiy PNG imzosi bilan boshlanadigan kichik fayl. */
    protected static MockMultipartFile png(String name) {
        byte[] bytes = {(byte) 0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13, 'I', 'H', 'D', 'R'};
        return new MockMultipartFile("files", name, "image/png", bytes);
    }

    protected static MockMultipartFile jpeg(String name) {
        byte[] bytes = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 16, 'J', 'F', 'I', 'F', 0, 1};
        return new MockMultipartFile("files", name, "image/jpeg", bytes);
    }

    protected static String body(MvcResult result) throws Exception {
        return result.getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
    }
}
