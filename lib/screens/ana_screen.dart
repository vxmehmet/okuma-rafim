import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../models/raf_kitap.dart';
import '../models/kullanici.dart';
import '../services/storage_service.dart';
import 'kesfet_screen.dart';
import 'rafim_screen.dart';

class AnaScreen extends StatefulWidget {
  final Kullanici kullanici;
  final bool isDarkMode;
  final ValueChanged<bool> onTemaDegistir;
  final VoidCallback onCikis;

  const AnaScreen({
    super.key,
    required this.kullanici,
    required this.isDarkMode,
    required this.onTemaDegistir,
    required this.onCikis,
  });

  @override
  State<AnaScreen> createState() => _AnaScreenState();
}

class _AnaScreenState extends State<AnaScreen> {
  final StorageService _storageService = StorageService();

  int _secilenIndex = 0;
  List<RafKitap> _rafKitaplari = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _rafiYukle();
  }

  Future<void> _rafiYukle() async {
    try {
      final kitaplar = await _storageService.rafGetir();

      if (!mounted) return;

      setState(() {
        _rafKitaplari = kitaplar;
        _yukleniyor = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _yukleniyor = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Raf bilgileri yüklenemedi.')),
      );
    }
  }

  Future<void> _rafiKaydet() async {
    try {
      await _storageService.rafKaydet(_rafKitaplari);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Raf bilgileri kaydedilemedi.')),
      );
    }
  }

  void _rafDegistir(Kitap kitap) {
    setState(() {
      final mevcut = _rafKitaplari.any(
        (rafKitap) => rafKitap.kitap.id == kitap.id,
      );

      if (mevcut) {
        _rafKitaplari.removeWhere((rafKitap) => rafKitap.kitap.id == kitap.id);
      } else {
        _rafKitaplari.add(
          RafKitap(kitap: kitap, eklenmeTarihi: DateTime.now()),
        );
      }
    });

    _rafiKaydet();
  }

  void _kitapGuncelle(RafKitap yeniKitap) {
    final index = _rafKitaplari.indexWhere(
      (rafKitap) => rafKitap.kitap.id == yeniKitap.kitap.id,
    );

    if (index == -1) return;

    setState(() {
      _rafKitaplari[index] = yeniKitap;
    });

    _rafiKaydet();
  }

  void _kitapSil(String kitapId) {
    setState(() {
      _rafKitaplari.removeWhere((rafKitap) => rafKitap.kitap.id == kitapId);
    });

    _rafiKaydet();
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    if (_yukleniyor) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final ekranlar = [
      KesfetScreen(
        kullaniciAdi: widget.kullanici.adSoyad,
        rafKitaplari: _rafKitaplari,
        onRafDegistir: _rafDegistir,
      ),
      RafimScreen(
        kitaplar: _rafKitaplari,
        onGuncelle: _kitapGuncelle,
        onSil: _kitapSil,
      ),
      Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: renkler.primaryContainer,
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 40,
                      color: renkler.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.kullanici.adSoyad,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.kullanici.email),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: const Text('Koyu tema'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    value: widget.isDarkMode,
                    onChanged: widget.onTemaDegistir,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: widget.onCikis,
                    icon: const Icon(Icons.logout),
                    label: const Text('Çıkış yap'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _secilenIndex, children: ekranlar),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _secilenIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: renkler.surface,
        selectedItemColor: renkler.primary,
        unselectedItemColor: renkler.onSurfaceVariant,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 0,
        onTap: (index) {
          setState(() {
            _secilenIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Keşfet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books_outlined),
            activeIcon: Icon(Icons.library_books_rounded),
            label: 'Rafım',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
