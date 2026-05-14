import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_register_screen.dart';
import '../services/api_service.dart'; // ApiService importumuzu ekledik
import 'saved_news_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Ekranda görünecek dinamik değişkenler
  String kullaniciAdi = "Kullanıcı";
  String email = "Yükleniyor...";
  String basHarfler = "K";

  @override
  void initState() {
    super.initState();
    _profilBilgileriniYukle(); // Sayfa açılır açılmaz bilgileri çek
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Hafızadan e-postayı çeken fonksiyon
  Future<void> _profilBilgileriniYukle() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String kayitliEmail =
        prefs.getString('kullanici_email') ?? 'bilinmeyen@mail.com';

    // Şimdilik .NET'ten tam ismi çekmediğimiz için, emailden (@ öncesinden) otomatik isim üretiyoruz
    String isim = kayitliEmail.split('@')[0];

    setState(() {
      email = kayitliEmail;
      kullaniciAdi = isim; // İleride API'den asıl "FullName" verisini çekeceğiz
      basHarfler = isim.substring(0, 1).toUpperCase(); // İsmin ilk harfi
    });
  }

  // PROFİL DÜZENLEME PENCERESİ (YENİ EKLENDİ)
  void _profilDuzenleBottomSheet() {
    // Paneli açmadan önce kutuların içini mevcut bilgilerle dolduruyoruz
    _nameController.text = kullaniciAdi;
    _emailController.text = email;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Profili Düzenle",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Ad Soyad",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "E-posta",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                // API Çağrısı
                bool basarili = await ApiService().profilGuncelle(
                  _nameController.text,
                  _emailController.text,
                );

                if (basarili) {
                  // Başarılıysa hafızayı ve ekranı anında güncelle
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setString(
                    'kullanici_email',
                    _emailController.text,
                  );

                  setState(() {
                    kullaniciAdi = _nameController.text;
                    email = _emailController.text;
                    basHarfler = kullaniciAdi.isNotEmpty
                        ? kullaniciAdi.substring(0, 1).toUpperCase()
                        : "K";
                  });

                  if (!context.mounted) return;
                  Navigator.pop(context); // Paneli kapat
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Profil başarıyla güncellendi!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Güncelleme başarısız oldu!"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Değişiklikleri Kaydet",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ÇIKIŞ YAP UYARI PENCERESİ
  void _cikisYapUyariGoster(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout_rounded, color: Colors.red),
              SizedBox(width: 8),
              Text("Çıkış Yap"),
            ],
          ),
          content: const Text(
            "Hesabınızdan çıkış yapmak istediğinize emin misiniz?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                "İptal",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _kesinCikisYap(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Evet, Çıkış Yap"),
            ),
          ],
        );
      },
    );
  }

  // Asıl Çıkış Yapma Fonksiyonu
  Future<void> _kesinCikisYap(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('kullanici_email');

    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginRegisterScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Profil',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: Colors.blue),
            onPressed: () {
              // KALEME TIKLAYINCA PANELİ AÇIYORUZ
              _profilDuzenleBottomSheet();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- ÜST KISIM: KULLANICI BİLGİLERİ (DİNAMİK) ---
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      basHarfler,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kullaniciAdi,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Kayıtlı Üye',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- TERCİHLER BÖLÜMÜ ---
            _buildBolumBasligi('TERCİHLER'),
            _buildAyarSatiri(
              Icons.dark_mode_rounded,
              'Karanlık Mod',
              'Göz yorgunluğunu azaltın',
              Colors.grey[800]!,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Karanlık mod altyapısı hazırlanıyor, yakında eklenecek!",
                    ),
                  ),
                );
              },
            ),
            _buildAyarSatiri(
              Icons.language_rounded,
              'Dil',
              'Türkçe (Varsayılan)',
              Colors.blue,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Şimdilik sadece Türkçe desteklenmektedir."),
                  ),
                );
              },
            ),
            _buildAyarSatiri(
              Icons.notifications_active_rounded,
              'Bildirimler',
              'Anlık haber uyarıları',
              Colors.orange,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Bildirimler başarıyla açıldı."),
                  ),
                );
              },
            ),

            // --- HESAP BÖLÜMÜ ---
            _buildBolumBasligi('HESAP'),
            _buildAyarSatiri(
              Icons.bookmark_rounded,
              'Kaydedilenler',
              'Favori haberleriniz',
              Colors.green,
              () {
                // 2. İndeksteki Kaydedilenler sayfasına yönlendiriyoruz
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SavedNewsScreen(),
                  ),
                );
              },
            ),
            _buildAyarSatiri(
              Icons.history_rounded,
              'Okuma Geçmişi',
              'Son okuduklarınız',
              Colors.grey,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Okuma geçmişi yakında eklenecek!"),
                  ),
                );
              },
            ),

            // --- DESTEK BÖLÜMÜ ---
            _buildBolumBasligi('DESTEK'),
            _buildAyarSatiri(
              Icons.info_rounded,
              'Hakkımızda',
              'Uygulama hakkında bilgi',
              Colors.blue,
              () {
                // ŞIK BİR HAKKIMIZDA PENCERESİ AÇILIR
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue),
                        SizedBox(width: 8),
                        Text("Hakkımızda"),
                      ],
                    ),
                    content: const Text(
                      "Haber Mozaik v1.0.0\n\nEn güncel ve güvenilir haberleri, yapay zeka destekli filtreleme ile anında size ulaştırmak için Rana tarafından geliştirildi.\n\n© 2026 Tüm Hakları Saklıdır.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Kapat"),
                      ),
                    ],
                  ),
                );
              },
            ),
            _buildAyarSatiri(
              Icons.help_outline_rounded,
              'Yardım Merkezi',
              'Sıkça sorulan sorular',
              Colors.blue,
              () {
                // ALTTAN AÇILAN SIKÇA SORULAN SORULAR MENÜSÜ
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        const Text(
                          "Yardım Merkezi",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        const ExpansionTile(
                          title: Text(
                            "Nasıl haber kaydederim?",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text(
                                "Haberin üstüne tıkladığınızda sağ üst köşede çıkan 'Yer İmi' butonuna basarak haberi kaydedilenler listenize ekleyebilirsiniz.",
                              ),
                            ),
                          ],
                        ),
                        const ExpansionTile(
                          title: Text(
                            "Karanlık Mod nasıl açılır?",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text(
                                "Profil sekmesindeki 'Tercihler' menüsünden karanlık veya aydınlık modu seçebilirsiniz.",
                              ),
                            ),
                          ],
                        ),
                        const ExpansionTile(
                          title: Text(
                            "İsmimi nasıl değiştiririm?",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text(
                                "Profil ekranının sağ üst köşesindeki kalem ikonuna tıklayarak adınızı ve e-postanızı güncelleyebilirsiniz.",
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Anladım"),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // --- ÇIKIŞ YAP BUTONU ---
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton.icon(
                onPressed: () {
                  _cikisYapUyariGoster(context);
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                label: const Text(
                  'Çıkış Yap',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            // --- VERSİYON BİLGİSİ ---
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  'HaberAkışı v1.0.0',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBolumBasligi(String baslik) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 8),
      child: Text(
        baslik,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // ESKİ HALİNİ BUNUNLA DEĞİŞTİR:
  Widget _buildAyarSatiri(
    IconData ikon,
    String baslik,
    String altBaslik,
    Color renk,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: renk.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(ikon, color: renk, size: 22),
      ),
      title: Text(
        baslik,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(
        altBaslik,
        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap, // ARTIK BUTONLAR TEPKİ VERECEK
    );
  }
}
