import 'package:dio/dio.dart';
import '../core/constants.dart';
import '../models/student_model.dart';
import '../widgets/class_overview_card.dart' show ClassStats;
import '../widgets/subject_comparison_card.dart' show SubjectStat;
import 'offline_student_store.dart';

/// Talks to the students REST service deployed at
/// `/RestProjectForExam/api`, which serves the `db_isi_fta` database.
///
/// Every call tries the real service first. When it cannot be reached — the
/// server is not running, or the context path is not deployed — the call is
/// served from [OfflineStudentStore] instead of failing, so the Students
/// screens stay usable. [usingOfflineData] says which of the two answered, so
/// the UI can be honest about what is on screen.
class StudentService {
  final Dio _dio;

  StudentService(this._dio);

  static bool _offline = false;

  /// True when the last call fell back to the built-in data.
  static bool get usingOfflineData => _offline;

  OfflineStudentStore get _store => OfflineStudentStore.instance;

  String get _base =>
      '${ApiConstants.resolvedStudentApiBase}${ApiConstants.etudiantsEndpoint}';

  String get _matieresBase =>
      '${ApiConstants.resolvedStudentApiBase}${ApiConstants.matieresEndpoint}';

  String get _statsBase =>
      '${ApiConstants.resolvedStudentApiBase}${ApiConstants.statsEndpoint}';

  String get _subjectStatsBase =>
      '${ApiConstants.resolvedStudentApiBase}'
      '${ApiConstants.subjectStatsEndpoint}';

  /// Runs [live]; if the backend is unreachable, returns [fallback] instead.
  /// A genuine API answer — including a 4xx the server deliberately returned
  /// for a bad request — is never swallowed.
  Future<T> _withFallback<T>(
    Future<T> Function() live,
    T Function() fallback,
  ) async {
    try {
      final result = await live();
      _offline = false;
      return result;
    } on DioException catch (e) {
      if (_isBackendUnavailable(e)) {
        _offline = true;
        return fallback();
      }
      rethrow;
    }
  }

  /// Distinguishes "the API is not there" from "the API said no".
  bool _isBackendUnavailable(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.unknown:
        return true;
      case DioExceptionType.badResponse:
        // 404/501 here means nothing is deployed at that context path.
        final code = e.response?.statusCode ?? 0;
        return code == 404 || code == 501 || code == 502 || code == 503;
      default:
        return false;
    }
  }

  // GET /etudiants
  Future<List<Student>> getAll() {
    return _withFallback(() async {
      final response = await _dio.get(_base);
      final list = response.data as List? ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(Student.fromJson)
          .toList();
    }, () => _store.getAll());
  }

  // GET /etudiants/{id}
  Future<Student> getById(int id) {
    return _withFallback(() async {
      final response = await _dio.get('$_base/$id');
      return Student.fromJson(response.data);
    }, () => _store.getById(id));
  }

  // POST /etudiants
  Future<void> create(Student student) {
    return _withFallback(
      () async => _dio.post(_base, data: student.toJson()),
      () => _store.create(student),
    );
  }

  // PUT /etudiants/{id}
  Future<void> update(int id, Student student) {
    return _withFallback(
      () async => _dio.put('$_base/$id', data: student.toJson()),
      () => _store.update(id, student),
    );
  }

  // DELETE /etudiants/{id}
  Future<void> delete(int id) {
    return _withFallback(
      () async => _dio.delete('$_base/$id'),
      () => _store.delete(id),
    );
  }

  // GET /etudiants/{id}/notes
  Future<List<StudentNote>> getNotes(int id) {
    return _withFallback(() async {
      final response = await _dio.get('$_base/$id/notes');
      final list = response.data is List ? response.data as List : const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(StudentNote.fromJson)
          .toList();
    }, () => _store.getNotes(id));
  }

  // GET /etudiants/{id}/moyenne
  //
  // The service answers with a bare number, so a plain-text body is the
  // normal case; the other branches cover a wrapped or numeric variant.
  Future<double> getMoyenne(int id) {
    return _withFallback(() async {
      final response = await _dio.get('$_base/$id/moyenne');
      final data = response.data;
      if (data is num) return data.toDouble();
      if (data is String) return double.tryParse(data.trim()) ?? 0;
      if (data is Map) {
        final value = data['moyenne'] ?? data['average'] ?? 0;
        return value is num ? value.toDouble() : 0;
      }
      return 0;
    }, () => _store.getMoyenne(id));
  }

  // GET /stats
  Future<ClassStats> getStats() {
    return _withFallback(() async {
      final response = await _dio.get(_statsBase);
      return ClassStats.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    }, () => _store.getStats());
  }

  // GET /stats/matieres
  Future<List<SubjectStat>> getSubjectStats() {
    return _withFallback(() async {
      final response = await _dio.get(_subjectStatsBase);
      final list = response.data is List ? response.data as List : const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(SubjectStat.fromJson)
          .toList();
    }, () => _store.getSubjectStats());
  }

  // GET /matieres
  Future<List<Matiere>> getMatieres() {
    return _withFallback(() async {
      final response = await _dio.get(_matieresBase);
      final list = response.data is List ? response.data as List : const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(Matiere.fromJson)
          .toList();
    }, () => _store.getMatieres());
  }
}
