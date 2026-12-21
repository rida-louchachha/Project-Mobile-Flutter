import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../core/weather_utils.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_cards.dart';

class ForecastDetailPage extends ConsumerWidget {
  final ForecastDay selectedDay;
  final List<ForecastDay> allDays;
  final int selectedIndex;

  const ForecastDetailPage({
    super.key,
    required this.selectedDay,
    required this.allDays,
    required this.selectedIndex,
  });

  DateTime? get _date => DateTime.tryParse(selectedDay.date);

  String get _dayLabel {
    final date = _date;
    if (date == null) return '';
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tomorrow';
    }
    return DateFormat('EEEE').format(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(temperatureUnitProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: skyTint(selectedDay.day.condition.code, 1),
            stops: const [0.0, 0.55],
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildAppBar(context, ref, unit)),
            SliverToBoxAdapter(child: _buildHeroCard(context, unit)),
            SliverToBoxAdapter(child: _buildHourlySection(context, unit)),
            SliverToBoxAdapter(child: _buildSunSection()),
            SliverToBoxAdapter(child: _buildDetailGrid(unit)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
                child: Text(
                  'Other days',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildDayRow(context, index, unit),
                childCount: allDays.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, WidgetRef ref, TempUnit unit) {
    final date = _date;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            _CircleButton(
              icon: Icons.arrow_back_ios_new,
              onTap: () => Navigator.of(context).pop(),
            ),
            const Spacer(),
            const Icon(
              Icons.calendar_today,
              size: 16,
              color: AppColors.white70,
            ),
            const SizedBox(width: 8),
            Text(
              date != null ? DateFormat('d MMMM yyyy').format(date) : '',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
            const Spacer(),
            // The unit choice follows the user here instead of resetting,
            // and changing it here changes it on the main page too.
            _CircleButton(
              label: '°${unit.shortLabel}',
              onTap: () => ref.read(temperatureUnitProvider.notifier).state =
                  unit == TempUnit.celsius
                  ? TempUnit.fahrenheit
                  : TempUnit.celsius,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, TempUnit unit) {
    final asset = getWeatherAsset(selectedDay.day.condition.code, 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00B4D8), Color(0xFF0077B6), Color(0xFF005A8D)],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00B4D8).withValues(alpha: 0.3),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
            children: [
              Text(
                _dayLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white70,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    asset,
                    width: 96,
                    height: 96,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatTemp(
                          selectedDay.day.maxtempC,
                          unit,
                          degree: false,
                        ),
                        style: const TextStyle(
                          fontSize: 68,
                          fontWeight: FontWeight.w200,
                          color: AppColors.white,
                          height: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          '/${formatTemp(selectedDay.day.mintempC, unit)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w300,
                            color: AppColors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                selectedDay.day.condition.text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: AppColors.white70),
              ),
              const SizedBox(height: 6),
              Text(
                'Averaging ${formatTemp(selectedDay.day.avgtempC, unit)} '
                'through the day',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.white.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                height: 1,
                color: AppColors.white.withValues(alpha: 0.12),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildHeroStat(
                    Icons.air,
                    '${selectedDay.day.maxwindKph.round()} km/h',
                    'Peak wind',
                  ),
                  _heroDivider(),
                  _buildHeroStat(
                    Icons.water_drop_outlined,
                    '${selectedDay.day.avghumidity}%',
                    'Humidity',
                  ),
                  _heroDivider(),
                  _buildHeroStat(
                    Icons.umbrella_outlined,
                    '${selectedDay.day.dailyChanceOfRain}%',
                    'Chance of rain',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroDivider() => Container(
    width: 1,
    height: 40,
    color: AppColors.white.withValues(alpha: 0.15),
  );

  Widget _buildHeroStat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.white70),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppColors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHourlySection(BuildContext context, TempUnit unit) {
    final hours = selectedDay.hour;
    if (hours.length < 2) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: WeatherCard(
        icon: Icons.schedule,
        label: 'Hour by hour',
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HourlyTrendChart(hours: hours, unit: unit),
            const Padding(
              padding: EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Text(
                'Midnight to midnight · swipe to move through the day',
                style: TextStyle(fontSize: 10.5, color: AppColors.white30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSunSection() {
    final date = _date;
    if (date == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: SunPathCard(
        astro: selectedDay.astro,
        // Noon on the forecast date, so the arc reads as that day's path
        // rather than being pinned to this moment on another day.
        localNow: _isToday(date)
            ? DateTime.now()
            : DateTime(date.year, date.month, date.day, 12),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Widget _buildDetailGrid(TempUnit unit) {
    final day = selectedDay.day;

    // The hour the day peaks is more useful than the bare maximum.
    Hour? warmest;
    Hour? wettest;
    for (final hour in selectedDay.hour) {
      if (warmest == null || hour.tempC > warmest.tempC) warmest = hour;
      if (wettest == null || hour.chanceOfRain > wettest.chanceOfRain) {
        wettest = hour;
      }
    }
    final warmestAt = warmest == null
        ? null
        : DateTime.tryParse(warmest.time);
    final wettestAt = wettest == null
        ? null
        : DateTime.tryParse(wettest.time);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.38,
        children: [
          MetricTile(
            icon: Icons.local_fire_department_outlined,
            label: 'Warmest',
            value: formatTemp(day.maxtempC, unit),
            note: warmestAt != null
                ? 'Around ${DateFormat('HH:mm').format(warmestAt)}'
                : 'Highest reading of the day',
          ),
          MetricTile(
            icon: Icons.ac_unit,
            label: 'Coolest',
            value: formatTemp(day.mintempC, unit),
            note: 'Lowest reading of the day',
          ),
          MetricTile(
            icon: Icons.wb_sunny_outlined,
            label: 'UV index',
            value: day.uv.toStringAsFixed(day.uv < 10 ? 1 : 0),
            note: '${uvLabel(day.uv)} · ${uvAdvice(day.uv)}',
            progress: day.uv / 11,
            progressColor: uvColor(day.uv),
          ),
          MetricTile(
            icon: Icons.grain,
            label: 'Precipitation',
            value: '${day.totalprecipMm.toStringAsFixed(1)} mm',
            note: wettestAt != null && (wettest?.chanceOfRain ?? 0) >= 20
                ? 'Most likely near '
                      '${DateFormat('HH:mm').format(wettestAt)}'
                : 'Expected over the whole day',
          ),
          MetricTile(
            icon: Icons.air,
            label: 'Peak wind',
            value: '${day.maxwindKph.round()} km/h',
            note: windLabel(day.maxwindKph),
          ),
          MetricTile(
            icon: Icons.nightlight_outlined,
            label: 'Moon',
            value: selectedDay.astro.moonPhase.isEmpty
                ? '—'
                : selectedDay.astro.moonPhase,
            note: 'Phase on this date',
          ),
        ],
      ),
    );
  }

  Widget _buildDayRow(BuildContext context, int index, TempUnit unit) {
    final forecastDay = allDays[index];
    final date = DateTime.tryParse(forecastDay.date);
    final now = DateTime.now();
    final isToday =
        date != null &&
        date.day == now.day &&
        date.month == now.month &&
        date.year == now.year;
    final label = isToday
        ? 'Today'
        : (date != null ? DateFormat('EEE').format(date) : '');
    final asset = getWeatherAsset(forecastDay.day.condition.code, 1);
    final isSelected = index == selectedIndex;

    final weekMin = allDays
        .map((d) => d.day.mintempC)
        .reduce((a, b) => a < b ? a : b);
    final weekMax = allDays
        .map((d) => d.day.maxtempC)
        .reduce((a, b) => a > b ? a : b);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isSelected
            ? null
            : () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => ForecastDetailPage(
                      selectedDay: forecastDay,
                      allDays: allDays,
                      selectedIndex: index,
                    ),
                  ),
                );
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.weatherCardGradient : null,
            color: isSelected ? null : AppColors.card.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? null
                : Border.all(color: AppColors.white.withValues(alpha: 0.04)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: (isToday || isSelected)
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: (isToday || isSelected)
                        ? AppColors.white
                        : AppColors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Image.asset(asset, width: 32, height: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  forecastDay.day.condition.text,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    color: isSelected ? AppColors.white : AppColors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 34,
                child: Text(
                  formatTemp(forecastDay.day.mintempC, unit),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    color: isSelected
                        ? AppColors.white.withValues(alpha: 0.7)
                        : AppColors.white50,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 52,
                child: TempRangeBar(
                  dayMin: forecastDay.day.mintempC,
                  dayMax: forecastDay.day.maxtempC,
                  weekMin: weekMin,
                  weekMax: weekMax,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 34,
                child: Text(
                  formatTemp(forecastDay.day.maxtempC, unit),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final VoidCallback onTap;

  const _CircleButton({this.icon, this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.card.withValues(alpha: 0.7),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 16, color: AppColors.white)
            : Text(
                label ?? '',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryCyan,
                ),
              ),
      ),
    );
  }
}
