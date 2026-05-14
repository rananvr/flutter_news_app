import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../article_detail.dart';
import '../models/news_model.dart';

class NewsListItem extends StatefulWidget {
  final News haber;
  final String source;
  final String time;

  const NewsListItem({
    super.key,
    required this.haber,
    required this.source,
    required this.time,
  });

  @override
  State<NewsListItem> createState() => _NewsListItemState();
}

class _NewsListItemState extends State<NewsListItem> {
  bool _isSaved = false;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _kayitDurumunuKontrolEt();
  }

  // Sayfa ekrana çizilirken bu haberin daha önceden kaydedilip edilmediğini kontrol eder
  Future<void> _kayitDurumunuKontrolEt() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('kullanici_email');
    if (_userEmail == null) return;

    List<String> savedList = prefs.getStringList('favorites_$_userEmail') ?? [];

    // Listedeki haberlerin başlıklarını kontrol et
    for (String item in savedList) {
      var decodedItem = jsonDecode(item);
      if (decodedItem['title'] == widget.haber.title) {
        if (mounted) {
          setState(() => _isSaved = true);
        }
        break;
      }
    }
  }

  // Yer imi (Bookmark) ikonuna tıklandığında çalışacak fonksiyon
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
    String key = 'favorites_$_userEmail'; // Kullanıcıya özel kilit
    List<String> savedList = prefs.getStringList(key) ?? [];

    // Haberin listede olup olmadığını bul
    int mevcutIndex = -1;
    for (int i = 0; i < savedList.length; i++) {
      var decodedItem = jsonDecode(savedList[i]);
      if (decodedItem['title'] == widget.haber.title) {
        mevcutIndex = i;
        break;
      }
    }

    setState(() {
      if (mevcutIndex >= 0) {
        // Zaten kayıtlıysa listeden çıkar (Toggle Off)
        savedList.removeAt(mevcutIndex);
        _isSaved = false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Haber kaydedilenlerden çıkarıldı.'),
            backgroundColor: Colors.grey,
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        // Kayıtlı değilse listeye ekle (Toggle On)
        // NOT: News modelinin içinde toJson() metodu olduğunu varsayıyoruz.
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

    // Güncel listeyi hafızaya geri yaz
    await prefs.setStringList(key, savedList);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(haber: widget.haber),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sol taraftaki küçük resim
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.haber.imageUrl.isNotEmpty
                    ? widget.haber.imageUrl
                    : 'https://via.placeholder.com/100',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(width: 100, height: 100, color: Colors.grey[300]),
              ),
            ),
            const SizedBox(width: 16),
            // Sağ taraftaki metin içerikleri
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'HABER'
                            .toUpperCase(), // İstersen buraya widget.haber.categoryName de yazdırabilirsin
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      // YENİ: Tıklanabilir, Dinamik Bookmark İkonu
                      GestureDetector(
                        onTap: _kaydetVeyaCikar,
                        child: Icon(
                          _isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: _isSaved ? Colors.blue : Colors.grey,
                          size: 22, // Biraz daha belirgin yaptık
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.haber.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        widget.source,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '•',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                      Text(
                        widget.time,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
