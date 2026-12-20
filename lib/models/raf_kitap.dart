import 'kitap.dart';

enum OkumaDurumu { okunacak, okunuyor, okundu }

class RafKitap {
  final Kitap kitap;
  final OkumaDurumu durum;
  final int okunanSayfa;
  final DateTime eklenmeTarihi;
  final DateTime? bitirmeTarihi;

  const RafKitap({
    required this.kitap,
    this.durum = OkumaDurumu.okunacak,
    this.okunanSayfa = 0,
    required this.eklenmeTarihi,
    this.bitirmeTarihi,
  });

  double get ilerleme {
    if (durum == OkumaDurumu.okundu) {
      return 1.0;
    }

    if (kitap.sayfaSayisi <= 0) {
      return 0.0;
    }

    return (okunanSayfa / kitap.sayfaSayisi).clamp(0.0, 1.0).toDouble();
  }

  String get durumMetni {
    switch (durum) {
      case OkumaDurumu.okunacak:
        return 'Okunacak';
      case OkumaDurumu.okunuyor:
        return 'Okunuyor';
      case OkumaDurumu.okundu:
        return 'Okundu';
    }
  }

  RafKitap copyWith({OkumaDurumu? durum, int? okunanSayfa}) {
    final yeniDurum = durum ?? this.durum;

    return RafKitap(
      kitap: kitap,
      durum: yeniDurum,
      okunanSayfa: okunanSayfa ?? this.okunanSayfa,
      eklenmeTarihi: eklenmeTarihi,
      bitirmeTarihi: yeniDurum == OkumaDurumu.okundu
          ? bitirmeTarihi ?? DateTime.now()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kitap': kitap.toJson(),
      'durum': durum.name,
      'okunanSayfa': okunanSayfa,
      'eklenmeTarihi': eklenmeTarihi.toIso8601String(),
      'bitirmeTarihi': bitirmeTarihi?.toIso8601String(),
    };
  }

  factory RafKitap.fromJson(Map<String, dynamic> json) {
    return RafKitap(
      kitap: Kitap.fromLocalJson(Map<String, dynamic>.from(json['kitap'])),
      durum: OkumaDurumu.values.firstWhere(
        (durum) => durum.name == json['durum'],
        orElse: () => OkumaDurumu.okunacak,
      ),
      okunanSayfa: json['okunanSayfa'] ?? 0,
      eklenmeTarihi: DateTime.parse(json['eklenmeTarihi']),
      bitirmeTarihi: json['bitirmeTarihi'] != null
          ? DateTime.parse(json['bitirmeTarihi'])
          : null,
    );
  }
}
