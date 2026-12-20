
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'models/kullanici.dart';
import 'screens/giris_screen.dart';
import 'screens/kesfet_screen.dart';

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
  Kullanici? kullanici;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Okuma Rafım',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: kullanici == null
          ? GirisScreen(
              onKayit: (yeniKullanici) {
                setState(() {
                  kullanici = yeniKullanici;
                });
              },
            )
          : KesfetScreen(
              kullaniciAdi: kullanici!.adSoyad,
            ),
    );
  }
}
