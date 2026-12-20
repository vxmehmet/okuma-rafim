import 'package:flutter_test/flutter_test.dart';

import '../lib/models/kitap.dart';
import '../lib/models/kullanici.dart';
import '../lib/models/raf_kitap.dart';

void main() {
  const ornekKitap = Kitap(
    id: '/works/OL123W',
    baslik: 'Metro 2033',
    yazar: 'Dmitry Glukhovsky',
    tur: 'Bilim Kurgu',
    kapakUrl: '',
    sayfaSayisi: 400,
  );

  group('Kitap modeli testleri', () {
    test('API verisi doğru şekilde kitap modeline dönüşür', () {
      final kitap = Kitap.fromJson({
        'key': '/works/OL123W',
        'title': 'Metro 2033',
        'author_name': ['Dmitry Glukhovsky'],
        'subject': ['Bilim Kurgu'],
        'number_of_pages_median': 400,
        'cover_i': 12345,
      });

      expect(kitap.id, '/works/OL123W');
      expect(kitap.baslik, 'Metro 2033');
      expect(kitap.yazar, 'Dmitry Glukhovsky');
      expect(kitap.sayfaSayisi, 400);
      expect(kitap.tur, 'Bilim Kurgu');
    });

    test('Kitap yerel depolama için doğru dönüştürülür', () {
      final json = ornekKitap.toJson();
      final kitap = Kitap.fromLocalJson(json);

      expect(kitap.id, ornekKitap.id);
      expect(kitap.baslik, ornekKitap.baslik);
      expect(kitap.yazar, ornekKitap.yazar);
      expect(kitap.sayfaSayisi, ornekKitap.sayfaSayisi);
    });
  });

  group('Okuma ilerlemesi testleri', () {
    test('Okuma ilerlemesi doğru hesaplanır', () {
      final rafKitap = RafKitap(
        kitap: ornekKitap,
        durum: OkumaDurumu.okunuyor,
        okunanSayfa: 100,
        eklenmeTarihi: DateTime(2026, 12, 20),
      );

      expect(rafKitap.ilerleme, 0.25);
    });

    test('Bitirilen kitabın ilerlemesi yüzde 100 olur', () {
      final rafKitap = RafKitap(
        kitap: ornekKitap,
        eklenmeTarihi: DateTime(2026, 12, 20),
      );

      final tamamlananKitap = rafKitap.copyWith(
        durum: OkumaDurumu.okundu,
        okunanSayfa: 400,
      );

      expect(tamamlananKitap.durum, OkumaDurumu.okundu);
      expect(tamamlananKitap.ilerleme, 1.0);
      expect(tamamlananKitap.bitirmeTarihi, isNotNull);
    });

    test('Raf bilgileri kaydedilip geri yüklenebilir', () {
      final rafKitap = RafKitap(
        kitap: ornekKitap,
        durum: OkumaDurumu.okunuyor,
        okunanSayfa: 150,
        eklenmeTarihi: DateTime(2026, 12, 20),
      );

      final json = rafKitap.toJson();
      final yuklenenKitap = RafKitap.fromJson(json);

      expect(yuklenenKitap.kitap.id, ornekKitap.id);
      expect(yuklenenKitap.okunanSayfa, 150);
      expect(yuklenenKitap.durum, OkumaDurumu.okunuyor);
      expect(yuklenenKitap.ilerleme, 0.375);
    });
  });

  group('Kullanıcı modeli testleri', () {
    test('Kullanıcı bilgileri doğru şekilde saklanır', () {
      const kullanici = Kullanici(
        adSoyad: 'Test Kullanıcı',
        email: 'test@example.com',
        okumaHedefi: 4,
      );

      final json = kullanici.toJson();
      final yuklenenKullanici = Kullanici.fromJson(json);

      expect(yuklenenKullanici.adSoyad, kullanici.adSoyad);
      expect(yuklenenKullanici.email, kullanici.email);
      expect(yuklenenKullanici.okumaHedefi, 4);
    });
  });
}
