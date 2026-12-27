package ma.enset.securetasks;

import java.util.List;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TaskRepository extends JpaRepository<Task, Long> {

    /** Requete derivee : Spring Data transmet le titre comme parametre lie, jamais par concatenation. */
    List<Task> findByTitleContainingIgnoreCaseOrderById(String title, Pageable page);
}
