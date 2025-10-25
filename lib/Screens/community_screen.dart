import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_colors.dart';
import '../providers/user_data_provider.dart';
import '../services/activity_streak_service.dart';
import '../widget/Activity_screen_Page/Activity_header.dart';
import '../widget/Activity_screen_Page/motivation_card.dart';
import '../widget/Activity_screen_Page/streak_consistency.dart';
import '../widget/Activity_screen_Page/todays_activites.dart';


class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  Map<String, bool> todayCompletedActivities = {};
  int currentStreak = 0;
  int bestStreak = 0;
  int weeklyCompleted = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivityStatus();
  }

  Future<void> _loadActivityStatus() async {
    try {
      // Load today's activity status
      final todayStatus = await ActivityStreakService.getTodayActivityStatus();

      // Load streak data
      final streakData = await ActivityStreakService.getStreakData();

      setState(() {
        todayCompletedActivities = todayStatus;
        currentStreak = streakData['currentStreak'] ?? 0;
        bestStreak = streakData['bestStreak'] ?? 0;
        weeklyCompleted = streakData['weeklyCompleted'] ?? 0;
        isLoading = false;
      });

      print('📱 Loaded activity status: $todayCompletedActivities');
      print('📊 Streak data: Current=$currentStreak, Best=$bestStreak, Weekly=$weeklyCompleted');
    } catch (e) {
      print('❌ Error loading activity status: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _completeActivity(String activityName) async {
    // Optimistic update
    setState(() {
      todayCompletedActivities[activityName] = true;
    });

    try {
      await ActivityStreakService.completeActivity(activityName);

      // Reload streak data
      final streakData = await ActivityStreakService.getStreakData();
      setState(() {
        currentStreak = streakData['currentStreak'] ?? 0;
        bestStreak = streakData['bestStreak'] ?? 0;
        weeklyCompleted = streakData['weeklyCompleted'] ?? 0;
      });

      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Great job! "$activityName" completed!'),
          backgroundColor: AppColors.sageGreen,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Revert optimistic update on error
      setState(() {
        todayCompletedActivities[activityName] = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to complete activity. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _revokeActivity(String activityName) async {
    // Optimistic update
    setState(() {
      todayCompletedActivities[activityName] = false;
    });

    try {
      await ActivityStreakService.revokeActivity(activityName);

      // Reload streak data
      final streakData = await ActivityStreakService.getStreakData();
      setState(() {
        currentStreak = streakData['currentStreak'] ?? 0;
        bestStreak = streakData['bestStreak'] ?? 0;
        weeklyCompleted = streakData['weeklyCompleted'] ?? 0;
      });

      // Show feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🔄 "$activityName" marked as incomplete'),
          backgroundColor: AppColors.warmAmber,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Revert optimistic update on error
      setState(() {
        todayCompletedActivities[activityName] = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to revoke activity. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activities = ref.watch(userActivitiesProvider);
    final dailyActivities = ref.watch(userDailyActivitiesProvider);
    final allActivities = [...dailyActivities, ...activities];

    final todayActivities = allActivities.take(6).map((activity) {
      final emoji = TodayActivity.getEmojiFromName(activity.name);
      final isCompleted = todayCompletedActivities[activity.name] ?? false;
      final isDailyActivity = dailyActivities.contains(activity);

      return TodayActivity(
        name: activity.name,
        emoji: emoji,
        isCompleted: isCompleted,
        isDailyActivity: isDailyActivity,
        completedAt: isCompleted ? DateTime.now() : null,
      );
    }).toList();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerGradientStart,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGolden),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading your activities...',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final completedToday = todayCompletedActivities.values.where((v) => v).length;
    final totalActivities = todayActivities.length;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          const CommunityHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StreakConsistency(
                    currentStreak: currentStreak,
                    bestStreak: bestStreak,
                    weeklyCompleted: weeklyCompleted,
                  ),
                  const SizedBox(height: 24),
                  TodaysActivities(
                    todayActivities: todayActivities,
                    onCompleteActivity: _completeActivity,
                    onRevokeActivity: _revokeActivity,
                  ),
                  const SizedBox(height: 24),
                  MotivationCard(
                    completedToday: completedToday,
                    totalActivities: totalActivities,
                    currentStreak: currentStreak,
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
