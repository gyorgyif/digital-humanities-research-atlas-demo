package io.github.gyorgyif.dhatlas;

import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.List;

@Component
class AtlasExporter {
    private final JdbcTemplate jdbc;

    AtlasExporter(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    void export() throws IOException {
        String database = jdbc.queryForObject("SELECT current_database()", String.class);
        // Additional guard against inadvertently exporting the working database.
        // Names alone are not a privacy boundary: only load reviewed public seed data.
        if (!"dh_research_install_test".equals(database) && !"dh_research_public".equals(database)) {
            throw new IllegalStateException("Export requires a separate public-seed database "
                    + "(dh_research_install_test or dh_research_public).");
        }

        String sql;
        try (var input = new ClassPathResource("queries/atlas-export.sql").getInputStream()) {
            sql = new String(input.readAllBytes(), StandardCharsets.UTF_8);
        }
        List<AtlasSnapshotWriter.ExportRow> rows = jdbc.query(sql,
                (rs, rowNum) -> new AtlasSnapshotWriter.ExportRow(rs.getString("slug"), rs.getString("payload")));
        Path output = Path.of("frontend/public/data/atlas-data.json");
        AtlasSnapshotWriter.writeSnapshot(output, rows, LocalDate.now());
        System.out.printf("Exported %d reviewed projects to %s%n", rows.size(), output);
    }

}
