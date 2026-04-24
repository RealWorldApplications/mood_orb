import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  final GenerativeModel _model;

  GeminiService({required String apiKey})
    : _model = GenerativeModel(
        model:
            'gemini-2.5-flash-lite', // Using Gemini 2.5 Flash Lite as requested
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 1.0, // High thinking level / creativity
        ),
      );

  Future<Map<String, dynamic>> inferMood(String prompt) async {
    final systemPrompt = '''
    You are a creative mood interpreter. Given a vibe/mood prompt from a user, return a JSON object with:
    1. "hexColor": a creative hex string mapping the mood to a color (e.g. #FF5733). Be specific and imaginative.
    2. "floatSpeed": a value from 1 to 10 reflecting the "energy" of the mood.
    3. "wobbleIntensity": a value from 0.1 to 2.0 reflecting the "chaos" of the mood. 
    
    Thinking level: high. Use non-obvious color associations. Enhance the sensory experience of the visual parameters. 
    For stronger/more chaotic vibes (e.g., angry, excited, playful), err toward high wobbleIntensity (>1.0).
    
    Response format:
    {"hexColor": "#RRGGBB", "floatSpeed": 5.0, "wobbleIntensity": 0.5}
    ''';

    try {
      final response = await _model.generateContent([
        Content.text('$systemPrompt\n\nUser mood: "$prompt"'),
      ]);

      final jsonResult = jsonDecode(response.text ?? '{}');
      return jsonResult;
    } catch (e) {
      // Fallback vibe per vibe-architect rules
      return {"hexColor": "#00E5FF", "floatSpeed": 1.0, "wobbleIntensity": 0.2};
    }
  }
}
