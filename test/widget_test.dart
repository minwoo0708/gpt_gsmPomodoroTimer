import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_timer/controllers/pomodoro_storage.dart';
import 'package:pomodoro_timer/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PomodoroApp(storage: PomodoroStorage(prefs)));
  }

  testWidgets('시작과 일시정지 버튼이 전환된다', (tester) async {
    await pumpApp(tester);
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.text('시작'));
    await tester.pump();
    expect(find.text('일시정지'), findsOneWidget);

    await tester.tap(find.text('일시정지'));
    await tester.pump();
    expect(find.text('시작'), findsOneWidget);
  });

  testWidgets('설정에서 집중 시간을 바꾸면 화면에 반영된다', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('집중 늘리기'));
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.text('26:00'), findsOneWidget);
  });

  testWidgets('설정에서 자동 시작을 켜면 저장된다', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('autoStart'), isTrue);
  });

  testWidgets('작은 화면에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    expect(tester.takeException(), isNull);
  });
}
