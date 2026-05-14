import 'dart:io';
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'models/news_model.dart';
import 'widgets/breaking_news_card.dart';
import 'widgets/news_list_item.dart';
import 'splash_screen.dart';
import 'profile_screen.dart'; // Profil ekranını içeri aldık
import 'saved_news_screen.dart';
import 'widgets/search_widget.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  HttpOverrides.global = MyHttpOverrides();
  runApp(const HaberUygulamasi());
}

class HaberUygulamasi extends StatelessWidget {
  const HaberUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Haber Mozaik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const SplashScreen(),
    );
  }
}

class HaberListesiEkrani extends StatefulWidget {
  const HaberListesiEkrani({super.key});

  @override
  State<HaberListesiEkrani> createState() => _HaberListesiEkraniState();
}

class _HaberListesiEkraniState extends State<HaberListesiEkrani> {
  final ApiService _apiService = ApiService();
  late Future<List<News>> _haberlerFuture;
  int _seciliSayfa = 0; // Alt menüdeki seçili sekmeyi takip eder

  // Tıklanan kategoriyi hafızada tutuyoruz
  String _seciliKategori = 'Tümü';

  @override
  void initState() {
    super.initState();
    _haberlerFuture = _apiService.haberleriGetir();
  }

  @override
  Widget build(BuildContext context) {
    // Alt menüye tıklandığında gösterilecek sayfaların listesi
    final List<Widget> sayfalar = [
      _buildAnaSayfaIcerigi(), // 0. İndex: Ana Sayfa
      const SearchWidget(), // 1. İndex: Keşfet Sayfası (Arama Widget'ı)
      const SavedNewsScreen(), // 2. İndex: Kaydedilenler Sayfası
      const ProfileScreen(), // 3. İndex: Profil Sayfası
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      // Sadece ana sayfadayken (0) üst menüyü göster, profildeyken gizle:
      appBar: _seciliSayfa == 0 ? _buildAppBar() : null,
      body: sayfalar[_seciliSayfa], // Tıklanan sekmeyi ekrana bas
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // Haberlerin listelendiği ana blok (Eskiden direkt build içindeydi, şimdi buraya aldık)
  Widget _buildAnaSayfaIcerigi() {
    return FutureBuilder<List<News>>(
      future: _haberlerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blue),
          );
        } else if (snapshot.hasError) {
          return Center(child: Text("Bağlantı Hatası: ${snapshot.error}"));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Henüz haber bulunamadı."));
        }

        final tumHaberler = snapshot.data!;

        // 1. ADIM: Gelen haberlerdeki kategorileri tarayıp dinamik buton listesi oluşturuyoruz
        final kategoriListesi = ['Tümü'];
        kategoriListesi.addAll(
          tumHaberler.map((h) => h.categoryName).toSet().toList(),
        );

        // 2. ADIM: Eğer 'Tümü' seçiliyse hepsini göster, değilse sadece seçili kategoriyi filtrele
        final filtrelenmisHaberler = _seciliKategori == 'Tümü'
            ? tumHaberler
            : tumHaberler
                  .where((h) => h.categoryName == _seciliKategori)
                  .toList();

        // Ekranda gösterilecek verileri ayarlıyoruz
        final flasHaberler = filtrelenmisHaberler.take(3).toList();
        final sonDakikaHaberleri = filtrelenmisHaberler.length > 3
            ? filtrelenmisHaberler.skip(3).toList()
            : filtrelenmisHaberler;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildKategoriler(
                kategoriListesi,
              ), // Butonları dinamik listeyle çiz
              const SizedBox(height: 16),

              // Eğer o kategoride haber yoksa uyarı ver, varsa listele
              if (filtrelenmisHaberler.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: Text("Bu kategoride henüz haber yok.")),
                )
              else ...[
                if (flasHaberler.isNotEmpty) ...[
                  _buildBaslik("Flaş Haberler", "Hepsini Gör"),
                  const SizedBox(height: 12),
                  _buildFlasHaberler(flasHaberler),
                  const SizedBox(height: 24),
                ],
                if (sonDakikaHaberleri.isNotEmpty) ...[
                  _buildBaslik("Son Dakika", ""),
                  const SizedBox(height: 12),
                  _buildSonDakika(sonDakikaHaberleri),
                  const SizedBox(height: 24),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.newspaper_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'HaberMozaik',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.black87,
              fontSize: 22,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.black87,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  // Dinamik Kategori Butonları Üretici
  Widget _buildKategoriler(List<String> kategoriler) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: kategoriler.map((kategori) {
          bool aktif = _seciliKategori == kategori;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(kategori),
              selected: aktif,
              onSelected: (secildi) {
                setState(() {
                  _seciliKategori = kategori; // Tıklanınca ekranı günceller
                });
              },
              selectedColor: Colors.blue,
              labelStyle: TextStyle(
                color: aktif ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: aktif ? Colors.blue : Colors.grey.shade300,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBaslik(String solYazi, String sagYazi) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            solYazi,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          if (sagYazi.isNotEmpty)
            Text(
              sagYazi,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFlasHaberler(List<News> haberler) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        itemCount: haberler.length,
        itemBuilder: (context, index) {
          final haber = haberler[index];
          return BreakingNewsCard(
            imageUrl: haber.imageUrl,
            tag: haber.categoryName.toUpperCase(),
            title: haber.title,
          );
        },
      ),
    );
  }

  Widget _buildSonDakika(List<News> haberler) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: haberler.length,
      itemBuilder: (context, index) {
        final haber = haberler[index];
        return NewsListItem(
          haber: haber,
          source: 'Haber Mozaik',
          time: 'Kısa süre önce',
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _seciliSayfa,
      onTap: (index) {
        setState(() {
          _seciliSayfa = index;
        });
      },
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'Ana Sayfa',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search_rounded),
          label: 'Keşfet',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bookmark_border_rounded),
          label: 'Kaydedilenler',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          label: 'Profil',
        ),
      ],
    );
  }
}
