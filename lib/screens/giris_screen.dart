
import 'package:flutter/material.dart';
import '../models/kullanici.dart';

class GirisScreen extends StatefulWidget {
  final ValueChanged<Kullanici> onKayit;

  const GirisScreen({
    super.key,
    required this.onKayit,
  });

  @override
  State<GirisScreen> createState() => _GirisScreenState();
}

class _GirisScreenState extends State<GirisScreen> {
  final _formKey = GlobalKey<FormState>();

  final _adController = TextEditingController();
  final _emailController = TextEditingController();
  final _parolaController = TextEditingController();

  int? _okumaHedefi;
  bool _kosullarKabul = false;
  bool _parolaGizli = true;

  @override
  void dispose() {
    _adController.dispose();
    _emailController.dispose();
    _parolaController.dispose();
    super.dispose();
  }

  void _kayitOl() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_okumaHedefi == null) {
      _mesajGoster('Lütfen aylık okuma hedefini seç.');
      return;
    }

    if (!_kosullarKabul) {
      _mesajGoster('Devam etmek için koşulları kabul etmelisin.');
      return;
    }

    final kullanici = Kullanici(
      adSoyad: _adController.text.trim(),
      email: _emailController.text.trim(),
      okumaHedefi: _okumaHedefi!,
    );

    _mesajGoster('Kütüphanen başarıyla oluşturuldu!');
    widget.onKayit(kullanici);
  }

  void _mesajGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _alanTasarimi(
    String etiket,
    IconData ikon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: etiket,
      prefixIcon: Icon(ikon),
      suffixIcon: suffixIcon,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: renkler.primaryContainer,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(
                          Icons.auto_stories_rounded,
                          size: 42,
                          color: renkler.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Okuma Rafım',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Her kitap yeni bir başlangıç.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: renkler.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Text(
                      'Okuma yolculuğuna başla',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kendi kütüphaneni oluştur ve ilerlemeni takip et.',
                      style: TextStyle(
                        color: renkler.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Ad soyad
                    TextFormField(
                      controller: _adController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _alanTasarimi(
                        'Ad soyad',
                        Icons.person_outline,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ad soyad alanı boş bırakılamaz.';
                        }
                        if (value.trim().split(RegExp(r'\s+')).length < 2) {
                          return 'Adını ve soyadını birlikte gir.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // E-posta
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _alanTasarimi(
                        'E-posta adresi',
                        Icons.email_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'E-posta adresini gir.';
                        }

                        final emailRegex = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        );

                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Geçerli bir e-posta adresi gir.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Parola
                    TextFormField(
                      controller: _parolaController,
                      obscureText: _parolaGizli,
                      decoration: _alanTasarimi(
                        'Parola',
                        Icons.lock_outline,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _parolaGizli
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _parolaGizli = !_parolaGizli;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Parola alanı boş bırakılamaz.';
                        }
                        if (value.length < 8) {
                          return 'Parola en az 8 karakter olmalıdır.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Okuma hedefi
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: renkler.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.flag_outlined),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                isExpanded: true,
                                value: _okumaHedefi,
                                hint: const Text('Aylık okuma hedefi'),
                                items: const [
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text('Ayda 1 kitap'),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text('Ayda 2 kitap'),
                                  ),
                                  DropdownMenuItem(
                                    value: 4,
                                    child: Text('Ayda 4+ kitap'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _okumaHedefi = value;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Kullanım koşulları
                    Row(
                      children: [
                        Checkbox(
                          value: _kosullarKabul,
                          onChanged: (value) {
                            setState(() {
                              _kosullarKabul = value ?? false;
                            });
                          },
                        ),
                        const Expanded(
                          child: Text(
                            'Kullanım koşullarını kabul ediyorum.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    FilledButton(
                      onPressed: _kayitOl,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Kütüphanemi oluştur',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Kişisel okuma asistanın.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: renkler.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
