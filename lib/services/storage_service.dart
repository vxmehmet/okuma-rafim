import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/raf_kitap.dart';
import '../models/kullanici.dart';

class StorageService {
  static const String _rafKey = 'raf_kitaplari';
  static const String _temaKey = 'koyu_tema';
  static const String _kullaniciKey = 'kullanici';

  Future<void> rafKaydet(List<RafKitap> kitaplar) async {
    final prefs = await SharedPreferences.getInstance();

    final veri = jsonEncode(kitaplar.map((kitap) => kitap.toJson()).toList());

    await prefs.setString(_rafKey, veri);
  }

  Future<List<RafKitap>> rafGetir() async {
    final prefs = await SharedPreferences.getInstance();
    final veri = prefs.getString(_rafKey);

    if (veri == null) {
      return [];
    }

    final List liste = jsonDecode(veri);

    return liste
        .map((kitap) => RafKitap.fromJson(Map<String, dynamic>.from(kitap)))
        .toList();
  }

  Future<void> temaKaydet(bool koyuTema) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_temaKey, koyuTema);
  }

  Future<bool> temaGetir() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_temaKey) ?? false;
  }

  Future<void> kullaniciKaydet(Kullanici kullanici) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_kullaniciKey, jsonEncode(kullanici.toJson()));
  }

  Future<Kullanici?> kullaniciGetir() async {
    final prefs = await SharedPreferences.getInstance();
    final veri = prefs.getString(_kullaniciKey);

    if (veri == null) {
      return null;
    }

    return Kullanici.fromJson(Map<String, dynamic>.from(jsonDecode(veri)));
  }

  Future<void> oturumuKapat() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_kullaniciKey);
  }
}
