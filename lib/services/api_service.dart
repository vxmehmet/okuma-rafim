
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kitap.dart';

class ApiService {
  static const String _baseUrl = 'https://openlibrary.org';

  Future<List<Kitap>> kitaplariGetir({
    String sorgu = 'fiction',
  }) async {
    final url = Uri.parse('$_baseUrl/search.json').replace(
      queryParameters: {
        'q': sorgu,
        'limit': '40',
        'fields':
            'key,title,author_name,subject,cover_i,number_of_pages_median',
      },
    );

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Kitaplar yüklenemedi.');
    }

    final Map<String, dynamic> veri = jsonDecode(response.body);
    final List kitaplar = veri['docs'] ?? [];

    return kitaplar
        .map((kitap) => Kitap.fromJson(
              Map<String, dynamic>.from(kitap),
            ))
        .where((kitap) => kitap.id.isNotEmpty)
        .toList();
  }

  Future<String> aciklamaGetir(String kitapId) async {
    final url = Uri.parse('$_baseUrl$kitapId.json');

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Kitap açıklaması yüklenemedi.');
    }

    final veri = jsonDecode(response.body);
    final aciklama = veri['description'];

    if (aciklama is String) {
      return aciklama;
    }

    if (aciklama is Map) {
      return aciklama['value']?.toString() ??
          'Bu kitap için açıklama bulunmuyor.';
    }

    return 'Bu kitap için açıklama bulunmuyor.';
  }
}
