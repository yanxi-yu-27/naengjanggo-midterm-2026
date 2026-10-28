import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mid_project_template/models.dart';
import 'package:mid_project_template/widgets.dart';
import 'package:mid_project_template/screens/a_list_screen.dart';
import 'package:mid_project_template/screens/b_detail_screen.dart';
import 'package:mid_project_template/screens/c_result_sheet.dart';

void main() {
  final db =
      jsonDecode(File('mock_server/db.json').readAsStringSync())
          as Map<String, dynamic>;
  final recipes = (db['recipes'] as List)
      .map(Recipe.fromJson)
      .nonNulls
      .toList();
  final items = (db['items'] as List).map(Item.fromJson).nonNulls.toList();
  const firstSteps = [
    '1. 김치를 잘게 썰어 팬에 가볍게 볶아요.',
    '1. 양파를 잘게 썰고 계란을 풀어 준비해요.',
    '1. 두부와 양파를 먹기 좋은 크기로 썰어요.',
  ];

  void size(WidgetTester tester, Size value) {
    tester.view.physicalSize = value;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('세 카드 각각 올바른 사진·재료·세 단계, X/닫기로 B 복귀', (tester) async {
    size(tester, const Size(320, 568));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(1.5)),
          child: child!,
        ),
        home: RecipeRecommendationScreen(
          selectedIngredients: const ['계란', '밥'],
          load: () async => recipes,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
    for (final (index, recipe) in recipes.indexed) {
      await tester.ensureVisible(find.text(recipe.title));
      await tester.pumpAndSettle();
      final offset = list.position.pixels;
      await tester.tap(find.text(recipe.title));
      await tester.pumpAndSettle();
      final sheet = find.byType(RecipeDetailSheet);
      Finder text(String value) =>
          find.descendant(of: sheet, matching: find.text(value));
      expect(text(recipe.title), findsOneWidget);
      expect(text('예상 조리 시간: ${recipe.time}'), findsOneWidget);
      expect(text('전체 재료: ${recipe.ingredients.join(', ')}'), findsOneWidget);
      final owned = recipe.ingredients.where((x) => ['계란', '밥'].contains(x));
      final missing = recipe.ingredients.where((x) => !['계란', '밥'].contains(x));
      expect(
        text('있는 재료: ${owned.isEmpty ? '없음' : owned.join(', ')}'),
        findsOneWidget,
      );
      expect(
        text('부족한 재료: ${missing.isEmpty ? '없음' : missing.join(', ')}'),
        findsOneWidget,
      );
      final image = tester.widget<RecipeImage>(
        find.descendant(of: sheet, matching: find.byType(RecipeImage)),
      );
      expect(image.assetPath, recipe.imageAsset);
      expect(image.width, greaterThan(80));
      expect(text(firstSteps[index]), findsOneWidget);
      expect(
        find.descendant(
          of: sheet,
          matching: find.textContaining(RegExp(r'^[123]\. ')),
        ),
        findsNWidgets(3),
      );
      expect(text('만드는 방법 · 데모용 정적 데이터'), findsOneWidget);
      expect(
        tester.widget<BottomSheet>(find.byType(BottomSheet)).enableDrag,
        isFalse,
      );
      // 상단에서 아래로 드래그해도 닫히지 않는다.
      await tester.drag(text('레시피 상세'), const Offset(0, 160));
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.ensureVisible(text(recipe.reason));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (index == 1) {
        await tester.tap(text('닫기'));
      } else {
        await tester.tap(find.byTooltip('레시피 상세 닫기'));
      }
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('AI 추천 레시피'), findsOneWidget);
      expect(list.position.pixels, closeTo(offset, .01));
    }
  });

  testWidgets('넓은 창: C 최대 너비와 내부 스크롤', (tester) async {
    size(tester, const Size(1024, 768));
    await tester.pumpWidget(
      MaterialApp(
        home: RecipeRecommendationScreen(
          selectedIngredients: const [],
          load: () async => recipes,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('김치볶음밥'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(RecipeDetailSheet)).width,
      lessThanOrEqualTo(720),
    );
    await tester.ensureVisible(
      find.descendant(
        of: find.byType(RecipeDetailSheet),
        matching: find.text(recipes.first.reason),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeDetailSheet), findsNothing);
  });

  testWidgets('A → B → C → B → A 선택 유지', (tester) async {
    size(tester, const Size(400, 800));
    await tester.pumpWidget(
      MaterialApp(
        home: ListScreen(
          load: () async => items,
          loadRecipes: () async => recipes,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '계란'));
    await tester.tap(find.widgetWithText(ChoiceChip, '밥'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI 레시피 추천받기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('김치볶음밥'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('레시피 상세 닫기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('선택한 재료 2개'), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '계란')).selected,
      isTrue,
    );
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '밥')).selected,
      isTrue,
    );
  });
}
