import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';
import '../services/student_service.dart';
import '../widgets/class_overview_card.dart';
import 'student_detail_page.dart';
import 'student_form_page.dart';

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});

  @override
  ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Student> _filter(List<Student> students, String query) {
    if (query.isEmpty) return students;
    final q = query.toLowerCase();
    return students.where((s) {
      return s.nom.toLowerCase().contains(q) ||
          s.prenom.toLowerCase().contains(q) ||
          s.adresse.toLowerCase().contains(q) ||
          s.telephone.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsProvider);
    final searchQuery = ref.watch(studentSearchProvider);

    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 8),
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Text('Students',
                  style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              _AddButton(onTap: () => _openForm()),
            ],
          ),
        ),

        // Search field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: AppColors.white, fontSize: 14),
            onChanged: (v) =>
                ref.read(studentSearchProvider.notifier).state = v,
            decoration: InputDecoration(
              hintText: 'Search by name, address, phone...',
              hintStyle:
                  const TextStyle(fontSize: 14, color: AppColors.white30),
              prefixIcon:
                  const Icon(Icons.search, size: 20, color: AppColors.white30),
              suffixIcon: searchQuery.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        ref.read(studentSearchProvider.notifier).state = '';
                      },
                      child: const Icon(Icons.close,
                          size: 18, color: AppColors.white50),
                    )
                  : null,
              filled: true,
              fillColor: AppColors.card.withValues(alpha: 0.6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.primaryCyan, width: 1),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Offline-data notice: shown only when the REST API could not be
        // reached and the built-in dataset answered instead.
        studentsAsync.whenOrNull(
              data: (_) => StudentService.usingOfflineData
                  ? const _OfflineBanner()
                  : const SizedBox.shrink(),
            ) ??
            const SizedBox.shrink(),

        // Class overview: aggregate figures above the list. It is hidden
        // while loading or on error rather than showing a placeholder, so a
        // slow summary never delays the list itself.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ref.watch(classStatsProvider).maybeWhen(
            data: (stats) => ClassOverviewCard(stats: stats),
            orElse: () => const SizedBox.shrink(),
          ),
        ),

        // Student count
        studentsAsync.whenOrNull(
              data: (students) {
                final filtered = _filter(students, searchQuery);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${filtered.length} student${filtered.length != 1 ? 's' : ''}'
                      '${searchQuery.isNotEmpty ? ' found' : ''}',
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.white50),
                    ),
                  ),
                );
              },
            ) ??
            const SizedBox.shrink(),

        const SizedBox(height: 4),

        // List
        Expanded(
          child: studentsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primaryCyan),
            ),
            error: (error, _) => _buildError(error),
            data: (students) {
              final filtered = _filter(students, searchQuery);
              if (students.isEmpty) return _buildEmpty();
              if (filtered.isEmpty) return _buildNoResults();
              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(studentsProvider.notifier).refresh(),
                color: AppColors.primaryCyan,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics()),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _StudentCard(student: filtered[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openForm() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const StudentFormPage()),
    );
  }

  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 56, color: AppColors.white30),
            const SizedBox(height: 16),
            Text('Unable to load students',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.white50),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(studentsProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryCyan,
                foregroundColor: AppColors.background,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.school_outlined,
              size: 64, color: AppColors.white30),
          const SizedBox(height: 16),
          Text('No students yet',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Tap + to add a student',
              style: TextStyle(color: AppColors.white50)),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 56, color: AppColors.white30),
          const SizedBox(height: 16),
          Text('No results', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Try a different search term',
              style: TextStyle(color: AppColors.white50)),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppColors.centerButtonGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 18, color: AppColors.white),
            SizedBox(width: 4),
            Text('Add',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white)),
          ],
        ),
      ),
    );
  }
}

class _StudentCard extends ConsumerWidget {
  final Student student;
  const _StudentCard({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = '${student.prenom.isNotEmpty ? student.prenom[0] : ''}'
        '${student.nom.isNotEmpty ? student.nom[0] : ''}';

    return Dismissible(
      key: ValueKey(student.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.redAccent),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) =>
          ref.read(studentsProvider.notifier).delete(student.id!),
      child: GestureDetector(
        onTap: () {
          if (student.id == null) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => StudentDetailPage(student: student),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: AppColors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.weatherCardGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    initials.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${student.prenom} ${student.nom}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined,
                            size: 12, color: AppColors.white30),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            student.adresse.isEmpty
                                ? 'Adresse non renseignee'
                                : student.adresse,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.white50),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // The etudiants table has no status column, so the row shows
              // the telephone number, which it does have.
              if (student.telephone.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.phone,
                          size: 11, color: AppColors.primaryCyan),
                      const SizedBox(width: 4),
                      Text(
                        student.telephone,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.white30),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Student',
            style: TextStyle(color: AppColors.white)),
        content: Text(
          'Remove ${student.prenom} ${student.nom}?',
          style: const TextStyle(color: AppColors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

/// Shown when the gestion-etudiants API could not be reached and the built-in
/// dataset is standing in for it, so nobody mistakes demo rows for live data.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFA726).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFFA726).withValues(alpha: 0.35),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.cloud_off_rounded, size: 18, color: Color(0xFFFFA726)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Offline data — the students API is not reachable. '
                'Changes stay on this device.',
                style: TextStyle(fontSize: 12, color: Color(0xFFFFCC80)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
