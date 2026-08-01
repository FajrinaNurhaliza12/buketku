import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/session_controller.dart';
import '../../../services/auth_service.dart';

class EditProfileController extends GetxController {
  // DEPENDENCY
  final SessionController session =
      Get.find<SessionController>();

  final AuthService authService =
      Get.find<AuthService>();

  final ImagePicker _imagePicker =
      ImagePicker();

  // FORM
  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  // STATE
  final RxBool isSaving = false.obs;

  final RxBool isDeletingPhoto = false.obs;

  /// Foto yang baru dipilih dari kamera/galeri.
  ///
  /// Belum masuk Firebase sampai tombol
  /// "Simpan Perubahan" ditekan.
  final Rxn<Uint8List> selectedPhotoBytes =
      Rxn<Uint8List>();

  final RxString selectedPhotoContentType =
      ''.obs;

  // ACCOUNT TYPE
  bool get isGoogleUser {
    return session.isGoogleUser;
  }

  bool get isPasswordUser {
    return session.isPasswordUser;
  }

  // USER DATA
  String get email {
    return session.userEmail;
  }

  String get photoUrl {
    return session.photoUrl;
  }

  bool get hasFirebasePhoto {
    return photoUrl.trim().isNotEmpty;
  }

  bool get hasSelectedPhoto {
    return selectedPhotoBytes.value != null;
  }

  // INIT
  @override
  void onInit() {
    super.onInit();

    _fillInitialData();
  }

  void _fillInitialData() {
    nameController.text =
        session.userName;

    phoneController.text =
        session.userPhone;
  }

  // VALIDATION NAME
  String? validateName(
    String? value,
  ) {
    // Akun Google tidak boleh mengubah nama.
    if (isGoogleUser) {
      return null;
    }

    final String name =
        value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama lengkap wajib diisi';
    }

    if (name.length < 3) {
      return 'Nama minimal 3 karakter';
    }

    if (name.length > 60) {
      return 'Nama maksimal 60 karakter';
    }

    return null;
  }

  // VALIDATION PHONE
  String? validatePhone(
    String? value,
  ) {
    final String phone =
        value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Nomor HP wajib diisi';
    }

    if (!RegExp(
      r'^[0-9]{10,15}$',
    ).hasMatch(phone)) {
      return 'Nomor HP harus terdiri dari 10–15 angka';
    }

    return null;
  }

  // PILIH SUMBER FOTO
  void showPhotoSource() {
    // Google tidak boleh mengganti foto dari BuketKu.
    if (isGoogleUser) {
      Get.snackbar(
        'Foto Profil Google',
        'Foto profil mengikuti akun Google dan tidak dapat diubah dari BuketKu.',
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            const Color(0xFFFBEFEF),
        colorText:
            const Color(0xFF554652),
        margin:
            const EdgeInsets.all(16),
      );

      return;
    }

    Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.fromLTRB(
          20,
          12,
          20,
          28,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFFBEFEF),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(30),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(
                    0xFFC5B3D3,
                  ),
                  borderRadius:
                      BorderRadius.circular(20),
                ),
              ),

              const SizedBox(height: 19),

              const Text(
                'Pilih Foto Profil',
                style: TextStyle(
                  color: Color(
                    0xFF554652,
                  ),
                  fontSize: 18,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Pilih foto dari galeri atau ambil menggunakan kamera.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(
                    0xFF806F7A,
                  ),
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 18),

              ListTile(
                onTap: () {
                  Get.back();

                  pickPhoto(
                    ImageSource.gallery,
                  );
                },
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                ),
                tileColor: Colors.white
                    .withValues(
                  alpha: 0.72,
                ),
                leading: Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFFFE2E2,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: Color(
                      0xFF9678A8,
                    ),
                  ),
                ),
                title: const Text(
                  'Pilih dari Galeri',
                  style: TextStyle(
                    color: Color(
                      0xFF554652,
                    ),
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(
                    0xFF806F7A,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              ListTile(
                onTap: () {
                  Get.back();

                  pickPhoto(
                    ImageSource.camera,
                  );
                },
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                ),
                tileColor: Colors.white
                    .withValues(
                  alpha: 0.72,
                ),
                leading: Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFFFE2E2,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(
                      0xFF9678A8,
                    ),
                  ),
                ),
                title: const Text(
                  'Ambil dari Kamera',
                  style: TextStyle(
                    color: Color(
                      0xFF554652,
                    ),
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(
                    0xFF806F7A,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // AMBIL FOTO
  Future<void> pickPhoto(
    ImageSource source,
  ) async {
    if (isGoogleUser) {
      return;
    }

    try {
      final XFile? image =
          await _imagePicker.pickImage(
        source: source,

        // Dikompres agar ukuran tidak terlalu besar.
        imageQuality: 80,

        // Cukup untuk foto profil.
        maxWidth: 1200,
        maxHeight: 1200,
      );

      // User batal memilih foto.
      if (image == null) {
        return;
      }

      final Uint8List bytes =
          await image.readAsBytes();

      selectedPhotoBytes.value =
          bytes;

      selectedPhotoContentType.value =
          _getContentType(
        image.name,
      );
    } catch (error) {
      debugPrint(
        'Pick profile photo error: $error',
      );

      Get.snackbar(
        'Foto Tidak Dapat Dipilih',
        'Terjadi kesalahan saat mengambil foto profil.',
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF7D4155),
        margin:
            const EdgeInsets.all(16),
      );
    }
  }

  // CONTENT TYPE
  String _getContentType(
    String fileName,
  ) {
    final String lower =
        fileName.toLowerCase();

    if (lower.endsWith('.png')) {
      return 'image/png';
    }

    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }

    return 'image/jpeg';
  }

  // BATAL FOTO YANG BARU DIPILIH
  void cancelSelectedPhoto() {
    selectedPhotoBytes.value = null;
    selectedPhotoContentType.value = '';
  }

  // SIMPAN PROFIL
  Future<void> saveProfile() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    final bool valid =
        formKey.currentState?.validate() ??
            false;

    if (!valid) {
      return;
    }

    if (isSaving.value) {
      return;
    }

    isSaving.value = true;

    try {
      // GOOGLE
      if (isGoogleUser) {
        // Hanya nomor HP.
        await authService.updateGoogleProfile(
          phone:
              phoneController.text.trim(),
        );
      }

      // EMAIL / PASSWORD
      else if (isPasswordUser) {
        // Nama + nomor HP.
        await authService.updateEmailProfile(
          name:
              nameController.text.trim(),
          phone:
              phoneController.text.trim(),
        );

        // Kalau user memilih foto baru,
        // upload setelah data profil berhasil.
        final Uint8List? photoBytes =
            selectedPhotoBytes.value;

        if (photoBytes != null) {
          await authService.uploadProfilePhoto(
            bytes: photoBytes,
            contentType:
                selectedPhotoContentType
                        .value
                        .isEmpty
                    ? 'image/jpeg'
                    : selectedPhotoContentType
                        .value,
          );
        }
      } else {
        throw StateError(
          'Metode login pengguna tidak dikenali.',
        );
      }

      // Bersihkan preview foto sementara.
      selectedPhotoBytes.value = null;
      selectedPhotoContentType.value = '';

      /*
       * Tidak perlu mengubah SessionController secara manual.
       *
       * AuthService
       *      ↓
       * Firestore users/{uid}
       *      ↓
       * watchUserProfile()
       *      ↓
       * SessionController.currentUser
       *      ↓
       * Home / Drawer / Profile
       */

      Get.back();

      Get.snackbar(
        'Profil Diperbarui',
        'Perubahan profil berhasil disimpan.',
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            const Color(0xFFFBEFEF),
        colorText:
            const Color(0xFF554652),
        margin:
            const EdgeInsets.all(16),
        borderRadius: 16,
        icon: const Icon(
          Icons.check_circle_outline_rounded,
          color: Color(
            0xFF9678A8,
          ),
        ),
      );
    } catch (error) {
      debugPrint(
        'Update profile error: $error',
      );

      Get.snackbar(
        'Gagal Memperbarui Profil',
        _getErrorMessage(
          error,
        ),
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF7D4155),
        margin:
            const EdgeInsets.all(16),
        borderRadius: 16,
        icon: const Icon(
          Icons.error_outline_rounded,
          color: Color(
            0xFFB85C70,
          ),
        ),
      );
    } finally {
      isSaving.value = false;
    }
  }

  // HAPUS FOTO PROFILE
  Future<void> deleteProfilePhoto() async {
    if (isGoogleUser) {
      Get.snackbar(
        'Foto Profil Google',
        'Foto profil Google tidak dapat dihapus dari BuketKu.',
        snackPosition: SnackPosition.TOP,
      );

      return;
    }

    if (isDeletingPhoto.value) {
      return;
    }

    final bool? confirmed =
        await Get.dialog<bool>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            26,
          ),
        ),
        title: const Text(
          'Hapus Foto Profil?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(
              0xFF554652,
            ),
            fontWeight:
                FontWeight.w900,
          ),
        ),
        content: const Text(
          'Foto profil akan dihapus dari akun BuketKu.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(
              0xFF806F7A,
            ),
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
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFFB85C70,
              ),
            ),
            child: const Text(
              'Hapus',
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    isDeletingPhoto.value = true;

    try {
      await authService
          .deleteProfilePhoto();

      selectedPhotoBytes.value = null;
      selectedPhotoContentType.value = '';

      Get.snackbar(
        'Foto Dihapus',
        'Foto profil berhasil dihapus.',
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            const Color(0xFFFBEFEF),
        colorText:
            const Color(0xFF554652),
        margin:
            const EdgeInsets.all(16),
      );
    } catch (error) {
      debugPrint(
        'Delete profile photo error: $error',
      );

      Get.snackbar(
        'Gagal Menghapus Foto',
        'Foto profil tidak dapat dihapus.',
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF7D4155),
        margin:
            const EdgeInsets.all(16),
      );
    } finally {
      isDeletingPhoto.value = false;
    }
  }

  // ERROR MESSAGE
  String _getErrorMessage(
    Object error,
  ) {
    final String message =
        error.toString();

    if (message.contains(
      'Nama akun Google tidak dapat diubah',
    )) {
      return 'Nama akun Google tidak dapat diubah melalui BuketKu.';
    }

    if (message.contains(
      'Foto profil akun Google',
    )) {
      return 'Foto profil mengikuti akun Google.';
    }

    if (message.contains(
      'Pengguna belum login',
    )) {
      return 'Sesi login sudah tidak tersedia. Silakan masuk kembali.';
    }

    if (message.contains(
      'Data pengguna tidak ditemukan',
    )) {
      return 'Data pengguna tidak ditemukan di Firebase.';
    }

    return 'Terjadi kesalahan saat menyimpan profil. Silakan coba kembali.';
  }

  // RESET FORM
  void resetForm() {
    _fillInitialData();

    selectedPhotoBytes.value = null;
    selectedPhotoContentType.value = '';
  }

  // DISPOSE
  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();

    super.onClose();
  }
}