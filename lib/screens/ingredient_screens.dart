import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../fridge_store.dart';
import '../models.dart';

/// 상세 화면은 공유 상태를 구독하고 삭제 요청의 진행 상태를 관리한다.
class IngredientDetail extends StatefulWidget {
  const IngredientDetail({super.key, required this.item});

  final Item item;

  @override
  State<IngredientDetail> createState() => _IngredientDetailState();
}

class _IngredientDetailState extends State<IngredientDetail> {
  bool _deleting = false;
  String? _deleteError;

  Future<void> _confirmDelete(Item item, FridgeStore store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('재료를 삭제할까요?'),
        content: Text('냉장고에서 ${item.title} 재료를 삭제합니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deleting) return;
    setState(() {
      _deleting = true;
      _deleteError = null;
    });
    try {
      await store.delete(item.id);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _deleteError = error.message;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FridgeStore>();
    final current = store.current(widget.item);
    return PopScope(
      canPop: !_deleting,
      child: Scaffold(
        appBar: AppBar(title: const Text('재료 상세')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              current.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(current.subtitle.isEmpty ? '아직 메모가 없어요.' : current.subtitle),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: _deleting
                    ? null
                    : () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: store,
                            child: IngredientForm(item: current),
                          ),
                        ),
                      ),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('재료 수정'),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _deleting
                    ? null
                    : () => _confirmDelete(current, store),
                icon: const Icon(Icons.delete_outline),
                label: Text(_deleting ? '삭제 중…' : '재료 삭제'),
              ),
            ),
            if (_deleteError case final error?)
              Semantics(liveRegion: true, child: Text(error)),
          ],
        ),
      ),
    );
  }
}

/// 폼은 입력 컨트롤러와 저장 진행 상태를 관리한다.
class IngredientForm extends StatefulWidget {
  const IngredientForm({super.key, this.item});

  final Item? item;

  @override
  State<IngredientForm> createState() => _IngredientFormState();
}

class _IngredientFormState extends State<IngredientForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _note = TextEditingController(text: widget.item?.subtitle);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final store = context.read<FridgeStore>();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await store.save(
        id: widget.item?.id,
        title: _title.text.trim(),
        subtitle: _note.text.trim(),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? '재료 추가' : '재료 수정')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _title,
              enabled: !_saving,
              maxLength: 40,
              decoration: const InputDecoration(labelText: '재료 이름'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '재료 이름을 입력해 주세요.';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _note,
              enabled: !_saving,
              maxLength: 120,
              maxLines: 3,
              decoration: const InputDecoration(labelText: '메모 (선택)'),
            ),
            const SizedBox(height: 16),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Semantics(liveRegion: true, child: Text(error)),
              ),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? '저장 중…' : '저장'),
            ),
          ],
        ),
      ),
    ),
  );
}
