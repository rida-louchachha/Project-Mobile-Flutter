import 'package:flutter/material.dart';
import '../core/theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Text('Profile',
                    style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
          ),

          // Avatar + name
          const SizedBox(height: 8),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: AppColors.centerButtonGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Center(
              child: Text('RL',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white)),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Rida Louchachha',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white)),
          const SizedBox(height: 4),
          const Text('rida.louchachha@isga.ma',
              style: TextStyle(fontSize: 13, color: AppColors.white50)),

          const SizedBox(height: 24),

          // Stats grid
          _grid(const [
            _Tile(Icons.school_outlined, Color(0xFF4CAF50), 'Informatique', 'Program'),
            _Tile(Icons.calendar_today_outlined, Color(0xFFFFA726), '3rd Year', 'Level'),
            _Tile(Icons.badge_outlined, AppColors.primaryCyan, 'CNE0123', 'CNE'),
            _Tile(Icons.check_circle_outline, Color(0xFF4CAF50), 'INSCRIT', 'Status'),
          ]),

          const SizedBox(height: 16),

          // Settings grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text('Settings',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white50,
                      letterSpacing: 0.5,
                  ),
                ),
            ),
          ),
          const SizedBox(height: 10),
          _grid(const [
            _Tile(Icons.notifications_outlined, Color(0xFFEF5350), 'Enabled', 'Notifications'),
            _Tile(Icons.dark_mode_outlined, Color(0xFF7C4DFF), 'On', 'Dark Mode'),
            _Tile(Icons.language_outlined, Color(0xFF29B6F6), 'French', 'Language'),
            _Tile(Icons.text_fields_outlined, Color(0xFFFFA726), 'Medium', 'Font Size'),
             
          ]),

          const SizedBox(height: 16),

          // Support grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text('Support',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white50,
                      letterSpacing: 0.5)),
            ),
          ),
          const SizedBox(height: 10),
          _grid(const [
            _Tile(Icons.help_outline, Color(0xFF26A69A), 'FAQ', 'Help Center'),
            _Tile(Icons.chat_bubble_outline, Color(0xFF42A5F5), 'Email', 'Contact Us'),
            _Tile(Icons.privacy_tip_outlined, Color(0xFFAB47BC), 'Read', 'Privacy'),
            _Tile(Icons.info_outline, Color(0xFF78909C), '1.0.0', 'App Version'),
          ]),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _grid(List<_Tile> tiles) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.45,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: tiles.map((t) => _buildTile(t)).toList(),
      ),
    );
  }

  Widget _buildTile(_Tile tile) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tile.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(tile.icon, size: 20, color: tile.color),
          ),
          const Spacer(),
          Text(tile.value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white)),
          const SizedBox(height: 2),
          Text(tile.label,
              style: const TextStyle(fontSize: 12, color: AppColors.white50)),
        ],
      ),
    );
  }
}

class _Tile {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  const _Tile(this.icon, this.color, this.value, this.label);
}
