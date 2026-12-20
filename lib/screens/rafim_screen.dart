import 'package:flutter/material.dart';

import '../models/raf_kitap.dart';
import '../widgets/bos_durum.dart';

class RafimScreen extends StatefulWidget {
  final List<RafKitap> kitaplar;
  final ValueChanged<RafKitap> onGuncelle;
  final ValueChanged<String> onSil;

  const RafimScreen({
    super.key,
    required this.kitaplar,
    required this.onGuncelle,
    required this.onSil,
  });

  @override
  State<RafimScreen> createState() => _RafimScreenState();
}

class _RafimScreenState extends State<RafimScreen> {
  OkumaDurumu? _filtre;

  List<RafKitap> get _filtrelenenKitaplar {
    if (_filtre == null) {
      return widget.kitaplar;
    }

    return widget.kitaplar.where((kitap) => kitap.durum == _filtre).toList();
  }

  int _durumSayisi(OkumaDurumu durum) {
    return widget.kitaplar.where((kitap) => kitap.durum == durum).length;
  }

  Color _durumRengi(OkumaDurumu durum) {
    switch (durum) {
      case OkumaDurumu.okunacak:
        return const Color(0xFF78909C);
      case OkumaDurumu.okunuyor:
        return const Color(0xFFE6A23C);
      case OkumaDurumu.okundu:
        return const Color(0xFF43A047);
    }
  }

  Widget _istatistikKarti(String baslik, int sayi, IconData ikon, Color renk) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          child: Column(
            children: [
              Icon(ikon, color: renk, size: 23),
              const SizedBox(height: 8),
              Text(
                '$sayi',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: renk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                baslik,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _durumDegistir(RafKitap rafKitap, OkumaDurumu durum) {
    int sayfa = rafKitap.okunanSayfa;

    if (durum == OkumaDurumu.okundu && rafKitap.kitap.sayfaSayisi > 0) {
      sayfa = rafKitap.kitap.sayfaSayisi;
    }

    if (durum == OkumaDurumu.okunacak) {
      sayfa = 0;
    }

    if (durum == OkumaDurumu.okunuyor && rafKitap.durum == OkumaDurumu.okundu) {
      sayfa = 0;
    }

    widget.onGuncelle(rafKitap.copyWith(durum: durum, okunanSayfa: sayfa));
  }

  Future<void> _sayfaGuncelle(RafKitap rafKitap) async {
    final formKey = GlobalKey<FormState>();
    final toplamSayfa = rafKitap.kitap.sayfaSayisi;

    int girilenSayfa = rafKitap.okunanSayfa;

    final yeniSayfa = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Okuma ilerlemesi'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rafKitap.kitap.baslik),
                const SizedBox(height: 8),
                Text(
                  toplamSayfa > 0
                      ? 'Toplam $toplamSayfa sayfa'
                      : 'Toplam sayfa sayısı bilinmiyor.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: '${rafKitap.okunanSayfa}',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Kaldığın sayfa',
                    prefixIcon: Icon(Icons.menu_book),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final sayfa = int.tryParse(value?.trim() ?? '');

                    if (sayfa == null || sayfa < 0) {
                      return 'Geçerli bir sayı gir.';
                    }

                    if (toplamSayfa > 0 && sayfa > toplamSayfa) {
                      return 'En fazla $toplamSayfa olabilir.';
                    }

                    return null;
                  },
                  onSaved: (value) {
                    girilenSayfa = int.parse(value!.trim());
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () {
                final form = formKey.currentState;

                if (form != null && form.validate()) {
                  form.save();

                  Navigator.pop(dialogContext, girilenSayfa);
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );

    if (!mounted || yeniSayfa == null) return;

    OkumaDurumu yeniDurum;

    if (toplamSayfa > 0 && yeniSayfa == toplamSayfa) {
      yeniDurum = OkumaDurumu.okundu;
    } else if (yeniSayfa == 0) {
      yeniDurum = OkumaDurumu.okunacak;
    } else {
      yeniDurum = OkumaDurumu.okunuyor;
    }

    widget.onGuncelle(
      rafKitap.copyWith(okunanSayfa: yeniSayfa, durum: yeniDurum),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Okuma ilerlemen güncellendi.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _kitapSil(RafKitap rafKitap) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Kitabı kaldır'),
          content: Text('${rafKitap.kitap.baslik} rafından kaldırılsın mı?'),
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
              child: const Text('Kaldır'),
            ),
          ],
        );
      },
    );

    if (!mounted || onay != true) return;

    widget.onSil(rafKitap.kitap.id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kitap rafından kaldırıldı.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _kitapKarti(RafKitap rafKitap) {
    final kitap = rafKitap.kitap;
    final renkler = Theme.of(context).colorScheme;
    final durumRengi = _durumRengi(rafKitap.durum);

    final Widget varsayilanKapak = Container(
      color: renkler.primaryContainer,
      child: Center(
        child: Icon(
          Icons.auto_stories_rounded,
          color: renkler.primary,
          size: 32,
        ),
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 72,
                    height: 105,
                    child: kitap.kapakUrl.isEmpty
                        ? varsayilanKapak
                        : Image.network(
                            kitap.kapakUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return varsayilanKapak;
                            },
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kitap.baslik,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        kitap.yazar,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: renkler.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: durumRengi.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          rafKitap.durumMetni,
                          style: TextStyle(
                            color: durumRengi,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Kitap seçenekleri',
                  onSelected: (value) {
                    switch (value) {
                      case 'okunacak':
                        _durumDegistir(rafKitap, OkumaDurumu.okunacak);
                        break;
                      case 'okunuyor':
                        _durumDegistir(rafKitap, OkumaDurumu.okunuyor);
                        break;
                      case 'okundu':
                        _durumDegistir(rafKitap, OkumaDurumu.okundu);
                        break;
                      case 'sil':
                        _kitapSil(rafKitap);
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'okunacak', child: Text('Okunacak')),
                    PopupMenuItem(value: 'okunuyor', child: Text('Okunuyor')),
                    PopupMenuItem(value: 'okundu', child: Text('Okundu')),
                    PopupMenuDivider(),
                    PopupMenuItem(value: 'sil', child: Text('Raftan kaldır')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: rafKitap.ilerleme,
                minHeight: 7,
                color: durumRengi,
                backgroundColor: renkler.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    kitap.sayfaSayisi > 0
                        ? '${rafKitap.okunanSayfa} / '
                              '${kitap.sayfaSayisi} sayfa'
                        : '${rafKitap.okunanSayfa} sayfa okundu',
                    style: TextStyle(
                      fontSize: 12,
                      color: renkler.onSurfaceVariant,
                    ),
                  ),
                ),
                if (kitap.sayfaSayisi > 0 ||
                    rafKitap.durum == OkumaDurumu.okundu)
                  Text(
                    '%${(rafKitap.ilerleme * 100).round()}',
                    style: TextStyle(
                      color: durumRengi,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _sayfaGuncelle(rafKitap),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('İlerlemeyi güncelle'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filtreButonu(String baslik, OkumaDurumu? durum) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(baslik),
        selected: _filtre == durum,
        onSelected: (value) {
          setState(() {
            _filtre = value ? durum : null;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    final kitaplar = _filtrelenenKitaplar;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rafım',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kendi okuma dünyan.',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rafında ${widget.kitaplar.length} kitap var.',
                        style: TextStyle(color: renkler.onSurfaceVariant),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _istatistikKarti(
                            'Okunacak',
                            _durumSayisi(OkumaDurumu.okunacak),
                            Icons.bookmark_outline,
                            _durumRengi(OkumaDurumu.okunacak),
                          ),
                          const SizedBox(width: 8),
                          _istatistikKarti(
                            'Okunuyor',
                            _durumSayisi(OkumaDurumu.okunuyor),
                            Icons.auto_stories_outlined,
                            _durumRengi(OkumaDurumu.okunuyor),
                          ),
                          const SizedBox(width: 8),
                          _istatistikKarti(
                            'Okundu',
                            _durumSayisi(OkumaDurumu.okundu),
                            Icons.check_circle_outline,
                            _durumRengi(OkumaDurumu.okundu),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _filtreButonu('Tümü', null),
                      _filtreButonu('Okunacak', OkumaDurumu.okunacak),
                      _filtreButonu('Okunuyor', OkumaDurumu.okunuyor),
                      _filtreButonu('Okundu', OkumaDurumu.okundu),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: kitaplar.isEmpty
                      ? BosDurum(
                          ikon: Icons.library_books_outlined,
                          baslik: widget.kitaplar.isEmpty
                              ? 'Rafın henüz boş'
                              : 'Bu kategoride kitap yok',
                          aciklama: widget.kitaplar.isEmpty
                              ? 'Keşfet ekranından kitap ekleyerek '
                                    'kütüphaneni oluşturabilirsin.'
                              : 'Diğer kategorilerdeki '
                                    'kitaplarına göz at.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          itemCount: kitaplar.length,
                          itemBuilder: (context, index) {
                            return _kitapKarti(kitaplar[index]);
                          },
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
