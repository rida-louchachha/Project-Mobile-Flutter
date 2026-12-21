package dao;

public class Note {
	
	private Student student;
	private Matiere matiere;
	
	private double note;

	public Note(Student student, Matiere matiere, double note) {
		super();
		this.student = student;
		this.matiere = matiere;
		this.note = note;
	}

	public Note() {
		super();
		// TODO Auto-generated constructor stub
	}

	public Student getStudent() {
		return student;
	}

	public void setStudent(Student student) {
		this.student = student;
	}

	public Matiere getMatiere() {
		return matiere;
	}

	public void setMatiere(Matiere matiere) {
		this.matiere = matiere;
	}

	public double getNote() {
		return note;
	}

	public void setNote(double note) {
		this.note = note;
	}
	
	

}
