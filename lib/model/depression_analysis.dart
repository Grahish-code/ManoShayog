import 'dart:convert';

class DepressionAnalysis {
  final String userText;
  final List<String> predictedReasons;
  final Map<String, double> probabilities;
  final Recommendations recommendations;

  DepressionAnalysis({
    required this.userText,
    required this.predictedReasons,
    required this.probabilities,
    required this.recommendations,
  });

  factory DepressionAnalysis.fromJson(Map<String, dynamic> json) {
    dynamic recommendationsData = json['recommendations'];
    if (recommendationsData is String) {
      try {
        recommendationsData = jsonDecode(recommendationsData);
      } catch (e) {
        recommendationsData = {};
      }
    }

    return DepressionAnalysis(
      userText: json['text'] ?? '',
      predictedReasons: List<String>.from(json['predicted_reasons'] ?? []),
      probabilities: Map<String, double>.from(
          (json['probabilities'] ?? {}).map((k, v) => MapEntry(k, v.toDouble()))
      ),
      recommendations: Recommendations.fromJson(recommendationsData ?? {}),
    );
  }
}

class Recommendations {
  final List<Song> songs;
  final List<Game> games;
  final List<Activity> activities;
  final List<Quote> quotes;
  final List<DailyActivity> dailyActivities;

  Recommendations({
    required this.songs,
    required this.games,
    required this.activities,
    required this.quotes,
    required this.dailyActivities,
  });

  factory Recommendations.fromJson(Map<String, dynamic> json) {
    Map<String, List<dynamic>> extractedData = _extractRecommendationsFromQuotes(json['quotes']);

    return Recommendations(
      songs: _parseList(extractedData['songs'] ?? json['songs'], (item) => Song.fromJson(item)),
      games: _parseList(extractedData['games'] ?? json['games'], (item) => Game.fromJson(item)),
      activities: _parseList(extractedData['activities'] ?? json['activities'], (item) => Activity.fromJson(item)),
      quotes: _parseList(extractedData['quotes'] ?? [], (item) => Quote.fromJson(item)),
      dailyActivities: _parseList(extractedData['daily_activities'] ?? json['daily_activities'], (item) => DailyActivity.fromJson(item)),
    );
  }

  static Map<String, List<dynamic>> _extractRecommendationsFromQuotes(dynamic quotesData) {
    Map<String, List<dynamic>> extracted = {
      'songs': [],
      'games': [],
      'activities': [],
      'quotes': [],
      'daily_activities': []
    };

    if (quotesData == null || quotesData is! List) return extracted;

    for (var item in quotesData) {
      if (item is String) {
        try {
          String cleanedJson = item.trim();

          print('=== RAW QUOTE ITEM ===');
          print('Raw: ${cleanedJson.substring(0, cleanedJson.length > 100 ? 100 : cleanedJson.length)}...');

          // Remove markdown code blocks more carefully
          if (cleanedJson.contains('```json')) {
            // Find the start after ```json
            int startIdx = cleanedJson.indexOf('```json') + 7;

            // Skip any whitespace/newlines after ```json
            while (startIdx < cleanedJson.length &&
                (cleanedJson[startIdx] == '\n' ||
                    cleanedJson[startIdx] == '\r' ||
                    cleanedJson[startIdx] == ' ' ||
                    cleanedJson[startIdx] == '\t')) {
              startIdx++;
            }

            // Find the closing ```
            int endIdx = cleanedJson.indexOf('```', startIdx);
            if (endIdx != -1) {
              cleanedJson = cleanedJson.substring(startIdx, endIdx);
            } else {
              cleanedJson = cleanedJson.substring(startIdx);
            }
          } else if (cleanedJson.contains('```')) {
            // Remove any remaining ``` markers
            cleanedJson = cleanedJson.replaceAll('```', '');
          }

          cleanedJson = cleanedJson.trim();

          print('=== CLEANED JSON ===');
          print('Cleaned: ${cleanedJson.substring(0, cleanedJson.length > 200 ? 200 : cleanedJson.length)}...');

          // Ensure we have valid JSON structure
          if (cleanedJson.isEmpty || !cleanedJson.startsWith('{')) {
            throw FormatException('Invalid JSON structure');
          }

          // Fix incomplete JSON by balancing braces and brackets
          int openBraces = '{'.allMatches(cleanedJson).length;
          int closeBraces = '}'.allMatches(cleanedJson).length;

          // Add missing closing braces
          for (int i = 0; i < openBraces - closeBraces; i++) {
            cleanedJson += '}';
          }

          int openBrackets = '['.allMatches(cleanedJson).length;
          int closeBrackets = ']'.allMatches(cleanedJson).length;

          // Add missing closing brackets
          for (int i = 0; i < openBrackets - closeBrackets; i++) {
            cleanedJson += ']';
          }

          print('=== FINAL JSON FOR PARSING ===');
          print('Final: ${cleanedJson.substring(0, cleanedJson.length > 200 ? 200 : cleanedJson.length)}...');

          // Parse the JSON
          final parsed = jsonDecode(cleanedJson);

          if (parsed is Map<String, dynamic>) {
            print('=== SUCCESSFULLY PARSED JSON ===');

            // Extract data from each category
            if (parsed.containsKey('songs') && parsed['songs'] is List) {
              extracted['songs']!.addAll(parsed['songs']);
              print('Extracted ${parsed['songs'].length} songs');
            }
            if (parsed.containsKey('games') && parsed['games'] is List) {
              extracted['games']!.addAll(parsed['games']);
              print('Extracted ${parsed['games'].length} games');
            }
            if (parsed.containsKey('activities') && parsed['activities'] is List) {
              extracted['activities']!.addAll(parsed['activities']);
              print('Extracted ${parsed['activities'].length} activities');
            }
            if (parsed.containsKey('quotes') && parsed['quotes'] is List) {
              extracted['quotes']!.addAll(parsed['quotes']);
              print('Extracted ${parsed['quotes'].length} quotes');
            }
            if (parsed.containsKey('daily_activities') && parsed['daily_activities'] is List) {
              extracted['daily_activities']!.addAll(parsed['daily_activities']);
              print('Extracted ${parsed['daily_activities'].length} daily activities');
            }
          }
        } catch (e) {
          print('=== JSON PARSING FAILED ===');
          print('Error: $e');
          print('Failed to parse item: ${item.substring(0, item.length > 100 ? 100 : item.length)}...');

          // If parsing fails, add a default quote
          extracted['quotes']!.add({
            'quote': 'Your journey matters, and better days are ahead.',
            'author': 'ManoSahyog AI'
          });
        }
      }
    }

    print('=== FINAL EXTRACTED RECOMMENDATIONS ===');
    print('Songs: ${extracted['songs']?.length}');
    print('Games: ${extracted['games']?.length}');
    print('Activities: ${extracted['activities']?.length}');
    print('Quotes: ${extracted['quotes']?.length}');
    print('Daily Activities: ${extracted['daily_activities']?.length}');

    return extracted;
  }

  static List<T> _parseList<T>(dynamic data, T Function(dynamic) fromJson) {
    if (data == null || data is! List) return [];

    return data.map((item) {
      try {
        if (item is Map<String, dynamic>) {
          return fromJson(item);
        } else if (item is String) {
          return fromJson({'name': item, 'description': ''});
        }
        return fromJson({});
      } catch (e) {
        print('Error parsing list item: $e');
        return fromJson({'name': item.toString(), 'description': ''});
      }
    }).toList();
  }
}

class Song {
  final String title;
  final String artist;
  final String description;

  Song({required this.title, required this.artist, required this.description});

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      title: json['title'] ?? json['name'] ?? 'Unknown Song',
      artist: json['artist'] ?? 'Unknown Artist',
      description: json['description'] ?? json['reason'] ?? json['movie'] ?? '',
    );
  }
}

class Game {
  final String name;
  final String description;

  Game({required this.name, required this.description});

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      name: json['name'] ?? json['title'] ?? 'Unknown Game',
      description: json['description'] ?? json['reason'] ?? '',
    );
  }
}

class Activity {
  final String name;
  final String description;

  Activity({required this.name, required this.description});

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      name: json['name'] ?? json['title'] ?? 'Unknown Activity',
      description: json['description'] ?? json['reason'] ?? '',
    );
  }
}

class Quote {
  final String quote;
  final String author;

  Quote({required this.quote, required this.author});

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      quote: json['quote'] ?? json['text'] ?? 'Stay positive and keep moving forward',
      author: json['author'] ?? 'ManoSahyog',
    );
  }
}

class DailyActivity {
  final String name;
  final String description;

  DailyActivity({required this.name, required this.description});

  factory DailyActivity.fromJson(Map<String, dynamic> json) {
    return DailyActivity(
      name: json['name'] ?? json['title'] ?? 'Daily Wellness',
      description: json['description'] ?? json['reason'] ?? '',
    );
  }
}



