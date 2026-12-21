package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DaoImpl implements IDao {

    private final String s1 = "com.mysql.cj.jdbc.Driver";
    private final String s2 = "jdbc:mysql://localhost:3306/DB_ISI_FTA?useUnicode=true&useJDBCCompliantTimezoneShift=true&useLegacyDatetimeCode=false&serverTimezone=UTC";
    private final String s3 = "root";
    private final String s4 = "";

    // -------- Étudiants --------

    @Override
    public void AddEtudiant(Student std) {
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO ETUDIANTS (NOM_ETUDIANT, PRENOM_ETUDIANT, ADRESSE_ETUDIANT, TEL_ETUDIANT) VALUES (?, ?, ?, ?)");
            ps.setString(1, std.getNomStudent());
            ps.setString(2, std.getPrenomStudent());
            ps.setString(3, std.getAdressStudent());
            ps.setString(4, std.getTelStudent());
            ps.executeUpdate();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public void DeleteStudent(Student std) {
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("DELETE FROM ETUDIANTS WHERE ID_ETUDIANT = ?");
            ps.setInt(1, std.getIdStudent());
            ps.executeUpdate();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public void UpdateStudent(Student std) {
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement(
                    "UPDATE ETUDIANTS SET NOM_ETUDIANT = ?, PRENOM_ETUDIANT = ?, ADRESSE_ETUDIANT = ?, TEL_ETUDIANT = ? WHERE ID_ETUDIANT = ?");
            ps.setString(1, std.getNomStudent());
            ps.setString(2, std.getPrenomStudent());
            ps.setString(3, std.getAdressStudent());
            ps.setString(4, std.getTelStudent());
            ps.setInt(5, std.getIdStudent());
            ps.executeUpdate();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public Student getStudentById(int idStudent) {
        Student etd = new Student();
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("SELECT * FROM ETUDIANTS WHERE ID_ETUDIANT = ?");
            ps.setInt(1, idStudent);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                etd.setIdStudent(rs.getInt("ID_ETUDIANT"));
                etd.setNomStudent(rs.getString("NOM_ETUDIANT"));
                etd.setPrenomStudent(rs.getString("PRENOM_ETUDIANT"));
                etd.setAdressStudent(rs.getString("ADRESSE_ETUDIANT"));
                etd.setTelStudent(rs.getString("TEL_ETUDIANT"));
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return etd;
    }

    @Override
    public List<Student> getAllStudent() {
        List<Student> stds = new ArrayList<>();
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("SELECT * FROM ETUDIANTS");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Student etd = new Student();
                etd.setIdStudent(rs.getInt("ID_ETUDIANT"));
                etd.setNomStudent(rs.getString("NOM_ETUDIANT"));
                etd.setPrenomStudent(rs.getString("PRENOM_ETUDIANT"));
                etd.setAdressStudent(rs.getString("ADRESSE_ETUDIANT"));
                etd.setTelStudent(rs.getString("TEL_ETUDIANT"));
                stds.add(etd);
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return stds;
    }

    // -------- Matières --------

    @Override
    public void AddMatiere(Matiere m) {
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO MATIERE(CODE_MATIERE, DESG_MATIERE, VH_MATIERE) VALUES (?, ?, ?)");
            ps.setString(1, m.getCodeMatiere());
            ps.setString(2, m.getDesgMatiere());
            ps.setDouble(3, m.getVHMatiere());
            ps.executeUpdate();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // -------- Notes --------

    @Override
    public void AddNote(int idStudent, String codeMatiere, double note) {
        try {
            Connection con = DriverManager.getConnection(s2, s3, s4);
            
            // Vérifier si la note existe déjà
            PreparedStatement check = con.prepareStatement(
                "SELECT COUNT(*) FROM NOTES WHERE ID_ETUDIANT = ? AND CODE_MATIERE = ?");
            check.setInt(1, idStudent);
            check.setString(2, codeMatiere);
            ResultSet rs = check.executeQuery();
            
            if (rs.next() && rs.getInt(1) > 0) {
                throw new SQLException("Note déjà existante pour cette matière");
            }
            
            // Si n'existe pas, ajouter
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO NOTES(ID_ETUDIANT, CODE_MATIERE, NOTES) VALUES (?, ?, ?)");
            ps.setInt(1, idStudent);
            ps.setString(2, codeMatiere);
            ps.setDouble(3, note);
            ps.executeUpdate();
            
            con.close();
        } catch (SQLException e) {
            throw new RuntimeException("Erreur lors de l'ajout de la note: " + e.getMessage());
        }
    }

    @Override
    public void updateNote(int idStudent, String codeMatiere, double newNote) {
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("UPDATE NOTES SET NOTES = ? WHERE ID_ETUDIANT = ? AND CODE_MATIERE = ?");
            ps.setDouble(1, newNote);
            ps.setInt(2, idStudent);
            ps.setString(3, codeMatiere);
            ps.executeUpdate();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Note> getNotesByStudent(int idStudent) {
        List<Note> notes = new ArrayList<>();
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("SELECT * FROM NOTES WHERE ID_ETUDIANT = ?");
            ps.setInt(1, idStudent);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Note note = new Note();
                note.setNote(rs.getDouble("NOTES"));
                notes.add(note);
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return notes;
    }

    @Override
    public List<Note> getBulletinEtudiant(int idStudent) {
        List<Note> notes = new ArrayList<>();
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement(
                    "SELECT n.NOTES, m.DESG_MATIERE, m.CODE_MATIERE FROM NOTES n JOIN MATIERE m ON n.CODE_MATIERE = m.CODE_MATIERE WHERE n.ID_ETUDIANT = ?");
            ps.setInt(1, idStudent);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Note note = new Note();
                Matiere mat = new Matiere();
                mat.setDesgMatiere(rs.getString("DESG_MATIERE"));
                mat.setCodeMatiere(rs.getString("CODE_MATIERE")); // Fetch CODE_MATIERE
                note.setNote(rs.getDouble("NOTES"));
                note.setMatiere(mat);
                notes.add(note);
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return notes;
    }

    @Override
    public double getMoyenneEtudiant(int idStudent) {
        double moyenne = 0;
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("SELECT AVG(NOTES) as moyenne FROM NOTES WHERE ID_ETUDIANT = ?");
            ps.setInt(1, idStudent);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                moyenne = rs.getDouble("moyenne");
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return moyenne;
    }

    @Override
    public double getMoyenneClasse() {
        double moyenne = 0.0;
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("SELECT AVG(NOTES) as moyenne FROM NOTES");
            ResultSet rs = ps.executeQuery();
            ResultSet rs2 = ps.executeQuery();
            if (rs2.next()) {
                moyenne = rs2.getDouble("moyenne");
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return moyenne;
    }

    @Override
    public void deleteNote(int idEtudiant, String codeMatiere) {
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("DELETE FROM NOTES WHERE ID_ETUDIANT = ? AND CODE_MATIERE = ?");
            ps.setInt(1, idEtudiant);
            ps.setString(2, codeMatiere);
            ps.executeUpdate();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Matiere> getAllMatieres() {
        List<Matiere> matieres = new ArrayList<>();
        try {
            Class.forName(s1);
            Connection con = DriverManager.getConnection(s2, s3, s4);
            PreparedStatement ps = con.prepareStatement("SELECT * FROM MATIERE");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Matiere matiere = new Matiere();
                matiere.setCodeMatiere(rs.getString("CODE_MATIERE"));
                matiere.setDesgMatiere(rs.getString("DESG_MATIERE"));
                matiere.setVHMatiere(rs.getDouble("VH_MATIERE"));
                matieres.add(matiere);
            }
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return matieres;
    }
}