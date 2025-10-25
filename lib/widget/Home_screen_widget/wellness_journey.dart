import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../Screens/Pages/Meditation_page.dart';


class WellnessJourneyItem {
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const WellnessJourneyItem({
    required this.title,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.onTap,
  });

  static List<WellnessJourneyItem> getItems(BuildContext context) => [
    WellnessJourneyItem(
      title: 'Breathing Exercise',
      icon: LucideIcons.wind,
      backgroundColor: AppColors.accentSunset,
      iconColor: AppColors.primaryGolden,
      onTap: () {
        // Navigate to breathing exercise page
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Breathing Exercise - Coming Soon!')),
        );
      },
    ),
    WellnessJourneyItem(
      title: 'Meditation',
      icon: LucideIcons.heart,
      backgroundColor: AppColors.accentSage.withOpacity(0.3),
      iconColor: AppColors.sageGreen,
      onTap: () {
        // Navigate to meditation page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MeditationPage(), // Make sure to import MeditationPage
          ),
        );
      },
    ),
    WellnessJourneyItem(
      title: 'Talk',
      icon: LucideIcons.messageCircle,
      backgroundColor: AppColors.cardBackgroundWhite,
      iconColor: AppColors.primaryGolden,
      onTap: () {
        // Navigate to talk/chat page
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Talk Feature - Coming Soon!')),
        );
      },
    ),
    WellnessJourneyItem(
      title: 'Sleep',
      icon: LucideIcons.moon,
      backgroundColor: AppColors.accentSunset,
      iconColor: AppColors.primaryGolden,
      onTap: () {
        // Navigate to sleep page
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sleep Feature - Coming Soon!')),
        );
      },
    ),
  ];
}

class WellnessJourney extends StatelessWidget {
  const WellnessJourney({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
              'Wellness Journey',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  fontFamily: 'Inter'
              )
          ),
        ),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: WellnessJourneyItem.getItems(context).length,
            itemBuilder: (context, index) {
              final item = WellnessJourneyItem.getItems(context)[index];
              return GestureDetector(
                onTap: item.onTap,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  width: 100,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: item.backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.primaryGolden.withOpacity(0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 2)
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                            item.icon,
                            color: item.iconColor,
                            size: 20
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Inter'
                          )
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: index == 0 ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: index == 0 ? AppColors.primaryGolden : AppColors.primaryGolden.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

