import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_timer/controllers/pomodoro_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final yesterday = DateTime(2025, 12, 31);
  final today = DateTime(2026, 1, 1);

  Future<PomodoroStorage> createWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return PomodoroStorage(await SharedPreferences.getInstance());
  }

  test('이전 버전이 저장한 오늘 횟수에 이어서 센다', () async {
    final storage = await createWith({
      'completedDate': '2026-1-1',
      'completedCount': 3,
    });
    expect(storage.loadCompletedCount(today), 3);
    await storage.saveCompletedCount(today, 4);
    expect(storage.loadCompletedCount(today), 4);
  });

  test('이전 버전이 저장한 지난 기록은 새로 저장해도 남는다', () async {
    final storage = await createWith({
      'completedDate': '2025-12-31',
      'completedCount': 5,
    });
    await storage.saveCompletedCount(today, 1);
    expect(storage.loadCompletedCount(yesterday), 5);
    expect(storage.loadCompletedCount(today), 1);
  });

  test('이전 버전이 읽는 값도 계속 저장한다', () async {
    final storage = await createWith({});
    await storage.saveCompletedCount(today, 2);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('completedDate'), '2026-1-1');
    expect(prefs.getInt('completedCount'), 2);
  });
}
