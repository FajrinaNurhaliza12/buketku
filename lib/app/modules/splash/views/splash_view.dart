import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  static const Color softWhite = Color(0xFFFBEFEF);
  static const Color lightPink = Color(0xFFFFE2E2);
  static const Color rosePink = Color(0xFFF5CBCB);
  static const Color softPurple = Color(0xFFC5B3D3);

  static const Color primaryColor = Color(0xFF9678A8);
  static const Color darkText = Color(0xFF554652);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: controller.animationController,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  softWhite,
                  lightPink,
                  rosePink,
                  softPurple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Center(
                child: FadeTransition(
                  opacity: controller.fadeAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // LOGO
                      ScaleTransition(
                        scale: controller.scaleAnimation,
                        child: _buildLogo(),
                      ),

                      const SizedBox(height: 26),

                      // NAMA APLIKASI
                      ShaderMask(
                        shaderCallback: (bounds) {
                          return const LinearGradient(
                            colors: [
                              Color(0xFF9678A8),
                              Color(0xFFD88EA6),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ).createShader(bounds);
                        },
                        blendMode: BlendMode.srcIn,
                        child: const Text(
                          'BuketKu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 38),

                      // LOADING
                      _buildLoading(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // LOGO
  Widget _buildLogo() {
    return Container(
      width: 135,
      height: 135,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.42),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.75),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              softWhite,
              lightPink,
              rosePink,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Icon(
          Icons.local_florist_rounded,
          size: 65,
          color: primaryColor,
        ),
      ),
    );
  }

  // LOADING
  Widget _buildLoading() {
    return Container(
      width: 150,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: LinearProgressIndicator(
          value: controller.progressAnimation.value,
          minHeight: 8,
          backgroundColor: Colors.transparent,
          valueColor: const AlwaysStoppedAnimation<Color>(
            primaryColor,
          ),
        ),
      ),
    );
  }
}