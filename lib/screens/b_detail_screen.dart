// 화면 B: GET /recipes의 예시 레시피를 선택 재료 일치율로 정렬한다.
// 디자인 가이드 대응표 (docs/디자인가이드.md)
// B-1 | AppBar + BackButton | 추천 목록 제목·뒤로 | P03 · P04
// B-2 | Wrap(Chip) | 선택한 재료 | P06
// B-3 | Text | 예시 추천 안내 | P01 · P10
// B-4 | Card + Row + Text | 레시피 비교 카드 | P04 · P06 · P08
// B-5 | LoadingView | 레시피 로딩 | P01
// B-6 | ErrorView + FilledButton | 레시피 오류·다시 시도 | P09
// B-7 | EmptyView | 빈 레시피 안내 | P01
import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../widgets.dart';
import 'c_result_sheet.dart';
import 'daily_tip_dialog.dart';

const _background = Color(0xFFFFF8F9);
const _accent = Color(0xFFD55B82);
const _pink = Color(0xFFF9DFE7);
const _text = Color(0xFF402932);

class RecipeRecommendationScreen extends StatefulWidget {
  const RecipeRecommendationScreen({
    super.key,
    required this.selectedIngredients,
    this.load = fetchRecipes,
  });

  final List<String> selectedIngredients;
  final RecipesLoader load;

  @override
  State<RecipeRecommendationScreen> createState() =>
      _RecipeRecommendationScreenState();
}

class _RecipeRecommendationScreenState
    extends State<RecipeRecommendationScreen> {
  late Future<List<Recipe>> _future = widget.load();

  // STATE: GET 응답 상태 → B-4 목록 / B-5 로딩 / B-6 오류 / B-7 빈 안내
  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  void _openRecipeDetails(Recipe recipe) {
    RecipeDetailSheet.show(context, recipe, widget.selectedIngredients);
  }

  List<Recipe> _rankRecipes(List<Recipe> recipes) {
    final owned = widget.selectedIngredients.map(ingredientKey).toSet();
    double score(Recipe recipe) {
      final needed = recipe.ingredients.map(ingredientKey).toSet();
      if (needed.isEmpty) return 0;
      return needed.intersection(owned).length / needed.length;
    }

    return [...recipes]..sort((a, b) {
      final byMatch = score(b).compareTo(score(a));
      return byMatch == 0 ? a.id.compareTo(b.id) : byMatch;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: _accent).copyWith(
          primary: _accent,
          onPrimary: Colors.white,
          surface: _background,
          onSurface: _text,
          onSurfaceVariant: _text,
          primaryContainer: _pink,
          onPrimaryContainer: _text,
        ),
        textTheme: theme.textTheme.apply(bodyColor: _text, displayColor: _text),
      ),
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: _text,
          surfaceTintColor: Colors.transparent,
          title: const Text('추천 레시피'),
          actions: [
            TextButton(
              onPressed: () {
                final bundle = DefaultAssetBundle.of(context);
                final date = DateTime.now();
                showDialog<void>(
                  context: context,
                  animationStyle: MediaQuery.disableAnimationsOf(context)
                      ? AnimationStyle.noAnimation
                      : null,
                  builder: (_) => DailyTipDialog(
                    load: () => loadDailyTip(bundle: bundle, date: date),
                  ),
                );
              },
              child: const Text('오늘의 한 줄 추천'),
            ),
          ],
        ), // B-1 P03 P04
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = constraints.maxWidth < 600 ? 20.0 : 32.0;
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: EdgeInsets.all(padding),
                    children: [
                      const Text(
                        '선택한 재료',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final ingredient in widget.selectedIngredients)
                            Chip(
                              label: Text(ingredient),
                              backgroundColor: _pink,
                              side: BorderSide.none,
                            ),
                        ],
                      ), // B-2 P06
                      const SizedBox(height: 24),
                      const Text(
                        '재료 매칭 결과',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ), // B-3 P01
                      const SizedBox(height: 8),
                      const Text(
                        '선택한 재료로 얼마나 만들기 쉬운지 비교해 보세요.',
                        style: TextStyle(height: 1.6),
                      ), // B-3 P10
                      const SizedBox(height: 24),
                      FutureBuilder<List<Recipe>>(
                        future: _future,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const LoadingView(
                              label: '레시피를 불러오는 중…',
                            ); // B-5 P01
                          }
                          if (snapshot.hasError) {
                            return ErrorView(
                              title: '레시피를 불러오지 못했습니다.',
                              message: '${snapshot.error}',
                              onRetry: _retry,
                            ); // B-6 P09
                          }
                          final recipes = _rankRecipes(
                            snapshot.data ?? const <Recipe>[],
                          );
                          if (recipes.isEmpty) {
                            return const EmptyView(
                              message: '아직 준비된 예시 레시피가 없습니다.',
                            ); // B-7 P01
                          }
                          return Column(
                            children: [
                              for (final recipe in recipes)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: RecipeCard(
                                    recipe: recipe,
                                    selectedIngredients:
                                        widget.selectedIngredients,
                                    onTap: () => _openRecipeDetails(recipe),
                                  ),
                                ), // B-4 P04 P08
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 같은 위치·크기의 사진 영역으로 세 요리를 쉽게 비교한다.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.selectedIngredients,
    required this.onTap,
  });
  final Recipe recipe;
  final List<String> selectedIngredients;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // STATE: A에서 전달한 선택 재료 → B-4 있는 재료 / 부족한 재료 표시
    // 이름 일치 여부만 비교한다. 추천 순서·점수·레시피 데이터는 바꾸지 않는다.
    final available = selectedIngredients.map(ingredientKey).toSet();
    final owned = recipe.ingredients
        .where((name) => available.contains(ingredientKey(name)))
        .toList();
    final missing = recipe.ingredients
        .where((name) => !available.contains(ingredientKey(name)))
        .toList();
    // mock의 기재 순서를 유지하며 앞의 두 개만 표시한다 (중요도 계산 없음).
    final missingSummary = missing.isEmpty
        ? '없음'
        : '${missing.take(2).join(', ')}${missing.length > 2 ? ' 외 ${missing.length - 2}개' : ''}';
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _pink),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecipeImage(
                assetPath: recipe.imageAsset,
                title: recipe.title,
              ), // B-4 P04 P08 P09: 로컬 이미지·고정 크기·실패 대체 표시
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '예상 ${recipe.time}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '있는 재료: ${owned.isEmpty ? '없음' : owned.join(', ')}',
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ), // B-4 P06: 색상에 의존하지 않는 명시적 분류
                    const SizedBox(height: 6),
                    Text(
                      '부족한 재료: $missingSummary',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ), // B-4 P06 P08: 최대 두 이름과 나머지 개수
                    const SizedBox(height: 10),
                    Text(
                      recipe.reason,
                      style: const TextStyle(fontSize: 13, height: 1.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ); // B-4 P04 P06 P08
  }
}
