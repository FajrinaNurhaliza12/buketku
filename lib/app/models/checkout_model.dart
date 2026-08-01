import 'cart_item_model.dart';

class CheckoutModel {
  final String recipientName;
  final String phone;
  final String address;
  final String addressNote;

  final double? latitude;
  final double? longitude;

  final List<CartItemModel> items;

  final int totalQuantity;
  final int totalPrice;

  CheckoutModel({
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.addressNote,
    required this.latitude,
    required this.longitude,
    required this.items,
    required this.totalQuantity,
    required this.totalPrice,
  });

  // CEK LOKASI
  bool get hasLocation {
    return latitude != null && longitude != null;
  }

  // CEK DATA PENERIMA
  bool get hasRecipientData {
    return recipientName.trim().isNotEmpty &&
        phone.trim().isNotEmpty;
  }

  // CEK ALAMAT
  bool get hasAddress {
    return address.trim().isNotEmpty;
  }

  // VALID CHECKOUT
  bool get isValid {
    return hasRecipientData &&
        hasAddress &&
        hasLocation &&
        items.isNotEmpty &&
        totalQuantity > 0 &&
        totalPrice > 0;
  }

  // COPY WITH
  CheckoutModel copyWith({
    String? recipientName,
    String? phone,
    String? address,
    String? addressNote,
    double? latitude,
    double? longitude,
    List<CartItemModel>? items,
    int? totalQuantity,
    int? totalPrice,
  }) {
    return CheckoutModel(
      recipientName:
          recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      addressNote:
          addressNote ?? this.addressNote,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      items: items ?? this.items,
      totalQuantity:
          totalQuantity ?? this.totalQuantity,
      totalPrice:
          totalPrice ?? this.totalPrice,
    );
  }
}