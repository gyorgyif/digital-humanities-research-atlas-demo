package io.github.gyorgyif.dhatlas;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class AtlasSnapshotWriterTest {
    @TempDir
    Path temporaryDirectory;

    private static final LocalDate DATE = LocalDate.of(2026, 12, 28);

    @Test
    void writesVersionedUtf8Snapshot() throws Exception {
        Path output = temporaryDirectory.resolve("data/atlas-data.json");
        AtlasSnapshotWriter.writeSnapshot(output, List.of(
                new AtlasSnapshotWriter.ExportRow("schrank-ii", "{\"id\": \"schrank-ii\", \"title\": \"Musik – Dresden\"}"),
                new AtlasSnapshotWriter.ExportRow("scriptott", "{\"id\": \"scriptott\"}")
        ), DATE);
        String snapshot = Files.readString(output);
        assertTrue(snapshot.contains("\"schemaVersion\": 1"));
        assertTrue(snapshot.contains("\"exportedOn\": \"2026-12-28\""));
        assertTrue(snapshot.contains("Musik – Dresden"));
        assertTrue(snapshot.contains("\"id\": \"scriptott\""));
    }

    @Test
    void refusesMissingRecordWithoutReplacingExistingSnapshot() throws Exception {
        Path output = temporaryDirectory.resolve("atlas-data.json");
        Files.writeString(output, "previous snapshot");
        assertThrows(IllegalStateException.class, () -> AtlasSnapshotWriter.writeSnapshot(output, List.of(
                new AtlasSnapshotWriter.ExportRow("missing", null)
        ), DATE));
        assertEquals("previous snapshot", Files.readString(output));
    }

    @Test
    void refusesDuplicateSlugAndEmptyExport() {
        Path output = temporaryDirectory.resolve("atlas-data.json");
        var row = new AtlasSnapshotWriter.ExportRow("scriptott", "{}");
        assertThrows(IllegalStateException.class, () ->
                AtlasSnapshotWriter.writeSnapshot(output, List.of(row, row), DATE));
        assertThrows(IllegalStateException.class, () ->
                AtlasSnapshotWriter.writeSnapshot(output, List.of(), DATE));
        assertFalse(Files.exists(output));
    }
}
