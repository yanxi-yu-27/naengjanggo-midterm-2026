import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mid_project_template/models.dart';
import 'package:mid_project_template/screens/a_list_screen.dart';
import 'package:mid_project_template/screens/c_result_sheet.dart';

void main() {
  for (final reduceMotion in [false, true]) {
    testWidgets('recipe transition honors Reduce Motion: $reduceMotion', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => RecipeDetailSheet.show(
                  context,
                  const Recipe(
                    id: 10,
                    title: '간단 요리',
                    time: '5분',
                    ingredients: ['계란'],
                    reason: '테스트',
                  ),
                  const ['계란'],
                ),
                child: const Text('상세 열기'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('상세 열기'));
      await tester.pumpAndSettle();
      final route = ModalRoute.of(
        tester.element(find.byType(RecipeDetailSheet)),
      )!;
      expect(
        route.transitionDuration,
        Duration(milliseconds: reduceMotion ? 0 : 300),
      );
      expect(
        route.reverseTransitionDuration,
        Duration(milliseconds: reduceMotion ? 0 : 220),
      );
    });
  }

  testWidgets('dark pattern comparison is off the main flow by default', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ListScreen(load: () async => const [])),
    );
    await tester.pumpAndSettle();
    expect(find.text('다크패턴 예시'), findsNothing);

    await tester.tap(find.byTooltip('앱 메뉴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다크패턴 예시 비교'));
    await tester.pumpAndSettle();

    expect(find.text('다크패턴 예시'), findsOneWidget);
    expect(find.text('정직한 버전'), findsOneWidget);
    final choices = find.byType(CheckboxListTile);
    expect(tester.widget<CheckboxListTile>(choices.at(0)).value, true);
    expect(tester.widget<CheckboxListTile>(choices.at(1)).value, false);

    await tester.tap(choices.at(1));
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(choices.at(0)).value, true);
    expect(tester.widget<CheckboxListTile>(choices.at(1)).value, true);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('앱 메뉴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다크패턴 예시 비교'));
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(choices.at(1)).value, false);
  });
}
