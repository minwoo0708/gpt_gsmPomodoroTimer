import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pomodoro_timer/controllers/pomodoro_controller.dart';
import 'package:pomodoro_timer/controllers/pomodoro_storage.dart';
import 'package:pomodoro_timer/main.dart';
import 'package:pomodoro_timer/screens/stats_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpStats(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = PomodoroStorage(await SharedPreferences.getInstance());
    await storage.saveCompletedCount(DateTime(2025, 12, 30), 4);
    await storage.saveCompletedCount(DateTime(2026, 1, 1), 2);
    final controller = PomodoroController(
      storage: storage,
      now: () => DateTime(2026, 1, 1, 9),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(home: StatsScreen(controller: controller)),
    );
  }

  testWidgets('메인 화면에서 기록 화면을 연다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PomodoroApp(storage: PomodoroStorage(prefs)));
    await tester.tap(find.byTooltip('기록'));
    await tester.pumpAndSettle();
    expect(find.text('최근 7일 총 0회'), findsOneWidget);
  });

  testWidgets('합계와 날짜별 횟수를 오늘이 오른쪽 끝에 오게 보여 준다', (tester) async {
    await pumpStats(tester);
    expect(find.text('최근 7일 총 6회'), findsOneWidget);
    expect(find.bySemanticsLabel('12월 30일 화요일 4회'), findsOneWidget);
    expect(find.bySemanticsLabel('12월 31일 수요일 0회'), findsOneWidget);
    expect(find.bySemanticsLabel('1월 1일 목요일 2회'), findsOneWidget);
    expect(
      tester.getCenter(find.text('오늘')).dx,
      greaterThan(tester.getCenter(find.text('12/31')).dx),
    );
  });

  testWidgets('작은 화면과 큰 글씨에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpStats(tester);
    expect(tester.takeException(), isNull);
  });
}
