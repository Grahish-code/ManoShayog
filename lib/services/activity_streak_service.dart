import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ActivityStreakService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Complete an activity for today
  static Future<void> completeActivity(String activityName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    try {
      await _firestore.collection('users').doc(user.uid).collection('activity_tracking').doc(todayStr).set({
        'activities': {
          activityName: {
            'completed': true,
            'completedAt': FieldValue.serverTimestamp(),
          }
        },
        'date': todayStr,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('✅ Activity completed: $activityName for $todayStr');
      await _updateStreakConsistency();
    } catch (e) {
      print('❌ Error completing activity: $e');
    }
  }

  // Revoke an activity completion
  static Future<void> revokeActivity(String activityName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    try {
      await _firestore.collection('users').doc(user.uid).collection('activity_tracking').doc(todayStr).set({
        'activities': {
          activityName: {
            'completed': false,
            'revokedAt': FieldValue.serverTimestamp(),
          }
        },
        'date': todayStr,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('🔄 Activity revoked: $activityName for $todayStr');
      await _updateStreakConsistency();
    } catch (e) {
      print('❌ Error revoking activity: $e');
    }
  }

  // Get today's activity status
  static Future<Map<String, bool>> getTodayActivityStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('activity_tracking')
          .doc(todayStr)
          .get();

      if (!doc.exists) return {};

      final data = doc.data() as Map<String, dynamic>;
      final activities = data['activities'] as Map<String, dynamic>? ?? {};

      Map<String, bool> result = {};
      for (var entry in activities.entries) {
        final activityData = entry.value as Map<String, dynamic>;
        result[entry.key] = activityData['completed'] ?? false;
      }

      return result;
    } catch (e) {
      print('❌ Error getting today activity status: $e');
      return {};
    }
  }

  // Update streak consistency data
  static Future<void> _updateStreakConsistency() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Calculate current streak
      final currentStreak = await _calculateCurrentStreak();
      final bestStreak = await _calculateBestStreak();
      final weeklyCompleted = await _calculateWeeklyCompleted();

      // Update user's streak data
      await _firestore.collection('users').doc(user.uid).set({
        'streakData': {
          'currentStreak': currentStreak,
          'bestStreak': bestStreak,
          'weeklyCompleted': weeklyCompleted,
          'lastUpdated': FieldValue.serverTimestamp(),
        }
      }, SetOptions(merge: true));

      print('📊 Streak data updated: Current=$currentStreak, Best=$bestStreak, Weekly=$weeklyCompleted');
    } catch (e) {
      print('❌ Error updating streak consistency: $e');
    }
  }

  // Get completed and pending activity names for today
  static Future<Map<String, List<String>>> getTodayActivityNames(List<String> allActivityNames) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {'completed': [], 'pending': allActivityNames};

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('activity_tracking')
          .doc(todayStr)
          .get();

      List<String> completed = [];
      List<String> pending = [];

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final activities = data['activities'] as Map<String, dynamic>? ?? {};

        for (String activityName in allActivityNames) {
          if (activities[activityName]?['completed'] == true) {
            completed.add(activityName);
          } else {
            pending.add(activityName);
          }
        }
      } else {
        pending = allActivityNames;
      }

      return {'completed': completed, 'pending': pending};
    } catch (e) {
      print('❌ Error getting today activity names: $e');
      return {'completed': [], 'pending': allActivityNames};
    }
  }

  // Calculate current streak (consecutive days with at least 1 activity completed)
  static Future<int> _calculateCurrentStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    try {
      int streak = 0;
      DateTime currentDate = DateTime.now();

      for (int i = 0; i < 365; i++) { // Check up to 365 days back
        final dateStr = '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';

        final doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('activity_tracking')
            .doc(dateStr)
            .get();

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          final activities = data['activities'] as Map<String, dynamic>? ?? {};

          // Check if any activity was completed on this day
          bool hasCompletedActivity = false;
          for (var activityData in activities.values) {
            if ((activityData as Map<String, dynamic>)['completed'] == true) {
              hasCompletedActivity = true;
              break;
            }
          }

          if (hasCompletedActivity) {
            streak++;
          } else {
            break; // Streak broken
          }
        } else {
          break; // No data for this day, streak broken
        }

        currentDate = currentDate.subtract(const Duration(days: 1));
      }

      return streak;
    } catch (e) {
      print('❌ Error calculating current streak: $e');
      return 0;
    }
  }

  // Calculate best streak ever
  static Future<int> _calculateBestStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    try {
      // Get existing best streak from user document
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final currentBest = userData?['streakData']?['bestStreak'] ?? 0;

      // Compare with current streak
      final currentStreak = await _calculateCurrentStreak();

      return currentStreak > currentBest ? currentStreak : currentBest;
    } catch (e) {
      print('❌ Error calculating best streak: $e');
      return 0;
    }
  }

  // Calculate this week's completed days (Monday to Sunday)
  static Future<int> _calculateWeeklyCompleted() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    try {
      final today = DateTime.now();
      final weekStart = today.subtract(Duration(days: today.weekday - 1)); // Monday

      int completedDays = 0;

      for (int i = 0; i < 7; i++) {
        final checkDate = weekStart.add(Duration(days: i));
        final dateStr = '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';

        final doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('activity_tracking')
            .doc(dateStr)
            .get();

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          final activities = data['activities'] as Map<String, dynamic>? ?? {};

          // Check if any activity was completed on this day
          for (var activityData in activities.values) {
            if ((activityData as Map<String, dynamic>)['completed'] == true) {
              completedDays++;
              break;
            }
          }
        }
      }

      return completedDays;
    } catch (e) {
      print('❌ Error calculating weekly completed: $e');
      return 0;
    }
  }

  // Get streak data
  static Future<Map<String, int>> getStreakData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {'currentStreak': 0, 'bestStreak': 0, 'weeklyCompleted': 0};

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final streakData = userData?['streakData'] as Map<String, dynamic>? ?? {};

      return {
        'currentStreak': streakData['currentStreak'] ?? 0,
        'bestStreak': streakData['bestStreak'] ?? 0,
        'weeklyCompleted': streakData['weeklyCompleted'] ?? 0,
      };
    } catch (e) {
      print('❌ Error getting streak data: $e');
      return {'currentStreak': 0, 'bestStreak': 0, 'weeklyCompleted': 0};
    }
  }
}
