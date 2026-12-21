package ws;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import dao.DaoImpl;
import dao.IDao;
import dao.Matiere;
import dao.Note;
import dao.Student;

/**
 * REST facade over the existing {@link DaoImpl}, serving the students of the
 * db_isi_fta database to the ISGA mobile applications.
 *
 * It is written against the plain servlet API rather than JAX-RS so that it
 * runs on Tomcat 10 without pulling in a RESTEasy distribution: the project's
 * original {@code StudentService} targets {@code javax.ws.rs}, which Tomcat 10
 * no longer provides.
 *
 * Routes, all under the {@code /api} servlet mapping:
 *
 * <pre>
 *   GET    /api/etudiants              list every student
 *   GET    /api/etudiants/{id}         one student
 *   POST   /api/etudiants              create
 *   PUT    /api/etudiants/{id}         update
 *   DELETE /api/etudiants/{id}         delete
 *   GET    /api/etudiants/{id}/notes   marks, with the subject of each
 *   GET    /api/etudiants/{id}/moyenne mean of the marks
 *   GET    /api/matieres               every subject
 *   GET    /api/stats                  figures for the class overview
 *   GET    /api/stats/matieres         class average per subject
 * </pre>
 */
@WebServlet(urlPatterns = { "/api/*" })
public class EtudiantApiServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final IDao dao = new DaoImpl();

    // Same database the project's DaoImpl connects to.
    private static final String DB_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DB_URL =
            "jdbc:mysql://localhost:3306/DB_ISI_FTA?useUnicode=true"
          + "&useJDBCCompliantTimezoneShift=true&useLegacyDatetimeCode=false"
          + "&serverTimezone=UTC";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "";

    // -----------------------------------------------------------------------
    // Routing
    // -----------------------------------------------------------------------

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json; charset=UTF-8");
        // The mobile applications may be served from another origin.
        resp.setHeader("Access-Control-Allow-Origin", "*");
        resp.setHeader("Access-Control-Allow-Methods",
                "GET, POST, PUT, DELETE, OPTIONS");
        resp.setHeader("Access-Control-Allow-Headers", "Content-Type");

        if ("OPTIONS".equalsIgnoreCase(req.getMethod())) {
            resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
            return;
        }
        super.service(req, resp);
    }

    /** Splits "/etudiants/3/notes" into ["etudiants", "3", "notes"]. */
    private String[] segments(HttpServletRequest req) {
        String path = req.getPathInfo();
        if (path == null || path.equals("/")) return new String[0];
        String trimmed = path.startsWith("/") ? path.substring(1) : path;
        if (trimmed.endsWith("/")) {
            trimmed = trimmed.substring(0, trimmed.length() - 1);
        }
        if (trimmed.isEmpty()) return new String[0];
        return trimmed.split("/");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String[] parts = segments(req);
        PrintWriter out = resp.getWriter();

        try {
            if (parts.length == 1 && parts[0].equals("matieres")) {
                out.print(matieresToJson(dao.getAllMatieres()));
                return;
            }

            if (parts.length == 1 && parts[0].equals("stats")) {
                out.print(statsToJson());
                return;
            }

            if (parts.length == 2 && parts[0].equals("stats")
                    && parts[1].equals("matieres")) {
                out.print(subjectStatsToJson());
                return;
            }

            if (parts.length == 0 || !parts[0].equals("etudiants")) {
                error(resp, HttpServletResponse.SC_NOT_FOUND, "Unknown route");
                return;
            }

            if (parts.length == 1) {
                out.print(studentsToJson(dao.getAllStudent()));
                return;
            }

            int id = parseId(parts[1]);
            if (id < 0) {
                error(resp, HttpServletResponse.SC_BAD_REQUEST,
                        "The identifier must be a whole number");
                return;
            }

            if (parts.length == 2) {
                Student s = dao.getStudentById(id);
                if (s == null) {
                    error(resp, HttpServletResponse.SC_NOT_FOUND,
                            "No student with id " + id);
                    return;
                }
                out.print(studentToJson(s));
                return;
            }

            if (parts.length == 3 && parts[2].equals("notes")) {
                out.print(notesWithSubjectToJson(id));
                return;
            }

            if (parts.length == 3 && parts[2].equals("moyenne")) {
                out.print(String.valueOf(round2(dao.getMoyenneEtudiant(id))));
                return;
            }

            error(resp, HttpServletResponse.SC_NOT_FOUND, "Unknown route");
        } catch (Exception e) {
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String[] parts = segments(req);
        if (parts.length != 1 || !parts[0].equals("etudiants")) {
            error(resp, HttpServletResponse.SC_NOT_FOUND, "Unknown route");
            return;
        }
        try {
            Map<String, String> body = parseJsonObject(readBody(req));
            Student s = new Student();
            s.setNomStudent(body.getOrDefault("nom", ""));
            s.setPrenomStudent(body.getOrDefault("prenom", ""));
            s.setAdressStudent(body.getOrDefault("adresse", ""));
            s.setTelStudent(body.getOrDefault("telephone", ""));
            dao.AddEtudiant(s);
            resp.setStatus(HttpServletResponse.SC_CREATED);
            resp.getWriter().print(studentsToJson(dao.getAllStudent()));
        } catch (Exception e) {
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    e.getMessage());
        }
    }

    @Override
    protected void doPut(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String[] parts = segments(req);
        if (parts.length != 2 || !parts[0].equals("etudiants")) {
            error(resp, HttpServletResponse.SC_NOT_FOUND, "Unknown route");
            return;
        }
        int id = parseId(parts[1]);
        if (id < 0) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST,
                    "The identifier must be a whole number");
            return;
        }
        try {
            Map<String, String> body = parseJsonObject(readBody(req));
            Student s = new Student();
            s.setIdStudent(id);
            s.setNomStudent(body.getOrDefault("nom", ""));
            s.setPrenomStudent(body.getOrDefault("prenom", ""));
            s.setAdressStudent(body.getOrDefault("adresse", ""));
            s.setTelStudent(body.getOrDefault("telephone", ""));
            dao.UpdateStudent(s);
            resp.getWriter().print(studentsToJson(dao.getAllStudent()));
        } catch (Exception e) {
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    e.getMessage());
        }
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String[] parts = segments(req);
        if (parts.length != 2 || !parts[0].equals("etudiants")) {
            error(resp, HttpServletResponse.SC_NOT_FOUND, "Unknown route");
            return;
        }
        int id = parseId(parts[1]);
        if (id < 0) {
            error(resp, HttpServletResponse.SC_BAD_REQUEST,
                    "The identifier must be a whole number");
            return;
        }
        try {
            Student s = new Student();
            s.setIdStudent(id);
            dao.DeleteStudent(s);
            resp.getWriter().print(studentsToJson(dao.getAllStudent()));
        } catch (Exception e) {
            error(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    e.getMessage());
        }
    }

    // -----------------------------------------------------------------------
    // JSON output
    // -----------------------------------------------------------------------

    private String studentsToJson(List<Student> students) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < students.size(); i++) {
            if (i > 0) sb.append(',');
            sb.append(studentToJson(students.get(i)));
        }
        return sb.append(']').toString();
    }

    private String studentToJson(Student s) {
        StringBuilder sb = new StringBuilder("{");
        sb.append("\"id\":").append(s.getIdStudent()).append(',');
        sb.append("\"nom\":").append(quote(s.getNomStudent())).append(',');
        sb.append("\"prenom\":").append(quote(s.getPrenomStudent())).append(',');
        sb.append("\"adresse\":").append(quote(s.getAdressStudent())).append(',');
        sb.append("\"telephone\":").append(quote(s.getTelStudent()));
        return sb.append('}').toString();
    }

    /**
     * Figures for the class overview: how many students and marks exist, the
     * class average, and how many marks are a pass.
     *
     * Counted in one round trip rather than by asking for every student's
     * average in turn, which would be one request per student.
     */
    private String statsToJson() {
        int students = 0;
        int marks = 0;
        int passed = 0;
        double average = 0;

        try {
            Class.forName(DB_DRIVER);
            try (Connection con =
                         DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {

                try (PreparedStatement ps = con.prepareStatement(
                             "SELECT COUNT(*) FROM ETUDIANTS");
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) students = rs.getInt(1);
                }

                try (PreparedStatement ps = con.prepareStatement(
                             "SELECT COUNT(*) AS total,"
                           + " SUM(CASE WHEN NOTES >= 10 THEN 1 ELSE 0 END) AS passed,"
                           + " AVG(NOTES) AS moyenne"
                           + " FROM NOTES");
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        marks = rs.getInt("total");
                        passed = rs.getInt("passed");
                        average = rs.getDouble("moyenne");
                    }
                }
            }
        } catch (Exception e) {
            // An unreadable summary must not take the whole request down.
            return "{\"etudiants\":0,\"notes\":0,\"moyenneClasse\":0,"
                 + "\"admis\":0,\"ajournes\":0}";
        }

        StringBuilder sb = new StringBuilder("{");
        sb.append("\"etudiants\":").append(students).append(',');
        sb.append("\"notes\":").append(marks).append(',');
        sb.append("\"moyenneClasse\":").append(round2(average)).append(',');
        sb.append("\"admis\":").append(passed).append(',');
        sb.append("\"ajournes\":").append(marks - passed);
        return sb.append('}').toString();
    }

    /**
     * The class average for each subject, with how many marks it rests on.
     *
     * A LEFT JOIN rather than an inner one, so a subject nobody has been
     * graded in still appears, with a count of zero, instead of silently
     * vanishing from the comparison.
     */
    private String subjectStatsToJson() {
        StringBuilder sb = new StringBuilder("[");
        String sql = "SELECT m.CODE_MATIERE, m.DESG_MATIERE, m.VH_MATIERE,"
                   + " COUNT(n.NOTES) AS nb, AVG(n.NOTES) AS moyenne"
                   + " FROM MATIERE m"
                   + " LEFT JOIN NOTES n ON n.CODE_MATIERE = m.CODE_MATIERE"
                   + " GROUP BY m.CODE_MATIERE, m.DESG_MATIERE, m.VH_MATIERE"
                   + " ORDER BY m.CODE_MATIERE";
        try {
            Class.forName(DB_DRIVER);
            try (Connection con =
                         DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                 PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) sb.append(',');
                    first = false;
                    sb.append('{');
                    sb.append("\"code\":")
                      .append(quote(rs.getString("CODE_MATIERE"))).append(',');
                    sb.append("\"designation\":")
                      .append(quote(rs.getString("DESG_MATIERE"))).append(',');
                    sb.append("\"volumeHoraire\":")
                      .append(rs.getDouble("VH_MATIERE")).append(',');
                    sb.append("\"nombreNotes\":")
                      .append(rs.getInt("nb")).append(',');
                    sb.append("\"moyenne\":")
                      .append(round2(rs.getDouble("moyenne")));
                    sb.append('}');
                }
            }
        } catch (Exception e) {
            return "[]";
        }
        return sb.append(']').toString();
    }

    private String matieresToJson(List<Matiere> matieres) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < matieres.size(); i++) {
            Matiere m = matieres.get(i);
            if (i > 0) sb.append(',');
            sb.append('{');
            sb.append("\"code\":").append(quote(m.getCodeMatiere())).append(',');
            sb.append("\"designation\":").append(quote(m.getDesgMatiere()))
              .append(',');
            sb.append("\"volumeHoraire\":").append(m.getVHMatiere());
            sb.append('}');
        }
        return sb.append(']').toString();
    }

    /**
     * The marks of one student together with the subject each belongs to.
     *
     * {@code DaoImpl.getNotesByStudent} reads only the mark itself and leaves
     * the subject unset, so the join is done here rather than by changing the
     * DAO, which the rest of the coursework depends on.
     */
    private String notesWithSubjectToJson(int idStudent) {
        StringBuilder sb = new StringBuilder("[");
        String sql = "SELECT n.CODE_MATIERE, n.NOTES, m.DESG_MATIERE, m.VH_MATIERE"
                   + " FROM NOTES n"
                   + " LEFT JOIN MATIERE m ON m.CODE_MATIERE = n.CODE_MATIERE"
                   + " WHERE n.ID_ETUDIANT = ?";
        try {
            Class.forName(DB_DRIVER);
            try (Connection con =
                         DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idStudent);
                try (ResultSet rs = ps.executeQuery()) {
                    boolean first = true;
                    while (rs.next()) {
                        if (!first) sb.append(',');
                        first = false;
                        sb.append('{');
                        sb.append("\"code\":")
                          .append(quote(rs.getString("CODE_MATIERE")))
                          .append(',');
                        sb.append("\"designation\":")
                          .append(quote(rs.getString("DESG_MATIERE")))
                          .append(',');
                        sb.append("\"volumeHoraire\":")
                          .append(rs.getDouble("VH_MATIERE")).append(',');
                        sb.append("\"note\":").append(rs.getDouble("NOTES"));
                        sb.append('}');
                    }
                }
            }
        } catch (Exception e) {
            // An unreadable mark list must not take the whole request down.
            return "[]";
        }
        return sb.append(']').toString();
    }

    private String notesToJson(List<Note> notes) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < notes.size(); i++) {
            Note n = notes.get(i);
            if (i > 0) sb.append(',');
            Matiere m = n.getMatiere();
            sb.append('{');
            sb.append("\"code\":")
              .append(quote(m == null ? "" : m.getCodeMatiere())).append(',');
            sb.append("\"designation\":")
              .append(quote(m == null ? "" : m.getDesgMatiere())).append(',');
            sb.append("\"volumeHoraire\":")
              .append(m == null ? 0 : m.getVHMatiere()).append(',');
            sb.append("\"note\":").append(n.getNote());
            sb.append('}');
        }
        return sb.append(']').toString();
    }

    /** Minimal JSON string escaping: quotes, backslashes and control chars. */
    private String quote(String raw) {
        if (raw == null) return "\"\"";
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < raw.length(); i++) {
            char c = raw.charAt(i);
            switch (c) {
                case '"':  sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n");  break;
                case '\r': sb.append("\\r");  break;
                case '\t': sb.append("\\t");  break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.append('"').toString();
    }

    private void error(HttpServletResponse resp, int status, String message)
            throws IOException {
        resp.setStatus(status);
        resp.getWriter().print("{\"error\":" + quote(message) + "}");
    }

    // -----------------------------------------------------------------------
    // JSON input
    // -----------------------------------------------------------------------

    private String readBody(HttpServletRequest req) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
        }
        return sb.toString();
    }

    /**
     * Reads a flat JSON object into a map of strings. The payloads this API
     * accepts have no nesting and no arrays, so a full parser would be more
     * machinery than the job needs; numbers and booleans are kept as text and
     * converted by the caller.
     */
    private Map<String, String> parseJsonObject(String json) {
        Map<String, String> out = new LinkedHashMap<>();
        if (json == null) return out;

        List<String> tokens = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean inString = false;
        boolean escaped = false;

        for (int i = 0; i < json.length(); i++) {
            char c = json.charAt(i);
            if (escaped) {
                switch (c) {
                    case 'n': current.append('\n'); break;
                    case 'r': current.append('\r'); break;
                    case 't': current.append('\t'); break;
                    default:  current.append(c);
                }
                escaped = false;
                continue;
            }
            if (c == '\\' && inString) { escaped = true; continue; }
            if (c == '"') { inString = !inString; continue; }
            if (!inString && (c == '{' || c == '}')) continue;
            if (!inString && (c == ',' || c == ':')) {
                tokens.add(current.toString().trim());
                current.setLength(0);
                continue;
            }
            current.append(c);
        }
        tokens.add(current.toString().trim());

        for (int i = 0; i + 1 < tokens.size(); i += 2) {
            String key = tokens.get(i);
            String value = tokens.get(i + 1);
            if (key.isEmpty()) continue;
            out.put(key, "null".equals(value) ? "" : value);
        }
        return out;
    }

    private int parseId(String raw) {
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private double round2(double value) {
        return Math.round(value * 100.0) / 100.0;
    }
}
