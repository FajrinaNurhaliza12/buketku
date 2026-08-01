import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/checkout_model.dart';
import '../models/order_model.dart';

class OrderService {
  // FIREBASE
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // CREATE ORDER
  Future<String> createOrder({
    required CheckoutModel checkoutData,
    required String paymentProofUrl,
    required String paymentProofPublicId,
  }) async {
    // USER
    final User? firebaseUser =
        _auth.currentUser;

    if (firebaseUser == null) {
      throw StateError(
        'USER_NOT_LOGGED_IN',
      );
    }

    final String userId =
        firebaseUser.uid;

    // VALIDASI CHECKOUT
    if (!checkoutData.isValid) {
      throw StateError(
        'INVALID_CHECKOUT_DATA',
      );
    }

    if (checkoutData.items.isEmpty) {
      throw StateError(
        'EMPTY_ORDER_ITEMS',
      );
    }

    if (paymentProofUrl.trim().isEmpty ||
        paymentProofPublicId.trim().isEmpty) {
      throw StateError(
        'PAYMENT_PROOF_REQUIRED',
      );
    }

    // VALIDASI TOTAL CHECKOUT
    int calculatedQuantity = 0;
    int calculatedTotal = 0;

    for (final item in checkoutData.items) {
      if (item.quantity <= 0) {
        throw StateError(
          'INVALID_ITEM_QUANTITY',
        );
      }

      calculatedQuantity +=
          item.quantity;

      calculatedTotal +=
          item.price * item.quantity;
    }

    if (calculatedQuantity !=
        checkoutData.totalQuantity) {
      throw StateError(
        'INVALID_TOTAL_QUANTITY',
      );
    }

    if (calculatedTotal !=
        checkoutData.totalPrice) {
      throw StateError(
        'INVALID_TOTAL_PRICE',
      );
    }

    // ORDER DOCUMENT
    final DocumentReference<
            Map<String, dynamic>>
        orderReference =
        _firestore
            .collection('orders')
            .doc();

    // TRANSACTION
    await _firestore.runTransaction(
      (
        Transaction transaction,
      ) async {
        final List<OrderItemModel>
            orderItems =
            <OrderItemModel>[];

        /*
         * Menyimpan referensi produk dan stok terbaru.
         * Semua produk dibaca terlebih dahulu sebelum
         * transaction melakukan penulisan.
         */
        final Map<
                DocumentReference<
                    Map<String, dynamic>>,
                int>
            stockUpdates =
            <DocumentReference<
                    Map<String, dynamic>>,
                int>{};

        int latestTotalPrice = 0;
        int latestTotalQuantity = 0;

        // 1. BACA DAN VALIDASI SEMUA PRODUK
        for (final cartItem
            in checkoutData.items) {
          final DocumentReference<
                  Map<String, dynamic>>
              productReference =
              _firestore
                  .collection('products')
                  .doc(
                    cartItem.productId,
                  );

          final DocumentSnapshot<
                  Map<String, dynamic>>
              productSnapshot =
              await transaction.get(
            productReference,
          );

          // PRODUK TIDAK DITEMUKAN
          if (!productSnapshot.exists) {
            throw StateError(
              'PRODUCT_NOT_FOUND:${cartItem.name}',
            );
          }

          final Map<String, dynamic>?
              productData =
              productSnapshot.data();

          if (productData == null) {
            throw StateError(
              'PRODUCT_DATA_EMPTY:${cartItem.name}',
            );
          }

          // PRODUK TERSEDIA
          final bool isAvailable =
              productData['isAvailable']
                      as bool? ??
                  false;

          if (!isAvailable) {
            throw StateError(
              'PRODUCT_NOT_AVAILABLE:${cartItem.name}',
            );
          }

          // CEK STOK TERBARU
          final int currentStock =
              (productData['stock'] as num?)
                      ?.toInt() ??
                  0;

          if (currentStock <
              cartItem.quantity) {
            throw StateError(
              'INSUFFICIENT_STOCK:'
              '${cartItem.name}:'
              '$currentStock',
            );
          }

          final int newStock =
              currentStock -
                  cartItem.quantity;

          // CEK HARGA TERBARU
          final int currentPrice =
              (productData['price'] as num?)
                      ?.toInt() ??
                  0;

          if (currentPrice !=
              cartItem.price) {
            throw StateError(
              'PRICE_CHANGED:'
              '${cartItem.name}:'
              '$currentPrice',
            );
          }

          // DATA ITEM PESANAN
          final int subtotal =
              currentPrice *
                  cartItem.quantity;

          latestTotalQuantity +=
              cartItem.quantity;

          latestTotalPrice +=
              subtotal;

          orderItems.add(
            OrderItemModel(
              productId:
                  cartItem.productId,
              name:
                  cartItem.name,
              imageUrl:
                  cartItem.imageUrl,
              price:
                  currentPrice,
              quantity:
                  cartItem.quantity,
              subtotal:
                  subtotal,
            ),
          );

          stockUpdates[productReference] =
              newStock;
        }

        // 2. VALIDASI TOTAL TERBARU
        if (latestTotalQuantity !=
            checkoutData.totalQuantity) {
          throw StateError(
            'TOTAL_QUANTITY_CHANGED',
          );
        }

        if (latestTotalPrice !=
            checkoutData.totalPrice) {
          throw StateError(
            'TOTAL_PRICE_CHANGED',
          );
        }

        // 3. BUILD ORDER
        final OrderModel order =
            OrderModel(
          id:
              orderReference.id,
          userId:
              userId,
          recipientName:
              checkoutData.recipientName,
          phone:
              checkoutData.phone,
          address:
              checkoutData.address,
          addressNote:
              checkoutData.addressNote,
          latitude:
              checkoutData.latitude!,
          longitude:
              checkoutData.longitude!,
          items:
              orderItems,
          totalQuantity:
              latestTotalQuantity,
          totalPrice:
              latestTotalPrice,
          paymentMethod:
              'transfer_manual',
          paymentProofUrl:
              paymentProofUrl,
          paymentProofPublicId:
              paymentProofPublicId,
          paymentStatus:
              'proof_uploaded',
          orderStatus:
              'processing',
        );

        // 4. SIMPAN ORDER
        transaction.set(
          orderReference,
          order.toMap(),
        );

        // 5. KURANGI STOK PRODUK
        for (final MapEntry<
                DocumentReference<
                    Map<String, dynamic>>,
                int>
            stockUpdate
            in stockUpdates.entries) {
          final int newStock =
              stockUpdate.value;

          transaction.update(
            stockUpdate.key,
            <String, dynamic>{
              'stock':
                  newStock,

              /*
               * Jika stok mencapai 0, produk otomatis
               * menjadi tidak tersedia.
               */
              'isAvailable':
                  newStock > 0,

              'updatedAt':
                  FieldValue.serverTimestamp(),
            },
          );
        }

        // 6. HAPUS ITEM KERANJANG
        for (final item
            in checkoutData.items) {
          final DocumentReference<
                  Map<String, dynamic>>
              cartItemReference =
              _firestore
                  .collection('carts')
                  .doc(userId)
                  .collection('items')
                  .doc(
                    item.productId,
                  );

          transaction.delete(
            cartItemReference,
          );
        }
      },
    );

    return orderReference.id;
  }

  // USER ORDERS
  Stream<List<OrderModel>>
      watchUserOrders() {
    final User? user =
        _auth.currentUser;

    if (user == null) {
      return Stream.value(
        <OrderModel>[],
      );
    }

    return _firestore
        .collection('orders')
        .where(
          'userId',
          isEqualTo: user.uid,
        )
        .snapshots()
        .map(
      (
        QuerySnapshot<
                Map<String, dynamic>>
            snapshot,
      ) {
        final List<OrderModel> orders =
            snapshot.docs.map(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            return OrderModel.fromMap(
              document.id,
              document.data(),
            );
          },
        ).toList();

        orders.sort(
          (
            OrderModel first,
            OrderModel second,
          ) {
            final DateTime? firstDate =
                first.createdAt;

            final DateTime? secondDate =
                second.createdAt;

            if (firstDate == null &&
                secondDate == null) {
              return 0;
            }

            if (firstDate == null) {
              return 1;
            }

            if (secondDate == null) {
              return -1;
            }

            return secondDate.compareTo(
              firstDate,
            );
          },
        );

        return orders;
      },
    );
  }

  // GET ORDER BY ID
  Future<OrderModel?> getOrderById(
    String orderId,
  ) async {
    final DocumentSnapshot<
            Map<String, dynamic>>
        document =
        await _firestore
            .collection('orders')
            .doc(orderId)
            .get();

    if (!document.exists) {
      return null;
    }

    final Map<String, dynamic>? data =
        document.data();

    if (data == null) {
      return null;
    }

    return OrderModel.fromMap(
      document.id,
      data,
    );
  }

  // ADMIN - WATCH ALL ORDERS
  Stream<List<OrderModel>>
      watchAllOrders() {
    return _firestore
        .collection('orders')
        .snapshots()
        .map(
      (
        QuerySnapshot<
                Map<String, dynamic>>
            snapshot,
      ) {
        final List<OrderModel> orders =
            snapshot.docs.map(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            return OrderModel.fromMap(
              document.id,
              document.data(),
            );
          },
        ).toList();

        orders.sort(
          (
            OrderModel first,
            OrderModel second,
          ) {
            final DateTime? firstDate =
                first.createdAt;

            final DateTime? secondDate =
                second.createdAt;

            if (firstDate == null &&
                secondDate == null) {
              return 0;
            }

            if (firstDate == null) {
              return 1;
            }

            if (secondDate == null) {
              return -1;
            }

            return secondDate.compareTo(
              firstDate,
            );
          },
        );

        return orders;
      },
    );
  }

  // ADMIN - UPDATE PAYMENT STATUS
  Future<void> updatePaymentStatus({
    required String orderId,
    required String paymentStatus,
  }) async {
    await _firestore
        .collection('orders')
        .doc(orderId)
        .update(
      <String, dynamic>{
        'paymentStatus':
            paymentStatus,
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );
  }

  // ADMIN - UPDATE ORDER STATUS
  Future<void> updateOrderStatus({
    required String orderId,
    required String orderStatus,
  }) async {
    await _firestore
        .collection('orders')
        .doc(orderId)
        .update(
      <String, dynamic>{
        'orderStatus':
            orderStatus,
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );
  }
}