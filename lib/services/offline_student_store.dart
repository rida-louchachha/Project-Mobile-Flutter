import '../models/student_model.dart';

/// In-memory stand-in for the gestion-etudiants microservice.
///
/// Seeded from the Bruno collection at
/// `ISGA Bruno MicroService/gestion-etudiants`, so the data shown here is the
/// same vocabulary the real API serves: the same filieres (GI, GM), classes
/// (GI1, GM1), matieres (ALGO, JAVA) and the two etudiants its requests send.
///
/// It only takes over when the API cannot be reached, so the Students screens
/// stay usable — list, search, add, edit, delete, notes, moyenne and decision
/// all behave as they would against the real gateway. As soon as the backend
/// answers on port 8080 again, every call goes back to it and this store is
/// bypassed entirely.
class OfflineStudentStore {
  OfflineStudentStore._();

  static final OfflineStudentStore instance = OfflineStudentStore._();

  bool _seeded = false;

  final List<Student> _students = [];
  final Map<int, List<StudentNote>> _notes = {};

  int _nextId = 1;

  // --- Reference data, straight from the Bruno collection -------------------

  /// `01 - Filieres`: code -> libelle.
  static const Map<String, String> filieres = {
    'GI': 'Génie Informatique',
    'GM': 'Génie Mécanique',
  };

  /// `03 - Matieres`: code -> (libelle, coefficient).
  static const Map<String, ({String libelle, int coefficient})> matieres = {
    'ALGO': (libelle: 'Algorithmique', coefficient: 4),
    'JAVA': (libelle: 'Programmation Java avancée', coefficient: 4),
    'BD': (libelle: 'Bases de données', coefficient: 3),
    'WEB': (libelle: 'Développement Web', coefficient: 3),
    'MATH': (libelle: 'Mathématiques appliquées', coefficient: 2),
  };

  /// `05 - Inscriptions`.
  static const String anneeUniversitaire = '2025-2026';

  void _seed() {
    if (_seeded) return;
    _seeded = true;

    // The two etudiants the Bruno requests actually send, kept verbatim.
    _add(
      Student(
        cne: 'CNE001',
        nom: 'MENGAD',
        prenom: 'Ayoub',
        email: 'ayoub.mengad@gmail.com',
        dateNaissance: '1990-06-16',
        statut: 'INSCRIT',
      ),
      const [
        ('ALGO', 15.0),
        ('JAVA', 18.5),
        ('BD', 13.0),
        ('WEB', 16.0),
      ],
    );
    _add(
      Student(
        cne: 'CNE9999999',
        nom: 'Test bien',
        prenom: 'Bruno',
        email: 'bruno@test.com',
        dateNaissance: '2003-04-15',
        statut: 'INSCRIT',
      ),
      const [
        ('ALGO', 12.5),
        ('JAVA', 11.0),
        ('MATH', 14.0),
      ],
    );

    // A few more rows in the same shape, so the list, search and the CRUD
    // screens have something to work with during a demo.
    _add(
      Student(
        cne: 'CNE002',
        nom: 'LOUCHACHHA',
        prenom: 'Rida',
        email: 'rida.louchachha@isga.ma',
        dateNaissance: '2003-01-12',
        statut: 'INSCRIT',
      ),
      const [
        ('ALGO', 17.0),
        ('JAVA', 18.0),
        ('BD', 15.5),
        ('WEB', 16.5),
        ('MATH', 14.5),
      ],
    );
    _add(
      Student(
        cne: 'CNE003',
        nom: 'BENNANI',
        prenom: 'Salma',
        email: 'salma.bennani@isga.ma',
        dateNaissance: '2002-11-03',
        statut: 'INSCRIT',
      ),
      const [
        ('ALGO', 16.0),
        ('JAVA', 14.0),
        ('BD', 17.5),
      ],
    );
    _add(
      Student(
        cne: 'CNE004',
        nom: 'EL AMRANI',
        prenom: 'Youssef',
        email: 'youssef.elamrani@isga.ma',
        dateNaissance: '2003-07-21',
        statut: 'SUSPENDU',
      ),
      const [
        ('ALGO', 9.5),
        ('JAVA', 8.0),
        ('MATH', 11.0),
      ],
    );
    _add(
      Student(
        cne: 'CNE005',
        nom: 'TAZI',
        prenom: 'Imane',
        email: 'imane.tazi@isga.ma',
        dateNaissance: '2004-02-28',
        statut: 'INSCRIT',
      ),
      const [
        ('WEB', 19.0),
        ('BD', 18.0),
        ('ALGO', 17.5),
      ],
    );
    _add(
      Student(
        cne: 'CNE006',
        nom: 'OUALI',
        prenom: 'Mehdi',
        email: 'mehdi.ouali@isga.ma',
        dateNaissance: '2002-05-09',
        statut: 'DIPLOME',
      ),
      const [
        ('ALGO', 13.5),
        ('JAVA', 15.0),
        ('WEB', 12.0),
        ('MATH', 13.0),
      ],
    );
  }

  void _add(Student student, List<(String, double)> notes) {
    final id = _nextId++;
    _students.add(student.copyWith(id: id));
    _notes[id] = notes
        .map((n) => StudentNote(
              matiere: matieres[n.$1]?.libelle ?? n.$1,
              note: n.$2,
            ))
        .toList();
  }

  // --- The same operations the REST API exposes -----------------------------

  List<Student> getAll() {
    _seed();
    return List<Student>.of(_students);
  }

  Student getById(int id) {
    _seed();
    return _students.firstWhere(
      (s) => s.id == id,
      orElse: () => throw StateError('No etudiant with id $id'),
    );
  }

  void create(Student student) {
    _seed();
    final id = _nextId++;
    _students.add(student.copyWith(id: id));
    _notes[id] = [];
  }

  void update(int id, Student student) {
    _seed();
    final index = _students.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _students[index] = student.copyWith(id: id);
  }

  void delete(int id) {
    _seed();
    _students.removeWhere((s) => s.id == id);
    _notes.remove(id);
  }

  List<StudentNote> getNotes(int id) {
    _seed();
    return List<StudentNote>.of(_notes[id] ?? const []);
  }

  /// Coefficient-weighted average, the way the microservice computes it.
  double getMoyenne(int id) {
    final notes = getNotes(id);
    if (notes.isEmpty) return 0;

    double total = 0;
    int weight = 0;
    for (final n in notes) {
      final coefficient = matieres.values
              .firstWhere(
                (m) => m.libelle == n.matiere,
                orElse: () => (libelle: n.matiere, coefficient: 1),
              )
              .coefficient;
      total += n.note * coefficient;
      weight += coefficient;
    }
    if (weight == 0) return 0;
    return double.parse((total / weight).toStringAsFixed(2));
  }

  String getDecision(int id) {
    final moyenne = getMoyenne(id);
    if (moyenne == 0) return 'NON EVALUE';
    if (moyenne >= 16) return 'ADMIS - MENTION TRES BIEN';
    if (moyenne >= 14) return 'ADMIS - MENTION BIEN';
    if (moyenne >= 12) return 'ADMIS - MENTION ASSEZ BIEN';
    if (moyenne >= 10) return 'ADMIS';
    return 'AJOURNE';
  }

  Map<String, dynamic> getParcours(int id) {
    _seed();
    final student = _students.firstWhere(
      (s) => s.id == id,
      orElse: () => throw StateError('No etudiant with id $id'),
    );
    final notes = getNotes(id);

    return {
      'etudiant': '${student.prenom} ${student.nom}',
      'cne': student.cne,
      'filiere': filieres['GI'],
      'classe': 'GI1',
      'anneeUniversitaire': anneeUniversitaire,
      'dateInscription': '2025-09-01',
      'statut': student.statut,
      'nombreMatieres': notes.length,
      'moyenne': getMoyenne(id),
      'decision': getDecision(id),
    };
  }
}
