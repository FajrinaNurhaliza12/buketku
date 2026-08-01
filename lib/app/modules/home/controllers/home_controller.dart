import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/category_model.dart';
import '../../../models/product_model.dart';
import '../../../routes/app_pages.dart';
import '../../../services/catalog_service.dart';

class HomeController extends GetxController {
  // SERVICES
  final SessionController session =
      Get.find<SessionController>();

  final CatalogService _catalogService =
      CatalogService();

  // SCAFFOLD / DRAWER
  final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  // FIRESTORE DATA
  final RxList<CategoryModel> categories =
      <CategoryModel>[].obs;

  final RxList<ProductModel> products =
      <ProductModel>[].obs;

  final RxList<ProductModel> popularProducts =
      <ProductModel>[].obs;

  // LOADING
  final RxBool isLoadingCategories =
      true.obs;

  final RxBool isLoadingProducts =
      true.obs;

  final RxBool isLoadingPopularProducts =
      true.obs;

  // CATEGORY FILTER
  final RxString selectedCategoryId =
      ''.obs;

  // SEARCH
  final TextEditingController searchController =
      TextEditingController();

  final RxString searchKeyword =
      ''.obs;

  // STREAM SUBSCRIPTIONS
  StreamSubscription<List<CategoryModel>>?
      _categoriesSubscription;

  StreamSubscription<List<ProductModel>>?
      _productsSubscription;

  StreamSubscription<List<ProductModel>>?
      _popularProductsSubscription;

  // INIT
  @override
  void onInit() {
    super.onInit();

    _listenCategories();
    _listenProducts();
    _listenPopularProducts();
  }

  // LISTEN CATEGORIES
  void _listenCategories() {
    isLoadingCategories.value = true;

    _categoriesSubscription =
        _catalogService
            .watchCategories()
            .listen(
      (data) {
        categories.assignAll(data);

        isLoadingCategories.value =
            false;
      },
      onError: (error) {
        isLoadingCategories.value =
            false;

        debugPrint(
          'Gagal mengambil categories: $error',
        );
      },
    );
  }

  // LISTEN PRODUCTS
  void _listenProducts() {
    isLoadingProducts.value = true;

    _productsSubscription =
        _catalogService
            .watchProducts()
            .listen(
      (data) {
        products.assignAll(data);

        isLoadingProducts.value =
            false;
      },
      onError: (error) {
        isLoadingProducts.value =
            false;

        debugPrint(
          'Gagal mengambil products: $error',
        );
      },
    );
  }
  
  // LISTEN POPULAR PRODUCTS
  void _listenPopularProducts() {
    isLoadingPopularProducts.value =
        true;

    _popularProductsSubscription =
        _catalogService
            .watchPopularProducts()
            .listen(
      (data) {
        popularProducts.assignAll(
          data,
        );

        isLoadingPopularProducts.value =
            false;
      },
      onError: (error) {
        isLoadingPopularProducts.value =
            false;

        debugPrint(
          'Gagal mengambil popular products: $error',
        );
      },
    );
  }

  // FILTER PRODUCTS
  List<ProductModel> get filteredProducts {
    Iterable<ProductModel> result =
        products;

    // FILTER CATEGORY
    if (selectedCategoryId
        .value
        .isNotEmpty) {
      result = result.where(
        (product) =>
            product.categoryId ==
            selectedCategoryId.value,
      );
    }

    // FILTER SEARCH
    final String keyword =
        searchKeyword.value
            .trim()
            .toLowerCase();

    if (keyword.isNotEmpty) {
      result = result.where(
        (product) =>
            product.name
                .toLowerCase()
                .contains(keyword) ||
            product.description
                .toLowerCase()
                .contains(keyword),
      );
    }

    return result.toList();
  }

  // HOME PRODUCTS
  // Maksimal empat produk pada halaman Home
  List<ProductModel> get homeProducts {
    return filteredProducts
        .take(4)
        .toList();
  }
  
  // FILTERED PRODUCT COUNT
  int get filteredProductCount {
    return filteredProducts.length;
  }

  // CATEGORY
  void selectCategory(
    String categoryId,
  ) {
    if (selectedCategoryId.value ==
        categoryId) {
      selectedCategoryId.value = '';

      return;
    }

    selectedCategoryId.value =
        categoryId;
  }

  void clearCategory() {
    selectedCategoryId.value = '';
  }

  bool isCategorySelected(
    String categoryId,
  ) {
    return selectedCategoryId.value ==
        categoryId;
  }

  // SEARCH
  void searchProduct(
    String value,
  ) {
    searchKeyword.value = value;
  }

  void clearSearch() {
    searchController.clear();

    searchKeyword.value = '';
  }

  // DRAWER
  void openDrawer() {
    scaffoldKey.currentState
        ?.openDrawer();
  }

  void closeDrawer() {
    scaffoldKey.currentState
        ?.closeDrawer();
  }

  // HOME
  // Digunakan oleh menu Beranda pada Drawer
  void openHome() {
    closeDrawer();
  }

  // LOGIN
  void openLogin() {
    closeDrawer();

    Get.toNamed(
      Routes.LOGIN,
    );
  }

  // REGISTER
  void openRegister() {
    closeDrawer();

    Get.toNamed(
      Routes.REGISTER,
    );
  }

  // PROFILE
  void openProfile() {
    closeDrawer();

    final bool allowed =
        session.requireAuthentication(
      action:
          'membuka dan mengelola profil',
    );

    if (!allowed) {
      return;
    }

    Get.offAllNamed(
      Routes.PROFILE,
    );
  }

  // ORDERS
  void openOrders() {
    closeDrawer();

    // HARUS LOGIN
    final bool allowed =
        session.requireAuthentication(
      action:
          'melihat riwayat dan status pesanan',
    );

    if (!allowed) {
      return;
    }

    // BUKA HALAMAN PESANAN
    Get.offAllNamed(
      Routes.ORDERS,
    );
  }

  // CART
  void openCart() {
    closeDrawer();

    final bool allowed =
        session.requireAuthentication(
      action:
          'membuka keranjang belanja',
    );

    if (!allowed) {
      return;
    }

    Get.toNamed(
      Routes.CART,
    );
  }

  // CATALOG
  void openCatalog() {
    closeDrawer();

    Get.offAllNamed(
      Routes.CATALOG,
    );
  }

  // ABOUT
  void openAbout() {
    closeDrawer();

    Get.snackbar(
      'BuketKu',
      'Informasi aplikasi akan dibuat kemudian.',
      snackPosition:
          SnackPosition.TOP,
    );
  }

  // SEARCH ACTION
  void openSearch() {
    Get.snackbar(
      'Cari Buket',
      'Kamu dapat mencari produk berdasarkan nama atau deskripsi.',
      snackPosition:
          SnackPosition.TOP,
    );
  }

  // CHECKOUT
  void openCheckout() {
    final bool allowed =
        session.requireAuthentication(
      action:
          'melakukan pemesanan dan checkout',
    );

    if (!allowed) {
      return;
    }

    Get.toNamed(
      Routes.CHECKOUT,
    );
  }

  // LOGOUT
  void showLogoutConfirmation() {
    closeDrawer();

    Get.dialog<void>(
      AlertDialog(
        backgroundColor:
            const Color(
          0xFFFBEFEF,
        ),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            26,
          ),
        ),
        title: const Column(
          children: [
            CircleAvatar(
              radius: 31,
              backgroundColor:
                  Color(
                0xFFFFE2E2,
              ),
              child: Icon(
                Icons.logout_rounded,
                color: Color(
                  0xFF9678A8,
                ),
                size: 30,
              ),
            ),

            SizedBox(height: 14),

            Text(
              'Keluar dari Akun?',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color: Color(
                  0xFF554652,
                ),
                fontWeight:
                    FontWeight.w800,
                fontSize: 19,
              ),
            ),
          ],
        ),
        content: const Text(
          'Kamu harus masuk kembali untuk melihat profil, pesanan, dan melakukan checkout.',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            color: Color(
              0xFF806F7A,
            ),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'Batal',
            ),
          ),

          FilledButton(
            onPressed: () async {
              Get.back();

              await session.logout();
            },
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFF9678A8,
              ),
            ),
            child: const Text(
              'Keluar',
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION
  void changeBottomNavigation(
    int index,
  ) {
    switch (index) {
      case 0:
        // Sudah berada di halaman Beranda.
        break;

      case 1:
        openCatalog();
        break;

      case 2:
        openOrders();
        break;

      case 3:
        openProfile();
        break;
    }
  }

  // DISPOSE
  @override
  void onClose() {
    _categoriesSubscription?.cancel();

    _productsSubscription?.cancel();

    _popularProductsSubscription
        ?.cancel();

    searchController.dispose();

    super.onClose();
  }
}