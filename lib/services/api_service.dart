import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_model.dart';

class ApiService {
  // DİKKAT: Buradaki URL şimdilik örnek. Senin .NET projenin portuna göre düzelteceğiz.
  // Android emülatör kendi bilgisayarına bağlanmak için '10.0.2.2' IP'sini kullanır.
  final String baseUrl = "https://10.0.2.2:7267/api";

  Future<List<News>> haberleriGetir() async {
    try {
      // Backend'indeki haberleri getiren endpoint'in adını buraya ekliyoruz (örn: /News)
      final response = await http.get(Uri.parse('$baseUrl/News'));

      if (response.statusCode == 200) {
        // Eğer backend 200 (OK) döndürdüyse, gelen JSON'u Dart listesine çevir
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => News.fromJson(data)).toList();
      } else {
        throw Exception(
          'Haberler yüklenemedi. Durum Kodu: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('API Bağlantı Hatası: $e');
    }
  }

  // Kullanıcı Kayıt Metodu
  Future<bool> kayitOl(String adSoyad, String email, String sifre) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$baseUrl/Auth/register',
        ), // Swagger'daki isme göre register veya Register olabilir
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "fullName": adSoyad,
          "email": email,
          "password": sifre,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print("Kayıt Hatası (Sunucu Cevabı): ${response.body}");
        return false;
      }
    } catch (e) {
      print("Bağlantı Hatası: $e");
      return false;
    }
  }

  // Kullanıcı Giriş Metodu (JWT Token Döner ve Kaydeder)
  Future<String?> girisYap(String email, String sifre) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Auth/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": sifre}),
      );

      if (response.statusCode == 200) {
        // 1. .NET'ten gelen JSON cevabını okuyoruz
        var data = jsonDecode(response.body);

        // 2. Gelen verinin içindeki token'ı alıyoruz (Not: .NET tarafında ismini "token" olarak döndüğünü varsayıyoruz)
        String token = data['token'];

        // 3. Telefonun kalıcı hafızasına bağlanıp token'ı 'jwt_token' adıyla kaydediyoruz
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);

        return token;
      } else {
        print("Giriş Hatası (Sunucu Cevabı): ${response.body}");
        return null;
      }
    } catch (e) {
      print("Bağlantı Hatası: $e");
      return null;
    }
  }

  // Profil Güncelleme Metodu
  Future<bool> profilGuncelle(String name, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // HATA 1 BURADAYDI: 'token' değil 'jwt_token' olarak çekmemiz gerekiyordu!
      final token = prefs.getString('jwt_token') ?? '';

      // HATA 2 BURADAYDI: Controller adımız AuthController olduğu için /Auth/update-profile olmalı
      final response = await http.put(
        Uri.parse('$baseUrl/Auth/update-profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'fullName': name, 'email': email}),
      );

      // Eğer hata alırsak VS Code konsolunda kırmızıyla sebebini görelim
      if (response.statusCode != 200) {
        print("Backend Hatası: ${response.statusCode}");
        print("Hata Mesajı: ${response.body}");
      }

      return response.statusCode == 200;
    } catch (e) {
      print("Bağlantı Hatası: $e");
      return false;
    }
  }

  // 1. YORUMLARI GETİR (GET)
  Future<List<dynamic>> yorumlariGetir(int newsId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token'); // Kilidi açacak anahtarımız

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/Comment/news/$newsId'),
        headers: {
          "Content-Type": "application/json",
          if (token != null)
            "Authorization": "Bearer $token", // Token'ı gönderiyoruz
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Gelen yorum listesini döndür
      }
      return [];
    } catch (e) {
      print("Yorum çekme hatası: $e");
      return [];
    }
  }

  // 2. YORUM YAP (POST)
  Future<bool> yorumYap(int newsId, String content) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Comment'),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "newsId": newsId,
          "content": content,
        }), // Swagger'daki şablonun aynısı
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // 3. YORUM SİL (DELETE)
  // (Backend'de /api/Comment/{id} şeklinde bir DELETE metodun olduğunu varsayıyoruz)
  Future<bool> yorumSil(int commentId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/Comment/$commentId'),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token",
        },
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // 4. YORUM DÜZENLE (PUT)
  // (Backend'de /api/Comment/{id} şeklinde bir PUT metodun olduğunu varsayıyoruz)
  Future<bool> yorumDuzenle(int commentId, String yeniContent) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/Comment/$commentId'),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token",
        },
        body: jsonEncode({"content": yeniContent}),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }
}
