import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/admin_order_model.dart';
import '../../../models/order_model.dart';
import '../../../services/admin_orders_service.dart';

class AdminOrdersController extends GetxController {
  // =========================================================
  // SERVICE
  // =========================================================

  final AdminOrdersService _service =
      AdminOrdersService();

  // =========================================================
  // ORDERS
  // =========================================================

  final RxList<AdminOrderModel> orders =
      <AdminOrderModel>[].obs;

  final RxBool isLoading =
      true.obs;

  final RxString errorMessage =
      ''.obs;

  // =========================================================
  // FILTER & SEARCH
  // =========================================================

  final RxString selectedFilter =
      'Semua'.obs;

  final RxString searchKeyword =
      ''.obs;

  final TextEditingController searchController =
      TextEditingController();

  final List<String> filters =
      const <String>[
    'Semua',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  // =========================================================
  // PROCESSING STATUS
  // =========================================================

  final RxString processingOrderId =
      ''.obs;

  // =========================================================
  // SUBSCRIPTION
  // =========================================================

  StreamSubscription<List<AdminOrderModel>>?
      _subscription;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void onInit() {
    super.onInit();

    listenOrders();
  }

  // =========================================================
  // LISTEN ORDERS
  // =========================================================

  void listenOrders() {
    _subscription?.cancel();

    isLoading.value = true;
    errorMessage.value = '';

    _subscription =
        _service.watchAllOrders().listen(
      (List<AdminOrderModel> data) {
        orders.assignAll(data);

        isLoading.value = false;
        errorMessage.value = '';
      },
      onError: (Object error) {
        debugPrint(
          'Admin orders error: $error',
        );

        errorMessage.value =
            'Pesanan pelanggan belum berhasil dimuat.';

        isLoading.value = false;
      },
    );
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
  // SEARCH
  // =========================================================

  void search(
    String value,
  ) {
    searchKeyword.value =
        value.trim().toLowerCase();
  }

  void clearSearch() {
    searchController.clear();

    searchKeyword.value = '';
  }

  // =========================================================
  // FILTER
  // =========================================================

  void changeFilter(
    String value,
  ) {
    if (!filters.contains(value)) {
      return;
    }

    selectedFilter.value = value;
  }

  // =========================================================
  // FILTERED ORDERS
  // =========================================================

  List<AdminOrderModel> get filteredOrders {
    final String filter =
        selectedFilter.value;

    final String keyword =
        searchKeyword.value;

    return orders.where(
      (AdminOrderModel item) {
        final OrderModel order =
            item.order;

        bool matchesFilter = true;

        switch (filter) {
          case 'Diproses':
            matchesFilter =
                order.orderStatus ==
                        'processing' ||
                    order.orderStatus ==
                        'processed';
            break;

          case 'Dikirim':
            matchesFilter =
                order.orderStatus ==
                    'shipped';
            break;

          case 'Selesai':
            matchesFilter =
                order.orderStatus ==
                    'completed';
            break;

          case 'Semua':
          default:
            matchesFilter = true;
            break;
        }

        if (!matchesFilter) {
          return false;
        }

        if (keyword.isEmpty) {
          return true;
        }

        final bool customerMatch =
            item.displayCustomerName
                .toLowerCase()
                .contains(keyword);

        final bool emailMatch =
            item.displayCustomerEmail
                .toLowerCase()
                .contains(keyword);

        final bool phoneMatch =
            item.displayCustomerPhone
                .toLowerCase()
                .contains(keyword);

        final bool recipientMatch =
            order.recipientName
                .toLowerCase()
                .contains(keyword);

        final bool recipientPhoneMatch =
            order.phone
                .toLowerCase()
                .contains(keyword);

        final bool idMatch =
            order.id
                .toLowerCase()
                .contains(keyword);

        final bool addressMatch =
            order.address
                .toLowerCase()
                .contains(keyword);

        final bool productMatch =
            order.items.any(
          (OrderItemModel product) {
            return product.name
                .toLowerCase()
                .contains(keyword);
          },
        );

        return customerMatch ||
            emailMatch ||
            phoneMatch ||
            recipientMatch ||
            recipientPhoneMatch ||
            idMatch ||
            addressMatch ||
            productMatch;
      },
    ).toList();
  }

  // =========================================================
  // STATISTICS
  // =========================================================

  int get processingCount {
    return orders.where(
      (AdminOrderModel item) {
        final String status =
            item.order.orderStatus;

        return status == 'processing' ||
            status == 'processed';
      },
    ).length;
  }

  int get shippedCount {
    return orders.where(
      (AdminOrderModel item) {
        return item.order.orderStatus ==
            'shipped';
      },
    ).length;
  }

  int get completedCount {
    return orders.where(
      (AdminOrderModel item) {
        return item.order.orderStatus ==
            'completed';
      },
    ).length;
  }

  // =========================================================
  // STATUS VALIDATION
  // =========================================================

  bool canMarkAsShipped(
    OrderModel order,
  ) {
    return order.orderStatus ==
            'processing' ||
        order.orderStatus ==
            'processed';
  }

  bool canMarkAsCompleted(
    OrderModel order,
  ) {
    return order.orderStatus ==
        'shipped';
  }

  // =========================================================
  // ADVANCE STATUS
  // =========================================================

  Future<bool> advanceStatus(
    AdminOrderModel item,
  ) async {
    final OrderModel order =
        item.order;

    if (processingOrderId.value
        .isNotEmpty) {
      return false;
    }

    final bool markShipped =
        canMarkAsShipped(order);

    final bool markCompleted =
        canMarkAsCompleted(order);

    if (!markShipped &&
        !markCompleted) {
      return false;
    }

    final String title =
        markShipped
            ? 'Kirim Pesanan?'
            : 'Selesaikan Pesanan?';

    final String message =
        markShipped
            ? 'Status pesanan akan berubah menjadi Dikirim dan langsung terlihat oleh pelanggan.'
            : 'Status pesanan akan berubah menjadi Selesai dan langsung terlihat oleh pelanggan.';

    final bool? confirmed =
        await Get.dialog<bool>(
      AlertDialog(
        backgroundColor:
            const Color(
          0xFFFBEFEF,
        ),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color:
                Color(0xFF554652),
            fontWeight:
                FontWeight.w900,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color:
                Color(0xFF806F7A),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back<bool>(
                result: false,
              );
            },
            child: const Text(
              'Batal',
            ),
          ),
          FilledButton(
            onPressed: () {
              Get.back<bool>(
                result: true,
              );
            },
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFF9678A8,
              ),
            ),
            child: Text(
              markShipped
                  ? 'Kirim'
                  : 'Selesaikan',
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed != true) {
      return false;
    }

    processingOrderId.value =
        order.id;

    try {
      if (markShipped) {
        await _service.markAsShipped(
          order.id,
        );
      } else {
        await _service.markAsCompleted(
          order.id,
        );
      }

      Get.snackbar(
        'Status Diperbarui',
        markShipped
            ? 'Pesanan sekarang sedang dikirim.'
            : 'Pesanan telah diselesaikan.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(
          16,
        ),
        backgroundColor:
            const Color(
          0xFFFBEFEF,
        ),
        colorText:
            const Color(
          0xFF554652,
        ),
        icon: const Icon(
          Icons.check_circle_rounded,
          color:
              Color(
            0xFF5E8F73,
          ),
        ),
      );

      return true;
    } on StateError catch (error) {
      _showError(
        error.message.toString(),
      );

      return false;
    } catch (error) {
      debugPrint(
        'Update admin order error: $error',
      );

      _showError(
        'Status pesanan belum berhasil diperbarui.',
      );

      return false;
    } finally {
      processingOrderId.value = '';
    }
  }

  // =========================================================
  // LOCATION VALIDATION
  // =========================================================

  bool hasValidLocation(
    OrderModel order,
  ) {
    final double latitude =
        order.latitude;

    final double longitude =
        order.longitude;

    final bool latitudeValid =
        latitude >= -90 &&
            latitude <= 90;

    final bool longitudeValid =
        longitude >= -180 &&
            longitude <= 180;

    final bool isZeroPoint =
        latitude == 0 &&
            longitude == 0;

    return latitudeValid &&
        longitudeValid &&
        !isZeroPoint;
  }

  // =========================================================
  // OPEN LOCATION
  // =========================================================

  Future<void> openOrderLocation(
    OrderModel order,
  ) async {
    if (!hasValidLocation(order)) {
      _showMapError(
        'Koordinat lokasi pesanan tidak tersedia.',
      );

      return;
    }

    final Uri mapUri =
        Uri.https(
      'www.google.com',
      '/maps/search/',
      <String, String>{
        'api': '1',
        'query':
            '${order.latitude},${order.longitude}',
      },
    );

    await _launchMapUrl(
      mapUri,
      errorMessage:
          'Lokasi pelanggan belum berhasil dibuka.',
    );
  }

  // =========================================================
  // OPEN NAVIGATION
  // =========================================================

  Future<void> openOrderNavigation(
    OrderModel order,
  ) async {
    if (!hasValidLocation(order)) {
      _showMapError(
        'Koordinat tujuan pengiriman tidak tersedia.',
      );

      return;
    }

    final Uri navigationUri =
        Uri.https(
      'www.google.com',
      '/maps/dir/',
      <String, String>{
        'api': '1',
        'destination':
            '${order.latitude},${order.longitude}',
        'travelmode': 'driving',
      },
    );

    await _launchMapUrl(
      navigationUri,
      errorMessage:
          'Navigasi menuju pelanggan belum berhasil dibuka.',
    );
  }

  // =========================================================
  // OPEN STREET MAP COPYRIGHT
  // =========================================================

  Future<void>
      openOpenStreetMapCopyright() async {
    final Uri uri =
        Uri.parse(
      'https://www.openstreetmap.org/copyright',
    );

    await _launchMapUrl(
      uri,
      errorMessage:
          'Informasi OpenStreetMap belum berhasil dibuka.',
    );
  }

  // =========================================================
  // LAUNCH MAP URL
  // =========================================================

  Future<void> _launchMapUrl(
    Uri uri, {
    required String errorMessage,
  }) async {
    try {
      final bool opened =
          await launchUrl(
        uri,
        mode:
            LaunchMode.externalApplication,
      );

      if (!opened) {
        throw StateError(
          errorMessage,
        );
      }
    } catch (error) {
      debugPrint(
        'Gagal membuka URL Maps: $uri',
      );

      debugPrint(
        'Maps error: $error',
      );

      _showMapError(
        errorMessage,
      );
    }
  }

  // =========================================================
  // MAP ERROR
  // =========================================================

  void _showMapError(
    String message,
  ) {
    Get.snackbar(
      'Peta Tidak Dapat Dibuka',
      message,
      snackPosition:
          SnackPosition.TOP,
      margin:
          const EdgeInsets.all(
        16,
      ),
      backgroundColor:
          const Color(
        0xFFFFE2E2,
      ),
      colorText:
          const Color(
        0xFF554652,
      ),
      icon: const Icon(
        Icons.map_outlined,
        color:
            Color(
          0xFFB85C70,
        ),
      ),
    );
  }

  // =========================================================
  // STATUS LABEL
  // =========================================================

  String getStatusLabel(
    OrderModel order,
  ) {
    switch (order.orderStatus) {
      case 'processing':
      case 'processed':
        return 'Diproses';

      case 'shipped':
        return 'Dikirim';

      case 'completed':
        return 'Selesai';

      default:
        return 'Status Pesanan';
    }
  }

  // =========================================================
  // STATUS COLOR
  // =========================================================

  Color getStatusColor(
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
  // FORMAT RUPIAH
  // =========================================================

  String formatRupiah(
    int value,
  ) {
    final String formatted =
        value
            .toString()
            .replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (Match match) {
        return '${match[1]}.';
      },
    );

    return 'Rp$formatted';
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

    const List<String> months =
        <String>[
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
        date.day
            .toString()
            .padLeft(
              2,
              '0',
            );

    final String hour =
        date.hour
            .toString()
            .padLeft(
              2,
              '0',
            );

    final String minute =
        date.minute
            .toString()
            .padLeft(
              2,
              '0',
            );

    return '$day '
        '${months[date.month - 1]} '
        '${date.year}, '
        '$hour:$minute';
  }

  // =========================================================
  // ERROR
  // =========================================================

  void _showError(
    String message,
  ) {
    Get.snackbar(
      'Pesanan Gagal Diperbarui',
      message,
      snackPosition:
          SnackPosition.TOP,
      margin:
          const EdgeInsets.all(
        16,
      ),
      backgroundColor:
          const Color(
        0xFFFFE2E2,
      ),
      colorText:
          const Color(
        0xFF554652,
      ),
      icon: const Icon(
        Icons.error_outline_rounded,
        color:
            Color(
          0xFFB85C70,
        ),
      ),
    );
  }

  // DISPOSE
  @override
  void onClose() {
    _subscription?.cancel();

    searchController.dispose();

    super.onClose();
  }
}