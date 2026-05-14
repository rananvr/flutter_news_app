import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/news_model.dart';
import 'widgets/news_list_item.dart';

class SavedNewsScreen extends StatefulWidget {
  const SavedNewsScreen({super.key});

  @override
  State<SavedNewsScreen> createState() => _SavedNewsScreenState();
}

class _SavedNewsScreenState extends State<SavedNewsScreen> {
  List<News> _kaydedilenler = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _kaydedilenleriGetir();
  }

  // Hafızadan kullanıcıya özel kaydedilen haberleri çeken fonksiyon
  Future<void> _kaydedilenleriGetir() async {
    setState(() => _isLoading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // O anki kullanıcının mailini alalım (Hangi kullanıcıya ait olduğunu bilmek için)
    String? email = prefs.getString('kullanici_email');
    if (email == null) return;

    // "favorites_rana@mail.com" gibi kullanıcıya özel bir anahtar kullanıyoruz
    List<String> savedJsonList = prefs.getStringList('favorites_$email') ?? [];

    setState(() {
      _kaydedilenler = savedJsonList
          .map((item) => News.fromJson(jsonDecode(item)))
          .toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Kaydedilenler",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _kaydedilenler.isEmpty
          ? _buildBosEkran()
          : RefreshIndicator(
              onRefresh: _kaydedilenleriGetir,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _kaydedilenler.length,
                itemBuilder: (context, index) {
                  return NewsListItem(
                    haber: _kaydedilenler[index],
                    source: 'Haber Mozaik',
                    time: 'Kaydedildi',
                  );
                },
              ),
            ),
    );
  }

  Widget _buildBosEkran() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            "Henüz haber kaydetmediniz.",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
