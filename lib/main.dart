import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/controllers/session_controller.dart';
import 'app/modules/cart/controllers/cart_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/services/auth_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // GLOBAL SERVICES
    Get.put<AuthService>(
      AuthService(),
      permanent: true,
    );

    Get.put<SessionController>(
      SessionController(),
      permanent: true,
    );

    // CartController hanya dibuat satu kali untuk seluruh app.
    // Home, detail produk, cart, checkout, dan payment
    // akan memakai instance yang sama.
    Get.put<CartController>(
      CartController(),
      permanent: true,
    );

    runApp(
      const BuketKuApp(),
    );
  } catch (error, stackTrace) {
    debugPrint(
      'Firebase initialization error: $error',
    );

    debugPrintStack(
      stackTrace: stackTrace,
    );

    runApp(
      FirebaseInitializationErrorApp(
        message: error.toString(),
      ),
    );
  }
}

class BuketKuApp extends StatelessWidget {
  const BuketKuApp({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return GetMaterialApp(
      title: 'BuketKu',
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(
        milliseconds: 300,
      ),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(
          0xFFFBEFEF,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(
            0xFFC5B3D3,
          ),
          primary: const Color(
            0xFF9678A8,
          ),
          secondary: const Color(
            0xFFF5CBCB,
          ),
          surface: const Color(
            0xFFFBEFEF,
          ),
        ),
        inputDecorationTheme:
            InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(
            alpha: 0.78,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              18,
            ),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class FirebaseInitializationErrorApp
    extends StatelessWidget {
  const FirebaseInitializationErrorApp({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(
    BuildContext context,
  ) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(
          0xFFFBEFEF,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(
                28,
              ),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  maxWidth: 460,
                ),
                padding: const EdgeInsets.all(
                  24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.78,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    28,
                  ),
                  border: Border.all(
                    color: const Color(
                      0xFFC5B3D3,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration:
                          const BoxDecoration(
                        color: Color(
                          0xFFFFE2E2,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.cloud_off_rounded,
                        color: Color(
                          0xFF9678A8,
                        ),
                        size: 43,
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    const Text(
                      'BuketKu belum dapat dijalankan',
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        color: Color(
                          0xFF554652,
                        ),
                        fontSize: 21,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    const Text(
                      'Terjadi masalah saat menghubungkan aplikasi dengan Firebase.',
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        color: Color(
                          0xFF806F7A,
                        ),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      width: double.infinity,
                      padding:
                          const EdgeInsets.all(
                        14,
                      ),
                      decoration:
                          BoxDecoration(
                        color: const Color(
                          0xFFFBEFEF,
                        ),
                        borderRadius:
                            BorderRadius
                                .circular(
                          16,
                        ),
                      ),
                      child: Text(
                        message,
                        textAlign:
                            TextAlign.center,
                        style:
                            const TextStyle(
                          color: Color(
                            0xFF806F7A,
                          ),
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}