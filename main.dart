import 'package:flutter/material.dart';
import 'progress.dart';
import 'screens/home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Progress.i.load();
  runApp(const SpinApp());
}

class SpinApp extends StatelessWidget {
  const SpinApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SPIN Deal',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeScreen(),
      );
}
