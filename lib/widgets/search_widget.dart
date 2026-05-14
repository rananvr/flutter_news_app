import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Kendi model ve servis yollarını kontrol et
import '../models/news_model.dart';
import '../services/api_service.dart';
import '../widgets/news_list_item.dart';

class SearchWidget extends StatefulWidget {
  const SearchWidget({super.key});

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();

  List<News> _tumHaberler = [];
  List<News> _aramaSonuclari = [];
  List<String> _aramaGecmisi = []; // Arama geçmişimizi tutacak liste
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _haberleriYukle();
    _gecmisiYukle(); // Sayfa açılınca eski aramaları getir
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 1. API'den haberleri çekiyoruz
  Future<void> _haberleriYukle() async {
    final haberler = await _apiService.haberleriGetir();
    if (mounted) {
      setState(() {
        _tumHaberler = haberler;
        _aramaSonuclari = haberler;
        _isLoading = false;
      });
    }
  }

  // 2. Hafızadan Arama Geçmişini Yükle
  Future<void> _gecmisiYukle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _aramaGecmisi = prefs.getStringList('arama_gecmisi') ?? [];
    });
  }

  // 3. Yeni Arama Yapıldığında Geçmişe Kaydet
  Future<void> _gecmiseEkle(String kelime) async {
    if (kelime.trim().isEmpty) return; // Boşluk aratıldıysa kaydetme

    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _aramaGecmisi.remove(
        kelime,
      ); // Eğer aynı kelime varsa sil (üste taşımak için)
      _aramaGecmisi.insert(0, kelime); // En başa ekle
      if (_aramaGecmisi.length > 10) {
        _aramaGecmisi.removeLast(); // En fazla 10 arama geçmişi tutsun
      }
    });

    await prefs.setStringList('arama_gecmisi', _aramaGecmisi);
  }

  // 4. Arama Geçmişini Temizle
  Future<void> _gecmisiTemizle() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('arama_gecmisi');
    setState(() {
      _aramaGecmisi.clear();
    });
  }

  // Arama zekası (Harf girildikçe filtreler)
  void _aramaYap(String sorgu) {
    setState(() {
      if (sorgu.isEmpty) {
        _aramaSonuclari = _tumHaberler;
      } else {
        _aramaSonuclari = _tumHaberler
            .where(
              (haber) =>
                  haber.title.toLowerCase().contains(sorgu.toLowerCase()) ||
                  haber.content.toLowerCase().contains(sorgu.toLowerCase()),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isSearching = _searchController.text.isNotEmpty;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- ÜST KISIM (ARAMA ÇUBUĞU) ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Keşfet',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: _aramaYap,
                      onSubmitted: (deger) {
                        // Klavyeden ENTER'a basıldığında geçmişe kaydet
                        _gecmiseEkle(deger);
                      },
                      decoration: InputDecoration(
                        hintText: 'Haber, konu veya kaynak ara...',
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Colors.grey,
                        ),
                        suffixIcon: isSearching
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  _aramaYap('');
                                  FocusScope.of(context).unfocus();
                                },
                              )
                            : const Icon(
                                Icons.tune_rounded,
                                color: Colors.grey,
                              ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- ALT KISIM (DİNAMİK İÇERİK) ---
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // EĞER ARAMA YAPILMIYORSA GEÇMİŞİ GÖSTER
                      if (!isSearching) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Son Aramalar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: _aramaGecmisi.isEmpty
                                  ? null
                                  : _gecmisiTemizle,
                              child: Text(
                                'Temizle',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _aramaGecmisi.isEmpty
                                      ? Colors.grey
                                      : Colors.blue.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Dinamik Arama Geçmişi Listesi
                        if (_aramaGecmisi.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 8.0,
                              bottom: 24.0,
                            ),
                            child: Text(
                              "Henüz bir arama yapmadınız.",
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24.0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _aramaGecmisi.map((kelime) {
                                return GestureDetector(
                                  onTap: () {
                                    // Eski aramaya tıklanınca otomatik olarak arama kutusuna yaz ve ara!
                                    _searchController.text = kelime;
                                    _aramaYap(kelime);
                                  },
                                  child: PureSearchChip(label: kelime),
                                );
                              }).toList(),
                            ),
                          ),
                      ],

                      // --- HABERLER LİSTESİ ---
                      Text(
                        isSearching
                            ? 'Arama Sonuçları'
                            : 'Sizin İçin Önerilenler',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_aramaSonuclari.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 64,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Sonuç bulunamadı.',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: _aramaSonuclari.length,
                          itemBuilder: (context, index) {
                            return NewsListItem(
                              haber: _aramaSonuclari[index],
                              source: 'Haber Mozaik',
                              time: 'Bugün',
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SADECE ARAMA ÇİPİ KALDI (Trend componenti tamamen silindi)
class PureSearchChip extends StatelessWidget {
  final String label;
  const PureSearchChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, color: Colors.black87),
      ),
    );
  }
}
