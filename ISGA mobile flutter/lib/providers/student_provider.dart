import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student_model.dart';
import '../widgets/class_overview_card.dart' show ClassStats;
import '../widgets/subject_comparison_card.dart' show SubjectStat;
import '../services/student_service.dart';
import 'weather_provider.dart';

final studentServiceProvider = Provider<StudentService>((ref) {
  return StudentService(ref.watch(dioProvider));
});

final studentsProvider =
    AsyncNotifierProvider<StudentsNotifier, List<Student>>(
  StudentsNotifier.new,
);

class StudentsNotifier extends AsyncNotifier<List<Student>> {
  StudentService get _service => ref.read(studentServiceProvider);

  @override
  Future<List<Student>> build() async {
    final list = await _service.getAll();
    list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    return list;
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final list = await _service.getAll();
      list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return list;
    });
  }

  Future<void> create(Student student) async {
    await _service.create(student);
    await refresh();
  }

  Future<void> updateStudent(int id, Student student) async {
    await _service.update(id, student);
    await refresh();
  }

  Future<void> delete(int id) async {
    await _service.delete(id);
    await refresh();
  }
}

final studentSearchProvider = StateProvider<String>((ref) => '');

// Detail providers for a specific student
final studentNotesProvider =
    FutureProvider.family<List<StudentNote>, int>((ref, id) {
  return ref.read(studentServiceProvider).getNotes(id);
});

final studentMoyenneProvider = FutureProvider.family<double, int>((ref, id) {
  return ref.read(studentServiceProvider).getMoyenne(id);
});

/// Aggregate figures for the whole class, shown above the list.
final classStatsProvider = FutureProvider<ClassStats>((ref) {
  // Recomputed whenever the list changes, so adding or deleting a student
  // updates the summary rather than leaving a stale count on screen.
  ref.watch(studentsProvider);
  return ref.read(studentServiceProvider).getStats();
});

/// The class average per subject, used by the detail screen to put one
/// student's marks in context.
final subjectStatsProvider = FutureProvider<List<SubjectStat>>((ref) {
  return ref.read(studentServiceProvider).getSubjectStats();
});

/// Every subject the school offers, shared by the detail screen.
final matieresProvider = FutureProvider<List<Matiere>>((ref) {
  return ref.read(studentServiceProvider).getMatieres();
});
