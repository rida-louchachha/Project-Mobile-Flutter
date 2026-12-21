package dao;

import java.util.ArrayList;
import java.util.List;

public class Matiere {
	
	private String codeMatiere;
	private String desgMatiere;
	private double VHMatiere;
	
	List<Student> etds= new ArrayList<Student>();
	
	

	public Matiere() {
		super();
		// TODO Auto-generated constructor stub
	}

	public Matiere(String codeMatiere, String desgMatiere, double vHMatiere) {
		super();
		this.codeMatiere = codeMatiere;
		this.desgMatiere = desgMatiere;
		VHMatiere = vHMatiere;
	}

	public String getCodeMatiere() {
		return codeMatiere;
	}

	public void setCodeMatiere(String codeMatiere) {
		this.codeMatiere = codeMatiere;
	}

	public String getDesgMatiere() {
		return desgMatiere;
	}

	public void setDesgMatiere(String desgMatiere) {
		this.desgMatiere = desgMatiere;
	}

	public double getVHMatiere() {
		return VHMatiere;
	}

	public void setVHMatiere(double vHMatiere) {
		VHMatiere = vHMatiere;
	}

	public List<Student> getEtds() {
		return etds;
	}

	public void setEtds(List<Student> etds) {
		this.etds = etds;
	}

	@Override
	public String toString() {
		return "Matiere [codeMatiere=" + codeMatiere + ", desgMatiere=" + desgMatiere + ", VHMatiere=" + VHMatiere
				+ "]";
	}
	
	
	

}
