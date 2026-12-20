
import 'package:flutter/material.dart';
import '../models/kitap.dart';

class KitapCard extends StatelessWidget {
  final Kitap kitap;
  final VoidCallback onTap;

  const KitapCard({
    super.key,
    required this.kitap,
    required this.onTap,
  });

  Widget _varsayilanKapak(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Container(
      color: renkler.primaryContainer,
      child: Center(
        child: Icon(
          Icons.auto_stories_rounded,
          size: 48,
          color: renkler.onPrimaryContainer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: renkler.surfaceContainerHighest,
                child: kitap.kapakUrl.isEmpty
                    ? _varsayilanKapak(context)
                    : Image.network(
                        kitap.kapakUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return _varsayilanKapak(context);
                        },
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kitap.baslik,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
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
                  Text(
                    kitap.sayfaSayisi > 0
                        ? '${kitap.sayfaSayisi} sayfa'
                        : 'Sayfa bilgisi yok',
                    style: TextStyle(
                      fontSize: 11,
                      color: renkler.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
