import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';

class FoodRecognitionResult {
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double sugar;
  final double fiber;
  final String? servingSize;

  FoodRecognitionResult({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.sugar,
    this.fiber = 0,
    this.servingSize,
  });
}

class GeminiService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String _modelName = 'gemini-2.5-flash';

  late final GenerativeModel _model;
  late final GenerativeModel _recipeModel;

  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal() {
    _model = GenerativeModel(
      model: _modelName,
      apiKey: _apiKey,
      generationConfig: GenerationConfig(temperature: 0.2),
    );
    _recipeModel = GenerativeModel(
      model: _modelName,
      apiKey: _apiKey,
      generationConfig: GenerationConfig(temperature: 0.7),
    );
  }

  Future<FoodRecognitionResult> recognizeFoodFromImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final mimeType = imageFile.path.endsWith('.png') ? 'image/png' : 'image/jpeg';

    final response = await _model.generateContent([
      Content.multi([
        DataPart(mimeType, bytes),
        TextPart('''Eres un experto en nutrición. Analiza esta imagen de comida y devuelve SOLO un JSON (sin markdown, sin etiquetas) con:
{
  "foodName": "nombre del plato en español",
  "calories": numero,
  "protein": numero en gramos,
  "carbs": numero en gramos,
  "fat": numero en gramos,
  "sugar": numero en gramos,
  "fiber": numero en gramos,
  "servingSize": "tamaño estimado de la porción"
}
Estima basándote en el tamaño visual de la porción. Si no estás seguro, da tu mejor estimación.'''),
      ]),
    ]);

    return _parseResponse(response.text ?? '');
  }

  Future<FoodRecognitionResult> recognizeFoodFromAudio(String transcript) async {
    final response = await _model.generateContent([
      Content.text('''Eres un experto en nutrición. Analiza esta descripción de comida y devuelve SOLO un JSON (sin markdown, sin etiquetas) con:
{
  "foodName": "nombre de la comida en español",
  "calories": numero,
  "protein": numero en gramos,
  "carbs": numero en gramos,
  "fat": numero en gramos,
  "sugar": numero en gramos,
  "fiber": numero en gramos,
  "servingSize": "tamaño de la porción descrita"
}

Descripción del usuario: "$transcript"

Calcula los macros para una porción razonable. Si el usuario dice "un plato de pasta", estima para un plato normal. Si dice "200g de arroz", usa esa cantidad.'''),
    ]);

    return _parseResponse(response.text ?? '');
  }

  Future<String> getRecipeRecommendation({
    required double availableCalories,
    required double availableProtein,
    required double availableCarbs,
    required double availableFat,
    String? mealType,
    List<String>? preferences,
  }) async {
    final prefsText = preferences != null && preferences.isNotEmpty
        ? 'Preferencias: ${preferences.join(", ")}.'
        : '';

    final response = await _recipeModel.generateContent(
      [Content.text('''Eres un chef nutricionista. Recomienda una receta con estos macros disponibles:
- Calorías: ${availableCalories.toInt()} kcal
- Proteína: ${availableProtein.toInt()}g
- Carbs: ${availableCarbs.toInt()}g
- Grasas: ${availableFat.toInt()}g
${mealType != null ? 'Tipo de comida: $mealType.' : ''}
$prefsText

Devuelve SOLO un JSON (sin markdown, sin etiquetas) con:
{
  "name": "nombre de la receta",
  "ingredients": ["ingrediente 1 con cantidad", "ingrediente 2 con cantidad"],
  "instructions": "instrucciones breves de preparación",
  "calories": numero,
  "protein": numero,
  "carbs": numero,
  "fat": numero
}

Mantén las recetas sencillas y con ingredientes comunes.'''),
    ]);

    return response.text ?? '{"name": "Error", "ingredients": [], "instructions": "No disponible"}';
  }

  FoodRecognitionResult _parseResponse(String text) {
    try {
      final cleaned = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final json = jsonDecode(cleaned) as Map<String, dynamic>;
      return FoodRecognitionResult(
        foodName: json['foodName'] as String? ?? 'Comida',
        calories: (json['calories'] as num?)?.toDouble() ?? 0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0,
        sugar: (json['sugar'] as num?)?.toDouble() ?? 0,
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        servingSize: json['servingSize'] as String?,
      );
    } catch (e) {
      return FoodRecognitionResult(
        foodName: 'Error al analizar',
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
        sugar: 0,
      );
    }
  }
}
