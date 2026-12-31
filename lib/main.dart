import 'package:flutter/material.dart';
import 'screens/editor_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ARStudioEditorApp());
}

class ARStudioEditorApp extends StatelessWidget {
  const ARStudioEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AR Khan Singer Studio Editor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1015),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF3B5C),
          secondary: Color(0xFF00D4FF),
        ),
      ),
      home: const EditorScreen(),
    );
  }
}
