import 'package:cloud_firestore/cloud_firestore.dart';

class CartItemModel {
  final String id;
  final String productId;
  final String name;
  final int price;
  final int quantity;
  final int stock;
  final String imageUrl;
  final String categoryId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.stock,
    required this.imageUrl,
    required this.categoryId,
    this.createdAt,
    this.updatedAt,
  });

  // SUBTOTAL
  int get subtotal {
    return price * quantity;
  }

  // FROM FIRESTORE
  factory CartItemModel.fromMap(
    String documentId,
    Map<String, dynamic> data,
  ) {
    return CartItemModel(
      id: documentId,
      productId: data['productId'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toInt(),
      quantity: (data['quantity'] ?? 1).toInt(),
      stock: (data['stock'] ?? 0).toInt(),
      imageUrl: data['imageUrl'] ?? '',
      categoryId: data['categoryId'] ?? '',
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // TO FIRESTORE
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'stock': stock,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // COPY WITH
  CartItemModel copyWith({
    String? id,
    String? productId,
    String? name,
    int? price,
    int? quantity,
    int? stock,
    String? imageUrl,
    String? categoryId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}