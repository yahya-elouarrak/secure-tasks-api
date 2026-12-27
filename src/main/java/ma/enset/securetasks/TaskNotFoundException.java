package ma.enset.securetasks;

public class TaskNotFoundException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public TaskNotFoundException(Long id) {
        super("Tache introuvable : " + id);
    }
}
