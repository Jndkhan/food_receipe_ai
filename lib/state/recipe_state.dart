import '../models/recipe.dart';

/// Discriminated states for the recipe generation flow.
sealed class RecipeState {
  const RecipeState();
}

final class RecipeInitial extends RecipeState {
  const RecipeInitial();
}

final class RecipeLoading extends RecipeState {
  const RecipeLoading();
}

final class RecipeLoaded extends RecipeState {
  const RecipeLoaded(this.recipe);

  final Recipe recipe;
}

final class RecipeError extends RecipeState {
  const RecipeError(this.message);

  final String message;
}
