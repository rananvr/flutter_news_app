import 'package:flutter/material.dart';
import '../models/news_model.dart';
import '../services/api_service.dart';

class CommentSheet extends StatefulWidget {
  final News haber;

  const CommentSheet({super.key, required this.haber});

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final TextEditingController _yorumController = TextEditingController();
  final ApiService _apiService = ApiService();
  final FocusNode _yorumFocusNode = FocusNode();

  List<dynamic> _yorumlar = [];
  bool _isLoading = true;
  bool _isSending = false;

  int? _duzenlenenYorumId;

  @override
  void initState() {
    super.initState();
    _yorumlariYukle();
  }

  @override
  void dispose() {
    _yorumController.dispose();
    _yorumFocusNode.dispose();
    super.dispose();
  }

  Future<void> _yorumlariYukle() async {
    setState(() => _isLoading = true);
    final gelenYorumlar = await _apiService.yorumlariGetir(widget.haber.id);
    setState(() {
      _yorumlar = gelenYorumlar;
      _isLoading = false;
    });
  }

  Future<void> _yorumuGonder() async {
    if (_yorumController.text.trim().isEmpty) return;

    setState(() => _isSending = true);

    bool basarili = false;
    if (_duzenlenenYorumId != null) {
      basarili = await _apiService.yorumDuzenle(
        _duzenlenenYorumId!,
        _yorumController.text.trim(),
      );
    } else {
      basarili = await _apiService.yorumYap(
        widget.haber.id,
        _yorumController.text.trim(),
      );
    }

    setState(() => _isSending = false);

    if (basarili) {
      _yorumController.clear();
      _duzenlenenYorumId = null;
      FocusScope.of(context).unfocus(); // İşlem bitince klavyeyi kapat
      _yorumlariYukle();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yorum başarıyla kaydedildi.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('İşlem başarısız oldu. Giriş yaptığınızdan emin olun.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _yorumSil(int commentId) async {
    bool basarili = await _apiService.yorumSil(commentId);
    if (basarili) {
      _yorumlariYukle();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yorum silindi.'),
          backgroundColor: Colors.grey,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silinemedi. Bu yorum size ait olmayabilir.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _yorumDuzenleModunaGec(int commentId, String mevcutMetin) {
    setState(() {
      _duzenlenenYorumId = commentId;
      _yorumController.text = mevcutMetin;
      FocusScope.of(
        context,
      ).requestFocus(_yorumFocusNode); // Düzenlemeye basınca klavyeyi aç
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Yorumlar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 32),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _yorumlar.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          // Buton silindi, sadece metin kaldı!
                          Text(
                            'Bu habere henüz yorum yapılmamış.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _yorumlar.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 24),
                      itemBuilder: (context, index) {
                        final yorum = _yorumlar[index];
                        final commentId = yorum['id'] ?? 0;
                        final content = yorum['content'] ?? '';
                        final author =
                            yorum['authorName'] ??
                            yorum['userName'] ??
                            'Kullanıcı';

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.blue[50],
                              child: Text(
                                author.toString().substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    author,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    content,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                color: Colors.grey,
                                size: 20,
                              ),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _yorumDuzenleModunaGec(commentId, content);
                                } else if (value == 'delete') {
                                  _yorumSil(commentId);
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Düzenle'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    'Sil',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _yorumController,
                      focusNode: _yorumFocusNode,
                      // autofocus sildik, klavye sadece kutuya dokunulunca açılacak
                      decoration: InputDecoration(
                        hintText: _duzenlenenYorumId != null
                            ? 'Yorumunu düzenle...'
                            : 'Yorumunu yaz...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _isSending
                      ? const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        )
                      : CircleAvatar(
                          backgroundColor: Colors.blue,
                          radius: 22,
                          child: IconButton(
                            icon: Icon(
                              _duzenlenenYorumId != null
                                  ? Icons.check_rounded
                                  : Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: _yorumuGonder,
                          ),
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
