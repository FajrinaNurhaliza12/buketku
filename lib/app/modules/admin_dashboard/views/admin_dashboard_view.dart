import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/admin_order_model.dart';
import '../../../widgets/admin_bottom_navigation.dart';
import '../controllers/admin_dashboard_controller.dart';

class AdminDashboardView
    extends GetView<AdminDashboardController> {
  const AdminDashboardView({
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
        selectedIndex: 0,
      ),
      body: SafeArea(
        bottom: false,
        child: Obx(
          () {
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
              return _buildError();
            }

            return RefreshIndicator(
              color: primary,
              onRefresh: controller
                  .refreshDashboard,
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(
                  parent:
                      BouncingScrollPhysics(),
                ),
                padding:
                    const EdgeInsets.fromLTRB(
                  18,
                  16,
                  18,
                  110,
                ),
                children: [
                  _buildWelcome(),

                  const SizedBox(
                    height: 22,
                  ),

                  _sectionTitle(
                    'Ringkasan Toko',
                    'Data operasional BuketKu secara realtime.',
                  ),

                  const SizedBox(
                    height: 13,
                  ),

                  _buildSummaryGrid(),

                  const SizedBox(
                    height: 22,
                  ),

                  _sectionTitle(
                    'Akses Cepat',
                    'Kelola data utama aplikasi.',
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  _buildQuickActions(),

                  const SizedBox(
                    height: 22,
                  ),

                  _sectionTitle(
                    'Pesanan Terbaru',
                    'Tiga pesanan pelanggan terbaru.',
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  _buildRecentOrders(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Container(
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient:
            const LinearGradient(
          colors: [
            softPurple,
            rosePink,
            lightPink,
          ],
          begin: Alignment.topLeft,
          end:
              Alignment.bottomRight,
        ),
        borderRadius:
            BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: softPurple.withValues(
              alpha: 0.25,
            ),
            blurRadius: 24,
            offset: const Offset(
              0,
              10,
            ),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            padding:
                const EdgeInsets.all(3),
            decoration:
                const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: controller
                      .adminPhotoUrl
                      .isEmpty
                  ? const ColoredBox(
                      color: lightPink,
                      child: Icon(
                        Icons
                            .admin_panel_settings_rounded,
                        color: primary,
                        size: 35,
                      ),
                    )
                  : Image.network(
                      controller
                          .adminPhotoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace?
                            stackTrace,
                      ) {
                        return const ColoredBox(
                          color:
                              lightPink,
                          child: Icon(
                            Icons
                                .admin_panel_settings_rounded,
                            color:
                                primary,
                            size: 35,
                          ),
                        );
                      },
                    ),
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat datang kembali,',
                  style: TextStyle(
                    color: softText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  controller.adminName,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    color: darkText,
                    fontSize: 20,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  controller.adminEmail,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    color: softText,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 11,
      mainAxisSpacing: 11,
      childAspectRatio: 1.25,
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      children: [
        _SummaryCard(
          label: 'Produk',
          value: controller
              .totalProducts.value
              .toString(),
          icon:
              Icons.inventory_2_rounded,
        ),
        _SummaryCard(
          label: 'Diproses',
          value: controller
              .processingOrders.value
              .toString(),
          icon:
              Icons.pending_actions_rounded,
        ),
        _SummaryCard(
          label: 'Dikirim',
          value: controller
              .shippedOrders.value
              .toString(),
          icon:
              Icons.local_shipping_rounded,
        ),
        _SummaryCard(
          label: 'Selesai',
          value: controller
              .completedOrders.value
              .toString(),
          icon:
              Icons.check_circle_rounded,
        ),
        _SummaryCard(
          label: 'Pelanggan',
          value: controller
              .totalCustomers.value
              .toString(),
          icon: Icons.people_rounded,
        ),
        _SummaryCard(
          label: 'Produk Nonaktif',
          value: controller
              .unavailableProducts.value
              .toString(),
          icon:
              Icons.visibility_off_rounded,
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            title: 'Kelola Produk',
            subtitle:
                '${controller.totalProducts.value} produk',
            icon:
                Icons.inventory_2_outlined,
            onTap:
                controller.openProducts,
          ),
        ),
        const SizedBox(
          width: 11,
        ),
        Expanded(
          child: _ActionCard(
            title: 'Kelola Pesanan',
            subtitle:
                '${controller.totalOrders.value} pesanan',
            icon:
                Icons.receipt_long_outlined,
            onTap:
                controller.openOrders,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentOrders() {
    if (controller
        .recentOrders.isEmpty) {
      return Container(
        padding:
            const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(22),
          border: Border.all(
            color: softPurple,
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons
                  .receipt_long_outlined,
              color: primary,
              size: 38,
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              'Belum ada pesanan pelanggan.',
              style: TextStyle(
                color: softText,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          controller.recentOrders.map(
        (AdminOrderModel item) {
          return Container(
            margin:
                const EdgeInsets.only(
              bottom: 10,
            ),
            padding:
                const EdgeInsets.all(14),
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
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration:
                      BoxDecoration(
                    color: lightPink,
                    borderRadius:
                        BorderRadius
                            .circular(
                      14,
                    ),
                  ),
                  child: const Icon(
                    Icons
                        .shopping_bag_outlined,
                    color: primary,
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
                        item.displayCustomerName,
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          color: darkText,
                          fontSize: 12,
                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),
                      const SizedBox(
                        height: 3,
                      ),
                      Text(
                        '${item.order.totalQuantity} item • '
                        '#${controller.formatOrderId(item.order.id)}',
                        style:
                            const TextStyle(
                          color: softText,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  controller.formatRupiah(
                    item.order.totalPrice,
                  ),
                  style:
                      const TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),
              ],
            ),
          );
        },
      ).toList(),
    );
  }

  Widget _sectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: darkText,
            fontSize: 17,
            fontWeight:
                FontWeight.w900,
          ),
        ),
        const SizedBox(
          height: 3,
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: softText,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return RefreshIndicator(
      color: primary,
      onRefresh:
          controller.refreshDashboard,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.fromLTRB(
          28,
          110,
          28,
          100,
        ),
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 60,
            color: primary,
          ),
          const SizedBox(
            height: 15,
          ),
          Text(
            controller
                .errorMessage.value,
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              color: softText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard
    extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(21),
        border: Border.all(
          color: AdminDashboardView
              .softPurple,
        ),
        boxShadow: [
          BoxShadow(
            color: AdminDashboardView
                .softPurple
                .withValues(
              alpha: 0.12,
            ),
            blurRadius: 13,
            offset: const Offset(
              0,
              6,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color:
                AdminDashboardView.primary,
            size: 24,
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color:
                  AdminDashboardView
                      .darkText,
              fontSize: 23,
              fontWeight:
                  FontWeight.w900,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            style: const TextStyle(
              color:
                  AdminDashboardView
                      .softText,
              fontSize: 10,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard
    extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(22),
      child: Container(
        padding:
            const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(22),
          border: Border.all(
            color: AdminDashboardView
                .softPurple,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration:
                  BoxDecoration(
                color: AdminDashboardView
                    .lightPink,
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),
              child: Icon(
                icon,
                color:
                    AdminDashboardView
                        .primary,
              ),
            ),
            const SizedBox(
              height: 13,
            ),
            Text(
              title,
              style: const TextStyle(
                color:
                    AdminDashboardView
                        .darkText,
                fontSize: 12,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
            const SizedBox(
              height: 3,
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color:
                    AdminDashboardView
                        .softText,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}