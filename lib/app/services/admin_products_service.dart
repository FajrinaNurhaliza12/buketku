import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product_model.dart';

class AdminProductsService {
  AdminProductsService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _firebaseAuth =
            firebaseAuth ?? FirebaseAuth.instance;

  // FIREBASE
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  // COLLECTIONS
  CollectionReference<Map<String, dynamic>>
      get _productsCollection {
    return _firestore.collection(
      'products',
    );
  }

  CollectionReference<Map<String, dynamic>>
      get _categoriesCollection {
    return _firestore.collection(
      'categories',
    );
  }

  CollectionReference<Map<String, dynamic>>
      get _usersCollection {
    return _firestore.collection(
      'users',
    );
  }

  // WATCH ALL PRODUCTS
  Stream<List<ProductModel>>
      watchAllProducts() {
    return _productsCollection.snapshots().map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        final List<ProductModel> products =
            snapshot.docs.map(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            return ProductModel.fromMap(
              document.id,
              document.data(),
            );
          },
        ).toList();

        products.sort(
          (
            ProductModel first,
            ProductModel second,
          ) {
            final DateTime? firstDate =
                first.updatedAt ??
                    first.createdAt;

            final DateTime? secondDate =
                second.updatedAt ??
                    second.createdAt;

            if (firstDate != null &&
                secondDate != null) {
              final int dateComparison =
                  secondDate.compareTo(
                firstDate,
              );

              if (dateComparison != 0) {
                return dateComparison;
              }
            }

            if (firstDate == null &&
                secondDate != null) {
              return 1;
            }

            if (firstDate != null &&
                secondDate == null) {
              return -1;
            }

            return first.name
                .toLowerCase()
                .compareTo(
                  second.name.toLowerCase(),
                );
          },
        );

        return products;
      },
    );
  }

  // CREATE PRODUCT
  Future<String> createProduct({
    required String name,
    required String categoryId,
    required String description,
    required int price,
    required int stock,
    required String imageUrl,
    required String imagePublicId,
    required bool isAvailable,
    required bool isPopular,
  }) async {
    await _requireAdmin();

    final String cleanName =
        name.trim();

    final String cleanCategoryId =
        categoryId.trim();

    final String cleanDescription =
        description.trim();

    final String cleanImageUrl =
        imageUrl.trim();

    final String cleanImagePublicId =
        imagePublicId.trim();

    _validateProductData(
      name: cleanName,
      categoryId: cleanCategoryId,
      description: cleanDescription,
      price: price,
      stock: stock,
      imageUrl: cleanImageUrl,
      imagePublicId:
          cleanImagePublicId,
    );

    await _requireUploadableCategory(
      cleanCategoryId,
    );

    final bool effectiveAvailability =
        stock > 0 && isAvailable;

    final DocumentReference<
            Map<String, dynamic>>
        productReference =
        _productsCollection.doc();

    await productReference.set(
      <String, dynamic>{
        'name':
            cleanName,
        'categoryId':
            cleanCategoryId,
        'description':
            cleanDescription,
        'price':
            price,
        'stock':
            stock,
        'imageUrl':
            cleanImageUrl,
        'imagePublicId':
            cleanImagePublicId,
        'isAvailable':
            effectiveAvailability,
        'isPopular':
            isPopular,
        'createdAt':
            FieldValue.serverTimestamp(),
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );

    return productReference.id;
  }

  // UPDATE PRODUCT
  Future<void> updateProduct({
    required String productId,
    required String name,
    required String categoryId,
    required String description,
    required int price,
    required int stock,
    required String imageUrl,
    required String imagePublicId,
    required bool isAvailable,
    required bool isPopular,
  }) async {
    await _requireAdmin();

    final String cleanProductId =
        productId.trim();

    final String cleanName =
        name.trim();

    final String cleanCategoryId =
        categoryId.trim();

    final String cleanDescription =
        description.trim();

    final String cleanImageUrl =
        imageUrl.trim();

    final String cleanImagePublicId =
        imagePublicId.trim();

    if (cleanProductId.isEmpty) {
      throw StateError(
        'ID produk tidak tersedia.',
      );
    }

    _validateProductData(
      name: cleanName,
      categoryId: cleanCategoryId,
      description: cleanDescription,
      price: price,
      stock: stock,
      imageUrl: cleanImageUrl,
      imagePublicId:
          cleanImagePublicId,
    );

    await _requireUploadableCategory(
      cleanCategoryId,
    );

    final DocumentReference<
            Map<String, dynamic>>
        productReference =
        _productsCollection.doc(
      cleanProductId,
    );

    final DocumentSnapshot<
            Map<String, dynamic>>
        productSnapshot =
        await productReference.get();

    if (!productSnapshot.exists) {
      throw StateError(
        'Produk tidak ditemukan.',
      );
    }

    final bool effectiveAvailability =
        stock > 0 && isAvailable;

    await productReference.update(
      <String, dynamic>{
        'name':
            cleanName,
        'categoryId':
            cleanCategoryId,
        'description':
            cleanDescription,
        'price':
            price,
        'stock':
            stock,
        'imageUrl':
            cleanImageUrl,
        'imagePublicId':
            cleanImagePublicId,
        'isAvailable':
            effectiveAvailability,
        'isPopular':
            isPopular,
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(
    String productId,
  ) async {
    await _requireAdmin();

    final String cleanProductId =
        productId.trim();

    if (cleanProductId.isEmpty) {
      throw StateError(
        'ID produk tidak tersedia.',
      );
    }

    final DocumentReference<
            Map<String, dynamic>>
        productReference =
        _productsCollection.doc(
      cleanProductId,
    );

    final DocumentSnapshot<
            Map<String, dynamic>>
        productSnapshot =
        await productReference.get();

    if (!productSnapshot.exists) {
      throw StateError(
        'Produk tidak ditemukan.',
      );
    }

    await productReference.delete();
  }

  // UPDATE AVAILABILITY
  Future<void> updateAvailability({
    required String productId,
    required bool isAvailable,
  }) async {
    await _requireAdmin();

    final String cleanProductId =
        productId.trim();

    if (cleanProductId.isEmpty) {
      throw StateError(
        'ID produk tidak tersedia.',
      );
    }

    final DocumentReference<
            Map<String, dynamic>>
        productReference =
        _productsCollection.doc(
      cleanProductId,
    );

    await _firestore.runTransaction(
      (
        Transaction transaction,
      ) async {
        final DocumentSnapshot<
                Map<String, dynamic>>
            productSnapshot =
            await transaction.get(
          productReference,
        );

        if (!productSnapshot.exists) {
          throw StateError(
            'Produk tidak ditemukan.',
          );
        }

        final Map<String, dynamic>?
            productData =
            productSnapshot.data();

        if (productData == null) {
          throw StateError(
            'Data produk tidak tersedia.',
          );
        }

        final int stock =
            (productData['stock'] as num?)
                    ?.toInt() ??
                0;

        if (isAvailable &&
            stock <= 0) {
          throw StateError(
            'Produk tidak dapat diaktifkan karena stok habis.',
          );
        }

        transaction.update(
          productReference,
          <String, dynamic>{
            'isAvailable':
                isAvailable,
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      },
    );
  }

  // UPDATE POPULARITY
  Future<void> updatePopularity({
    required String productId,
    required bool isPopular,
  }) async {
    await _requireAdmin();

    final String cleanProductId =
        productId.trim();

    if (cleanProductId.isEmpty) {
      throw StateError(
        'ID produk tidak tersedia.',
      );
    }

    final DocumentReference<
            Map<String, dynamic>>
        productReference =
        _productsCollection.doc(
      cleanProductId,
    );

    final DocumentSnapshot<
            Map<String, dynamic>>
        productSnapshot =
        await productReference.get();

    if (!productSnapshot.exists) {
      throw StateError(
        'Produk tidak ditemukan.',
      );
    }

    await productReference.update(
      <String, dynamic>{
        'isPopular':
            isPopular,
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );
  }

  // GET PRODUCT
  Future<ProductModel?> getProductById(
    String productId,
  ) async {
    final String cleanProductId =
        productId.trim();

    if (cleanProductId.isEmpty) {
      return null;
    }

    final DocumentSnapshot<
            Map<String, dynamic>>
        productSnapshot =
        await _productsCollection
            .doc(cleanProductId)
            .get();

    if (!productSnapshot.exists) {
      return null;
    }

    final Map<String, dynamic>?
        productData =
        productSnapshot.data();

    if (productData == null) {
      return null;
    }

    return ProductModel.fromMap(
      productSnapshot.id,
      productData,
    );
  }

  // VALIDATE PRODUCT DATA
  void _validateProductData({
    required String name,
    required String categoryId,
    required String description,
    required int price,
    required int stock,
    required String imageUrl,
    required String imagePublicId,
  }) {
    if (name.length < 3) {
      throw StateError(
        'Nama produk minimal 3 karakter.',
      );
    }

    if (categoryId.isEmpty) {
      throw StateError(
        'Kategori produk wajib dipilih.',
      );
    }

    if (description.length < 10) {
      throw StateError(
        'Deskripsi produk minimal 10 karakter.',
      );
    }

    if (price <= 0) {
      throw StateError(
        'Harga produk harus lebih dari nol.',
      );
    }

    if (stock < 0) {
      throw StateError(
        'Stok produk tidak valid.',
      );
    }

    if (imageUrl.isEmpty ||
        imagePublicId.isEmpty) {
      throw StateError(
        'Gambar produk belum tersedia.',
      );
    }
  }

  // REQUIRE UPLOADABLE CATEGORY
  Future<void> _requireUploadableCategory(
    String categoryId,
  ) async {
    final DocumentSnapshot<
            Map<String, dynamic>>
        categorySnapshot =
        await _categoriesCollection
            .doc(categoryId)
            .get();

    if (!categorySnapshot.exists) {
      throw StateError(
        'Kategori produk tidak ditemukan.',
      );
    }

    final Map<String, dynamic>?
        categoryData =
        categorySnapshot.data();

    if (categoryData == null) {
      throw StateError(
        'Data kategori tidak tersedia.',
      );
    }

    final bool isActive =
        categoryData['isActive']
                as bool? ??
            false;

    final bool allowProductUpload =
        categoryData[
                    'allowProductUpload']
                as bool? ??
            false;

    if (!isActive ||
        !allowProductUpload) {
      throw StateError(
        'Kategori tidak aktif atau tidak menerima produk.',
      );
    }
  }

  // REQUIRE ADMIN
  Future<void> _requireAdmin() async {
    final User? firebaseUser =
        _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      throw StateError(
        'Sesi admin tidak ditemukan.',
      );
    }

    final DocumentSnapshot<
            Map<String, dynamic>>
        userSnapshot =
        await _usersCollection
            .doc(firebaseUser.uid)
            .get();

    if (!userSnapshot.exists) {
      throw StateError(
        'Profil admin tidak ditemukan.',
      );
    }

    final Map<String, dynamic>?
        userData =
        userSnapshot.data();

    final String role =
        userData?['role']
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';

    if (role != 'admin') {
      throw StateError(
        'Akun tidak memiliki akses admin.',
      );
    }
  }
}