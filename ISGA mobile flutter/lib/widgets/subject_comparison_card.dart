import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/student_model.dart';

/// The class average for one subject, as `/api/stats/matieres` returns it.
class SubjectStat {
  final String code;
  final String designation;
  final double volumeHoraire;
  final int nombreNotes;
  final double moyenne;

  const SubjectStat({
    required this.code,
    required this.designation,
    required this.volumeHoraire,
    required this.nombreNotes,
    required this.moyenne,
  });

  factory SubjectStat.fromJson(Map<String, dynamic> json) {
    return SubjectStat(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      volumeHoraire: (json['volumeHoraire'] ?? 0).toDouble(),
      nombreNotes: (json['nombreNotes'] ?? 0) as int,
      moyenne: (json['moyenne'] ?? 0).toDouble(),
    );
  }
}

/// Each of a student's marks as a bar on the 0–20 scale, with the class
/// average for that subject marked on the same bar.
///
/// The list of marks already says what the student scored. What it cannot say
/// is whether 12 was a good 12, which is the question this answers: the
/// marker shows where the rest of the class landed in the same subject.
class SubjectComparisonCard extends StatelessWidget {
  final List<StudentNote> notes;
  final List<SubjectStat> subjects;

  const SubjectComparisonCard({
    super.key,
    required this.notes,
    required this.subjects,
  });

  /// The class average for a subject, or null when nobody else has a mark in
  /// it — in which case there is nothing to compare against.
  double? _classAverage(String code) {
    for (final s in subjects) {
      if (s.code == code) {
        return s.nombreNotes > 0 ? s.moyenne : null;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, size: 14, color: AppColors.white50),
              const SizedBox(width: 6),
              const Text(
                'AGAINST THE CLASS',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white50,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final note in notes) ...[
            _SubjectBar(note: note, classAverage: _classAverage(note.code)),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              Container(
                width: 10,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.white70,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'the marker is the class average · the line at 10 is the pass',
                  style: TextStyle(fontSize: 10.5, color: AppColors.white30),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubjectBar extends StatelessWidget {
  final StudentNote note;
  final double? classAverage;

  const _SubjectBar({required this.note, required this.classAverage});

  static const _max = 20.0;

  @override
  Widget build(BuildContext context) {
    final passed = note.isPass;
    final colour = passed ? const Color(0xFF4CAF50) : const Color(0xFFEF5350);

    final String comparison;
    if (classAverage == null) {
      comparison = 'no class average yet';
    } else {
      final diff = note.note - classAverage!;
      if (diff.abs() < 0.05) {
        comparison = 'exactly the class average';
      } else {
        final word = diff > 0 ? 'above' : 'below';
        comparison =
            '${diff.abs().toStringAsFixed(1)} $word the class '
            '(${classAverage!.toStringAsFixed(2)})';
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                note.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.white),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              note.note.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colour,
              ),
            ),
            const Text(
              '/20',
              style: TextStyle(fontSize: 11, color: AppColors.white30),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final markWidth = (note.note / _max).clamp(0.0, 1.0) * width;

            return SizedBox(
              height: 10,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Track
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  // The mark itself
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: markWidth,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colour.withValues(alpha: 0.55), colour],
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  // The pass mark at 10/20
                  Positioned(
                    left: width * 0.5 - 0.5,
                    top: -2,
                    bottom: -2,
                    child: Container(
                      width: 1,
                      color: AppColors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  // Where the class landed
                  if (classAverage != null)
                    Positioned(
                      left:
                          (classAverage! / _max).clamp(0.0, 1.0) * width - 1.5,
                      top: -3,
                      bottom: -3,
                      child: Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: AppColors.white70,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 5),
        Text(
          comparison,
          style: const TextStyle(fontSize: 11, color: AppColors.white50),
        ),
      ],
    );
  }
}
