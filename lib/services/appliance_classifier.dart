import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ClassificationResult {
  final String rawLabel;
  final String displayName;
  final double confidence;
  final int? estimatedWatts;

  ClassificationResult({
    required this.rawLabel,
    required this.displayName,
    required this.confidence,
    this.estimatedWatts,
  });
}

class RateLimitException implements Exception {
  final int waitSeconds;
  RateLimitException(this.waitSeconds);

  @override
  String toString() =>
      'Scan limit reached. Please wait $waitSeconds seconds before scanning again.';
}
class ApplianceClassifier {
  
  static const String _apiKey = 'AQ.Ab8RN6IRA6enrlXuBoKhg3Kp9aEm0SU3WQQ_G8n1rAexautPDw';
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';
    
    Future<void> loadModel() async {}

  Future<ClassificationResult?> classifyImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    const prompt = '''
Identify the main household electrical appliance or electronic device in this image (common in Philippine households).
Respond ONLY with a valid JSON object using this exact schema:
{
  "raw_label": "snake_case category (e.g., electric_fan, rice_cooker, refrigerator, washing_machine, television, flat_iron, electric_kettle, air_conditioner, laptop, or none)",
  "display_name": "Clean English name (e.g., Electric Fan, Rice Cooker, Laptop)",
  "estimated_watts": 65,
  "confidence": 0.95
}
Only set "raw_label" to "none" if the image is completely pitch black or contains zero electrical appliances/devices.
''';

    final body = jsonEncode({
      "contents": [
        {
          "parts": [
            {"text": prompt},
            {
              "inline_data": {
                "mime_type": "image/jpeg",
                "data": base64Image,
              }
            }
          ]
        }
      ],
      "generationConfig": {
        "response_mime_type": "application/json",
        "temperature": 0.1,
      }
    });

    final response = await http
        .post(
          Uri.parse('$_endpoint?key=$_apiKey'),
          headers: const {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      if (kDebugMode) {
        debugPrint('Gemini API Error (${response.statusCode}):${response.body}');
      }
      String msg = 'HTTP ${response.statusCode}';
      try {
        final errJson = jsonDecode(response.body);
        msg = errJson['error']?['message']?.toString() ?? msg;
      } catch (_) {}
      throw HttpException(msg);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return null;
    }

    final parts = candidates[0]['content']?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      return null;
    }

    String rawText = (parts[0]['text'] ?? '').toString().trim();
    // Linisin kung sakaling may markdown ```json ... ``` wrapper
    rawText = rawText
        .replaceAll(RegExp(r'^```json\s*', caseSensitive: false), '')
        .replaceAll(RegExp(r'^```\s*'), '')
        .replaceAll(RegExp(r'\s*```$'), '')
        .trim();

    final parsed = jsonDecode(rawText) as Map<String, dynamic>;

    final rawLabel = (parsed['raw_label'] ?? 'none').toString().toLowerCase();
    final displayName = (parsed['display_name'] ?? 'None').toString();
    final confidence = (parsed['confidence'] as num?)?.toDouble() ?? 0.0;
    final estimatedWatts = (parsed['estimated_watts'] as num?)?.toInt();

    if (rawLabel == 'none' || confidence < 0.40) {
      return null;
    }

    return ClassificationResult(
      rawLabel: rawLabel,
      displayName: displayName,
      confidence: confidence,
      estimatedWatts: estimatedWatts,
    );
  }

  void dispose() {}
}