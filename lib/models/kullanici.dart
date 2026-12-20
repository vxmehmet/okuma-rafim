
class Kullanici {
  final String adSoyad;
  final String email;
  final int okumaHedefi;

  const Kullanici({
    required this.adSoyad,
    required this.email,
    required this.okumaHedefi,
  });

  Map<String, dynamic> toJson() {
    return {
      'adSoyad': adSoyad,
      'email': email,
      'okumaHedefi': okumaHedefi,
    };
  }

  factory Kullanici.fromJson(Map<String, dynamic> json) {
    return Kullanici(
      adSoyad: json['adSoyad'],
      email: json['email'],
      okumaHedefi: json['okumaHedefi'],
    );
  }
}
