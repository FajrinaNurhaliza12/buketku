import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';

class AuthService extends GetxService {
  // FIREBASE
  final FirebaseAuth _firebaseAuth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn =
      GoogleSignIn.instance;

  // CLOUDINARY
  static const String _cloudinaryCloudName =
      'phrfjxys';

  static const String _cloudinaryUploadPreset =
      'buketku_profile';

  Future<void>? _googleInitializationFuture;

  // GETTER
  FirebaseAuth get firebaseAuth {
    return _firebaseAuth;
  }

  User? get currentFirebaseUser {
    return _firebaseAuth.currentUser;
  }

  Stream<User?> get authStateChanges {
    return _firebaseAuth.authStateChanges();
  }

  // GOOGLE INITIALIZATION
  Future<void> _ensureGoogleSignInInitialized() {
    return _googleInitializationFuture ??=
        _googleSignIn.initialize();
  }

  // REGISTER EMAIL/PASSWORD
  Future<UserCredential> registerWithEmail({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final String normalizedName =
        name.trim();

    final String normalizedPhone =
        phone.trim();

    final String normalizedEmail =
        email.trim().toLowerCase();

    UserCredential? credential;

    try {
      credential =
          await _firebaseAuth
              .createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );

      final User? firebaseUser =
          credential.user;

      if (firebaseUser == null) {
        throw StateError(
          'Firebase tidak mengembalikan data pengguna.',
        );
      }

      await firebaseUser.updateDisplayName(
        normalizedName,
      );

      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set({
        'uid': firebaseUser.uid,
        'name': normalizedName,
        'email': normalizedEmail,
        'phone': normalizedPhone,
        'role': 'customer',
        'authProvider': 'password',
        'photoUrl': '',
        'createdAt':
            FieldValue.serverTimestamp(),
        'updatedAt':
            FieldValue.serverTimestamp(),
        'lastLoginAt':
            FieldValue.serverTimestamp(),
      });

      return credential;
    } catch (_) {
      final User? createdUser =
          credential?.user;

      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }

      rethrow;
    }
  }

  // LOGIN EMAIL/PASSWORD
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final UserCredential credential =
        await _firebaseAuth
            .signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );

    final User? firebaseUser =
        credential.user;

    if (firebaseUser == null) {
      throw StateError(
        'Firebase tidak mengembalikan data pengguna.',
      );
    }

    await _createProfileIfMissing(
      firebaseUser: firebaseUser,
      authProvider: 'password',
    );

    await _updateLastLogin(
      firebaseUser.uid,
    );

    return credential;
  }

  // LOGIN GOOGLE
  Future<UserCredential> loginWithGoogle() async {
    if (kIsWeb) {
      throw UnsupportedError(
        'Google Sign-In BuketKu saat ini dikonfigurasi untuk Android.',
      );
    }

    await _ensureGoogleSignInInitialized();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
        'Google Sign-In tidak didukung pada perangkat ini.',
      );
    }

    try {
      final GoogleSignInAccount googleAccount =
          await _googleSignIn.authenticate();

      final GoogleSignInAuthentication
          googleAuthentication =
          googleAccount.authentication;

      final String? idToken =
          googleAuthentication.idToken;

      if (idToken == null ||
          idToken.isEmpty) {
        throw StateError(
          'Token Google tidak berhasil diperoleh.',
        );
      }

      final OAuthCredential googleCredential =
          GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final UserCredential credential =
          await _firebaseAuth
              .signInWithCredential(
        googleCredential,
      );

      final User? firebaseUser =
          credential.user;

      if (firebaseUser == null) {
        throw StateError(
          'Firebase tidak mengembalikan data pengguna Google.',
        );
      }

      await _createOrUpdateGoogleUser(
        firebaseUser,
      );

      return credential;
    } catch (_) {
      if (_firebaseAuth.currentUser != null) {
        try {
          await _firebaseAuth.signOut();
        } catch (_) {}
      }

      rethrow;
    }
  }

  // READ PROFILE
  Future<UserModel?> getUserProfile(
    String uid,
  ) async {
    final DocumentSnapshot<
        Map<String, dynamic>> document =
        await _firestore
            .collection('users')
            .doc(uid)
            .get();

    final Map<String, dynamic>? data =
        document.data();

    if (!document.exists ||
        data == null) {
      return null;
    }

    return UserModel.fromMap(
      document.id,
      data,
    );
  }

  // REALTIME PROFILE
  Stream<UserModel?> watchUserProfile(
    String uid,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map(
      (
        DocumentSnapshot<
                Map<String, dynamic>>
            snapshot,
      ) {
        final Map<String, dynamic>? data =
            snapshot.data();

        if (!snapshot.exists ||
            data == null) {
          return null;
        }

        return UserModel.fromMap(
          snapshot.id,
          data,
        );
      },
    );
  }

  // UPDATE AKUN EMAIL
  // Nama + nomor HP
  Future<void> updateEmailProfile({
    required String name,
    required String phone,
  }) async {
    final User? user =
        _firebaseAuth.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna belum login.',
      );
    }

    final String provider =
        await _getAuthProvider(
      user.uid,
    );

    if (provider != 'password') {
      throw StateError(
        'Nama akun Google tidak dapat diubah melalui BuketKu.',
      );
    }

    final String normalizedName =
        name.trim();

    final String normalizedPhone =
        phone.trim();

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'name': normalizedName,
      'phone': normalizedPhone,
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    await user.updateDisplayName(
      normalizedName,
    );
  }

  // UPDATE AKUN GOOGLE
  // Hanya nomor HP
  Future<void> updateGoogleProfile({
    required String phone,
  }) async {
    final User? user =
        _firebaseAuth.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna belum login.',
      );
    }

    final String provider =
        await _getAuthProvider(
      user.uid,
    );

    if (provider != 'google') {
      throw StateError(
        'Akun ini bukan akun Google.',
      );
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'phone': phone.trim(),
      'updatedAt':
          FieldValue.serverTimestamp(),
    });
  }

  // UPLOAD FOTO KE CLOUDINARY
  // Hanya akun Email/Password
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String contentType,
  }) async {
    final User? user =
        _firebaseAuth.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna belum login.',
      );
    }

    final String provider =
        await _getAuthProvider(
      user.uid,
    );

    if (provider != 'password') {
      throw StateError(
        'Foto profil akun Google mengikuti akun Google.',
      );
    }

    final Uri uploadUri = Uri.parse(
      'https://api.cloudinary.com/v1_1/'
      '$_cloudinaryCloudName/image/upload',
    );

    final http.MultipartRequest request =
        http.MultipartRequest(
      'POST',
      uploadUri,
    );

    request.fields['upload_preset'] =
        _cloudinaryUploadPreset;

    // UID hanya digunakan untuk membantu identifikasi file.
    // API Secret TIDAK disimpan di aplikasi.
    request.fields['context'] =
        'user_uid=${user.uid}';

    String fileExtension = 'jpg';

    if (contentType == 'image/png') {
      fileExtension = 'png';
    } else if (contentType == 'image/webp') {
      fileExtension = 'webp';
    }

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename:
            'profile_${user.uid}.$fileExtension',
      ),
    );

    final http.StreamedResponse streamedResponse =
        await request.send();

    final http.Response response =
        await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      debugPrint(
        'Cloudinary upload response: ${response.body}',
      );

      throw StateError(
        'Cloudinary gagal mengunggah foto profil.',
      );
    }

    final dynamic decoded =
        jsonDecode(
      response.body,
    );

    if (decoded is! Map<String, dynamic>) {
      throw StateError(
        'Respons Cloudinary tidak valid.',
      );
    }

    final String secureUrl =
        decoded['secure_url']?.toString() ?? '';

    final String publicId =
        decoded['public_id']?.toString() ?? '';

    if (secureUrl.isEmpty) {
      throw StateError(
        'URL foto dari Cloudinary tidak ditemukan.',
      );
    }

    // URL Cloudinary disimpan di FIRESTORE.
    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'photoUrl': secureUrl,

      // Disimpan untuk identifikasi asset Cloudinary.
      'photoPublicId': publicId,

      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // Firebase Authentication juga diperbarui
    // agar display photo tetap konsisten.
    await user.updatePhotoURL(
      secureUrl,
    );

    return secureUrl;
  }

  // HAPUS FOTO DARI PROFILE
  Future<void> deleteProfilePhoto() async {
    final User? user =
        _firebaseAuth.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna belum login.',
      );
    }

    final String provider =
        await _getAuthProvider(
      user.uid,
    );

    if (provider != 'password') {
      throw StateError(
        'Foto profil akun Google tidak dapat dihapus melalui BuketKu.',
      );
    }

    /*
     * Cloudinary unsigned upload tidak boleh menyimpan
     * API Secret di Flutter.
     *
     * Jadi saat user menghapus foto dari BuketKu,
     * URL foto dihapus dari Firestore.
     *
     * File Cloudinary fisik nantinya dapat dihapus melalui
     * backend aman jika diperlukan.
     */

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'photoUrl': '',
      'photoPublicId': '',
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    await user.updatePhotoURL(
      null,
    );
  }

  // PASSWORD RESET
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    final String normalizedEmail =
        email.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      throw ArgumentError(
        'Email tidak boleh kosong.',
      );
    }

    await _firebaseAuth
        .sendPasswordResetEmail(
      email: normalizedEmail,
    );
  }

  // LOGOUT
  Future<void> signOut() async {
    if (_googleInitializationFuture != null) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
    }

    await _firebaseAuth.signOut();
  }

  // DELETE ACCOUNT EMAIL/PASSWORD
  Future<void> deletePasswordAccount({
    required String password,
  }) async {
    final User? user =
        _firebaseAuth.currentUser;

    if (user == null ||
        user.email == null) {
      throw StateError(
        'Pengguna tidak ditemukan.',
      );
    }

    final AuthCredential credential =
        EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );

    await user.reauthenticateWithCredential(
      credential,
    );

    final String uid = user.uid;

    await _deleteUserData(
      uid,
    );

    // Benar-benar menghapus dari Firebase Authentication.
    await user.delete();
  }

  // DELETE ACCOUNT GOOGLE
  Future<void> deleteGoogleAccount() async {
    final User? user =
        _firebaseAuth.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna tidak ditemukan.',
      );
    }

    if (kIsWeb) {
      throw UnsupportedError(
        'Penghapusan akun Google saat ini dikonfigurasi untuk Android.',
      );
    }

    await _ensureGoogleSignInInitialized();

    final GoogleSignInAccount googleAccount =
        await _googleSignIn.authenticate();

    final GoogleSignInAuthentication
        authentication =
        googleAccount.authentication;

    final String? idToken =
        authentication.idToken;

    if (idToken == null ||
        idToken.isEmpty) {
      throw StateError(
        'Token Google tidak berhasil diperoleh.',
      );
    }

    final AuthCredential credential =
        GoogleAuthProvider.credential(
      idToken: idToken,
    );

    await user.reauthenticateWithCredential(
      credential,
    );

    final String uid = user.uid;

    await _deleteUserData(
      uid,
    );

    // Hapus dari Firebase Authentication.
    await user.delete();

    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  // CREATE / UPDATE GOOGLE USER
  Future<void> _createOrUpdateGoogleUser(
    User firebaseUser,
  ) async {
    final DocumentReference<
        Map<String, dynamic>> reference =
        _firestore
            .collection('users')
            .doc(firebaseUser.uid);

    final DocumentSnapshot<
        Map<String, dynamic>> snapshot =
        await reference.get();

    final String firebaseName =
        firebaseUser.displayName?.trim() ?? '';

    final String firebaseEmail =
        firebaseUser.email
                ?.trim()
                .toLowerCase() ??
            '';

    final String firebasePhone =
        firebaseUser.phoneNumber?.trim() ?? '';

    final String firebasePhoto =
        firebaseUser.photoURL?.trim() ?? '';

    if (!snapshot.exists) {
      await reference.set({
        'uid': firebaseUser.uid,
        'name': firebaseName,
        'email': firebaseEmail,
        'phone': firebasePhone,
        'role': 'customer',
        'authProvider': 'google',
        'photoUrl': firebasePhoto,
        'photoPublicId': '',
        'createdAt':
            FieldValue.serverTimestamp(),
        'updatedAt':
            FieldValue.serverTimestamp(),
        'lastLoginAt':
            FieldValue.serverTimestamp(),
      });

      return;
    }

    final Map<String, dynamic>
        existingData =
        snapshot.data() ??
            <String, dynamic>{};

    final String existingPhone =
        (existingData['phone'] as String?)
                ?.trim() ??
            '';

    await reference.set({
      'uid': firebaseUser.uid,
      'name': firebaseName.isNotEmpty
          ? firebaseName
          : (existingData['name']
                      as String?)
                  ?.trim() ??
              '',
      'email': firebaseEmail,
      'phone': existingPhone.isNotEmpty
          ? existingPhone
          : firebasePhone,
      'authProvider': 'google',
      'photoUrl': firebasePhoto.isNotEmpty
          ? firebasePhoto
          : (existingData['photoUrl']
                      as String?)
                  ?.trim() ??
              '',
      'updatedAt':
          FieldValue.serverTimestamp(),
      'lastLoginAt':
          FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // CREATE PROFILE IF MISSING
  Future<void> _createProfileIfMissing({
    required User firebaseUser,
    required String authProvider,
  }) async {
    final DocumentReference<
        Map<String, dynamic>> reference =
        _firestore
            .collection('users')
            .doc(firebaseUser.uid);

    final DocumentSnapshot<
        Map<String, dynamic>> snapshot =
        await reference.get();

    if (snapshot.exists) {
      return;
    }

    await reference.set({
      'uid': firebaseUser.uid,
      'name':
          firebaseUser.displayName?.trim() ?? '',
      'email': firebaseUser.email
              ?.trim()
              .toLowerCase() ??
          '',
      'phone':
          firebaseUser.phoneNumber?.trim() ?? '',
      'role': 'customer',
      'authProvider': authProvider,
      'photoUrl':
          firebaseUser.photoURL?.trim() ?? '',
      'photoPublicId': '',
      'createdAt':
          FieldValue.serverTimestamp(),
      'updatedAt':
          FieldValue.serverTimestamp(),
      'lastLoginAt':
          FieldValue.serverTimestamp(),
    });
  }

  // UPDATE LAST LOGIN
  Future<void> _updateLastLogin(
    String uid,
  ) async {
    final DocumentReference<
        Map<String, dynamic>> reference =
        _firestore
            .collection('users')
            .doc(uid);

    final DocumentSnapshot<
        Map<String, dynamic>> snapshot =
        await reference.get();

    if (!snapshot.exists) {
      return;
    }

    await reference.update({
      'updatedAt':
          FieldValue.serverTimestamp(),
      'lastLoginAt':
          FieldValue.serverTimestamp(),
    });
  }

  // GET AUTH PROVIDER
  Future<String> _getAuthProvider(
    String uid,
  ) async {
    final DocumentSnapshot<
        Map<String, dynamic>> snapshot =
        await _firestore
            .collection('users')
            .doc(uid)
            .get();

    final Map<String, dynamic>? data =
        snapshot.data();

    if (data == null) {
      throw StateError(
        'Data pengguna tidak ditemukan.',
      );
    }

    return (data['authProvider']
                as String?)
            ?.trim()
            .toLowerCase() ??
        '';
  }

  // DELETE USER DATA
  Future<void> _deleteUserData(
    String uid,
  ) async {
    final DocumentReference<
        Map<String, dynamic>> userReference =
        _firestore
            .collection('users')
            .doc(uid);

    final DocumentSnapshot<
        Map<String, dynamic>> snapshot =
        await userReference.get();

    /*
     * Data profil Firestore dihapus.
     *
     * Cloudinary API Secret TIDAK boleh disimpan
     * di aplikasi Flutter, sehingga asset fisik
     * Cloudinary tidak dihapus melalui client.
     *
     * Tetapi referensi foto ikut hilang karena
     * dokumen user di Firestore dihapus.
     */

    if (snapshot.exists) {
      await userReference.delete();
    }

    /*
     * Nanti ketika collection carts dan orders
     * sudah dibuat, aturan penghapusan data
     * turunannya bisa ditambahkan di sini.
     */
  }
}