import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.authProvider,
    required this.photoUrl,
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String authProvider;
  final String photoUrl;

  final Timestamp? createdAt;
  final Timestamp? updatedAt;
  final Timestamp? lastLoginAt;

  bool get isAdmin => role == 'admin';
  bool get isCustomer => role == 'customer';

  factory UserModel.fromMap(
    String documentId,
    Map<String, dynamic> map,
  ) {
    return UserModel(
      uid: documentId,
      name: (map['name'] as String?)?.trim() ?? '',
      email: (map['email'] as String?)?.trim() ?? '',
      phone: (map['phone'] as String?)?.trim() ?? '',
      role: (map['role'] as String?)?.trim() ?? 'customer',
      authProvider:
          (map['authProvider'] as String?)?.trim() ?? 'password',
      photoUrl: (map['photoUrl'] as String?)?.trim() ?? '',
      createdAt: map['createdAt'] as Timestamp?,
      updatedAt: map['updatedAt'] as Timestamp?,
      lastLoginAt: map['lastLoginAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'authProvider': authProvider,
      'photoUrl': photoUrl,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'lastLoginAt': lastLoginAt,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? authProvider,
    String? photoUrl,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    Timestamp? lastLoginAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      authProvider: authProvider ?? this.authProvider,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}