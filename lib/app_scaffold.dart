import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'app_colors.dart';

class AppScaffold extends StatelessWidget {
  final String currentRoute;
  final Widget body;
  final bool extendBody;
  const AppScaffold({
    super.key,
    required this.currentRoute,
    required this.body,
    this.extendBody = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: extendBody,
      backgroundColor: AppColors.bgPrimary,
      body: body,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGolden.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navItem(context, LucideIcons.house, '/', currentRoute),
            _navItem(context, LucideIcons.share2, '/share', currentRoute),
            _navItem(context, LucideIcons.users, '/community', currentRoute),
            _navItem(context, Icons.help_outline, '/support', currentRoute),
          ],
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, String route, String current) {
    final isActive = route == current;
    return GestureDetector(
      onTap: () {
        if (!isActive) Navigator.pushReplacementNamed(context, route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primaryGolden : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isActive ? AppColors.headerText : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            route == '/' ? 'Home'
                : route == '/share' ? 'Share'
                : route == '/community' ? 'Community'
                : 'Support',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isActive ? AppColors.primaryGolden : AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}
