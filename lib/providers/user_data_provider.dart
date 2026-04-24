import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Activity Model
class Activity {
  final String name;
  final String description;

  Activity({required this.name, required this.description});

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      name: map['name'] ?? '',
      // Fix: AI sends 'reason', so we check for both 'description' and 'reason'
      description: map['description'] ?? map['reason'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'description': description};
  }
}

// Game Model
class Game {
  final String name;
  final String description;

  Game({required this.name, required this.description});

  factory Game.fromMap(Map<String, dynamic> map) {
    return Game(
      name: map['name'] ?? '',
      // Fix: AI sends 'reason', so we check for both 'description' and 'reason'
      description: map['description'] ?? map['reason'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'description': description};
  }
}

// Song Model
class Song {
  final String title;
  final String artist;
  final String description;

  Song({required this.title, required this.artist, required this.description});

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      title: map['title'] ?? '',
      artist: map['artist'] ?? '',
      // Fix: AI sends 'reason', so we check for both 'description' and 'reason'
      description: map['description'] ?? map['reason'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'artist': artist, 'description': description};
  }
}

// Quote Model
class Quote {
  final String quote;
  final String author;

  Quote({required this.quote, required this.author});

  factory Quote.fromMap(Map<String, dynamic> map) {
    return Quote(
      quote: map['quote'] ?? '',
      author: map['author'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'quote': quote, 'author': author};
  }
}

// Complete User Data Model
class UserData {
  final String? displayName;
  final String? email;
  final String? gender;
  final int? age;
  final DateTime? dateOfBirth;
  final String? userStory;
  final String? userType;
  final DateTime? createdAt;
  final DateTime? storyCompletedAt;

  // AI Analysis Data
  final List<Activity> activities;
  final List<Activity> dailyActivities;
  final List<Game> games;
  final List<Song> songs;
  final List<Quote> quotes;
  final List<String> predictedReasons;
  final Map<String, double> probabilities;
  final int activitiesCount;
  final int dailyActivitiesCount;
  final int gamesCount;
  final int songsCount;
  final int quotesCount;
  final DateTime? analyzedAt;

  UserData({
    this.displayName,
    this.email,
    this.gender,
    this.age,
    this.dateOfBirth,
    this.userStory,
    this.userType,
    this.createdAt,
    this.storyCompletedAt,
    this.activities = const [],
    this.dailyActivities = const [],
    this.games = const [],
    this.songs = const [],
    this.quotes = const [],
    this.predictedReasons = const [],
    this.probabilities = const {},
    this.activitiesCount = 0,
    this.dailyActivitiesCount = 0,
    this.gamesCount = 0,
    this.songsCount = 0,
    this.quotesCount = 0,
    this.analyzedAt,
  });

  factory UserData.fromFirestore(Map<String, dynamic> userData) {
    print('🔥 FIRESTORE DATA FETCHED:');
    print('📋 User Data Keys: ${userData.keys.toList()}');

    // ==========================================
    // 🛠️ ROBUST AI DATA PARSING LOGIC START
    // ==========================================
    dynamic rawAiData = userData['aiAnalysis'];
    Map<String, dynamic>? aiData;

    if (rawAiData is String) {
      print('⚠️ aiAnalysis came back as a String! Attempting to clean Markdown and parse...');
      try {
        // Clean markdown backticks if they exist
        String cleanedString = rawAiData
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        // Extract ONLY the JSON part (ignores any extra text before or after)
        int startIndex = cleanedString.indexOf('{');
        int endIndex = cleanedString.lastIndexOf('}');

        if (startIndex != -1 && endIndex != -1) {
          cleanedString = cleanedString.substring(startIndex, endIndex + 1);
          // Parse the cleaned string into a Map
          aiData = jsonDecode(cleanedString) as Map<String, dynamic>;
          print('✅ Successfully parsed AI String to Map!');
        } else {
          print('❌ Could not find valid JSON object in string. Start: $startIndex, End: $endIndex');
        }
      } catch (e) {
        print('❌ Error parsing AI string: $e');
      }
    } else if (rawAiData is Map) {
      print('✅ aiAnalysis is already a Map. No cleaning needed.');
      // Safely cast the map
      aiData = Map<String, dynamic>.from(rawAiData);
    } else if (rawAiData == null) {
      print('ℹ️ aiAnalysis is null in Firestore.');
    } else {
      print('❌ Unknown type for aiAnalysis: ${rawAiData.runtimeType}');
    }

    print('🤖 AI Data Keys: ${aiData?.keys.toList() ?? 'NULL'}');
    // ==========================================
    // 🛠️ ROBUST AI DATA PARSING LOGIC END
    // ==========================================

    // Calculate age from dateOfBirth
    int? calculatedAge;
    if (userData['dateOfBirth'] != null) {
      final birthDate = (userData['dateOfBirth'] as Timestamp).toDate();
      calculatedAge = DateTime.now().year - birthDate.year;
      if (DateTime.now().month < birthDate.month ||
          (DateTime.now().month == birthDate.month && DateTime.now().day < birthDate.day)) {
        calculatedAge--;
      }
    }

    // Parse activities and print them
    List<Activity> parsedActivities = [];
    if (aiData?['activities'] != null) {
      print('🎯 RAW ACTIVITIES DATA: ${aiData!['activities']}');
      parsedActivities = (aiData['activities'] as List)
          .map((item) => Activity.fromMap(item as Map<String, dynamic>))
          .toList();
      print('✅ PARSED ACTIVITIES (${parsedActivities.length}):');
      for (var activity in parsedActivities) {
        print('   - ${activity.name}: ${activity.description}');
      }
    } else {
      print('❌ NO ACTIVITIES FOUND IN AIDATA');
    }

    // Parse daily activities and print them
    List<Activity> parsedDailyActivities = [];
    if (aiData?['dailyActivities'] != null) {
      print('🌅 RAW DAILY ACTIVITIES DATA: ${aiData!['dailyActivities']}');
      parsedDailyActivities = (aiData['dailyActivities'] as List)
          .map((item) => Activity.fromMap(item as Map<String, dynamic>))
          .toList();
      print('✅ PARSED DAILY ACTIVITIES (${parsedDailyActivities.length}):');
      for (var activity in parsedDailyActivities) {
        print('   - ${activity.name}: ${activity.description}');
      }
    } else {
      print('❌ NO DAILY ACTIVITIES FOUND IN AIDATA');
    }

    // Parse games and print them
    List<Game> parsedGames = [];
    if (aiData?['games'] != null) {
      print('🎮 RAW GAMES DATA: ${aiData!['games']}');
      parsedGames = (aiData['games'] as List)
          .map((item) => Game.fromMap(item as Map<String, dynamic>))
          .toList();
      print('✅ PARSED GAMES (${parsedGames.length}):');
      for (var game in parsedGames) {
        print('   - ${game.name}: ${game.description}');
      }
    } else {
      print('❌ NO GAMES FOUND IN AIDATA');
    }

    // Parse songs and print them
    List<Song> parsedSongs = [];
    if (aiData?['songs'] != null) {
      print('🎵 RAW SONGS DATA: ${aiData!['songs']}');
      parsedSongs = (aiData['songs'] as List)
          .map((item) => Song.fromMap(item as Map<String, dynamic>))
          .toList();
      print('✅ PARSED SONGS (${parsedSongs.length}):');
      for (var song in parsedSongs) {
        print('   - ${song.title} by ${song.artist}: ${song.description}');
      }
    } else {
      print('❌ NO SONGS FOUND IN AIDATA');
    }

    // Parse quotes and print them
    List<Quote> parsedQuotes = [];
    if (aiData?['quotes'] != null) {
      print('💬 RAW QUOTES DATA: ${aiData!['quotes']}');
      parsedQuotes = (aiData['quotes'] as List)
          .map((item) => Quote.fromMap(item as Map<String, dynamic>))
          .toList();
      print('✅ PARSED QUOTES (${parsedQuotes.length}):');
      for (var quote in parsedQuotes) {
        print('   - "${quote.quote}" - ${quote.author}');
      }
    } else {
      print('❌ NO QUOTES FOUND IN AIDATA');
    }

    print('📊 FINAL COUNTS:');
    print('   Activities: ${parsedActivities.length}');
    print('   Daily Activities: ${parsedDailyActivities.length}');
    print('   Games: ${parsedGames.length}');
    print('   Songs: ${parsedSongs.length}');
    print('   Quotes: ${parsedQuotes.length}');
    print('===========================================');

    return UserData(
      displayName: userData['displayName'],
      email: userData['email'],
      gender: userData['gender'],
      age: calculatedAge,
      dateOfBirth: userData['dateOfBirth'] != null
          ? (userData['dateOfBirth'] as Timestamp).toDate()
          : null,
      userStory: userData['userStory'],
      userType: userData['userType'],
      createdAt: userData['createdAt'] != null
          ? (userData['createdAt'] as Timestamp).toDate()
          : null,
      storyCompletedAt: userData['storyCompletedAt'] != null
          ? (userData['storyCompletedAt'] as Timestamp).toDate()
          : null,

      // AI Analysis Data
      activities: parsedActivities,
      dailyActivities: parsedDailyActivities,
      games: parsedGames,
      songs: parsedSongs,
      quotes: parsedQuotes,
      predictedReasons: aiData?['predictedReasons'] != null
          ? List<String>.from(aiData!['predictedReasons'])
          : [],
      probabilities: aiData?['probabilities'] != null
          ? Map<String, double>.from(aiData!['probabilities'])
          : {},
      activitiesCount: aiData?['activitiesCount'] ?? 0,
      dailyActivitiesCount: aiData?['dailyActivitiesCount'] ?? 0,
      gamesCount: aiData?['gamesCount'] ?? 0,
      songsCount: aiData?['songsCount'] ?? 0,
      quotesCount: aiData?['quotesCount'] ?? 0,
      analyzedAt: aiData?['analyzedAt'] != null
          ? (aiData!['analyzedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'email': email,
      'gender': gender,
      'age': age,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'userStory': userStory,
      'userType': userType,
      'createdAt': createdAt?.toIso8601String(),
      'storyCompletedAt': storyCompletedAt?.toIso8601String(),
      'activities': activities.map((a) => a.toMap()).toList(),
      'dailyActivities': dailyActivities.map((a) => a.toMap()).toList(),
      'games': games.map((g) => g.toMap()).toList(),
      'songs': songs.map((s) => s.toMap()).toList(),
      'quotes': quotes.map((q) => q.toMap()).toList(),
      'predictedReasons': predictedReasons,
      'probabilities': probabilities,
      'activitiesCount': activitiesCount,
      'dailyActivitiesCount': dailyActivitiesCount,
      'gamesCount': gamesCount,
      'songsCount': songsCount,
      'quotesCount': quotesCount,
      'analyzedAt': analyzedAt?.toIso8601String(),
    };
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    print('📱 LOADING FROM CACHE:');
    print('   Activities: ${(json['activities'] as List?)?.length ?? 0}');
    print('   Daily Activities: ${(json['dailyActivities'] as List?)?.length ?? 0}');
    print('   Games: ${(json['games'] as List?)?.length ?? 0}');
    print('   Songs: ${(json['songs'] as List?)?.length ?? 0}');
    print('   Quotes: ${(json['quotes'] as List?)?.length ?? 0}');

    return UserData(
      displayName: json['displayName'],
      email: json['email'],
      gender: json['gender'],
      age: json['age'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      userStory: json['userStory'],
      userType: json['userType'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      storyCompletedAt: json['storyCompletedAt'] != null
          ? DateTime.parse(json['storyCompletedAt'])
          : null,
      activities: json['activities'] != null
          ? (json['activities'] as List)
          .map((item) => Activity.fromMap(item as Map<String, dynamic>))
          .toList()
          : [],
      dailyActivities: json['dailyActivities'] != null
          ? (json['dailyActivities'] as List)
          .map((item) => Activity.fromMap(item as Map<String, dynamic>))
          .toList()
          : [],
      games: json['games'] != null
          ? (json['games'] as List)
          .map((item) => Game.fromMap(item as Map<String, dynamic>))
          .toList()
          : [],
      songs: json['songs'] != null
          ? (json['songs'] as List)
          .map((item) => Song.fromMap(item as Map<String, dynamic>))
          .toList()
          : [],
      quotes: json['quotes'] != null
          ? (json['quotes'] as List)
          .map((item) => Quote.fromMap(item as Map<String, dynamic>))
          .toList()
          : [],
      predictedReasons: json['predictedReasons'] != null
          ? List<String>.from(json['predictedReasons'])
          : [],
      probabilities: json['probabilities'] != null
          ? Map<String, double>.from(json['probabilities'])
          : {},
      activitiesCount: json['activitiesCount'] ?? 0,
      dailyActivitiesCount: json['dailyActivitiesCount'] ?? 0,
      gamesCount: json['gamesCount'] ?? 0,
      songsCount: json['songsCount'] ?? 0,
      quotesCount: json['quotesCount'] ?? 0,
      analyzedAt: json['analyzedAt'] != null
          ? DateTime.parse(json['analyzedAt'])
          : null,
    );
  }
}

// User Data Notifier
class UserDataNotifier extends AsyncNotifier<UserData?> {
  static const String _userDataKey = 'complete_user_data';
  static const String _lastSyncKey = 'last_user_sync';

  @override
  Future<UserData?> build() async {
    print('🚀 UserDataNotifier BUILD CALLED');
    // Try to load from cache first
    final cachedData = await _loadFromCache();
    if (cachedData != null && !_needsRefresh()) {
      print('📱 USING CACHED DATA');
      return cachedData;
    }

    print('🔄 FETCHING FROM FIRESTORE');
    // If no cache or needs refresh, fetch from Firestore
    return await _fetchFromFirestore();
  }

  // Fetch all user data from Firestore
  Future<UserData?> _fetchFromFirestore() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ NO USER LOGGED IN');
        return null;
      }

      print('👤 FETCHING DATA FOR USER: ${user.uid}');

      // Get user data (aiAnalysis is inside the main user document)
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        print('✅ USER DOC EXISTS WITH KEYS: ${userData.keys.toList()}');

        final completeUserData = UserData.fromFirestore(userData);

        // Cache the data
        await _saveToCache(completeUserData);

        return completeUserData;
      } else {
        print('❌ USER DOC DOES NOT EXIST');
        return null;
      }
    } catch (e) {
      print('💥 ERROR FETCHING USER DATA: $e');
      // Return cached data if available
      return await _loadFromCache();
    }
  }

  // Load from SharedPreferences cache
  Future<UserData?> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_userDataKey);
      if (cachedJson != null) {
        print('📱 FOUND CACHED DATA');
        final json = jsonDecode(cachedJson) as Map<String, dynamic>;
        return UserData.fromJson(json);
      } else {
        print('📱 NO CACHED DATA FOUND');
      }
    } catch (e) {
      print('💥 ERROR LOADING CACHED DATA: $e');
    }
    return null;
  }

  // Save to SharedPreferences cache
  Future<void> _saveToCache(UserData userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userDataKey, jsonEncode(userData.toJson()));
      await prefs.setString(_lastSyncKey, DateTime.now().toIso8601String());
      print('💾 DATA SAVED TO CACHE');
    } catch (e) {
      print('💥 ERROR SAVING DATA TO CACHE: $e');
    }
  }

  // Check if data needs refresh (older than 1 hour)
  bool _needsRefresh() {
    return true; // Always refresh for now
  }

  // Refresh data from Firestore
  Future<void> refresh() async {
    print('🔄 MANUAL REFRESH TRIGGERED');
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchFromFirestore());
  }

  // Clear cache
  Future<void> clearCache() async {
    print('🗑️ CLEARING CACHE');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
    await prefs.remove(_lastSyncKey);
    state = const AsyncData(null);
  }
}

// Main Provider
final userDataProvider = AsyncNotifierProvider<UserDataNotifier, UserData?>(
      () => UserDataNotifier(),
);

// Convenience providers for specific data with logging
final userNameProvider = Provider<String?>((ref) {
  final userData = ref.watch(userDataProvider).value;
  return userData?.displayName;
});

final userAgeProvider = Provider<int?>((ref) {
  final userData = ref.watch(userDataProvider).value;
  return userData?.age;
});

final userGenderProvider = Provider<String?>((ref) {
  final userData = ref.watch(userDataProvider).value;
  return userData?.gender;
});

final userActivitiesProvider = Provider<List<Activity>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  final activities = userData?.activities ?? [];
  print('🎯 userActivitiesProvider: ${activities.length} activities');
  for (var activity in activities) {
    print('   - ${activity.name}');
  }
  return activities;
});

final userDailyActivitiesProvider = Provider<List<Activity>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  final dailyActivities = userData?.dailyActivities ?? [];
  print('🌅 userDailyActivitiesProvider: ${dailyActivities.length} daily activities');
  for (var activity in dailyActivities) {
    print('   - ${activity.name}');
  }
  return dailyActivities;
});

final userGamesProvider = Provider<List<Game>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  final games = userData?.games ?? [];
  print('🎮 userGamesProvider: ${games.length} games');
  for (var game in games) {
    print('   - ${game.name}');
  }
  return games;
});

final userSongsProvider = Provider<List<Song>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  final songs = userData?.songs ?? [];
  print('🎵 userSongsProvider: ${songs.length} songs');
  for (var song in songs) {
    print('   - ${song.title} by ${song.artist}');
  }
  return songs;
});

final userQuotesProvider = Provider<List<Quote>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  final quotes = userData?.quotes ?? [];
  print('💬 userQuotesProvider: ${quotes.length} quotes');
  for (var quote in quotes) {
    print('   - "${quote.quote}" - ${quote.author}');
  }
  return quotes;
});

final userPredictedReasonsProvider = Provider<List<String>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  return userData?.predictedReasons ?? [];
});

final userProbabilitiesProvider = Provider<Map<String, double>>((ref) {
  final userData = ref.watch(userDataProvider).value;
  return userData?.probabilities ?? {};
});