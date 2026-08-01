import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/order_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({
    super.key,
  });

  // =========================================================
  // COLORS
  // =========================================================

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

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // =================================================
            // HEADER
            // =================================================

            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                15,
                18,
                8,
              ),
              child: _buildHeader(),
            ),

            // =================================================
            // FILTER
            // =================================================

            _buildFilters(),

            const SizedBox(
              height: 8,
            ),

            // =================================================
            // CONTENT
            // =================================================

            Expanded(
              child: Obx(
                () {
                  final bool isLoading =
                      controller.isLoading.value;

                  final String errorMessage =
                      controller.errorMessage.value;

                  final List<OrderModel> allOrders =
                      controller.orders.toList();

                  final List<OrderModel> filteredOrders =
                      controller.filteredOrders;

                  final String selectedFilter =
                      controller.selectedFilter.value;

                  // =============================================
                  // LOADING
                  // =============================================

                  if (isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    );
                  }

                  // =============================================
                  // ERROR
                  // =============================================

                  if (errorMessage.isNotEmpty) {
                    return _buildErrorState(
                      errorMessage,
                    );
                  }

                  // =============================================
                  // BELUM ADA PESANAN
                  // =============================================

                  if (allOrders.isEmpty) {
                    return _buildEmptyState();
                  }

                  // =============================================
                  // FILTER KOSONG
                  // =============================================

                  if (filteredOrders.isEmpty) {
                    return _buildEmptyFilter(
                      selectedFilter,
                    );
                  }

                  // =============================================
                  // ORDER LIST
                  // =============================================

                  return RefreshIndicator(
                    color: primaryColor,
                    backgroundColor: Colors.white,
                    onRefresh: controller.refreshOrders,
                    child: ListView.separated(
                      physics:
                          const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        18,
                        8,
                        18,
                        115,
                      ),
                      itemCount: filteredOrders.length,
                      separatorBuilder: (
                        BuildContext context,
                        int index,
                      ) {
                        return const SizedBox(
                          height: 13,
                        );
                      },
                      itemBuilder: (
                        BuildContext context,
                        int index,
                      ) {
                        final OrderModel order =
                            filteredOrders[index];

                        return _buildOrderCard(
                          context,
                          order,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // =====================================================
      // NAVBAR
      // =====================================================

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return const Row(
      children: [
        _HeaderIcon(),

        SizedBox(
          width: 12,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Pesanan Saya',
                style: TextStyle(
                  color: darkText,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(
                height: 2,
              ),
              Text(
                'Tarik ke bawah untuk memperbarui pesanan',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // FILTERS
  // =========================================================

  Widget _buildFilters() {
    return SizedBox(
      height: 47,
      child: Obx(
        () {
          /*
           * Nilai Rx dibaca langsung di dalam callback Obx.
           * Jangan membaca selectedFilter.value hanya di dalam
           * itemBuilder karena itemBuilder dijalankan terpisah.
           */
          final String selectedFilter =
              controller.selectedFilter.value;

          final List<String> filters =
              controller.filters;

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 5,
            ),
            itemCount: filters.length,
            separatorBuilder: (
              BuildContext context,
              int index,
            ) {
              return const SizedBox(
                width: 8,
              );
            },
            itemBuilder: (
              BuildContext context,
              int index,
            ) {
              final String filter =
                  filters[index];

              final bool isSelected =
                  selectedFilter == filter;

              return GestureDetector(
                onTap: () {
                  controller.changeFilter(
                    filter,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 200,
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 15,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryColor
                        : Colors.white.withValues(
                            alpha: 0.80,
                          ),
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                    border: Border.all(
                      color: isSelected
                          ? primaryColor
                          : softPurple.withValues(
                              alpha: 0.35,
                            ),
                    ),
                  ),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : darkText,
                      fontSize: 10.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // =========================================================
  // ORDER CARD
  // =========================================================

  Widget _buildOrderCard(
    BuildContext context,
    OrderModel order,
  ) {
    final Color statusColor =
        controller.getOrderStatusColor(
      order,
    );

    final String statusLabel =
        controller.getOrderStatusLabel(
      order,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(
          24,
        ),
        onTap: () {
          _showOrderDetail(
            context,
            order,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(
            16,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(
              alpha: 0.90,
            ),
            borderRadius: BorderRadius.circular(
              24,
            ),
            border: Border.all(
              color: softPurple.withValues(
                alpha: 0.25,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: darkText.withValues(
                  alpha: 0.045,
                ),
                blurRadius: 16,
                offset: const Offset(
                  0,
                  7,
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // ===============================================
              // ORDER NUMBER + DATE
              // ===============================================

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesanan #${controller.formatOrderId(order.id)}',
                          style: const TextStyle(
                            color: darkText,
                            fontSize: 13,
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Text(
                          controller.formatDate(
                            order.createdAt,
                          ),
                          style: const TextStyle(
                            color: secondaryText,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 8.5,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 15,
              ),

              // ===============================================
              // PRODUCT PREVIEW
              // ===============================================

              _buildProductPreview(
                order,
              ),

              const SizedBox(
                height: 14,
              ),

              Container(
                height: 1,
                color: softPurple.withValues(
                  alpha: 0.22,
                ),
              ),

              const SizedBox(
                height: 13,
              ),

              // ===============================================
              // SUMMARY
              // ===============================================

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Pesanan',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 9.5,
                          ),
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          controller.formatRupiah(
                            order.totalPrice,
                          ),
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 15,
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: secondaryText,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // PRODUCT PREVIEW
  // =========================================================

  Widget _buildProductPreview(
    OrderModel order,
  ) {
    if (order.items.isEmpty) {
      return const Text(
        'Produk tidak tersedia',
        style: TextStyle(
          color: secondaryText,
          fontSize: 11,
        ),
      );
    }

    final OrderItemModel firstItem =
        order.items.first;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(
            15,
          ),
          child: SizedBox(
            width: 67,
            height: 67,
            child:
                firstItem.imageUrl.trim().isEmpty
                    ? _imagePlaceholder()
                    : Image.network(
                        firstItem.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return _imagePlaceholder();
                        },
                      ),
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                firstItem.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(
                height: 5,
              ),

              Text(
                '${firstItem.quantity} x '
                '${controller.formatRupiah(firstItem.price)}',
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 9.5,
                ),
              ),

              if (order.items.length > 1) ...[
                const SizedBox(
                  height: 7,
                ),
                Text(
                  '+ ${order.items.length - 1} produk lainnya',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],

              const SizedBox(
                height: 5,
              ),

              Text(
                controller.getItemSummary(
                  order,
                ),
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // DETAIL BOTTOM SHEET
  // =========================================================

  void _showOrderDetail(
    BuildContext context,
    OrderModel order,
  ) {
    final Color statusColor =
        controller.getOrderStatusColor(
      order,
    );

    Get.bottomSheet<void>(
      Container(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height *
                  0.88,
        ),
        decoration: const BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(
              30,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // ===============================================
              // HANDLE
              // ===============================================

              Container(
                width: 45,
                height: 5,
                margin: const EdgeInsets.only(
                  top: 11,
                  bottom: 9,
                ),
                decoration: BoxDecoration(
                  color: softPurple.withValues(
                    alpha: 0.75,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),
              ),

              // ===============================================
              // HEADER
              // ===============================================

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  5,
                  12,
                  12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Detail Pesanan',
                            style: TextStyle(
                              color: darkText,
                              fontSize: 19,
                              fontWeight:
                                  FontWeight.w900,
                            ),
                          ),
                          const SizedBox(
                            height: 3,
                          ),
                          Text(
                            '#${controller.formatOrderId(order.id)}',
                            style: const TextStyle(
                              color: secondaryText,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        Get.back<void>();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: darkText,
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================
              // BODY
              // ===============================================

              Expanded(
                child: SingleChildScrollView(
                  physics:
                      const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    18,
                    0,
                    18,
                    25,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // =========================================
                      // STATUS
                      // =========================================

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(
                          15,
                        ),
                        decoration: BoxDecoration(
                          color:
                              statusColor.withValues(
                            alpha: 0.10,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: statusColor
                                    .withValues(
                                  alpha: 0.16,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _statusIcon(
                                  order,
                                ),
                                color: statusColor,
                                size: 21,
                              ),
                            ),

                            const SizedBox(
                              width: 11,
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                children: [
                                  Text(
                                    controller
                                        .getOrderStatusLabel(
                                      order,
                                    ),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 12,
                                      fontWeight:
                                          FontWeight
                                              .w900,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 4,
                                  ),
                                  Text(
                                    _statusDescription(
                                      order,
                                    ),
                                    style:
                                        const TextStyle(
                                      color:
                                          secondaryText,
                                      fontSize: 9.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      _sectionTitle(
                        'Produk Pesanan',
                      ),

                      const SizedBox(
                        height: 11,
                      ),

                      ...order.items.map(
                        (
                          OrderItemModel item,
                        ) {
                          return Padding(
                            padding:
                                const EdgeInsets.only(
                              bottom: 10,
                            ),
                            child: _buildDetailItem(
                              item,
                            ),
                          );
                        },
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      _sectionTitle(
                        'Data Pengiriman',
                      ),

                      const SizedBox(
                        height: 11,
                      ),

                      _detailWhiteCard(
                        child: Column(
                          children: [
                            _detailRow(
                              icon: Icons
                                  .person_outline_rounded,
                              title: 'Penerima',
                              value:
                                  order.recipientName,
                            ),

                            _detailDivider(),

                            _detailRow(
                              icon:
                                  Icons.phone_outlined,
                              title: 'Nomor HP',
                              value: order.phone,
                            ),

                            _detailDivider(),

                            _detailRow(
                              icon:
                                  Icons.home_outlined,
                              title: 'Alamat',
                              value: order.address,
                            ),

                            if (order.addressNote
                                .trim()
                                .isNotEmpty) ...[
                              _detailDivider(),
                              _detailRow(
                                icon: Icons
                                    .signpost_outlined,
                                title: 'Patokan',
                                value:
                                    order.addressNote,
                              ),
                            ],

                            _detailDivider(),

                            _detailRow(
                              icon: Icons
                                  .location_on_outlined,
                              title: 'GPS',
                              value:
                                  '${order.latitude.toStringAsFixed(6)}, '
                                  '${order.longitude.toStringAsFixed(6)}',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      _sectionTitle(
                        'Pembayaran',
                      ),

                      const SizedBox(
                        height: 11,
                      ),

                      _detailWhiteCard(
                        child: Column(
                          children: [
                            _detailRow(
                              icon:
                                  Icons.payments_outlined,
                              title: 'Metode',
                              value:
                                  'Transfer Manual',
                            ),

                            _detailDivider(),

                            _detailRow(
                              icon: Icons
                                  .verified_outlined,
                              title:
                                  'Status Pembayaran',
                              value: controller
                                  .getPaymentStatusLabel(
                                order.paymentStatus,
                              ),
                            ),

                            _detailDivider(),

                            _detailRow(
                              icon: Icons
                                  .calendar_month_outlined,
                              title:
                                  'Tanggal Pesanan',
                              value:
                                  controller.formatDate(
                                order.createdAt,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      // =========================================
                      // TOTAL
                      // =========================================

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(
                          18,
                        ),
                        decoration: BoxDecoration(
                          gradient:
                              const LinearGradient(
                            colors: [
                              lightPink,
                              rosePink,
                              softPurple,
                            ],
                            begin: Alignment.topLeft,
                            end:
                                Alignment.bottomRight,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            23,
                          ),
                        ),
                        child: Column(
                          children: [
                            _summaryRow(
                              'Jumlah Produk',
                              '${order.items.length} produk',
                            ),

                            const SizedBox(
                              height: 9,
                            ),

                            _summaryRow(
                              'Jumlah Item',
                              '${order.totalQuantity} item',
                            ),

                            const Padding(
                              padding:
                                  EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              child: Divider(
                                color: Colors.white54,
                              ),
                            ),

                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Total Pembayaran',
                                    style: TextStyle(
                                      color: darkText,
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight
                                              .w900,
                                    ),
                                  ),
                                ),
                                Text(
                                  controller
                                      .formatRupiah(
                                    order.totalPrice,
                                  ),
                                  style:
                                      const TextStyle(
                                    color: primaryColor,
                                    fontSize: 18,
                                    fontWeight:
                                        FontWeight
                                            .w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // =========================================================
  // DETAIL PRODUCT ITEM
  // =========================================================

  Widget _buildDetailItem(
    OrderItemModel item,
  ) {
    return Container(
      padding: const EdgeInsets.all(
        11,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.88,
        ),
        borderRadius: BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.23,
          ),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(
              12,
            ),
            child: SizedBox(
              width: 59,
              height: 59,
              child: item.imageUrl.trim().isEmpty
                  ? _imagePlaceholder()
                  : Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return _imagePlaceholder();
                      },
                    ),
            ),
          ),

          const SizedBox(
            width: 11,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  '${item.quantity} x '
                  '${controller.formatRupiah(item.price)}',
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 9.5,
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  controller.formatRupiah(
                    item.subtotal,
                  ),
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState(
    String message,
  ) {
    return RefreshIndicator(
      color: primaryColor,
      onRefresh: controller.refreshOrders,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          30,
          100,
          30,
          115,
        ),
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: primaryColor,
            size: 58,
          ),

          const SizedBox(
            height: 16,
          ),

          const Text(
            'Pesanan Gagal Dimuat',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 11,
              height: 1.5,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          const Text(
            'Tarik ke bawah untuk mencoba lagi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primaryColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryColor,
      onRefresh: controller.refreshOrders,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          30,
          80,
          30,
          115,
        ),
        children: [
          Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(
                color: lightPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: primaryColor,
                size: 48,
              ),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          const Text(
            'Belum Ada Pesanan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          const Text(
            'Pesanan yang sudah kamu buat akan muncul di halaman ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 11,
              height: 1.5,
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          Center(
            child: FilledButton.icon(
              onPressed: () {
                Get.offAllNamed(
                  Routes.CATALOG,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
              ),
              icon: const Icon(
                Icons.local_florist_outlined,
              ),
              label: const Text(
                'Lihat Katalog',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EMPTY FILTER
  // =========================================================

  Widget _buildEmptyFilter(
    String selectedFilter,
  ) {
    return RefreshIndicator(
      color: primaryColor,
      onRefresh: controller.refreshOrders,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          30,
          90,
          30,
          115,
        ),
        children: [
          const Icon(
            Icons.filter_alt_off_outlined,
            color: primaryColor,
            size: 50,
          ),

          const SizedBox(
            height: 15,
          ),

          const Text(
            'Tidak Ada Pesanan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(
            'Belum ada pesanan dengan status $selectedFilter.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 11,
            ),
          ),

          const SizedBox(
            height: 17,
          ),

          Center(
            child: TextButton(
              onPressed: () {
                controller.changeFilter(
                  'Semua',
                );
              },
              child: const Text(
                'Lihat Semua Pesanan',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // IMAGE PLACEHOLDER
  // =========================================================

  Widget _imagePlaceholder() {
    return Container(
      color: lightPink,
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          color: primaryColor,
          size: 27,
        ),
      ),
    );
  }

  // =========================================================
  // SECTION TITLE DETAIL
  // =========================================================

  Widget _sectionTitle(
    String text,
  ) {
    return Text(
      text,
      style: const TextStyle(
        color: darkText,
        fontSize: 14,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  // =========================================================
  // DETAIL WHITE CARD
  // =========================================================

  Widget _detailWhiteCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.88,
        ),
        borderRadius: BorderRadius.circular(
          21,
        ),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: child,
    );
  }

  // =========================================================
  // DETAIL ROW
  // =========================================================

  Widget _detailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 11,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: lightPink,
              borderRadius: BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 18,
            ),
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 9,
                  ),
                ),
                const SizedBox(
                  height: 3,
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DETAIL DIVIDER
  // =========================================================

  Widget _detailDivider() {
    return Container(
      height: 1,
      color: softPurple.withValues(
        alpha: 0.22,
      ),
    );
  }

  // =========================================================
  // SUMMARY ROW
  // =========================================================

  Widget _summaryRow(
    String label,
    String value,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 10.5,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: darkText,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // STATUS ICON
  // =========================================================

  IconData _statusIcon(
    OrderModel order,
  ) {
    switch (order.orderStatus) {
      case 'processing':
      case 'processed':
        return Icons.inventory_2_outlined;

      case 'shipped':
        return Icons.local_shipping_outlined;

      case 'completed':
        return Icons.check_circle_outline_rounded;

      default:
        return Icons.receipt_long_outlined;
    }
  }

  // =========================================================
  // STATUS DESCRIPTION
  // =========================================================

  String _statusDescription(
    OrderModel order,
  ) {
    switch (order.orderStatus) {
      case 'processing':
      case 'processed':
        return 'Bukti pembayaran telah dikirim dan pesanan buket sedang disiapkan.';

      case 'shipped':
        return 'Pesanan sedang dalam proses pengiriman.';

      case 'completed':
        return 'Pesanan telah selesai dan diterima.';

      default:
        return 'Pantau perkembangan pesanan melalui halaman ini.';
    }
  }

  // =========================================================
  // BOTTOM NAVIGATION
  // =========================================================

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(
          top: Radius.circular(
            25,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(
              alpha: 0.08,
            ),
            blurRadius: 20,
            offset: const Offset(
              0,
              -6,
            ),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: 2,
          height: 68,
          backgroundColor: Colors.transparent,
          indicatorColor: lightPink,
          labelBehavior:
              NavigationDestinationLabelBehavior
                  .alwaysShow,
          onDestinationSelected: (
            int index,
          ) {
            switch (index) {
              case 0:
                Get.offAllNamed(
                  Routes.HOME,
                );
                break;

              case 1:
                Get.offAllNamed(
                  Routes.CATALOG,
                );
                break;

              case 2:
                break;

              case 3:
                Get.offAllNamed(
                  Routes.PROFILE,
                );
                break;
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
              ),
              selectedIcon: Icon(
                Icons.home_rounded,
                color: primaryColor,
              ),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.local_florist_outlined,
              ),
              selectedIcon: Icon(
                Icons.local_florist_rounded,
                color: primaryColor,
              ),
              label: 'Katalog',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.receipt_long_outlined,
              ),
              selectedIcon: Icon(
                Icons.receipt_long_rounded,
                color: primaryColor,
              ),
              label: 'Pesanan',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.person_outline,
              ),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: primaryColor,
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// HEADER ICON
// ===========================================================

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            OrdersView.lightPink,
            OrdersView.rosePink,
            OrdersView.softPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(
          16,
        ),
      ),
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: OrdersView.primaryColor,
        size: 22,
      ),
    );
  }
}