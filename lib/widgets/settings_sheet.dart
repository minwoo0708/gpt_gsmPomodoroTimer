import 'package:material_ui/material_ui.dart';

import '../models/pomodoro_settings.dart';

class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key, required this.initial, required this.onSave});

  final PomodoroSettings initial;
  final ValueChanged<PomodoroSettings> onSave;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late PomodoroSettings _draft = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Stepper(
              label: '집중',
              unit: '분',
              value: _draft.focusMinutes,
              max: 90,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(focusMinutes: v)),
            ),
            _Stepper(
              label: '짧은 휴식',
              unit: '분',
              value: _draft.shortBreakMinutes,
              max: 30,
              onChanged: (v) => setState(
                () => _draft = _draft.copyWith(shortBreakMinutes: v),
              ),
            ),
            _Stepper(
              label: '긴 휴식',
              unit: '분',
              value: _draft.longBreakMinutes,
              max: 60,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(longBreakMinutes: v)),
            ),
            _Stepper(
              label: '긴 휴식까지 집중',
              unit: '회',
              value: _draft.sessionsPerCycle,
              max: 8,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(sessionsPerCycle: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('다음 단계 자동 시작'),
              value: _draft.autoStart,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(autoStart: v)),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                widget.onSave(_draft);
                Navigator.pop(context);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.unit,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String unit;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
          tooltip: '$label 줄이기',
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 56,
          child: Text('$value$unit', textAlign: TextAlign.center),
        ),
        IconButton(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          tooltip: '$label 늘리기',
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
