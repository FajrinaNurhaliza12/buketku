import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  static const Color backgroundColor = Color(0xFFFBEFEF);
  static const Color lightPink = Color(0xFFFFE2E2);
  static const Color rosePink = Color(0xFFF5CBCB);
  static const Color softPurple = Color(0xFFC5B3D3);

  static const Color primaryColor = Color(0xFF9678A8);
  static const Color darkText = Color(0xFF554652);
  static const Color secondaryText = Color(0xFF806F7A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // Edit Profile adalah halaman turunan dari Profile,
      // jadi tombol kembali tetap digunakan.
      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: darkText,
          ),
        ),
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            color: darkText,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            35,
          ),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER / FOTO PROFILE
                _buildProfileHeader(),

                const SizedBox(height: 26),

                // INFORMASI PROFILE
                const Text(
                  'Informasi Profil',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  controller.isGoogleUser
                      ? 'Akun Google hanya dapat mengubah nomor HP.'
                      : 'Kamu dapat mengubah nama, nomor HP, dan foto profil.',
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                // NAMA
                if (controller.isGoogleUser)
                  _buildReadOnlyName()
                else
                  _buildEditableName(),

                const SizedBox(height: 16),

                // EMAIL
                _buildEmailField(),

                const SizedBox(height: 16),

                // NOMOR HP
                _buildPhoneField(),

                // INFO GOOGLE
                if (controller.isGoogleUser) ...[
                  const SizedBox(height: 20),
                  _buildGoogleInformation(),
                ],

                const SizedBox(height: 28),

                // SIMPAN
                _buildSaveButton(),

                const SizedBox(height: 12),

                // BATAL PERUBAHAN
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: TextButton(
                    onPressed: controller.resetForm,
                    style: TextButton.styleFrom(
                      foregroundColor: secondaryText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                    ),
                    child: const Text(
                      'Batalkan Perubahan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER PROFILE
  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            rosePink,
            lightPink,
            softPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(
              alpha: 0.14,
            ),
            blurRadius: 25,
            offset: const Offset(
              0,
              12,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          // AVATAR
          Obx(
            () {
              return _buildAvatar();
            },
          ),

          const SizedBox(height: 14),

          Text(
            controller.isGoogleUser
                ? 'Akun Google'
                : 'Akun Email',
            style: const TextStyle(
              color: darkText,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            controller.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 11.5,
            ),
          ),

          const SizedBox(height: 15),

          // GOOGLE
          if (controller.isGoogleUser)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(
                  alpha: 0.48,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.g_mobiledata_rounded,
                    color: primaryColor,
                    size: 21,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Foto mengikuti akun Google',
                    style: TextStyle(
                      color: darkText,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

          // EMAIL/PASSWORD
          if (!controller.isGoogleUser)
            _buildPhotoButtons(),
        ],
      ),
    );
  }

  // AVATAR
  Widget _buildAvatar() {
    final selectedBytes =
        controller.selectedPhotoBytes.value;

    final String firebasePhoto =
        controller.photoUrl;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 105,
          height: 105,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(
              alpha: 0.88,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: darkText.withValues(
                  alpha: 0.13,
                ),
                blurRadius: 18,
                offset: const Offset(
                  0,
                  8,
                ),
              ),
            ],
          ),
          child: ClipOval(
            child: selectedBytes != null
                // Foto yang baru dipilih.
                ? Image.memory(
                    selectedBytes,
                    width: 97,
                    height: 97,
                    fit: BoxFit.cover,
                  )

                // Foto yang sudah tersimpan.
                : firebasePhoto.isNotEmpty
                    ? Image.network(
                        firebasePhoto,
                        width: 97,
                        height: 97,
                        fit: BoxFit.cover,
                        errorBuilder: (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return _buildDefaultAvatar();
                        },
                      )

                    // Belum mempunyai foto.
                    : _buildDefaultAvatar(),
          ),
        ),

        // Tombol kamera kecil hanya untuk akun Email.
        if (!controller.isGoogleUser)
          Positioned(
            right: -2,
            bottom: 3,
            child: InkWell(
              onTap: controller.showPhotoSource,
              borderRadius: BorderRadius.circular(
                50,
              ),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: lightPink,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        color: primaryColor,
        size: 46,
      ),
    );
  }

  // BUTTON FOTO
  Widget _buildPhotoButtons() {
    return Obx(
      () {
        final bool hasSelectedPhoto =
            controller.hasSelectedPhoto;

        final bool hasFirebasePhoto =
            controller.hasFirebasePhoto;

        final bool deleting =
            controller.isDeletingPhoto.value;

        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                onPressed: controller.showPhotoSource,
                icon: Icon(
                  hasSelectedPhoto
                      ? Icons.refresh_rounded
                      : Icons.add_a_photo_outlined,
                  size: 18,
                ),
                label: Text(
                  hasSelectedPhoto
                      ? 'Ganti Foto Pilihan'
                      : 'Ganti Foto Profil',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      15,
                    ),
                  ),
                ),
              ),
            ),

            // Kalau baru memilih foto tetapi belum disimpan.
            if (hasSelectedPhoto) ...[
              const SizedBox(height: 9),

              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed:
                      controller.cancelSelectedPhoto,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                  ),
                  label: const Text(
                    'Batalkan Foto Pilihan',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: secondaryText,
                    side: BorderSide(
                      color: softPurple.withValues(
                        alpha: 0.80,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        15,
                      ),
                    ),
                  ),
                ),
              ),
            ],

            // Hapus hanya muncul jika sudah mempunyai
            // foto yang tersimpan di Firebase.
            if (hasFirebasePhoto &&
                !hasSelectedPhoto) ...[
              const SizedBox(height: 9),

              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed: deleting
                      ? null
                      : controller.deleteProfilePhoto,
                  icon: deleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                  label: Text(
                    deleting
                        ? 'Menghapus...'
                        : 'Hapus Foto',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(
                      0xFFA75169,
                    ),
                    side: const BorderSide(
                      color: Color(
                        0xFFDCAEB9,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // EDITABLE NAME
  Widget _buildEditableName() {
    return TextFormField(
      controller: controller.nameController,
      validator: controller.validateName,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(
        color: darkText,
        fontWeight: FontWeight.w700,
      ),
      decoration: _inputDecoration(
        label: 'Nama Lengkap',
        hint: 'Masukkan nama lengkap',
        icon: Icons.person_outline_rounded,
      ),
    );
  }

  // GOOGLE NAME READ ONLY
  Widget _buildReadOnlyName() {
    return TextFormField(
      controller: controller.nameController,
      readOnly: true,
      enableInteractiveSelection: false,
      style: const TextStyle(
        color: secondaryText,
        fontWeight: FontWeight.w700,
      ),
      decoration: _inputDecoration(
        label: 'Nama Lengkap',
        hint: 'Nama dari akun Google',
        icon: Icons.person_outline_rounded,
        readOnly: true,
        suffixIcon: Icons.lock_outline_rounded,
      ),
    );
  }

  // EMAIL READ ONLY
  Widget _buildEmailField() {
    return TextFormField(
      initialValue: controller.email,
      readOnly: true,
      enableInteractiveSelection: false,
      style: const TextStyle(
        color: secondaryText,
        fontWeight: FontWeight.w700,
      ),
      decoration: _inputDecoration(
        label: 'Email',
        hint: 'Email akun',
        icon: Icons.alternate_email_rounded,
        readOnly: true,
        suffixIcon: Icons.lock_outline_rounded,
      ),
    );
  }

  // PHONE
  Widget _buildPhoneField() {
    return TextFormField(
      controller: controller.phoneController,
      validator: controller.validatePhone,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      style: const TextStyle(
        color: darkText,
        fontWeight: FontWeight.w700,
      ),
      decoration: _inputDecoration(
        label: 'Nomor HP',
        hint: 'Contoh: 081234567890',
        icon: Icons.phone_outlined,
      ),
    );
  }

  // GOOGLE INFORMATION
  Widget _buildGoogleInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: softPurple.withValues(
          alpha: 0.16,
        ),
        borderRadius: BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.55,
          ),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: primaryColor,
            size: 22,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Nama, email, dan foto profil akun Google mengikuti data dari Google. Di BuketKu kamu hanya dapat mengubah nomor HP.',
              style: TextStyle(
                color: secondaryText,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SAVE BUTTON
  Widget _buildSaveButton() {
    return Obx(
      () {
        return SizedBox(
          width: double.infinity,
          height: 55,
          child: FilledButton(
            onPressed: controller.isSaving.value
                ? null
                : controller.saveProfile,
            style: FilledButton.styleFrom(
              backgroundColor: primaryColor,
              disabledBackgroundColor:
                  primaryColor.withValues(
                alpha: 0.45,
              ),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  18,
                ),
              ),
            ),
            child: controller.isSaving.value
                ? const SizedBox(
                    width: 23,
                    height: 23,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.save_outlined,
                        size: 20,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    bool readOnly = false,
    IconData? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(
        color: secondaryText,
        fontSize: 13,
      ),
      hintStyle: TextStyle(
        color: secondaryText.withValues(
          alpha: 0.65,
        ),
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: readOnly
            ? secondaryText
            : primaryColor,
      ),
      suffixIcon: suffixIcon != null
          ? Icon(
              suffixIcon,
              color: secondaryText,
              size: 19,
            )
          : null,
      filled: true,
      fillColor: readOnly
          ? softPurple.withValues(
              alpha: 0.10,
            )
          : Colors.white.withValues(
              alpha: 0.80,
            ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          18,
        ),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          18,
        ),
        borderSide: BorderSide(
          color: softPurple.withValues(
            alpha: 0.35,
          ),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          18,
        ),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          18,
        ),
        borderSide: const BorderSide(
          color: Color(
            0xFFB85C70,
          ),
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          18,
        ),
        borderSide: const BorderSide(
          color: Color(
            0xFFB85C70,
          ),
          width: 1.5,
        ),
      ),
    );
  }
}