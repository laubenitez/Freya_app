class FreyaProduct {
  final int id;
  final String title;
  final String description;
  final double price;
  final String brand;
  final String thumbnail;
  final double rating;
  final String category;

  FreyaProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.brand,
    required this.thumbnail,
    required this.rating,
    required this.category,
  });

  factory FreyaProduct.fromJson(Map<String, dynamic> json) {
    return FreyaProduct(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      brand: json['brand']?.toString() ?? 'Freya',
      thumbnail: json['thumbnail']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      category: json['category']?.toString() ?? 'labial',
    );
  }

  String get formattedPrice {
    final amount = (price * 1000).round();
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '\$${buffer.toString()}';
  }
}

class FreyaPillar {
  final String number;
  final String title;
  final String description;

  FreyaPillar({
    required this.number,
    required this.title,
    required this.description,
  });

  factory FreyaPillar.fromJson(Map<String, dynamic> json) {
    return FreyaPillar(
      number: json['number']?.toString() ?? '01',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

class DeckTheme {
  final String id;
  final String name;
  final int cardBackColor;
  final int boardColor;
  final int suitPrimaryColor;
  final int suitSecondaryColor;

  DeckTheme({
    required this.id,
    required this.name,
    required this.cardBackColor,
    required this.boardColor,
    required this.suitPrimaryColor,
    required this.suitSecondaryColor,
  });

  factory DeckTheme.fromJson(Map<String, dynamic> json) {
    return DeckTheme(
      id: json['id']?.toString() ?? 'rouge-classic',
      name: json['name']?.toString() ?? 'Rouge Clásico',
      cardBackColor: _hexToInt(json['cardBackHex']?.toString(), 0xFF9E1B24),
      boardColor: _hexToInt(json['boardHex']?.toString(), 0xFFF5EFE6),
      suitPrimaryColor: _hexToInt(json['suitPrimaryHex']?.toString(), 0xFF9E1B24),
      suitSecondaryColor:
          _hexToInt(json['suitSecondaryHex']?.toString(), 0xFF2B181A),
    );
  }

  static int _hexToInt(String? hex, int fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return int.tryParse('FF$clean', radix: 16) ?? fallback;
    }
    return fallback;
  }
}