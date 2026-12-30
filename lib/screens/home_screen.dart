import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../controllers/pomodoro_controller.dart';
import '../controllers/pomodoro_storage.dart';
import '../models/pomodoro_settings.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/timer_dial.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.storage});

  final PomodoroStorage storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PomodoroController _controller;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _controller = PomodoroController(
      storage: widget.storage,
      onPhaseComplete: _announce,
    );
    _lifecycle = AppLifecycleListener(onResume: _controller.sync);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _announce(PomodoroPhase finished) {
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            finished == PomodoroPhase.focus
                ? '집중 완료! 잠시 쉬어 가세요.'
                : '휴식 끝! 다시 집중할 시간이에요.',
          ),
        ),
      );
  }

  void _openStats() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => StatsScreen(controller: _controller),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        initial: _controller.settings,
        onSave: _controller.updateSettings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('뽀모도로'),
        actions: [
          IconButton(
            onPressed: _openStats,
            tooltip: '기록',
            icon: const Icon(Icons.bar_chart),
          ),
          IconButton(
            onPressed: _openSettings,
            tooltip: '설정',
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _buildTimer(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _controller.phase == PomodoroPhase.focus
        ? scheme.primary
        : Colors.teal;
    final total = _controller.settings.sessionsPerCycle;

    return Column(
      children: [
        TimerDial(
          label: _controller.phase.label,
          remaining: _controller.remaining,
          ratio: _controller.remainingRatio,
          color: color,
        ),
        const SizedBox(height: 32),
        Semantics(
          label: '긴 휴식까지 $total회 중 ${_controller.sessionsInCycle}회 완료',
          child: Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < total; i++)
                Icon(
                  i < _controller.sessionsInCycle
                      ? Icons.circle
                      : Icons.circle_outlined,
                  size: 14,
                  color: scheme.primary,
                ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _controller.reset,
              tooltip: '초기화',
              icon: const Icon(Icons.replay),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FilledButton.icon(
                onPressed: _controller.toggle,
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor:
                      ThemeData.estimateBrightnessForColor(color) ==
                          Brightness.dark
                      ? Colors.white
                      : Colors.black,
                  minimumSize: const Size(152, 56),
                ),
                icon: Icon(
                  _controller.isRunning ? Icons.pause : Icons.play_arrow,
                ),
                label: Text(_controller.isRunning ? '일시정지' : '시작'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _controller.skip,
              tooltip: '건너뛰기',
              icon: const Icon(Icons.skip_next),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          '오늘 집중 ${_controller.completedToday}회',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
