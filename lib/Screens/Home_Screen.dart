import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_colors.dart';
import '../widget/Home_screen_widget/activity_helper.dart';
import '../widget/Home_screen_widget/daily_affirmation.dart';
import '../widget/Home_screen_widget/home_header.dart';
import '../widget/Home_screen_widget/mindfulness_streak.dart';
import '../widget/Home_screen_widget/mood_tracker.dart';
import '../widget/Home_screen_widget/wellness_journey.dart';


class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerGradientStart,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          const HomeHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 1),
              child: Column(
                children: const [
                  MoodTracker(),
                  SizedBox(height: 20),
                  QuotesForYou(),
                  SizedBox(height: 20),
                  ActivitiesSection(),
                  SizedBox(height: 20),
                  MindfulnessStreak(),
                  SizedBox(height: 20),
                  WellnessJourney(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
