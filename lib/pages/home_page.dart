import 'package:flutter/material.dart';
import '../core/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            // ISGA Logo / Branding
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: AppColors.centerButtonGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryCyan.withValues(alpha: 0.3),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'ISGA',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to ISGA',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              'Your student portal',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'by Rida Louchachha',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
