import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../Screens/Pages/Meditation_page.dart';
import '../../Screens/Pages/game_page.dart';
import '../../Screens/Pages/song_page.dart';


class WellnessJourneyItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const WellnessJourneyItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.onTap,
  });

  static List<WellnessJourneyItem> getItems(BuildContext context) => [
    WellnessJourneyItem(
      title: 'Songs',
      subtitle: 'AI suggested songs for you',
      icon: LucideIcons.music,
      backgroundColor: AppColors.accentSunset,
      iconColor: AppColors.primaryGolden,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SongsPage(),
          ),
        );
      },
    ),
    WellnessJourneyItem(
      title: 'Games',
      subtitle: 'Fun games to boost mood',
      icon: LucideIcons.gamepad2,
      backgroundColor: AppColors.primaryGolden.withOpacity(0.15),
      iconColor: AppColors.primaryGolden,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GamesPage(),
          ),
        );
      },
    ),
    WellnessJourneyItem(
      title: 'Meditation',
      subtitle: 'Guided sessions for peace',
      icon: LucideIcons.heart,
      backgroundColor: AppColors.accentSage.withOpacity(0.3),
      iconColor: AppColors.sageGreen,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MeditationPage(),
          ),
        );
      },
    ),
    WellnessJourneyItem(
      title: 'Sleep',
      subtitle: 'Relaxing sounds for sleep',
      icon: LucideIcons.moon,
      backgroundColor: AppColors.accentSunset,
      iconColor: AppColors.primaryGolden,
      onTap: () {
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
    final items = WellnessJourneyItem.getItems(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),

          child: GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: 8),  // Add this line
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: item.onTap,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(1),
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
                            size: 22
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter'
                          )
                      ),
                      const SizedBox(height: 4),
                      Text(
                          item.subtitle,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: AppColors.textPrimary.withOpacity(0.6),
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Inter',
                              height: 1.3
                          )
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}