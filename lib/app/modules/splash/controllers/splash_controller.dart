import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../routes/app_pages.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final SessionController sessionController =
      Get.find<SessionController>();

  late final AnimationController animationController;

  late final Animation<double> fadeAnimation;
  late final Animation<double> scaleAnimation;
  late final Animation<double> progressAnimation;

  @override
  void onInit() {
    super.onInit();

    // Durasi splash 3 detik.
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // FADE
    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: const Interval(
        0.0,
        0.35,
        curve: Curves.easeOut,
      ),
    );

    // SCALE LOGO
    scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(
          0.0,
          0.40,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    // LOADING
    progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeInOut,
      ),
    );

    animationController.forward();
  }

  @override
  void onReady() {
    super.onReady();

    _checkAuthenticationAndNavigate();
  }

  // CEK SESSION
  Future<void> _checkAuthenticationAndNavigate() async {
    try {
      // Splash tampil minimal selama 3 detik.
      // Pada saat yang sama Firebase mengecek session login.
      await Future.wait<void>([
        Future<void>.delayed(
          const Duration(seconds: 3),
        ),
        sessionController
            .waitForInitialAuthentication()
            .timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            debugPrint(
              'Pemeriksaan sesi Firebase melewati batas waktu.',
            );
          },
        ),
      ]);

      // SUDAH LOGIN
      if (sessionController.isLoggedIn) {
        if (sessionController.isAdmin) {
          Get.offAllNamed(
            Routes.ADMIN_DASHBOARD,
          );

          return;
        }

        Get.offAllNamed(
          Routes.HOME,
        );

        return;
      }

      // BELUM LOGIN
      Get.offAllNamed(
        Routes.LOGIN,
      );
    } catch (error) {
      debugPrint(
        'Gagal memeriksa sesi pada Splash: $error',
      );

      Get.offAllNamed(
        Routes.LOGIN,
      );
    }
  }

  // DISPOSE
  @override
  void onClose() {
    animationController.dispose();

    super.onClose();
  }
}