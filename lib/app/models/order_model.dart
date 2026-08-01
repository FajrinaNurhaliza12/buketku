import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;

  final int price;
  final int quantity;
  final int subtotal;

  OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });
  
  // FROM MAP
  factory OrderItemModel.fromMap(
    Map<String, dynamic> data,
  ) {
    return OrderItemModel(
      productId:
          data['productId']?.toString() ?? '',
      name:
          data['name']?.toString() ?? '',
      imageUrl:
          data['imageUrl']?.toString() ?? '',
      price:
          (data['price'] ?? 0).toInt(),
      quantity:
          (data['quantity'] ?? 0).toInt(),
      subtotal:
          (data['subtotal'] ?? 0).toInt(),
    );
  }

  // TO MAP
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}

// ORDER MODEL
class OrderModel {
  final String id;

  // USER
  final String userId;

  // RECIPIENT
  final String recipientName;
  final String phone;

  // ADDRESS
  final String address;
  final String addressNote;

  final double latitude;
  final double longitude;

  // ITEMS
  final List<OrderItemModel> items;

  final int totalQuantity;
  final int totalPrice;

  // PAYMENT
  final String paymentMethod;

  final String paymentProofUrl;
  final String paymentProofPublicId;

  final String paymentStatus;

  // ORDER STATUS
  final String orderStatus;

  // DATE
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.addressNote,
    required this.latitude,
    required this.longitude,
    required this.items,
    required this.totalQuantity,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentProofUrl,
    required this.paymentProofPublicId,
    required this.paymentStatus,
    required this.orderStatus,
    this.createdAt,
    this.updatedAt,
  });

  // FROM FIRESTORE
  factory OrderModel.fromMap(
    String documentId,
    Map<String, dynamic> data,
  ) {
    final List<dynamic> rawItems =
        data['items'] is List
            ? data['items'] as List<dynamic>
            : <dynamic>[];

    final List<OrderItemModel> orderItems =
        rawItems
            .whereType<Map>()
            .map(
              (item) => OrderItemModel.fromMap(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList();

    return OrderModel(
      id: documentId,

      userId:
          data['userId']?.toString() ?? '',

      recipientName:
          data['recipientName']?.toString() ?? '',

      phone:
          data['phone']?.toString() ?? '',

      address:
          data['address']?.toString() ?? '',

      addressNote:
          data['addressNote']?.toString() ?? '',

      latitude:
          (data['latitude'] ?? 0).toDouble(),

      longitude:
          (data['longitude'] ?? 0).toDouble(),

      items: orderItems,

      totalQuantity:
          (data['totalQuantity'] ?? 0).toInt(),

      totalPrice:
          (data['totalPrice'] ?? 0).toInt(),

      paymentMethod:
          data['paymentMethod']?.toString() ??
              'transfer_manual',

      paymentProofUrl:
          data['paymentProofUrl']?.toString() ?? '',

      paymentProofPublicId:
          data['paymentProofPublicId']
                  ?.toString() ??
              '',

      paymentStatus:
          data['paymentStatus']?.toString() ??
              'waiting_verification',

      orderStatus:
          data['orderStatus']?.toString() ??
              'waiting_confirmation',

      createdAt:
          data['createdAt'] is Timestamp
              ? (data['createdAt'] as Timestamp)
                  .toDate()
              : null,

      updatedAt:
          data['updatedAt'] is Timestamp
              ? (data['updatedAt'] as Timestamp)
                  .toDate()
              : null,
    );
  }

  // TO FIRESTORE
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,

      'recipientName':
          recipientName,

      'phone':
          phone,

      'address':
          address,

      'addressNote':
          addressNote,

      'latitude':
          latitude,

      'longitude':
          longitude,

      'items':
          items
              .map(
                (item) => item.toMap(),
              )
              .toList(),

      'totalQuantity':
          totalQuantity,

      'totalPrice':
          totalPrice,

      'paymentMethod':
          paymentMethod,

      'paymentProofUrl':
          paymentProofUrl,

      'paymentProofPublicId':
          paymentProofPublicId,

      'paymentStatus':
          paymentStatus,

      'orderStatus':
          orderStatus,

      'createdAt':
          createdAt != null
              ? Timestamp.fromDate(
                  createdAt!,
                )
              : FieldValue.serverTimestamp(),

      'updatedAt':
          FieldValue.serverTimestamp(),
    };
  }

  // COPY WITH
  OrderModel copyWith({
    String? id,
    String? userId,
    String? recipientName,
    String? phone,
    String? address,
    String? addressNote,
    double? latitude,
    double? longitude,
    List<OrderItemModel>? items,
    int? totalQuantity,
    int? totalPrice,
    String? paymentMethod,
    String? paymentProofUrl,
    String? paymentProofPublicId,
    String? paymentStatus,
    String? orderStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id:
          id ?? this.id,

      userId:
          userId ?? this.userId,

      recipientName:
          recipientName ??
              this.recipientName,

      phone:
          phone ?? this.phone,

      address:
          address ?? this.address,

      addressNote:
          addressNote ??
              this.addressNote,

      latitude:
          latitude ?? this.latitude,

      longitude:
          longitude ?? this.longitude,

      items:
          items ?? this.items,

      totalQuantity:
          totalQuantity ??
              this.totalQuantity,

      totalPrice:
          totalPrice ??
              this.totalPrice,

      paymentMethod:
          paymentMethod ??
              this.paymentMethod,

      paymentProofUrl:
          paymentProofUrl ??
              this.paymentProofUrl,

      paymentProofPublicId:
          paymentProofPublicId ??
              this.paymentProofPublicId,

      paymentStatus:
          paymentStatus ??
              this.paymentStatus,

      orderStatus:
          orderStatus ??
              this.orderStatus,

      createdAt:
          createdAt ??
              this.createdAt,

      updatedAt:
          updatedAt ??
              this.updatedAt,
    );
  }
}