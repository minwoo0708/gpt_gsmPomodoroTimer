import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_timer/controllers/pomodoro_controller.dart';
import 'package:pomodoro_timer/controllers/pomodoro_storage.dart';
import 'package:pomodoro_timer/models/pomodoro_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
  late PomodoroStorage storage;
  late PomodoroController controller;
  late List<PomodoroPhase> finished;

  PomodoroController create() => PomodoroController(
    storage: storage,
    now: () => now,
    onPhaseComplete: finished.add,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = PomodoroStorage(await SharedPreferences.getInstance());
    now = DateTime(2026, 1, 1, 9);
    finished = [];
    controller = create();
  });

  tearDown(() => controller.dispose());

  void finishPhase() {
    controller.start();
    now = now.add(controller.remaining);
    controller.sync();
  }

  test('일시정지한 동안에는 시간이 줄지 않는다', () {
    controller.start();
    now = now.add(const Duration(minutes: 10));
    controller.pause();
    now = now.add(const Duration(hours: 1));
    controller.sync();
    expect(controller.remaining, const Duration(minutes: 15));

    controller.start();
    now = now.add(const Duration(minutes: 5));
    controller.sync();
    expect(controller.remaining, const Duration(minutes: 10));
  });

  test('백그라운드에서 종료 시각이 지나면 한 단계만 완료한다', () {
    controller.start();
    now = now.add(const Duration(hours: 3));
    controller.sync();
    expect(finished, [PomodoroPhase.focus]);
    expect(controller.phase, PomodoroPhase.shortBreak);
    expect(controller.isRunning, isFalse);
    expect(controller.remaining, const Duration(minutes: 5));
  });

  test('집중을 네 번 마치면 긴 휴식 후 사이클이 초기화된다', () {
    for (var i = 0; i < 3; i++) {
      finishPhase();
      expect(controller.phase, PomodoroPhase.shortBreak);
      finishPhase();
      expect(controller.phase, PomodoroPhase.focus);
    }
    finishPhase();
    expect(controller.phase, PomodoroPhase.longBreak);
    expect(controller.sessionsInCycle, 4);

    finishPhase();
    expect(controller.phase, PomodoroPhase.focus);
    expect(controller.sessionsInCycle, 0);
    expect(controller.completedToday, 4);
  });

  test('건너뛰면 완료 횟수가 오르지 않는다', () {
    controller.skip();
    expect(controller.phase, PomodoroPhase.shortBreak);
    expect(controller.completedToday, 0);
    expect(finished, isEmpty);
  });

  test('날짜가 바뀌면 오늘 횟수가 0이 된다', () {
    finishPhase();
    expect(controller.completedToday, 1);
    now = now.add(const Duration(days: 1));
    expect(controller.completedToday, 0);
  });

  test('최근 7일의 횟수를 오래된 날짜부터 돌려준다', () {
    finishPhase(); // 1월 1일, 7일 범위 밖
    now = DateTime(2026, 1, 2, 9);
    controller.skip();
    finishPhase();
    now = DateTime(2026, 1, 8, 9);
    controller.skip();
    finishPhase();
    controller.skip();
    finishPhase();

    final days = controller.lastSevenDays;
    expect(days.first.day, DateTime(2026, 1, 2));
    expect(days.last.day, DateTime(2026, 1, 8));
    expect(days.map((d) => d.count), [1, 0, 0, 0, 0, 0, 2]);
  });

  test('자정 전에 끝난 집중은 다음 날 돌아와도 끝난 날짜에 기록된다', () {
    now = DateTime(2026, 1, 1, 23, 30);
    controller.start();
    now = DateTime(2026, 1, 2, 9);
    controller.sync();
    expect(controller.completedToday, 0);
    expect(controller.lastSevenDays[5].count, 1);
  });

  test('다른 단계의 길이를 바꿔도 진행 중인 타이머는 유지된다', () async {
    controller.start();
    now = now.add(const Duration(minutes: 5));
    controller.sync();
    await controller.updateSettings(
      controller.settings.copyWith(shortBreakMinutes: 10),
    );
    expect(controller.isRunning, isTrue);
    expect(controller.remaining, const Duration(minutes: 20));
  });

  test('자동 시작을 켜면 완료 후 다음 단계가 바로 시작된다', () async {
    await controller.updateSettings(
      controller.settings.copyWith(autoStart: true),
    );
    finishPhase();
    expect(controller.phase, PomodoroPhase.shortBreak);
    expect(controller.isRunning, isTrue);
    now = now.add(const Duration(minutes: 1));
    controller.sync();
    expect(controller.remaining, const Duration(minutes: 4));

    controller.skip();
    expect(controller.phase, PomodoroPhase.focus);
    expect(controller.isRunning, isFalse);
  });

  test('자동 시작은 이전 단계가 끝난 시각을 기준으로 이어진다', () async {
    await controller.updateSettings(
      controller.settings.copyWith(autoStart: true),
    );
    controller.start();
    now = now.add(const Duration(minutes: 27));
    controller.sync();
    expect(controller.phase, PomodoroPhase.shortBreak);
    expect(controller.isRunning, isTrue);
    expect(controller.remaining, const Duration(minutes: 3));
  });

  test('자동 시작으로 여러 단계가 넘어가도 알림은 한 번만 간다', () async {
    await controller.updateSettings(
      controller.settings.copyWith(autoStart: true),
    );
    controller.start();
    now = now.add(const Duration(hours: 1));
    controller.sync();
    // 9:00 시작 → 9:25 집중 완료 → 9:30 휴식 완료 → 9:55 집중 완료 → 10:00 휴식 완료 → 10:00 집중 진행 중
    expect(finished, [PomodoroPhase.shortBreak]);
    expect(controller.phase, PomodoroPhase.focus);
    expect(controller.isRunning, isTrue);
    expect(controller.remaining, const Duration(minutes: 25));
    expect(controller.completedToday, 2);
  });

  test('설정은 다시 실행해도 유지된다', () async {
    await controller.updateSettings(
      controller.settings.copyWith(focusMinutes: 50, autoStart: true),
    );
    final restarted = create();
    addTearDown(restarted.dispose);
    expect(restarted.remaining, const Duration(minutes: 50));
    expect(restarted.settings.autoStart, isTrue);
  });
}
