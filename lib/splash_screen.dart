import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_screen.dart';
import 'main.dart'; // Ana sayfaya gitmek için eklendi

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _otomatikGirisKontrolu();
  }

  // Hafızayı kontrol eden akıllı metodumuz
  Future<void> _otomatikGirisKontrolu() async {
    // Önce logomuzu 2 saniye gösterelim (Çok bekletmeye gerek yok)
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // Hafızaya bağlan ve token var mı diye bak
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    if (token != null && token.isNotEmpty) {
      // Token var! Demek ki kullanıcı önceden giriş yapmış. Direkt Ana Sayfaya gönder.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HaberListesiEkrani()),
      );
    } else {
      // Token yok. Yeni veya çıkış yapmış bir kullanıcı. Onboarding ekranına yolla.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.newspaper_rounded,
                color: Colors.blue,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'HaberAkışı',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const CircularProgressIndicator(
              color: Colors.blue,
            ), // Yükleniyor efekti
          ],
        ),
      ),
    );
  }
}
