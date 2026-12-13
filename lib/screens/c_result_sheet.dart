// 화면 C: 레시피 상세 — B에서 받은 레시피와 선택 재료를 표시한다.
// 디자인 가이드 대응표 (docs/디자인가이드.md와 동일)
// C-1 | showModalBottomSheet + IconButton | 상세 제목·X 닫기 | P03
// C-2 | Text + RecipeImage | 요리 이름·사진·시간 | P04 · P08
// C-3 | Text | 전체·있는·부족한 재료 | P06
// C-4 | Text | 데모용 정적 데이터 안내 | P10
// C-5 | Column + Text | 세 단계 조리 예시 | P08
// C-6 | Text | 추천 이유 | P06
// C-7 | FilledButton | 닫기 | P03
import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';

const _background = Color(0xFFFFF8F9);
const _accent = Color(0xFFD55B82);
const _text = Color(0xFF402932);

// 미리 작성한 UI 데모용 설명. 실제 AI 생성·조리 계산은 하지 않는다.
const _demoSteps = {
  '김치볶음밥': [
    '김치를 잘게 썰어 팬에 가볍게 볶아요.',
    '밥을 넣고 김치와 골고루 섞어 볶아요.',
    '계란을 충분히 익혀 볶음밥 위에 올려요.',
  ],
  '계란볶음밥': [
    '양파를 잘게 썰고 계란을 풀어 준비해요.',
    '팬에서 양파를 볶고 계란을 넣어 충분히 익혀요.',
    '밥을 넣고 고루 섞어 볶은 뒤 그릇에 담아요.',
  ],
  '두부계란국': [
    '두부와 양파를 먹기 좋은 크기로 썰어요.',
    '냄비에 물을 끓이고 두부와 양파를 넣어요.',
    '푼 계란을 넣고 충분히 익힌 뒤 그릇에 담아요.',
  ],
};

class RecipeDetailSheet extends StatelessWidget {
  const RecipeDetailSheet({
    super.key,
    required this.recipe,
    required this.selectedIngredients,
  });

  final Recipe recipe;
  final List<String> selectedIngredients;

  static Future<void> show(
    BuildContext context,
    Recipe recipe,
    List<String> selectedIngredients,
  ) => showModalBottomSheet<void>(
    context: context,
    // 선택한 카드 위에 상세가 올라오면 목록과 상세의 관계를 알 수 있다.
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Duration(milliseconds: 300),
            reverseDuration: Duration(milliseconds: 220),
          ),
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    isDismissible: false,
    showDragHandle: false,
    backgroundColor: _background,
    constraints: const BoxConstraints(maxWidth: 720),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (_) => FractionallySizedBox(
      heightFactor: .92,
      child: RecipeDetailSheet(
        recipe: recipe,
        selectedIngredients: List.unmodifiable(selectedIngredients),
      ),
    ),
  ); // C-1 P03: 명확한 버튼으로 닫기, 스크롤 중 드래그·배경 탭 닫기 방지

  @override
  Widget build(BuildContext context) {
    // STATE: B에서 고른 레시피·A 선택 재료 → C 제목·사진·재료·정적 단계
    final available = selectedIngredients.map(ingredientKey).toSet();
    final owned = recipe.ingredients
        .where((name) => available.contains(ingredientKey(name)))
        .toList();
    final missing = recipe.ingredients
        .where((name) => !available.contains(ingredientKey(name)))
        .toList();
    final steps = _demoSteps[recipe.title] ?? const <String>[];
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: _accent).copyWith(
          primary: _accent,
          onPrimary: Colors.white,
          surface: _background,
          onSurface: _text,
        ),
        textTheme: theme.textTheme.apply(bodyColor: _text, displayColor: _text),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 20.0 : 32.0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(padding, 8, 8, 4),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '레시피 상세',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: '레시피 상세 닫기',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: _text),
                      ),
                    ],
                  ),
                ), // C-1 P03
                Expanded(
                  child: SingleChildScrollView(
                    key: const ValueKey('recipe-detail-scroll'),
                    padding: EdgeInsets.fromLTRB(padding, 12, padding, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        RecipeImage(
                          assetPath: recipe.imageAsset,
                          title: recipe.title,
                          width: constraints.maxWidth - padding * 2,
                          height: ((constraints.maxWidth - padding * 2) * .65)
                              .clamp(150.0, 280.0),
                        ), // C-2 P04 P08
                        const SizedBox(height: 12),
                        if (recipe.imageAsset != null)
                          Text(
                            '이미지: ChatGPT 생성',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        Text('예상 조리 시간: ${recipe.time}'), // C-2 P04
                        const SizedBox(height: 20),
                        Text(
                          '전체 재료: ${recipe.ingredients.join(', ')}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '있는 재료: ${owned.isEmpty ? '없음' : owned.join(', ')}',
                          style: const TextStyle(height: 1.6),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '부족한 재료: ${missing.isEmpty ? '없음' : missing.join(', ')}',
                          style: const TextStyle(height: 1.6),
                        ), // C-3 P06: 전체 이름, 비교 요약은 B 유지
                        const SizedBox(height: 24),
                        const Text(
                          '만드는 방법 · 데모용 정적 데이터',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '미리 작성한 조리 예시예요. 실시간 AI 생성 결과가 아니에요.',
                          style: TextStyle(fontSize: 13, height: 1.6),
                        ), // C-4 P10
                        const SizedBox(height: 12),
                        if (steps.isEmpty) const Text('아직 준비된 조리 예시가 없습니다.'),
                        for (final (index, step) in steps.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              '${index + 1}. $step',
                              style: const TextStyle(height: 1.6),
                            ),
                          ), // C-5 P08
                        const SizedBox(height: 12),
                        const Text(
                          '추천 이유',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recipe.reason,
                          style: const TextStyle(height: 1.6),
                        ), // C-6 P06
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(padding, 12, padding, 12),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('닫기'),
                  ),
                ), // C-7 P03
              ],
            );
          },
        ),
      ),
    );
  }
}
