package dao;

import java.util.List;

public class TestDao {
	
	static Student std;

	public static void main(String[] args) {
		DaoImpl d= new DaoImpl();
//		std= new Student("BASMA", "Basma", "AAAAA", "01236654");
//		d.AddEtudiant(std);
//		d.AddMatiere(new Matiere("M2", "Dev Mobile1", 18.0));
		
//		d.AddNote(1,"M1" ,18.0 );
//		d.AddNote(4,"M1" ,28.0 );
		
//		List<Student> etds= d.getAllStudent();
//		for(Student et:etds) {
//			System.out.println(et);
//		}
		
	//	etds.forEach(et -> {System.out.println(et);} );
		
		Student etd= d.getStudentById(1);
		System.out.println(etd);
		
	}

}
