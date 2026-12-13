import 'package:flutter/material.dart';

/// 비교 화면은 설명용이므로 사용자의 실제 설정을 읽거나 바꾸지 않는다.
class DarkPatternScreen extends StatefulWidget {
  const DarkPatternScreen({super.key});

  @override
  State<DarkPatternScreen> createState() => _DarkPatternScreenState();
}

class _DarkPatternScreenState extends State<DarkPatternScreen> {
  bool _deceptiveChecked = true;
  bool _honestChecked = false;

  Widget _example(
    BuildContext context, {
    required String title,
    required bool checked,
    required String explanation,
    required ValueChanged<bool?> onChanged,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: checked,
              onChanged: onChanged,
              title: const Text('홍보 알림 받기'),
            ),
            const SizedBox(height: 12),
            Text(explanation),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deceptive = _example(
      context,
      title: '다크패턴 예시',
      checked: _deceptiveChecked,
      onChanged: (value) => setState(() => _deceptiveChecked = value ?? false),
      explanation: '홍보 수신이 미리 선택되어 있으면, 사용자가 원하지 않아도 그대로 지나치기 쉽습니다.',
    );
    final honest = _example(
      context,
      title: '정직한 버전',
      checked: _honestChecked,
      onChanged: (value) => setState(() => _honestChecked = value ?? false),
      explanation: '기본값을 비워 두면 홍보 알림을 받고 싶은 사용자만 직접 선택할 수 있습니다.',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('다크패턴 예시 비교')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('학습용 예시입니다. 실제 알림 등록이나 개인정보 수집은 없습니다.'),
                const Text('AI 도움으로 작성한 비교 문구'),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (_, constraints) => constraints.maxWidth >= 600
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: deceptive),
                            Expanded(child: honest),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [deceptive, honest],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
