import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../core/weather_utils.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';
import '../widgets/city_search_sheet.dart';
import '../widgets/weather_cards.dart';
import 'forecast_detail_page.dart';

class WeatherPage extends ConsumerStatefulWidget {
  const WeatherPage({super.key});

  @override
  ConsumerState<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends ConsumerState<WeatherPage> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  /// Drives the "updated N min ago" badge. Without it the label would freeze
  /// at "just now" until the next rebuild and quietly mislead.
  Timer? _freshnessTicker;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!mounted) return;
      setState(() => _scrollOffset = _scrollController.offset);
    });
    _freshnessTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _freshnessTicker?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // Tied to the header's real height, so it is gone by the time it leaves the
  // screen rather than vanishing while it still occupies the top half of it.
  double get _headerOpacity => (1 - (_scrollOffset / 520)).clamp(0.0, 1.0);
  double get _headerScale => (1 - (_scrollOffset / 1400)).clamp(0.82, 1.0);

  @override
  Widget build(BuildContext context) {
    final weatherAsync = ref.watch(weatherProvider);

    // The page is tinted by the weather it is showing. While loading or on
    // error there is nothing to go on, so it keeps the plain app background.
    final tint = weatherAsync.maybeWhen(
      data: (snapshot) => skyTint(
        snapshot.data.current.condition.code,
        snapshot.data.current.isDay,
      ),
      orElse: () => const [Color(0x00000000), Color(0x00000000)],
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: tint,
          stops: const [0.0, 0.55],
        ),
      ),
      child: weatherAsync.when(
        loading: () => const WeatherSkeleton(),
        error: (error, stack) => _buildError(error),
        data: (snapshot) => _buildWeatherContent(snapshot),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Error
  // -------------------------------------------------------------------------

  /// Raw exception text means nothing to a student holding a phone, so the
  /// common failures get a plain explanation and the technical detail is
  /// tucked behind a disclosure for whoever is debugging.
  Widget _buildError(Object error) {
    final text = error.toString().toLowerCase();
    final String title;
    final String body;

    if (text.contains('socket') ||
        text.contains('connection') ||
        text.contains('timeout') ||
        text.contains('failed host lookup')) {
      title = 'No connection';
      body = 'The forecast needs the internet. '
          'Check your network and pull down to retry.';
    } else if (text.contains('401') || text.contains('403')) {
      title = 'Weather key rejected';
      body = 'The API key is missing or no longer valid.';
    } else if (text.contains('400') || text.contains('no matching location')) {
      title = 'Place not found';
      body = 'No forecast exists for that location. Try another city.';
    } else {
      title = 'Unable to load weather';
      body = 'Something went wrong while fetching the forecast.';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.white30),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(weatherProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryCyan,
                    foregroundColor: AppColors.background,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => CitySearchSheet.show(context),
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Pick a city'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white70,
                    side: const BorderSide(color: AppColors.white30),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text(
                  'Technical detail',
                  style: TextStyle(fontSize: 12, color: AppColors.white30),
                ),
                children: [
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Content
  // -------------------------------------------------------------------------

  Widget _buildWeatherContent(WeatherSnapshot snapshot) {
    final weather = snapshot.data;
    final days = weather.forecast.forecastday;
    final today = days.isNotEmpty ? days.first : null;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(weatherProvider);
        await ref.read(weatherProvider.future);
      },
      color: AppColors.primaryCyan,
      backgroundColor: AppColors.card,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.of(context).padding.top),
          ),
          SliverToBoxAdapter(child: _buildTopBar(snapshot)),
          SliverToBoxAdapter(child: _buildMainHeader(snapshot, today)),
          SliverToBoxAdapter(child: _buildSummaryStrip(weather, today)),
          SliverToBoxAdapter(child: _buildHourlySection(weather, days)),
          SliverToBoxAdapter(child: _buildSunSection(weather, today)),
          SliverToBoxAdapter(child: _buildDetailGrid(weather, today)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
              child: Row(
                children: [
                  Text(
                    '${days.length}-Day Forecast',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  const Text(
                    'Tap a day for detail',
                    style: TextStyle(fontSize: 11, color: AppColors.white30),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildDayForecastRow(days, index),
              childCount: days.length,
            ),
          ),
          SliverToBoxAdapter(child: _buildFooter(snapshot)),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Top bar: place picker, freshness, unit toggle
  // -------------------------------------------------------------------------

  Widget _buildTopBar(WeatherSnapshot snapshot) {
    final weather = snapshot.data;
    final unit = ref.watch(temperatureUnitProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => CitySearchSheet.show(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        snapshot.fromDeviceLocation
                            ? Icons.my_location
                            : Icons.location_on,
                        size: 17,
                        color: AppColors.primaryCyan,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          weather.location.name,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.expand_more,
                        size: 18,
                        color: AppColors.white50,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _FreshnessBadge(fetchedAt: snapshot.fetchedAt),
          const SizedBox(width: 8),
          _UnitToggle(
            unit: unit,
            onChanged: (next) =>
                ref.read(temperatureUnitProvider.notifier).state = next,
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Hero
  // -------------------------------------------------------------------------

  Widget _buildMainHeader(WeatherSnapshot snapshot, ForecastDay? today) {
    final weather = snapshot.data;
    final unit = ref.watch(temperatureUnitProvider);
    final asset = getWeatherAsset(
      weather.current.condition.code,
      weather.current.isDay,
    );
    final region = weather.location.region.trim();
    final country = weather.location.country.trim();
    final place = [
      if (region.isNotEmpty && region != weather.location.name) region,
      if (country.isNotEmpty) country,
    ].join(', ');

    return Transform.scale(
      scale: _headerScale,
      child: Opacity(
        opacity: _headerOpacity,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Column(
            children: [
              if (place.isNotEmpty)
                Text(
                  place,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.white50,
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                height: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryCyan.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    Image.asset(
                      asset,
                      width: 150,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatTemp(weather.current.tempC, unit, degree: false),
                    style: const TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w200,
                      color: AppColors.white,
                      height: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      unit.symbol,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                        color: AppColors.white70,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                weather.current.condition.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              if (today != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.arrow_upward,
                      size: 14,
                      color: Color(0xFFFB923C),
                    ),
                    Text(
                      formatTemp(today.day.maxtempC, unit),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.arrow_downward,
                      size: 14,
                      color: Color(0xFF60A5FA),
                    ),
                    Text(
                      formatTemp(today.day.mintempC, unit),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white70,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'feels ${formatTemp(weather.current.feelslikeC, unit)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.white50,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              Text(
                _formatDate(weather.location.localtime),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.primaryCyan,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // One-line summary
  // -------------------------------------------------------------------------

  /// The single sentence worth reading before anything else: whether rain is
  /// coming, whether the wind or the sun is the thing to plan around.
  Widget _buildSummaryStrip(WeatherData weather, ForecastDay? today) {
    final message = _summaryText(weather, today);
    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryCyan.withValues(alpha: 0.14),
              AppColors.primaryBlue.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primaryCyan.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.auto_awesome,
              size: 16,
              color: AppColors.accentCyan,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _summaryText(WeatherData weather, ForecastDay? today) {
    if (today == null) return null;
    final unit = ref.watch(temperatureUnitProvider);
    final now = _localNow(weather);

    // Rain in the hours still to come outranks everything else.
    Hour? wettest;
    for (final hour in today.hour) {
      final at = DateTime.tryParse(hour.time);
      if (at == null || !at.isAfter(now)) continue;
      if (hour.chanceOfRain >= 40 &&
          (wettest == null || hour.chanceOfRain > wettest.chanceOfRain)) {
        wettest = hour;
      }
    }
    if (wettest != null) {
      final at = DateTime.tryParse(wettest.time);
      final label = at != null ? DateFormat('HH:mm').format(at) : 'later today';
      return 'Rain is likely around $label — ${wettest.chanceOfRain}% chance. '
          'Take a jacket.';
    }

    if (weather.current.windKph >= 40) {
      return '${windLabel(weather.current.windKph)} of '
          '${weather.current.windKph.round()} km/h from '
          '${weather.current.windDir}. It will feel colder than it is.';
    }

    if (today.day.uv >= 8) {
      return 'UV reaches ${today.day.uv.round()} today — '
          '${uvLabel(today.day.uv).toLowerCase()}. ${uvAdvice(today.day.uv)}';
    }

    // Nothing to warn about: compare today with tomorrow instead.
    final days = weather.forecast.forecastday;
    if (days.length > 1) {
      final delta = days[1].day.avgtempC - today.day.avgtempC;
      if (delta.abs() >= 2) {
        final direction = delta > 0 ? 'warmer' : 'cooler';
        return 'Tomorrow looks ${delta.abs().round()}° $direction, around '
            '${formatTemp(days[1].day.avgtempC, unit)} on average.';
      }
    }

    return 'A settled day — high of ${formatTemp(today.day.maxtempC, unit)}, '
        'low of ${formatTemp(today.day.mintempC, unit)}.';
  }

  // -------------------------------------------------------------------------
  // Hourly
  // -------------------------------------------------------------------------

  Widget _buildHourlySection(WeatherData weather, List<ForecastDay> days) {
    final hours = _next24Hours(weather, days);
    if (hours.length < 2) return const SizedBox.shrink();

    final unit = ref.watch(temperatureUnitProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: WeatherCard(
        icon: Icons.schedule,
        label: 'Next 24 hours',
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HourlyTrendChart(hours: hours, unit: unit),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'bars show the chance of rain · swipe for later hours',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.white30,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// WeatherAPI gives whole calendar days, so "the next 24 hours" is stitched
  /// from what is left of today plus the start of tomorrow.
  List<Hour> _next24Hours(WeatherData weather, List<ForecastDay> days) {
    if (days.isEmpty) return const [];
    final cutoff = _localNow(weather).subtract(const Duration(minutes: 59));

    final hours = <Hour>[];
    for (final day in days) {
      for (final hour in day.hour) {
        final time = DateTime.tryParse(hour.time);
        if (time != null && time.isAfter(cutoff)) hours.add(hour);
        if (hours.length >= 24) return hours;
      }
    }
    return hours;
  }

  // -------------------------------------------------------------------------
  // Sun
  // -------------------------------------------------------------------------

  Widget _buildSunSection(WeatherData weather, ForecastDay? today) {
    if (today == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: SunPathCard(astro: today.astro, localNow: _localNow(weather)),
    );
  }

  // -------------------------------------------------------------------------
  // Detail grid
  // -------------------------------------------------------------------------

  Widget _buildDetailGrid(WeatherData weather, ForecastDay? today) {
    final current = weather.current;
    final unit = ref.watch(temperatureUnitProvider);
    final rainChance = today?.day.dailyChanceOfRain ?? 0;
    final gusty = current.gustKph > current.windKph + 5;

    final tiles = <Widget>[
      MetricTile(
        icon: Icons.thermostat,
        label: 'Feels like',
        value: formatTemp(current.feelslikeC, unit),
        note: feelsLikeNote(current.tempC, current.feelslikeC),
      ),
      MetricTile(
        icon: Icons.air,
        label: 'Wind',
        value: '${current.windKph.round()} km/h',
        note: gusty
            ? '${windLabel(current.windKph)} · gusts to '
                  '${current.gustKph.round()} km/h'
            : windLabel(current.windKph),
        trailing: WindArrow(direction: current.windDir),
      ),
      MetricTile(
        icon: Icons.water_drop_outlined,
        label: 'Humidity',
        value: '${current.humidity}%',
        note: humidityLabel(current.humidity),
        progress: current.humidity / 100,
        progressColor: const Color(0xFF38BDF8),
      ),
      MetricTile(
        icon: Icons.wb_sunny_outlined,
        label: 'UV index',
        value: current.uv.toStringAsFixed(current.uv < 10 ? 1 : 0),
        note: '${uvLabel(current.uv)} · ${uvAdvice(current.uv)}',
        progress: current.uv / 11,
        progressColor: uvColor(current.uv),
      ),
      MetricTile(
        icon: Icons.umbrella_outlined,
        label: 'Rain today',
        value: '$rainChance%',
        note: current.precipMm > 0
            ? '${current.precipMm.toStringAsFixed(1)} mm has fallen so far'
            : 'Nothing has fallen yet',
        progress: rainChance / 100,
        progressColor: const Color(0xFF60A5FA),
      ),
      MetricTile(
        icon: Icons.cloud_outlined,
        label: 'Cloud cover',
        value: '${current.cloud}%',
        note: current.cloud < 25
            ? 'Mostly open sky'
            : current.cloud < 70
            ? 'Broken cloud'
            : 'Overcast',
        progress: current.cloud / 100,
        progressColor: AppColors.white50,
      ),
      MetricTile(
        icon: Icons.visibility_outlined,
        label: 'Visibility',
        value: '${current.visKm.round()} km',
        note: visibilityLabel(current.visKm),
      ),
      MetricTile(
        icon: Icons.speed,
        label: 'Pressure',
        value: '${current.pressureMb.round()} mb',
        note: pressureLabel(current.pressureMb),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.38,
        children: tiles,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Multi-day list
  // -------------------------------------------------------------------------

  Widget _buildDayForecastRow(List<ForecastDay> allDays, int index) {
    final forecastDay = allDays[index];
    final unit = ref.watch(temperatureUnitProvider);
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

    // The bars are only meaningful against the whole week's spread.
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
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ForecastDetailPage(
                selectedDay: forecastDay,
                allDays: allDays,
                selectedIndex: index,
              ),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: isToday ? 0.65 : 0.4),
            borderRadius: BorderRadius.circular(14),
            border: isToday
                ? Border.all(
                    color: AppColors.primaryCyan.withValues(alpha: 0.3),
                  )
                : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                    color: isToday ? AppColors.primaryCyan : AppColors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Image.asset(asset, width: 34, height: 34),
                  if (forecastDay.day.dailyChanceOfRain >= 30)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C4A6E),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${forecastDay.day.dailyChanceOfRain}%',
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7DD3FC),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  forecastDay.day.condition.text,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    color: AppColors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 34,
                child: Text(
                  formatTemp(forecastDay.day.mintempC, unit),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.white50,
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

  // -------------------------------------------------------------------------
  // Footer
  // -------------------------------------------------------------------------

  Widget _buildFooter(WeatherSnapshot snapshot) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        children: [
          Text(
            snapshot.sourceDescription,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AppColors.white30),
          ),
          const SizedBox(height: 4),
          const Text(
            'Data from WeatherAPI.com',
            style: TextStyle(fontSize: 11, color: AppColors.white30),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// "Now" at the place being shown, not on this phone — otherwise a forecast
  /// for another time zone highlights the wrong hour.
  DateTime _localNow(WeatherData weather) =>
      DateTime.tryParse(weather.location.localtime) ?? DateTime.now();

  String _formatDate(String localtime) {
    final date = DateTime.tryParse(localtime);
    if (date == null) return localtime;
    return '${DateFormat('EEEE, d MMMM').format(date)} · '
        '${DateFormat('HH:mm').format(date)} local';
  }
}

// ---------------------------------------------------------------------------
// Top bar pieces
// ---------------------------------------------------------------------------

/// Says how old the reading on screen is. Cyan while fresh, amber once the
/// forecast is worth pulling down to refresh.
class _FreshnessBadge extends StatelessWidget {
  final DateTime fetchedAt;
  const _FreshnessBadge({required this.fetchedAt});

  @override
  Widget build(BuildContext context) {
    final stale = DateTime.now().difference(fetchedAt).inMinutes >= 30;
    final color = stale ? const Color(0xFFFFA726) : AppColors.accentCyan;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            relativeTime(fetchedAt),
            style: TextStyle(fontSize: 10.5, color: color),
          ),
        ],
      ),
    );
  }
}

/// Celsius / Fahrenheit. Purely a display change — no network call.
class _UnitToggle extends StatelessWidget {
  final TempUnit unit;
  final ValueChanged<TempUnit> onChanged;

  const _UnitToggle({required this.unit, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: TempUnit.values.map((value) {
          final selected = value == unit;
          return GestureDetector(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.centerButtonGradient : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '°${value.shortLabel}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.background : AppColors.white50,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
