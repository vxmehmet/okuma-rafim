
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const OkumaRafimApp());
}

class OkumaRafimApp extends StatefulWidget {
  const OkumaRafimApp({super.key});

  @override
  State<OkumaRafimApp> createState() => _OkumaRafimAppState();
}

class _OkumaRafimAppState extends State<OkumaRafimApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Okuma Rafım',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Okuma Rafım'),
          actions: [
            Switch(
              value: isDarkMode,
              onChanged: (value) {
                setState(() {
                  isDarkMode = value;
                });
              },
            ),
          ],
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_stories_rounded, size: 80),
              SizedBox(height: 20),
              Text(
                'Okuma Rafım',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text('Her kitap yeni bir başlangıç.'),
            ],
          ),
        ),
      ),
    );
  }
}
