import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/admin_order_model.dart';
import '../../../models/product_model.dart';
import '../../../routes/app_pages.dart';
import '../../../services/admin_orders_service.dart';
import '../../../services/admin_products_service.dart';
import '../../../services/admin_service.dart';

class AdminDashboardController
    extends GetxController {
  final AdminProductsService
      _productsService =
      AdminProductsService();

  final AdminOrdersService
      _ordersService =
      AdminOrdersService();

  final AdminService _adminService =
      AdminService();

  final SessionController session =
      Get.find<SessionController>();

  final RxInt totalProducts = 0.obs;
  final RxInt totalOrders = 0.obs;
  final RxInt processingOrders = 0.obs;
  final RxInt shippedOrders = 0.obs;
  final RxInt completedOrders = 0.obs;
  final RxInt totalCustomers = 0.obs;
  final RxInt totalCategories = 0.obs;
  final RxInt totalRevenue = 0.obs;
  final RxInt unavailableProducts = 0.obs;

  final RxList<AdminOrderModel>
      recentOrders =
      <AdminOrderModel>[].obs;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  StreamSubscription<
          List<ProductModel>>?
      _productsSubscription;

  StreamSubscription<
          List<AdminOrderModel>>?
      _ordersSubscription;

  StreamSubscription<int>?
      _customersSubscription;

  StreamSubscription<int>?
      _categoriesSubscription;

  final Set<String> _loaded =
      <String>{};

  String get adminName {
    final String value =
        session.userName.trim();

    if (value.isEmpty ||
        value.toLowerCase() ==
            'pelanggan') {
      return 'Admin BuketKu';
    }

    return value;
  }

  String get adminEmail {
    return session.userEmail.trim();
  }

  String get adminPhotoUrl {
    return session.photoUrl.trim();
  }

  @override
  void onInit() {
    super.onInit();

    listenDashboard();
  }

  void listenDashboard() {
    _cancelSubscriptions();

    _loaded.clear();
    isLoading.value = true;
    errorMessage.value = '';

    _productsSubscription =
        _productsService
            .watchAllProducts()
            .listen(
      (List<ProductModel> products) {
        totalProducts.value =
            products.length;

        unavailableProducts.value =
            products.where(
          (ProductModel product) {
            return !product.isAvailable ||
                product.stock <= 0;
          },
        ).length;

        _markLoaded(
          'products',
        );
      },
      onError: _handleError,
    );

    _ordersSubscription =
        _ordersService
            .watchAllOrders()
            .listen(
      (List<AdminOrderModel> orders) {
        totalOrders.value =
            orders.length;

        processingOrders.value =
            orders.where(
          (AdminOrderModel item) {
            return item.order.orderStatus ==
                    'processing' ||
                item.order.orderStatus ==
                    'processed';
          },
        ).length;

        shippedOrders.value =
            orders.where(
          (AdminOrderModel item) {
            return item.order.orderStatus ==
                'shipped';
          },
        ).length;

        completedOrders.value =
            orders.where(
          (AdminOrderModel item) {
            return item.order.orderStatus ==
                'completed';
          },
        ).length;

        totalRevenue.value =
            orders
                .where(
                  (AdminOrderModel item) =>
                      item.order
                          .orderStatus ==
                      'completed',
                )
                .fold<int>(
                  0,
                  (
                    int total,
                    AdminOrderModel item,
                  ) {
                    return total +
                        item.order
                            .totalPrice;
                  },
                );

        recentOrders.assignAll(
          orders.take(3),
        );

        _markLoaded(
          'orders',
        );
      },
      onError: _handleError,
    );

    _customersSubscription =
        _adminService
            .watchTotalCustomers()
            .listen(
      (int value) {
        totalCustomers.value = value;

        _markLoaded(
          'customers',
        );
      },
      onError: _handleError,
    );

    _categoriesSubscription =
        _adminService
            .watchTotalUploadableCategories()
            .listen(
      (int value) {
        totalCategories.value = value;

        _markLoaded(
          'categories',
        );
      },
      onError: _handleError,
    );
  }

  void _markLoaded(
    String source,
  ) {
    _loaded.add(source);

    if (_loaded.length == 4) {
      isLoading.value = false;
    }
  }

  void _handleError(
    Object error,
  ) {
    debugPrint(
      'Admin dashboard error: $error',
    );

    errorMessage.value =
        'Dashboard admin belum berhasil dimuat.';

    isLoading.value = false;
  }

  Future<void> refreshDashboard() async {
    listenDashboard();

    await Future<void>.delayed(
      const Duration(
        milliseconds: 500,
      ),
    );
  }

  void openProducts() {
    Get.offAllNamed(
      Routes.ADMIN_PRODUCTS,
    );
  }

  void openOrders() {
    Get.offAllNamed(
      Routes.ADMIN_ORDERS,
    );
  }

  void openProfile() {
    Get.offAllNamed(
      Routes.ADMIN_PROFILE,
    );
  }

  String formatRupiah(
    int value,
  ) {
    final String formatted =
        value.toString().replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (Match match) =>
          '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  String formatOrderId(
    String value,
  ) {
    if (value.length <= 8) {
      return value.toUpperCase();
    }

    return value
        .substring(0, 8)
        .toUpperCase();
  }

  @override
  void onClose() {
    _cancelSubscriptions();

    super.onClose();
  }

  void _cancelSubscriptions() {
    _productsSubscription?.cancel();
    _ordersSubscription?.cancel();
    _customersSubscription?.cancel();
    _categoriesSubscription?.cancel();

    _productsSubscription = null;
    _ordersSubscription = null;
    _customersSubscription = null;
    _categoriesSubscription = null;
  }
}