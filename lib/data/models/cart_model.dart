/// Main cart response
class CartResponse {
  final bool success;
  final String message;
  final List<CartItem> data;

  CartResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? "",
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => CartItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

/// Single item in the cart
class CartItem {
  final int id;
  final int productId;
  final int userId;
  final int quantity;
  final String createdAt;
  final String updatedAt;
  final dynamic deletedAt;
  final ProductSummary product;

  CartItem({
    required this.id,
    required this.productId,
    required this.userId,
    required this.quantity,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.product,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? 0,
      productId: json['productId'] ?? 0,
      userId: json['userId'] ?? 0,
      quantity: json['quantity'] ?? 0,
      createdAt: json['createdAt'] ?? "",
      updatedAt: json['updatedAt'] ?? "",
      deletedAt: json['deletedAt'],
      product: ProductSummary.fromJson(json['product'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'userId': userId,
      'quantity': quantity,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
      'product': product.toJson(),
    };
  }
}

/// Product details inside a cart item
class ProductSummary {
  final int id;
  final String name;
  final String description;
  final String price;
  final String currency;
  final int stockQuantity;
  final bool isSubscriberOnly;
  final int priorityRank;
  final String imageUrl;
  final String status;
  final int categoryId;
  final int brandId;
  final String createdAt;
  final String updatedAt;
  final dynamic deletedAt;

  ProductSummary({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.stockQuantity,
    required this.isSubscriberOnly,
    required this.priorityRank,
    required this.imageUrl,
    required this.status,
    required this.categoryId,
    required this.brandId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    return ProductSummary(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      description: json['description'] ?? "",
      price: json['price'] ?? "0",
      currency: json['currency'] ?? "",
      stockQuantity: json['stockQuantity'] ?? 0,
      isSubscriberOnly: json['isSubscriberOnly'] ?? false,
      priorityRank: json['priorityRank'] ?? 0,
      imageUrl: json['imageUrl'] ?? "",
      status: json['status'] ?? "",
      categoryId: json['categoryId'] ?? 0,
      brandId: json['brandId'] ?? 0,
      createdAt: json['createdAt'] ?? "",
      updatedAt: json['updatedAt'] ?? "",
      deletedAt: json['deletedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'currency': currency,
      'stockQuantity': stockQuantity,
      'isSubscriberOnly': isSubscriberOnly,
      'priorityRank': priorityRank,
      'imageUrl': imageUrl,
      'status': status,
      'categoryId': categoryId,
      'brandId': brandId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
    };
  }
}
