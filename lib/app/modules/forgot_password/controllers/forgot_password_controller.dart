import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  // FIREBASE
  final FirebaseAuth _firebaseAuth =
      FirebaseAuth.instance;

  // FORM
  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController emailController =
      TextEditingController();

  // STATE
  final RxBool isLoading = false.obs;

  final RxBool isEmailSent = false.obs;

  final RxString sentEmail = ''.obs;

  final RxString errorMessage = ''.obs;

  // VALIDASI EMAIL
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

  // KIRIM EMAIL RESET PASSWORD
  Future<void> sendResetPasswordEmail() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    if (isLoading.value) {
      return;
    }

    final bool formValid =
        formKey.currentState
                ?.validate() ??
            false;

    if (!formValid) {
      return;
    }

    final String email =
        emailController.text
            .trim()
            .toLowerCase();

    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _firebaseAuth
          .sendPasswordResetEmail(
        email: email,
      );

      sentEmail.value = email;
      isEmailSent.value = true;
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase reset password error: '
        '${error.code}',
      );

      /*
       * Untuk user-not-found, tetap tampilkan hasil umum.
       * Ini mencegah halaman mengungkap apakah sebuah
       * email terdaftar atau tidak.
       */
      if (error.code == 'user-not-found') {
        sentEmail.value = email;
        isEmailSent.value = true;

        return;
      }

      errorMessage.value =
          _firebaseErrorMessage(
        error,
      );
    } catch (error) {
      debugPrint(
        'Reset password error: $error',
      );

      errorMessage.value =
          'Email reset belum berhasil dikirim. '
          'Silakan coba kembali.';
    } finally {
      isLoading.value = false;
    }
  }

  // KIRIM ULANG
  Future<void> resendResetPasswordEmail() async {
    if (isLoading.value) {
      return;
    }

    final String email =
        sentEmail.value.trim();

    if (email.isEmpty) {
      isEmailSent.value = false;

      return;
    }

    emailController.text = email;

    isEmailSent.value = false;
    errorMessage.value = '';

    await sendResetPasswordEmail();
  }

  // UBAH EMAIL
  void changeEmail() {
    if (isLoading.value) {
      return;
    }

    isEmailSent.value = false;
    errorMessage.value = '';
  }

  // KEMBALI KE LOGIN
  void backToLogin() {
    if (isLoading.value) {
      return;
    }

    Get.back<void>();
  }

  // FIREBASE ERROR MESSAGE
  String _firebaseErrorMessage(
    FirebaseAuthException error,
  ) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'too-many-requests':
        return 'Terlalu banyak permintaan. '
            'Tunggu beberapa saat lalu coba kembali.';

      case 'network-request-failed':
        return 'Koneksi internet bermasalah. '
            'Periksa jaringan lalu coba kembali.';

      case 'operation-not-allowed':
        return 'Metode login email dan password '
            'belum diaktifkan pada Firebase.';

      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';

      default:
        return error.message ??
            'Email reset belum berhasil dikirim.';
    }
  }

  // DISPOSE
  @override
  void onClose() {
    emailController.dispose();

    super.onClose();
  }
}