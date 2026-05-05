import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/recipe.dart';
import '../state/recipe_state.dart';

/// Google AI model id for Gemini 3 Flash (verify at https://ai.google.dev/gemini-api/docs/models).
const String kGemini3FlashModel = 'gemini-3-flash-preview';

/// Resolves key in order: constructor override → `--dart-define` → `.env` (`GEMINI_API_KEY`).
String resolveGeminiApiKey([String? override]) {
  if (override != null && override.trim().isNotEmpty) {
    return override.trim();
  }
  const fromDefine = String.fromEnvironment('GEMINI_API_KEY');
  if (fromDefine.isNotEmpty) return fromDefine;
  if (dotenv.isInitialized) {
    return dotenv.env['GEMINI_API_KEY']?.trim() ?? '';
  }
  return '';
}

class RecipeProvider extends ChangeNotifier {
  RecipeProvider({String? apiKey, String? model})
      : _apiKey = resolveGeminiApiKey(apiKey),
        _modelId = model ?? kGemini3FlashModel;

  final String _apiKey;
  final String _modelId;

  RecipeState _state = const RecipeInitial();
  RecipeState get state => _state;

  /// Dish name input; kept here so [HomeScreen] can stay free of [setState].
  final TextEditingController dishController = TextEditingController();

  static const String _systemInstruction = '''
You are a Recipe Agent. The user gives a dish name. Reply with ONE JSON object only, no markdown fences, no prose.
Schema keys (exact names): prep_time (string, e.g. "15 min"), cook_time (string), servings (integer), difficulty (string: Easy|Medium|Hard), ingredients (array of strings), steps (array of strings, ordered).
Use realistic quantities and clear steps. If the dish is unknown, infer a plausible classic recipe.
''';

  Future<void> generateRecipe() async {
    final dish = dishController.text.trim();
    if (dish.isEmpty) {
      _state = const RecipeError('Please enter a dish name.');
      notifyListeners();
      return;
    }

    if (_apiKey.isEmpty) {
      _state = const RecipeError(
        'Missing API key. Add GEMINI_API_KEY to `.env` (see `.env.example`) '
        'or run with --dart-define=GEMINI_API_KEY=your_key',
      );
      notifyListeners();
      return;
    }

    _state = const RecipeLoading();
    notifyListeners();

    try {
      final model = GenerativeModel(
        model: _modelId,
        apiKey: _apiKey,
        systemInstruction: Content.system(_systemInstruction),
        generationConfig: GenerationConfig(
          temperature: 0.4,
          responseMimeType: 'application/json',
        ),
      );

      final response = await model.generateContent([
        Content.text('Dish: $dish'),
      ]);

      final text = response.text?.trim();
      if (text == null || text.isEmpty) {
        _state = const RecipeError('Empty response from the model.');
        notifyListeners();
        return;
      }

      final jsonText = _stripCodeFences(text);
      final map = jsonDecode(jsonText) as Map<String, dynamic>;
      final recipe = Recipe.fromJson(map);
      _state = RecipeLoaded(recipe);
    } on FormatException catch (e) {
      _state = RecipeError('Could not parse recipe JSON: ${e.message}');
    } catch (e, st) {
      debugPrint('RecipeProvider error: $e\n$st');
      _state = RecipeError(e.toString());
    }

    notifyListeners();
  }

  void resetToInitial() {
    _state = const RecipeInitial();
    notifyListeners();
  }

  static String _stripCodeFences(String raw) {
    var s = raw.trim();
    if (s.startsWith('```')) {
      final firstNl = s.indexOf('\n');
      if (firstNl != -1) s = s.substring(firstNl + 1);
      final fence = s.lastIndexOf('```');
      if (fence != -1) s = s.substring(0, fence).trim();
    }
    return s;
  }

  @override
  void dispose() {
    dishController.dispose();
    super.dispose();
  }
}
