package io.github.gyorgyif.dhatlas;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.List;

/** Writes one validated, versioned public snapshot without additional dependencies. */
final class AtlasSnapshotWriter {
    private AtlasSnapshotWriter() {}

    record ExportRow(String slug, String payload) {}

    // PostgreSQL serializes values as JSON (including escaping, nulls and dates).
    // Java validates all approved rows before assembling and atomically writing
    // the versioned snapshot. No manual escaping of research text is necessary.
    static void writeSnapshot(Path output, List<ExportRow> rows, LocalDate exportedOn)
            throws IOException {
        if (rows.isEmpty()) {
            throw new IllegalStateException("No approved projects found.");
        }
        var slugs = new HashSet<String>();
        for (ExportRow row : rows) {
            if (row.slug() == null || !row.slug().matches("[a-z0-9-]+")
                    || row.payload() == null || row.payload().isBlank()
                    || !slugs.add(row.slug())) {
                throw new IllegalStateException("Missing or duplicate approved record: " + row.slug());
            }
        }

        var json = new StringBuilder("{\n  \"schemaVersion\": 1,\n  \"exportedOn\": \"")
                .append(exportedOn).append("\",\n  \"projects\": [\n");
        for (int i = 0; i < rows.size(); i++) {
            if (i > 0) {
                json.append(",\n");
            }
            json.append("    ").append(rows.get(i).payload().replace("\n", "\n    "));
        }
        json.append("\n  ]\n}\n");

        Path destination = output.toAbsolutePath();
        Files.createDirectories(destination.getParent());
        Path temporary = Files.createTempFile(destination.getParent(), "atlas-data-", ".tmp");
        try {
            Files.writeString(temporary, json, StandardCharsets.UTF_8);
            Files.move(temporary, destination, StandardCopyOption.ATOMIC_MOVE,
                    StandardCopyOption.REPLACE_EXISTING);
        } finally {
            Files.deleteIfExists(temporary);
        }
    }
}
