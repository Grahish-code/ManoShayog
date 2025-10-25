import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'app_colors.dart';
import 'package:flutter/widgets.dart';

class BottomNavigation extends StatelessWidget {
  final String currentRoute;
  const BottomNavigation({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    Widget navItem(IconData icon, String label, String route) {
      final isActive = currentRoute == route;
      return GestureDetector(
        onTap: () {
          if (route != currentRoute) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryGolden : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon,
                  color:
                  isActive ? AppColors.headerText : AppColors.textSecondary,
                  size: 20),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color:
                  isActive ? AppColors.primaryGolden : AppColors.textSecondary),
            )
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.primaryGolden.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          navItem(LucideIcons.house, 'Home', '/'),
          navItem(LucideIcons.share2, 'Share', '/share'),
          navItem(LucideIcons.users, 'Community', '/community'),
          navItem(Icons.help_outline, 'Support', '/support'),
        ],
      ),
    );
  }
}
