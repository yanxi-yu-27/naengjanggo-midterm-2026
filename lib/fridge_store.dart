import 'package:flutter/foundation.dart';

import 'api.dart';
import 'models.dart';

/// 서버가 확인한 저장 결과를 목록과 상세 화면에서 공유한다.
class FridgeStore extends ChangeNotifier {
  final Map<int, Item> _saved = {};

  final Set<int> _deletedIds = {};

  void clearChanges() {
    _saved.clear();
    _deletedIds.clear();
  }

  Item current(Item item) => _saved[item.id] ?? item;

  List<Item> withSaved(List<Item> items) => [
    ...{
      for (final item in items)
        if (!_deletedIds.contains(item.id)) item.id: item,
      ..._saved,
    }.values,
  ];

  Future<void> save({
    int? id,
    required String title,
    required String subtitle,
  }) async {
    final item = await saveItem(id: id, title: title, subtitle: subtitle);
    _deletedIds.remove(item.id);
    _saved[item.id] = item;
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await deleteItem(id);
    _saved.remove(id);
    _deletedIds.add(id);
    notifyListeners();
  }
}
