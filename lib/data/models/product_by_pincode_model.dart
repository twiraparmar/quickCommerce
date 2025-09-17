/// Main response when fetching products by selected subservice
class ProductListingResponse {
  final List<int> leafCategoryIds;
  final List<LeafCategory> leafCategories;
  final String pincode;
  final List<ProductItem> products;

  ProductListingResponse({
    required this.leafCategoryIds,
    required this.leafCategories,
    required this.pincode,
    required this.products,
  });

  factory ProductListingResponse.fromJson(Map<String, dynamic> json) {
    return ProductListingResponse(
      leafCategoryIds: (json['leafCategoryIds'] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList(),
      leafCategories: (json['leafCategories'] as List<dynamic>? ?? [])
          .map((e) => LeafCategory.fromJson(e))
          .toList(),
      pincode: json['pincode'] ?? "",
      products: (json['products'] as List<dynamic>? ?? [])
          .map((e) => ProductItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'leafCategoryIds': leafCategoryIds,
      'leafCategories': leafCategories.map((e) => e.toJson()).toList(),
      'pincode': pincode,
      'products': products.map((e) => e.toJson()).toList(),
    };
  }
}

/// Category information (like headphone, speaker etc.)
class LeafCategory {
  final int categoryId;
  final String categoryName;

  LeafCategory({
    required this.categoryId,
    required this.categoryName,
  });

  factory LeafCategory.fromJson(Map<String, dynamic> json) {
    return LeafCategory(
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
    };
  }
}

/// Single product item
class ProductItem {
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
  final BrandInfo? brand;
  final CategoryInfo? category;

  ProductItem({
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
    this.brand,
    this.category,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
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
      brand: json['brand'] != null ? BrandInfo.fromJson(json['brand']) : null,
      category: json['category'] != null
          ? CategoryInfo.fromJson(json['category'])
          : null,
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
      'brand': brand?.toJson(),
      'category': category?.toJson(),
    };
  }
}

/// Brand information (like Boat, Sony etc.)
class BrandInfo {
  final int id;
  final String name;
  final int priorityRank;
  final String createdAt;
  final String updatedAt;
  final dynamic deletedAt;

  BrandInfo({
    required this.id,
    required this.name,
    required this.priorityRank,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory BrandInfo.fromJson(Map<String, dynamic> json) {
    return BrandInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      priorityRank: json['priorityRank'] ?? 0,
      createdAt: json['createdAt'] ?? "",
      updatedAt: json['updatedAt'] ?? "",
      deletedAt: json['deletedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'priorityRank': priorityRank,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
    };
  }
}

/// Category information inside product
class CategoryInfo {
  final int categoryId;
  final String categoryName;
  final String status;
  final int parentId;
  final String createdAt;
  final String updatedAt;
  final dynamic deletedAt;

  CategoryInfo({
    required this.categoryId,
    required this.categoryName,
    required this.status,
    required this.parentId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? "",
      status: json['status'] ?? "",
      parentId: json['parentId'] ?? 0,
      createdAt: json['createdAt'] ?? "",
      updatedAt: json['updatedAt'] ?? "",
      deletedAt: json['deletedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'status': status,
      'parentId': parentId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
    };
  }
}
