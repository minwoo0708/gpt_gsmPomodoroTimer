import 'package:shared_preferences/shared_preferences.dart';

import '../models/pomodoro_settings.dart';

/// 설정과 오늘 완료한 집중 횟수를 기기에 저장한다.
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

  /// 날짜가 바뀌었으면 0을 돌려준다.
  int loadCompletedCount(DateTime day) =>
      _prefs.getString('completedDate') == _dateKey(day)
      ? _prefs.getInt('completedCount') ?? 0
      : 0;

  /// 두 값을 함께 써서, 기다리지 않고 바로 읽어도 새 횟수가 보이게 한다.
  Future<void> saveCompletedCount(DateTime day, int count) => Future.wait([
    _prefs.setString('completedDate', _dateKey(day)),
    _prefs.setInt('completedCount', count),
  ]);

  static String _dateKey(DateTime day) => '${day.year}-${day.month}-${day.day}';
}
