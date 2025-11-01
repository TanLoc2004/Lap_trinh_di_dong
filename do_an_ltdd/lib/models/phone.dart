class Phone {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String description;
  final int stock;
  final String category;
  final double rating;
  final DateTime? createdAt;

  Phone({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.description = '',
    this.stock = 0,
    this.category = '',
    this.rating = 0.0,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'stock': stock,
      'category': category,
      'rating': rating,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  factory Phone.fromMap(Map<String, dynamic> map, String id) {
    return Phone(
      id: id,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
      stock: (map['stock'] ?? 0),
      category: map['category'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : null,
    );
  }
}
