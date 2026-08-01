import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/auth_widgets.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBackButton: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 26),
          const AuthBrandHeader(
            title: 'Buat Akun Baru',
            subtitle:
                'Daftar untuk memesan buket, menyimpan alamat, dan memantau status pesanan.',
          ),
          const SizedBox(height: 28),
          AuthCard(
            child: Form(
              key: controller.formKey,
              child: Column(
                children: [
                  AuthTextField(
                    controller: controller.nameController,
                    label: 'Nama lengkap',
                    hint: 'Masukkan nama lengkap',
                    icon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    validator: controller.validateName,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: controller.phoneController,
                    label: 'Nomor telepon',
                    hint: 'Contoh: 081234567890',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: controller.validatePhone,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: controller.emailController,
                    label: 'Email',
                    hint: 'contoh@email.com',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: controller.validateEmail,
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => AuthTextField(
                      controller: controller.passwordController,
                      label: 'Password',
                      hint: 'Minimal 6 karakter',
                      icon: Icons.lock_outline_rounded,
                      textInputAction: TextInputAction.next,
                      obscureText:
                          controller.isPasswordHidden.value,
                      validator: controller.validatePassword,
                      suffixIcon: IconButton(
                        onPressed:
                            controller.togglePasswordVisibility,
                        icon: Icon(
                          controller.isPasswordHidden.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AuthColors.secondaryText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => AuthTextField(
                      controller:
                          controller.confirmPasswordController,
                      label: 'Konfirmasi password',
                      hint: 'Ulangi password',
                      icon: Icons.lock_reset_rounded,
                      textInputAction: TextInputAction.done,
                      obscureText:
                          controller.isConfirmPasswordHidden.value,
                      validator:
                          controller.validateConfirmPassword,
                      suffixIcon: IconButton(
                        onPressed: controller
                            .toggleConfirmPasswordVisibility,
                        icon: Icon(
                          controller.isConfirmPasswordHidden.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AuthColors.secondaryText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.register,
                        style: FilledButton.styleFrom(
                          backgroundColor: AuthColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: controller.isLoading.value
                            ? const SizedBox(
                                width: 23,
                                height: 23,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.6,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Buat Akun',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 9),
                                  Icon(
                                    Icons.person_add_alt_1_rounded,
                                    size: 20,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Sudah memiliki akun?',
                style: TextStyle(
                  color: AuthColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              TextButton(
                onPressed: controller.openLogin,
                child: const Text(
                  'Masuk',
                  style: TextStyle(
                    color: AuthColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}