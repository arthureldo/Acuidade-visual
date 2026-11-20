import 'package:flutter/material.dart';

import 'src/screens/home_screen.dart';
import 'src/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  runApp(AcuidadeApp(settings: settings));
}

class AcuidadeApp extends StatelessWidget {
  const AcuidadeApp({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Acuidade Visual',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: HomeScreen(settings: settings),
      );
}
