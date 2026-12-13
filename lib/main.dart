import 'package:flutter/material.dart';

import 'src/config.dart';
import 'src/home_page.dart';
import 'src/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AuraCrystalApp());
}

class AuraCrystalApp extends StatelessWidget {
  const AuraCrystalApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AC.theme(),
        home: const HomePage(),
      );
}
