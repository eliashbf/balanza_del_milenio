import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:balanza_del_milenio/card_data.dart';

// Descarga el HTML de la página de búsqueda de Troll and Toad
Future<String?> downloadSearchHtml(String searchTerm) async {
  if (searchTerm.trim().isEmpty) return null;

  final url = Uri.https('www.trollandtoad.com', '/category.php', {
    'selected-cat': '4736',
    'search-words': searchTerm,
  });

  final headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
  };

  try {
    final response = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      return null;
    }
  } catch (e) {
    return null;
  }
}

// Extrae los datos de las cartas del HTML proporcionado
List<CardData> extractCardsData(String htmlContent) {
  final List<CardData> results = [];
  final document = html_parser.parse(htmlContent);
  const baseUrl = "https://www.trollandtoad.com";

  final products = document.querySelectorAll('div.product-col');

  for (final product in products) {
    try {
      final infoTag = product.querySelector('a.card-text');
      final fullText = infoTag?.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      final parts = fullText?.split(' - ');

      String? price;
      final priceCandidates = product.querySelectorAll(
        '.buying-options-container .col-2.text-center.p-1',
      );
      for (final priceCandidate in priceCandidates) {
        if (priceCandidate.text.trim().startsWith('\$')) {
          price = priceCandidate.text.trim();
          break;
        }
      }

      final imageUrl =
          product.querySelector('img.productImage')?.attributes['data-src'];
      final productName =
          product
              .querySelector('div.prod-cat a')
              ?.text
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
      final relativeLink = infoTag?.attributes['href'];
      final fullLink = relativeLink != null ? '$baseUrl$relativeLink' : null;

      if (parts?.length == 3 && price != null) {
        results.add(
          CardData(
            name: parts![0].trim(),
            code: parts[1].trim(),
            edition: parts[2].trim(),
            price: price,
            image: imageUrl,
            product: productName,
            link: fullLink,
          ),
        );
      }
    } catch (_) {
      continue;
    }
  }
  return results;
}
