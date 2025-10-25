import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app_colors.dart';

enum MoodType { radiant, peaceful, centered, cloudy, heavy }

class Mood {
  final MoodType type;
  final String emoji;
  final String label;
  const Mood({required this.type, required this.emoji, required this.label});

  static List<Mood> get defaultMoods => [
    Mood(type: MoodType.radiant, emoji: '😊', label: 'Radiant'),
    Mood(type: MoodType.peaceful, emoji: '🤗', label: 'Peaceful'),
    Mood(type: MoodType.centered, emoji: '😌', label: 'Centered'),
    Mood(type: MoodType.cloudy, emoji: '😕', label: 'Cloudy'),
    Mood(type: MoodType.heavy, emoji: '😰', label: 'Heavy'),
  ];
}

class SelectedMoodNotifier extends Notifier<Mood?> {
  @override
  Mood? build() => null;
  void selectMood(Mood mood) => state = mood;
  void clearMood() => state = null;
}

final selectedMoodProvider = NotifierProvider<SelectedMoodNotifier, Mood?>(() => SelectedMoodNotifier());

class MoodTracker extends ConsumerWidget {
  const MoodTracker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMood = ref.watch(selectedMoodProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: [BoxShadow(color: AppColors.primaryGolden.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: AppColors.warmAmber, shape: BoxShape.circle),
                child: const Icon(Icons.wb_sunny, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Text('Good Afternoon', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Inter')),
            ],
          ),
          const SizedBox(height: 16),
          Text('How is your inner weather today?', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontFamily: 'Inter')),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: Mood.defaultMoods.map((mood) {
              final isSelected = selectedMood?.type == mood.type;
              return GestureDetector(
                onTap: () => ref.read(selectedMoodProvider.notifier).selectMood(mood),
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accentSunset : Colors.transparent,
                        shape: BoxShape.circle,
                        border: isSelected ? Border.all(color: AppColors.primaryGolden, width: 2) : null,
                      ),
                      child: Center(child: Text(mood.emoji, style: const TextStyle(fontSize: 24))),
                    ),
                    const SizedBox(height: 8),
                    Text(mood.label, style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontFamily: 'Inter', fontWeight: FontWeight.w500)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
