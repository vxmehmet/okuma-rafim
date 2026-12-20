import 'package:flutter/material.dart';

import '../models/raf_kitap.dart';

class IstatistikScreen extends StatelessWidget {
  final List<RafKitap> kitaplar;
  final int okumaHedefi;

  const IstatistikScreen({
    super.key,
    required this.kitaplar,
    required this.okumaHedefi,
  });

  static const List<String> _aylar = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  int _durumSayisi(OkumaDurumu durum) {
    return kitaplar.where((kitap) => kitap.durum == durum).length;
  }

  int _aylikOkunan(DateTime ay) {
    return kitaplar.where((kitap) {
      final tarih = kitap.bitirmeTarihi;

      return kitap.durum == OkumaDurumu.okundu &&
          tarih != null &&
          tarih.year == ay.year &&
          tarih.month == ay.month;
    }).length;
  }

  int get _toplamSayfa {
    return kitaplar.fold<int>(0, (toplam, kitap) => toplam + kitap.okunanSayfa);
  }

  Widget _istatistikKarti(
    BuildContext context,
    IconData ikon,
    String baslik,
    int deger,
  ) {
    final renkler = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: renkler.primary, size: 26),
            const SizedBox(height: 12),
            Text(
              '$deger',
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              baslik,
              style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aylikGrafik(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    final simdi = DateTime.now();

    final aylar = List.generate(
      6,
      (index) => DateTime(simdi.year, simdi.month - 5 + index),
    );

    final degerler = aylar.map((ay) => _aylikOkunan(ay)).toList();

    final maksimum = degerler.fold<int>(
      1,
      (enBuyuk, deger) => deger > enBuyuk ? deger : enBuyuk,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Son 6 aylık okuma geçmişi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Her ay tamamladığın kitap sayısı',
              style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 175,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(6, (index) {
                  final deger = degerler[index];
                  final buAy = index == 5;

                  final yukseklik = deger == 0 ? 4.0 : deger / maksimum * 110;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '$deger',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 25,
                          height: yukseklik,
                          decoration: BoxDecoration(
                            color: buAy
                                ? renkler.primary
                                : renkler.primary.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _aylar[aylar[index].month - 1],
                          style: TextStyle(
                            fontSize: 11,
                            color: buAy
                                ? renkler.primary
                                : renkler.onSurfaceVariant,
                            fontWeight: buAy
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _durumCubugu(String baslik, int sayi, Color renk) {
    final oran = kitaplar.isEmpty ? 0.0 : sayi / kitaplar.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(baslik)),
              Text(
                '$sayi kitap',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: oran,
              minHeight: 7,
              color: renk,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    final buAyOkunan = _aylikOkunan(DateTime.now());

    final hedef = okumaHedefi > 0 ? okumaHedefi : 1;

    final ilerleme = (buAyOkunan / hedef).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('Okuma istatistiklerim')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: renkler.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bu ayki okuma hedefin',
                        style: TextStyle(
                          color: renkler.onPrimary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '$buAyOkunan / $hedef kitap',
                        style: TextStyle(
                          color: renkler.onPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: ilerleme,
                          minHeight: 8,
                          color: renkler.onPrimary,
                          backgroundColor: renkler.onPrimary.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        buAyOkunan >= hedef
                            ? 'Tebrikler! Hedefini tamamladın.'
                            : 'Hedefinin '
                                  '%${(ilerleme * 100).round()}'
                                  '\'ini tamamladın.',
                        style: TextStyle(
                          color: renkler.onPrimary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _istatistikKarti(
                        context,
                        Icons.check_circle_outline,
                        'Bitirilen kitap',
                        _durumSayisi(OkumaDurumu.okundu),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _istatistikKarti(
                        context,
                        Icons.description_outlined,
                        'Okunan sayfa',
                        _toplamSayfa,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _istatistikKarti(
                        context,
                        Icons.auto_stories_outlined,
                        'Okunuyor',
                        _durumSayisi(OkumaDurumu.okunuyor),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _istatistikKarti(
                        context,
                        Icons.bookmark_outline,
                        'Okunacak',
                        _durumSayisi(OkumaDurumu.okunacak),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _aylikGrafik(context),
                const SizedBox(height: 24),
                const Text(
                  'Okuma durumları',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 2),
                    child: Column(
                      children: [
                        _durumCubugu(
                          'Okunacak',
                          _durumSayisi(OkumaDurumu.okunacak),
                          const Color(0xFF78909C),
                        ),
                        _durumCubugu(
                          'Okunuyor',
                          _durumSayisi(OkumaDurumu.okunuyor),
                          const Color(0xFFE6A23C),
                        ),
                        _durumCubugu(
                          'Okundu',
                          _durumSayisi(OkumaDurumu.okundu),
                          const Color(0xFF43A047),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'İstatistikler rafındaki mevcut kitapların '
                  'okuma bilgilerine göre hesaplanır.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: renkler.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
