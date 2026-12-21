import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/student_model.dart';

/// The figures the `/api/stats` endpoint returns for the whole class.
class ClassStats {
  final int etudiants;
  final int notes;
  final double moyenneClasse;
  final int admis;
  final int ajournes;

  const ClassStats({
    required this.etudiants,
    required this.notes,
    required this.moyenneClasse,
    required this.admis,
    required this.ajournes,
  });

  factory ClassStats.fromJson(Map<String, dynamic> json) {
    return ClassStats(
      etudiants: (json['etudiants'] ?? 0) as int,
      notes: (json['notes'] ?? 0) as int,
      moyenneClasse: (json['moyenneClasse'] ?? 0).toDouble(),
      admis: (json['admis'] ?? 0) as int,
      ajournes: (json['ajournes'] ?? 0) as int,
    );
  }

  /// Share of marks that are a pass, 0 when nothing has been graded yet.
  double get passRate => notes == 0 ? 0 : admis / notes;
}

/// A summary of the whole class: a ring showing what share of the recorded
/// marks are a pass, the class average in the middle, and three counts.
///
/// It is the only widget in the application that reads aggregate figures
/// rather than one student, so it answers a question the list cannot: how is
/// the class doing overall.
class ClassOverviewCard extends StatelessWidget {
  final ClassStats stats;

  const ClassOverviewCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final empty = stats.notes == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              const Icon(Icons.insights, size: 14, color: AppColors.white50),
              const SizedBox(width: 6),
              const Text(
                'CLASS OVERVIEW',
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
          Row(
            children: [
              SizedBox(
                width: 104,
                height: 104,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: stats.passRate,
                    empty: empty,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          empty ? '—' : stats.moyenneClasse.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                            height: 1.1,
                          ),
                        ),
                        const Text(
                          'moyenne',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.white50,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatLine(
                      color: AppColors.primaryCyan,
                      label: 'Students',
                      value: '${stats.etudiants}',
                    ),
                    const SizedBox(height: 10),
                    _StatLine(
                      color: const Color(0xFF4CAF50),
                      label: 'Marks passed',
                      value: '${stats.admis}',
                    ),
                    const SizedBox(height: 10),
                    _StatLine(
                      color: const Color(0xFFEF5350),
                      label: 'Marks failed',
                      value: '${stats.ajournes}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            empty
                ? 'No marks recorded yet'
                : '${(stats.passRate * 100).round()}% of the '
                      '${stats.notes} recorded marks are a pass · '
                      '${mentionFor(stats.moyenneClasse).toLowerCase()}',
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.3,
              color: AppColors.white50,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _StatLine({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.white70),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

/// Draws the ring: a full track, then the passing share as an arc over it.
///
/// The arc starts at the top rather than at three o'clock, which is where
/// `drawArc` starts by default, so it is rotated by a quarter turn.
class _RingPainter extends CustomPainter {
  final double progress;
  final bool empty;

  _RingPainter({required this.progress, required this.empty});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AppColors.white.withValues(alpha: 0.08),
    );

    if (empty || progress <= 0) return;

    // A full ring has no end cap to round, so the cap is only applied when
    // the arc stops short; otherwise the two ends overlap and thicken.
    final full = progress >= 0.999;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = full ? StrokeCap.butt : StrokeCap.round
        ..shader = const SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [Color(0xFF00D4FF), Color(0xFF4CAF50), Color(0xFF00D4FF)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.empty != empty;
}
