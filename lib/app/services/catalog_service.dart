import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';

class CatalogService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // SEMUA KATEGORI AKTIF UNTUK PELANGGAN
  Stream<List<CategoryModel>> watchCategories() {
    return _firestore
        .collection('categories')
        .snapshots()
        .map(
      (snapshot) {
        final List<CategoryModel> categories =
            snapshot.docs
                .map(
                  (doc) => CategoryModel.fromMap(
                    doc.id,
                    doc.data(),
                  ),
                )
                .where(
                  (category) => category.isActive,
                )
                .toList();

        categories.sort(
          (a, b) => a.order.compareTo(
            b.order,
          ),
        );

        return categories;
      },
    );
  }

  // KATEGORI YANG BOLEH DIPAKAI ADMIN UNTUK PRODUK
  Stream<List<CategoryModel>>
      watchUploadableCategories() {
    return _firestore
        .collection('categories')
        .snapshots()
        .map(
      (snapshot) {
        final List<CategoryModel> categories =
            snapshot.docs
                .map(
                  (doc) => CategoryModel.fromMap(
                    doc.id,
                    doc.data(),
                  ),
                )
                .where(
                  (category) =>
                      category.isActive &&
                      category.allowProductUpload,
                )
                .toList();

        categories.sort(
          (a, b) => a.order.compareTo(
            b.order,
          ),
        );

        return categories;
      },
    );
  }

  // VALIDASI KATEGORI SEBELUM PRODUK DI-UPLOAD
  Future<CategoryModel?>
      getUploadableCategoryById(
    String categoryId,
  ) async {
    if (categoryId.trim().isEmpty) {
      return null;
    }

    final DocumentSnapshot<
        Map<String, dynamic>> document =
        await _firestore
            .collection('categories')
            .doc(categoryId.trim())
            .get();

    if (!document.exists) {
      return null;
    }

    final Map<String, dynamic>? data =
        document.data();

    if (data == null) {
      return null;
    }

    final CategoryModel category =
        CategoryModel.fromMap(
      document.id,
      data,
    );

    if (!category.isActive ||
        !category.allowProductUpload) {
      return null;
    }

    return category;
  }

  // SEMUA PRODUK UNTUK PELANGGAN
  Stream<List<ProductModel>> watchProducts() {
    return _firestore
        .collection('products')
        .snapshots()
        .map(
      (snapshot) {
        final List<ProductModel> products =
            snapshot.docs
                .map(
                  (doc) => ProductModel.fromMap(
                    doc.id,
                    doc.data(),
                  ),
                )
                .where(
                  (product) =>
                      product.isAvailable &&
                      product.stock > 0,
                )
                .toList();

        return products;
      },
    );
  }

  // PRODUK BERDASARKAN KATEGORI
  Stream<List<ProductModel>>
      watchProductsByCategory(
    String categoryId,
  ) {
    return _firestore
        .collection('products')
        .where(
          'categoryId',
          isEqualTo: categoryId,
        )
        .snapshots()
        .map(
      (snapshot) {
        final List<ProductModel> products =
            snapshot.docs
                .map(
                  (doc) => ProductModel.fromMap(
                    doc.id,
                    doc.data(),
                  ),
                )
                .where(
                  (product) =>
                      product.isAvailable &&
                      product.stock > 0,
                )
                .toList();

        return products;
      },
    );
  }

  // PRODUK POPULER
  Stream<List<ProductModel>>
      watchPopularProducts() {
    return _firestore
        .collection('products')
        .where(
          'isPopular',
          isEqualTo: true,
        )
        .snapshots()
        .map(
      (snapshot) {
        final List<ProductModel> products =
            snapshot.docs
                .map(
                  (doc) => ProductModel.fromMap(
                    doc.id,
                    doc.data(),
                  ),
                )
                .where(
                  (product) =>
                      product.isAvailable &&
                      product.stock > 0,
                )
                .toList();

        return products;
      },
    );
  }

  // AMBIL SATU PRODUK
  Future<ProductModel?> getProductById(
    String productId,
  ) async {
    if (productId.trim().isEmpty) {
      return null;
    }

    final DocumentSnapshot<
        Map<String, dynamic>> document =
        await _firestore
            .collection('products')
            .doc(productId.trim())
            .get();

    if (!document.exists) {
      return null;
    }

    final Map<String, dynamic>? data =
        document.data();

    if (data == null) {
      return null;
    }

    return ProductModel.fromMap(
      document.id,
      data,
    );
  }
}