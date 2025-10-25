import 'package:flutter/material.dart';
import '../../app_colors.dart';

class TodayActivity {
  final String name;
  final String emoji;
  final bool isCompleted;
  final bool isDailyActivity;
  final DateTime? completedAt;

  const TodayActivity({
    required this.name,
    required this.emoji,
    required this.isCompleted,
    required this.isDailyActivity,
    this.completedAt,
  });

  static String getEmojiFromName(String name) {
    final lowercaseName = name.toLowerCase();
    if (lowercaseName.contains('journal')) return '📝';
    if (lowercaseName.contains('yoga') || lowercaseName.contains('meditation')) return '🧘';
    if (lowercaseName.contains('walk') || lowercaseName.contains('morning walk')) return '🚶';
    if (lowercaseName.contains('music')) return '🎵';
    if (lowercaseName.contains('art') || lowercaseName.contains('draw')) return '🎨';
    if (lowercaseName.contains('breath')) return '🫁';
    if (lowercaseName.contains('sleep')) return '😴';
    if (lowercaseName.contains('read')) return '📚';
    if (lowercaseName.contains('talk') || lowercaseName.contains('chat')) return '💬';
    if (lowercaseName.contains('volunteer')) return '❤️';
    if (lowercaseName.contains('gaming') || lowercaseName.contains('game')) return '🎮';
    if (lowercaseName.contains('gratitude')) return '🙏';
    return '✨';
  }
}

class TodaysActivities extends StatelessWidget {
  final List<TodayActivity> todayActivities;
  final Function(String) onCompleteActivity;
  final Function(String) onRevokeActivity;

  const TodaysActivities({
    super.key,
    required this.todayActivities,
    required this.onCompleteActivity,
    required this.onRevokeActivity,
  });

  Color _getDarkerColor(Color originalColor, bool isDailyActivity) {
    if (isDailyActivity) {
      return Color.fromRGBO(
        (originalColor.red * 0.6).round(),
        (originalColor.green * 0.6).round(),
        (originalColor.blue * 0.6).round(),
        1.0,
      );
    } else {
      return Color.fromRGBO(
        (originalColor.red * 0.5).round(),
        (originalColor.green * 0.5).round(),
        (originalColor.blue * 0.5).round(),
        1.0,
      );
    }
  }

  void _showRevokeDialog(BuildContext context, String activityName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackgroundWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.undo, color: AppColors.primaryGolden, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Revoke Activity',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Do you want to mark "$activityName" as incomplete?',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accentSunset.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.accentSunset.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.warmAmber, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This will affect your activity streak',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRevokeActivity(activityName);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGolden,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Revoke',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            'Today\'s Activities',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
        ),

        if (todayActivities.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1),
            ),
            child: Text(
              'No activities found',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontFamily: 'Inter',
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: todayActivities.map((activity) {
                  final isCompleted = activity.isCompleted;
                  final originalColor = activity.isDailyActivity
                      ? AppColors.accentSunset
                      : AppColors.accentSage.withOpacity(0.3);

                  final cardColor = isCompleted
                      ? _getDarkerColor(originalColor, activity.isDailyActivity)
                      : originalColor;

                  return GestureDetector(
                    onLongPress: isCompleted
                        ? () => _showRevokeDialog(context, activity.name)
                        : null,
                    child: Container(
                      width: cardWidth,
                      height: 140,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCompleted
                              ? _getDarkerColor(originalColor, activity.isDailyActivity)
                              : AppColors.cardBorder,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: cardColor.withOpacity(0.3),
                            blurRadius: isCompleted ? 6 : 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Header: Emoji and Completion Circle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                activity.emoji,
                                style: TextStyle(
                                  fontSize: 28,
                                  color: isCompleted ? Colors.white.withOpacity(0.9) : null,
                                ),
                              ),
                              GestureDetector(
                                onTap: !isCompleted
                                    ? () => onCompleteActivity(activity.name)
                                    : null,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? Colors.white
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isCompleted
                                          ? Colors.white
                                          : AppColors.textSecondary.withOpacity(0.7),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: isCompleted ? [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.3),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ] : null,
                                  ),
                                  child: isCompleted
                                      ? Icon(
                                    Icons.check,
                                    color: _getDarkerColor(originalColor, activity.isDailyActivity),
                                    size: 18,
                                  )
                                      : null,
                                ),
                              ),
                            ],
                          ),

                          // Activity Name
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  activity.name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                    fontFamily: 'Inter',
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // Footer: Activity Type and Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  activity.isDailyActivity ? 'Daily Activity' : 'Activity',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isCompleted
                                        ? Colors.white.withOpacity(0.8)
                                        : AppColors.textSecondary,
                                    fontFamily: 'Inter',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isCompleted)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Done ✓',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }
}
