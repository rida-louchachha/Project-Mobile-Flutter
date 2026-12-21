import '../models/student_model.dart';
import '../widgets/class_overview_card.dart' show ClassStats;
import '../widgets/subject_comparison_card.dart' show SubjectStat;

/// A small in-memory copy of the `db_isi_fta` data, used only when the REST
/// service cannot be reached.
///
/// It mirrors the rows the service returns so the Students screens keep the
/// same shape offline as online — list, search, add, edit, delete, marks and
/// average all behave the same way. The screens label this data plainly, so
/// nothing here can be mistaken for a live reading. As soon as the service
/// answers again, every call goes back to it and this store is bypassed.
class OfflineStudentStore {
  OfflineStudentStore._();

  static final OfflineStudentStore instance = OfflineStudentStore._();

  final List<Student> _students = [];
  final Map<int, List<StudentNote>> _notes = {};
  bool _seeded = false;
  int _nextId = 1;

  /// The two subjects the `matiere` table holds.
  static final List<Matiere> _matieres = [
    Matiere(
      code: 'JEE',
      designation: 'Java Entreprise Edition',
      volumeHoraire: 40,
    ),
    Matiere(
      code: 'SOA',
      designation: 'Architecture Orientee Services',
      volumeHoraire: 30,
    ),
  ];

  void _seed() {
    if (_seeded) return;
    _seeded = true;

    _add(
      Student(
        nom: 'Alami',
        prenom: 'Youssef',
        adresse: 'Casablanca',
        telephone: '0661000001',
      ),
      const [('JEE', 12.0), ('SOA', 15.0)],
    );
    _add(
      Student(
        nom: 'Bennani',
        prenom: 'Salma',
        adresse: 'Rabat',
        telephone: '0661000002',
      ),
      const [('SOA', 17.0)],
    );
    _add(
      Student(
        nom: 'Nouveau',
        prenom: 'Marouane',
        adresse: 'Nouvelle Adresse 2026',
        telephone: '0699999999',
      ),
      const [],
    );
    _add(
      Student(
        nom: 'Louchachha',
        prenom: 'Reda',
        adresse: 'Rabat',
        telephone: '0611885192',
      ),
      const [('JEE', 16.0), ('SOA', 14.0)],
    );
  }

  void _add(Student student, List<(String, double)> notes) {
    final id = _nextId++;
    _students.add(student.copyWith(id: id));
    _notes[id] = notes.map((n) {
      final matiere = _matieres.firstWhere(
        (m) => m.code == n.$1,
        orElse: () =>
            Matiere(code: n.$1, designation: n.$1, volumeHoraire: 0),
      );
      return StudentNote(
        code: matiere.code,
        designation: matiere.designation,
        volumeHoraire: matiere.volumeHoraire,
        note: n.$2,
      );
    }).toList();
  }

  // ---------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------

  /// A mutable copy: callers sort the result.
  List<Student> getAll() {
    _seed();
    return List<Student>.of(_students);
  }

  Student getById(int id) {
    _seed();
    return _students.firstWhere(
      (s) => s.id == id,
      orElse: () =>
          Student(nom: 'Inconnu', prenom: '', adresse: '', telephone: ''),
    );
  }

  List<StudentNote> getNotes(int id) {
    _seed();
    return List<StudentNote>.of(_notes[id] ?? const []);
  }

  List<Matiere> getMatieres() {
    _seed();
    return List<Matiere>.of(_matieres);
  }

  /// The plain mean of the marks, rounded to two decimals.
  ///
  /// The service computes it with SQL `AVG(NOTES)`, so each subject counts
  /// once regardless of its teaching hours. This mirrors that exactly: if the
  /// two disagreed, switching between live and offline data would silently
  /// change a student's average.
  double getMoyenne(int id) {
    _seed();
    final notes = _notes[id] ?? const <StudentNote>[];
    if (notes.isEmpty) return 0;

    var total = 0.0;
    for (final n in notes) {
      total += n.note;
    }
    return (total / notes.length * 100).roundToDouble() / 100;
  }

  /// The same figures the service computes, over the seeded rows.
  ClassStats getStats() {
    _seed();
    final all = _notes.values.expand((n) => n).toList();
    final passed = all.where((n) => n.isPass).length;
    final average = all.isEmpty
        ? 0.0
        : (all.map((n) => n.note).reduce((a, b) => a + b) /
                  all.length *
                  100)
                  .roundToDouble() /
              100;
    return ClassStats(
      etudiants: _students.length,
      notes: all.length,
      moyenneClasse: average,
      admis: passed,
      ajournes: all.length - passed,
    );
  }

  /// The class average per subject, over the seeded rows.
  List<SubjectStat> getSubjectStats() {
    _seed();
    final all = _notes.values.expand((n) => n).toList();
    return _matieres.map((m) {
      final marks = all.where((n) => n.code == m.code).toList();
      final average = marks.isEmpty
          ? 0.0
          : (marks.map((n) => n.note).reduce((a, b) => a + b) /
                    marks.length *
                    100)
                    .roundToDouble() /
                100;
      return SubjectStat(
        code: m.code,
        designation: m.designation,
        volumeHoraire: m.volumeHoraire,
        nombreNotes: marks.length,
        moyenne: average,
      );
    }).toList();
  }

  // ---------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------

  void create(Student student) {
    _seed();
    final id = _nextId++;
    _students.add(student.copyWith(id: id));
    _notes[id] = [];
  }

  void update(int id, Student student) {
    _seed();
    final index = _students.indexWhere((s) => s.id == id);
    if (index != -1) _students[index] = student.copyWith(id: id);
  }

  void delete(int id) {
    _seed();
    _students.removeWhere((s) => s.id == id);
    _notes.remove(id);
  }
}
