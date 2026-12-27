package ma.enset.securetasks;

import jakarta.persistence.EntityManager;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** LABORATOIRE : code corrige, jamais fusionne dans main. */
@RestController
@RequestMapping("/api/lab")
public class LabSearchController {

    private final EntityManager entityManager;
    private final TaskService service;

    public LabSearchController(EntityManager entityManager, TaskService service) {
        this.entityManager = entityManager;
        this.service = service;
    }

    @GetMapping("/search")
    @SuppressWarnings("unchecked")
    public List<Task> search(@RequestParam String title) {
        return entityManager.createNativeQuery(
                "SELECT * FROM tasks WHERE title = :title", Task.class)
                .setParameter("title", title).getResultList();
    }

    @PostMapping("/import")
    public TaskResponse importTask(@Valid @RequestBody TaskRequest request) {
        return service.create(request);
    }
}
