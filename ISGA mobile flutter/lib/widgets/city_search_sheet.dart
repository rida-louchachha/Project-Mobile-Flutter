import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../providers/location_provider.dart';
import '../providers/weather_provider.dart';

/// Bottom sheet that lets the user search any city in the world, jump back to
/// one they looked at earlier, or hand control back to the device's GPS.
///
/// Opening it is the only way to leave the device location, so it also owns
/// the "use my location" action.
class CitySearchSheet extends ConsumerStatefulWidget {
  const CitySearchSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CitySearchSheet(),
    );
  }

  @override
  ConsumerState<CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends ConsumerState<CitySearchSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  String _term = '';

  /// A short starter list so the sheet is useful before a single keystroke.
  static const _suggestions = <String>[
    'Casablanca',
    'Rabat',
    'Marrakech',
    'Tangier',
    'Fes',
    'Agadir',
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Wait for a pause in typing before asking the API, so a six-letter city
  /// costs one request instead of six.
  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _term = value.trim());
    });
  }

  void _choose(SelectedPlace place) {
    ref.read(recentPlacesProvider.notifier).remember(place);
    ref.read(selectedPlaceProvider.notifier).state = place;
    Navigator.of(context).pop();
  }

  void _useDeviceLocation() {
    ref.read(selectedPlaceProvider.notifier).state = null;
    // Ask for a fresh fix rather than reusing the one cached from startup.
    ref.invalidate(deviceLocationProvider);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final recents = ref.watch(recentPlacesProvider);
    final following = ref.watch(selectedPlaceProvider) == null;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.white30,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        'Choose a place',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: AppColors.white50),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: _onChanged,
                    style: const TextStyle(color: AppColors.white),
                    decoration: InputDecoration(
                      hintText: 'Search for a city',
                      hintStyle: const TextStyle(color: AppColors.white30),
                      prefixIcon:
                          const Icon(Icons.search, color: AppColors.white50),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear,
                                  color: AppColors.white50),
                              onPressed: () {
                                _controller.clear();
                                _debounce?.cancel();
                                setState(() => _term = '');
                              },
                            ),
                      filled: true,
                      fillColor: AppColors.card,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: _LocationTile(
                    active: following,
                    onTap: _useDeviceLocation,
                  ),
                ),
                Expanded(
                  child: _term.length < 2
                      ? _buildIdleList(scrollController, recents)
                      : _buildResults(scrollController),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildIdleList(
    ScrollController controller,
    List<SelectedPlace> recents,
  ) {
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (recents.isNotEmpty) ...[
          const _SheetLabel('Recent'),
          ...recents.map(
            (place) => _PlaceTile(
              title: place.label,
              subtitle: 'Tap to show again',
              icon: Icons.history,
              onTap: () => _choose(place),
              onRemove: () =>
                  ref.read(recentPlacesProvider.notifier).forget(place),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const _SheetLabel('Popular'),
        ..._suggestions.map(
          (city) => _PlaceTile(
            title: city,
            subtitle: 'Morocco',
            icon: Icons.location_city,
            onTap: () => _choose(SelectedPlace(query: city, label: city)),
          ),
        ),
      ],
    );
  }

  Widget _buildResults(ScrollController controller) {
    final results = ref.watch(citySearchProvider(_term));

    return results.when(
      loading: () => const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primaryCyan,
          ),
        ),
      ),
      error: (_, _) => _buildMessage(
        Icons.wifi_off,
        'Search is unavailable',
        'Check your connection and try again.',
      ),
      data: (cities) {
        if (cities.isEmpty) {
          return _buildMessage(
            Icons.travel_explore,
            'No match for "$_term"',
            'Try the city name in English.',
          );
        }
        return ListView.builder(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: cities.length,
          itemBuilder: (context, index) {
            final city = cities[index];
            return _PlaceTile(
              title: city.name,
              subtitle: city.subtitle,
              icon: Icons.place_outlined,
              onTap: () => _choose(
                SelectedPlace(query: city.query, label: city.name),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMessage(IconData icon, String title, String body) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.white30),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  final String text;
  const _SheetLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
          color: AppColors.white30,
        ),
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _LocationTile({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            gradient: active ? AppColors.centerButtonGradient : null,
            color: active ? null : AppColors.card,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                Icons.my_location,
                size: 20,
                color: active ? AppColors.background : AppColors.primaryCyan,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Use my location',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: active
                            ? AppColors.background
                            : AppColors.white,
                      ),
                    ),
                    Text(
                      active ? 'Currently following you' : 'Follow the device',
                      style: TextStyle(
                        fontSize: 12,
                        color: active
                            ? AppColors.background.withValues(alpha: 0.75)
                            : AppColors.white50,
                      ),
                    ),
                  ],
                ),
              ),
              if (active)
                const Icon(Icons.check_circle,
                    size: 20, color: AppColors.background),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const _PlaceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.white50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.white50,
                        ),
                      ),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close,
                      size: 16, color: AppColors.white30),
                )
              else
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.white30),
            ],
          ),
        ),
      ),
    );
  }
}
