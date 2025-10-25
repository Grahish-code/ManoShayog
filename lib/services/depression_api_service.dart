import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:manosahoyog_flutter/model/depression_analysis.dart';

class DepressionApiService {
  static const String _baseUrl = 'https://depression-api-4h0h.onrender.com';

  Future<DepressionAnalysis> analyzeUserStory(String userStory) async {
    try {
      final response = await http.post(  // ✅ POST is correct
        Uri.parse('$_baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': userStory}),
      );

      print('=== API RESPONSE DEBUG ==='); // Add this
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('=== END API DEBUG ===');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return DepressionAnalysis.fromJson(data);
      } else {
        throw Exception('API request failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to analyze story: $e');
    }
  }
}

