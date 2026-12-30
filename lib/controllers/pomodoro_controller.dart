import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/pomodoro_settings.dart';
import 'pomodoro_storage.dart';

/// 타이머 상태를 관리한다.
///
/// 틱을 세지 않고 종료 시각과 현재 시각의 차이로 남은 시간을 구하므로,
/// 앱이 백그라운드에 있어 틱이 멈췄더라도 돌아오면 시간이 맞는다.
class PomodoroController extends ChangeNotifier {
  PomodoroController({
    required this._storage,
    this._now = DateTime.now,
    this.onPhaseComplete,
  }) : _settings = _storage.loadSettings() {
    _remaining = _settings.durationOf(_phase);
  }

  final PomodoroStorage _storage;
  final DateTime Function() _now;

  /// 단계가 시간을 다 채우고 끝났을 때 호출된다. 건너뛰기에는 호출되지 않는다.
  final void Function(PomodoroPhase finished)? onPhaseComplete;

  PomodoroSettings _settings;
  PomodoroPhase _phase = PomodoroPhase.focus;
  late Duration _remaining;
  DateTime? _endsAt;
  Timer? _ticker;
  int _sessionsInCycle = 0;

  PomodoroSettings get settings => _settings;
  PomodoroPhase get phase => _phase;
  Duration get remaining => _remaining;
  bool get isRunning => _endsAt != null;
  int get sessionsInCycle => _sessionsInCycle;
  int get completedToday => _storage.loadCompletedCount(_now());

  /// 오늘까지 최근 7일의 완료 횟수. 오래된 날짜부터 담는다.
  List<({DateTime day, int count})> get lastSevenDays {
    final today = _now();
    return [
      for (var ago = 6; ago >= 0; ago--)
        _countOf(DateTime(today.year, today.month, today.day - ago)),
    ];
  }

  ({DateTime day, int count}) _countOf(DateTime day) =>
      (day: day, count: _storage.loadCompletedCount(day));

  /// 현재 단계의 남은 비율(1.0 → 0.0).
  double get remainingRatio =>
      _remaining.inMilliseconds / _settings.durationOf(_phase).inMilliseconds;

  void toggle() => isRunning ? pause() : start();

  void start() {
    if (isRunning) return;
    _endsAt = _now().add(_remaining);
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) => sync());
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    sync();
    _stopTicker();
    notifyListeners();
  }

  /// 현재 단계를 처음부터 다시 준비한다.
  void reset() {
    _stopTicker();
    _remaining = _settings.durationOf(_phase);
    notifyListeners();
  }

  /// 완료 횟수를 올리지 않고 다음 단계로 넘어간다.
  void skip() => _enter(
    _phase == PomodoroPhase.focus
        ? PomodoroPhase.shortBreak
        : PomodoroPhase.focus,
  );

  /// 남은 시간을 현재 시각에 맞춘다. 앱이 다시 활성화될 때도 호출한다.
  void sync() {
    final endsAt = _endsAt;
    if (endsAt == null) return;
    final left = endsAt.difference(_now());
    if (left > Duration.zero) {
      _remaining = left;
      notifyListeners();
    } else {
      _complete();
    }
  }

  /// 새 설정을 저장한다. 현재 단계의 길이가 바뀌었으면 그 단계를 초기화한다.
  Future<void> updateSettings(PomodoroSettings settings) {
    final lengthChanged =
        settings.durationOf(_phase) != _settings.durationOf(_phase);
    _settings = settings;
    if (lengthChanged) {
      reset();
    } else {
      notifyListeners();
    }
    return _storage.saveSettings(settings);
  }

  /// 단계가 끝났을 때 호출된다.
  /// 자동 시작이 켜져 있으면 이전 단계의 종료 시각을 기준으로 다음 단계를 시작하고,
  /// 이미 지난 단계는 연달아 넘어간다. 알림은 이때 마지막으로 끝난 단계에 대해 한 번만 보낸다.
  void _complete() {
    var endedAt = _endsAt!;
    var finished = _phase;
    while (true) {
      finished = _phase;
      // _enter가 종료 시각을 지우므로 기준 시각은 미리 보관해 둔다.
      if (finished == PomodoroPhase.focus) {
        // 자정이 지난 뒤 돌아와도 실제로 끝난 날짜에 기록한다.
        final count = _storage.loadCompletedCount(endedAt) + 1;
        unawaited(_storage.saveCompletedCount(endedAt, count));
        _sessionsInCycle++;
        _enter(
          _sessionsInCycle >= _settings.sessionsPerCycle
              ? PomodoroPhase.longBreak
              : PomodoroPhase.shortBreak,
        );
      } else {
        _enter(PomodoroPhase.focus);
      }
      if (!_settings.autoStart) break;

      final next = endedAt.add(_remaining);
      if (next.isAfter(_now())) {
        _endsAt = next;
        _remaining = next.difference(_now());
        _ticker = Timer.periodic(
          const Duration(milliseconds: 200),
          (_) => sync(),
        );
        break;
      }
      endedAt = next;
    }
    notifyListeners();
    onPhaseComplete?.call(finished);
  }

  void _enter(PomodoroPhase next) {
    if (_phase == PomodoroPhase.longBreak) _sessionsInCycle = 0;
    _phase = next;
    reset();
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}
