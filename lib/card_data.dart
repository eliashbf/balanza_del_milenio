import 'dart:convert';

class CardData {
  final String name;
  final String code;
  final String edition;
  final String price;
  final String? image;
  final String? product;
  final String? link;

  CardData({
    required this.name,
    required this.code,
    required this.edition,
    required this.price,
    this.image,
    this.product,
    this.link,
  });

  @override
  String toString() {
    return jsonEncode({
      'name': name,
      'code': code,
      'edition': edition,
      'price': price,
      'image': image,
      'product': product,
      'link': link,
    });
  }
}
