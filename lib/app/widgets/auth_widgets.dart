import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthColors {
  static const background = Color(0xFFFBEFEF);
  static const lightPink = Color(0xFFFFE2E2);
  static const rosePink = Color(0xFFF5CBCB);
  static const purple = Color(0xFFC5B3D3);

  static const primary = Color(0xFF9B7BAD);
  static const text = Color(0xFF554652);
  static const secondaryText = Color(0xFF806F7A);
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.showBackButton = false,
  });

  final Widget child;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AuthColors.background,
              AuthColors.lightPink,
              AuthColors.rosePink,
              AuthColors.purple,
            ],
            stops: [0, 0.38, 0.72, 1],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: -70,
              right: -55,
              child: _AuthBubble(
                size: 190,
                color: Colors.white,
                opacity: 0.28,
              ),
            ),
            const Positioned(
              bottom: -90,
              left: -65,
              child: _AuthBubble(
                size: 220,
                color: AuthColors.lightPink,
                opacity: 0.35,
              ),
            ),
            const Positioned(
              top: 170,
              left: -35,
              child: _AuthBubble(
                size: 100,
                color: AuthColors.purple,
                opacity: 0.18,
              ),
            ),
            SafeArea(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      32,
                      24,
                      32,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            MediaQuery.sizeOf(context).height - 96,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 460,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                  if (showBackButton)
                    Positioned(
                      top: 8,
                      left: 12,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.40),
                        borderRadius: BorderRadius.circular(15),
                        child: IconButton(
                          onPressed: Get.back,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AuthColors.text,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                AuthColors.background,
                AuthColors.lightPink,
                AuthColors.rosePink,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.75),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AuthColors.text.withValues(alpha: 0.13),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_florist_rounded,
            size: 48,
            color: AuthColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'BuketKu',
          style: TextStyle(
            color: AuthColors.text,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AuthColors.text,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AuthColors.secondaryText,
            fontSize: 13.5,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.78),
        ),
        boxShadow: [
          BoxShadow(
            color: AuthColors.text.withValues(alpha: 0.11),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      style: const TextStyle(
        color: AuthColors.text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: AuthColors.primary,
        ),
        suffixIcon: suffixIcon,
        labelStyle: const TextStyle(
          color: AuthColors.secondaryText,
        ),
        hintStyle: TextStyle(
          color: AuthColors.secondaryText.withValues(alpha: 0.65),
          fontWeight: FontWeight.w400,
        ),
        errorMaxLines: 2,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.74),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0x33C5B3D3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AuthColors.primary,
            width: 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFD56D82),
          ),
        ),
      ),
    );
  }
}

class _AuthBubble extends StatelessWidget {
  const _AuthBubble({
    required this.size,
    required this.color,
    required this.opacity,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}