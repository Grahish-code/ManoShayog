import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app_colors.dart';


class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});
  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  int quoteIndex = 0;
  String selectedFilter = 'All';
  final quotes = [
    '"Peace comes from within. Do not seek it without." — Buddha',
    '"Happiness is not something ready-made. It comes from your own actions." — Dalai Lama',
    '"Start each day with a positive thought and a grateful heart."',
  ];
  final TextEditingController postController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.headerGradientStart,
                  AppColors.headerGradientMid,
                  AppColors.headerGradientEnd,
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row - Notification bell (left) and Settings (right)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Notification bell
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: AppColors.headerText,
                          size: 20,
                        ),
                      ),

                      // Settings icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.settings_outlined,
                          color: AppColors.headerText,
                          size: 20,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Bottom row - Large flower icon + Title and tagline
                  Row(
                    children: [
                      // Large circular flower icon
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🌸', // Flower emoji
                            style: TextStyle(fontSize: 24),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Title and tagline
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Share',
                              style: TextStyle(
                                color: AppColors.headerText,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Inter',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Spread positivity with the community',
                              style: TextStyle(
                                color: AppColors.headerText.withOpacity(0.9),
                                fontSize: 13,
                                fontFamily: 'Inter',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),


          // Main content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Column(
                children: [
                  // Quote of the Day card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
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
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryGolden,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                LucideIcons.bookOpen,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Quote of the Day',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          quotes[quoteIndex],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  quoteIndex = (quoteIndex - 1 + quotes.length) % quotes.length;
                                });
                              },
                              child: const Icon(LucideIcons.chevronLeft, color: AppColors.textSecondary),
                            ),
                            Row(
                              children: List.generate(
                                quotes.length,
                                    (i) => Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: i == quoteIndex ? 20 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: i == quoteIndex
                                        ? AppColors.primaryGolden
                                        : AppColors.primaryGolden.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  quoteIndex = (quoteIndex + 1) % quotes.length;
                                });
                              },
                              child: const Icon(LucideIcons.chevronRight, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Post input box
                  // Container(
                  //   width: double.infinity,
                  //   padding: const EdgeInsets.all(16),
                  //   decoration: BoxDecoration(
                  //     color: AppColors.cardBackgroundWhite,
                  //     borderRadius: BorderRadius.circular(16),
                  //     border: Border.all(color: AppColors.cardBorder, width: 1),
                  //   ),
                  //   child: Column(
                  //     children: [
                  //       TextField(
                  //         controller: postController,
                  //         maxLength: null, // Remove the default counter
                  //         maxLines: null,
                  //         decoration: InputDecoration(
                  //           hintText: 'Let your thoughts Fly...',
                  //           hintStyle: TextStyle(
                  //             color: AppColors.textSecondary.withOpacity(0.6), // Lighter hint text
                  //             fontSize: 16,
                  //             fontFamily: 'Inter',
                  //           ),
                  //           border: InputBorder.none,
                  //           counterText: '', // Hide default counter
                  //         ),
                  //         onChanged: (value) {
                  //           // Trigger rebuild to update character count
                  //           setState(() {});
                  //         },
                  //       ),
                  //       const SizedBox(height: 12),
                  //       Row(
                  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //         children: [
                  //           Row(
                  //             children: [
                  //               // Image Button
                  //               Container(
                  //                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  //                 decoration: BoxDecoration(
                  //                   color: const Color(0xFFE8F5E8), // Light green background
                  //                   borderRadius: BorderRadius.circular(20),
                  //                 ),
                  //                 child: Row(
                  //                   mainAxisSize: MainAxisSize.min,
                  //                   children: [
                  //                     Icon(
                  //                       LucideIcons.image,
                  //                       size: 16,
                  //                       color: const Color(0xFF4CAF50), // Green color
                  //                     ),
                  //                     const SizedBox(width: 4),
                  //                     Text(
                  //                       'Image',
                  //                       style: TextStyle(
                  //                         color: const Color(0xFF4CAF50),
                  //                         fontSize: 12,
                  //                         fontFamily: 'Inter',
                  //                         fontWeight: FontWeight.w500,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //               const SizedBox(width: 8),
                  //
                  //               // Emoji Button
                  //               Container(
                  //                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  //                 decoration: BoxDecoration(
                  //                   color: const Color(0xFFFFF3CD), // Light yellow background
                  //                   borderRadius: BorderRadius.circular(20),
                  //                 ),
                  //                 child: Row(
                  //                   mainAxisSize: MainAxisSize.min,
                  //                   children: [
                  //                     Icon(
                  //                       LucideIcons.smile,
                  //                       size: 16,
                  //                       color: const Color(0xFFFF9800), // Orange color
                  //                     ),
                  //                     const SizedBox(width: 4),
                  //                     Text(
                  //                       'Emoji',
                  //                       style: TextStyle(
                  //                         color: const Color(0xFFFF9800),
                  //                         fontSize: 12,
                  //                         fontFamily: 'Inter',
                  //                         fontWeight: FontWeight.w500,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //               const SizedBox(width: 8),
                  //
                  //               // Affirmation Button
                  //               Container(
                  //                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  //                 decoration: BoxDecoration(
                  //                   color: const Color(0xFFE3F2FD), // Light blue background
                  //                   borderRadius: BorderRadius.circular(20),
                  //                 ),
                  //                 child: Row(
                  //                   mainAxisSize: MainAxisSize.min,
                  //                   children: [
                  //                     Icon(
                  //                       LucideIcons.heart,
                  //                       size: 16,
                  //                       color: const Color(0xFF2196F3), // Blue color
                  //                     ),
                  //                     const SizedBox(width: 4),
                  //                     Text(
                  //                       'Affirmation',
                  //                       style: TextStyle(
                  //                         color: const Color(0xFF2196F3),
                  //                         fontSize: 12,
                  //                         fontFamily: 'Inter',
                  //                         fontWeight: FontWeight.w500,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //
                  //           // Character Counter and Send Button
                  //           Row(
                  //             children: [
                  //               Text(
                  //                 '${postController.text.length}/280',
                  //                 style: TextStyle(
                  //                   color: postController.text.length > 240
                  //                       ? Colors.red
                  //                       : AppColors.textSecondary,
                  //                   fontSize: 12,
                  //                   fontFamily: 'Inter',
                  //                 ),
                  //               ),
                  //               const SizedBox(width: 8),
                  //               IconButton(
                  //                 icon: Icon(
                  //                   LucideIcons.send,
                  //                   color: postController.text.isNotEmpty
                  //                       ? AppColors.cardBackgroundWhite
                  //                       : AppColors.textSecondary,
                  //                 ),
                  //                 onPressed: postController.text.isNotEmpty
                  //                     ? () {
                  //                   // TODO: Submit post
                  //                 }
                  //                     : null,
                  //               ),
                  //             ],
                  //           ),
                  //         ],
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackgroundWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder, width: 1),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: postController,
                          maxLength: null, // Remove the default counter
                          maxLines: null,
                          decoration: InputDecoration(
                            hintText: 'Let your thoughts Fly...',
                            hintStyle: TextStyle(
                              color: AppColors.textSecondary.withOpacity(0.6), // Lighter hint text
                              fontSize: 16,
                              fontFamily: 'Inter',
                            ),
                            border: InputBorder.none,
                            counterText: '', // Hide default counter
                          ),
                          onChanged: (value) {
                            // Trigger rebuild to update character count
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 12),

                        // Row to split left and right corners
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left corner: Images & Videos buttons grouped horizontally
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  // Image Button
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F5E8), // Light green background
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.image,
                                          size: 14,
                                          color: const Color(0xFF4CAF50), // Green color
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          'Image',
                                          style: TextStyle(
                                            color: const Color(0xFF4CAF50),
                                            fontSize: 11,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Videos Button
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE3F2FD), // Light blue background
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.heart,
                                          size: 14,
                                          color: const Color(0xFF2196F3), // Blue color
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          'Videos',
                                          style: TextStyle(
                                            color: const Color(0xFF2196F3),
                                            fontSize: 11,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Right corner: Character counter and Send button
                            Row(
                              children: [
                                Text(
                                  '${postController.text.length}/280',
                                  style: TextStyle(
                                    color: postController.text.length > 240
                                        ? Colors.red
                                        : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: postController.text.isNotEmpty
                                        ? const LinearGradient(
                                      colors: [
                                        AppColors.headerGradientStart,
                                        AppColors.headerGradientEnd,
                                      ],
                                    )
                                        : null,
                                    color: postController.text.isEmpty
                                        ? AppColors.textSecondary.withOpacity(0.3)
                                        : null,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      LucideIcons.send,
                                      color: postController.text.isNotEmpty
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      size: 18,
                                    ),
                                    onPressed: postController.text.isNotEmpty
                                        ? () {
                                      // TODO: Submit post
                                    }
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 24),


                  // Community Posts (sample)
                  Column(
                    children: [
                      _buildPostCard(
                        avatar: '👤',
                        userName: 'Maya P.',
                        timeAgo: '3h ago',
                        content: '"You are never too old to set another goal or to dream a new dream." — Maya Angelou ✨ This quote resonates so deeply with me today.',
                        type: 'quote',
                        likes: 28,
                        comments: 3,
                      ),
                      _buildPostCard(
                        avatar: '👤',
                        userName: 'Alex K.',
                        timeAgo: '5h ago',
                        content: 'Week 2 of morning journaling complete! 🖋️ Writing down 3 gratitudes each morning has shifted my entire perspective. Small habits, big changes! 🌱',
                        type: 'progress',
                        likes: 19,
                        comments: 8,
                      ),
                      _buildPostCard(
                        avatar: '👤',
                        userName: 'Sarah M.',
                        timeAgo: '8h ago',
                        content: 'Today’s affirmation: "I am worthy of love, peace, and happiness." Sometimes we need to remind ourselves of our inherent worth. You matter! 💕',
                        type: 'affirmation',
                        likes: 42,
                        comments: 6,
                      ),
                      _buildPostCard(
                        avatar: '👤',
                        userName: 'Riley S.',
                        timeAgo: '12h ago',
                        content: 'Mindful breathing tip: Try the 4-7-8 technique. Inhale for 4, hold for 7, exhale for 8. 🧘 It helps calm the nervous system.',
                        type: 'tip',
                        likes: 34,
                        comments: 2,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard({
    required String avatar,
    required String userName,
    required String timeAgo,
    required String content,
    required String type,
    required int likes,
    required int comments,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGolden.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.accentSage.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text(avatar, style: const TextStyle(fontSize: 16))),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(userName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(timeAgo, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(LucideIcons.heart, size: 16, color: Colors.red),
              const SizedBox(width: 4),
              Text(likes.toString()),
              const SizedBox(width: 16),
              Icon(LucideIcons.messageCircle, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(comments.toString()),
              const Spacer(),
              IconButton(
                icon: const Icon(LucideIcons.share2),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
