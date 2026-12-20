import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../services/api_service.dart';
import '../widgets/kitap_card.dart';
import '../widgets/bos_durum.dart';
import 'kitap_detay_screen.dart';

class KesfetScreen extends StatefulWidget {
  final String kullaniciAdi;

  const KesfetScreen({super.key, required this.kullaniciAdi});

  @override
  State<KesfetScreen> createState() => _KesfetScreenState();
}

class _KesfetScreenState extends State<KesfetScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _aramaController = TextEditingController();

  List<Kitap> _kitaplar = [];
  final List<Kitap> _rafKitaplari = [];

  bool _yukleniyor = true;
  bool _hataVar = false;

  String _arama = '';
  String _secilenTur = 'Tümü';

  @override
  void initState() {
    super.initState();
    _kitaplariYukle();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  Future<void> _kitaplariYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataVar = false;
    });

    try {
      final kitaplar = await _apiService.kitaplariGetir();

      if (!mounted) return;

      setState(() {
        _kitaplar = kitaplar;
        _secilenTur = 'Tümü';
        _yukleniyor = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _hataVar = true;
        _yukleniyor = false;
      });
    }
  }

  List<String> get _turler {
    final turler = _kitaplar.map((kitap) => kitap.tur).toSet().toList()..sort();

    return ['Tümü', ...turler];
  }

  List<Kitap> get _filtrelenenKitaplar {
    final arama = _arama.trim().toLowerCase();

    return _kitaplar.where((kitap) {
      final aramaUyumlu =
          kitap.baslik.toLowerCase().contains(arama) ||
          kitap.yazar.toLowerCase().contains(arama);

      final turUyumlu = _secilenTur == 'Tümü' || kitap.tur == _secilenTur;

      return aramaUyumlu && turUyumlu;
    }).toList();
  }

  Widget _kitapListesi() {
    if (_yukleniyor) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hataVar) {
      return BosDurum(
        ikon: Icons.wifi_off_rounded,
        baslik: 'Bağlantı kurulamadı',
        aciklama: 'Kitaplar yüklenemedi. İnternet bağlantını kontrol et.',
        onTekrarDene: _kitaplariYukle,
      );
    }

    final kitaplar = _filtrelenenKitaplar;

    if (kitaplar.isEmpty) {
      return const BosDurum(
        ikon: Icons.search_off_rounded,
        baslik: 'Kitap bulunamadı',
        aciklama: 'Farklı bir kitap adı, yazar veya tür ile tekrar dene.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final genislik = constraints.maxWidth;

        final sutunSayisi = genislik < 340
            ? 1
            : genislik < 600
            ? 2
            : genislik < 900
            ? 3
            : genislik < 1200
            ? 4
            : 5;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: kitaplar.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: sutunSayisi,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 290,
          ),
          itemBuilder: (context, index) {
            final kitap = kitaplar[index];

            return KitapCard(
              kitap: kitap,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KitapDetayScreen(
                      kitap: kitap,
                      raftaMi: _rafKitaplari.any((k) => k.id == kitap.id),
                      onRafDegistir: (secilenKitap) {
                        setState(() {
                          final mevcut = _rafKitaplari.any(
                            (k) => k.id == secilenKitap.id,
                          );

                          if (mevcut) {
                            _rafKitaplari.removeWhere(
                              (k) => k.id == secilenKitap.id,
                            );
                          } else {
                            _rafKitaplari.add(secilenKitap);
                          }
                        });
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Okuma Rafım',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _yukleniyor ? null : _kitaplariYukle,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Kitapları yenile',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Merhaba, ${widget.kullaniciAdi.split(' ').first}',
                    style: TextStyle(
                      color: renkler.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Yeni hikâyeler keşfet.',
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _aramaController,
                    onChanged: (value) {
                      setState(() {
                        _arama = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Kitap veya yazar ara...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _arama.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _aramaController.clear();

                                setState(() {
                                  _arama = '';
                                });
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _turler.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tur = _turler[index];

                  return FilterChip(
                    label: Text(tur),
                    selected: _secilenTur == tur,
                    onSelected: (value) {
                      setState(() {
                        _secilenTur = value ? tur : 'Tümü';
                      });
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Kitap koleksiyonu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (!_yukleniyor && !_hataVar)
                    Text(
                      '${_filtrelenenKitaplar.length} kitap',
                      style: TextStyle(
                        color: renkler.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _kitapListesi()),
          ],
        ),
      ),
    );
  }
}
