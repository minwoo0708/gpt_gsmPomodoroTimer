import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../controllers/pomodoro_controller.dart';

/// 최근 7일 동안 날짜별로 완료한 집중 횟수를 보여 준다.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.controller});

  final PomodoroController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('기록')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final days = controller.lastSevenDays;
            final total = days.fold(0, (sum, d) => sum + d.count);
            final highest = days.fold(0, (top, d) => max(top, d.count));
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  '최근 7일 총 $total회',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, d) in days.indexed)
                      Expanded(
                        child: _DayBar(
                          day: d.day,
                          count: d.count,
                          ratio: highest == 0 ? 0 : d.count / highest,
                          isToday: i == days.length - 1,
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.count,
    required this.ratio,
    required this.isToday,
  });

  static const _maxBarHeight = 160.0;

  final DateTime day;
  final int count;

  /// 가장 많이 완료한 날을 1로 둔 막대 높이의 비율.
  final double ratio;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final weekday = '월화수목금토일'[day.weekday - 1];
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: isToday ? color : null,
      fontWeight: isToday ? FontWeight.bold : null,
    );

    return Semantics(
      container: true,
      label: '${day.month}월 ${day.day}일 $weekday요일 $count회',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            // 막대가 짧은 날은 위를 비워, 모든 막대의 바닥을 맞춘다.
            SizedBox(height: _maxBarHeight * (1 - ratio)),
            _fit('$count', labelStyle),
            const SizedBox(height: 4),
            Container(
              // 0회인 날도 자리가 보이도록 얇은 선을 남긴다.
              height: _maxBarHeight * ratio + 2,
              decoration: BoxDecoration(
                color: isToday ? color : color.withValues(alpha: 0.5),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _fit(isToday ? '오늘' : weekday, labelStyle),
            _fit('${day.month}/${day.day}', labelStyle),
          ],
        ),
      ),
    );
  }

  /// 글씨가 커도 줄이 바뀌지 않게, 칸 너비에 맞춰 줄인다. 높이는 모든 날이 같다.
  Widget _fit(String text, TextStyle? style) => Builder(
    builder: (context) => SizedBox(
      height: MediaQuery.textScalerOf(context).scale(20),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: style),
      ),
    ),
  );
}
