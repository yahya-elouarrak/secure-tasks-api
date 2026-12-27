package ma.enset.securetasks;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Donnees acceptees du client. L'identifiant n'en fait pas partie : il est genere par la base. */
public record TaskRequest(
        @NotBlank @Size(max = 100) String title,
        @Size(max = 500) String description,
        @NotNull TaskStatus status) {
}
