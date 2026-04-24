// Add to pubspec.yaml:
// dependencies:
//   youtube_player_flutter: ^9.0.3
//   http: ^1.1.0
//   flutter_riverpod: ^2.4.0

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import '../../providers/user_data_provider.dart';
import '../../app_colors.dart';

// YouTube Data API Key - Replace with your own from Google Cloud Console
const String YOUTUBE_API_KEY = 'AIzaSyDUYytnnWgh2JYUkmsaI_-8oql7UY1nTqw';

// Notifier class to manage currently playing song state
class CurrentPlayingSongNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setSong(String? songKey) {
    state = songKey;
  }

  void clear() {
    state = null;
  }
}

// Provider using NotifierProvider (modern approach)
final currentPlayingSongProvider =
NotifierProvider<CurrentPlayingSongNotifier, String?>(
  CurrentPlayingSongNotifier.new,
);

class SongsPage extends ConsumerWidget {
  const SongsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(userSongsProvider);
    final userDataAsync = ref.watch(userDataProvider);
    final currentPlayingSong = ref.watch(currentPlayingSongProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: BoxDecoration(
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
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () {
                            ref.read(currentPlayingSongProvider.notifier).clear();
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            LucideIcons.arrowLeft,
                            color: AppColors.headerText,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          LucideIcons.music,
                          color: AppColors.headerText,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Songs For You',
                            softWrap: true,
                            style: TextStyle(
                              color: AppColors.headerText,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Curated music to lift your spirits',
                      style: TextStyle(
                        color: AppColors.headerText.withOpacity(0.9),
                        fontSize: 14,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: SafeArea(
              top: false,
              child: userDataAsync.when(
                data: (userData) {
                  if (songs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.music,
                            size: 64,
                            color: AppColors.primaryGolden.withOpacity(0.5),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No songs available yet',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16,
                              fontFamily: 'Inter',
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Complete your profile to get personalized recommendations',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary.withOpacity(0.7),
                              fontSize: 14,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.all(20),
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final song = songs[index];
                      final songKey = '${song.title}_${song.artist}';
                      final isPlaying = currentPlayingSong == songKey;

                      return Container(
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackgroundWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isPlaying
                                ? AppColors.primaryGolden
                                : AppColors.cardBorder,
                            width: isPlaying ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGolden.withOpacity(0.08),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Music icon
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.accentSunset,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  LucideIcons.music,
                                  color: AppColors.primaryGolden,
                                  size: 28,
                                ),
                              ),
                              SizedBox(width: 16),
                              // Song details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      song.title,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          LucideIcons.user,
                                          size: 14,
                                          color: AppColors.textSecondary,
                                        ),
                                        SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            song.artist,
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Inter',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (song.description.isNotEmpty) ...[
                                      SizedBox(height: 8),
                                      Text(
                                        song.description,
                                        style: TextStyle(
                                          color: AppColors.textSecondary
                                              .withOpacity(0.8),
                                          fontSize: 13,
                                          fontFamily: 'Inter',
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              // Play button
                              GestureDetector(
                                onTap: () async {
                                  await _searchAndPlaySong(
                                    context,
                                    ref,
                                    song.title,
                                    song.artist,
                                    songKey,
                                  );
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isPlaying
                                        ? AppColors.primaryGolden
                                        : AppColors.primaryGolden
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Icon(
                                    isPlaying
                                        ? LucideIcons.pause
                                        : LucideIcons.play,
                                    color: isPlaying
                                        ? Colors.white
                                        : AppColors.primaryGolden,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGolden,
                  ),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.circle,
                        size: 64,
                        color: AppColors.callEnding.withOpacity(0.5),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Error loading songs',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontFamily: 'Inter',
                        ),
                      ),
                      SizedBox(height: 8),
                      TextButton(
                        onPressed: () => ref.refresh(userDataProvider),
                        child: Text(
                          'Retry',
                          style: TextStyle(
                            color: AppColors.primaryGolden,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _searchAndPlaySong(
      BuildContext context,
      WidgetRef ref,
      String title,
      String artist,
      String songKey,
      ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundWhite,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primaryGolden),
              SizedBox(height: 16),
              Text(
                'Searching for song...',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final videoId = await _searchYouTube(title, artist);
      Navigator.pop(context);

      if (videoId != null) {
        ref.read(currentPlayingSongProvider.notifier).setSong(songKey);

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => YouTubePlayerWidget(
            videoId: videoId,
            title: title,
            artist: artist,
            onClose: () {
              ref.read(currentPlayingSongProvider.notifier).clear();
            },
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not find song on YouTube'),
            backgroundColor: AppColors.callEnding,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error searching for song: $e'),
          backgroundColor: AppColors.callEnding,
        ),
      );
    }
  }

  // ============================================================================
  // IMPROVED SEARCH METHOD - TITLE FOCUSED
  // ============================================================================
  Future<String?> _searchYouTube(String title, String artist) async {
    print('\n🎵 ============================================');
    print('🎵 Searching for: "$title" by "$artist"');
    print('🎵 ============================================\n');

    // Strategy 1: Title only (MOST RELIABLE for correct titles)
    print('📍 Strategy 1: Title only');
    String? videoId = await _trySearch(title, title, artist);
    if (videoId != null) {
      print('✅ SUCCESS: Found using title only!');
      return videoId;
    }

    // Strategy 2: Title + "official"
    print('\n📍 Strategy 2: Title + official');
    videoId = await _trySearch('$title official', title, artist);
    if (videoId != null) {
      print('✅ SUCCESS: Found using title + official!');
      return videoId;
    }

    // Strategy 3: Title + Artist (only if search hasn't worked yet)
    print('\n📍 Strategy 3: Title + Artist');
    videoId = await _trySearch('$title $artist', title, artist);
    if (videoId != null) {
      print('✅ SUCCESS: Found using title + artist!');
      return videoId;
    }

    // Strategy 4: Title + "full song"
    print('\n📍 Strategy 4: Title + full song');
    videoId = await _trySearch('$title full song', title, artist);
    if (videoId != null) {
      print('✅ SUCCESS: Found using title + full song!');
      return videoId;
    }

    // Strategy 5: Title + "music video"
    print('\n📍 Strategy 5: Title + music video');
    videoId = await _trySearch('$title music video', title, artist);
    if (videoId != null) {
      print('✅ SUCCESS: Found using title + music video!');
      return videoId;
    }

    print('\n❌ FAILED: All search strategies exhausted');
    return null;
  }

  Future<String?> _trySearch(
      String query,
      String title,
      String artist,
      ) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url = 'https://www.googleapis.com/youtube/v3/search?'
          'part=snippet&'
          'q=$encodedQuery&'
          'type=video&'
          'maxResults=10&'
          'order=relevance&'
          'key=$YOUTUBE_API_KEY';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['items'] != null && data['items'].isNotEmpty) {
          print('   ✓ Found ${data['items'].length} results for: "$query"');

          final videoIds = (data['items'] as List)
              .map((item) => item['id']['videoId'] as String)
              .toList();

          final bestVideoId = await _selectBestVideo(
            videoIds,
            title,
            artist,
            data['items'],
          );

          return bestVideoId;
        } else {
          print('   ✗ No results for: "$query"');
        }
      } else if (response.statusCode == 403) {
        print('   ❌ API Error 403: Quota exceeded or invalid key');
        print('   Response: ${response.body}');
      } else {
        print('   ❌ API Error ${response.statusCode}');
        print('   Response: ${response.body}');
      }
      return null;
    } catch (e) {
      print('   💥 Exception in search: $e');
      return null;
    }
  }

  // ============================================================================
  // INTELLIGENT SCORING SYSTEM - TITLE IS KING
  // ============================================================================
  Future<String?> _selectBestVideo(
      List<String> videoIds,
      String title,
      String artist,
      List<dynamic> searchItems,
      ) async {
    try {
      final videoDetails = await _getVideoDetails(videoIds);

      double bestScore = 0;
      String? bestVideoId;

      print('\n   🔍 Scoring ${videoIds.length} videos:\n');

      for (int i = 0; i < videoIds.length; i++) {
        final videoId = videoIds[i];
        final searchSnippet = searchItems[i]['snippet'];
        final details = videoDetails[videoId];

        if (details == null) continue;

        double score = 0;

        final videoTitle = searchSnippet['title'].toString().toLowerCase();
        final channelTitle = searchSnippet['channelTitle'].toString().toLowerCase();
        final normalizedTitle = title.toLowerCase();
        final normalizedArtist = artist.toLowerCase();

        print('   📹 Video ${i + 1}: ${videoTitle.substring(0, min(60, videoTitle.length))}${videoTitle.length > 60 ? "..." : ""}');

        // === SCORING SYSTEM (Title-focused) ===

        // 1. EXACT OR NEAR-EXACT TITLE MATCH (50 points - HIGHEST PRIORITY)
        if (videoTitle.contains(normalizedTitle)) {
          score += 35;
          print('      ✓ Full title match: +35');
        } else {
          // Check word-by-word matching
          final titleWords = normalizedTitle.split(' ').where((w) => w.length > 2).toList();
          int matchedWords = 0;
          for (var word in titleWords) {
            if (videoTitle.contains(word)) {
              matchedWords++;
            }
          }
          if (titleWords.isNotEmpty) {
            final partialScore = (matchedWords / titleWords.length) * 30;
            score += partialScore;
            print('      ✓ Partial title match ($matchedWords/${titleWords.length} words): +${partialScore.toStringAsFixed(1)}');
          }
        }

        // 2. OFFICIAL INDICATORS (20 points)
        if (videoTitle.contains('official video') ||
            videoTitle.contains('official music video')) {
          score += 12;
          print('      ✓ Official video: +12');
        } else if (videoTitle.contains('official audio')) {
          score += 10;
          print('      ✓ Official audio: +10');
        } else if (videoTitle.contains('official')) {
          score += 8;
          print('      ✓ Official: +8');
        }

        // 3. TRUSTED CHANNEL (15 points)
        if (channelTitle.contains('vevo')) {
          score += 10;
          print('      ✓ VEVO channel: +10');
        } else if (channelTitle.contains('t-series') ||
            channelTitle.contains('tseries')) {
          score += 10;
          print('      ✓ T-Series channel: +10');
        } else if (channelTitle.contains('sony music') ||
            channelTitle.contains('zee music')) {
          score += 9;
          print('      ✓ Major music label: +9');
        } else if (artist.isNotEmpty && channelTitle.contains(normalizedArtist)) {
          score += 8;
          print('      ✓ Artist channel: +8');
        } else if (channelTitle.contains('official')) {
          score += 6;
          print('      ✓ Official channel: +6');
        }

        // 4. VIDEO DURATION (10 points)
        final duration = _parseDuration(details['contentDetails']?['duration']);
        if (duration != null) {
          if (duration >= 120 && duration <= 480) { // 2-8 minutes
            score += 10;
            print('      ✓ Perfect duration (${_formatDuration(duration)}): +10');
          } else if (duration >= 60 && duration <= 600) { // 1-10 minutes
            score += 6;
            print('      ✓ Good duration (${_formatDuration(duration)}): +6');
          } else {
            print('      ✗ Duration out of range (${_formatDuration(duration)}): 0');
          }
        }

        // 5. VIEW COUNT (10 points)
        final viewCount = int.tryParse(
            details['statistics']?['viewCount'] ?? '0'
        ) ?? 0;
        if (viewCount > 50000000) {
          score += 10;
          print('      ✓ Very high views (${_formatViews(viewCount)}): +10');
        } else if (viewCount > 10000000) {
          score += 8;
          print('      ✓ High views (${_formatViews(viewCount)}): +8');
        } else if (viewCount > 1000000) {
          score += 5;
          print('      ✓ Good views (${_formatViews(viewCount)}): +5');
        } else if (viewCount > 100000) {
          score += 3;
          print('      ✓ Moderate views (${_formatViews(viewCount)}): +3');
        }

        // 6. NEGATIVE SCORING (Remove bad content)
        if (videoTitle.contains('cover') && !videoTitle.contains('official')) {
          score -= 15;
          print('      ✗ Cover version: -15');
        }
        if (videoTitle.contains('karaoke')) {
          score -= 20;
          print('      ✗ Karaoke: -20');
        }
        if (videoTitle.contains('instrumental')) {
          score -= 15;
          print('      ✗ Instrumental: -15');
        }
        if (videoTitle.contains('reaction')) {
          score -= 25;
          print('      ✗ Reaction video: -25');
        }
        if (videoTitle.contains('tutorial') || videoTitle.contains('lesson')) {
          score -= 25;
          print('      ✗ Tutorial: -25');
        }
        if (videoTitle.contains('remix') && !videoTitle.contains('official')) {
          score -= 8;
          print('      ✗ Remix: -8');
        }
        if (videoTitle.contains('lyrics only')) {
          score -= 5;
          print('      ✗ Lyrics only: -5');
        }

        // Update best video
        if (score > bestScore) {
          bestScore = score;
          bestVideoId = videoId;
        }

        print('      📊 TOTAL SCORE: ${score.toStringAsFixed(1)}\n');
      }

      print('   🏆 ============================================');
      print('   🏆 WINNER: Score ${bestScore.toStringAsFixed(1)}');
      print('   🏆 ============================================\n');

      return bestVideoId;
    } catch (e) {
      print('   ❌ Error in scoring: $e');
      return videoIds.isNotEmpty ? videoIds[0] : null;
    }
  }

  // ============================================================================
  // HELPER FUNCTIONS
  // ============================================================================

  Future<Map<String, dynamic>> _getVideoDetails(List<String> videoIds) async {
    try {
      final ids = videoIds.join(',');
      final url = 'https://www.googleapis.com/youtube/v3/videos?'
          'part=contentDetails,statistics,snippet&'
          'id=$ids&'
          'key=$YOUTUBE_API_KEY';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<String, dynamic> videoMap = {};

        for (var item in data['items']) {
          videoMap[item['id']] = item;
        }

        return videoMap;
      }
      return {};
    } catch (e) {
      print('   ❌ Error fetching video details: $e');
      return {};
    }
  }

  int? _parseDuration(String? duration) {
    if (duration == null) return null;

    try {
      final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?');
      final match = regex.firstMatch(duration);

      if (match != null) {
        final hours = int.tryParse(match.group(1) ?? '0') ?? 0;
        final minutes = int.tryParse(match.group(2) ?? '0') ?? 0;
        final seconds = int.tryParse(match.group(3) ?? '0') ?? 0;

        return (hours * 3600) + (minutes * 60) + seconds;
      }
    } catch (e) {
      print('   ❌ Error parsing duration: $e');
    }
    return null;
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}:${secs.toString().padLeft(2, '0')}';
  }

  String _formatViews(int views) {
    if (views >= 1000000) {
      return '${(views / 1000000).toStringAsFixed(1)}M';
    } else if (views >= 1000) {
      return '${(views / 1000).toStringAsFixed(1)}K';
    }
    return views.toString();
  }
}

// ============================================================================
// YOUTUBE PLAYER WIDGET
// ============================================================================

class YouTubePlayerWidget extends StatefulWidget {
  final String videoId;
  final String title;
  final String artist;
  final VoidCallback onClose;

  const YouTubePlayerWidget({
    super.key,
    required this.videoId,
    required this.title,
    required this.artist,
    required this.onClose,
  });

  @override
  State<YouTubePlayerWidget> createState() => _YouTubePlayerWidgetState();
}

class _YouTubePlayerWidgetState extends State<YouTubePlayerWidget> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
        controlsVisibleAtStart: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundWhite,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              border: Border(
                bottom: BorderSide(color: AppColors.cardBorder),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.music,
                  color: AppColors.primaryGolden,
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.artist,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontFamily: 'Inter',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    LucideIcons.x,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          // YouTube Player
          Expanded(
            child: YoutubePlayer(
              controller: _controller,
              showVideoProgressIndicator: true,
              progressIndicatorColor: AppColors.primaryGolden,
              progressColors: ProgressBarColors(
                playedColor: AppColors.primaryGolden,
                handleColor: AppColors.primaryGolden,
              ),
              onReady: () {
                print('✅ Player is ready');
              },
            ),
          ),
          // Controls info
          Container(
            padding: EdgeInsets.all(20),
            child: Text(
              'Use the player controls to play, pause, or adjust volume',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.7),
                fontSize: 13,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
