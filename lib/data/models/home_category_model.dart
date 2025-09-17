import 'package:flutter/foundation.dart';

class HomeCategoryModel {
  final bool? success;
  final String? message;
  final List<Category>? data;
  HomeCategoryModel({this.success, this.message, this.data});

  factory HomeCategoryModel.fromJson(Map<String, dynamic> json) {
    return HomeCategoryModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class Category {
  final int? categoryId;
  final String? categoryName;
  final String? status;
  final int? parentId;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  Category({
    this.categoryId,
    this.categoryName,
    this.status,
    this.parentId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['categoryId'] as int?,
      categoryName: json['categoryName'] as String?,
      status: json['status'] as String?,
      parentId: json['parentId'] as int?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      deletedAt: json['deletedAt'] as String?,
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
