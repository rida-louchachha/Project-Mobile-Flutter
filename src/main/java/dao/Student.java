package dao;

import java.util.ArrayList;
import java.util.List;

public class Student {
	
	private int idStudent;
	private String nomStudent, prenomStudent, adressStudent, telStudent;
	private List<Matiere> matieres = new ArrayList<Matiere>();
	
	public Student() {

	}

	public Student(String nomStudent, String prenomStudent, String adressStudent, String telStudent) {
		this.nomStudent = nomStudent;
		this.prenomStudent = prenomStudent;
		this.adressStudent = adressStudent;
		this.telStudent = telStudent;
	}
	

	public int getIdStudent() {
		return idStudent;
	}

	public void setIdStudent(int idStudent) {
		this.idStudent = idStudent;
	}

	public String getNomStudent() {
		return nomStudent;
	}

	public void setNomStudent(String nomStudent) {
		this.nomStudent = nomStudent;
	}

	public String getPrenomStudent() {
		return prenomStudent;
	}

	public void setPrenomStudent(String prenomStudent) {
		this.prenomStudent = prenomStudent;
	}

	public String getAdressStudent() {
		return adressStudent;
	}

	public void setAdressStudent(String adressStudent) {
		this.adressStudent = adressStudent;
	}

	public String getTelStudent() {
		return telStudent;
	}

	public void setTelStudent(String telStudent) {
		this.telStudent = telStudent;
	}

	public List<Matiere> getMatieres() {
		return matieres;
	}

	public void setMatieres(List<Matiere> matieres) {
		this.matieres = matieres;
	}

	@Override
	public String toString() {
		return "Student [idStudent=" + idStudent + ", nomStudent=" + nomStudent + ", prenomStudent=" + prenomStudent
				+ ", adressStudent=" + adressStudent + ", telStudent=" + telStudent + "]";
	}
	
	
	


}
