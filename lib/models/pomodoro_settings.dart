enum PomodoroPhase {
  focus('집중'),
  shortBreak('짧은 휴식'),
  longBreak('긴 휴식');

  const PomodoroPhase(this.label);
  final String label;
}

/// 각 단계의 길이(분)와 긴 휴식까지 필요한 집중 횟수.
class PomodoroSettings {
  const PomodoroSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.sessionsPerCycle = 4,
  });

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsPerCycle;

  Duration durationOf(PomodoroPhase phase) => Duration(
    minutes: switch (phase) {
      PomodoroPhase.focus => focusMinutes,
      PomodoroPhase.shortBreak => shortBreakMinutes,
      PomodoroPhase.longBreak => longBreakMinutes,
    },
  );

  PomodoroSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsPerCycle,
  }) => PomodoroSettings(
    focusMinutes: focusMinutes ?? this.focusMinutes,
    shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
    longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
    sessionsPerCycle: sessionsPerCycle ?? this.sessionsPerCycle,
  );
}
