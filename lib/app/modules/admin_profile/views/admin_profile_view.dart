import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../widgets/admin_bottom_navigation.dart';
import '../controllers/admin_profile_controller.dart';

class AdminProfileView
    extends GetView<AdminProfileController> {
  const AdminProfileView({
    super.key,
  });

  static const Color background =
      Color(0xFFFBEFEF);

  static const Color lightPink =
      Color(0xFFFFE2E2);

  static const Color rosePink =
      Color(0xFFF5CBCB);

  static const Color softPurple =
      Color(0xFFC5B3D3);

  static const Color primary =
      Color(0xFF9678A8);

  static const Color darkText =
      Color(0xFF554652);

  static const Color softText =
      Color(0xFF806F7A);

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar:
          const AdminBottomNavigation(
        selectedIndex: 3,
      ),
      body: SafeArea(
        bottom: false,
        child: Obx(
          () {
            return ListView(
              physics:
                  const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(
                18,
                16,
                18,
                110,
              ),
              children: [
                const Text(
                  'Profil Admin',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 22,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),

                const Text(
                  'Kelola informasi akun administrator',
                  style: TextStyle(
                    color: softText,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(
                    22,
                  ),
                  decoration: BoxDecoration(
                    gradient:
                        const LinearGradient(
                      colors: [
                        softPurple,
                        rosePink,
                        lightPink,
                      ],
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      27,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildPhoto(),

                      const SizedBox(
                        height: 13,
                      ),

                      Text(
                        controller
                                .nameController
                                .text
                                .trim()
                                .isEmpty
                            ? 'Admin BuketKu'
                            : controller
                                .nameController
                                .text
                                .trim(),
                        textAlign:
                            TextAlign.center,
                        style:
                            const TextStyle(
                          color: darkText,
                          fontSize: 19,
                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        controller.email,
                        textAlign:
                            TextAlign.center,
                        style:
                            const TextStyle(
                          color: softText,
                          fontSize: 10.5,
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration:
                            BoxDecoration(
                          color: Colors.white
                              .withValues(
                            alpha: 0.70,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            20,
                          ),
                        ),
                        child: Text(
                          controller.roleLabel,
                          style:
                              const TextStyle(
                            color: primary,
                            fontSize: 10,
                            fontWeight:
                                FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 18,
                ),

                Container(
                  padding:
                      const EdgeInsets.all(
                    17,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white
                        .withValues(
                      alpha: 0.88,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      23,
                    ),
                    border: Border.all(
                      color: softPurple,
                    ),
                  ),
                  child: Form(
                    key:
                        controller.formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller:
                              controller
                                  .nameController,
                          validator:
                              controller
                                  .validateName,
                          decoration:
                              _inputDecoration(
                            label:
                                'Nama Admin',
                            icon: Icons
                                .person_outline_rounded,
                          ),
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        TextFormField(
                          initialValue:
                              controller.email,
                          readOnly: true,
                          decoration:
                              _inputDecoration(
                            label: 'Email',
                            icon: Icons
                                .email_outlined,
                          ),
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        TextFormField(
                          controller:
                              controller
                                  .phoneController,
                          validator:
                              controller
                                  .validatePhone,
                          keyboardType:
                              TextInputType
                                  .phone,
                          decoration:
                              _inputDecoration(
                            label:
                                'Nomor HP',
                            icon: Icons
                                .phone_outlined,
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        SizedBox(
                          width:
                              double.infinity,
                          height: 52,
                          child:
                              FilledButton.icon(
                            onPressed: controller
                                    .isSaving
                                    .value
                                ? null
                                : controller
                                    .saveProfile,
                            style:
                                FilledButton
                                    .styleFrom(
                              backgroundColor:
                                  primary,
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  17,
                                ),
                              ),
                            ),
                            icon: controller
                                    .isSaving
                                    .value
                                ? const SizedBox(
                                    width:
                                        21,
                                    height:
                                        21,
                                    child:
                                        CircularProgressIndicator(
                                      color:
                                          Colors.white,
                                      strokeWidth:
                                          2,
                                    ),
                                  )
                                : const Icon(
                                    Icons
                                        .save_outlined,
                                  ),
                            label: Text(
                              controller
                                      .isSaving
                                      .value
                                  ? 'Menyimpan...'
                                  : 'Simpan Profil',
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight
                                        .w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                OutlinedButton.icon(
                  onPressed:
                      controller.logout,
                  style:
                      OutlinedButton.styleFrom(
                    foregroundColor:
                        const Color(
                      0xFFB85C70,
                    ),
                    side:
                        const BorderSide(
                      color: Color(
                        0xFFB85C70,
                      ),
                    ),
                    padding:
                        const EdgeInsets
                            .symmetric(
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout_rounded,
                  ),
                  label: const Text(
                    'Keluar dari Akun Admin',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    final selectedPhoto =
        controller.selectedPhoto.value;

    final String currentPhoto =
        controller.photoUrl;

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 105,
              height: 105,
              padding:
                  const EdgeInsets.all(4),
              decoration:
                  const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child:
                    selectedPhoto != null
                        ? Image.file(
                            File(
                              selectedPhoto
                                  .path,
                            ),
                            fit:
                                BoxFit.cover,
                          )
                        : currentPhoto
                                .isNotEmpty
                            ? Image.network(
                                currentPhoto,
                                fit: BoxFit
                                    .cover,
                                errorBuilder:
                                    (
                                  BuildContext
                                      context,
                                  Object
                                      error,
                                  StackTrace?
                                      stackTrace,
                                ) {
                                  return _photoPlaceholder();
                                },
                              )
                            : _photoPlaceholder(),
              ),
            ),

            Positioned(
              right: -3,
              bottom: 2,
              child: IconButton.filled(
                onPressed:
                    controller.isSaving.value
                        ? null
                        : () {
                            _showPhotoSource();
                          },
                style:
                    IconButton.styleFrom(
                  backgroundColor:
                      primary,
                  foregroundColor:
                      Colors.white,
                ),
                icon: const Icon(
                  Icons.camera_alt_rounded,
                  size: 19,
                ),
              ),
            ),
          ],
        ),

        if (selectedPhoto != null) ...[
          const SizedBox(
            height: 8,
          ),
          TextButton(
            onPressed:
                controller
                    .removeSelectedPhoto,
            child: const Text(
              'Batalkan Foto Baru',
            ),
          ),
        ],
      ],
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      color: lightPink,
      child: Center(
        child: Text(
          controller.firstLetter,
          style: const TextStyle(
            color: primary,
            fontSize: 38,
            fontWeight:
                FontWeight.w900,
          ),
        ),
      ),
    );
  }

  void _showPhotoSource() {
    Get.bottomSheet<void>(
      Container(
        padding:
            const EdgeInsets.fromLTRB(
          20,
          14,
          20,
          25,
        ),
        decoration:
            const BoxDecoration(
          color: background,
          borderRadius:
              BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Text(
                'Pilih Foto Admin',
                style: TextStyle(
                  color: darkText,
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              ListTile(
                leading: const Icon(
                  Icons
                      .photo_library_outlined,
                  color: primary,
                ),
                title: const Text(
                  'Pilih dari Galeri',
                ),
                onTap: () {
                  Get.back();

                  controller.pickPhoto(
                    ImageSource.gallery,
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons
                      .camera_alt_outlined,
                  color: primary,
                ),
                title: const Text(
                  'Ambil dari Kamera',
                ),
                onTap: () {
                  Get.back();

                  controller.pickPhoto(
                    ImageSource.camera,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      backgroundColor:
          Colors.transparent,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: softText,
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: primary,
      ),
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(17),
        borderSide: BorderSide.none,
      ),
      enabledBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(17),
        borderSide: BorderSide(
          color: softPurple.withValues(
            alpha: 0.55,
          ),
        ),
      ),
      focusedBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(17),
        borderSide:
            const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
  }
}