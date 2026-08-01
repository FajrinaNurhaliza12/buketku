import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';

class ProfileController extends GetxController {
  final SessionController session =
      Get.find<SessionController>();

  final AuthService authService =
      Get.find<AuthService>();

  final TextEditingController deletePasswordController =
      TextEditingController();

  final RxBool isDeletingAccount = false.obs;

  // DATA USER
  UserModel? get user {
    return session.currentUser.value;
  }

  bool get isGoogleUser {
    return user?.authProvider.toLowerCase() == 'google';
  }

  bool get isPasswordUser {
    return user?.authProvider.toLowerCase() == 'password';
  }

  String get displayName {
    final String name =
        user?.name.trim() ?? '';

    if (name.isNotEmpty) {
      return name;
    }

    return 'Pelanggan BuketKu';
  }

  String get email {
    final String value =
        user?.email.trim() ?? '';

    if (value.isNotEmpty) {
      return value;
    }

    return 'Email tidak tersedia';
  }

  String get phone {
    final String value =
        user?.phone.trim() ?? '';

    if (value.isNotEmpty) {
      return value;
    }

    return 'Nomor HP belum ditambahkan';
  }

  String get photoUrl {
    return user?.photoUrl.trim() ?? '';
  }

  String get providerLabel {
    if (isGoogleUser) {
      return 'Google';
    }

    if (isPasswordUser) {
      return 'Email & Password';
    }

    return 'Firebase Authentication';
  }

  String get roleLabel {
    if (user?.role == 'admin') {
      return 'Administrator';
    }

    return 'Pelanggan';
  }

  String get firstLetter {
    final String name =
        displayName.trim();

    if (name.isEmpty) {
      return 'B';
    }

    return name
        .substring(0, 1)
        .toUpperCase();
  }

  // CEK LOGIN
  @override
  void onReady() {
    super.onReady();

    if (!session.isLoggedIn) {
      Future<void>.microtask(
        () {
          Get.offAllNamed(
            Routes.LOGIN,
          );
        },
      );
    }
  }

  // EDIT PROFILE
  void openEditProfile() {
    Get.toNamed(
      Routes.EDIT_PROFILE,
    );
  }

  // KATALOG
  void openCatalog() {
    Get.offAllNamed(
      Routes.CATALOG,
    );
  }

  // KERANJANG
  void openCart() {
    final bool allowed =
        session.requireAuthentication(
      action:
          'membuka keranjang belanja',
    );

    if (!allowed) {
      return;
    }

    Get.toNamed(
      Routes.CART,
    );
  }

  // PESANAN
  void openOrders() {
    final bool allowed =
        session.requireAuthentication(
      action:
          'melihat riwayat dan status pesanan',
    );

    if (!allowed) {
      return;
    }

    Get.offAllNamed(
      Routes.ORDERS,
    );
  }

  // BOTTOM NAVIGATION
  void changeBottomNavigation(
    int index,
  ) {
    switch (index) {
      case 0:
        Get.offAllNamed(
          Routes.HOME,
        );
        break;

      case 1:
        openCatalog();
        break;

      case 2:
        openOrders();
        break;

      case 3:
        // Sudah berada di Profile.
        break;
    }
  }

  // LOGOUT
  void showLogoutConfirmation() {
    if (Get.isDialogOpen == true) {
      return;
    }

    Get.dialog<void>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            28,
          ),
        ),
        title: const Column(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor:
                  Color(0xFFFFE2E2),
              child: Icon(
                Icons.logout_rounded,
                color:
                    Color(0xFF9678A8),
                size: 31,
              ),
            ),
            SizedBox(height: 15),
            Text(
              'Keluar dari Akun?',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Color(0xFF554652),
                fontSize: 20,
                fontWeight:
                    FontWeight.w800,
              ),
            ),
          ],
        ),
        content: const Text(
          'Kamu perlu masuk kembali untuk melihat profil, pesanan, dan melakukan checkout.',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            color:
                Color(0xFF806F7A),
            fontSize: 13.5,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text(
              'Batal',
            ),
          ),
          FilledButton.icon(
            onPressed: () async {
              Get.back();

              await session.logout();
            },
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
            ),
            label: const Text(
              'Keluar',
            ),
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFF9678A8,
              ),
              foregroundColor:
                  Colors.white,
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // HAPUS AKUN
  void showDeleteAccountConfirmation() {
    if (isDeletingAccount.value) {
      return;
    }

    deletePasswordController.clear();

    if (isGoogleUser) {
      _showGoogleDeleteDialog();
    } else {
      _showPasswordDeleteDialog();
    }
  }

  // DELETE EMAIL/PASSWORD
  void _showPasswordDeleteDialog() {
    Get.dialog<void>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            28,
          ),
        ),
        title: const Column(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor:
                  Color(0xFFFFE2E2),
              child: Icon(
                Icons.delete_forever_rounded,
                color:
                    Color(0xFFB85C70),
                size: 31,
              ),
            ),
            SizedBox(height: 14),
            Text(
              'Hapus Akun?',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Color(0xFF554652),
                fontSize: 20,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const Text(
              'Akun BuketKu dan data profil akan dihapus permanen. Masukkan password untuk mengonfirmasi.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Color(0xFF806F7A),
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller:
                  deletePasswordController,
              obscureText: true,
              decoration:
                  InputDecoration(
                labelText: 'Password',
                hintText:
                    'Masukkan password',
                prefixIcon:
                    const Icon(
                  Icons.lock_outline_rounded,
                  color:
                      Color(0xFF9678A8),
                ),
                filled: true,
                fillColor:
                    Colors.white,
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                  borderSide:
                      BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text(
              'Batal',
            ),
          ),

          Obx(
            () {
              return FilledButton(
                onPressed:
                    isDeletingAccount.value
                        ? null
                        : deleteAccount,
                style:
                    FilledButton.styleFrom(
                  backgroundColor:
                      const Color(
                    0xFFB85C70,
                  ),
                  foregroundColor:
                      Colors.white,
                ),
                child:
                    isDeletingAccount.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Text(
                            'Hapus Akun',
                          ),
              );
            },
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // DELETE GOOGLE
  void _showGoogleDeleteDialog() {
    Get.dialog<void>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            28,
          ),
        ),
        title: const Column(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor:
                  Color(0xFFFFE2E2),
              child: Icon(
                Icons.delete_forever_rounded,
                color:
                    Color(0xFFB85C70),
                size: 31,
              ),
            ),
            SizedBox(height: 14),
            Text(
              'Hapus Akun?',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Color(0xFF554652),
                fontSize: 20,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ],
        ),
        content: const Text(
          'Akun BuketKu akan dihapus permanen. Kamu akan diminta mengonfirmasi akun Google sekali lagi.',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            color:
                Color(0xFF806F7A),
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text(
              'Batal',
            ),
          ),

          Obx(
            () {
              return FilledButton(
                onPressed:
                    isDeletingAccount.value
                        ? null
                        : deleteAccount,
                style:
                    FilledButton.styleFrom(
                  backgroundColor:
                      const Color(
                    0xFFB85C70,
                  ),
                  foregroundColor:
                      Colors.white,
                ),
                child:
                    isDeletingAccount.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Text(
                            'Lanjutkan',
                          ),
              );
            },
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // PROSES DELETE ACCOUNT
  Future<void> deleteAccount() async {
    if (isDeletingAccount.value) {
      return;
    }

    if (isPasswordUser &&
        deletePasswordController
            .text
            .trim()
            .isEmpty) {
      Get.snackbar(
        'Password Diperlukan',
        'Masukkan password untuk menghapus akun.',
        snackPosition:
            SnackPosition.TOP,
        backgroundColor:
            const Color(
          0xFFFFE2E2,
        ),
        colorText:
            const Color(
          0xFF7D4155,
        ),
        margin:
            const EdgeInsets.all(
          16,
        ),
      );

      return;
    }

    isDeletingAccount.value = true;

    try {
      // GOOGLE
      if (isGoogleUser) {
        await authService
            .deleteGoogleAccount();
      }

      // EMAIL / PASSWORD
      else if (isPasswordUser) {
        await authService
            .deletePasswordAccount(
          password:
              deletePasswordController
                  .text,
        );
      } else {
        throw StateError(
          'Metode login tidak dikenali.',
        );
      }

      if (Get.isDialogOpen == true) {
        Get.back();
      }

      await session
          .clearSessionAfterAccountDeletion();

      Get.snackbar(
        'Akun Berhasil Dihapus',
        'Akun BuketKu telah dihapus permanen.',
        snackPosition:
            SnackPosition.TOP,
        backgroundColor:
            const Color(
          0xFFFBEFEF,
        ),
        colorText:
            const Color(
          0xFF554652,
        ),
        margin:
            const EdgeInsets.all(
          16,
        ),
      );
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase delete account error: ${error.code}',
      );

      Get.snackbar(
        'Gagal Menghapus Akun',
        _firebaseErrorMessage(
          error,
        ),
        snackPosition:
            SnackPosition.TOP,
        backgroundColor:
            const Color(
          0xFFFFE2E2,
        ),
        colorText:
            const Color(
          0xFF7D4155,
        ),
        margin:
            const EdgeInsets.all(
          16,
        ),
      );
    } catch (error) {
      debugPrint(
        'Delete account error: $error',
      );

      Get.snackbar(
        'Gagal Menghapus Akun',
        'Akun tidak dapat dihapus. Silakan coba kembali.',
        snackPosition:
            SnackPosition.TOP,
        backgroundColor:
            const Color(
          0xFFFFE2E2,
        ),
        colorText:
            const Color(
          0xFF7D4155,
        ),
        margin:
            const EdgeInsets.all(
          16,
        ),
      );
    } finally {
      isDeletingAccount.value = false;
    }
  }

  // FIREBASE ERROR MESSAGE
  String _firebaseErrorMessage(
    FirebaseAuthException error,
  ) {
    switch (error.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'Password yang dimasukkan salah.';

      case 'requires-recent-login':
        return 'Sesi login sudah terlalu lama. Silakan keluar dan masuk kembali, lalu coba hapus akun lagi.';

      case 'network-request-failed':
        return 'Periksa koneksi internet lalu coba kembali.';

      case 'user-not-found':
        return 'Akun Firebase tidak ditemukan.';

      default:
        return error.message ??
            'Akun tidak dapat dihapus.';
    }
  }

  // DISPOSE
  @override
  void onClose() {
    deletePasswordController
        .dispose();

    super.onClose();
  }
}