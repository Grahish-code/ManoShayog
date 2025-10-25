import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Screens/doctor_dashboard.dart';
import 'firebase_options.dart';
import 'app_colors.dart';
import 'Screens/Home_Screen.dart';
import 'Screens/support_screen.dart';
import 'Screens/community_screen.dart';
import 'Screens/share_screen.dart';
import 'Screens/sign_in_page.dart';
import 'Screens/sign_up_screen.dart';
import 'Screens/Pages/profile_completion_page.dart';
import 'Screens/Pages/user_story_page.dart';
import 'services/auth_service.dart';
import 'services/depression_api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(ProviderScope(child: ManoSahyogApp()));
}

// Providers
final depressionApiServiceProvider = Provider<DepressionApiService>((ref) => DepressionApiService());
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final authStateProvider = StreamProvider<User?>((ref) => FirebaseAuth.instance.authStateChanges());

// User data model
class UserData {
  final bool isProfileComplete;
  final bool isStoryComplete;
  final bool isAIAnalysisComplete;
  final String userType;

  UserData({
    required this.isProfileComplete,
    required this.isStoryComplete,
    required this.isAIAnalysisComplete,
    required this.userType,
  });
}

// Single provider to fetch all user data at once
final userDataProvider = StreamProvider.family<UserData?, String>((ref, uid) {
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) {
    if (!doc.exists) return null;

    final data = doc.data()!;
    return UserData(
      isProfileComplete: data.containsKey('gender') &&
          data.containsKey('dateOfBirth') &&
          data.containsKey('userType'),
      isStoryComplete: data.containsKey('userStory'),
      isAIAnalysisComplete: data.containsKey('aiAnalysis'),
      userType: (data['userType'] as String?)?.toLowerCase() ?? 'patient',
    );
  });
});

// Navigation key to prevent router rebuilds
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

class ManoSahyogApp extends ConsumerWidget {
  const ManoSahyogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'ManoSahyog',
      theme: ThemeData(useMaterial3: true),
      debugShowCheckedModeBanner: false,
      routerConfig: _createRouter(ref),
    );
  }

  GoRouter _createRouter(WidgetRef ref) {
    return GoRouter(
      navigatorKey: _navigatorKey,
      initialLocation: '/signin',
      redirect: (context, state) {
        final authAsync = ref.watch(authStateProvider);
        final currentPath = state.uri.path;

        return authAsync.when(
          loading: () => null, // Don't redirect while loading
          error: (_, __) => currentPath == '/signin' ? null : '/signin',
          data: (user) {
            // User not authenticated
            if (user == null) {
              if (currentPath == '/signin' || currentPath == '/signup') {
                return null;
              }
              return '/signin';
            }

            // User is authenticated - check user data
            final userDataAsync = ref.watch(userDataProvider(user.uid));

            return userDataAsync.when(
              loading: () => null, // Don't redirect while loading user data
              error: (_, __) => '/signin',
              data: (userData) {
                if (userData == null) {
                  return '/signin';
                }

                // Doctor flow - direct to dashboard
                if (userData.userType == 'doctor') {
                  if (currentPath == '/doctor-dashboard') return null;
                  return '/doctor-dashboard';
                }

                // Patient flow - check completion steps
                if (!userData.isProfileComplete) {
                  if (currentPath == '/profile-completion') return null;
                  return '/profile-completion';
                }

                if (!userData.isStoryComplete) {
                  if (currentPath == '/user-story') return null;
                  return '/user-story';
                }

                // All steps complete - go to home
                if (currentPath == '/signin' ||
                    currentPath == '/signup' ||
                    currentPath == '/profile-completion' ||
                    currentPath == '/user-story') {
                  return '/home';
                }

                return null; // Stay on current page
              },
            );
          },
        );
      },
      routes: [
        GoRoute(
          path: '/signin',
          builder: (_, __) => SignInPage(),
        ),
        GoRoute(
          path: '/signup',
          builder: (_, __) => SignUpPage(),
        ),
        GoRoute(
          path: '/doctor-dashboard',
          builder: (_, __) => const DoctorDashboardPage(),
        ),
        GoRoute(
          path: '/profile-completion',
          builder: (_, __) => ProfileCompletionPage(),
        ),
        GoRoute(
          path: '/user-story',
          builder: (_, __) => UserStoryPage(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, __) => const MainNavigationScreen(),
        ),
      ],
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ShareScreen(),
    const CommunityScreen(),
    const SupportScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGolden.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(0, LucideIcons.house, 'Home'),
            _buildNavItem(1, LucideIcons.share2, 'Share'),
            _buildNavItem(2, LucideIcons.users, 'Community'),
            _buildNavItem(3, Icons.help_outline, 'Support'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primaryGolden : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isActive ? AppColors.headerText : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isActive ? AppColors.primaryGolden : AppColors.textSecondary,
            ),
          )
        ],
      ),
    );
  }
}
