import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/user_model.dart';
import '../../../services/admin_profile_service.dart';

class AdminProfileController
    extends GetxController {
  final SessionController session =
      Get.find<SessionController>();

  final AdminProfileService _service =
      AdminProfileService();

  final ImagePicker _imagePicker =
      ImagePicker();

  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController
      nameController =
      TextEditingController();

  final TextEditingController
      phoneController =
      TextEditingController();

  final Rxn<XFile> selectedPhoto =
      Rxn<XFile>();

  final RxBool isPickingPhoto =
      false.obs;

  final RxBool isSaving = false.obs;

  UserModel? get admin {
    return session.currentUser.value;
  }

  String get email {
    return admin?.email.trim() ?? '';
  }

  String get photoUrl {
    return admin?.photoUrl.trim() ?? '';
  }

  String get roleLabel {
    return 'Administrator';
  }

  String get firstLetter {
    final String name =
        nameController.text.trim();

    if (name.isEmpty) {
      return 'A';
    }

    return name
        .substring(0, 1)
        .toUpperCase();
  }

  @override
  void onInit() {
    super.onInit();

    _fillProfile();
  }

  void _fillProfile() {
    final UserModel? profile =
        admin;

    if (profile == null) {
      return;
    }

    nameController.text =
        profile.name.trim();

    phoneController.text =
        profile.phone.trim();
  }

  String? validateName(
    String? value,
  ) {
    final String name =
        value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama admin wajib diisi';
    }

    if (name.length < 3) {
      return 'Nama minimal 3 karakter';
    }

    return null;
  }

  String? validatePhone(
    String? value,
  ) {
    final String phone =
        (value ?? '').replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    if (phone.isEmpty) {
      return null;
    }

    if (phone.length < 10) {
      return 'Nomor HP tidak valid';
    }

    return null;
  }

  Future<void> pickPhoto(
    ImageSource source,
  ) async {
    if (isPickingPhoto.value ||
        isSaving.value) {
      return;
    }

    isPickingPhoto.value = true;

    try {
      final XFile? image =
          await _imagePicker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
      );

      if (image == null) {
        return;
      }

      selectedPhoto.value = image;
    } catch (error) {
      debugPrint(
        'Pick admin photo error: $error',
      );

      _showError(
        'Foto belum berhasil dipilih.',
      );
    } finally {
      isPickingPhoto.value = false;
    }
  }

  void removeSelectedPhoto() {
    if (isSaving.value) {
      return;
    }

    selectedPhoto.value = null;
  }

  Future<void> saveProfile() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    if (isSaving.value) {
      return;
    }

    final bool valid =
        formKey.currentState
                ?.validate() ??
            false;

    if (!valid) {
      return;
    }

    isSaving.value = true;

    try {
      await _service.updateProfile(
        name:
            nameController.text,
        phone:
            phoneController.text,
        newPhoto:
            selectedPhoto.value,
      );

      selectedPhoto.value = null;

      await session
          .synchronizeCurrentUser();

      Get.snackbar(
        'Profil Diperbarui',
        'Informasi admin berhasil disimpan.',
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFBEFEF),
        colorText:
            const Color(0xFF554652),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF5E8F73),
        ),
      );
    } on StateError catch (error) {
      _showError(
        error.message.toString(),
      );
    } catch (error) {
      debugPrint(
        'Save admin profile error: $error',
      );

      _showError(
        'Profil admin belum berhasil disimpan.',
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> logout() async {
    final bool? confirmed =
        await Get.dialog<bool>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(24),
        ),
        title: const Text(
          'Keluar dari Admin?',
          style: TextStyle(
            color: Color(0xFF554652),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          'Sesi pengelolaan BuketKu akan diakhiri.',
          style: TextStyle(
            color: Color(0xFF806F7A),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(
                result: false,
              );
            },
            child: const Text(
              'Batal',
            ),
          ),
          FilledButton(
            onPressed: () {
              Get.back(
                result: true,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor:
                  const Color(0xFF9678A8),
            ),
            child: const Text(
              'Keluar',
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await session.logout();
    }
  }

  void _showError(
    String message,
  ) {
    Get.snackbar(
      'Profil Gagal Diperbarui',
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      backgroundColor:
          const Color(0xFFFFE2E2),
      colorText:
          const Color(0xFF554652),
      icon: const Icon(
        Icons.error_outline_rounded,
        color: Color(0xFFB85C70),
      ),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();

    super.onClose();
  }
}