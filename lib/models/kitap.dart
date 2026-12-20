
class Kitap {
  final String id;
  final String baslik;
  final String yazar;
  final String tur;
  final int sayfaSayisi;
  final String kapakUrl;

  const Kitap({
    required this.id,
    required this.baslik,
    required this.yazar,
    required this.tur,
    required this.sayfaSayisi,
    required this.kapakUrl,
  });

  factory Kitap.fromJson(Map<String, dynamic> json) {
    final yazarlar = json['author_name'] as List?;
    final turler = json['subject'] as List?;
    final kapakId = json['cover_i'];

    return Kitap(
      id: json['key'] ?? '',
      baslik: json['title'] ?? 'Bilinmeyen kitap',
      yazar: yazarlar != null && yazarlar.isNotEmpty
          ? yazarlar.join(', ')
          : 'Bilinmeyen yazar',
      tur: turler != null && turler.isNotEmpty
          ? turler.first.toString()
          : 'Diğer',
      sayfaSayisi: json['number_of_pages_median'] ?? 0,
      kapakUrl: kapakId != null
          ? 'https://covers.openlibrary.org/b/id/$kapakId-M.jpg'
          : '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'baslik': baslik,
      'yazar': yazar,
      'tur': tur,
      'sayfaSayisi': sayfaSayisi,
      'kapakUrl': kapakUrl,
    };
  }

  factory Kitap.fromLocalJson(Map<String, dynamic> json) {
    return Kitap(
      id: json['id'],
      baslik: json['baslik'],
      yazar: json['yazar'],
      tur: json['tur'],
      sayfaSayisi: json['sayfaSayisi'],
      kapakUrl: json['kapakUrl'],
    );
  }
}
