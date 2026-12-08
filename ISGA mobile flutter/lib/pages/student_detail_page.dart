import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';
import 'student_form_page.dart';

class StudentDetailPage extends ConsumerWidget {
  final Student student;
  const StudentDetailPage({super.key, required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = student.id!;
    final notesAsync = ref.watch(studentNotesProvider(id));
    final moyenneAsync = ref.watch(studentMoyenneProvider(id));
    final parcoursAsync = ref.watch(studentParcoursProvider(id));
    final decisionAsync = ref.watch(studentDecisionProvider(id));

    final initials =
        '${student.prenom.isNotEmpty ? student.prenom[0] : ''}'
        '${student.nom.isNotEmpty ? student.nom[0] : ''}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar
          SliverToBoxAdapter(child: _buildAppBar(context)),

          // Profile header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF00B4D8), Color(0xFF0077B6), Color(0xFF005A8D)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00B4D8).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          initials.toUpperCase(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${student.prenom} ${student.nom}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(student.email, style: const TextStyle(fontSize: 13, color: AppColors.white70)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _infoPill('CNE', student.cne),
                        _infoPill('Status', student.statut),
                        _infoPill('Born', student.dateNaissance),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Moyenne card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _buildSection(
                title: 'Average',
                icon: Icons.bar_chart_rounded,
                child: moyenneAsync.when(
                  loading: () => _loader(),
                  error: (e, _) => _errorChip(e),
                  data: (moyenne) => Row(
                    children: [
                      Text(
                        moyenne.toStringAsFixed(2),
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primaryCyan),
                      ),
                      const SizedBox(width: 8),
                      const Text('/20', style: TextStyle(fontSize: 16, color: AppColors.white50)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Decision card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _buildSection(
                title: 'Decision',
                icon: Icons.gavel_rounded,
                child: decisionAsync.when(
                  loading: () => _loader(),
                  error: (e, _) => _errorChip(e),
                  data: (decision) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _decisionColor(decision).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      decision.isNotEmpty ? decision : '—',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _decisionColor(decision)),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Parcours card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _buildSection(
                title: 'Parcours',
                icon: Icons.route_rounded,
                child: parcoursAsync.when(
                  loading: () => _loader(),
                  error: (e, _) => _errorChip(e),
                  data: (parcours) => _buildParcours(parcours),
                ),
              ),
            ),
          ),

          // Notes
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  const Icon(Icons.assignment_rounded, size: 18, color: AppColors.primaryCyan),
                  const SizedBox(width: 8),
                  Text('Notes', style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
          ),

          notesAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(color: AppColors.primaryCyan, strokeWidth: 2)),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(padding: const EdgeInsets.all(20), child: _errorChip(e)),
            ),
            data: (notes) => notes.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No notes available', style: TextStyle(color: AppColors.white50)),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final note = notes[index];
                      return _buildNoteRow(note);
                    }, childCount: notes.length),
                  ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.white70),
              ),
            ),
            const Spacer(),
            Text('Student Details', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => StudentFormPage(student: student)));
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
                child: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primaryCyan),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.white70)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primaryCyan),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildParcours(dynamic data) {
    if (data == null) {
      return const Text('No parcours data', style: TextStyle(color: AppColors.white50));
    }
    if (data is Map) {
      final entries = (data as Map<String, dynamic>).entries.toList();
      if (entries.isEmpty) {
        return const Text('No parcours data', style: TextStyle(color: AppColors.white50));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: entries.map((e) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Text('${e.key}: ', style: const TextStyle(fontSize: 13, color: AppColors.white50)),
                Flexible(
                  child: Text('${e.value}', style: const TextStyle(fontSize: 13, color: AppColors.white)),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }
    if (data is List) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: data.map((item) {
          if (item is Map) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                item.entries.map((e) => '${e.key}: ${e.value}').join(', '),
                style: const TextStyle(fontSize: 13, color: AppColors.white),
              ),
            );
          }
          return Text('$item', style: const TextStyle(fontSize: 13, color: AppColors.white));
        }).toList(),
      );
    }
    return Text('$data', style: const TextStyle(fontSize: 13, color: AppColors.white));
  }

  Widget _buildNoteRow(StudentNote note) {
    final color = note.note >= 10 ? const Color(0xFF4CAF50) : Colors.redAccent;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: AppColors.card.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Text(note.matiere, style: const TextStyle(fontSize: 14, color: AppColors.white)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(
              note.note.toStringAsFixed(1),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loader() {
    return const SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(color: AppColors.primaryCyan, strokeWidth: 2),
    );
  }

  Widget _errorChip(Object error) {
    return Text('Unavailable', style: TextStyle(fontSize: 13, color: Colors.redAccent.withValues(alpha: 0.7)));
  }

  Color _decisionColor(String decision) {
    final d = decision.toLowerCase();
    if (d.contains('admis') || d.contains('valid')) {
      return const Color(0xFF4CAF50);
    }
    if (d.contains('ajourn') || d.contains('refus') || d.contains('exclu')) {
      return Colors.redAccent;
    }
    return AppColors.primaryCyan;
  }
}
