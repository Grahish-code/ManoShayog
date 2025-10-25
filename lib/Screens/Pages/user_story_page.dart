import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../app_colors.dart';
import '../../main.dart';
import '../../model/depression_analysis.dart';

class UserStoryPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<UserStoryPage> createState() => _UserStoryPageState();
}

class _UserStoryPageState extends ConsumerState<UserStoryPage>
    with TickerProviderStateMixin {

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _bounceController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _bounceAnimation;

  final _storyController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _bounceController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut)
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.5),
      end: Offset(0, 0),
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.elasticOut));

    _bounceAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut)
    );

    // Start animations
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(Duration(milliseconds: 200));
    _fadeController.forward();
    await Future.delayed(Duration(milliseconds: 300));
    _slideController.forward();
    await Future.delayed(Duration(milliseconds: 400));
    _bounceController.forward();
  }

  Future<void> _saveStory() async {
    if (_storyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please share your story to continue'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Show analyzing message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 16),
                Text('Analyzing your story with AI...'),
              ],
            ),
            backgroundColor: AppColors.primaryGolden,
            duration: Duration(seconds: 3),
          ),
        );

        // Get AI analysis
        DepressionAnalysis? analysis;
        try {
          final apiService = ref.read(depressionApiServiceProvider);
          analysis = await apiService.analyzeUserStory(_storyController.text.trim());

          print('=== AI ANALYSIS SUCCESS ===');
          print('Songs: ${analysis.recommendations.songs.length}');
          print('Games: ${analysis.recommendations.games.length}');
          print('Activities: ${analysis.recommendations.activities.length}');
          print('Quotes: ${analysis.recommendations.quotes.length}');
          print('Daily Activities: ${analysis.recommendations.dailyActivities.length}');
          print('=== END SUCCESS ===');

        } catch (e) {
          print('=== AI ANALYSIS ERROR ===');
          print('Error: $e');
          print('=== END ERROR ===');
          analysis = null;
        }

        // Save to Firestore with COMPLETE analysis data
        Map<String, dynamic> updateData = {
          'userStory': _storyController.text.trim(),
          'storyCompletedAt': FieldValue.serverTimestamp(),
        };

        if (analysis != null) {
          updateData['aiAnalysis'] = {
            'predictedReasons': analysis.predictedReasons,
            'probabilities': analysis.probabilities,

            // Save actual song details (not just counts)
            'songs': analysis.recommendations.songs.map((song) => {
              'title': song.title,
              'artist': song.artist,
              'description': song.description,
            }).toList(),

            // Save actual game details
            'games': analysis.recommendations.games.map((game) => {
              'name': game.name,
              'description': game.description,
            }).toList(),

            // Save actual activity details
            'activities': analysis.recommendations.activities.map((activity) => {
              'name': activity.name,
              'description': activity.description,
            }).toList(),

            // Save actual quote details
            'quotes': analysis.recommendations.quotes.map((quote) => {
              'quote': quote.quote,
              'author': quote.author,
            }).toList(),

            // Save actual daily activity details
            'dailyActivities': analysis.recommendations.dailyActivities.map((dailyActivity) => {
              'name': dailyActivity.name,
              'description': dailyActivity.description,
            }).toList(),

            // Also save counts for easy reference
            'songsCount': analysis.recommendations.songs.length,
            'gamesCount': analysis.recommendations.games.length,
            'activitiesCount': analysis.recommendations.activities.length,
            'quotesCount': analysis.recommendations.quotes.length,
            'dailyActivitiesCount': analysis.recommendations.dailyActivities.length,

            'analyzedAt': FieldValue.serverTimestamp(),
          };

          print('=== SAVING TO FIRESTORE ===');
          print('Songs to save: ${updateData['aiAnalysis']['songs'].length}');
          print('Games to save: ${updateData['aiAnalysis']['games'].length}');
          print('Activities to save: ${updateData['aiAnalysis']['activities'].length}');
          print('Quotes to save: ${updateData['aiAnalysis']['quotes'].length}');
          print('Daily Activities to save: ${updateData['aiAnalysis']['dailyActivities'].length}');
          print('=== END FIRESTORE SAVE ===');
        }

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update(updateData);

        print('=== FIRESTORE SAVE SUCCESS ===');

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Story and AI analysis saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to home after saving
        context.go('/home');

      }
    } catch (e) {
      print('=== SAVE STORY ERROR ===');
      print('Error: $e');
      print('=== END SAVE ERROR ===');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save story: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }



  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _bounceController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Animated Header
            FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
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
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 40, 24, 40),
                  child: Column(
                    children: [
                      // Bouncing Heart Icon
                      ScaleTransition(
                        scale: _bounceAnimation,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('💝', style: TextStyle(fontSize: 40)),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Your Story Matters',
                        style: TextStyle(
                          color: AppColors.headerText,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Share your journey freely - every detail helps us\nunderstand and support you better with AI insights',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.headerText.withOpacity(0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Animated Form Section
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackgroundWhite,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Progress indicator
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGolden.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Step 3 of 3',
                                    style: TextStyle(
                                      color: AppColors.primaryGolden,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  '🤖 AI Analysis Ready!',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 32),

                            // Story Text Area - Main Focus
                            Text(
                              'Share your story',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Express yourself completely. Write as much as you need - there are no limits. Every word helps our AI understand your unique situation.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 20),

                            // Large Text Area - No Word Limit
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.bgPrimary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: TextField(
                                controller: _storyController,
                                maxLines: 12, // Increased from 5 to 12
                                maxLength: null, // Removed word limit
                                decoration: InputDecoration(
                                  hintText: 'Start writing your story here...\n\nTell us about what you\'ve been going through. How did it start? What does it feel like? What situations trigger these feelings? How has it affected your daily life?\n\nRemember, this is your safe space to express everything you\'re feeling.',
                                  hintStyle: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.all(20),
                                  counterText: '', // Remove counter
                                ),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  height: 1.6,
                                ),
                              ),
                            ),

                            SizedBox(height: 30),

                            // AI Features Preview - Enhanced
                            Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGolden.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.primaryGolden.withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryGolden,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(Icons.psychology, color: Colors.white, size: 24),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'AI will analyze your story to provide:',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                  _buildFeatureRow('🎵', 'Personalized music recommendations', 'Curated playlists based on your emotional needs'),
                                  _buildFeatureRow('🎮', 'Therapeutic games and activities', 'Interactive exercises designed for your situation'),
                                  _buildFeatureRow('💡', 'Motivational quotes', 'Inspirational messages tailored to your journey'),
                                  _buildFeatureRow('📊', 'Insights into potential causes', 'AI analysis of patterns and triggers'),
                                  _buildFeatureRow('🌱', 'Personalized daily activities', 'Wellness routines customized for you'),
                                ],
                              ),
                            ),

                            SizedBox(height: 30),

                            // Enhanced Submit Button
                            AnimatedContainer(
                              duration: Duration(milliseconds: 200),
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _saveStory,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryGolden,
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: _isLoading ? 0 : 2,
                                ),
                                child: _isLoading
                                    ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Text(
                                      'Analyzing with AI...',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                                    : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Get My AI-Powered Insights',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(height: 20),

                            // Privacy & Encouragement Note
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.accentSage.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.security,
                                        color: AppColors.sageGreen,
                                        size: 20,
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Your story is completely private and secure',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Everything you share is encrypted and only used to provide you with personalized support. You\'re taking a brave step by sharing your story.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String icon, String title, String description) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: TextStyle(fontSize: 20)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
