// 내 냉장고 V1: 3상태, 다중 선택, 임시 추천, 창 너비 적응형 테스트.
// 네트워크를 쓰지 않도록 ListScreen에 가짜 loader를 넣는다 → json-server 없이 `flutter test`가 돈다.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mid_project_template/api.dart';
import 'package:mid_project_template/models.dart';
import 'package:mid_project_template/widgets.dart';
import 'package:flutter/services.dart';
import 'package:mid_project_template/screens/a_list_screen.dart';
import 'package:mid_project_template/screens/b_detail_screen.dart';
import 'package:mid_project_template/screens/c_result_sheet.dart';

const _items = [
  Item(id: 1, title: '계란', subtitle: '설명 1', image: '', tags: ['태그']),
  Item(id: 2, title: '밥', subtitle: '설명 2', image: ''),
];

Future<List<Note>> _noNotes(int _) async => const [];

Widget _app(ItemsLoader load) => MaterialApp(
  home: ListScreen(
    load: load,
    loadNotes: _noNotes,
    loadRecipes: () async => _recipes,
  ),
);

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _recipes = [
  Recipe(
    id: 1,
    title: '김치볶음밥',
    time: '약 15분',
    ingredients: ['김치', '밥', '계란'],
    reason: '간편한 한 끼 예시예요.',
  ),
  Recipe(
    id: 2,
    title: '계란볶음밥',
    time: '약 10분',
    ingredients: ['계란', '밥', '양파'],
    reason: '바쁜 날 준비하는 예시예요.',
  ),
  Recipe(
    id: 3,
    title: '두부계란국',
    time: '약 15분',
    ingredients: ['두부', '계란', '양파'],
    reason: '따뜻한 한 끼 예시예요.',
  ),
];

void main() {
  testWidgets('3상태: 로딩 → 오류 → 다시 시도 → 성공', (tester) async {
    _setSize(tester, const Size(400, 800));

    // 로딩 → 오류
    final first = Completer<List<Item>>();
    var calls = 0;
    await tester.pumpWidget(
      _app(() => ++calls == 1 ? first.future : Future.value(_items)),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('재료를 불러오는 중…'), findsOneWidget);

    first.completeError(Exception('테스트 오류'));
    await tester.pumpAndSettle();
    expect(find.text('재료를 불러오지 못했습니다.'), findsOneWidget);

    // 다시 시도 → 성공
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('계란'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('3상태: 빈 상태', (tester) async {
    await tester.pumpWidget(_app(() async => const []));
    await tester.pumpAndSettle();
    expect(find.text('아직 등록된 재료가 없습니다.'), findsOneWidget);
  });

  testWidgets('A → B 선택 전달, 뒤로 가면 다중 선택 유지', (tester) async {
    _setSize(tester, const Size(400, 800));
    var loads = 0;
    await tester.pumpWidget(
      _app(() async {
        loads++;
        return _items;
      }),
    );
    await tester.pumpAndSettle();

    FilledButton recommendation() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'AI 레시피 추천받기'),
    );
    expect(recommendation().onPressed, isNull);
    expect(find.text('선택한 재료 0개'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '계란'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '밥'));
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
    await tester.tap(find.text('AI 레시피 추천받기'));
    await tester.pumpAndSettle();
    expect(find.text('AI 추천 레시피'), findsOneWidget);
    expect(
      tester
          .widget<RecipeRecommendationScreen>(
            find.byType(RecipeRecommendationScreen),
          )
          .selectedIngredients,
      ['계란', '밥'],
    );
    expect(find.byType(RecipeCard), findsNWidgets(3));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('선택한 재료 2개'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '계란'));
    await tester.pumpAndSettle();
    expect(find.text('선택한 재료 1개'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '밥'));
    await tester.pumpAndSettle();
    expect(recommendation().onPressed, isNull);
    expect(loads, 1); // 선택 변경은 GET을 다시 보내지 않는다.
  });

  testWidgets('좁은 창·넓은 창·큰 글자에서도 오버플로 없이 표시', (tester) async {
    final ingredients = ['계란', '밥', '김치', '두부', '감자', '양파'].indexed
        .map(
          (entry) =>
              Item(id: entry.$1, title: entry.$2, subtitle: '', image: ''),
        )
        .toList();
    for (final size in [const Size(320, 568), const Size(1024, 768)]) {
      _setSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.5)),
            child: child!,
          ),
          home: ListScreen(load: () async => ingredients),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNWidgets(6));
      await tester.ensureVisible(find.text('AI 레시피 추천받기'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(FilledButton)).width,
        lessThanOrEqualTo(720),
      );
    }
  });
  testWidgets('B 로딩 → 오류 → 재시도 → 성공, 상세 열기', (tester) async {
    _setSize(tester, const Size(400, 800));
    final pending = Completer<List<Recipe>>();
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: RecipeRecommendationScreen(
          selectedIngredients: const ['감자'],
          load: () => ++calls == 1 ? pending.future : Future.value(_recipes),
        ),
      ),
    );
    expect(find.text('레시피를 불러오는 중…'), findsOneWidget);
    pending.completeError(Exception('테스트 오류'));
    await tester.pumpAndSettle();
    expect(find.text('레시피를 불러오지 못했습니다.'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.byType(RecipeCard), findsNWidgets(3));
    expect(find.text('예시 추천 결과'), findsOneWidget);
    await tester.tap(find.text('김치볶음밥'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeDetailSheet), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.byTooltip('레시피 상세 닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('B 빈 상태', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RecipeRecommendationScreen(
          selectedIngredients: const ['계란'],
          load: () async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('아직 준비된 예시 레시피가 없습니다.'), findsOneWidget);
  });

  testWidgets('B 좁은 창·넓은 창과 큰 글자, 세 카드 스크롤', (tester) async {
    for (final size in [const Size(320, 568), const Size(1024, 768)]) {
      _setSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.5)),
            child: child!,
          ),
          home: RecipeRecommendationScreen(
            selectedIngredients: const ['계란', '밥', '김치', '두부', '감자', '양파'],
            load: () async => _recipes,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RecipeCard), findsNWidgets(3));
      await tester.ensureVisible(find.text('두부계란국'));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeImage), findsNWidgets(3));
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(RecipeCard).first).width,
        lessThanOrEqualTo(760),
      );
    }
  });
  testWidgets('B 카드: 있는 재료와 부족 재료 0·1·2·3종 표시', (tester) async {
    _setSize(tester, const Size(400, 800));
    final cases = [
      (selected: <String>[], owned: '없음', missing: '김치, 밥 외 1개'),
      (selected: ['계란'], owned: '계란', missing: '김치, 밥'),
      (selected: ['밥', '계란'], owned: '밥, 계란', missing: '김치'),
      (selected: ['김치', '밥', '계란'], owned: '김치, 밥, 계란', missing: '없음'),
    ];
    for (final sample in cases) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: _recipes.first,
              selectedIngredients: sample.selected,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.text('있는 재료: ${sample.owned}'), findsOneWidget);
      expect(find.text('부족한 재료: ${sample.missing}'), findsOneWidget);
      expect(find.byType(RecipeImage), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('B 긴 부족 목록: 두 이름만 노출, 나머지 개수, 좁은 창 줄바꿈', (tester) async {
    _setSize(tester, const Size(320, 568));
    const recipe = Recipe(
      id: 99,
      title: '예시 요리',
      time: '약 15분',
      ingredients: ['김치', '밥', '계란', '두부', '양파'],
      reason: '간단한 한 끼 예시예요.',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: RecipeCard(
                recipe: recipe,
                selectedIngredients: const [],
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('부족한 재료: 김치, 밥 외 3개'), findsOneWidget);
    expect(find.textContaining('계란'), findsNothing);
    expect(find.textContaining('두부'), findsNothing);
    expect(find.textContaining('양파'), findsNothing);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RecipeCard)).height, lessThan(400));
  });
  testWidgets('등록된 세 사진: 경로·실제 JPEG 디코딩·크기·cover', (tester) async {
    const paths = [
      'assets/images/kimchi_fried_rice.jpg',
      'assets/images/egg_fried_rice.jpg',
      'assets/images/tofu_egg_soup.jpg',
    ];
    for (final entry in _recipes.indexed) {
      expect(entry.$2.imageAsset, paths[entry.$1]);
      // 별도 isolate 작업을 기다려 실제 파일의 이미지 디코딩까지 확인한다.
      await tester.runAsync(() async {
        final data = await rootBundle.load(paths[entry.$1]);
        final image = await decodeImageFromList(data.buffer.asUint8List());
        expect(image.width, greaterThan(0));
        expect(image.height, greaterThan(0));
        image.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RecipeImage(
              assetPath: entry.$2.imageAsset,
              title: entry.$2.title,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, paths[entry.$1]);
      expect(image.fit, BoxFit.cover);
      expect(tester.getSize(find.byType(RecipeImage)), const Size(80, 96));
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        BorderRadius.circular(12),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('누락된 사진: 대체 안내, 큰 글자에서도 예외 없음', (tester) async {
    _setSize(tester, const Size(320, 568));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const Center(
          child: RecipeImage(
            assetPath: 'assets/images/missing_test_image.jpg',
            title: '예시 요리',
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      try {
        await precacheImage(
          const AssetImage('assets/images/missing_test_image.jpg'),
          tester.element(find.byType(RecipeImage)),
          onError: (error, stack) {},
        );
      } catch (_) {
        // 실패 표시는 RecipeImage.errorBuilder에서 처리한다.
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('사진을 불러오지 못했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
