class Product {
  final String id, name, category, description, imageUrl;
  final int price, wholesalePrice, stock;
  final bool active;

  Product({
    required this.id, required this.name, required this.category,
    required this.description, required this.imageUrl,
    required this.price, required this.wholesalePrice,
    required this.stock, required this.active,
  });

  factory Product.fromMap(String id, Map<String, dynamic> m) => Product(
    id: id,
    name: m['name'] ?? '',
    category: m['category'] ?? '',
    description: m['description'] ?? '',
    imageUrl: m['imageUrl'] ?? '',
    price: (m['price'] ?? 0).toInt(),
    wholesalePrice: (m['wholesalePrice'] ?? 0).toInt(),
    stock: (m['stock'] ?? 0).toInt(),
    active: m['active'] ?? true,
  );

  int priceFor(bool isDealer) => isDealer ? wholesalePrice : price;
}