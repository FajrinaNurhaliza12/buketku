import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController =
      TextEditingController();

  final RxBool isPasswordHidden = true.obs;
  final RxBool isConfirmPasswordHidden = true.obs;
  final RxBool isLoading = false.obs;

  final AuthService _authService =
      Get.find<AuthService>();

  final SessionController _sessionController =
      Get.find<SessionController>();

  String? validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama lengkap wajib diisi';
    }

    if (name.length < 3) {
      return 'Nama minimal 3 karakter';
    }

    return null;
  }

  String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Nomor telepon wajib diisi';
    }

    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(phone)) {
      return 'Gunakan 10–15 angka tanpa spasi';
    }

    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email wajib diisi';
    }

    if (!GetUtils.isEmail(email)) {
      return 'Format email belum benar';
    }

    return null;
  }

  String? validatePassword(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return 'Password wajib diisi';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter';
    }

    return null;
  }

  String? validateConfirmPassword(String? value) {
    final confirmation = value ?? '';

    if (confirmation.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }

    if (confirmation != passwordController.text) {
      return 'Konfirmasi password tidak sama';
    }

    return null;
  }

  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.toggle();
  }

  Future<void> register() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isLoading.value = true;

    try {
      await _authService.registerWithEmail(
        name: nameController.text,
        phone: phoneController.text,
        email: emailController.text,
        password: passwordController.text,
      );

      await _sessionController.synchronizeCurrentUser();

      Get.offAllNamed(Routes.HOME);
    } on FirebaseAuthException catch (error) {
      _showError(_firebaseAuthMessage(error));
    } catch (_) {
      _showError(
        'Pendaftaran belum berhasil. Silakan coba kembali.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void openLogin() {
    Get.offNamed(Routes.LOGIN);
  }

  String _firebaseAuthMessage(
    FirebaseAuthException error,
  ) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email tersebut sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah.';
      case 'operation-not-allowed':
        return 'Registrasi email belum diaktifkan pada Firebase.';
      case 'network-request-failed':
        return 'Periksa koneksi internetmu.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba kembali nanti.';
      default:
        return error.message ??
            'Pendaftaran tidak berhasil.';
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Pendaftaran Gagal',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFFFE2E2),
      colorText: const Color(0xFF554652),
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}