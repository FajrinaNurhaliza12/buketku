import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/admin_order_model.dart';
import '../models/order_model.dart';

class AdminOrdersService {
  AdminOrdersService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _firebaseAuth =
            firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  CollectionReference<Map<String, dynamic>>
      get _ordersCollection {
    return _firestore.collection(
      'orders',
    );
  }

  CollectionReference<Map<String, dynamic>>
      get _usersCollection {
    return _firestore.collection(
      'users',
    );
  }

  // WATCH ALL ORDERS
  Stream<List<AdminOrderModel>>
      watchAllOrders() {
    return _ordersCollection
        .snapshots()
        .asyncMap(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) async {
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

        final Set<String> userIds =
            orders
                .map(
                  (OrderModel order) =>
                      order.userId.trim(),
                )
                .where(
                  (String userId) =>
                      userId.isNotEmpty,
                )
                .toSet();

        final Map<String,
                Map<String, dynamic>>
            usersById =
            <String, Map<String, dynamic>>{};

        await Future.wait(
          userIds.map(
            (String userId) async {
              final DocumentSnapshot<
                      Map<String, dynamic>>
                  userDocument =
                  await _usersCollection
                      .doc(userId)
                      .get();

              final Map<String, dynamic>?
                  userData =
                  userDocument.data();

              if (userData != null) {
                usersById[userId] =
                    userData;
              }
            },
          ),
        );

        final List<AdminOrderModel>
            adminOrders =
            orders.map(
          (OrderModel order) {
            final Map<String, dynamic>
                userData =
                usersById[order.userId] ??
                    <String, dynamic>{};

            return AdminOrderModel(
              order: order,
              customerName:
                  userData['name']
                          ?.toString()
                          .trim() ??
                      '',
              customerEmail:
                  userData['email']
                          ?.toString()
                          .trim() ??
                      '',
              customerPhone:
                  userData['phone']
                          ?.toString()
                          .trim() ??
                      '',
            );
          },
        ).toList();

        adminOrders.sort(
          (
            AdminOrderModel first,
            AdminOrderModel second,
          ) {
            final DateTime firstDate =
                first.order.createdAt ??
                    DateTime
                        .fromMillisecondsSinceEpoch(
                      0,
                    );

            final DateTime secondDate =
                second.order.createdAt ??
                    DateTime
                        .fromMillisecondsSinceEpoch(
                      0,
                    );

            return secondDate.compareTo(
              firstDate,
            );
          },
        );

        return adminOrders;
      },
    );
  }

  // MARK AS SHIPPED
  Future<void> markAsShipped(
    String orderId,
  ) async {
    await _requireAdmin();

    await _updateStatus(
      orderId: orderId,
      expectedStatuses: const [
        'processing',
        'processed',
      ],
      newStatus: 'shipped',
    );
  }

  // MARK AS COMPLETED
  Future<void> markAsCompleted(
    String orderId,
  ) async {
    await _requireAdmin();

    await _updateStatus(
      orderId: orderId,
      expectedStatuses: const [
        'shipped',
      ],
      newStatus: 'completed',
    );
  }

  // UPDATE STATUS TRANSACTION
  Future<void> _updateStatus({
    required String orderId,
    required List<String> expectedStatuses,
    required String newStatus,
  }) async {
    final String cleanOrderId =
        orderId.trim();

    if (cleanOrderId.isEmpty) {
      throw StateError(
        'ID pesanan tidak tersedia.',
      );
    }

    final DocumentReference<
            Map<String, dynamic>>
        orderReference =
        _ordersCollection.doc(
      cleanOrderId,
    );

    await _firestore.runTransaction(
      (
        Transaction transaction,
      ) async {
        final DocumentSnapshot<
                Map<String, dynamic>>
            orderDocument =
            await transaction.get(
          orderReference,
        );

        if (!orderDocument.exists) {
          throw StateError(
            'Pesanan tidak ditemukan.',
          );
        }

        final Map<String, dynamic>?
            orderData =
            orderDocument.data();

        final String currentStatus =
            orderData?['orderStatus']
                    ?.toString()
                    .trim()
                    .toLowerCase() ??
                '';

        if (!expectedStatuses.contains(
          currentStatus,
        )) {
          throw StateError(
            'Status pesanan sudah berubah. Muat ulang data terlebih dahulu.',
          );
        }

        transaction.update(
          orderReference,
          <String, dynamic>{
            'orderStatus':
                newStatus,
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      },
    );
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
        userDocument =
        await _usersCollection
            .doc(firebaseUser.uid)
            .get();

    if (!userDocument.exists) {
      throw StateError(
        'Profil admin tidak ditemukan.',
      );
    }

    final String role =
        userDocument
                .data()?['role']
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