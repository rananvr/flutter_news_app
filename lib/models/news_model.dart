class News {
  final int id;
  final String title;
  final String content;
  final String imageUrl;
  final String
  categoryName; // Backend'den gelen kategori adını tutacağımız yeni alan

  News({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.categoryName,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] ?? json['Id'] ?? 0,
      title: json['title'] ?? json['Title'] ?? '',
      content: json['content'] ?? json['Content'] ?? '',
      imageUrl: json['imageUrl'] ?? json['ImageUrl'] ?? json['imageurl'] ?? '',
      // JSON'daki büyük/küçük harf ihtimallerine karşı güvenli çekim:
      categoryName: json['categoryName'] ?? json['CategoryName'] ?? 'Genel',
    );
  }

  // YENİ EKLENEN METOT: Haberi tekrar JSON formatına (metne) çevirir ki hafızaya yazabilelim.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'imageUrl': imageUrl,
      'categoryName': categoryName,
    };
  }
}
