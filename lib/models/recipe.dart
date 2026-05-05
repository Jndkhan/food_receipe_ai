/// Domain model for AI-generated recipe payloads.
class Recipe {
  const Recipe({
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
  });

  final String prepTime;
  final String cookTime;
  final int servings;
  final String difficulty;
  final List<String> ingredients;
  final List<String> steps;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      prepTime: _stringField(json, 'prep_time'),
      cookTime: _stringField(json, 'cook_time'),
      servings: _intField(json, 'servings'),
      difficulty: _stringField(json, 'difficulty'),
      ingredients: _stringList(json['ingredients']),
      steps: _stringList(json['steps']),
    );
  }

  static String _stringField(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return '';
    if (v is String) return v.trim();
    return v.toString();
  }

  static int _intField(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is String) return int.tryParse(v.trim()) ?? 0;
    return 0;
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((e) {
          if (e is String) return e.trim();
          return e?.toString().trim() ?? '';
        })
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
