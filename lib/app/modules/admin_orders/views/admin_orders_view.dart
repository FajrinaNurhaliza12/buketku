import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../models/admin_order_model.dart';
import '../../../models/order_model.dart';
import '../../../widgets/admin_bottom_navigation.dart';
import '../controllers/admin_orders_controller.dart';

class AdminOrdersView
    extends GetView<AdminOrdersController> {
  const AdminOrdersView({
    super.key,
  });

  static const Color background =
      Color(0xFFFBEFEF);

  static const Color lightPink =
      Color(0xFFFFE2E2);

  static const Color rosePink =
      Color(0xFFF5CBCB);

  static const Color softPurple =
      Color(0xFFC5B3D3);

  static const Color primary =
      Color(0xFF9678A8);

  static const Color darkText =
      Color(0xFF554652);

  static const Color softText =
      Color(0xFF806F7A);

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar:
          const AdminBottomNavigation(
        selectedIndex: 2,
      ),
      body: SafeArea(
        bottom: false,
        child: Obx(
          () {
            return Column(
              children: [
                _buildHeader(),
                _buildStatistics(),
                _buildSearch(),
                _buildFilters(),
                Expanded(
                  child: _buildContent(
                    context,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        16,
        18,
        10,
      ),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              gradient:
                  const LinearGradient(
                colors: [
                  lightPink,
                  rosePink,
                  softPurple,
                ],
              ),
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),
            child: const Icon(
              Icons
                  .receipt_long_rounded,
              color: primary,
            ),
          ),
          const SizedBox(
            width: 12,
          ),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  'Pesanan Pelanggan',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 21,
                    fontWeight:
                        FontWeight
                            .w900,
                  ),
                ),
                Text(
                  'Kelola pengiriman dan penyelesaian pesanan',
                  style: TextStyle(
                    color: softText,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return SizedBox(
      height: 77,
      child: ListView(
        scrollDirection:
            Axis.horizontal,
        padding:
            const EdgeInsets
                .symmetric(
          horizontal: 18,
          vertical: 5,
        ),
        children: [
          _StatisticCard(
            label: 'Semua',
            value:
                controller
                    .orders.length,
            icon: Icons
                .receipt_long_rounded,
          ),
          _StatisticCard(
            label: 'Diproses',
            value:
                controller
                    .processingCount,
            icon: Icons
                .inventory_2_outlined,
          ),
          _StatisticCard(
            label: 'Dikirim',
            value:
                controller
                    .shippedCount,
            icon: Icons
                .local_shipping_outlined,
          ),
          _StatisticCard(
            label: 'Selesai',
            value:
                controller
                    .completedCount,
            icon: Icons
                .check_circle_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        5,
        18,
        5,
      ),
      child: TextField(
        controller:
            controller
                .searchController,
        onChanged:
            controller.search,
        decoration: InputDecoration(
          hintText:
              'Cari pelanggan, produk, atau ID pesanan',
          hintStyle:
              const TextStyle(
            color: softText,
            fontSize: 11,
          ),
          prefixIcon:
              const Icon(
            Icons.search_rounded,
            color: primary,
          ),
          suffixIcon: controller
                  .searchKeyword
                  .value
                  .isEmpty
              ? null
              : IconButton(
                  onPressed:
                      controller
                          .clearSearch,
                  icon:
                      const Icon(
                    Icons
                        .close_rounded,
                    color:
                        softText,
                  ),
                ),
          filled: true,
          fillColor: Colors.white
              .withValues(
            alpha: 0.88,
          ),
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              18,
            ),
            borderSide:
                BorderSide.none,
          ),
          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              18,
            ),
            borderSide:
                BorderSide(
              color: softPurple
                  .withValues(
                alpha: 0.40,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 51,
      child: ListView.separated(
        scrollDirection:
            Axis.horizontal,
        padding:
            const EdgeInsets
                .symmetric(
          horizontal: 18,
          vertical: 7,
        ),
        itemCount:
            controller
                .filters.length,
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
              controller
                  .filters[index];

          final bool selected =
              controller
                      .selectedFilter
                      .value ==
                  filter;

          return InkWell(
            onTap: () {
              controller
                  .changeFilter(
                filter,
              );
            },
            borderRadius:
                BorderRadius.circular(
              25,
            ),
            child:
                AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 180,
              ),
              alignment:
                  Alignment.center,
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 15,
              ),
              decoration:
                  BoxDecoration(
                color: selected
                    ? primary
                    : Colors.white,
                borderRadius:
                    BorderRadius
                        .circular(
                  25,
                ),
                border: Border.all(
                  color: selected
                      ? primary
                      : softPurple,
                ),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : softText,
                  fontSize: 10.5,
                  fontWeight:
                      FontWeight
                          .w800,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
  ) {
    if (controller
        .isLoading.value) {
      return const Center(
        child:
            CircularProgressIndicator(
          color: primary,
        ),
      );
    }

    if (controller
        .errorMessage
        .value
        .isNotEmpty) {
      return _buildEmpty(
        icon:
            Icons.cloud_off_rounded,
        title:
            'Pesanan Gagal Dimuat',
        subtitle:
            controller
                .errorMessage.value,
      );
    }

    final List<AdminOrderModel>
        items =
        controller.filteredOrders;

    if (items.isEmpty) {
      return _buildEmpty(
        icon: Icons
            .receipt_long_outlined,
        title:
            'Pesanan Tidak Ditemukan',
        subtitle:
            'Belum ada pesanan yang sesuai dengan pencarian atau filter.',
      );
    }

    return RefreshIndicator(
      color: primary,
      onRefresh:
          controller.refreshOrders,
      child:
          ListView.separated(
        physics:
            const AlwaysScrollableScrollPhysics(
          parent:
              BouncingScrollPhysics(),
        ),
        padding:
            const EdgeInsets.fromLTRB(
          18,
          8,
          18,
          110,
        ),
        itemCount: items.length,
        separatorBuilder: (
          BuildContext context,
          int index,
        ) {
          return const SizedBox(
            height: 12,
          );
        },
        itemBuilder: (
          BuildContext context,
          int index,
        ) {
          return _buildOrderCard(
            context,
            items[index],
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    AdminOrderModel item,
  ) {
    final OrderModel order =
        item.order;

    final Color statusColor =
        controller
            .getStatusColor(
      order,
    );

    final OrderItemModel? firstItem =
        order.items.isEmpty
            ? null
            : order.items.first;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _showOrderDetail(
            context,
            item,
          );
        },
        borderRadius:
            BorderRadius.circular(
          23,
        ),
        child: Container(
          padding:
              const EdgeInsets.all(
            15,
          ),
          decoration:
              BoxDecoration(
            color: Colors.white
                .withValues(
              alpha: 0.90,
            ),
            borderRadius:
                BorderRadius.circular(
              23,
            ),
            border: Border.all(
              color: softPurple
                  .withValues(
                alpha: 0.35,
              ),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          item
                              .displayCustomerName,
                          maxLines: 1,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            color:
                                darkText,
                            fontSize: 14,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          '#${controller.formatOrderId(order.id)} • '
                          '${controller.formatDate(order.createdAt)}',
                          style:
                              const TextStyle(
                            color:
                                softText,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration:
                        BoxDecoration(
                      color: statusColor
                          .withValues(
                        alpha: 0.12,
                      ),
                      borderRadius:
                          BorderRadius
                              .circular(
                        20,
                      ),
                    ),
                    child: Text(
                      controller
                          .getStatusLabel(
                        order,
                      ),
                      style:
                          TextStyle(
                        color:
                            statusColor,
                        fontSize: 9,
                        fontWeight:
                            FontWeight
                                .w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 13,
              ),
              Row(
                children: [
                  Container(
                    width: 61,
                    height: 61,
                    clipBehavior:
                        Clip.antiAlias,
                    decoration:
                        BoxDecoration(
                      color: lightPink,
                      borderRadius:
                          BorderRadius
                              .circular(
                        15,
                      ),
                    ),
                    child: firstItem ==
                                null ||
                            firstItem
                                .imageUrl
                                .trim()
                                .isEmpty
                        ? const Icon(
                            Icons
                                .local_florist_rounded,
                            color:
                                primary,
                          )
                        : Image.network(
                            firstItem
                                .imageUrl,
                            fit:
                                BoxFit.cover,
                            errorBuilder:
                                (
                              BuildContext
                                  context,
                              Object error,
                              StackTrace?
                                  stackTrace,
                            ) {
                              return const Icon(
                                Icons
                                    .local_florist_rounded,
                                color:
                                    primary,
                              );
                            },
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
                          firstItem?.name ??
                              'Produk tidak tersedia',
                          maxLines: 1,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            color:
                                darkText,
                            fontSize: 12,
                            fontWeight:
                                FontWeight
                                    .w800,
                          ),
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Text(
                          '${order.totalQuantity} item • '
                          '${order.items.length} produk',
                          style:
                              const TextStyle(
                            color:
                                softText,
                            fontSize:
                                9.5,
                          ),
                        ),
                        const SizedBox(
                          height: 6,
                        ),
                        Text(
                          controller
                              .formatRupiah(
                            order
                                .totalPrice,
                          ),
                          style:
                              const TextStyle(
                            color:
                                primary,
                            fontSize: 14,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons
                        .arrow_forward_ios_rounded,
                    size: 13,
                    color: softText,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOrderDetail(
    BuildContext context,
    AdminOrderModel item,
  ) {
    final OrderModel order =
        item.order;

    Get.bottomSheet<void>(
      Container(
        constraints:
            BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(
                    context,
                  ).height *
                  0.91,
        ),
        decoration:
            const BoxDecoration(
          color: background,
          borderRadius:
              BorderRadius.vertical(
            top: Radius.circular(
              30,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                width: 45,
                height: 5,
                margin:
                    const EdgeInsets
                        .only(
                  top: 11,
                  bottom: 8,
                ),
                decoration:
                    BoxDecoration(
                  color: softPurple,
                  borderRadius:
                      BorderRadius
                          .circular(
                    20,
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets
                        .fromLTRB(
                  18,
                  4,
                  8,
                  10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Detail Pesanan '
                        '#${controller.formatOrderId(order.id)}',
                        style:
                            const TextStyle(
                          color:
                              darkText,
                          fontSize: 17,
                          fontWeight:
                              FontWeight
                                  .w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          Get.back,
                      icon:
                          const Icon(
                        Icons
                            .close_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    SingleChildScrollView(
                  physics:
                      const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets
                          .fromLTRB(
                    18,
                    0,
                    18,
                    25,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      _sectionTitle(
                        'Informasi Pelanggan',
                      ),
                      _whiteCard(
                        child: Column(
                          children: [
                            _detailRow(
                              'Nama Akun',
                              item
                                  .displayCustomerName,
                            ),
                            _divider(),
                            _detailRow(
                              'Email',
                              item
                                  .displayCustomerEmail,
                            ),
                            _divider(),
                            _detailRow(
                              'Nomor HP Akun',
                              item
                                  .displayCustomerPhone,
                            ),
                            _divider(),
                            _detailRow(
                              'Nama Penerima',
                              order
                                  .recipientName,
                            ),
                            _divider(),
                            _detailRow(
                              'Nomor HP Penerima',
                              order.phone,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      _sectionTitle(
                        'Produk Pesanan',
                      ),
                      ...order.items.map(
                        (
                          OrderItemModel product,
                        ) {
                          return Container(
                            margin:
                                const EdgeInsets
                                    .only(
                              bottom: 9,
                            ),
                            padding:
                                const EdgeInsets
                                    .all(
                              12,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  Colors.white,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                17,
                              ),
                              border:
                                  Border.all(
                                color:
                                    softPurple,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child:
                                      Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                    children: [
                                      Text(
                                        product
                                            .name,
                                        style:
                                            const TextStyle(
                                          color:
                                              darkText,
                                          fontSize:
                                              12,
                                          fontWeight:
                                              FontWeight
                                                  .w800,
                                        ),
                                      ),
                                      const SizedBox(
                                        height:
                                            4,
                                      ),
                                      Text(
                                        '${product.quantity} x '
                                        '${controller.formatRupiah(product.price)}',
                                        style:
                                            const TextStyle(
                                          color:
                                              softText,
                                          fontSize:
                                              10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  controller
                                      .formatRupiah(
                                    product
                                        .subtotal,
                                  ),
                                  style:
                                      const TextStyle(
                                    color:
                                        primary,
                                    fontWeight:
                                        FontWeight
                                            .w900,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(
                        height: 11,
                      ),
                      _sectionTitle(
                        'Alamat Pengiriman',
                      ),
                      _whiteCard(
                        child: Column(
                          children: [
                            _detailRow(
                              'Alamat',
                              order.address,
                            ),
                            if (order
                                .addressNote
                                .trim()
                                .isNotEmpty) ...[
                              _divider(),
                              _detailRow(
                                'Patokan',
                                order
                                    .addressNote,
                              ),
                            ],
                            _divider(),
                            _detailRow(
                              'Koordinat',
                              controller
                                      .hasValidLocation(
                                order,
                              )
                                  ? '${order.latitude.toStringAsFixed(6)}, '
                                      '${order.longitude.toStringAsFixed(6)}'
                                  : 'Koordinat belum tersedia',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 12,
                      ),
                      _buildOrderMap(
                        order,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      _sectionTitle(
                        'Bukti Transfer',
                      ),
                      InkWell(
                        onTap: order
                                .paymentProofUrl
                                .trim()
                                .isEmpty
                            ? null
                            : () {
                                _showProof(
                                  order
                                      .paymentProofUrl,
                                );
                              },
                        borderRadius:
                            BorderRadius
                                .circular(
                          20,
                        ),
                        child: Container(
                          width:
                              double.infinity,
                          height: 210,
                          clipBehavior:
                              Clip.antiAlias,
                          decoration:
                              BoxDecoration(
                            color:
                                lightPink,
                            borderRadius:
                                BorderRadius
                                    .circular(
                              20,
                            ),
                            border:
                                Border.all(
                              color:
                                  softPurple,
                            ),
                          ),
                          child: order
                                  .paymentProofUrl
                                  .trim()
                                  .isEmpty
                              ? const Center(
                                  child:
                                      Text(
                                    'Bukti transfer tidak tersedia',
                                    style:
                                        TextStyle(
                                      color:
                                          softText,
                                    ),
                                  ),
                                )
                              : Image.network(
                                  order
                                      .paymentProofUrl,
                                  fit:
                                      BoxFit
                                          .cover,
                                  errorBuilder:
                                      (
                                    BuildContext
                                        context,
                                    Object error,
                                    StackTrace?
                                        stackTrace,
                                  ) {
                                    return const Center(
                                      child:
                                          Icon(
                                        Icons
                                            .broken_image_outlined,
                                        color:
                                            primary,
                                        size:
                                            45,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Container(
                        width:
                            double.infinity,
                        padding:
                            const EdgeInsets
                                .all(
                          18,
                        ),
                        decoration:
                            BoxDecoration(
                          gradient:
                              const LinearGradient(
                            colors: [
                              lightPink,
                              rosePink,
                              softPurple,
                            ],
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            22,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child:
                                  Text(
                                'Total Pembayaran',
                                style:
                                    TextStyle(
                                  color:
                                      darkText,
                                  fontWeight:
                                      FontWeight
                                          .w900,
                                ),
                              ),
                            ),
                            Text(
                              controller
                                  .formatRupiah(
                                order
                                    .totalPrice,
                              ),
                              style:
                                  const TextStyle(
                                color:
                                    primary,
                                fontSize:
                                    18,
                                fontWeight:
                                    FontWeight
                                        .w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      if (controller
                              .canMarkAsShipped(
                            order,
                          ) ||
                          controller
                              .canMarkAsCompleted(
                            order,
                          ))
                        Obx(
                          () {
                            final bool loading =
                                controller
                                        .processingOrderId
                                        .value ==
                                    order.id;

                            return SizedBox(
                              width:
                                  double.infinity,
                              height: 53,
                              child:
                                  FilledButton
                                      .icon(
                                onPressed:
                                    loading
                                        ? null
                                        : () async {
                                            final bool success =
                                                await controller
                                                    .advanceStatus(
                                              item,
                                            );

                                            if (success &&
                                                Get.isBottomSheetOpen ==
                                                    true) {
                                              Get.back();
                                            }
                                          },
                                style:
                                    FilledButton
                                        .styleFrom(
                                  backgroundColor:
                                      primary,
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      17,
                                    ),
                                  ),
                                ),
                                icon: loading
                                    ? const SizedBox(
                                        width:
                                            21,
                                        height:
                                            21,
                                        child:
                                            CircularProgressIndicator(
                                          color:
                                              Colors.white,
                                          strokeWidth:
                                              2,
                                        ),
                                      )
                                    : Icon(
                                        controller
                                                .canMarkAsShipped(
                                              order,
                                            )
                                            ? Icons
                                                .local_shipping_outlined
                                            : Icons
                                                .check_circle_outline_rounded,
                                      ),
                                label: Text(
                                  controller
                                          .canMarkAsShipped(
                                        order,
                                      )
                                      ? 'Kirim Pesanan'
                                      : 'Pesanan Diterima',
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .w900,
                                  ),
                                ),
                              ),
                            );
                          },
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
      backgroundColor:
          Colors.transparent,
    );
  }

  // =========================================================
  // ORDER MAP
  // =========================================================

  Widget _buildOrderMap(
    OrderModel order,
  ) {
    final bool hasLocation =
        controller
            .hasValidLocation(
      order,
    );

    if (!hasLocation) {
      return Container(
        width: double.infinity,
        padding:
            const EdgeInsets.all(
          16,
        ),
        decoration:
            BoxDecoration(
          color: lightPink,
          borderRadius:
              BorderRadius.circular(
            18,
          ),
          border: Border.all(
            color: softPurple,
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons
                  .location_off_outlined,
              color: primary,
            ),
            SizedBox(
              width: 11,
            ),
            Expanded(
              child: Text(
                'Peta belum dapat ditampilkan karena pesanan ini tidak memiliki koordinat lokasi yang valid.',
                style: TextStyle(
                  color: softText,
                  fontSize: 10.5,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final LatLng point =
        LatLng(
      order.latitude,
      order.longitude,
    );

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 230,
          clipBehavior:
              Clip.antiAlias,
          decoration:
              BoxDecoration(
            color:
                const Color(
              0xFFEFE8F2,
            ),
            borderRadius:
                BorderRadius.circular(
              20,
            ),
            border: Border.all(
              color: softPurple,
            ),
          ),
          child: FlutterMap(
            options: MapOptions(
              initialCenter:
                  point,
              initialZoom: 17,
              minZoom: 3,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.example.buketku_jmp',
                maxNativeZoom: 19,
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 58,
                    height: 58,
                    alignment:
                        Alignment
                            .topCenter,
                    child:
                        const Icon(
                      Icons
                          .location_on_rounded,
                      color: primary,
                      size: 50,
                      shadows: [
                        Shadow(
                          color:
                              Colors.white,
                          blurRadius:
                              5,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SimpleAttributionWidget(
                source:
                    const Text(
                  'OpenStreetMap contributors',
                ),
                onTap: () {
                  controller
                      .openOpenStreetMapCopyright();
                },
                backgroundColor:
                    Colors.white
                        .withValues(
                  alpha: 0.82,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Row(
          children: [
            Expanded(
              child:
                  OutlinedButton
                      .icon(
                onPressed: () {
                  controller
                      .openOrderLocation(
                    order,
                  );
                },
                style:
                    OutlinedButton
                        .styleFrom(
                  foregroundColor:
                      primary,
                  side:
                      const BorderSide(
                    color:
                        softPurple,
                  ),
                  padding:
                      const EdgeInsets
                          .symmetric(
                    vertical: 13,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      15,
                    ),
                  ),
                ),
                icon:
                    const Icon(
                  Icons.map_outlined,
                  size: 18,
                ),
                label:
                    const Text(
                  'Buka Maps',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight
                            .w800,
                  ),
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child:
                  FilledButton.icon(
                onPressed: () {
                  controller
                      .openOrderNavigation(
                    order,
                  );
                },
                style:
                    FilledButton
                        .styleFrom(
                  backgroundColor:
                      primary,
                  padding:
                      const EdgeInsets
                          .symmetric(
                    vertical: 13,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      15,
                    ),
                  ),
                ),
                icon:
                    const Icon(
                  Icons
                      .navigation_rounded,
                  size: 18,
                ),
                label:
                    const Text(
                  'Navigasi',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight
                            .w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showProof(
    String imageUrl,
  ) {
    Get.dialog<void>(
      Dialog(
        backgroundColor:
            Colors.black,
        insetPadding:
            const EdgeInsets.all(
          12,
        ),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.7,
              maxScale: 5,
              child: Image.network(
                imageUrl,
                width:
                    double.infinity,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child:
                  IconButton.filled(
                onPressed:
                    Get.back,
                icon:
                    const Icon(
                  Icons
                      .close_rounded,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 10,
      ),
      child: Text(
        value,
        style:
            const TextStyle(
          color: darkText,
          fontSize: 14,
          fontWeight:
              FontWeight.w900,
        ),
      ),
    );
  }

  Widget _whiteCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets
              .symmetric(
        horizontal: 15,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          20,
        ),
        border: Border.all(
          color: softPurple,
        ),
      ),
      child: child,
    );
  }

  Widget _detailRow(
    String label,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets
              .symmetric(
        vertical: 11,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                const TextStyle(
              color: softText,
              fontSize: 9,
            ),
          ),
          const SizedBox(
            height: 3,
          ),
          Text(
            value.trim().isEmpty
                ? '-'
                : value,
            style:
                const TextStyle(
              color: darkText,
              fontSize: 11.5,
              fontWeight:
                  FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 1,
      color: softPurple
          .withValues(
        alpha: 0.35,
      ),
    );
  }

  Widget _buildEmpty({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return RefreshIndicator(
      color: primary,
      onRefresh:
          controller.refreshOrders,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.fromLTRB(
          30,
          75,
          30,
          110,
        ),
        children: [
          Icon(
            icon,
            size: 65,
            color: softPurple,
          ),
          const SizedBox(
            height: 17,
          ),
          Text(
            title,
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              color: darkText,
              fontSize: 17,
              fontWeight:
                  FontWeight.w900,
            ),
          ),
          const SizedBox(
            height: 7,
          ),
          Text(
            subtitle,
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              color: softText,
              height: 1.5,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatisticCard
    extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: 112,
      margin:
          const EdgeInsets.only(
        right: 9,
      ),
      padding:
          const EdgeInsets
              .symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color: AdminOrdersView
              .softPurple,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color:
                AdminOrdersView
                    .primary,
            size: 20,
          ),
          const SizedBox(
            width: 7,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  value.toString(),
                  style:
                      const TextStyle(
                    color:
                        AdminOrdersView
                            .darkText,
                    fontSize: 15,
                    fontWeight:
                        FontWeight
                            .w900,
                  ),
                ),
                Text(
                  label,
                  style:
                      const TextStyle(
                    color:
                        AdminOrdersView
                            .softText,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}