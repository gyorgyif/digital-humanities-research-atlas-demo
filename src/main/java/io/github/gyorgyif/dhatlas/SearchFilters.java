package io.github.gyorgyif.dhatlas;

import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

/** Command-line filters. Years refer to project starts, not historical sources. */
record SearchFilters(String country, String method, Integer from, Integer to) {

    static SearchFilters parse(String... args) {
        String country = null;
        String method = null;
        Integer from = null;
        Integer to = null;
        Set<String> seen = new HashSet<>();

        for (String arg : args) {
            String[] parts = arg.split("=", 2);
            if (parts.length != 2 || parts[1].isBlank()) {
                throw new IllegalArgumentException("Expected --option=value: " + arg);
            }
            if (!seen.add(parts[0])) {
                throw new IllegalArgumentException("Duplicate option: " + parts[0]);
            }
            String value = parts[1].strip().toUpperCase(Locale.ROOT);
            switch (parts[0]) {
                case "--country" -> {
                    if (!value.matches("[A-Z]{2}")) {
                        throw new IllegalArgumentException("Use a two-letter country code.");
                    }
                    country = value;
                }
                case "--method" -> {
                    if (!value.matches("[A-Z0-9_-]{1,50}")) {
                        throw new IllegalArgumentException("Invalid method code.");
                    }
                    method = value;
                }
                case "--from" -> from = parseYear(value);
                case "--to" -> to = parseYear(value);
                default -> throw new IllegalArgumentException("Unknown option: " + parts[0]);
            }
        }
        if (from != null && to != null && from > to) {
            throw new IllegalArgumentException("--from must not be greater than --to.");
        }
        return new SearchFilters(country, method, from, to);
    }

    private static int parseYear(String value) {
        if (!value.matches("[0-9]{1,4}")) {
            throw new IllegalArgumentException("Enter a year between 1 and 9999.");
        }
        int year = Integer.parseInt(value);
        if (year < 1) {
            throw new IllegalArgumentException("Enter a year between 1 and 9999.");
        }
        return year;
    }
}
