import 'package:flutter/material.dart';
import '../core/theme.dart';

class WaveBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const WaveBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Wave background
          Positioned.fill(
            child: CustomPaint(
              painter: _WavePainter(),
            ),
          ),

          // Center ISGA button (elevated above the wave)
          Positioned(
            top: -22,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () => onTap(2),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: AppColors.centerButtonGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCyan.withValues(alpha: 0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'ISGA',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Nav items row
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 70,
            child: Row(
              children: [
                _buildNavItem(0, Icons.cloud_outlined, Icons.cloud, 'Weather'),
                _buildNavItem(1, Icons.photo_library_outlined, Icons.photo_library, 'Media'),
                const Expanded(child: SizedBox()), // space for center button
                _buildNavItem(3, Icons.school_outlined, Icons.school, 'Students'),
                _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = currentIndex == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppColors.primaryCyan : AppColors.white50,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.primaryCyan : AppColors.white50,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.navBar
      ..style = PaintingStyle.fill;

    final centerX = size.width / 2;
    const notchRadius = 38.0;
    const curveMargin = 12.0;

    final path = Path();
    path.moveTo(0, 20);

    // Left side leading to wave
    path.lineTo(centerX - notchRadius - curveMargin, 20);

    // Wave notch (smooth curve going up then down around center)
    path.quadraticBezierTo(
      centerX - notchRadius + 5, 20,
      centerX - notchRadius + 12, 6,
    );
    path.quadraticBezierTo(
      centerX - 18, -10,
      centerX, -12,
    );
    path.quadraticBezierTo(
      centerX + 18, -10,
      centerX + notchRadius - 12, 6,
    );
    path.quadraticBezierTo(
      centerX + notchRadius - 5, 20,
      centerX + notchRadius + curveMargin, 20,
    );

    // Right side
    path.lineTo(size.width, 20);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Subtle top border glow
    final borderPaint = Paint()
      ..color = AppColors.primaryCyan.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final borderPath = Path();
    borderPath.moveTo(0, 20);
    borderPath.lineTo(centerX - notchRadius - curveMargin, 20);
    borderPath.quadraticBezierTo(
      centerX - notchRadius + 5, 20,
      centerX - notchRadius + 12, 6,
    );
    borderPath.quadraticBezierTo(
      centerX - 18, -10,
      centerX, -12,
    );
    borderPath.quadraticBezierTo(
      centerX + 18, -10,
      centerX + notchRadius - 12, 6,
    );
    borderPath.quadraticBezierTo(
      centerX + notchRadius - 5, 20,
      centerX + notchRadius + curveMargin, 20,
    );
    borderPath.lineTo(size.width, 20);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
