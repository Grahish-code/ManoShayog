import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

// Your AppColors class (keeping it as provided)
class AppColors {
  static const Color bgPrimary = Color(0xFFFFF8DC); // Warm cream background
  static const Color primaryGolden = Color(0xFFDAA520); // Deep golden
  static const Color accentSunset = Color(0xFFFFE4B5); // Soft peach
  static const Color accentSage = Color(0xFF9CAF88); // Calming sage green
  static const Color textPrimary = Color(0xFF8B4513); // Warm brown
  static const Color textSecondary = Color(0xFFA0522D); // Medium brown
  static const Color iconFill = Color(0xFFCD853F); // Golden brown

  // Sunset Header Colors
  static const Color headerGradientStart = Color(0xFFFFA500); // #FFA500
  static const Color headerGradientMid = Color(0xFFFF8C00); // #FF8C00
  static const Color headerGradientEnd = Color(0xFFDAA520); // #DAA520
  static const Color headerText = Color(0xFFFFFFFF);

  static const Color warmAmber = Color(0xFFFFBF00);
  static const Color sageGreen = Color(0xFF8FBC8F);
  static final Color cardBackground = Color(0xFFF5F7DC);
  static final Color cardBackgroundWhite = Color(0xFFFFFFFF);

  static const Color cardBorder = Color(0x26CDAA3D);
  static const Color borderLight = Color(0xFFE0E0E0);

  static const Color callActive = Color(0xFF4CAF50);
  static const Color callEnding = Color(0xFFF44336);
  static const Color callMuted = Color(0xFF9E9E9E);
}

class MeditationPage extends StatefulWidget {
  @override
  _MeditationPageState createState() => _MeditationPageState();
}

class _MeditationPageState extends State<MeditationPage>
    with TickerProviderStateMixin {
  bool _isTimerSelected = false;
  bool _isMeditating = false;
  int _selectedDuration = 0; // in seconds
  int _remainingTime = 0;
  Timer? _timer;

  late AnimationController _breathingController;
  late AnimationController _rippleController;
  late AnimationController _fadeController;

  late Animation<double> _breathingAnimation;
  late Animation<double> _rippleAnimation;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> _timerOptions = [
    {'label': '30 seconds', 'duration': 30, 'icon': Icons.timer_outlined},
    {'label': '3 minutes', 'duration': 180, 'icon': Icons.timer_3_select_outlined},
    {'label': '5 minutes', 'duration': 300, 'icon': Icons.timer_3_select_outlined},
  ];

  @override
  void initState() {
    super.initState();

    _breathingController = AnimationController(
      duration: Duration(seconds: 4),
      vsync: this,
    );

    _rippleController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _breathingAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _breathingController,
      curve: Curves.easeInOut,
    ));

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathingController.dispose();
    _rippleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _selectDuration(int duration) {
    setState(() {
      _selectedDuration = duration;
      _remainingTime = duration;
      _isTimerSelected = true;
    });

    _fadeController.forward();
  }

  void _startMeditation() {
    setState(() {
      _isMeditating = true;
    });

    // Start breathing animation
    _breathingController.repeat(reverse: true);

    // Start ripple effect
    _rippleController.repeat();

    // Start countdown timer
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _stopMeditation();
        }
      });
    });
  }

  void _stopMeditation() {
    _timer?.cancel();
    _breathingController.stop();
    _rippleController.stop();

    setState(() {
      _isMeditating = false;
      _isTimerSelected = false;
      _remainingTime = 0;
    });

    _fadeController.reset();

    // Show completion message
    _showCompletionDialog();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Icon(
            Icons.spa,
            color: AppColors.primaryGolden,
            size: 48,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Meditation Complete!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Text(
                'You\'ve successfully completed your meditation session. Well done!',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Continue',
                style: TextStyle(
                  color: AppColors.primaryGolden,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text(
          'Meditation',
          style: TextStyle(
            color: AppColors.headerText,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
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
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: Duration(milliseconds: 600),
        child: _isMeditating
            ? _buildMeditationSession()
            : _isTimerSelected
            ? _buildStartMeditation()
            : _buildTimerSelection(),
      ),
    );
  }

  Widget _buildTimerSelection() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 40),
          Icon(
            Icons.self_improvement,
            size: 80,
            color: AppColors.primaryGolden,
          ),
          SizedBox(height: 24),
          Text(
            'Choose Your Meditation Duration',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            'Select the perfect duration for your mindfulness journey',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 48),
          ..._timerOptions.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> option = entry.value;

            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 300 + (index * 100)),
              tween: Tween<double>(begin: 0.0, end: 1.0),
              builder: (context, double value, child) {
                return Transform.translate(
                  offset: Offset(0, 50 * (1 - value)),
                  child: Opacity(
                    opacity: value,
                    child: Container(
                      margin: EdgeInsets.only(bottom: 20),
                      child: _buildTimerCard(option),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTimerCard(Map<String, dynamic> option) {
    return GestureDetector(
      onTap: () => _selectDuration(option['duration']),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.cardBackgroundWhite,
              AppColors.accentSunset.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.cardBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGolden.withOpacity(0.1),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryGolden.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                option['icon'],
                size: 32,
                color: AppColors.primaryGolden,
              ),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Text(
                option['label'],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.iconFill,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartMeditation() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryGolden.withOpacity(0.1),
                    AppColors.accentSunset.withOpacity(0.2),
                  ],
                ),
              ),
              child: Icon(
                Icons.timer,
                size: 80,
                color: AppColors.primaryGolden,
              ),
            ),
            SizedBox(height: 32),
            Text(
              'Ready to Begin?',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              'Duration: ${_timerOptions.firstWhere((option) => option['duration'] == _selectedDuration)['label']}',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 48),
            ElevatedButton(
              onPressed: _startMeditation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGolden,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 8,
              ),
              child: Text(
                'Start Meditation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 24),
            TextButton(
              onPressed: () {
                setState(() {
                  _isTimerSelected = false;
                });
                _fadeController.reset();
              },
              child: Text(
                'Choose Different Duration',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeditationSession() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Breathing circle with ripple effects
          AnimatedBuilder(
            animation: _rippleAnimation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Outer ripples
                  for (int i = 0; i < 3; i++)
                    Opacity(
                      opacity: (1 - _rippleAnimation.value) * 0.3,
                      child: Container(
                        width: 200 + (i * 50) + (_rippleAnimation.value * 100),
                        height: 200 + (i * 50) + (_rippleAnimation.value * 100),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryGolden.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // Main breathing circle
          AnimatedBuilder(
            animation: _breathingAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _breathingAnimation.value,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primaryGolden.withOpacity(0.3),
                        AppColors.accentSunset.withOpacity(0.5),
                        AppColors.accentSage.withOpacity(0.2),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryGolden.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.spa,
                      size: 60,
                      color: AppColors.primaryGolden,
                    ),
                  ),
                ),
              );
            },
          ),

          // Timer display
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            child: Column(
              children: [
                Text(
                  _formatTime(_remainingTime),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w300,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'remaining',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Breathing guidance
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.25,
            child: AnimatedBuilder(
              animation: _breathingAnimation,
              builder: (context, child) {
                bool isExpanding = _breathingController.status == AnimationStatus.forward;
                return Column(
                  children: [
                    Text(
                      isExpanding ? 'Breathe In' : 'Breathe Out',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _stopMeditation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.callEnding,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text('End Session'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}