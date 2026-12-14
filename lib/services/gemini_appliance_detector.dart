import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class DetectedAppliance {
  final String name;
  final String category;
  final int estimatedWatts;
  final double confidence;

  DetectedAppliance({
    required this.name,
    required this.category,
    required this.estimatedWatts,
    required this.confidence,
  });

  factory DetectedAppliance.fromJson(Map<String, dynamic> json) {
    return DetectedAppliance(
      name: json['appliance_name'] ?? 'Unknown Appliance',
      category: json['category'] ?? 'other',
      estimatedWatts: (json['estimated_watts'] as num?)?.toInt() ?? 100,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class GeminiApplianceDetector {
  // Ilagay dito ang API key mula sa aistudio.google.com
  static const String _apiKey = 'AQ.Ab8RN6IRA6enrlXuBoKhg3Kp9aEm0SU3WQQ_G8n1rAexautPDw';
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey';

  Future<DetectedAppliance> detectFromFile(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final prompt = '''
Identify the main household electrical appliance in this image (common in Philippine households).
Respond ONLY with a valid JSON object using this exact schema:
{
  "appliance_name": "Standard English name (e.g., Electric Fan, Rice Cooker, Refrigerator, Washing Machine, Television, Flat Iron, Electric Kettle, Air Conditioner, Microwave Oven, Laptop, None)",
  "category": "one of: electric_fan, rice_cooker, refrigerator, washing_machine, television, flat_iron, electric_kettle, air_conditioner, other, none",
  "estimated_watts": 65,
  "confidence": 0.95
}
If no electrical appliance is visible or the image is completely dark/blank, set "appliance_name" to "None", "category" to "none", "estimated_watts" to 0, and "confidence" to 0.0.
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
          Uri.parse(_endpoint),
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Vision API Error (${response.statusCode}): ${response.body}');
    }

    final decoded = jsonDecode(response.body);
    final rawText = decoded['candidates'][0]['content']['parts'][0]['text'];
    final parsedJson = jsonDecode(rawText) as Map<String, dynamic>;

    return DetectedAppliance.fromJson(parsedJson);
  }
}