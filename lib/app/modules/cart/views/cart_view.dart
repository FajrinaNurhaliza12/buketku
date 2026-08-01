import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/cart_item_model.dart';
import '../controllers/cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({
    super.key,
  });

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

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // BODY
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                14,
                18,
                12,
              ),
              child: _buildHeader(),
            ),

            // CONTENT
            Expanded(
              child: Obx(
                () {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    );
                  }

                  if (controller.cartItems.isEmpty) {
                    return _buildEmptyCart();
                  }

                  return RefreshIndicator(
                    color: primaryColor,

                    // Menggunakan fungsi controller terbaru.
                    onRefresh: controller.refreshCart,

                    child: ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        18,
                        8,
                        18,
                        130,
                      ),
                      children: [
                        // SUMMARY
                        _buildCartSummary(),

                        const SizedBox(
                          height: 18,
                        ),

                        // CART ITEMS
                        ...controller.cartItems.map(
                          (
                            CartItemModel item,
                          ) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: 14,
                              ),
                              child: _buildCartItem(
                                item,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // CHECKOUT
      bottomNavigationBar: Obx(
        () {
          if (controller.isLoading.value ||
              controller.cartItems.isEmpty) {
            return const SizedBox.shrink();
          }

          return _buildCheckoutSection();
        },
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        // BACK
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Get.back<void>();
            },
            borderRadius: BorderRadius.circular(
              16,
            ),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(
                  alpha: 0.85,
                ),
                borderRadius: BorderRadius.circular(
                  16,
                ),
                border: Border.all(
                  color: softPurple.withValues(
                    alpha: 0.35,
                  ),
                ),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: primaryColor,
                size: 18,
              ),
            ),
          ),
        ),

        const SizedBox(
          width: 14,
        ),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Keranjang',
                style: TextStyle(
                  color: darkText,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(
                height: 2,
              ),
              Text(
                'Produk yang akan kamu pesan',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),

        // DELETE ALL
        Obx(
          () {
            if (controller.cartItems.isEmpty) {
              return const SizedBox.shrink();
            }

            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap:
                    controller.showClearCartConfirmation,
                borderRadius: BorderRadius.circular(
                  16,
                ),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.85,
                    ),
                    borderRadius: BorderRadius.circular(
                      16,
                    ),
                    border: Border.all(
                      color: rosePink,
                    ),
                  ),
                  child: const Icon(
                    Icons.delete_sweep_outlined,
                    color: Color(
                      0xFFB86B7F,
                    ),
                    size: 21,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // CART SUMMARY
  Widget _buildCartSummary() {
    return Obx(
      () {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(
            18,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                lightPink,
                rosePink,
                softPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(
              24,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(
                  alpha: 0.12,
                ),
                blurRadius: 20,
                offset: const Offset(
                  0,
                  9,
                ),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.55,
                  ),
                  borderRadius: BorderRadius.circular(
                    16,
                  ),
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: primaryColor,
                  size: 25,
                ),
              ),

              const SizedBox(
                width: 13,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Keranjang Belanja',
                      style: TextStyle(
                        color: darkText,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      '${controller.totalProducts} jenis produk • '
                      '${controller.totalQuantity} item',
                      style: const TextStyle(
                        color: secondaryText,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // CART ITEM
  Widget _buildCartItem(
    CartItemModel item,
  ) {
    return Obx(
      () {
        final bool processing =
            controller.processingProductId.value ==
                item.productId;

        return Container(
          padding: const EdgeInsets.all(
            12,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(
              alpha: 0.90,
            ),
            borderRadius: BorderRadius.circular(
              22,
            ),
            border: Border.all(
              color: softPurple.withValues(
                alpha: 0.25,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: darkText.withValues(
                  alpha: 0.05,
                ),
                blurRadius: 15,
                offset: const Offset(
                  0,
                  7,
                ),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  17,
                ),
                child: SizedBox(
                  width: 92,
                  height: 108,
                  child: item.imageUrl.trim().isEmpty
                      ? _buildImagePlaceholder()
                      : Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) {
                            return _buildImagePlaceholder();
                          },
                          loadingBuilder: (
                            BuildContext context,
                            Widget child,
                            ImageChunkEvent?
                                loadingProgress,
                          ) {
                            if (loadingProgress == null) {
                              return child;
                            }

                            return const Center(
                              child:
                                  CircularProgressIndicator(
                                color: primaryColor,
                                strokeWidth: 2,
                              ),
                            );
                          },
                        ),
                ),
              ),

              const SizedBox(
                width: 12,
              ),

              // PRODUCT INFO
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 2,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: darkText,
                              fontSize: 13,
                              fontWeight:
                                  FontWeight.w900,
                              height: 1.25,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        // DELETE
                        InkWell(
                          onTap: processing
                              ? null
                              : () {
                                  controller
                                      .showDeleteConfirmation(
                                    item,
                                  );
                                },
                          borderRadius: BorderRadius.circular(
                            20,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(
                              4,
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: Color(
                                0xFFB86B7F,
                              ),
                              size: 19,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    Text(
                      controller.formatRupiah(
                        item.price,
                      ),
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      'Stok ${item.stock}',
                      style: const TextStyle(
                        color: secondaryText,
                        fontSize: 9.5,
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // QUANTITY + SUBTOTAL
                    Row(
                      children: [
                        // QUANTITY
                        Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: lightPink,
                            borderRadius: BorderRadius.circular(
                              13,
                            ),
                          ),
                          child: processing
                              ? const SizedBox(
                                  width: 108,
                                  child: Center(
                                    child: SizedBox(
                                      width: 17,
                                      height: 17,
                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisSize:
                                      MainAxisSize.min,
                                  children: [
                                    // MINUS

                                    InkWell(
                                      onTap: () {
                                        controller
                                            .decreaseQuantity(
                                          item,
                                        );
                                      },
                                      borderRadius:
                                          BorderRadius.circular(
                                        12,
                                      ),
                                      child: const SizedBox(
                                        width: 35,
                                        height: 36,
                                        child: Icon(
                                          Icons.remove_rounded,
                                          color: primaryColor,
                                          size: 18,
                                        ),
                                      ),
                                    ),

                                    // VALUE

                                    SizedBox(
                                      width: 36,
                                      child: Text(
                                        '${item.quantity}',
                                        textAlign:
                                            TextAlign.center,
                                        style: const TextStyle(
                                          color: darkText,
                                          fontSize: 13,
                                          fontWeight:
                                              FontWeight.w900,
                                        ),
                                      ),
                                    ),

                                    // PLUS

                                    InkWell(
                                      onTap:
                                          item.quantity <
                                                  item.stock
                                              ? () {
                                                  controller
                                                      .increaseQuantity(
                                                    item,
                                                  );
                                                }
                                              : null,
                                      borderRadius:
                                          BorderRadius.circular(
                                        12,
                                      ),
                                      child: SizedBox(
                                        width: 35,
                                        height: 36,
                                        child: Icon(
                                          Icons.add_rounded,
                                          color:
                                              item.quantity <
                                                      item.stock
                                                  ? primaryColor
                                                  : secondaryText
                                                      .withValues(
                                                      alpha:
                                                          0.35,
                                                    ),
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),

                        const Spacer(),

                        // SUBTOTAL ITEM

                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Subtotal',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 8.5,
                              ),
                            ),

                            const SizedBox(
                              height: 2,
                            ),

                            Text(
                              controller.formatRupiah(
                                item.subtotal,
                              ),
                              style: const TextStyle(
                                color: darkText,
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // EMPTY CART
  Widget _buildEmptyCart() {
    return RefreshIndicator(
      color: primaryColor,
      onRefresh: controller.refreshCart,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 35,
        ),
        children: [
          const SizedBox(
            height: 100,
          ),

          Center(
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    lightPink,
                    rosePink,
                    softPurple,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(
                      alpha: 0.15,
                    ),
                    blurRadius: 25,
                    offset: const Offset(
                      0,
                      12,
                    ),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: primaryColor,
                size: 54,
              ),
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          const Text(
            'Keranjang Masih Kosong',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          const Text(
            'Pilih buket yang kamu suka dan tambahkan ke keranjang.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
              height: 1.55,
            ),
          ),

          const SizedBox(
            height: 24,
          ),

          Center(
            child: SizedBox(
              height: 49,
              child: FilledButton.icon(
                onPressed: () {
                  Get.back<void>();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      16,
                    ),
                  ),
                ),
                icon: const Icon(
                  Icons.storefront_outlined,
                ),
                label: const Text(
                  'Lihat Katalog',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // IMAGE PLACEHOLDER
  Widget _buildImagePlaceholder() {
    return Container(
      color: lightPink,
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          color: primaryColor,
          size: 37,
        ),
      ),
    );
  }

  // CHECKOUT SECTION
  Widget _buildCheckoutSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(
          top: Radius.circular(
            28,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(
              alpha: 0.08,
            ),
            blurRadius: 24,
            offset: const Offset(
              0,
              -7,
            ),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Obx(
          () {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // TOTAL
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 10,
                            ),
                          ),

                          const SizedBox(
                            height: 3,
                          ),

                          Text(
                            controller.formatRupiah(
                              controller.totalPrice,
                            ),
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: lightPink,
                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                      child: Text(
                        '${controller.totalQuantity} item',
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 10,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 12,
                ),

                // CHECKOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: controller.checkout,
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          17,
                        ),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Text(
                          'Lanjut Checkout',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),
                        SizedBox(
                          width: 7,
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 19,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}