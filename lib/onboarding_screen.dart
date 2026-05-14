import 'package:flutter/material.dart';
import 'login_register_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _aktifSayfa = 0;

  // Onboarding ekranlarında görünecek 3 farklı slaytın içerikleri
  final List<Map<String, dynamic>> _slaytlar = [
    {
      "ikon": Icons.public_rounded,
      "baslik": "Haberin Nabzını Tutun",
      "aciklama":
          "Dünyanın dört bir yanından en güncel ve tarafsız haberler anında cebinizde.",
    },
    {
      "ikon": Icons.dashboard_customize_rounded,
      "baslik": "Kişiselleştirilmiş Akış",
      "aciklama":
          "Sadece ilgilendiğiniz kategorileri seçin, gürültüden uzak temiz bir okuma deneyimi yaşayın.",
    },
    {
      "ikon": Icons.notifications_active_rounded,
      "baslik": "Anında Bildirimler",
      "aciklama":
          "Önemli gelişmeleri ve son dakika haberlerini ilk siz öğrenin.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Sağ üst köşedeki o minimalist dekoratif şekil
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Kaydırmalı Slayt Alanı (PageView)
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _aktifSayfa = index;
                      });
                    },
                    itemCount: _slaytlar.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Şık, modern bir ikon çerçevesi
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.05),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _slaytlar[index]["ikon"],
                                size: 100,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 48),
                            Text(
                              _slaytlar[index]["baslik"],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _slaytlar[index]["aciklama"],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Alt Kısım: Nokta Göstergeleri ve Butonlar
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      // Dinamik Noktalar (Sayfa Göstergesi)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slaytlar.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _aktifSayfa == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _aktifSayfa == index
                                  ? Colors.blue
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Ana Buton (Son sayfadaysa "Hemen Başla", değilse "İleri")
                      ElevatedButton(
                        onPressed: () {
                          if (_aktifSayfa == _slaytlar.length - 1) {
                            // Son sayfadaysak Ana Sayfaya git
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const LoginRegisterScreen(),
                              ),
                            );
                          } else {
                            // Değilsek bir sonraki sayfaya kaydır
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeIn,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _aktifSayfa == _slaytlar.length - 1
                              ? 'Hemen Başla'
                              : 'İleri',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Atla Butonu (Sadece ilk 2 sayfada görünür)
                      if (_aktifSayfa != _slaytlar.length - 1)
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const LoginRegisterScreen(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            foregroundColor: Colors.grey[600],
                          ),
                          child: const Text(
                            'Atla',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        const SizedBox(
                          height: 56,
                        ), // Son sayfada buton kaybolunca layout zıplamasın diye boşluk
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
