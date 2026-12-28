package io.github.gyorgyif.dhatlas;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

import java.util.Arrays;
import java.util.Map;
import java.util.Objects;

@SpringBootApplication
public class ResearchDatabaseApplication {

    public static void main(String[] args) {
        SpringApplication.run(ResearchDatabaseApplication.class, args);
    }

    @Bean
    CommandLineRunner searchProjects(ProjectRepository repository, AtlasExporter exporter) {
        return args -> {
            if (Arrays.asList(args).contains("--help")) {
                printHelp();
                return;
            }

            if (Arrays.equals(args, new String[]{"--export-demo"})) {
                exporter.export();
                return;
            }

            SearchFilters filters = SearchFilters.parse(args);
            var projects = repository.overview(filters);
            var evidence = repository.evidence(filters);

            System.out.printf("%nDH RESEARCH DATABASE | %d matching project(s)%n", projects.size());
            System.out.println("Scope: individual projects, not evaluations of entire institutions.");
            System.out.println("Unrecorded methods are not evidence of absence.");

            for (var project : projects) {
                System.out.printf("%n%s (%s–%s; %s)%n", project.get("title"),
                        value(project, "start_year"), value(project, "end_year"), project.get("status"));
                System.out.println("  Institutions: " + project.get("institutions"));
                System.out.println("  Countries: " + project.get("countries"));
                System.out.println("  Materials: " + project.get("materials"));
                System.out.println("  Image digitization: " + project.get("image_digitization"));
                System.out.println("  Documented methods: " + project.get("documented_methods"));
                System.out.println("  Machine-readable approaches: " + project.get("machine_readable_approaches"));
                System.out.println("  Technologies: " + project.get("documented_technologies"));
                System.out.println("  Researchers: " + project.get("researchers"));

                for (var item : evidence) {
                    if (Objects.equals(project.get("project_id"), item.get("project_id"))) {
                        System.out.printf("  - %s / %s: %s%n",
                                item.get("category"), item.get("topic"), item.get("assessment"));
                        if (item.get("notes") != null) {
                            System.out.println("    " + item.get("notes"));
                        }
                        System.out.printf("    Evidence (%s): %s%n",
                                value(item, "evidence_role"), value(item, "source_url"));
                        if (item.get("locator") != null) {
                            System.out.println("    Location: " + item.get("locator"));
                        }
                    }
                }
            }

            System.out.println("\nApproaches such as HTR or OMR do not establish that a complete machine-readable output exists.");
            if (projects.isEmpty()) {
                System.out.println("No matching records; research coverage may be incomplete.");
            }
        };
    }

    private static String value(Map<String, Object> row, String key) {
        return Objects.toString(row.get(key), "not recorded");
    }

    private static void printHelp() {
        System.out.println("""
            DH Research Database – read-only project search
              --country=DE   projects associated with an institution in Germany
              --method=HTR   documented use of a method
              --from=2000    earliest project start year (inclusive)
              --to=2019      latest project start year (inclusive)
              --export-demo  export reviewed public-seed data to frontend/public/data/atlas-data.json

            Filters may be combined. Without filters, all recorded projects appear.
            """);
    }
}
