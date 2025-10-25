import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/cohere_services.dart';


class MotivationCard extends StatefulWidget {
  final int completedToday;
  final int totalActivities;
  final int currentStreak;

  const MotivationCard({
    super.key,
    required this.completedToday,
    required this.totalActivities,
    required this.currentStreak,
  });

  @override
  State<MotivationCard> createState() => _MotivationCardState();
}

class _MotivationCardState extends State<MotivationCard> {
  String motivationalMessage = '';
  bool isLoadingMessage = true;

  @override
  void initState() {
    super.initState();
    _loadMotivation();
  }

  @override
  void didUpdateWidget(MotivationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.completedToday != widget.completedToday ||
        oldWidget.currentStreak != widget.currentStreak) {
      _loadMotivation();
    }
  }

  Future<void> _loadMotivation() async {
    setState(() {
      isLoadingMessage = true;
    });

    try {
      final message = await CohereService.generateMotivation(
          widget.completedToday,
          widget.totalActivities,
          widget.currentStreak
      );

      setState(() {
        motivationalMessage = message;
        isLoadingMessage = false;
      });
    } catch (e) {
      setState(() {
        motivationalMessage = _getDefaultMessage();
        isLoadingMessage = false;
      });
    }
  }

  String _getDefaultMessage() {
    if (widget.completedToday == widget.totalActivities && widget.totalActivities > 0) {
      return "Incredible! You've completed all activities today! Your dedication is truly inspiring.";
    } else if (widget.completedToday >= 2) {
      return "Great progress! You've completed ${widget.completedToday} activities today. Keep going!";
    } else if (widget.completedToday == 1) {
      return "Nice start! You've completed 1 activity today. Every small step counts.";
    } else {
      return "Ready to start your wellness journey today? Each activity is a step toward a healthier you!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentSunset.withOpacity(0.3),
            AppColors.accentSage.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGolden.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.headerGradientStart,
                      AppColors.primaryGolden,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('✨', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Motivation',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                    ),
                    Text(
                      isLoadingMessage ? 'Generating...' : 'AI-powered encouragement',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGolden.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.completedToday}/${widget.totalActivities} Done',
                  style: TextStyle(
                    color: AppColors.primaryGolden,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryGolden.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: isLoadingMessage
                ? Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGolden),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Generating motivation...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            )
                : Text(
              motivationalMessage,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.4,
                fontFamily: 'Inter',
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🎯', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            '${widget.completedToday}/${widget.totalActivities}',
                            style: TextStyle(
                              color: AppColors.primaryGolden,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Today\'s Progress',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontFamily: 'Inter',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🔥', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${widget.currentStreak} days',
                              style: TextStyle(
                                color: AppColors.primaryGolden,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Current Streak',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontFamily: 'Inter',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
