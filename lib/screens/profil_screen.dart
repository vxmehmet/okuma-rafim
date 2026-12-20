import 'package:flutter/material.dart';

import 'istatistik_screen.dart';
import '../models/kullanici.dart';
import '../models/raf_kitap.dart';

class ProfilScreen extends StatelessWidget {
  final Kullanici kullanici;
  final List<RafKitap> kitaplar;
  final bool isDarkMode;
  final ValueChanged<bool> onTemaDegistir;
  final VoidCallback onCikis;

  const ProfilScreen({
    super.key,
    required this.kullanici,
    required this.kitaplar,
    required this.isDarkMode,
    required this.onTemaDegistir,
    required this.onCikis,
  });

  int get _okunanKitapSayisi {
    return kitaplar.where((k) => k.durum == OkumaDurumu.okundu).length;
  }

  int get _buAyOkunan {
    final simdi = DateTime.now();

    return kitaplar.where((k) {
      final tarih = k.bitirmeTarihi;

      return k.durum == OkumaDurumu.okundu &&
          tarih != null &&
          tarih.year == simdi.year &&
          tarih.month == simdi.month;
    }).length;
  }

  String get _basHarfler {
    final kelimeler = kullanici.adSoyad
        .trim()
        .split(RegExp(r'\s+'))
        .where((kelime) => kelime.isNotEmpty);

    return kelimeler.take(2).map((kelime) => kelime[0].toUpperCase()).join();
  }

  Widget _istatistikKarti(
    BuildContext context,
    IconData ikon,
    String baslik,
    int sayi,
  ) {
    final renkler = Theme.of(context).colorScheme;

    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Icon(ikon, color: renkler.primary, size: 28),
              const SizedBox(height: 10),
              Text(
                '$sayi',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                baslik,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cikisiOnayla(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Çıkış yap'),
          content: const Text(
            'Çıkış yapmak istediğine emin misin? '
            'Kitapların cihazında saklanmaya devam edecek.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Çıkış yap'),
            ),
          ],
        );
      },
    );

    if (onay == true && context.mounted) {
      onCikis();
    }
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    final hedef = kullanici.okumaHedefi > 0 ? kullanici.okumaHedefi : 1;

    final ilerleme = (_buAyOkunan / hedef).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 10),
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: renkler.primaryContainer,
                    child: Text(
                      _basHarfler,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: renkler.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  kullanici.adSoyad,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  kullanici.email,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: renkler.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    _istatistikKarti(
                      context,
                      Icons.library_books_outlined,
                      'Rafımdaki kitaplar',
                      kitaplar.length,
                    ),
                    const SizedBox(width: 12),
                    _istatistikKarti(
                      context,
                      Icons.check_circle_outline,
                      'Okunan kitaplar',
                      _okunanKitapSayisi,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aylık okuma hedefim',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '$_buAyOkunan / $hedef kitap',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: renkler.primary,
                                ),
                              ),
                            ),
                            Text(
                              '%${(ilerleme * 100).round()}',
                              style: TextStyle(
                                color: renkler.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: ilerleme,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _buAyOkunan >= hedef
                              ? 'Tebrikler! Aylık hedefini tamamladın.'
                              : 'Hedefine ulaşmak için '
                                    '${hedef - _buAyOkunan} kitap kaldı.',
                          style: TextStyle(
                            fontSize: 12,
                            color: renkler.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: Icon(
                      Icons.bar_chart_rounded,
                      color: renkler.primary,
                    ),
                    title: const Text('Okuma istatistiklerim'),
                    subtitle: const Text(
                      'Okuma geçmişini ve hedeflerini incele',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => IstatistikScreen(
                            kitaplar: kitaplar,
                            okumaHedefi: kullanici.okumaHedefi,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),

                const Text(
                  'Ayarlar',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: SwitchListTile(
                    secondary: Icon(
                      Icons.dark_mode_outlined,
                      color: renkler.primary,
                    ),
                    title: const Text('Koyu tema'),
                    subtitle: const Text('Uygulamanın görünümünü değiştir'),
                    value: isDarkMode,
                    onChanged: onTemaDegistir,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Geliştirici bilgileri',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.code_rounded, color: renkler.primary),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Mehmet Kulaksız',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text('Öğrenci No: 25370601030'),
                        const SizedBox(height: 6),
                        const Text('Sakarya Uygulamalı Bilimler Üniversitesi'),
                        const SizedBox(height: 6),
                        const Text('Ön Yüz Yazılım Geliştirme'),
                        const Divider(height: 26),
                        Text(
                          'Okuma Rafım • v1.0.0',
                          style: TextStyle(
                            fontSize: 12,
                            color: renkler.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => _cikisiOnayla(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Çıkış yap'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: renkler.error,
                    side: BorderSide(
                      color: renkler.error.withValues(alpha: 0.5),
                    ),
                    padding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
