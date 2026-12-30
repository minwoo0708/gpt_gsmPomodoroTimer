import 'package:shared_preferences/shared_preferences.dart';

import '../models/pomodoro_settings.dart';

/// 설정과 날짜별로 완료한 집중 횟수를 기기에 저장한다.
class PomodoroStorage {
  PomodoroStorage(this._prefs);

  final SharedPreferences _prefs;

  PomodoroSettings loadSettings() {
    const defaults = PomodoroSettings();
    return PomodoroSettings(
      focusMinutes: _prefs.getInt('focusMinutes') ?? defaults.focusMinutes,
      shortBreakMinutes:
          _prefs.getInt('shortBreakMinutes') ?? defaults.shortBreakMinutes,
      longBreakMinutes:
          _prefs.getInt('longBreakMinutes') ?? defaults.longBreakMinutes,
      sessionsPerCycle:
          _prefs.getInt('sessionsPerCycle') ?? defaults.sessionsPerCycle,
      autoStart: _prefs.getBool('autoStart') ?? defaults.autoStart,
    );
  }

  Future<void> saveSettings(PomodoroSettings settings) => Future.wait([
    _prefs.setInt('focusMinutes', settings.focusMinutes),
    _prefs.setInt('shortBreakMinutes', settings.shortBreakMinutes),
    _prefs.setInt('longBreakMinutes', settings.longBreakMinutes),
    _prefs.setInt('sessionsPerCycle', settings.sessionsPerCycle),
    _prefs.setBool('autoStart', settings.autoStart),
  ]);

  /// 그날의 기록이 없으면 0을 돌려준다.
  ///
  /// 날짜별 기록이 생기기 전 버전은 마지막 하루만 completedDate와
  /// completedCount에 저장했으므로, 날짜별 값이 없으면 그 값을 읽는다.
  int loadCompletedCount(DateTime day) {
    final key = _dateKey(day);
    return _prefs.getInt('completed:$key') ??
        (_prefs.getString('completedDate') == key
            ? _prefs.getInt('completedCount') ?? 0
            : 0);
  }

  /// 값을 한꺼번에 써서, 기다리지 않고 바로 읽어도 새 횟수가 보이게 한다.
  Future<void> saveCompletedCount(DateTime day, int count) {
    final key = _dateKey(day);
    final lastKey = _prefs.getString('completedDate');
    final lastCount = _prefs.getInt('completedCount');
    return Future.wait([
      // 이전 버전이 남긴 하루치 기록을 덮어쓰기 전에 날짜별 기록으로 옮긴다.
      if (lastKey != null &&
          lastCount != null &&
          !_prefs.containsKey('completed:$lastKey'))
        _prefs.setInt('completed:$lastKey', lastCount),
      _prefs.setInt('completed:$key', count),
      _prefs.setString('completedDate', key),
      _prefs.setInt('completedCount', count),
    ]);
  }

  static String _dateKey(DateTime day) => '${day.year}-${day.month}-${day.day}';
}
