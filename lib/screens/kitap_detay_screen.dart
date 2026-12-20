import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../services/api_service.dart';

class KitapDetayScreen extends StatefulWidget {
  final Kitap kitap;
  final bool raftaMi;
  final ValueChanged<Kitap> onRafDegistir;

  const KitapDetayScreen({
    super.key,
    required this.kitap,
    required this.raftaMi,
    required this.onRafDegistir,
  });

  @override
  State<KitapDetayScreen> createState() => _KitapDetayScreenState();
}

class _KitapDetayScreenState extends State<KitapDetayScreen> {
  final ApiService _apiService = ApiService();

  late bool _raftaMi;

  String _aciklama = '';
  bool _yukleniyor = true;
  bool _hataVar = false;

  @override
  void initState() {
    super.initState();
    _raftaMi = widget.raftaMi;
    _aciklamaYukle();
  }

  Future<void> _aciklamaYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataVar = false;
    });

    try {
      final aciklama = await _apiService.aciklamaGetir(widget.kitap.id);

      if (!mounted) return;

      setState(() {
        _aciklama = aciklama;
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

  void _rafDegistir() {
    widget.onRafDegistir(widget.kitap);

    setState(() {
      _raftaMi = !_raftaMi;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _raftaMi ? 'Kitap rafına eklendi.' : 'Kitap rafından kaldırıldı.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _varsayilanKapak() {
    return Icon(
      Icons.auto_stories_rounded,
      size: 100,
      color: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _bilgiKarti(IconData ikon, String etiket, String deger) {
    final renkler = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(ikon, color: renkler.primary, size: 26),
            const SizedBox(height: 8),
            Text(
              etiket,
              style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant),
            ),
            const SizedBox(height: 5),
            Text(
              deger,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aciklamaAlani() {
    if (_yukleniyor) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hataVar) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kitap açıklaması yüklenemedi.'),
          TextButton.icon(
            onPressed: _aciklamaYukle,
            icon: const Icon(Icons.refresh),
            label: const Text('Tekrar dene'),
          ),
        ],
      );
    }

    return Text(_aciklama, style: const TextStyle(fontSize: 14, height: 1.7));
  }

  @override
  Widget build(BuildContext context) {
    final kitap = widget.kitap;
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Kitap detayları'),
        actions: [
          IconButton(
            onPressed: _rafDegistir,
            icon: Icon(
              _raftaMi ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: renkler.primary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  height: 270,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: renkler.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: kitap.kapakUrl.isEmpty
                        ? _varsayilanKapak()
                        : Image.network(
                            kitap.kapakUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return _varsayilanKapak();
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  kitap.baslik,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  kitap.yazar,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: renkler.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _bilgiKarti(
                        Icons.menu_book_rounded,
                        'Sayfa sayısı',
                        kitap.sayfaSayisi > 0
                            ? '${kitap.sayfaSayisi} sayfa'
                            : 'Bilinmiyor',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _bilgiKarti(
                        Icons.category_outlined,
                        'Kitap türü',
                        kitap.tur,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Kitap hakkında',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _aciklamaAlani(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _rafDegistir,
            icon: Icon(
              _raftaMi
                  ? Icons.bookmark_remove_outlined
                  : Icons.bookmark_add_outlined,
            ),
            label: Text(_raftaMi ? 'Rafımdan Kaldır' : 'Rafıma Ekle'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
