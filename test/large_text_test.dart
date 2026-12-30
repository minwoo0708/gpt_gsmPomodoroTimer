import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pomodoro_timer/controllers/pomodoro_storage.dart';
import 'package:pomodoro_timer/main.dart';
import 'package:pomodoro_timer/widgets/timer_dial.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('글씨 크기 $scale배에서도 시간이 원 안에 표시된다', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(PomodoroApp(storage: PomodoroStorage(prefs)));
      expect(tester.takeException(), isNull);

      final dial = tester.getRect(find.byType(TimerDial));
      final time = tester.getRect(find.text('25:00'));
      expect(dial.contains(time.topLeft), isTrue);
      expect(dial.contains(time.bottomRight), isTrue);
      expect(time.width, greaterThan(time.height));

      await tester.ensureVisible(find.text('시작'));
      await tester.tap(find.text('시작'));
      await tester.pump();
      expect(find.text('일시정지'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
