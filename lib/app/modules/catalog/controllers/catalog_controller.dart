import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/category_model.dart';
import '../../../models/product_model.dart';
import '../../../routes/app_pages.dart';
import '../../../services/catalog_service.dart';

class CatalogController extends GetxController {
  // SERVICES
  final CatalogService _catalogService =
      CatalogService();

  final SessionController session =
      Get.find<SessionController>();

  // DATA
  final RxList<CategoryModel> categories =
      <CategoryModel>[].obs;

  final RxList<ProductModel> products =
      <ProductModel>[].obs;

  // LOADING
  final RxBool isLoadingCategories =
      true.obs;

  final RxBool isLoadingProducts =
      true.obs;

  // FILTER CATEGORY
  final RxString selectedCategoryId =
      ''.obs;

  // SEARCH
  final TextEditingController searchController =
      TextEditingController();

  final RxString searchKeyword =
      ''.obs;

  // SUBSCRIPTIONS
  StreamSubscription<List<CategoryModel>>?
      _categoriesSubscription;

  StreamSubscription<List<ProductModel>>?
      _productsSubscription;

  // INIT
  @override
  void onInit() {
    super.onInit();

    _listenCategories();
    _listenProducts();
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
        debugPrint(
          'Gagal membaca kategori: $error',
        );

        isLoadingCategories.value =
            false;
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
        debugPrint(
          'Gagal membaca produk: $error',
        );

        isLoadingProducts.value =
            false;
      },
    );
  }

  // FILTERED PRODUCTS
  List<ProductModel> get filteredProducts {
    Iterable<ProductModel> result =
        products;

    // CATEGORY FILTER
    if (selectedCategoryId
        .value
        .isNotEmpty) {
      result = result.where(
        (product) =>
            product.categoryId ==
            selectedCategoryId.value,
      );
    }

    // SEARCH FILTER
    final String keyword =
        searchKeyword.value
            .trim()
            .toLowerCase();

    if (keyword.isNotEmpty) {
      result = result.where(
        (product) {
          final String name =
              product.name.toLowerCase();

          final String description =
              product.description
                  .toLowerCase();

          return name.contains(
                keyword,
              ) ||
              description.contains(
                keyword,
              );
        },
      );
    }

    return result.toList();
  }

  // PRODUCT COUNT
  int get productCount {
    return filteredProducts.length;
  }

  // SELECT CATEGORY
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

  // CLEAR CATEGORY
  void clearCategory() {
    selectedCategoryId.value = '';
  }

  // SHOW ALL CATEGORIES
  // Digunakan oleh CatalogView
  void showAllCategories() {
    clearCategory();
  }

  // CHECK CATEGORY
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

  // CLEAR SEARCH
  void clearSearch() {
    searchController.clear();

    searchKeyword.value = '';
  }

  // OPEN PRODUCT DETAIL
  void openProduct(
    ProductModel product,
  ) {
    Get.toNamed(
      Routes.PRODUCT_DETAIL,
      arguments: product,
    );
  }

  // OPEN CART
  void openCart() {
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

  // OPEN ORDERS
  void openOrders() {
    final bool allowed =
        session.requireAuthentication(
      action:
          'melihat riwayat dan status pesanan',
    );

    if (!allowed) {
      return;
    }

    Get.offAllNamed(
      Routes.ORDERS,
    );
  }

  // OPEN PROFILE
  void openProfile() {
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

  // BOTTOM NAVIGATION
  void changeBottomNavigation(
    int index,
  ) {
    switch (index) {
      // BERANDA
      case 0:
        Get.offAllNamed(
          Routes.HOME,
        );
        break;

      // KATALOG
      case 1:
        // Sudah berada di halaman Katalog.
        break;

      // PESANAN
      case 2:
        openOrders();
        break;

      // PROFIL
      case 3:
        openProfile();
        break;
    }
  }

  // REFRESH
  Future<void> refreshCatalog() async {
    await Future<void>.delayed(
      const Duration(
        milliseconds: 400,
      ),
    );
  }

  // FORMAT RUPIAH
  String formatRupiah(
    int value,
  ) {
    final String number =
        value.toString();

    final String formatted =
        number.replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (match) =>
          '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  // DISPOSE
  @override
  void onClose() {
    _categoriesSubscription
        ?.cancel();

    _productsSubscription
        ?.cancel();

    searchController.dispose();

    super.onClose();
  }
}