import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.addressNote,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String address;
  final String addressNote;

  final double latitude;
  final double longitude;

  final bool isDefault;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AddressModel.fromMap(
    String documentId,
    Map<String, dynamic> data,
  ) {
    return AddressModel(
      id: documentId,
      label: data['label']?.toString() ?? '',
      recipientName:
          data['recipientName']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      addressNote:
          data['addressNote']?.toString() ?? '',
      latitude:
          (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude:
          (data['longitude'] as num?)?.toDouble() ?? 0,
      isDefault: data['isDefault'] as bool? ?? false,
      createdAt: _timestampToDate(
        data['createdAt'],
      ),
      updatedAt: _timestampToDate(
        data['updatedAt'],
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'recipientName': recipientName,
      'phone': phone,
      'address': address,
      'addressNote': addressNote,
      'latitude': latitude,
      'longitude': longitude,
      'isDefault': isDefault,
    };
  }

  AddressModel copyWith({
    String? id,
    String? label,
    String? recipientName,
    String? phone,
    String? address,
    String? addressNote,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      recipientName:
          recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      addressNote:
          addressNote ?? this.addressNote,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _timestampToDate(
    dynamic value,
  ) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}