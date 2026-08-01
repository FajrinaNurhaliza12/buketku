import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  AdminService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _firebaseAuth =
            firebaseAuth ?? FirebaseAuth.instance;

  // FIREBASE
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  // TOTAL PRODUCTS
  Stream<int> watchTotalProducts() {
    return _firestore
        .collection('products')
        .snapshots()
        .map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        return snapshot.docs.length;
      },
    );
  }

  // TOTAL ORDERS
  Stream<int> watchTotalOrders() {
    return _firestore
        .collection('orders')
        .snapshots()
        .map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        return snapshot.docs.length;
      },
    );
  }

  // TOTAL PROCESSING ORDERS
  Stream<int>
      watchTotalProcessingOrders() {
    return _firestore
        .collection('orders')
        .snapshots()
        .map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        return snapshot.docs.where(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            final String orderStatus =
                document
                        .data()['orderStatus']
                        ?.toString()
                        .trim()
                        .toLowerCase() ??
                    '';

            return orderStatus ==
                    'processing' ||
                orderStatus ==
                    'processed';
          },
        ).length;
      },
    );
  }

  // TOTAL CUSTOMERS
  Stream<int> watchTotalCustomers() {
    return _firestore
        .collection('users')
        .snapshots()
        .map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        return snapshot.docs.where(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            final String role =
                document
                        .data()['role']
                        ?.toString()
                        .trim()
                        .toLowerCase() ??
                    '';

            return role == 'customer';
          },
        ).length;
      },
    );
  }

  // TOTAL UPLOADABLE CATEGORIES
  Stream<int>
      watchTotalUploadableCategories() {
    return _firestore
        .collection('categories')
        .snapshots()
        .map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        return snapshot.docs.where(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            final Map<String, dynamic>
                data =
                document.data();

            final bool isActive =
                data['isActive']
                        as bool? ??
                    false;

            final bool
                allowProductUpload =
                data['allowProductUpload']
                        as bool? ??
                    false;

            return isActive &&
                allowProductUpload;
          },
        ).length;
      },
    );
  }

  // CHECK ADMIN
  Future<bool> isCurrentUserAdmin() async {
    final User? firebaseUser =
        _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      return false;
    }

    final DocumentSnapshot<
            Map<String, dynamic>>
        userSnapshot =
        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

    if (!userSnapshot.exists) {
      return false;
    }

    final String role =
        userSnapshot
                .data()?['role']
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';

    return role == 'admin';
  }
}