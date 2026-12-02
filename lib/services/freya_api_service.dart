import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/freya_models.dart';

class FreyaApiService {
  static String baseUrl = 'https://freya-ten-coral.vercel.app/';

  static Future<dynamic> fetchHomeData() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/home-data'))
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final rawProducts = (data['products'] ?? []) as List;
        final rawPillars = (data['pillars'] ?? []) as List;

        final products = rawProducts
            .map((e) => FreyaProduct.fromJson(e as Map<String, dynamic>))
            .toList();
        final pillars = rawPillars
            .map((e) => FreyaPillar.fromJson(e as Map<String, dynamic>))
            .toList();

        return {
          'online': true,
          'products': products,
          'pillars': pillars,
        };
      }
    } catch (_) {}

    return {
      'online': false,
      'products': _fallbackProducts(),
      'pillars': _fallbackPillars(),
    };
  }

  static Future<dynamic> fetchDeckThemes() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/solitaire'))
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final rawList = (data['deckThemes'] ?? []) as List;
        final list = rawList
            .map((e) => DeckTheme.fromJson(e as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) return list;
      }
    } catch (_) {}

    return [
      DeckTheme(
        id: 'rouge-classic',
        name: 'Rouge Clásico',
        cardBackColor: 0xFF9E1B24,
        boardColor: 0xFFF5EFE6,
        suitPrimaryColor: 0xFF9E1B24,
        suitSecondaryColor: 0xFF2B181A,
      ),
      DeckTheme(
        id: 'vino-velvet',
        name: 'Vino Mate',
        cardBackColor: 0xFF5C1322,
        boardColor: 0xFFEFE6DA,
        suitPrimaryColor: 0xFFC9414C,
        suitSecondaryColor: 0xFF1F1214,
      ),
    ];
  }

  static Future<dynamic> submitScore({
    required String player,
    required int moves,
    required int seconds,
    required String deckTheme,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/solitaire'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'player': player,
              'moves': moves,
              'seconds': seconds,
              'deckTheme': deckTheme,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static List<FreyaPillar> _fallbackPillars() => [
        FreyaPillar(
          number: '01',
          title: 'Pigmentos vivos',
          description:
              'Tonos pensados para adaptarse a la luz del día o de la noche.',
        ),
        FreyaPillar(
          number: '02',
          title: 'Texturas que cuidan',
          description:
              'Acabados satinados, mates suaves y brillos cómodos y ligeros.',
        ),
        FreyaPillar(
          number: '03',
          title: 'Libre de reglas',
          description:
              'Combina labiales y rubores a tu gusto cuando tú quieras.',
        ),
      ];

  static List<FreyaProduct> _fallbackProducts() => [
        FreyaProduct(
          id: 1,
          title: 'Base Fluida Segunda Piel',
          description: 'Cobertura modulable con acabado satinado natural.',
          price: 150.000,
          brand: 'Freya',
          thumbnail: '/products/base.png',
          rating: 4.8,
          category: 'base',
        ),
        FreyaProduct(
          id: 4,
          title: 'Gloss Espejo Rubí',
          description: 'Brillo labial confortable con efecto jugoso.',
          price: 65.800,
          brand: 'Freya',
          thumbnail: '/products/gloss.png',
          rating: 4.8,
          category: 'gloss',
        ),
        FreyaProduct(
          id: 6,
          title: 'Paleta Ritual de Color',
          description: 'Tonos versátiles de alta adherencia y fácil difuminado.',
          price: 350.000,
          brand: 'Freya',
          thumbnail: '/products/paleta.png',
          rating: 4.9,
          category: 'paleta',
        ),
        FreyaProduct(
          id: 8,
          title: 'Labial Vino Terciopelo',
          description: 'Matiz vino profundo con sensación suave y confortable.',
          price: 95.700,
          brand: 'Freya',
          thumbnail: '/products/labial.png',
          rating: 4.9,
          category: 'labial',
        ),
      ];
}