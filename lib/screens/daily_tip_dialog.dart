import 'package:flutter/material.dart';

import '../widgets.dart';

const _tipAsset = 'assets/recommendations/daily_tips.txt';

/// 사전에 작성한 문장을 불러온다. 날짜는 기기의 현지 날짜를 기준으로 삼는다.
Future<String?> loadDailyTip({
  required AssetBundle bundle,
  required DateTime date,
}) async {
  final contents = await bundle.loadString(_tipAsset);
  final tips = contents
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  if (tips.isEmpty) return null;
  final day = DateTime.utc(date.year, date.month, date.day);
  return tips[day.difference(DateTime.utc(2026)).inDays % tips.length];
}

class DailyTipDialog extends StatefulWidget {
  const DailyTipDialog({super.key, required this.load});

  final Future<String?> Function() load;

  @override
  State<DailyTipDialog> createState() => _DailyTipDialogState();
}

/// 같은 요청은 다시 그려져도 유지하고, 오류 뒤 다시 시도할 때만 새로 시작한다.
class _DailyTipDialogState extends State<DailyTipDialog> {
  late Future<String?> _tip = _prepare();

  Future<String?> _prepare() async {
    // 교수 피드백의 로딩 예시를 재현하는 연출이다. 실제 AI 호출은 없다.
    final (tip, _) = await (
      widget.load(),
      Future<void>.delayed(const Duration(seconds: 5)),
    ).wait;
    return tip;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('오늘의 한 줄 추천'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('AI 사전 생성 문구 · 실시간 생성 아님'),
          const SizedBox(height: 16),
          FutureBuilder<String?>(
            future: _tip,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LoadingView(label: '준비된 추천을 불러오는 중…');
              }
              if (snapshot.hasError) {
                return ErrorView(
                  title: '한 줄 추천을 불러오지 못했습니다.',
                  onRetry: () => setState(() {
                    _tip = _prepare();
                  }),
                );
              }
              final tip = snapshot.data;
              return tip == null
                  ? const EmptyView(message: '준비된 한 줄 추천이 없습니다.')
                  : Semantics(liveRegion: true, child: Text(tip));
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('닫기'),
        ),
      ],
    );
  }
}
