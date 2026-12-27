package io.github.gyorgyif.dhatlas;

import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/** Executes the same read-only SQL queries that can be run directly with psql. */
@Repository
class ProjectRepository {
    private final JdbcTemplate jdbc;

    ProjectRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    List<Map<String, Object>> overview(SearchFilters filters) throws IOException {
        return query("project-overview.sql", filters, "q.project_id");
    }

    List<Map<String, Object>> evidence(SearchFilters filters) throws IOException {
        return query("project-evidence.sql", filters, "q.project_id, q.category, q.topic, q.source_url");
    }

    private List<Map<String, Object>> query(String filename, SearchFilters filters, String orderBy)
            throws IOException {
        String base;
        try (var input = new ClassPathResource("queries/" + filename).getInputStream()) {
            base = new String(input.readAllBytes(), StandardCharsets.UTF_8).strip();
        }
        if (base.endsWith(";")) {
            base = base.substring(0, base.length() - 1);
        }

        // All SQL fragments are fixed; user values are JDBC bind parameters.
        StringBuilder sql = new StringBuilder("SELECT q.* FROM (")
                .append(base)
                .append("\n) q JOIN projects p ON p.id = q.project_id WHERE TRUE");
        List<Object> parameters = new ArrayList<>();
        if (filters.country() != null) {
            sql.append("""
                 AND EXISTS (
                    SELECT 1 FROM project_institutions pi
                    JOIN institutions i ON i.id = pi.institution_id
                    WHERE pi.project_id = p.id AND i.country_code = ?
                 )
                """);
            parameters.add(filters.country());
        }
        if (filters.method() != null) {
            sql.append("""
                 AND EXISTS (
                    SELECT 1 FROM project_methods pm
                    JOIN methods m ON m.id = pm.method_id
                    WHERE pm.project_id = p.id AND pm.assessment = 'documented_use'
                      AND m.code = ?
                 )
                """);
            parameters.add(filters.method());
        }
        if (filters.from() != null) {
            sql.append(" AND p.start_year >= ?");
            parameters.add(filters.from());
        }
        if (filters.to() != null) {
            sql.append(" AND p.start_year <= ?");
            parameters.add(filters.to());
        }
        sql.append(" ORDER BY ").append(orderBy);
        return jdbc.queryForList(sql.toString(), parameters.toArray());
    }
}
