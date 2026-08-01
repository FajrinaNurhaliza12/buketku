import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/auth_widgets.dart';
import '../controllers/login_controller.dart';

class LoginView
    extends GetView<LoginController> {
  const LoginView({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return AuthScaffold(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          const AuthBrandHeader(
            title: 'Selamat Datang',
            subtitle:
                'Masuk untuk memesan buket dan memantau perkembangan pesananmu.',
          ),

          const SizedBox(
            height: 28,
          ),

          AuthCard(
            child: Form(
              key: controller.formKey,
              child: Column(
                children: [
                  // EMAIL
                  AuthTextField(
                    controller:
                        controller.emailController,
                    label: 'Email',
                    hint: 'contoh@email.com',
                    icon: Icons
                        .alternate_email_rounded,
                    keyboardType:
                        TextInputType.emailAddress,
                    textInputAction:
                        TextInputAction.next,
                    validator:
                        controller.validateEmail,
                  ),

                  const SizedBox(
                    height: 15,
                  ),

                  // PASSWORD
                  Obx(
                    () {
                      return AuthTextField(
                        controller: controller
                            .passwordController,
                        label: 'Password',
                        hint: 'Minimal 6 karakter',
                        icon: Icons
                            .lock_outline_rounded,
                        textInputAction:
                            TextInputAction.done,
                        obscureText: controller
                            .isPasswordHidden.value,
                        validator: controller
                            .validatePassword,
                        suffixIcon: IconButton(
                          onPressed: controller
                              .togglePasswordVisibility,
                          icon: Icon(
                            controller
                                    .isPasswordHidden
                                    .value
                                ? Icons
                                    .visibility_off_outlined
                                : Icons
                                    .visibility_outlined,
                            color: AuthColors
                                .secondaryText,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  // FORGOT PASSWORD
                  Align(
                    alignment:
                        Alignment.centerRight,
                    child: TextButton(
                      onPressed: controller
                          .openForgotPassword,
                      child: const Text(
                        'Lupa kata sandi?',
                        style: TextStyle(
                          color:
                              AuthColors.primary,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  // LOGIN EMAIL
                  Obx(
                    () {
                      return SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed:
                              controller.isLoading
                                  ? null
                                  : controller
                                      .loginWithEmail,
                          style:
                              FilledButton.styleFrom(
                            backgroundColor:
                                AuthColors.primary,
                            disabledBackgroundColor:
                                AuthColors.primary
                                    .withValues(
                              alpha: 0.45,
                            ),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                18,
                              ),
                            ),
                          ),
                          child: controller
                                  .isLoadingEmail
                                  .value
                              ? const SizedBox(
                                  width: 23,
                                  height: 23,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth:
                                        2.6,
                                    color:
                                        Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .center,
                                  children: [
                                    Text(
                                      'Masuk',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight:
                                            FontWeight
                                                .w800,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 9,
                                    ),
                                    Icon(
                                      Icons
                                          .arrow_forward_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  // DIVIDER
                  const Row(
                    children: [
                      Expanded(
                        child: Divider(),
                      ),
                      Padding(
                        padding:
                            EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        child: Text(
                          'atau',
                          style: TextStyle(
                            color: AuthColors
                                .secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  // GOOGLE SIGN-IN
                  Obx(
                    () {
                      return SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed:
                              controller.isLoading
                                  ? null
                                  : controller
                                      .loginWithGoogle,
                          style:
                              OutlinedButton.styleFrom(
                            foregroundColor:
                                AuthColors.text,
                            backgroundColor:
                                Colors.white
                                    .withValues(
                              alpha: 0.82,
                            ),
                            side:
                                const BorderSide(
                              color:
                                  AuthColors.purple,
                            ),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                18,
                              ),
                            ),
                          ),
                          child: controller
                                  .isLoadingGoogle
                                  .value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth:
                                        2.5,
                                    color: AuthColors
                                        .primary,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .center,
                                  children: [
                                    _GoogleLetterLogo(),
                                    SizedBox(
                                      width: 12,
                                    ),
                                    Text(
                                      'Masuk dengan Google',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight:
                                            FontWeight
                                                .w800,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  // MODE TAMU
                  Obx(
                    () {
                      return SizedBox(
                        width: double.infinity,
                        height: 52,
                        child:
                            OutlinedButton.icon(
                          onPressed:
                              controller.isLoading
                                  ? null
                                  : controller
                                      .continueAsGuest,
                          icon: const Icon(
                            Icons
                                .person_outline_rounded,
                          ),
                          label: const Text(
                            'Lanjut sebagai Tamu',
                            style: TextStyle(
                              fontWeight:
                                  FontWeight
                                      .w800,
                            ),
                          ),
                          style:
                              OutlinedButton.styleFrom(
                            foregroundColor:
                                AuthColors.primary,
                            backgroundColor:
                                AuthColors.background
                                    .withValues(
                              alpha: 0.40,
                            ),
                            side:
                                const BorderSide(
                              color:
                                  AuthColors.purple,
                            ),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                18,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(
            height: 22,
          ),

          // REGISTER
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              const Text(
                'Belum memiliki akun?',
                style: TextStyle(
                  color:
                      AuthColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              TextButton(
                onPressed:
                    controller.openRegister,
                child: const Text(
                  'Daftar sekarang',
                  style: TextStyle(
                    color:
                        AuthColors.primary,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const Text(
            'Data akun dikelola dengan aman melalui Firebase Authentication.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color:
                  AuthColors.secondaryText,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

// GOOGLE LETTER LOGO
class _GoogleLetterLogo
    extends StatelessWidget {
  const _GoogleLetterLogo();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(
            0xFFE2E2E2,
          ),
        ),
      ),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(
            0xFF4285F4,
          ),
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}