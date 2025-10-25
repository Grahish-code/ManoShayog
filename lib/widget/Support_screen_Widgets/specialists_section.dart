import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_colors.dart';

class SpecialistsSection extends StatelessWidget {
  const SpecialistsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0),
          child: Text(
            'Other Specialists',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SpecialistCard(
                title: 'Psychiatrist',
                icon: LucideIcons.brain,
                backgroundColor: AppColors.accentSunset,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SpecialistCard(
                title: 'Therapist',
                icon: LucideIcons.heart,
                backgroundColor: AppColors.accentSage.withOpacity(0.3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SpecialistCard(
                title: 'Counselor',
                icon: LucideIcons.users,
                backgroundColor: AppColors.cardBackground,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SpecialistCard(
                title: 'Life Coach',
                icon: LucideIcons.target,
                backgroundColor: AppColors.cardBackgroundWhite,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SpecialistCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color backgroundColor;

  const SpecialistCard({
    super.key,
    required this.title,
    required this.icon,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryGolden.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryGolden,
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
