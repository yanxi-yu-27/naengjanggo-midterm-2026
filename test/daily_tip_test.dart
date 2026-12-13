import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mid_project_template/screens/b_detail_screen.dart';
import 'package:mid_project_template/screens/daily_tip_dialog.dart';

class _PreloadedBundle extends CachingAssetBundle {
  _PreloadedBundle(this.contents);

  final String contents;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async => contents;
}

void main() {
  testWidgets('opens the bundled daily tip after five seconds', (tester) async {
    final expected = await tester.runAsync(
      () => loadDailyTip(bundle: rootBundle, date: DateTime.now()),
    );
    expect(expected, isNotNull);
    final contents = await tester.runAsync(
      () => rootBundle.loadString('assets/recommendations/daily_tips.txt'),
    );

    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => DefaultAssetBundle(
          bundle: _PreloadedBundle(contents!),
          child: child!,
        ),
        home: RecipeRecommendationScreen(
          selectedIngredients: const ['두부'],
          load: () async => const [],
        ),
      ),
    );
    await tester.tap(find.text('오늘의 한 줄 추천'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비된 추천을 불러오는 중…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(expected!), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text(expected), findsOneWidget);
    expect(find.text('AI 사전 생성 문구 · 실시간 생성 아님'), findsOneWidget);
  });

  testWidgets('shows error, retry and empty states', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: DailyTipDialog(
          load: () async {
            if (++calls == 1) throw StateError('unavailable');
            return null;
          },
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('한 줄 추천을 불러오지 못했습니다.'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pump();
    expect(find.text('준비된 추천을 불러오는 중…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('준비된 한 줄 추천이 없습니다.'), findsOneWidget);
    expect(calls, 2);
  });
}
