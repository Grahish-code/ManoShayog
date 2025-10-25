import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_colors.dart';
import '../../providers/user_data_provider.dart';

class ActivityHelper {
  // Predefined color palette from AppColors
  static final List<Color> _colors = [
    AppColors.accentSunset,
    AppColors.accentSage.withOpacity(0.3),
    AppColors.cardBackground,
    AppColors.cardBackgroundWhite,
    AppColors.warmAmber.withOpacity(0.2),
    AppColors.primaryGolden.withOpacity(0.1),
  ];

  // Predefined icon set
  static final List<IconData> _icons = [
    LucideIcons.heart,
    LucideIcons.bookOpen,
    LucideIcons.footprints,
    LucideIcons.music,
    LucideIcons.palette,
    LucideIcons.wind,
    LucideIcons.moon,
    LucideIcons.messageCircle,
    LucideIcons.smile,
    LucideIcons.gamepad2,
    LucideIcons.star,
    LucideIcons.coffee,
    LucideIcons.camera,
    LucideIcons.headphones,
    LucideIcons.activity,
  ];

  static ActivityTheme getActivityTheme(String name, int index, List<String> allActivityNames) {
    // Smart assignment based on activity content
    IconData icon = _getSmartIcon(name);
    Color backgroundColor = _getSmartBackgroundColor(name);
    Color iconColor = _getSmartIconColor(name);

    // Ensure no consecutive duplicates
    if (index > 0) {
      final prevTheme = getActivityTheme(allActivityNames[index - 1], index - 1, allActivityNames);

      // If icon is same as previous, use fallback
      if (icon == prevTheme.icon) {
        icon = _getAlternativeIcon(icon, index);
      }

      // If background color is same as previous, use fallback
      if (backgroundColor == prevTheme.backgroundColor) {
        backgroundColor = _getAlternativeColor(backgroundColor, index);
      }
    }

    return ActivityTheme(
      icon: icon,
      backgroundColor: backgroundColor,
      iconColor: iconColor,
    );
  }

  static IconData _getSmartIcon(String name) {
    final lowercaseName = name.toLowerCase();
    if (lowercaseName.contains('journal') || lowercaseName.contains('write')) return LucideIcons.bookOpen;
    if (lowercaseName.contains('yoga') || lowercaseName.contains('meditation')) return LucideIcons.heart;
    if (lowercaseName.contains('walk') || lowercaseName.contains('exercise') || lowercaseName.contains('run')) return LucideIcons.footprints;
    if (lowercaseName.contains('music') || lowercaseName.contains('song') || lowercaseName.contains('listen')) return LucideIcons.music;
    if (lowercaseName.contains('art') || lowercaseName.contains('draw') || lowercaseName.contains('paint')) return LucideIcons.palette;
    if (lowercaseName.contains('breath') || lowercaseName.contains('breathing')) return LucideIcons.wind;
    if (lowercaseName.contains('sleep') || lowercaseName.contains('rest')) return LucideIcons.moon;
    if (lowercaseName.contains('read') || lowercaseName.contains('book')) return LucideIcons.bookOpen;
    if (lowercaseName.contains('talk') || lowercaseName.contains('chat') || lowercaseName.contains('speak')) return LucideIcons.messageCircle;
    if (lowercaseName.contains('game') || lowercaseName.contains('play')) return LucideIcons.gamepad2;
    if (lowercaseName.contains('smile') || lowercaseName.contains('laugh') || lowercaseName.contains('happy')) return LucideIcons.smile;
    if (lowercaseName.contains('photo') || lowercaseName.contains('picture')) return LucideIcons.camera;
    if (lowercaseName.contains('coffee') || lowercaseName.contains('tea') || lowercaseName.contains('drink')) return LucideIcons.coffee;
    return LucideIcons.activity; // Default
  }

  static Color _getSmartBackgroundColor(String name) {
    final lowercaseName = name.toLowerCase();
    if (lowercaseName.contains('journal') || lowercaseName.contains('read') || lowercaseName.contains('write')) return AppColors.cardBackground;
    if (lowercaseName.contains('yoga') || lowercaseName.contains('meditation') || lowercaseName.contains('calm')) return AppColors.accentSage.withOpacity(0.3);
    if (lowercaseName.contains('music') || lowercaseName.contains('art') || lowercaseName.contains('creative')) return AppColors.accentSunset;
    if (lowercaseName.contains('exercise') || lowercaseName.contains('walk') || lowercaseName.contains('active')) return AppColors.warmAmber.withOpacity(0.2);
    if (lowercaseName.contains('sleep') || lowercaseName.contains('rest') || lowercaseName.contains('relax')) return AppColors.primaryGolden.withOpacity(0.1);
    return AppColors.cardBackgroundWhite; // Default
  }

  static Color _getSmartIconColor(String name) {
    final lowercaseName = name.toLowerCase();
    if (lowercaseName.contains('yoga') || lowercaseName.contains('meditation') || lowercaseName.contains('nature')) {
      return AppColors.sageGreen;
    }
    if (lowercaseName.contains('energy') || lowercaseName.contains('active') || lowercaseName.contains('exercise')) {
      return AppColors.warmAmber;
    }
    return AppColors.primaryGolden; // Default
  }

  static IconData _getAlternativeIcon(IconData currentIcon, int index) {
    final availableIcons = _icons.where((icon) => icon != currentIcon).toList();
    return availableIcons[index % availableIcons.length];
  }

  static Color _getAlternativeColor(Color currentColor, int index) {
    final availableColors = _colors.where((color) => color != currentColor).toList();
    return availableColors[index % availableColors.length];
  }
}

class ActivityTheme {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  ActivityTheme({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}

class ActivitiesSection extends ConsumerStatefulWidget {
  const ActivitiesSection({super.key});

  @override
  ConsumerState<ActivitiesSection> createState() => _ActivitiesSectionState();
}

class _ActivitiesSectionState extends ConsumerState<ActivitiesSection> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Calculate current page based on scroll position
    // Each item is 100 width + 16 margin = 116 total width
    const itemWidth = 116.0;
    final scrollOffset = _scrollController.offset;
    final newPage = (scrollOffset / itemWidth).round();

    if (newPage != _currentPage) {
      setState(() {
        _currentPage = newPage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userDataAsync = ref.watch(userDataProvider);
    final activities = ref.watch(userActivitiesProvider);
    final dailyActivities = ref.watch(userDailyActivitiesProvider);
    final allActivities = [...activities, ...dailyActivities];

    // Create activity names list for consecutive checking
    final activityNames = allActivities.map((activity) => activity.name).toList();

    // Calculate number of pages (4 dots max, each representing ~3 items)
    final totalPages = (allActivities.length / 3).ceil().clamp(0, 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
              'Activities',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  fontFamily: 'Inter'
              )
          ),
        ),
        if (allActivities.isEmpty && userDataAsync.isLoading)
          Container(
            height: 130,
            child: Center(
                child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGolden)
                )
            ),
          )
        else if (allActivities.isEmpty)
          Container(
            height: 130,
            child: Center(
                child: Text(
                    'No activities found',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontFamily: 'Inter'
                    )
                )
            ),
          )
        else
          SizedBox(
            height: 130,
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemCount: allActivities.length,
              itemBuilder: (context, index) {
                final activity = allActivities[index];
                final theme = ActivityHelper.getActivityTheme(
                    activity.name,
                    index,
                    activityNames
                );

                return Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.backgroundColor,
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
                          color: theme.iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                            theme.icon,
                            color: theme.iconColor,
                            size: 20
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        activity.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Inter'
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
        // Dynamic dot indicator based on scroll position
        if (allActivities.isNotEmpty && totalPages > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(totalPages, (index) {
              // Calculate if this dot should be active based on current scroll position
              final itemsPerPage = 3;
              final startItem = index * itemsPerPage;
              final endItem = ((index + 1) * itemsPerPage).clamp(0, allActivities.length);
              final currentItemIndex = (_currentPage).clamp(0, allActivities.length - 1);
              final isActive = currentItemIndex >= startItem && currentItemIndex < endItem;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primaryGolden
                      : AppColors.primaryGolden.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          )
        else if (allActivities.isNotEmpty)
        // Single dot for few items
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 20,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.primaryGolden,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
