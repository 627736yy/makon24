package uz.makon24.makon24_backend;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MvcResult;
import uz.makon24.makon24_backend.support.ApiTestSupport;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class PropertyIntegrationTest extends ApiTestSupport {

    private static final Path UPLOADS = Paths.get("target/test-uploads/properties").toAbsolutePath();

    @Test
    void createRequiresAuthAndValidatesInput() throws Exception {
        mvc.perform(post("/api/properties").contentType(MediaType.APPLICATION_JSON)
                .content(propertyJson("X", "SALE", "APARTMENT", "Urganch", 1, 1, 1.0, null, null)))
            .andExpect(status().isUnauthorized());

        TestUser owner = newUser("Ega");
        mvc.perform(auth(post("/api/properties"), owner).contentType(MediaType.APPLICATION_JSON)
                .content(propertyJson("Uy", "SALE", "APARTMENT", "Urganch", -5, 1, 1.0, null, null)))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.errors.price").value("Narx musbat bo'lishi kerak."));

        mvc.perform(auth(post("/api/properties"), owner).contentType(MediaType.APPLICATION_JSON)
                .content(propertyJson("Uy", "SWAP", "APARTMENT", "Urganch", 5, 1, 1.0, null, null)))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.message").value(containsString("E'lon turi")));

        mvc.perform(auth(post("/api/properties"), owner).contentType(MediaType.APPLICATION_JSON)
                .content(propertyJson("x".repeat(151), "SALE", "APARTMENT", "Urganch", 5, 1, 1.0, null, null)))
            .andExpect(status().isBadRequest());
    }

    @Test
    void createReturnsDtoWithDatesAndIsPubliclyVisible() throws Exception {
        TestUser owner = newUser("Sotuvchi Ali");
        String title = "Ommaviy " + UUID.randomUUID();
        long id = createDefaultProperty(owner, title);

        mvc.perform(get("/api/properties/" + id))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.title").value(title))
            .andExpect(jsonPath("$.createdAt").isString())
            .andExpect(jsonPath("$.ownerName").value("Sotuvchi Ali"))
            .andExpect(jsonPath("$.status").value("ACTIVE"))
            .andExpect(jsonPath("$.images").isArray())
            .andExpect(jsonPath("$.imageUrl").value(nullValue()))
            .andExpect(jsonPath("$.favorite").value(false));

        mvc.perform(get("/api/properties").param("q", title))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.totalElements").value(1))
            .andExpect(jsonPath("$.content[0].id").value(id));
    }

    @Test
    void filtersSortingAndPaginationWorkOnServer() throws Exception {
        TestUser owner = newUser("Filtr Ega");
        String city = "Shahar-" + UUID.randomUUID().toString().substring(0, 8);
        createProperty(owner, propertyJson("Arzon kvartira", "SALE", "APARTMENT", city, 300_000_000L, 2, 50.0, null, null));
        createProperty(owner, propertyJson("Qimmat hovli", "SALE", "HOUSE", city, 900_000_000L, 5, 200.0, null, null));
        createProperty(owner, propertyJson("Ijara kvartira", "RENT", "APARTMENT", city, 4_000_000L, 1, 35.0, null, null));

        mvc.perform(get("/api/properties").param("city", city.toUpperCase()))
            .andExpect(jsonPath("$.totalElements").value(3));
        mvc.perform(get("/api/properties").param("city", city).param("propertyType", "rent"))
            .andExpect(jsonPath("$.totalElements").value(1))
            .andExpect(jsonPath("$.content[0].title").value("Ijara kvartira"));
        mvc.perform(get("/api/properties").param("city", city).param("category", "HOUSE"))
            .andExpect(jsonPath("$.content[0].title").value("Qimmat hovli"));
        mvc.perform(get("/api/properties").param("city", city).param("minPrice", "100000000").param("maxPrice", "500000000"))
            .andExpect(jsonPath("$.totalElements").value(1))
            .andExpect(jsonPath("$.content[0].title").value("Arzon kvartira"));
        mvc.perform(get("/api/properties").param("city", city).param("minRooms", "2").param("minArea", "60"))
            .andExpect(jsonPath("$.totalElements").value(1));
        mvc.perform(get("/api/properties").param("city", city).param("sort", "price_asc"))
            .andExpect(jsonPath("$.content[*].title", contains("Ijara kvartira", "Arzon kvartira", "Qimmat hovli")));
        mvc.perform(get("/api/properties").param("city", city).param("sort", "price_desc").param("size", "2"))
            .andExpect(jsonPath("$.content.length()").value(2))
            .andExpect(jsonPath("$.totalPages").value(2))
            .andExpect(jsonPath("$.last").value(false))
            .andExpect(jsonPath("$.content[0].title").value("Qimmat hovli"));
        mvc.perform(get("/api/properties").param("city", city).param("sort", "price_desc").param("size", "2").param("page", "1"))
            .andExpect(jsonPath("$.content.length()").value(1))
            .andExpect(jsonPath("$.last").value(true));
        mvc.perform(get("/api/properties").param("sort", "nomalum"))
            .andExpect(status().isBadRequest());
        mvc.perform(get("/api/properties").param("minPrice", "10").param("maxPrice", "5"))
            .andExpect(status().isBadRequest());
        mvc.perform(get("/api/properties/cities"))
            .andExpect(jsonPath("$", hasItem(city)));
    }

    @Test
    void onlyOwnerCanUpdateDeleteOrChangeStatus() throws Exception {
        TestUser owner = newUser("Ega");
        TestUser stranger = newUser("Begona");
        long id = createDefaultProperty(owner, "Egalik testi");
        String updated = propertyJson("Yangilangan", "RENT", "HOUSE", "Xiva", 7_000_000L, 4, 120.0, null, null);

        mvc.perform(auth(put("/api/properties/" + id), stranger).contentType(MediaType.APPLICATION_JSON).content(updated))
            .andExpect(status().isForbidden());
        mvc.perform(auth(delete("/api/properties/" + id), stranger))
            .andExpect(status().isForbidden());
        mvc.perform(auth(patch("/api/properties/" + id + "/status"), stranger).contentType(MediaType.APPLICATION_JSON)
                .content("{\"status\":\"SOLD\"}"))
            .andExpect(status().isForbidden());

        mvc.perform(auth(put("/api/properties/" + id), owner).contentType(MediaType.APPLICATION_JSON).content(updated))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.title").value("Yangilangan"))
            .andExpect(jsonPath("$.propertyType").value("RENT"))
            .andExpect(jsonPath("$.latitude").value(nullValue()));

        mvc.perform(auth(get("/api/properties/my"), owner))
            .andExpect(jsonPath("$[*].id", hasItem((int) id)));
        mvc.perform(auth(get("/api/properties/my"), stranger))
            .andExpect(jsonPath("$[*].id", not(hasItem((int) id))));
    }

    @Test
    void inactivePropertyIsHiddenFromPublicButVisibleToOwner() throws Exception {
        TestUser owner = newUser("Ega");
        String title = "Yashirin " + UUID.randomUUID();
        long id = createDefaultProperty(owner, title);

        mvc.perform(auth(patch("/api/properties/" + id + "/status"), owner).contentType(MediaType.APPLICATION_JSON)
                .content("{\"status\":\"INACTIVE\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("INACTIVE"));

        mvc.perform(get("/api/properties").param("q", title)).andExpect(jsonPath("$.totalElements").value(0));
        mvc.perform(get("/api/properties/" + id)).andExpect(status().isNotFound());
        mvc.perform(auth(get("/api/properties/" + id), owner)).andExpect(status().isOk());

        mvc.perform(auth(patch("/api/properties/" + id + "/status"), owner).contentType(MediaType.APPLICATION_JSON)
                .content("{\"status\":\"YOQ\"}"))
            .andExpect(status().isBadRequest());
    }

    /** TZ 6.5: yuklangan e'lonning AYNAN o'z rasmi kartada (ro'yxatda) va tafsilotda chiqishi. */
    @Test
    void uploadedImageIsReturnedInListAndDetailAndServed() throws Exception {
        TestUser owner = newUser("Rasm Ega");
        String title = "Rasmli " + UUID.randomUUID();
        long id = createDefaultProperty(owner, title);

        MvcResult upload = mvc.perform(auth(multipart("/api/properties/" + id + "/images")
                    .file(png("birinchi.png")).file(jpeg("ikkinchi.jpg")), owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.length()").value(2))
            .andExpect(jsonPath("$[0].url").value(allOf(startsWith("http://localhost/uploads/properties/"), endsWith(".png"))))
            .andExpect(jsonPath("$[1].url").value(endsWith(".jpg")))
            .andReturn();
        String firstUrl = JsonPath.read(body(upload), "$[0].url");

        mvc.perform(get("/api/properties").param("q", title))
            .andExpect(jsonPath("$.content[0].imageUrl").value(firstUrl))
            .andExpect(jsonPath("$.content[0].images.length()").value(2));
        mvc.perform(get("/api/properties/" + id))
            .andExpect(jsonPath("$.imageUrl").value(firstUrl))
            .andExpect(jsonPath("$.images[0].url").value(firstUrl));

        String path = firstUrl.substring("http://localhost".length());
        mvc.perform(get(path)).andExpect(status().isOk());
        assertThat(Files.exists(fileOf(path))).isTrue();
    }

    @Test
    void invalidUploadSavesNothing() throws Exception {
        TestUser owner = newUser("Rasm Ega");
        TestUser stranger = newUser("Begona");
        long id = createDefaultProperty(owner, "Rasm validatsiyasi");
        long before = countUploads();

        MockMultipartFile fake = new MockMultipartFile("files", "virus.jpg", "image/jpeg", "<?php echo 1; ?>".getBytes());
        mvc.perform(auth(multipart("/api/properties/" + id + "/images").file(png("ok.png")).file(fake), owner))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.message").value(containsString("rasm emas")));
        assertThat(countUploads()).isEqualTo(before);
        mvc.perform(get("/api/properties/" + id + "/images")).andExpect(jsonPath("$.length()").value(0));

        mvc.perform(auth(multipart("/api/properties/" + id + "/images").file(png("a.png")), stranger))
            .andExpect(status().isForbidden());

        var tooMany = multipart("/api/properties/" + id + "/images");
        for (int i = 0; i < 11; i++) tooMany.file(png("r" + i + ".png"));
        mvc.perform(auth(tooMany, owner))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.message").value(containsString("10")));
    }

    @Test
    void deletingImageAndPropertyRemovesFiles() throws Exception {
        TestUser owner = newUser("O'chirish Ega");
        long id = createDefaultProperty(owner, "O'chiriladigan");
        MvcResult upload = mvc.perform(auth(multipart("/api/properties/" + id + "/images")
                .file(png("a.png")).file(png("b.png")), owner))
            .andExpect(status().isOk()).andReturn();
        List<Integer> imageIds = JsonPath.read(body(upload), "$[*].id");
        List<String> urls = JsonPath.read(body(upload), "$[*].url");

        mvc.perform(auth(delete("/api/properties/" + id + "/images/" + imageIds.get(0)), owner))
            .andExpect(status().isOk());
        assertThat(Files.exists(fileOf(urls.get(0)))).isFalse();
        mvc.perform(get("/api/properties/" + id)).andExpect(jsonPath("$.imageUrl").value(urls.get(1)));

        mvc.perform(auth(delete("/api/properties/" + id), owner)).andExpect(status().isOk());
        assertThat(Files.exists(fileOf(urls.get(1)))).isFalse();
        mvc.perform(get("/api/properties/" + id)).andExpect(status().isNotFound());
    }

    @Test
    void mapReturnsOnlyPropertiesWithCoordinates() throws Exception {
        TestUser owner = newUser("Xarita Ega");
        long withCoords = createProperty(owner, propertyJson("Koordinatali", "SALE", "LAND", "Xiva", 100L, null, 600.0, 41.38, 60.36));
        long without = createProperty(owner, propertyJson("Koordinatasiz", "SALE", "LAND", "Xiva", 100L, null, 600.0, null, null));
        mvc.perform(get("/api/properties/map"))
            .andExpect(jsonPath("$[*].id", hasItem((int) withCoords)))
            .andExpect(jsonPath("$[*].id", not(hasItem((int) without))));

        mvc.perform(auth(post("/api/properties"), owner).contentType(MediaType.APPLICATION_JSON)
                .content(propertyJson("Yarim", "SALE", "LAND", "Xiva", 100L, null, 600.0, 41.0, null)))
            .andExpect(status().isBadRequest());
    }

    private static Path fileOf(String url) {
        return UPLOADS.resolve(url.substring(url.lastIndexOf('/') + 1));
    }

    private static long countUploads() throws Exception {
        if (!Files.exists(UPLOADS)) return 0;
        try (var s = Files.list(UPLOADS)) {
            return s.count();
        }
    }
}
