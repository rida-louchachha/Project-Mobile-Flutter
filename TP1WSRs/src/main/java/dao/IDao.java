package dao;

import java.util.List;

public interface IDao {

    // Étudiants
    public void AddEtudiant(Student std);

    public void DeleteStudent(Student std);

    public void UpdateStudent(Student std);

    public Student getStudentById(int idStudent);

    public List<Student> getAllStudent();

    // Matières
    public void AddMatiere(Matiere m);

    // Notes
    public void AddNote(int idStudent, String codeMatiere, double note);

    public void updateNote(int idStudent, String codeMatiere, double newNote);

    public List<Note> getNotesByStudent(int idStudent);

    public List<Note> getBulletinEtudiant(int idStudent);

    public double getMoyenneEtudiant(int idStudent);

    public double getMoyenneClasse();

    public void deleteNote(int idEtudiant, String codeMatiere);

    public List<Matiere> getAllMatieres();
}