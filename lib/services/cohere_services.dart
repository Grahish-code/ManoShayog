import 'dart:convert';
import 'package:http/http.dart' as http;

class CohereService {
  static const String _apiKey = 'Xn841PmgOsh67A9l8Ns0BLjnnbxAsxZT8keXySpu';
  static const String _apiUrl = 'https://api.cohere.ai/v1/chat';
  static const String _model = 'command-r-08-2024';

  static Future<String> generateResponse(
      String userMessage,
      List<Map<String, String>> conversationHistory,
      ) async {
    try {
      final headers = {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final body = {
        'model': _model,
        'message': userMessage,
        'chat_history': conversationHistory,
        'temperature': 0.7,
        'max_tokens': 300,
        'stream': false,
        'preamble': '''You are a helpful AI assistant in a voice conversation. 
Keep responses natural, conversational, and concise. 
Respond as if you're having a real-time phone conversation.
Aim for responses under 50 words when possible.'''
      };

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['text']?.trim() ?? 'I apologize, I didn\'t understand that.';
      } else {
        print('Cohere API Error: ${response.statusCode} - ${response.body}');
        return 'Sorry, I\'m having trouble connecting right now.';
      }
    } catch (e) {
      print('Cohere Service Error: $e');
      return 'I apologize, there was an error processing your request.';
    }
  }

  // ← This must be here inside the class, not outside
  static Future<String> generateMotivation(int completedToday, int totalActivities, int currentStreak) async {
    try {
      String message = "User progress: completed $completedToday out of $totalActivities activities today, current streak is $currentStreak days. Generate a short motivational message (under 50 words).";
      final headers = {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      final body = {
        'model': _model,
        'message': message,
        'chat_history': [],
        'temperature': 0.8,
        'max_tokens': 100,
        'stream': false,
        'preamble': 'You are a motivational wellness coach. Create short, encouraging messages based on user progress. Be positive and specific.'
      };
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String result = data['text']?.trim() ?? _getFallback(completedToday, totalActivities);
        return result.replaceAll('"', '').replaceAll('*', '');
      } else {
        return _getFallback(completedToday, totalActivities);
      }
    } catch (e) {
      return _getFallback(completedToday, totalActivities);
    }
  }

  static String _getFallback(int completedToday, int totalActivities) {
    if (completedToday == totalActivities && totalActivities > 0) {
      return "Amazing! You completed all activities today. Your consistency is building incredible momentum!";
    } else if (completedToday > 0) {
      return "Great progress! You've completed $completedToday activities today. Keep going!";
    } else {
      return "Today is a fresh start! Each activity brings you closer to your wellness goals.";
    }
  }
}