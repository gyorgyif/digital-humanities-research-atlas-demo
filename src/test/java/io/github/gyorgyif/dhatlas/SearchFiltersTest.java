package io.github.gyorgyif.dhatlas;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class SearchFiltersTest {
    @Test
    void noFilters() {
        assertEquals(new SearchFilters(null, null, null, null), SearchFilters.parse());
    }

    @Test
    void combinedFilters() {
        assertEquals(new SearchFilters("DE", "HTR", 2000, 2019),
                SearchFilters.parse("--country=de", "--method=htr", "--from=2000", "--to=2019"));
    }

    @Test
    void rejectsInvalidInput() {
        assertThrows(IllegalArgumentException.class, () -> SearchFilters.parse("--country=Deutschland"));
        assertThrows(IllegalArgumentException.class, () -> SearchFilters.parse("--from=2030", "--to=2000"));
        assertThrows(IllegalArgumentException.class, () -> SearchFilters.parse("--from=abc"));
        assertThrows(IllegalArgumentException.class, () -> SearchFilters.parse("--method="));
        assertThrows(IllegalArgumentException.class, () -> SearchFilters.parse("--unknown=1"));
        assertThrows(IllegalArgumentException.class, () -> SearchFilters.parse("--country=DE", "--country=TR"));
    }
}
