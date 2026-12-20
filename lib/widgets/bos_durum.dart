
import 'package:flutter/material.dart';

class BosDurum extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String aciklama;
  final VoidCallback? onTekrarDene;

  const BosDurum({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.aciklama,
    this.onTekrarDene,
  });

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: renkler.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                ikon,
                size: 38,
                color: renkler.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              baslik,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              aciklama,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: renkler.onSurfaceVariant,
              ),
            ),
            if (onTekrarDene != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onTekrarDene,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar dene'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
