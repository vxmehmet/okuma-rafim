
# 📚 Okuma Rafım

Okuma Rafım, kullanıcıların yeni kitaplar keşfetmesini, kişisel kitap rafı oluşturmasını ve okuma ilerlemelerini takip etmesini sağlayan Flutter tabanlı bir mobil uygulamadır.

Sakarya Uygulamalı Bilimler Üniversitesi, Ön Yüz Yazılım Geliştirme programı kapsamında dönem projesi olarak geliştirilmiştir.

## Özellikler

- Kullanıcı profili oluşturma ve form doğrulama
- Open Library API üzerinden kitap keşfetme
- Kitap adına ve yazara göre arama
- Kitap türüne göre filtreleme
- Kitap detaylarını görüntüleme
- Kişisel kitap rafı oluşturma
- Okunacak, okunuyor ve okundu durumları
- Sayfa bazlı okuma ilerlemesi
- Aylık okuma hedefi
- Son 6 aylık okuma istatistikleri
- Açık ve koyu tema desteği
- Kalıcı yerel veri depolama
- Responsive kullanıcı arayüzü

## Kullanılan Teknolojiler

| Teknoloji | Kullanım amacı |
| --- | --- |
| Flutter | Uygulama geliştirme |
| Dart | Programlama dili |
| Open Library API | Kitap verilerinin alınması |
| HTTP | REST API istekleri |
| SharedPreferences | Yerel veri depolama |
| Google Fonts | Tipografi |
| Flutter Test | Otomatik birim testleri |
| Git ve GitHub | Sürüm kontrolü |

## Proje Yapısı

    lib/
    ├── models/
    ├── screens/
    ├── services/
    ├── theme/
    ├── widgets/
    └── main.dart

    test/
    └── models_test.dart

## Kurulum ve Çalıştırma

Bilgisayarınızda Flutter SDK kurulu olmalıdır.

    git clone https://github.com/vxmehmet/okuma-rafim.git
    cd okuma-rafim
    flutter pub get
    flutter run

## Testler

Projede kitap modeli, kullanıcı modeli, JSON dönüşümleri ve okuma ilerlemesi hesaplamalarını kontrol eden 6 otomatik birim testi bulunmaktadır.

Testleri çalıştırmak için:

    flutter test

Test sonucu: 6/6 başarılı.

## Veri Depolama

Kullanıcı profili, kitap rafı, okuma ilerlemesi ve tema tercihi SharedPreferences kullanılarak cihazda saklanır.

Uygulama yerel profil sistemi kullanmaktadır. Sunucu tabanlı kimlik doğrulama bulunmamaktadır. Kitap rafı uygulamanın yerel depolama alanına aittir.

## Veri Kaynağı

Kitap bilgileri Open Library REST API üzerinden alınmaktadır.

https://openlibrary.org/developers/api

## Geliştirici

**Mehmet Kulaksız**

Sakarya Uygulamalı Bilimler Üniversitesi

Bilişim Teknolojileri Meslek Yüksekokulu

Ön Yüz Yazılım Geliştirme

---

Flutter ile geliştirilmiştir.

