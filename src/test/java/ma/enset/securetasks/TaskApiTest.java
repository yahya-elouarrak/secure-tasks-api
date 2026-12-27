package ma.enset.securetasks;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
class TaskApiTest {

    @Autowired
    private MockMvc mvc;

    @Autowired
    private TaskRepository repository;

    @BeforeEach
    void cleanDatabase() {
        repository.deleteAll();
    }

    private Long existing(String title) {
        return repository.save(new Task(title, "description", TaskStatus.TODO)).getId();
    }

    private static String json(String title, String status) {
        return "{\"title\":\"" + title + "\",\"description\":\"d\",\"status\":\"" + status + "\"}";
    }

    @Test
    void createReturns201WithLocation() throws Exception {
        mvc.perform(post("/api/tasks").contentType(MediaType.APPLICATION_JSON).content(json("Rapport", "TODO")))
                .andExpect(status().isCreated())
                .andExpect(header().string("Location", containsString("/api/tasks/")))
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.title").value("Rapport"));
    }

    @Test
    void listReturnsAllTasks() throws Exception {
        existing("A");
        existing("B");
        mvc.perform(get("/api/tasks")).andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(2)));
    }

    @Test
    void getReturnsOneTask() throws Exception {
        Long id = existing("Lire");
        mvc.perform(get("/api/tasks/{id}", id)).andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Lire"));
    }

    @Test
    void updateChangesTask() throws Exception {
        Long id = existing("Avant");
        mvc.perform(put("/api/tasks/{id}", id).contentType(MediaType.APPLICATION_JSON).content(json("Apres", "DONE")))
                .andExpect(status().isOk());
        mvc.perform(get("/api/tasks/{id}", id)).andExpect(jsonPath("$.title").value("Apres"))
                .andExpect(jsonPath("$.status").value("DONE"));
    }

    @Test
    void deleteRemovesTask() throws Exception {
        Long id = existing("Supprimer");
        mvc.perform(delete("/api/tasks/{id}", id)).andExpect(status().isNoContent());
        mvc.perform(get("/api/tasks/{id}", id)).andExpect(status().isNotFound());
    }

    @Test
    void unknownIdReturns404OnEveryOperation() throws Exception {
        mvc.perform(get("/api/tasks/999999")).andExpect(status().isNotFound());
        mvc.perform(delete("/api/tasks/999999")).andExpect(status().isNotFound());
        mvc.perform(put("/api/tasks/999999").contentType(MediaType.APPLICATION_JSON).content(json("X", "TODO")))
                .andExpect(status().isNotFound());
    }

    @Test
    void blankTitleIsRejected() throws Exception {
        mvc.perform(post("/api/tasks").contentType(MediaType.APPLICATION_JSON).content(json("  ", "TODO")))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.errors.title").exists());
    }

    @Test
    void tooLongTitleIsRejected() throws Exception {
        mvc.perform(post("/api/tasks").contentType(MediaType.APPLICATION_JSON).content(json("x".repeat(101), "TODO")))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.errors.title").exists());
    }

    @Test
    void invalidStatusAndMalformedJsonDoNotLeakInternals() throws Exception {
        for (String body : new String[] {json("X", "PIRATE"), "{\"title\":"}) {
            mvc.perform(post("/api/tasks").contentType(MediaType.APPLICATION_JSON).content(body))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().string(not(containsString("Exception"))))
                    .andExpect(content().string(not(containsString("ma.enset"))));
        }
    }

    @Test
    void nonNumericIdAndExcessivePageSizeAreRejected() throws Exception {
        mvc.perform(get("/api/tasks/abc")).andExpect(status().isBadRequest());
        mvc.perform(get("/api/tasks").param("size", "100000")).andExpect(status().isBadRequest());
    }

    @Test
    void sqlInjectionInSearchReturnsNothing() throws Exception {
        existing("Secret");
        mvc.perform(get("/api/tasks").param("title", "' OR '1'='1")).andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(0)));
        mvc.perform(get("/api/tasks").param("title", "secr")).andExpect(jsonPath("$", hasSize(1)));
    }

    @Test
    void sqlInjectionInBodyIsStoredAsPlainText() throws Exception {
        String payload = "x'); DROP TABLE tasks; --";
        mvc.perform(post("/api/tasks").contentType(MediaType.APPLICATION_JSON).content(json(payload, "TODO")))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.title").value(payload));
        mvc.perform(get("/api/tasks")).andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(1)));
    }

    @Test
    void onlyHealthIsExposedByActuator() throws Exception {
        mvc.perform(get("/actuator/health")).andExpect(status().isOk());
        mvc.perform(get("/actuator/env")).andExpect(status().isNotFound());
    }
}
