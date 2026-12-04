package edu.mcw.scge.controller;

import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Saves answers to the welcome popup (welcomeSurvey.jsp), which asks first-time visitors who they
 * are because our funders ask who uses the SCGE Platform. Each answer is appended to a CSV file:
 * date/time, answer, optional description for "Other". No personal information is stored.
 * The file is /data/scge/poll/visitor-types.csv, or scge.visitor-types-file in
 * application.properties. Tomcat must be able to write to /data/scge/poll.
 */
@RestController
@RequestMapping("/public/visitor-type")
public class VisitorTypeController {
    private static final Logger LOG = Logger.getLogger(VisitorTypeController.class.getName());
    private static final Set<String> ANSWERS = Set.of("researcher", "clinician", "patient_caregiver", "other", "skipped");
    private static final int MAX_OTHER_LENGTH = 100;
    private static final String DEFAULT_FILE = "/data/scge/poll/visitor-types.csv";
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    // One answer per browser session, so repeated requests can't fill the file
    private static final String RECORDED = "visitor_type_recorded";

    @Autowired
    private Environment env;

    @PostMapping
    public ResponseEntity<Void> record(@RequestParam("answer") String answer,
                                       @RequestParam(value = "other", required = false) String other,
                                       HttpSession session) {
        if (!ANSWERS.contains(answer)) {
            return ResponseEntity.badRequest().build();
        }
        if (session.getAttribute(RECORDED) != null) {
            return ResponseEntity.noContent().build();
        }
        session.setAttribute(RECORDED, Boolean.TRUE);

        String description = "other".equals(answer) && other != null ? other : "";
        String line = String.join(",", LocalDateTime.now().format(TIME), answer, csv(description)) + "\n";
        try {
            append(file(), line);
        } catch (IOException e) {
            LOG.log(Level.SEVERE, "Could not save welcome popup answer to " + file(), e);
            return ResponseEntity.internalServerError().build();
        }
        return ResponseEntity.noContent().build();
    }

    private Path file() {
        String configured = env.getProperty("scge.visitor-types-file", "").trim();
        return Path.of(configured.isEmpty() ? DEFAULT_FILE : configured);
    }

    private static synchronized void append(Path file, String line) throws IOException {
        if (file.getParent() != null) {
            Files.createDirectories(file.getParent());
        }
        if (!Files.exists(file)) {
            Files.writeString(file, "date_time,answer,other_description\n", StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        }
        Files.writeString(file, line, StandardCharsets.UTF_8, StandardOpenOption.CREATE, StandardOpenOption.APPEND);
    }

    /**
     * A CSV field: one line, at most 100 characters, quoted when needed, and not starting with a
     * character Excel would treat as a formula.
     */
    private static String csv(String value) {
        String text = value.replaceAll("[\\r\\n\\t]+", " ").trim();
        if (text.length() > MAX_OTHER_LENGTH) {
            text = text.substring(0, MAX_OTHER_LENGTH);
        }
        if (!text.isEmpty() && "=+-@".indexOf(text.charAt(0)) >= 0) {
            text = "'" + text;
        }
        if (text.contains(",") || text.contains("\"")) {
            text = "\"" + text.replace("\"", "\"\"") + "\"";
        }
        return text;
    }
}
