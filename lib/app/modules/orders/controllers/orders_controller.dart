import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/order_model.dart';
import '../../../services/order_service.dart';

class OrdersController extends GetxController {
  // =========================================================
  // SERVICE
  // =========================================================

  final OrderService _orderService = OrderService();

  // =========================================================
  // DATA
  // =========================================================

  final RxList<OrderModel> orders = <OrderModel>[].obs;

  final RxBool isLoading = true.obs;

  final RxString errorMessage = ''.obs;

  // =========================================================
  // FILTER
  // =========================================================

  final RxString selectedFilter = 'Semua'.obs;

  final List<String> filters = const [
    'Semua',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  // =========================================================
  // SUBSCRIPTION
  // =========================================================

  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void onInit() {
    super.onInit();

    listenOrders();
  }

  // =========================================================
  // LISTEN USER ORDERS
  // =========================================================

  void listenOrders() {
    _ordersSubscription?.cancel();

    isLoading.value = true;
    errorMessage.value = '';

    _ordersSubscription =
        _orderService.watchUserOrders().listen(
      (
        List<OrderModel> data,
      ) {
        /*
         * Pesanan berstatus cancelled tidak ditampilkan
         * pada halaman customer, termasuk di filter Semua.
         */
        orders.assignAll(
          data.where(
            (
              OrderModel order,
            ) {
              return order.orderStatus !=
                  'cancelled';
            },
          ),
        );

        isLoading.value = false;
      },
      onError: (
        Object error,
      ) {
        debugPrint(
          'Gagal membaca pesanan: $error',
        );

        errorMessage.value =
            'Pesanan belum berhasil dimuat. '
            'Silakan coba lagi.';

        isLoading.value = false;
      },
    );
  }

  // =========================================================
  // CHANGE FILTER
  // =========================================================

  void changeFilter(
    String value,
  ) {
    if (!filters.contains(value)) {
      selectedFilter.value = 'Semua';

      return;
    }

    selectedFilter.value = value;
  }

  // =========================================================
  // FILTERED ORDERS
  // =========================================================

  List<OrderModel> get filteredOrders {
    final String filter =
        selectedFilter.value;

    if (filter == 'Semua') {
      return orders.toList();
    }

    return orders.where(
      (
        OrderModel order,
      ) {
        switch (filter) {
          case 'Diproses':
            return order.orderStatus ==
                    'processing' ||
                order.orderStatus ==
                    'processed';

          case 'Dikirim':
            return order.orderStatus ==
                'shipped';

          case 'Selesai':
            return order.orderStatus ==
                'completed';

          default:
            return true;
        }
      },
    ).toList();
  }

  // =========================================================
  // EMPTY
  // =========================================================

  bool get isEmpty {
    return orders.isEmpty;
  }

  bool get filteredIsEmpty {
    return filteredOrders.isEmpty;
  }

  // =========================================================
  // ORDER STATUS LABEL
  // =========================================================

  String getOrderStatusLabel(
    OrderModel order,
  ) {
    switch (order.orderStatus) {
      case 'processing':
      case 'processed':
        return 'Pesanan Diproses';

      case 'shipped':
        return 'Pesanan Dikirim';

      case 'completed':
        return 'Pesanan Selesai';

      default:
        return 'Status Pesanan';
    }
  }

  // =========================================================
  // PAYMENT STATUS LABEL
  // =========================================================

  String getPaymentStatusLabel(
    String status,
  ) {
    switch (status) {
      case 'proof_uploaded':
        return 'Bukti Pembayaran Terkirim';

      default:
        return 'Bukti Pembayaran Terkirim';
    }
  }

  // =========================================================
  // ORDER STATUS COLOR
  // =========================================================

  Color getOrderStatusColor(
    OrderModel order,
  ) {
    switch (order.orderStatus) {
      case 'processing':
      case 'processed':
        return const Color(
          0xFF9678A8,
        );

      case 'shipped':
        return const Color(
          0xFF6387A6,
        );

      case 'completed':
        return const Color(
          0xFF5E8F73,
        );

      default:
        return const Color(
          0xFF806F7A,
        );
    }
  }

  // =========================================================
  // ORDER STATUS BACKGROUND
  // =========================================================

  Color getOrderStatusBackground(
    OrderModel order,
  ) {
    return getOrderStatusColor(
      order,
    ).withValues(
      alpha: 0.12,
    );
  }

  // =========================================================
  // TOTAL ITEMS
  // =========================================================

  String getItemSummary(
    OrderModel order,
  ) {
    final int productCount =
        order.items.length;

    final int quantity =
        order.totalQuantity;

    return '$productCount produk • $quantity item';
  }

  // =========================================================
  // FORMAT ORDER ID
  // =========================================================

  String formatOrderId(
    String orderId,
  ) {
    if (orderId.length <= 8) {
      return orderId.toUpperCase();
    }

    return orderId
        .substring(
          0,
          8,
        )
        .toUpperCase();
  }

  // =========================================================
  // FORMAT DATE
  // =========================================================

  String formatDate(
    DateTime? date,
  ) {
    if (date == null) {
      return '-';
    }

    const List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final String day =
        date.day.toString().padLeft(
              2,
              '0',
            );

    final String month =
        months[date.month - 1];

    final String year =
        date.year.toString();

    final String hour =
        date.hour.toString().padLeft(
              2,
              '0',
            );

    final String minute =
        date.minute.toString().padLeft(
              2,
              '0',
            );

    return '$day $month $year, $hour:$minute';
  }

  // =========================================================
  // FORMAT RUPIAH
  // =========================================================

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
      (
        Match match,
      ) {
        return '${match[1]}.';
      },
    );

    return 'Rp$formatted';
  }

  // =========================================================
  // REFRESH
  // =========================================================

  Future<void> refreshOrders() async {
    listenOrders();

    await Future<void>.delayed(
      const Duration(
        milliseconds: 500,
      ),
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void onClose() {
    _ordersSubscription?.cancel();

    super.onClose();
  }
}