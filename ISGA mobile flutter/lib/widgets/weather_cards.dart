import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../core/weather_utils.dart';
import '../models/weather_model.dart';

/// Shared shell so every block on the weather page sits on the same card.
class WeatherCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;
  final EdgeInsets padding;

  const WeatherCard({
    super.key,
    required this.icon,
    required this.label,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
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
              Icon(icon, size: 14, color: AppColors.white50),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white50,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hourly temperature + rain chart
// ---------------------------------------------------------------------------

/// Twenty-four hours of temperature as a smooth curve, with the chance of
/// rain as faint bars underneath. Scrolls horizontally so every hour keeps a
/// readable width instead of being squeezed into the screen.
class HourlyTrendChart extends StatelessWidget {
  final List<Hour> hours;
  final TempUnit unit;

  const HourlyTrendChart({
    super.key,
    required this.hours,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    if (hours.length < 2) return const SizedBox.shrink();

    const slotWidth = 54.0;
    const chartHeight = 150.0;
    final width = slotWidth * hours.length;

    // The icon row and the canvas share slotWidth and one scroll view, so
    // every icon stays over its own point no matter how far it is scrolled.
    return SizedBox(
      height: chartHeight + 36,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (final hour in hours)
                  SizedBox(
                    width: slotWidth,
                    child: Image.asset(
                      getWeatherAsset(hour.condition.code, hour.isDay),
                      width: 30,
                      height: 30,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            CustomPaint(
              size: Size(width, chartHeight),
              painter: _HourlyTrendPainter(
                hours: hours,
                unit: unit,
                slotWidth: slotWidth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HourlyTrendPainter extends CustomPainter {
  final List<Hour> hours;
  final TempUnit unit;
  final double slotWidth;

  _HourlyTrendPainter({
    required this.hours,
    required this.unit,
    required this.slotWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 26.0; // room for the temperature label above each point
    const bottomPad = 42.0; // room for rain bars and hour labels
    final chartHeight = size.height - topPad - bottomPad;

    final temps = hours.map((h) => h.tempC).toList();
    final minT = temps.reduce(math.min);
    final maxT = temps.reduce(math.max);
    // A flat day would divide by zero; give it an artificial 1-degree span.
    final span = (maxT - minT).abs() < 0.5 ? 1.0 : maxT - minT;

    double xFor(int i) => slotWidth * i + slotWidth / 2;
    double yFor(double t) => topPad + chartHeight * (1 - (t - minT) / span);

    final points = <Offset>[
      for (var i = 0; i < hours.length; i++) Offset(xFor(i), yFor(temps[i])),
    ];

    _paintRainBars(canvas, size, bottomPad);
    _paintCurve(canvas, size, points, topPad, bottomPad);
    _paintLabels(canvas, size, points, bottomPad);
  }

  /// Faint blue bars along the baseline: how likely rain is in that hour.
  void _paintRainBars(Canvas canvas, Size size, double bottomPad) {
    final baseline = size.height - bottomPad + 22;
    const maxBarHeight = 20.0;
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < hours.length; i++) {
      final chance = hours[i].chanceOfRain.clamp(0, 100);
      if (chance <= 0) continue;
      final barHeight = maxBarHeight * chance / 100;
      final x = slotWidth * i + slotWidth / 2;
      paint.color = const Color(0xFF38BDF8)
          .withValues(alpha: 0.18 + 0.42 * chance / 100);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 7, baseline - barHeight, 14, barHeight),
          const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  /// A Catmull-Rom style curve through every hour, filled with a fading
  /// gradient so the line reads as a temperature band rather than a graph.
  void _paintCurve(
    Canvas canvas,
    Size size,
    List<Offset> points,
    double topPad,
    double bottomPad,
  ) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final baseline = size.height - bottomPad;
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, baseline)
      ..lineTo(points.first.dx, baseline)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x5500D4FF), Color(0x0000D4FF)],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, baseline - topPad)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(
          colors: [
            tempColor(hours.first.tempC),
            tempColor(hours[hours.length ~/ 2].tempC),
            tempColor(hours.last.tempC),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 3.5, Paint()..color = AppColors.background);
      canvas.drawCircle(
        points[i],
        3.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = tempColor(hours[i].tempC),
      );
    }
  }

  void _paintLabels(
    Canvas canvas,
    Size size,
    List<Offset> points,
    double bottomPad,
  ) {
    for (var i = 0; i < hours.length; i++) {
      // Temperature above the point.
      _text(
        canvas,
        formatTemp(hours[i].tempC, unit),
        Offset(points[i].dx, points[i].dy - 20),
        const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      );

      // Hour along the bottom.
      final time = DateTime.tryParse(hours[i].time);
      final label = i == 0
          ? 'Now'
          : (time != null ? DateFormat('HH:mm').format(time) : '');
      _text(
        canvas,
        label,
        Offset(points[i].dx, size.height - 14),
        TextStyle(
          fontSize: 11,
          fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w400,
          color: i == 0 ? AppColors.primaryCyan : AppColors.white50,
        ),
      );

      // Rain percentage, only where it is worth mentioning.
      final chance = hours[i].chanceOfRain;
      if (chance >= 20) {
        _text(
          canvas,
          '$chance%',
          Offset(points[i].dx, size.height - bottomPad + 28),
          const TextStyle(fontSize: 9, color: Color(0xFF7DD3FC)),
        );
      }
    }
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _HourlyTrendPainter old) =>
      old.hours != hours || old.unit != unit;
}

// ---------------------------------------------------------------------------
// Sun path
// ---------------------------------------------------------------------------

/// Sunrise, sunset, and where the sun has got to between them.
class SunPathCard extends StatelessWidget {
  final Astro astro;
  final DateTime localNow;

  const SunPathCard({
    super.key,
    required this.astro,
    required this.localNow,
  });

  /// WeatherAPI returns astro times as "06:42 AM" for the forecast date.
  DateTime? _parse(String value) {
    if (value.trim().isEmpty) return null;
    try {
      final time = DateFormat('hh:mm a').parseLoose(value.trim());
      return DateTime(
        localNow.year,
        localNow.month,
        localNow.day,
        time.hour,
        time.minute,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sunrise = _parse(astro.sunrise);
    final sunset = _parse(astro.sunset);
    if (sunrise == null || sunset == null || !sunset.isAfter(sunrise)) {
      return const SizedBox.shrink();
    }

    final total = sunset.difference(sunrise).inMinutes;
    final elapsed = localNow.difference(sunrise).inMinutes;
    final progress = (elapsed / total).clamp(0.0, 1.0);
    final daylight = Duration(minutes: total);

    final String note;
    if (localNow.isBefore(sunrise)) {
      note = 'Sunrise in ${_until(sunrise)}';
    } else if (localNow.isAfter(sunset)) {
      note = 'The sun has set';
    } else {
      note = '${_until(sunset)} of daylight left';
    }

    return WeatherCard(
      icon: Icons.wb_twilight,
      label: 'Sun',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 76,
            width: double.infinity,
            child: CustomPaint(painter: _SunArcPainter(progress: progress)),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SunEnd(
                icon: Icons.wb_sunny_outlined,
                label: 'Sunrise',
                value: DateFormat('HH:mm').format(sunrise),
              ),
              _SunEnd(
                icon: Icons.nightlight_outlined,
                label: 'Sunset',
                value: DateFormat('HH:mm').format(sunset),
                alignEnd: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$note · ${daylight.inHours}h ${daylight.inMinutes % 60}m total',
            style: const TextStyle(fontSize: 12, color: AppColors.white50),
          ),
        ],
      ),
    );
  }

  String _until(DateTime target) {
    final diff = target.difference(localNow).abs();
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    return '${diff.inHours}h ${diff.inMinutes % 60}m';
  }
}

class _SunArcPainter extends CustomPainter {
  final double progress;
  _SunArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 10.0;
    final rect = Rect.fromLTWH(
      inset,
      8,
      size.width - inset * 2,
      (size.height - 8) * 2,
    );

    // Horizon.
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = AppColors.white.withValues(alpha: 0.12)
        ..strokeWidth = 1,
    );

    // The whole arc, dimmed.
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.white.withValues(alpha: 0.15),
    );

    // The part already travelled.
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB923C), Color(0xFFFACC15)],
        ).createShader(rect),
    );

    // The sun itself.
    final angle = math.pi + math.pi * progress;
    final center = Offset(
      rect.center.dx + rect.width / 2 * math.cos(angle),
      rect.center.dy + rect.height / 2 * math.sin(angle),
    );
    canvas.drawCircle(
      center,
      11,
      Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.25),
    );
    canvas.drawCircle(center, 5.5, Paint()..color = const Color(0xFFFDE047));
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter old) => old.progress != progress;
}

class _SunEnd extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool alignEnd;

  const _SunEnd({
    required this.icon,
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: AppColors.white50),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.white50),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Small metric tiles
// ---------------------------------------------------------------------------

/// One tile in the detail grid: a number, what it means, and a bar when the
/// value sits on a scale the user can picture.
class MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String note;
  final double? progress;
  final Color? progressColor;
  final Widget? trailing;

  const MetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
    this.progress,
    this.progressColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
              Icon(icon, size: 14, color: AppColors.white50),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white50,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                    color: AppColors.white,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const Spacer(),
          if (progress case final value?) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: AppColors.white.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(
                  progressColor ?? AppColors.primaryCyan,
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          // Flexible, so a long caption shrinks and ellipsises instead of
          // overflowing the grid cell. A fixed-height Text here overflows by
          // a fraction of a pixel as soon as the note wraps to a third line,
          // which is what produced the yellow overflow stripes.
          Flexible(
            child: Text(
              note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.3,
                color: AppColors.white50,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A compass needle for the wind tile.
class WindArrow extends StatelessWidget {
  final String direction;
  const WindArrow({super.key, required this.direction});

  @override
  Widget build(BuildContext context) {
    final bearing = windBearing(direction);
    if (bearing == null) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          // The API reports where the wind comes FROM, so the arrow is
          // flipped to show where it is blowing to.
          angle: bearing + math.pi,
          child: const Icon(Icons.navigation,
              size: 18, color: AppColors.primaryCyan),
        ),
        const SizedBox(height: 2),
        Text(
          direction,
          style: const TextStyle(fontSize: 10, color: AppColors.white50),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 7-day range bar
// ---------------------------------------------------------------------------

/// Where this day's low-to-high sits inside the whole week's range, so the
/// warm days and cold days are obvious at a glance.
class TempRangeBar extends StatelessWidget {
  final double dayMin;
  final double dayMax;
  final double weekMin;
  final double weekMax;

  const TempRangeBar({
    super.key,
    required this.dayMin,
    required this.dayMax,
    required this.weekMin,
    required this.weekMax,
  });

  @override
  Widget build(BuildContext context) {
    final span = (weekMax - weekMin).abs() < 0.5 ? 1.0 : weekMax - weekMin;
    final start = ((dayMin - weekMin) / span).clamp(0.0, 1.0);
    final end = ((dayMax - weekMin) / span).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Keep a sliver visible even when a day barely varies.
        final left = start * width;
        final barWidth = math.max((end - start) * width, 8.0);

        return SizedBox(
          height: 5,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Positioned(
                left: math.min(left, width - barWidth),
                width: barWidth,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [tempColor(dayMin), tempColor(dayMax)],
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Loading skeleton
// ---------------------------------------------------------------------------

/// A shaped placeholder that matches the real layout, so the page does not
/// jump when the forecast lands.
class WeatherSkeleton extends StatefulWidget {
  const WeatherSkeleton({super.key});

  @override
  State<WeatherSkeleton> createState() => _WeatherSkeletonState();
}

class _WeatherSkeletonState extends State<WeatherSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.04 + 0.05 * _controller.value;
        Widget box(double h, double w, [double r = 14]) => Container(
              height: h,
              width: w,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(r),
              ),
            );

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            20,
            MediaQuery.of(context).padding.top + 24,
            20,
            20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              box(18, 140, 9),
              const SizedBox(height: 24),
              box(120, 120, 60),
              const SizedBox(height: 20),
              box(64, 150, 16),
              const SizedBox(height: 10),
              box(16, 110, 8),
              const SizedBox(height: 28),
              box(84, double.infinity),
              const SizedBox(height: 14),
              box(190, double.infinity),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: box(120, double.infinity)),
                  const SizedBox(width: 12),
                  Expanded(child: box(120, double.infinity)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
