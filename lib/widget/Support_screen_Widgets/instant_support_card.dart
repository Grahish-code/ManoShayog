import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_colors.dart';

class InstantSupportCard extends StatelessWidget {
  final VoidCallback onChatWithAI;
  final VoidCallback onVoiceCall;

  const InstantSupportCard({
    super.key,
    required this.onChatWithAI,
    required this.onVoiceCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGolden.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Get Instant Support',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 18,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SupportOption(
                  onTap: onChatWithAI,
                  backgroundColor: AppColors.accentSunset,
                  iconColor: AppColors.primaryGolden,
                  icon: LucideIcons.messageCircle,
                  title: 'Chat with AI',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SupportOption(
                  onTap: onVoiceCall,
                  backgroundColor: AppColors.accentSage.withOpacity(0.3),
                  iconColor: AppColors.sageGreen,
                  icon: LucideIcons.phone,
                  title: 'Voice Call',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SupportOption extends StatelessWidget {
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color iconColor;
  final IconData icon;
  final String title;

  const _SupportOption({
    required this.onTap,
    required this.backgroundColor,
    required this.iconColor,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontFamily: 'Inter',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
