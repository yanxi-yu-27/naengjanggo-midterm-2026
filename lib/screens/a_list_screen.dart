import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../models.dart';
import '../widgets.dart';
import '../fridge_store.dart';
import 'b_detail_screen.dart';
import 'ingredient_screens.dart';
import 'dark_pattern_screen.dart';

const wideBreakpoint = 600.0;
const _cream = Color(0xFFFFF8F7);
const _pink = Color(0xFFFBE3E9);
const _mutedPink = Color(0xFFE5A6B9);
const _ink = Color(0xFF29232A);
const _accent = Color(0xFFD65D82);
const _softPink = Color(0xFFF5C5D2);
const _secondaryText = Color(0xFF8C6874);
const _disabledPink = Color(0xFFF4DCE4);

/// 내 냉장고. 기존 ListScreen 생성자와 loader 계약을 유지한다.
class ListScreen extends StatefulWidget {
  const ListScreen({
    super.key,
    this.load = fetchItems,
    this.loadNotes = fetchNotes,
    this.loadRecipes = fetchRecipes,
  });

  final ItemsLoader load;
  // 기존 호출부와의 호환용. V1에서는 상세 화면을 열지 않는다.
  final NotesLoader loadNotes;
  final RecipesLoader loadRecipes;

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  late Future<List<Item>> _future = widget.load();
  final Set<int> _selectedIds = {};
  final FridgeStore _store = FridgeStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openIngredient(Widget screen) async {
    final removedId = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) =>
            ChangeNotifierProvider.value(value: _store, child: screen),
      ),
    );
    if (!mounted || removedId == null) return;
    setState(() => _selectedIds.remove(removedId));
  }

  // STATE: 선택한 재료 ID → A-2 선택 표시, A-3 선택 개수·버튼 활성화 (임시 UI)
  void _toggle(int id) {
    setState(() {
      if (!_selectedIds.remove(id)) _selectedIds.add(id);
    });
  }

  void _retry() {
    setState(() {
      _selectedIds.clear();
      _store.clearChanges();
      _future = widget.load();
    });
  }

  Future<void> _openRecommendations() async {
    final items = _store.withSaved(await _future);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecipeRecommendationScreen(
          selectedIngredients: items
              .where((item) => _selectedIds.contains(item.id))
              .map((item) => item.title)
              .toList(),
          load: widget.loadRecipes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A에만 적용하는 테마 — B/C와 앱 공통 테마는 유지한다.
    return Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: _cream,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: _accent,
              brightness: Brightness.light,
            ).copyWith(
              primary: _accent,
              onPrimary: Colors.white,
              primaryContainer: _pink,
              onPrimaryContainer: _ink,
              secondary: _secondaryText,
              onSecondary: Colors.white,
              secondaryContainer: _softPink,
              onSecondaryContainer: _ink,
              surface: _cream,
              surfaceTint: _accent,
              onSurfaceVariant: _secondaryText,
              onSurface: _ink,
              outline: _mutedPink,
            ),
        textTheme: theme.textTheme.apply(bodyColor: _ink, displayColor: _ink),
      ),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _cream,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: '재료 추가',
              onPressed: () => _openIngredient(const IngredientForm()),
              icon: const Icon(Icons.add),
            ),
            PopupMenuButton<String>(
              tooltip: '앱 메뉴',
              onSelected: (_) => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const DarkPatternScreen()),
              ),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'dark-pattern', child: Text('다크패턴 예시 비교')),
              ],
            ),
          ],
          title: const Text(
            '냉장고 털기',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ), // A-1 P04
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = constraints.maxWidth >= wideBreakpoint
                  ? 40.0
                  : 24.0;
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(padding, 32, padding, 32),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 64).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              '내 냉장고',
                              style: TextStyle(
                                color: _accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ), // A-2 P04
                            const SizedBox(height: 12),
                            const Text(
                              '오늘 냉장고에 뭐가 있나요?',
                              style: TextStyle(
                                fontSize: 28,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                              ),
                            ), // A-2 P08
                            const SizedBox(height: 12),
                            const Text(
                              '가지고 있는 재료를 선택해 보세요.',
                              style: TextStyle(
                                color: _secondaryText,
                                fontSize: 16,
                                height: 1.6,
                              ),
                            ), // A-2 P08
                            const SizedBox(height: 36),
                            ListenableBuilder(
                              listenable: _store,
                              builder: (context, _) => FutureBuilder<List<Item>>(
                                future: _future,
                                builder: (context, snap) {
                                  if (snap.connectionState !=
                                      ConnectionState.done) {
                                    return const LoadingView(
                                      label: '재료를 불러오는 중…',
                                    ); // A-4 P01
                                  }
                                  if (snap.hasError) {
                                    return ErrorView(
                                      title: '재료를 불러오지 못했습니다.',
                                      message: '${snap.error}',
                                      onRetry: _retry,
                                    ); // A-5 P09
                                  }
                                  final items = _store.withSaved(
                                    snap.data ?? const <Item>[],
                                  );
                                  if (items.isEmpty) {
                                    return const EmptyView(
                                      message: '아직 등록된 재료가 없습니다.',
                                    ); // A-6 P01
                                  }
                                  return Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: [
                                      for (final item in items)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: ChoiceChip(
                                                label: Text(
                                                  item.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                selected: _selectedIds.contains(
                                                  item.id,
                                                ),
                                                onSelected: (_) =>
                                                    _toggle(item.id),
                                                showCheckmark: true,
                                                // 따뜻한 분홍 상태색으로 기본 보라색 효과를 대체한다.
                                                color:
                                                    WidgetStateProperty.resolveWith(
                                                      (states) {
                                                        if (states.contains(
                                                          WidgetState.selected,
                                                        )) {
                                                          return _pink;
                                                        }
                                                        return Colors.white;
                                                      },
                                                    ),
                                                checkmarkColor: _accent,
                                                selectedColor: _pink,
                                                backgroundColor: Colors.white,
                                                labelStyle: const TextStyle(
                                                  color: _ink,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 12,
                                                    ),
                                                side: BorderSide(
                                                  color:
                                                      _selectedIds.contains(
                                                        item.id,
                                                      )
                                                      ? _accent
                                                      : _mutedPink,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: '${item.title} 상세',
                                              icon: const Icon(
                                                Icons.info_outline,
                                                size: 19,
                                              ),
                                              onPressed: () => _openIngredient(
                                                IngredientDetail(item: item),
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 40),
                            const Spacer(),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                '선택한 재료 ${_selectedIds.length}개',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ), // A-3 P01
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _selectedIds.isEmpty
                                  ? null
                                  : _openRecommendations,
                              style: FilledButton.styleFrom(
                                backgroundColor: _accent,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: _disabledPink,
                                disabledForegroundColor: _secondaryText,
                                overlayColor: _softPink,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 18,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text(
                                '레시피 추천받기',
                                textAlign: TextAlign.center,
                              ),
                            ), // A-3 P04
                          ],
                        ),
                      ),
                    ),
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
