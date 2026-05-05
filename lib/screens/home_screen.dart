import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../state/recipe_state.dart';

/// Food-magazine style home: hero placeholder, glass ingredients, no [setState].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Smart Recipe Finder',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A1410),
              Color(0xFF2D1810),
              Color(0xFF0D0C0A),
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<RecipeProvider>(
            builder: (context, recipeProvider, _) {
              return ListView(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset),
                children: [
                  _HeroImagePlaceholder(theme: theme),
                  const SizedBox(height: 24),
                  _DishInputCard(
                    controller: recipeProvider.dishController,
                    onGenerate: recipeProvider.generateRecipe,
                  ),
                  const SizedBox(height: 20),
                  _StateBody(state: recipeProvider.state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroImagePlaceholder extends StatelessWidget {
  const _HeroImagePlaceholder({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF5C4033),
                    Color(0xFF2A1810),
                  ],
                ),
              ),
            ),
            Center(
              child: Icon(
                Icons.restaurant_menu_rounded,
                size: 72,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Text(
                'Discover your next signature dish',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: const [
                    Shadow(
                      blurRadius: 12,
                      color: Colors.black54,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DishInputCard extends StatelessWidget {
  const _DishInputCard({
    required this.controller,
    required this.onGenerate,
  });

  final TextEditingController controller;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 8,
      color: const Color(0xFF1E1A18).withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'What are you craving?',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              cursorColor: const Color(0xFFE8B86D),
              decoration: InputDecoration(
                hintText: 'e.g. Chicken Karahi',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onGenerate(),
            ),
            const SizedBox(height: 14),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final empty = controller.text.trim().isEmpty;
                return FilledButton.icon(
                  onPressed: empty ? null : onGenerate,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Generate Recipe'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFFE8B86D),
                    foregroundColor: const Color(0xFF1A1410),
                    disabledBackgroundColor: Colors.white24,
                    disabledForegroundColor: Colors.white38,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StateBody extends StatelessWidget {
  const _StateBody({required this.state});

  final RecipeState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      RecipeInitial() => const SizedBox.shrink(),
      RecipeLoading() => const _ChefCookingPanel(),
      RecipeLoaded(:final recipe) => _RecipeResultMagazine(recipe: recipe),
      RecipeError(:final message) => _ErrorBanner(message: message),
    };
  }
}

/// Shimmer + playful copy while the model runs.
class _ChefCookingPanel extends StatelessWidget {
  const _ChefCookingPanel();

  @override
  Widget build(BuildContext context) {
    final base = Colors.white.withValues(alpha: 0.12);
    final highlight = Colors.white.withValues(alpha: 0.28);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      period: const Duration(milliseconds: 1200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.soup_kitchen_outlined,
                size: 40,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Chef is cooking…',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Gathering ingredients and steps from Gemini.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF4A1515).withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFFFB4AB)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Color(0xFFFFDAD6)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeResultMagazine extends StatelessWidget {
  const _RecipeResultMagazine({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = recipe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          r.difficulty.isEmpty ? 'Recipe' : r.difficulty,
          style: theme.textTheme.labelLarge?.copyWith(
            color: const Color(0xFFE8B86D),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${r.prepTime} prep · ${r.cookTime} cook · ${r.servings} servings',
          style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 20),
        Text(
          'Ingredients',
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        _GlassIngredientsCard(ingredients: r.ingredients),
        const SizedBox(height: 24),
        Text(
          'Steps',
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(r.steps.length, (i) {
          final step = r.steps[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFFE8B86D),
                  foregroundColor: const Color(0xFF1A1410),
                  child: Text('${i + 1}'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _GlassIngredientsCard extends StatelessWidget {
  const _GlassIngredientsCard({required this.ingredients});

  final List<String> ingredients;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.06),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.fiber_manual_record,
                        size: 8,
                        color: const Color(0xFFE8B86D).withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          line,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.95),
                                height: 1.4,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
