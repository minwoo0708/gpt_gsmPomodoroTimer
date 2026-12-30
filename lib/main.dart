import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/pomodoro_storage.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(PomodoroApp(storage: PomodoroStorage(prefs)));
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key, required this.storage});

  final PomodoroStorage storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '뽀모도로 타이머',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: HomeScreen(storage: storage),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFD94F3D),
      brightness: brightness,
    ),
  );
}
