import 'package:flutter/material.dart';
import 'package:voltcheck/screens/home_screen.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Wake up Flutter engine before doing anything else
  runApp(const VoltCheckApp());
}

class VoltCheckApp extends StatelessWidget {
  const VoltCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VoltCheck',
      

      theme: ThemeData(
        
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 119, 154, 110)
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
