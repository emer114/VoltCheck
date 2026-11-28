import 'package:flutter/material.dart';
import 'package:voltcheck/screens/home_screen.dart';



void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 83, 91, 211)
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
