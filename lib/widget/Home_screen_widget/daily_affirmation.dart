import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app_colors.dart';
import '../../providers/user_data_provider.dart';

class QuotesForYou extends ConsumerStatefulWidget {
  const QuotesForYou({super.key});

  @override
  ConsumerState<QuotesForYou> createState() => _QuotesForYouState();
}

class _QuotesForYouState extends ConsumerState<QuotesForYou> {
  PageController _pageController = PageController();
  int currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quotes = ref.watch(userQuotesProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.accentSunset,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGolden,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('💭', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Quotes For You',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGolden,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${DateTime.now().day}',
                  style: TextStyle(
                    color: AppColors.headerText,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quote Content
          if (quotes.isEmpty)
            Text(
              'No quotes available at the moment.',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                height: 1.4,
                fontFamily: 'Inter',
              ),
            )
          else
            Column(
              children: [
                SizedBox(
                  height: 100, // Increased height for quote + author
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        currentIndex = index;
                      });
                    },
                    itemCount: quotes.length,
                    itemBuilder: (context, index) {
                      final quote = quotes[index];

                      return Container(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '"${quote.quote}"',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                height: 1.4,
                                fontFamily: 'Inter',
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '— ${quote.author}',
                              style: TextStyle(
                                color: AppColors.textPrimary.withOpacity(0.8),
                                fontSize: 12,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Navigation dots and arrows (only show if more than 1 quote)
                if (quotes.length > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Previous arrow
                      GestureDetector(
                        onTap: currentIndex > 0
                            ? () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                            : null,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: currentIndex > 0
                                ? AppColors.primaryGolden.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios,
                            size: 16,
                            color: currentIndex > 0
                                ? AppColors.primaryGolden
                                : AppColors.primaryGolden.withOpacity(0.3),
                          ),
                        ),
                      ),

                      // Dots indicator
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          quotes.length > 5 ? 5 : quotes.length,
                              (index) {
                            bool isActive;
                            if (quotes.length <= 5) {
                              isActive = index == currentIndex;
                            } else {
                              if (currentIndex < 2) {
                                isActive = index == currentIndex;
                              } else if (currentIndex > quotes.length - 3) {
                                isActive = index == (4 - (quotes.length - 1 - currentIndex));
                              } else {
                                isActive = index == 2;
                              }
                            }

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
                          },
                        ),
                      ),

                      // Next arrow
                      GestureDetector(
                        onTap: currentIndex < quotes.length - 1
                            ? () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                            : null,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: currentIndex < quotes.length - 1
                                ? AppColors.primaryGolden.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: currentIndex < quotes.length - 1
                                ? AppColors.primaryGolden
                                : AppColors.primaryGolden.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ],
                  ),

                // Just dots for single quote
                if (quotes.length == 1)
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
            ),
        ],
      ),
    );
  }
}
