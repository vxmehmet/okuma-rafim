import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'models/kullanici.dart';
import 'services/storage_service.dart';
import 'screens/giris_screen.dart';
import 'screens/ana_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const OkumaRafimApp());
}

class OkumaRafimApp extends StatefulWidget {
  const OkumaRafimApp({super.key});

  @override
  State<OkumaRafimApp> createState() => _OkumaRafimAppState();
}

class _OkumaRafimAppState extends State<OkumaRafimApp> {
  final StorageService _storageService = StorageService();

  bool isDarkMode = false;
  bool _yukleniyor = true;

  Kullanici? kullanici;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    try {
      final kayitliTema = await _storageService.temaGetir();

      final kayitliKullanici = await _storageService.kullaniciGetir();

      if (!mounted) return;

      setState(() {
        isDarkMode = kayitliTema;
        kullanici = kayitliKullanici;
        _yukleniyor = false;
      });
    } catch (error) {
      debugPrint('Yerel veri yükleme hatası: $error');

      if (!mounted) return;

      setState(() {
        _yukleniyor = false;
      });
    }
  }

  Future<void> _kayitOl(Kullanici yeniKullanici) async {
    try {
      await _storageService.kullaniciKaydet(yeniKullanici);

      if (!mounted) return;

      setState(() {
        kullanici = yeniKullanici;
      });
    } catch (error) {
      debugPrint('Kullanıcı kayıt hatası: $error');
    }
  }

  Future<void> _temaDegistir(bool deger) async {
    setState(() {
      isDarkMode = deger;
    });

    try {
      await _storageService.temaKaydet(deger);
    } catch (error) {
      debugPrint('Tema kayıt hatası: $error');
    }
  }

  Future<void> _cikisYap() async {
    try {
      await _storageService.oturumuKapat();

      if (!mounted) return;

      setState(() {
        kullanici = null;
      });
    } catch (error) {
      debugPrint('Çıkış hatası: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Okuma Rafım',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _yukleniyor
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : kullanici == null
          ? GirisScreen(onKayit: _kayitOl)
          : AnaScreen(
              kullanici: kullanici!,
              isDarkMode: isDarkMode,
              onTemaDegistir: _temaDegistir,
              onCikis: _cikisYap,
            ),
    );
  }
}
