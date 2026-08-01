import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/user_model.dart';
import '../routes/app_pages.dart';
import '../services/auth_service.dart';

class SessionController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // STATE USER
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  final RxBool isGuest = false.obs;
  final RxBool isCheckingAuthentication = true.obs;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _profileSubscription;

  final Completer<void> _initialAuthenticationCompleter =
      Completer<void>();

  // GETTER
  bool get isLoggedIn {
    // Selalu baca Rx agar aman digunakan di dalam Obx.
    final bool guestMode = isGuest.value;
    final UserModel? profile = currentUser.value;
    final User? firebaseUser = _authService.currentFirebaseUser;

    return !guestMode &&
        firebaseUser != null &&
        profile != null;
  }

  bool get isAdmin {
    final UserModel? profile = currentUser.value;

    return profile?.role == 'admin';
  }

  bool get isGoogleUser {
    final UserModel? profile = currentUser.value;

    return profile?.authProvider.toLowerCase() == 'google';
  }

  bool get isPasswordUser {
    final UserModel? profile = currentUser.value;

    return profile?.authProvider.toLowerCase() == 'password';
  }

  String get userName {
    final UserModel? profile = currentUser.value;
    final bool guestMode = isGuest.value;

    final String name = profile?.name.trim() ?? '';

    if (name.isNotEmpty) {
      return name;
    }

    return guestMode ? 'Tamu' : 'Pelanggan';
  }

  String get userEmail {
    return currentUser.value?.email.trim() ?? '';
  }

  String get userPhone {
    return currentUser.value?.phone.trim() ?? '';
  }

  String get photoUrl {
    return currentUser.value?.photoUrl.trim() ?? '';
  }

  String get authProvider {
    return currentUser.value?.authProvider.trim() ?? '';
  }

  String get role {
    return currentUser.value?.role.trim() ?? '';
  }

  // INIT
  @override
  void onInit() {
    super.onInit();

    _authSubscription = _authService.authStateChanges.listen(
      _handleAuthenticationChange,
      onError: (Object error) {
        debugPrint(
          'Firebase Auth State Error: $error',
        );

        currentUser.value = null;
        isCheckingAuthentication.value = false;

        _completeInitialAuthentication();
      },
    );
  }

  // AUTH STATE
  Future<void> _handleAuthenticationChange(
    User? firebaseUser,
  ) async {
    // Hentikan listener profile user sebelumnya.
    await _cancelProfileSubscription();

    isCheckingAuthentication.value = true;

    try {
      if (firebaseUser == null) {
        currentUser.value = null;
        return;
      }

      // Jika Firebase masih memiliki sesi,
      // berarti bukan guest.
      isGuest.value = false;

      // Ambil data pertama dari Firestore.
      final UserModel? profile =
          await _authService.getUserProfile(
        firebaseUser.uid,
      );

      currentUser.value = profile;

      // Setelah itu dengarkan perubahan secara realtime.
      _startProfileListener(
        firebaseUser.uid,
      );
    } catch (error) {
      debugPrint(
        'Gagal membaca profil pengguna: $error',
      );

      currentUser.value = null;
    } finally {
      isCheckingAuthentication.value = false;

      _completeInitialAuthentication();
    }
  }

  // REALTIME PROFILE
  void _startProfileListener(
    String uid,
  ) {
    _profileSubscription =
        _authService
            .watchUserProfile(uid)
            .listen(
      (UserModel? profile) {
        currentUser.value = profile;

        debugPrint(
          'Profil Firestore diperbarui realtime.',
        );
      },
      onError: (Object error) {
        debugPrint(
          'Realtime profile error: $error',
        );
      },
    );
  }

  Future<void> _cancelProfileSubscription() async {
    await _profileSubscription?.cancel();

    _profileSubscription = null;
  }

  // SPLASH
  Future<void> waitForInitialAuthentication() {
    return _initialAuthenticationCompleter.future;
  }

  void _completeInitialAuthentication() {
    if (!_initialAuthenticationCompleter.isCompleted) {
      _initialAuthenticationCompleter.complete();
    }
  }

  // SINKRONISASI SETELAH LOGIN / REGISTER
  Future<void> synchronizeCurrentUser() async {
    final User? firebaseUser =
        _authService.currentFirebaseUser;

    isCheckingAuthentication.value = true;

    try {
      if (firebaseUser == null) {
        currentUser.value = null;
        return;
      }

      isGuest.value = false;

      await _cancelProfileSubscription();

      final UserModel? profile =
          await _authService.getUserProfile(
        firebaseUser.uid,
      );

      if (profile == null) {
        throw StateError(
          'Profil pengguna tidak ditemukan di Firestore.',
        );
      }

      currentUser.value = profile;

      _startProfileListener(
        firebaseUser.uid,
      );
    } catch (error) {
      debugPrint(
        'Gagal sinkronisasi pengguna: $error',
      );

      rethrow;
    } finally {
      isCheckingAuthentication.value = false;
    }
  }

  // MODE TAMU
  Future<void> continueAsGuest() async {
    isCheckingAuthentication.value = true;

    try {
      await _cancelProfileSubscription();

      if (_authService.currentFirebaseUser != null) {
        await _authService.signOut();
      }

      currentUser.value = null;
      isGuest.value = true;
    } catch (error) {
      debugPrint(
        'Gagal masuk sebagai tamu: $error',
      );

      rethrow;
    } finally {
      isCheckingAuthentication.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    isCheckingAuthentication.value = true;

    try {
      await _cancelProfileSubscription();

      await _authService.signOut();

      currentUser.value = null;
      isGuest.value = false;

      Get.offAllNamed(
        Routes.LOGIN,
      );
    } catch (error) {
      debugPrint(
        'Logout error: $error',
      );

      Get.snackbar(
        'Keluar Gagal',
        'Tidak dapat keluar dari akun. Silakan coba kembali.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(
          0xFFFFE2E2,
        ),
        colorText: const Color(
          0xFF554652,
        ),
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isCheckingAuthentication.value = false;
    }
  }

  // DIPANGGIL SETELAH AKUN DIHAPUS
  Future<void> clearSessionAfterAccountDeletion() async {
    await _cancelProfileSubscription();

    currentUser.value = null;
    isGuest.value = false;
    isCheckingAuthentication.value = false;

    Get.offAllNamed(
      Routes.LOGIN,
    );
  }

  // PROTEKSI FITUR UNTUK TAMU
  bool requireAuthentication({
    required String action,
  }) {
    if (isLoggedIn) {
      return true;
    }

    showAuthenticationDialog(
      action: action,
    );

    return false;
  }

  void showAuthenticationDialog({
    required String action,
  }) {
    if (Get.isDialogOpen == true) {
      return;
    }

    Get.dialog<void>(
      AlertDialog(
        backgroundColor: const Color(
          0xFFFBEFEF,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            28,
          ),
        ),
        titlePadding: const EdgeInsets.fromLTRB(
          24,
          24,
          24,
          0,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          24,
          16,
          24,
          8,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          18,
        ),
        title: const Column(
          children: [
            CircleAvatar(
              radius: 31,
              backgroundColor: Color(
                0xFFFFE2E2,
              ),
              child: Icon(
                Icons.lock_person_rounded,
                color: Color(
                  0xFF8D72A0,
                ),
                size: 32,
              ),
            ),
            SizedBox(
              height: 14,
            ),
            Text(
              'Masuk Terlebih Dahulu',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(
                  0xFF554652,
                ),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          'Kamu perlu masuk atau membuat akun untuk $action.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(
              0xFF806F7A,
            ),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text(
              'Nanti',
              style: TextStyle(
                color: Color(
                  0xFF806F7A,
                ),
              ),
            ),
          ),
          OutlinedButton(
            onPressed: () {
              Get.back();

              Get.toNamed(
                Routes.REGISTER,
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(
                0xFF8D72A0,
              ),
              side: const BorderSide(
                color: Color(
                  0xFFC5B3D3,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  14,
                ),
              ),
            ),
            child: const Text(
              'Daftar',
            ),
          ),
          FilledButton(
            onPressed: () {
              Get.back();

              Get.toNamed(
                Routes.LOGIN,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(
                0xFF9B7BAD,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  14,
                ),
              ),
            ),
            child: const Text(
              'Masuk',
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // DISPOSE
  @override
  void onClose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();

    super.onClose();
  }
}