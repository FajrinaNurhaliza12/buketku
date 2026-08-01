import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../models/cart_item_model.dart';
import '../../../models/product_model.dart';
import '../../../routes/app_pages.dart';

class CartController extends GetxController {
  // FIREBASE
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final SessionController session =
      Get.find<SessionController>();

  // DATA
  final RxList<CartItemModel> cartItems =
      <CartItemModel>[].obs;

  final RxBool isLoading =
      true.obs;

  final RxString errorMessage =
      ''.obs;

  final RxString processingProductId =
      ''.obs;

  // SUBSCRIPTIONS
  StreamSubscription<User?>?
      _authenticationSubscription;

  StreamSubscription<
          QuerySnapshot<Map<String, dynamic>>>?
      _cartSubscription;

  String? _activeUserId;

  // INIT
  @override
  void onInit() {
    super.onInit();

    // Listener ini otomatis dipanggil saat:
    // - aplikasi pertama dibuka;
    // - customer login;
    // - customer logout;
    // - akun berganti;
    // - admin login.
    _authenticationSubscription =
        _auth.authStateChanges().listen(
      (User? user) {
        _switchCartUser(
          user?.uid,
        );
      },
      onError: (Object error) {
        debugPrint(
          'Cart auth state error: $error',
        );

        _switchCartUser(
          null,
        );
      },
    );
  }

  // USER
  String? get currentUserId {
    return _auth.currentUser?.uid;
  }

  bool get isLoggedIn {
    return _auth.currentUser != null;
  }

  // FIRESTORE PATH
  CollectionReference<Map<String, dynamic>>
      _cartItemsReference(
    String userId,
  ) {
    return _firestore
        .collection(
          FirestoreCollections.carts,
        )
        .doc(userId)
        .collection(
          FirestoreCollections.cartItems,
        );
  }

  // SWITCH CART USER
  Future<void> _switchCartUser(
    String? userId,
  ) async {
    // Hindari memasang listener berulang untuk UID yang sama.
    if (_activeUserId == userId &&
        _cartSubscription != null) {
      return;
    }

    await _cartSubscription?.cancel();

    _cartSubscription = null;
    _activeUserId = userId;

    cartItems.clear();
    errorMessage.value = '';

    if (userId == null) {
      isLoading.value = false;
      return;
    }

    isLoading.value = true;

    _cartSubscription =
        _cartItemsReference(userId)
            .snapshots()
            .listen(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        final List<CartItemModel> data =
            snapshot.docs.map(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            return CartItemModel.fromMap(
              document.id,
              document.data(),
            );
          },
        ).toList();

        data.sort(
          (
            CartItemModel first,
            CartItemModel second,
          ) {
            final DateTime firstDate =
                first.createdAt ??
                    DateTime
                        .fromMillisecondsSinceEpoch(
                      0,
                    );

            final DateTime secondDate =
                second.createdAt ??
                    DateTime
                        .fromMillisecondsSinceEpoch(
                      0,
                    );

            return firstDate.compareTo(
              secondDate,
            );
          },
        );

        cartItems.assignAll(
          data,
        );

        errorMessage.value = '';
        isLoading.value = false;
      },
      onError: (Object error) {
        debugPrint(
          'Gagal membaca keranjang: $error',
        );

        errorMessage.value =
            'Keranjang belum berhasil dimuat.';

        isLoading.value = false;
      },
    );
  }

  // ENSURE LISTENER
  Future<void> ensureCartListener() async {
    final String? userId =
        currentUserId;

    if (_activeUserId != userId ||
        _cartSubscription == null) {
      await _switchCartUser(
        userId,
      );
    }
  }

  // REFRESH
  Future<void> refreshCart() async {
    final String? userId =
        currentUserId;

    _activeUserId = null;

    await _switchCartUser(
      userId,
    );

    await Future<void>.delayed(
      const Duration(
        milliseconds: 350,
      ),
    );
  }

  // TOTAL
  int get totalProducts {
    return cartItems.length;
  }

  int get totalQuantity {
    return cartItems.fold<int>(
      0,
      (
        int total,
        CartItemModel item,
      ) {
        return total + item.quantity;
      },
    );
  }

  int get totalPrice {
    return cartItems.fold<int>(
      0,
      (
        int total,
        CartItemModel item,
      ) {
        return total + item.subtotal;
      },
    );
  }

  bool get isEmpty {
    return cartItems.isEmpty;
  }

  // PRODUCT IN CART
  bool containsProduct(
    String productId,
  ) {
    return cartItems.any(
      (CartItemModel item) {
        return item.productId ==
            productId;
      },
    );
  }

  int getProductQuantity(
    String productId,
  ) {
    for (final CartItemModel item
        in cartItems) {
      if (item.productId ==
          productId) {
        return item.quantity;
      }
    }

    return 0;
  }

  // ADD PRODUCT
  Future<bool> addProduct({
    required ProductModel product,
    int quantity = 1,
  }) async {
    final String? userId =
        currentUserId;

    if (userId == null) {
      session.requireAuthentication(
        action:
            'menambahkan produk ke keranjang',
      );

      return false;
    }

    await ensureCartListener();

    if (!product.isAvailable ||
        product.stock <= 0) {
      _showError(
        title:
            'Produk Tidak Tersedia',
        message:
            'Produk ini sedang tidak tersedia.',
      );

      return false;
    }

    if (quantity < 1) {
      _showError(
        title: 'Jumlah Tidak Valid',
        message:
            'Jumlah produk minimal satu.',
      );

      return false;
    }

    if (quantity > product.stock) {
      _showError(
        title:
            'Jumlah Melebihi Stok',
        message:
            'Stok ${product.name} hanya ${product.stock}.',
      );

      return false;
    }

    if (processingProductId.value
        .isNotEmpty) {
      return false;
    }

    processingProductId.value =
        product.id;

    try {
      final DocumentReference<
              Map<String, dynamic>>
          cartDocument =
          _cartItemsReference(userId)
              .doc(product.id);

      await _firestore.runTransaction(
        (
          Transaction transaction,
        ) async {
          final DocumentSnapshot<
                  Map<String, dynamic>>
              snapshot =
              await transaction.get(
            cartDocument,
          );

          if (snapshot.exists) {
            final Map<String, dynamic>
                existingData =
                snapshot.data() ??
                    <String, dynamic>{};

            final int oldQuantity =
                (existingData['quantity']
                            as num?)
                        ?.toInt() ??
                    0;

            final int newQuantity =
                oldQuantity + quantity;

            if (newQuantity >
                product.stock) {
              throw StateError(
                'STOCK_LIMIT',
              );
            }

            transaction.update(
              cartDocument,
              <String, dynamic>{
                'productId':
                    product.id,
                'name':
                    product.name,
                'price':
                    product.price,
                'quantity':
                    newQuantity,
                'stock':
                    product.stock,
                'imageUrl':
                    product.imageUrl,
                'categoryId':
                    product.categoryId,
                'updatedAt':
                    FieldValue
                        .serverTimestamp(),
              },
            );

            return;
          }

          transaction.set(
            cartDocument,
            <String, dynamic>{
              'productId':
                  product.id,
              'name':
                  product.name,
              'price':
                  product.price,
              'quantity':
                  quantity,
              'stock':
                  product.stock,
              'imageUrl':
                  product.imageUrl,
              'categoryId':
                  product.categoryId,
              'createdAt':
                  FieldValue
                      .serverTimestamp(),
              'updatedAt':
                  FieldValue
                      .serverTimestamp(),
            },
          );
        },
      );

      _showSuccess(
        title:
            'Masuk Keranjang',
        message:
            '${product.name} berhasil ditambahkan.',
      );

      return true;
    } on StateError catch (error) {
      if (error.message ==
          'STOCK_LIMIT') {
        _showError(
          title: 'Stok Maksimal',
          message:
              'Jumlah produk di keranjang sudah mencapai batas stok.',
        );

        return false;
      }

      debugPrint(
        'Cart state error: ${error.message}',
      );

      _showError(
        title: 'Gagal',
        message:
            error.message,
      );

      return false;
    } catch (error) {
      debugPrint(
        'Gagal menambah keranjang: $error',
      );

      _showError(
        title: 'Gagal',
        message:
            'Produk belum berhasil ditambahkan ke keranjang.',
      );

      return false;
    } finally {
      processingProductId.value = '';
    }
  }

  // INCREASE QUANTITY
  Future<void> increaseQuantity(
    CartItemModel item,
  ) async {
    final String? userId =
        currentUserId;

    if (userId == null) {
      return;
    }

    if (processingProductId.value
        .isNotEmpty) {
      return;
    }

    if (item.stock <= 0) {
      _showError(
        title: 'Stok Habis',
        message:
            '${item.name} sedang tidak tersedia.',
      );

      return;
    }

    if (item.quantity >=
        item.stock) {
      _showError(
        title: 'Stok Maksimal',
        message:
            'Jumlah ${item.name} tidak dapat melebihi stok ${item.stock}.',
      );

      return;
    }

    processingProductId.value =
        item.productId;

    try {
      await _cartItemsReference(
        userId,
      ).doc(item.id).update(
        <String, dynamic>{
          'quantity':
              item.quantity + 1,
          'updatedAt':
              FieldValue
                  .serverTimestamp(),
        },
      );
    } catch (error) {
      debugPrint(
        'Gagal menambah quantity: $error',
      );

      _showError(
        title: 'Gagal',
        message:
            'Jumlah produk belum berhasil ditambah.',
      );
    } finally {
      processingProductId.value = '';
    }
  }

  // DECREASE QUANTITY
  Future<void> decreaseQuantity(
    CartItemModel item,
  ) async {
    final String? userId =
        currentUserId;

    if (userId == null) {
      return;
    }

    if (processingProductId.value
        .isNotEmpty) {
      return;
    }

    if (item.quantity <= 1) {
      showDeleteConfirmation(
        item,
      );

      return;
    }

    processingProductId.value =
        item.productId;

    try {
      await _cartItemsReference(
        userId,
      ).doc(item.id).update(
        <String, dynamic>{
          'quantity':
              item.quantity - 1,
          'updatedAt':
              FieldValue
                  .serverTimestamp(),
        },
      );
    } catch (error) {
      debugPrint(
        'Gagal mengurangi quantity: $error',
      );

      _showError(
        title: 'Gagal',
        message:
            'Jumlah produk belum berhasil dikurangi.',
      );
    } finally {
      processingProductId.value = '';
    }
  }

  // DELETE CONFIRMATION
  void showDeleteConfirmation(
    CartItemModel item,
  ) {
    Get.dialog<void>(
      AlertDialog(
        backgroundColor: const Color(
          0xFFFBEFEF,
        ),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            24,
          ),
        ),
        title: const Text(
          'Hapus Produk?',
          style: TextStyle(
            color: Color(
              0xFF554652,
            ),
            fontWeight:
                FontWeight.w900,
          ),
        ),
        content: Text(
          '${item.name} akan dihapus dari keranjang.',
          style: const TextStyle(
            color: Color(
              0xFF806F7A,
            ),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'Batal',
            ),
          ),
          FilledButton(
            onPressed: () async {
              Get.back();

              await removeItem(
                item,
              );
            },
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFFB85C70,
              ),
            ),
            child: const Text(
              'Hapus',
            ),
          ),
        ],
      ),
    );
  }

  // REMOVE ITEM
  Future<void> removeItem(
    CartItemModel item,
  ) async {
    final String? userId =
        currentUserId;

    if (userId == null) {
      return;
    }

    if (processingProductId.value
        .isNotEmpty) {
      return;
    }

    processingProductId.value =
        item.productId;

    try {
      await _cartItemsReference(
        userId,
      ).doc(item.id).delete();

      _showSuccess(
        title: 'Produk Dihapus',
        message:
            '${item.name} dihapus dari keranjang.',
      );
    } catch (error) {
      debugPrint(
        'Gagal menghapus produk: $error',
      );

      _showError(
        title: 'Gagal',
        message:
            'Produk belum berhasil dihapus.',
      );
    } finally {
      processingProductId.value = '';
    }
  }

  // CLEAR CART CONFIRMATION
  void showClearCartConfirmation() {
    if (cartItems.isEmpty) {
      return;
    }

    Get.dialog<void>(
      AlertDialog(
        backgroundColor: const Color(
          0xFFFBEFEF,
        ),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            24,
          ),
        ),
        title: const Text(
          'Kosongkan Keranjang?',
          style: TextStyle(
            color: Color(
              0xFF554652,
            ),
            fontWeight:
                FontWeight.w900,
          ),
        ),
        content: const Text(
          'Semua produk di keranjang akan dihapus.',
          style: TextStyle(
            color: Color(
              0xFF806F7A,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'Batal',
            ),
          ),
          FilledButton(
            onPressed: () async {
              Get.back();

              await clearCart();
            },
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFFB85C70,
              ),
            ),
            child: const Text(
              'Kosongkan',
            ),
          ),
        ],
      ),
    );
  }

  // CLEAR CART
  Future<void> clearCart({
    bool showNotification = true,
  }) async {
    final String? userId =
        currentUserId;

    if (userId == null) {
      cartItems.clear();
      return;
    }

    try {
      final QuerySnapshot<
              Map<String, dynamic>>
          snapshot =
          await _cartItemsReference(
        userId,
      ).get();

      if (snapshot.docs.isEmpty) {
        cartItems.clear();
        return;
      }

      final WriteBatch batch =
          _firestore.batch();

      for (final QueryDocumentSnapshot<
              Map<String, dynamic>>
          document in snapshot.docs) {
        batch.delete(
          document.reference,
        );
      }

      await batch.commit();

      if (showNotification) {
        _showSuccess(
          title:
              'Keranjang Dikosongkan',
          message:
              'Semua produk berhasil dihapus.',
        );
      }
    } catch (error) {
      debugPrint(
        'Gagal mengosongkan cart: $error',
      );

      _showError(
        title: 'Gagal',
        message:
            'Keranjang belum berhasil dikosongkan.',
      );

      rethrow;
    }
  }

  // CHECKOUT
  void checkout() {
    if (cartItems.isEmpty) {
      _showError(
        title:
            'Keranjang Kosong',
        message:
            'Tambahkan produk terlebih dahulu.',
      );

      return;
    }

    final bool allowed =
        session.requireAuthentication(
      action:
          'melakukan checkout pesanan',
    );

    if (!allowed) {
      return;
    }

    Get.toNamed(
      Routes.CHECKOUT,
    );
  }

  // FORMAT RUPIAH
  String formatRupiah(
    int value,
  ) {
    final String formatted =
        value.toString().replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (Match match) {
        return '${match[1]}.';
      },
    );

    return 'Rp$formatted';
  }

  // NOTIFICATION
  void _showSuccess({
    required String title,
    required String message,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition:
          SnackPosition.TOP,
      margin: const EdgeInsets.all(
        16,
      ),
      backgroundColor:
          Colors.white,
      colorText: const Color(
        0xFF554652,
      ),
      icon: const Icon(
        Icons.check_circle_rounded,
        color: Color(
          0xFF5E8F73,
        ),
      ),
    );
  }

  void _showError({
    required String title,
    required String message,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition:
          SnackPosition.TOP,
      margin: const EdgeInsets.all(
        16,
      ),
      backgroundColor:
          const Color(
        0xFFFFE2E2,
      ),
      colorText: const Color(
        0xFF554652,
      ),
      icon: const Icon(
        Icons.error_outline_rounded,
        color: Color(
          0xFFB85C70,
        ),
      ),
    );
  }

  // DISPOSE
  @override
  void onClose() {
    _authenticationSubscription
        ?.cancel();

    _cartSubscription?.cancel();

    super.onClose();
  }
}