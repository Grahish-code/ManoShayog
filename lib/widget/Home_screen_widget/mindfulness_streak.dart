import 'package:flutter/material.dart';
import '../../app_colors.dart';


class MindfulnessStreak extends StatelessWidget {
  const MindfulnessStreak({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.accentSage.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mindfulness Streak', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Inter')),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.sageGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('5-day meditation streak!', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 14, fontFamily: 'Inter')),
                  Text('Your journey continues 🔥', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Inter')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(7, (index) {
              final isCompleted = index < 5;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.primaryGolden : AppColors.primaryGolden.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
