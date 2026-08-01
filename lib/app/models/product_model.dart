import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String categoryId;
  final String description;
  final int price;
  final int stock;
  final String imageUrl;
  final String imagePublicId;
  final bool isAvailable;
  final bool isPopular;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrl,
    required this.imagePublicId,
    required this.isAvailable,
    required this.isPopular,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductModel.fromMap(
    String documentId,
    Map<String, dynamic> data,
  ) {
    return ProductModel(
      id: documentId,
      name: data['name'] ?? '',
      categoryId: data['categoryId'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toInt(),
      stock: (data['stock'] ?? 0).toInt(),
      imageUrl: data['imageUrl'] ?? '',
      imagePublicId: data['imagePublicId'] ?? '',
      isAvailable: data['isAvailable'] ?? false,
      isPopular: data['isPopular'] ?? false,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'categoryId': categoryId,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'imagePublicId': imagePublicId,
      'isAvailable': isAvailable,
      'isPopular': isPopular,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}