package testsmell;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import thresholds.DefaultThresholds;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;

class TestSmellDetectorTest {

    @TempDir
    Path tempDir;

    @Test
    void emptyCompilationUnitHasNoTestMethodsAndDoesNotFail() throws Exception {
        File testSource = tempDir.resolve("package-info.java").toFile();
        Files.write(testSource.toPath(), "package example;".getBytes());
        TestSmellDetector detector = new TestSmellDetector(new DefaultThresholds());
        TestFile testFile = new TestFile("example", testSource.getAbsolutePath(), "");

        detector.detectSmells(testFile);

        assertEquals(0, testFile.getNumberOfTestMethods());
        assertEquals(detector.getTestSmellNames().size(), testFile.getTestSmells().size());
    }
}
