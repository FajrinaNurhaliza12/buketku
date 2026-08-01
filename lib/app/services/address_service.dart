import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/firestore_collections.dart';
import '../models/address_model.dart';

class AddressService {
  AddressService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String _requireUserId() {
    final String? userId =
        _auth.currentUser?.uid;

    if (userId == null ||
        userId.trim().isEmpty) {
      throw StateError(
        'USER_NOT_LOGGED_IN',
      );
    }

    return userId;
  }

  CollectionReference<Map<String, dynamic>>
      _addressCollection(
    String userId,
  ) {
    return _firestore
        .collection(
          FirestoreCollections.users,
        )
        .doc(userId)
        .collection(
          FirestoreCollections.addresses,
        );
  }

  // LIST ALAMAT REALTIME
  Stream<List<AddressModel>> watchAddresses() {
    final String userId =
        _requireUserId();

    return _addressCollection(userId)
        .snapshots()
        .map(
      (
        QuerySnapshot<Map<String, dynamic>>
            snapshot,
      ) {
        final List<AddressModel> addresses =
            snapshot.docs.map(
          (
            QueryDocumentSnapshot<
                    Map<String, dynamic>>
                document,
          ) {
            return AddressModel.fromMap(
              document.id,
              document.data(),
            );
          },
        ).toList();

        addresses.sort(
          (
            AddressModel first,
            AddressModel second,
          ) {
            if (first.isDefault &&
                !second.isDefault) {
              return -1;
            }

            if (!first.isDefault &&
                second.isDefault) {
              return 1;
            }

            final DateTime firstDate =
                first.updatedAt ??
                    first.createdAt ??
                    DateTime
                        .fromMillisecondsSinceEpoch(
                      0,
                    );

            final DateTime secondDate =
                second.updatedAt ??
                    second.createdAt ??
                    DateTime
                        .fromMillisecondsSinceEpoch(
                      0,
                    );

            return secondDate.compareTo(
              firstDate,
            );
          },
        );

        return addresses;
      },
    );
  }

  // ALAMAT UTAMA
  Future<AddressModel?> getPreferredAddress() async {
    final String userId =
        _requireUserId();

    final QuerySnapshot<
            Map<String, dynamic>>
        snapshot =
        await _addressCollection(userId)
            .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    final List<AddressModel> addresses =
        snapshot.docs.map(
      (
        QueryDocumentSnapshot<
                Map<String, dynamic>>
            document,
      ) {
        return AddressModel.fromMap(
          document.id,
          document.data(),
        );
      },
    ).toList();

    for (final AddressModel address
        in addresses) {
      if (address.isDefault) {
        return address;
      }
    }

    return addresses.first;
  }

  // TAMBAH ALAMAT
  Future<String> createAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String address,
    required String addressNote,
    required double latitude,
    required double longitude,
    required bool isDefault,
  }) async {
    final String userId =
        _requireUserId();

    final CollectionReference<
            Map<String, dynamic>>
        collection =
        _addressCollection(userId);

    final QuerySnapshot<
            Map<String, dynamic>>
        currentAddresses =
        await collection.get();

    final bool shouldBeDefault =
        isDefault ||
            currentAddresses.docs.isEmpty;

    final DocumentReference<
            Map<String, dynamic>>
        newDocument =
        collection.doc();

    final WriteBatch batch =
        _firestore.batch();

    if (shouldBeDefault) {
      for (final QueryDocumentSnapshot<
              Map<String, dynamic>>
          document
          in currentAddresses.docs) {
        batch.update(
          document.reference,
          {
            'isDefault': false,
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      }
    }

    batch.set(
      newDocument,
      {
        'label': label.trim(),
        'recipientName':
            recipientName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'addressNote':
            addressNote.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'isDefault': shouldBeDefault,
        'createdAt':
            FieldValue.serverTimestamp(),
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();

    return newDocument.id;
  }

  // UBAH ALAMAT
  Future<void> updateAddress({
    required String addressId,
    required String label,
    required String recipientName,
    required String phone,
    required String address,
    required String addressNote,
    required double latitude,
    required double longitude,
    required bool isDefault,
  }) async {
    final String userId =
        _requireUserId();

    final CollectionReference<
            Map<String, dynamic>>
        collection =
        _addressCollection(userId);

    final DocumentReference<
            Map<String, dynamic>>
        targetDocument =
        collection.doc(addressId);

    final DocumentSnapshot<
            Map<String, dynamic>>
        currentDocument =
        await targetDocument.get();

    if (!currentDocument.exists) {
      throw StateError(
        'ADDRESS_NOT_FOUND',
      );
    }

    final WriteBatch batch =
        _firestore.batch();

    if (isDefault) {
      final QuerySnapshot<
              Map<String, dynamic>>
          addresses =
          await collection.get();

      for (final QueryDocumentSnapshot<
              Map<String, dynamic>>
          document in addresses.docs) {
        if (document.id ==
            addressId) {
          continue;
        }

        batch.update(
          document.reference,
          {
            'isDefault': false,
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      }
    }

    batch.update(
      targetDocument,
      {
        'label': label.trim(),
        'recipientName':
            recipientName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'addressNote':
            addressNote.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'isDefault': isDefault,
        'updatedAt':
            FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();
  }

  // JADIKAN ALAMAT UTAMA
  Future<void> setDefaultAddress(
    String addressId,
  ) async {
    final String userId =
        _requireUserId();

    final CollectionReference<
            Map<String, dynamic>>
        collection =
        _addressCollection(userId);

    final QuerySnapshot<
            Map<String, dynamic>>
        addresses =
        await collection.get();

    final WriteBatch batch =
        _firestore.batch();

    bool addressFound = false;

    for (final QueryDocumentSnapshot<
            Map<String, dynamic>>
        document in addresses.docs) {
      final bool isTarget =
          document.id == addressId;

      if (isTarget) {
        addressFound = true;
      }

      batch.update(
        document.reference,
        {
          'isDefault': isTarget,
          'updatedAt':
              FieldValue.serverTimestamp(),
        },
      );
    }

    if (!addressFound) {
      throw StateError(
        'ADDRESS_NOT_FOUND',
      );
    }

    await batch.commit();
  }

  // HAPUS ALAMAT
  Future<void> deleteAddress(
    AddressModel address,
  ) async {
    final String userId =
        _requireUserId();

    final CollectionReference<
            Map<String, dynamic>>
        collection =
        _addressCollection(userId);

    final QuerySnapshot<
            Map<String, dynamic>>
        addresses =
        await collection.get();

    final WriteBatch batch =
        _firestore.batch();

    batch.delete(
      collection.doc(address.id),
    );

    if (address.isDefault) {
      final List<
              QueryDocumentSnapshot<
                  Map<String, dynamic>>>
          remainingAddresses =
          addresses.docs.where(
        (
          QueryDocumentSnapshot<
                  Map<String, dynamic>>
              document,
        ) {
          return document.id !=
              address.id;
        },
      ).toList();

      if (remainingAddresses.isNotEmpty) {
        batch.update(
          remainingAddresses.first.reference,
          {
            'isDefault': true,
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      }
    }

    await batch.commit();
  }
}