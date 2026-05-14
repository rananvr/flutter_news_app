import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/news_model.dart';
import 'widgets/comment_sheet.dart';
// (Eğer widgets klasöründe değilse sadece import 'comment_sheet.dart'; yaz)

class ArticleDetailScreen extends StatefulWidget {
  final News haber;

  const ArticleDetailScreen({super.key, required this.haber});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  // --- DİNAMİK DEĞİŞKENLER ---
  bool _isSaved = false; // Haberin kayıtlı olup olmadığını tutar
  String? _userEmail; // O an giriş yapmış kullanıcının maili
  double _textSize = 16.0; // Metnin varsayılan boyutu (Tıklandıkça değişecek)

  @override
  void initState() {
    super.initState();
    _kayitDurumunuKontrolEt(); // Sayfa açılırken hafızaya bak
  }

  // 1. KAYIT KONTROL FONKSİYONU
  Future<void> _kayitDurumunuKontrolEt() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('kullanici_email');
    if (_userEmail == null) return;

    List<String> savedList = prefs.getStringList('favorites_$_userEmail') ?? [];

    for (String item in savedList) {
      var decodedItem = jsonDecode(item);
      if (decodedItem['title'] == widget.haber.title) {
        if (mounted) setState(() => _isSaved = true);
        break;
      }
    }
  }

  // 2. KAYDET VEYA ÇIKAR FONKSİYONU
  Future<void> _kaydetVeyaCikar() async {
    if (_userEmail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Haber kaydetmek için giriş yapmalısınız.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String key = 'favorites_$_userEmail';
    List<String> savedList = prefs.getStringList(key) ?? [];

    int mevcutIndex = savedList.indexWhere(
      (item) => jsonDecode(item)['title'] == widget.haber.title,
    );

    setState(() {
      if (mevcutIndex >= 0) {
        savedList.removeAt(mevcutIndex);
        _isSaved = false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kaydedilenlerden çıkarıldı.'),
            backgroundColor: Colors.grey,
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        savedList.add(jsonEncode(widget.haber.toJson()));
        _isSaved = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Haber kaydedildi!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    });

    await prefs.setStringList(key, savedList);
  }

  // 3. PAYLAŞIM FONKSİYONU
  void _haberiPaylas() {
    // Haberin başlığını ve kaynağını birleştirerek telefondaki uygulamalara gönderir
    Share.share(
      'Şu habere bir bak: ${widget.haber.title}\n\nHaberMozaik uygulamasından paylaşıldı.',
    );
  }

  // 4. YAZI BOYUTU DEĞİŞTİRME FONKSİYONU
  void _yaziBoyutunuDegistir() {
    setState(() {
      // 16 -> 20 -> 24 -> tekrar 16 döngüsü yapar
      if (_textSize == 16.0) {
        _textSize = 20.0;
      } else if (_textSize == 20.0) {
        _textSize = 24.0;
      } else {
        _textSize = 16.0;
      }
    });
  }

  // 5. YORUMLAR PENCERESİNİ AÇMA FONKSİYONU
  void _yorumlariAc(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        // İŞTE SİHİR BURADA: Eski sahte tasarım yerine,
        // güncellediğimiz gerçek dosyayı çağırıyoruz!
        return CommentSheet(haber: widget.haber);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Kısım: Haber Görseli ve Geri Butonu
            SizedBox(
              height: 320,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    widget.haber.imageUrl.isNotEmpty
                        ? widget.haber.imageUrl
                        : 'https://via.placeholder.com/600x400',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(color: Colors.grey[300]),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 48,
                    left: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withValues(alpha: 0.5),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.haber.categoryName
                            .toUpperCase(), // Artık dinamik
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Alt Kısım: Haber İçeriği
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.haber.title, // Artık dinamik
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.blue[50],
                        child: const Text(
                          'HA',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HaberMozaik Editörü',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Bugün · 5 dk okuma',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: Colors.grey,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const Divider(
                    height: 32,
                    thickness: 1,
                    color: Color(0xFFEEEEEE),
                  ),

                  // Asıl Haber Metni (Dinamik TextSize eklendi)
                  Text(
                    widget.haber.content,
                    style: TextStyle(
                      fontSize: _textSize, // Artık dinamik değişken kullanıyor
                      height: 1.6,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),

      // En Alt Bar: Etkileşim Menüsü (BAĞLANDI)
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // 1. KAYDET BUTONU
                  IconButton(
                    icon: Icon(
                      _isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: _isSaved ? Colors.blue : Colors.grey[700],
                    ),
                    onPressed: _kaydetVeyaCikar,
                  ),
                  // 2. PAYLAŞ BUTONU
                  IconButton(
                    icon: Icon(Icons.share_rounded, color: Colors.grey[700]),
                    onPressed: _haberiPaylas,
                  ),
                ],
              ),
              Row(
                children: [
                  // 3. YAZI BOYUTU (TT) BUTONU
                  IconButton(
                    icon: Icon(
                      Icons.format_size_rounded,
                      color: Colors.grey[700],
                    ),
                    onPressed: _yaziBoyutunuDegistir,
                  ),
                  const SizedBox(width: 8),
                  // 4. YORUMLAR BUTONU
                  OutlinedButton(
                    onPressed: () => _yorumlariAc(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      side: const BorderSide(color: Colors.blue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Yorumları Gör'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
