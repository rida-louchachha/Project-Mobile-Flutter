package ws;

import java.util.List;
import fr.example.clientgen.Student;
import fr.example.clientgen.StudentWS;
import fr.example.clientgen.StudentWSService;

public class DemoWsSoap {

	public static void main(String[] args) {
		// Connexion au service SOAP
		StudentWSService service = new StudentWSService();
		StudentWS port = service.getStudentWSPort();

		// 1. getAllStudents - Récupérer tous les étudiants
		System.out.println("=== 1. getAllStudents ===");
		List<Student> etudiants = port.getAllStudents();
		for (Student s : etudiants) {
			System.out.println("ID: " + s.getIdStudent() + " | Nom: " + s.getNomStudent() +
					" | Prenom: " + s.getPrenomStudent() + " | Adresse: " + s.getAdressStudent() +
					" | Tel: " + s.getTelStudent());
		}

		// 2. getStudentById - Récupérer un étudiant par ID
		System.out.println("\n=== 2. getStudentById(1) ===");
		Student etudiant = port.getStudentById(1);
		System.out.println("ID: " + etudiant.getIdStudent() + " | Nom: " + etudiant.getNomStudent() +
				" | Prenom: " + etudiant.getPrenomStudent() + " | Adresse: " + etudiant.getAdressStudent() +
				" | Tel: " + etudiant.getTelStudent());

		// 3. addStudent - Ajouter un étudiant
		System.out.println("\n=== 3. addStudent ===");
		String nom = "TEST";
		String prenom = "User";
		String adresse = "Adresse Test";
		String tel = "0600000000";
		System.out.println("Nom: " + nom + " | Prenom: " + prenom + " | Adresse: " + adresse + " | Tel: " + tel);
		port.addStudent(nom, prenom, adresse, tel);
		System.out.println("Etudiant ajouté !");

		// 4. updateStudent - Modifier un étudiant
		System.out.println("\n=== 4. updateStudent(3) ===");
		int idModif = 3;

		// Afficher AVANT modification
		Student avant = port.getStudentById(idModif);
		System.out.println("AVANT: ID: " + avant.getIdStudent() + " | Nom: " + avant.getNomStudent() +
				" | Prenom: " + avant.getPrenomStudent() + " | Adresse: " + avant.getAdressStudent() +
				" | Tel: " + avant.getTelStudent());

		// Modifier avec des nouvelles valeurs
		String nomModif = "NOUVEAU";
		String prenomModif = "Marouane";
		String adresseModif = "Nouvelle Adresse 2026";
		String telModif = "0699999999";
		port.updateStudent(idModif, nomModif, prenomModif, adresseModif, telModif);

		// Afficher APRES modification
		Student apres = port.getStudentById(idModif);
		System.out.println("APRES: ID: " + apres.getIdStudent() + " | Nom: " + apres.getNomStudent() +
				" | Prenom: " + apres.getPrenomStudent() + " | Adresse: " + apres.getAdressStudent() +
				" | Tel: " + apres.getTelStudent());
		System.out.println("Etudiant modifié !");

//		// 5. deleteStudent - Supprimer le dernier étudiant ajouté
//		System.out.println("\n=== 5. deleteStudent ===");
//		List<Student> liste = port.getAllStudents();
//		Student dernierEtudiant = liste.get(liste.size() - 1);
//		System.out.println("ID: " + dernierEtudiant.getIdStudent() + " | Nom: " + dernierEtudiant.getNomStudent() +
//				" | Prenom: " + dernierEtudiant.getPrenomStudent() + " | Adresse: " + dernierEtudiant.getAdressStudent() +
//				" | Tel: " + dernierEtudiant.getTelStudent());
//		port.deleteStudent(dernierEtudiant.getIdStudent());
//		System.out.println("Etudiant supprimé !");

		// Afficher la liste finale
		System.out.println("\n=== Liste finale ===");
		for (Student s : port.getAllStudents()) {
			System.out.println("ID: " + s.getIdStudent() + " | Nom: " + s.getNomStudent() +
					" | Prenom: " + s.getPrenomStudent() + " | Adresse: " + s.getAdressStudent() +
					" | Tel: " + s.getTelStudent());
		}
	}
}