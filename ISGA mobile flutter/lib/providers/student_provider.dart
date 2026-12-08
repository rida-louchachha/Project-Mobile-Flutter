import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student_model.dart';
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

final studentMoyenneProvider =
    FutureProvider.family<double, int>((ref, id) {
  return ref.read(studentServiceProvider).getMoyenne(id);
});

final studentParcoursProvider =
    FutureProvider.family<dynamic, int>((ref, id) {
  return ref.read(studentServiceProvider).getParcours(id);
});

final studentDecisionProvider =
    FutureProvider.family<String, int>((ref, id) {
  return ref.read(studentServiceProvider).getDecision(id);
});
