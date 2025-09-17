// models/product_model.dart
import 'package:hive/hive.dart';
part 'product_model.g.dart';

@HiveType(typeId: 0) // Unique typeId for this model
class Product {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String price;

  @HiveField(3)
  final String imageUrl;

  @HiveField(4)
  int quantity;

  @HiveField(5)
  final String? originalPrice;

  @HiveField(6)
  final String? discount;

  @HiveField(7)
  final String? timeRemaining;

  @HiveField(8)
  final String? category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
    this.originalPrice,
    this.discount,
    this.timeRemaining,
    this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'originalPrice': originalPrice,
      'discount': discount,
      'timeRemaining': timeRemaining,
      'category': category,
      'imageUrl': imageUrl,
      'quantity': quantity,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      originalPrice: map['originalPrice'],
      discount: map['discount'],
      timeRemaining: map['timeRemaining'],
      category: map['category'],
      imageUrl: map['imageUrl'],
      quantity: map['quantity'] ?? 1,
    );
  }

  // Optional: Add a copyWith method for easier updates
  Product copyWith({
    String? id,
    String? name,
    String? price,
    String? imageUrl,
    int? quantity,
    String? originalPrice,
    String? discount,
    String? timeRemaining,
    String? category,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
      originalPrice: originalPrice ?? this.originalPrice,
      discount: discount ?? this.discount,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      category: category ?? this.category,
    );
  }
}