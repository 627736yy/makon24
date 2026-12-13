package uz.makon24.makon24_backend;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MvcResult;
import uz.makon24.makon24_backend.support.ApiTestSupport;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class FavoriteAndInquiryIntegrationTest extends ApiTestSupport {

    @Test
    void favoritesArePersistedPerUserAndIdempotent() throws Exception {
        TestUser owner = newUser("Ega");
        TestUser client = newUser("Mijoz");
        long id = createDefaultProperty(owner, "Sevimli uy");

        mvc.perform(put("/api/favorites/" + id)).andExpect(status().isUnauthorized());
        mvc.perform(auth(put("/api/favorites/" + id), client)).andExpect(status().isOk());
        mvc.perform(auth(put("/api/favorites/" + id), client)).andExpect(status().isOk());
        mvc.perform(auth(put("/api/favorites/999999"), client)).andExpect(status().isNotFound());

        mvc.perform(auth(get("/api/favorites/ids"), client)).andExpect(jsonPath("$", contains((int) id)));
        mvc.perform(auth(get("/api/favorites"), client))
            .andExpect(jsonPath("$.length()").value(1))
            .andExpect(jsonPath("$[0].favorite").value(true));
        mvc.perform(auth(get("/api/properties/" + id), client)).andExpect(jsonPath("$.favorite").value(true));
        mvc.perform(auth(get("/api/properties/" + id), owner)).andExpect(jsonPath("$.favorite").value(false));
        mvc.perform(auth(get("/api/favorites"), owner)).andExpect(jsonPath("$.length()").value(0));

        mvc.perform(auth(delete("/api/favorites/" + id), client)).andExpect(status().isOk());
        mvc.perform(auth(delete("/api/favorites/" + id), client)).andExpect(status().isOk());
        mvc.perform(auth(get("/api/favorites/ids"), client)).andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void inquiryLifecycleWithAccessControl() throws Exception {
        TestUser owner = newUser("E'lon Egasi");
        TestUser client = newUser("Mijoz Vali");
        TestUser stranger = newUser("Begona");
        long propertyId = createDefaultProperty(owner, "Murojaat uchun uy");

        mvc.perform(auth(post("/api/inquiries"), owner).contentType(MediaType.APPLICATION_JSON)
                .content("{\"propertyId\":" + propertyId + ",\"message\":\"O'zimga xabar\"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.message").value(containsString("O'z e'loningizga")));

        mvc.perform(auth(post("/api/inquiries"), client).contentType(MediaType.APPLICATION_JSON)
                .content("{\"propertyId\":" + propertyId + ",\"message\":\"Hi\"}"))
            .andExpect(status().isBadRequest());

        MvcResult created = mvc.perform(auth(post("/api/inquiries"), client).contentType(MediaType.APPLICATION_JSON)
                .content("{\"propertyId\":" + propertyId + ",\"message\":\"Assalomu alaykum, uyni ko'rsam bo'ladimi?\"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("NEW"))
            .andExpect(jsonPath("$.contactPhone").value(client.phone()))
            .andExpect(jsonPath("$.propertyTitle").value("Murojaat uchun uy"))
            .andExpect(jsonPath("$.senderName").value("Mijoz Vali"))
            .andReturn();
        long inquiryId = ((Number) JsonPath.read(body(created), "$.id")).longValue();

        mvc.perform(auth(get("/api/inquiries/sent"), client)).andExpect(jsonPath("$[*].id", hasItem((int) inquiryId)));
        mvc.perform(auth(get("/api/inquiries/received"), owner)).andExpect(jsonPath("$[*].id", hasItem((int) inquiryId)));
        mvc.perform(auth(get("/api/inquiries/received/new-count"), owner)).andExpect(jsonPath("$.count").value(1));
        mvc.perform(auth(get("/api/inquiries/received"), client)).andExpect(jsonPath("$.length()").value(0));

        mvc.perform(auth(get("/api/inquiries/" + inquiryId), stranger)).andExpect(status().isNotFound());
        mvc.perform(auth(get("/api/inquiries/" + inquiryId), client)).andExpect(status().isOk());

        mvc.perform(auth(patch("/api/inquiries/" + inquiryId + "/status"), client).contentType(MediaType.APPLICATION_JSON)
                .content("{\"status\":\"CLOSED\"}"))
            .andExpect(status().isForbidden());
        mvc.perform(auth(patch("/api/inquiries/" + inquiryId + "/status"), owner).contentType(MediaType.APPLICATION_JSON)
                .content("{\"status\":\"BOSHQA\"}"))
            .andExpect(status().isBadRequest());
        mvc.perform(auth(patch("/api/inquiries/" + inquiryId + "/status"), owner).contentType(MediaType.APPLICATION_JSON)
                .content("{\"status\":\"ANSWERED\",\"reply\":\"Albatta, ertaga soat 10 da.\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("ANSWERED"))
            .andExpect(jsonPath("$.reply").value("Albatta, ertaga soat 10 da."));

        mvc.perform(auth(get("/api/inquiries/" + inquiryId), client))
            .andExpect(jsonPath("$.status").value("ANSWERED"))
            .andExpect(jsonPath("$.reply").value("Albatta, ertaga soat 10 da."));
        mvc.perform(auth(get("/api/inquiries/received/new-count"), owner)).andExpect(jsonPath("$.count").value(0));
    }

    @Test
    void deletingPropertyRemovesItsFavoritesAndInquiries() throws Exception {
        TestUser owner = newUser("Ega");
        TestUser client = newUser("Mijoz");
        long id = createDefaultProperty(owner, "Vaqtinchalik");
        mvc.perform(auth(put("/api/favorites/" + id), client)).andExpect(status().isOk());
        mvc.perform(auth(post("/api/inquiries"), client).contentType(MediaType.APPLICATION_JSON)
                .content("{\"propertyId\":" + id + ",\"message\":\"Narxi kelishiladimi?\"}"))
            .andExpect(status().isCreated());

        mvc.perform(auth(delete("/api/properties/" + id), owner)).andExpect(status().isOk());

        mvc.perform(auth(get("/api/favorites/ids"), client)).andExpect(jsonPath("$", not(hasItem((int) id))));
        mvc.perform(auth(get("/api/inquiries/sent"), client)).andExpect(jsonPath("$[*].propertyId", not(hasItem((int) id))));
    }
}
