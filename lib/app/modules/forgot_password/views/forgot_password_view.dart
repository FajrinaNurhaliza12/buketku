import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/forgot_password_controller.dart';

class ForgotPasswordView
    extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({
    super.key,
  });

  // COLORS
  static const Color backgroundColor = Color(
    0xFFFBEFEF,
  );

  static const Color lightPink = Color(
    0xFFFFE2E2,
  );

  static const Color rosePink = Color(
    0xFFF5CBCB,
  );

  static const Color softPurple = Color(
    0xFFC5B3D3,
  );

  static const Color primaryColor = Color(
    0xFF9678A8,
  );

  static const Color darkText = Color(
    0xFF554652,
  );

  static const Color secondaryText = Color(
    0xFF806F7A,
  );

  static const Color errorColor = Color(
    0xFFB85C70,
  );

  // BUILD
  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // BACKGROUND DECORATION
          Positioned(
            top: -80,
            right: -65,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: softPurple.withValues(
                  alpha: 0.23,
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            bottom: 90,
            left: -85,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: rosePink.withValues(
                  alpha: 0.22,
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // CONTENT
          SafeArea(
            child: SingleChildScrollView(
              physics:
                  const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                14,
                20,
                30,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _buildBackButton(),

                  const SizedBox(
                    height: 28,
                  ),

                  _buildHeader(),

                  const SizedBox(
                    height: 28,
                  ),

                  Obx(
                    () {
                      if (controller
                          .isEmailSent.value) {
                        return _buildSuccessCard();
                      }

                      return _buildResetForm();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BACK BUTTON
  Widget _buildBackButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: controller.backToLogin,
        borderRadius: BorderRadius.circular(
          16,
        ),
        child: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white.withValues(
              alpha: 0.85,
            ),
            borderRadius: BorderRadius.circular(
              16,
            ),
            border: Border.all(
              color: softPurple.withValues(
                alpha: 0.35,
              ),
            ),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primaryColor,
            size: 18,
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                lightPink,
                rosePink,
                softPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(
              25,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(
                  alpha: 0.16,
                ),
                blurRadius: 22,
                offset: const Offset(
                  0,
                  10,
                ),
              ),
            ],
          ),
          child: const Icon(
            Icons.lock_reset_rounded,
            color: primaryColor,
            size: 39,
          ),
        ),

        const SizedBox(
          height: 20,
        ),

        const Text(
          'Lupa Kata Sandi?',
          style: TextStyle(
            color: darkText,
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(
          height: 8,
        ),

        const Text(
          'Masukkan email akun BuketKu. '
          'Kami akan mengirim tautan untuk membuat kata sandi baru.',
          style: TextStyle(
            color: secondaryText,
            fontSize: 13,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  // RESET FORM
  Widget _buildResetForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        20,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.88,
        ),
        borderRadius: BorderRadius.circular(
          26,
        ),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.35,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(
              alpha: 0.05,
            ),
            blurRadius: 18,
            offset: const Offset(
              0,
              8,
            ),
          ),
        ],
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Email Akun',
              style: TextStyle(
                color: darkText,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(
              height: 9,
            ),

            TextFormField(
              controller:
                  controller.emailController,
              validator:
                  controller.validateEmail,
              keyboardType:
                  TextInputType.emailAddress,
              textInputAction:
                  TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              onFieldSubmitted: (_) {
                controller
                    .sendResetPasswordEmail();
              },
              style: const TextStyle(
                color: darkText,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText:
                    'contoh@email.com',
                hintStyle: TextStyle(
                  color:
                      secondaryText.withValues(
                    alpha: 0.65,
                  ),
                  fontSize: 12,
                ),
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: primaryColor,
                ),
                filled: true,
                fillColor:
                    backgroundColor.withValues(
                  alpha: 0.58,
                ),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                  borderSide:
                      BorderSide.none,
                ),
                enabledBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                  borderSide: BorderSide(
                    color:
                        softPurple.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                focusedBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                  borderSide:
                      const BorderSide(
                    color: primaryColor,
                    width: 1.4,
                  ),
                ),
                errorBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                  borderSide:
                      const BorderSide(
                    color: errorColor,
                  ),
                ),
                focusedErrorBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                  borderSide:
                      const BorderSide(
                    color: errorColor,
                    width: 1.4,
                  ),
                ),
              ),
            ),

            Obx(
              () {
                final String error =
                    controller
                        .errorMessage.value;

                if (error.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(
                    top: 13,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(
                      13,
                    ),
                    decoration: BoxDecoration(
                      color: lightPink,
                      borderRadius:
                          BorderRadius.circular(
                        15,
                      ),
                      border: Border.all(
                        color:
                            errorColor.withValues(
                          alpha: 0.35,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons
                              .error_outline_rounded,
                          color: errorColor,
                          size: 20,
                        ),

                        const SizedBox(
                          width: 9,
                        ),

                        Expanded(
                          child: Text(
                            error,
                            style:
                                const TextStyle(
                              color: errorColor,
                              fontSize: 11,
                              height: 1.45,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(
              height: 19,
            ),

            Obx(
              () {
                final bool loading =
                    controller.isLoading.value;

                return SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: loading
                        ? null
                        : controller
                            .sendResetPasswordEmail,
                    style:
                        FilledButton.styleFrom(
                      backgroundColor:
                          primaryColor,
                      disabledBackgroundColor:
                          softPurple,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          17,
                        ),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                                CircularProgressIndicator(
                              color:
                                  Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                            children: [
                              Icon(
                                Icons
                                    .send_outlined,
                                size: 19,
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              Text(
                                'Kirim Tautan Reset',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                      FontWeight
                                          .w900,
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

            const Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: secondaryText,
                  size: 18,
                ),
                SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Text(
                    'Tautan reset akan dikirim oleh Firebase. '
                    'Periksa folder Spam jika email tidak terlihat di Kotak Masuk.',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 10.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // SUCCESS CARD
  Widget _buildSuccessCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        23,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.90,
        ),
        borderRadius: BorderRadius.circular(
          27,
        ),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.40,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(
              alpha: 0.05,
            ),
            blurRadius: 18,
            offset: const Offset(
              0,
              8,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  lightPink,
                  rosePink,
                  softPurple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color:
                      primaryColor.withValues(
                    alpha: 0.15,
                  ),
                  blurRadius: 20,
                  offset: const Offset(
                    0,
                    9,
                  ),
                ),
              ],
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              color: primaryColor,
              size: 42,
            ),
          ),

          const SizedBox(
            height: 19,
          ),

          const Text(
            'Periksa Email Kamu',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 9,
          ),

          const Text(
            'Jika email tersebut terhubung dengan akun BuketKu, '
            'tautan pengaturan ulang kata sandi akan dikirim ke:',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),

          const SizedBox(
            height: 13,
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(
                15,
              ),
            ),
            child: Obx(
              () {
                return Text(
                  controller.sentEmail.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                );
              },
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          SizedBox(
            width: double.infinity,
            height: 51,
            child: FilledButton(
              onPressed: controller.backToLogin,
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    17,
                  ),
                ),
              ),
              child: const Text(
                'Kembali ke Login',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Obx(
            () {
              final bool loading =
                  controller.isLoading.value;

              return TextButton(
                onPressed: loading
                    ? null
                    : controller
                        .resendResetPasswordEmail,
                child: loading
                    ? const Text(
                        'Mengirim ulang...',
                      )
                    : const Text(
                        'Kirim Ulang Email',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
              );
            },
          ),

          TextButton(
            onPressed:
                controller.changeEmail,
            child: const Text(
              'Gunakan Email Lain',
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}