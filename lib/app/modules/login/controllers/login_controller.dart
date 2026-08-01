import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../controllers/session_controller.dart';
import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';

class LoginController extends GetxController {
  // FORM
  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  // STATE
  final RxBool isPasswordHidden = true.obs;
  final RxBool isLoadingEmail = false.obs;
  final RxBool isLoadingGoogle = false.obs;

  // SERVICES
  final AuthService _authService =
      Get.find<AuthService>();

  final SessionController _sessionController =
      Get.find<SessionController>();

  // GETTERS
  bool get isLoading {
    return isLoadingEmail.value ||
        isLoadingGoogle.value;
  }

  // VALIDATION
  String? validateEmail(
    String? value,
  ) {
    final String email =
        value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email wajib diisi';
    }

    if (!GetUtils.isEmail(email)) {
      return 'Format email belum benar';
    }

    return null;
  }

  String? validatePassword(
    String? value,
  ) {
    final String password =
        value ?? '';

    if (password.isEmpty) {
      return 'Password wajib diisi';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter';
    }

    return null;
  }

  // PASSWORD VISIBILITY
  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  // LOGIN EMAIL DAN PASSWORD
  Future<void> loginWithEmail() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    if (!(formKey.currentState?.validate() ??
        false)) {
      return;
    }

    if (isLoadingEmail.value) {
      return;
    }

    isLoadingEmail.value = true;

    try {
      await _authService.loginWithEmail(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // Membaca profil dan role pengguna dari Firestore.
      await _sessionController
          .synchronizeCurrentUser();

      _navigateAfterLogin();
    } on FirebaseAuthException catch (error) {
      _showError(
        title: 'Login Gagal',
        message:
            _firebaseAuthMessage(error),
      );
    } on StateError catch (error) {
      _showError(
        title: 'Login Gagal',
        message:
            error.message.toString(),
      );
    } catch (error) {
      debugPrint(
        'Login email error: $error',
      );

      _showError(
        title: 'Login Gagal',
        message:
            'Terjadi kesalahan saat masuk. Silakan coba lagi.',
      );
    } finally {
      isLoadingEmail.value = false;
    }
  }

  // LOGIN GOOGLE
  Future<void> loginWithGoogle() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    if (isLoadingGoogle.value) {
      return;
    }

    isLoadingGoogle.value = true;

    try {
      await _authService
          .loginWithGoogle();

      // Membaca profil dan role pengguna dari Firestore.
      await _sessionController
          .synchronizeCurrentUser();

      _navigateAfterLogin();
    } on GoogleSignInException catch (error) {
      if (error.code ==
          GoogleSignInExceptionCode.canceled) {
        return;
      }

      _showError(
        title: 'Google Sign-In Gagal',
        message:
            error.description ??
            'Konfigurasi Google Sign-In belum benar.',
      );
    } on FirebaseAuthException catch (error) {
      _showError(
        title: 'Google Sign-In Gagal',
        message:
            _firebaseAuthMessage(error),
      );
    } on StateError catch (error) {
      _showError(
        title: 'Google Sign-In Gagal',
        message:
            error.message.toString(),
      );
    } catch (error) {
      debugPrint(
        'Google Sign-In error: $error',
      );

      _showError(
        title: 'Google Sign-In Gagal',
        message:
            error.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      );
    } finally {
      isLoadingGoogle.value = false;
    }
  }

  // NAVIGASI BERDASARKAN ROLE
  void _navigateAfterLogin() {
    if (_sessionController.isAdmin) {
      Get.offAllNamed(
        Routes.ADMIN_DASHBOARD,
      );

      return;
    }

    Get.offAllNamed(
      Routes.HOME,
    );
  }

  // MODE TAMU
  Future<void> continueAsGuest() async {
    if (isLoading) {
      return;
    }

    FocusManager.instance.primaryFocus
        ?.unfocus();

    await _sessionController
        .continueAsGuest();

    Get.offAllNamed(
      Routes.HOME,
    );
  }

  // REGISTER
  void openRegister() {
    if (isLoading) {
      return;
    }

    FocusManager.instance.primaryFocus
        ?.unfocus();

    Get.toNamed(
      Routes.REGISTER,
    );
  }

  // FORGOT PASSWORD
  void openForgotPassword() {
    if (isLoading) {
      return;
    }

    FocusManager.instance.primaryFocus
        ?.unfocus();

    Get.toNamed(
      Routes.FORGOT_PASSWORD,
      arguments: <String, dynamic>{
        // Email login dapat otomatis dibawa ke halaman reset.
        'email': emailController.text.trim(),
      },
    );
  }

  // FIREBASE AUTH MESSAGE
  String _firebaseAuthMessage(
    FirebaseAuthException error,
  ) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password tidak sesuai.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba kembali nanti.';

      case 'network-request-failed':
        return 'Periksa koneksi internetmu.';

      case 'account-exists-with-different-credential':
        return 'Email ini sudah terhubung dengan metode login lain.';

      default:
        return error.message ??
            'Autentikasi tidak berhasil.';
    }
  }

  // ERROR MESSAGE
  void _showError({
    required String title,
    required String message,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition:
          SnackPosition.TOP,
      backgroundColor:
          const Color(
        0xFFFFE2E2,
      ),
      colorText:
          const Color(
        0xFF554652,
      ),
      margin: const EdgeInsets.all(
        16,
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
    emailController.dispose();
    passwordController.dispose();

    super.onClose();
  }
}