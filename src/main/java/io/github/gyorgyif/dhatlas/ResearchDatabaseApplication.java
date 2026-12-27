package io.github.gyorgyif.dhatlas;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootApplication
public class ResearchDatabaseApplication {

    public static void main(String[] args) {
        SpringApplication.run(ResearchDatabaseApplication.class, args);
    }

    @Bean
    CommandLineRunner checkDatabase(JdbcTemplate jdbc) {
        return args -> {
            String database = jdbc.queryForObject("SELECT current_database()", String.class);
            String user = jdbc.queryForObject("SELECT current_user", String.class);
            Long projectCount = jdbc.queryForObject("SELECT COUNT(*) FROM projects", Long.class);

            System.out.printf("%nConnected to database: %s%n", database);
            System.out.printf("Database user: %s%n", user);
            System.out.printf("Research projects: %d%n%n", projectCount);
        };
    }
}
