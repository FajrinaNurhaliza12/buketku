import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/product_detail_controller.dart';

class ProductDetailView
    extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  static const Color backgroundColor =
      Color(0xFFFBEFEF);
  static const Color lightPink =
      Color(0xFFFFE2E2);
  static const Color rosePink =
      Color(0xFFF5CBCB);
  static const Color softPurple =
      Color(0xFFC5B3D3);

  static const Color primaryColor =
      Color(0xFF9678A8);
  static const Color darkText =
      Color(0xFF554652);
  static const Color secondaryText =
      Color(0xFF806F7A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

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
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // IMAGE
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      child: _buildProductImage(),
                    ),

                    // PRODUCT INFO
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        0,
                      ),
                      child: _buildProductInfo(),
                    ),

                    // DESCRIPTION
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        20,
                        24,
                        20,
                        0,
                      ),
                      child: _buildDescription(),
                    ),

                    // QUANTITY
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        20,
                        24,
                        20,
                        0,
                      ),
                      child: _buildQuantity(),
                    ),

                    // SUBTOTAL
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        120,
                      ),
                      child: _buildSubtotal(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ADD TO CART BUTTON
      bottomNavigationBar: _buildBottomAction(),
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
            onTap: Get.back,
            borderRadius:
                BorderRadius.circular(16),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white
                    .withValues(alpha: 0.85),
                borderRadius:
                    BorderRadius.circular(16),
                border: Border.all(
                  color: softPurple
                      .withValues(alpha: 0.35),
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

        const SizedBox(width: 14),

        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Detail Produk',
                style: TextStyle(
                  color: darkText,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Informasi lengkap buket',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),

        // CART
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: controller.openCart,
            borderRadius:
                BorderRadius.circular(16),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white
                    .withValues(alpha: 0.85),
                borderRadius:
                    BorderRadius.circular(16),
                border: Border.all(
                  color: softPurple
                      .withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: primaryColor,
                size: 21,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // PRODUCT IMAGE
  Widget _buildProductImage() {
    final product = controller.product;

    return Container(
      width: double.infinity,
      height: 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(
              alpha: 0.08,
            ),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            product.imageUrl.trim().isEmpty
                ? _buildImagePlaceholder()
                : Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) {
                      return _buildImagePlaceholder();
                    },
                    loadingBuilder: (
                      context,
                      child,
                      loadingProgress,
                    ) {
                      if (loadingProgress ==
                          null) {
                        return child;
                      }

                      return const Center(
                        child:
                            CircularProgressIndicator(
                          color:
                              primaryColor,
                          strokeWidth: 2.5,
                        ),
                      );
                    },
                  ),

            if (product.isPopular)
              Positioned(
                top: 15,
                left: 15,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration:
                      BoxDecoration(
                    color: Colors.white
                        .withValues(
                      alpha: 0.92,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize:
                        MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: primaryColor,
                        size: 15,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Populer',
                        style: TextStyle(
                          color:
                              primaryColor,
                          fontSize: 10,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: lightPink,
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          color: primaryColor,
          size: 75,
        ),
      ),
    );
  }

  // PRODUCT INFO
  Widget _buildProductInfo() {
    final product = controller.product;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: const TextStyle(
            color: darkText,
            fontSize: 23,
            fontWeight: FontWeight.w900,
            height: 1.25,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: Text(
                controller.formatRupiah(
                  product.price,
                ),
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 22,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
            ),

            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: product.stock > 0
                    ? lightPink
                    : const Color(
                        0xFFFFE0E0,
                      ),
                borderRadius:
                    BorderRadius.circular(
                  20,
                ),
              ),
              child: Row(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  Icon(
                    product.stock > 0
                        ? Icons
                            .inventory_2_outlined
                        : Icons
                            .remove_shopping_cart_outlined,
                    color: product.stock > 0
                        ? primaryColor
                        : Colors.redAccent,
                    size: 14,
                  ),

                  const SizedBox(width: 5),

                  Text(
                    product.stock > 0
                        ? 'Stok ${product.stock}'
                        : 'Stok Habis',
                    style: TextStyle(
                      color:
                          product.stock > 0
                              ? primaryColor
                              : Colors.redAccent,
                      fontSize: 10.5,
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // DESCRIPTION
  Widget _buildDescription() {
    final product = controller.product;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:
            Colors.white.withValues(
          alpha: 0.82,
        ),
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.description_outlined,
                color: primaryColor,
                size: 19,
              ),

              SizedBox(width: 8),

              Text(
                'Deskripsi Produk',
                style: TextStyle(
                  color: darkText,
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            product.description
                    .trim()
                    .isEmpty
                ? 'Belum ada deskripsi untuk produk ini.'
                : product.description,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 12.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // QUANTITY
  Widget _buildQuantity() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:
            Colors.white.withValues(
          alpha: 0.82,
        ),
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Jumlah Pesanan',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Pilih jumlah yang ingin dibeli.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Obx(
            () {
              return Container(
                decoration:
                    BoxDecoration(
                  color: lightPink,
                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: controller
                              .canDecrease
                          ? controller
                              .decreaseQuantity
                          : null,
                      icon: Icon(
                        Icons.remove_rounded,
                        color: controller
                                .canDecrease
                            ? primaryColor
                            : secondaryText
                                .withValues(
                                alpha: 0.35,
                              ),
                      ),
                    ),

                    SizedBox(
                      width: 34,
                      child: Text(
                        '${controller.quantity.value}',
                        textAlign:
                            TextAlign.center,
                        style:
                            const TextStyle(
                          color: darkText,
                          fontSize: 15,
                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: controller
                              .canIncrease
                          ? controller
                              .increaseQuantity
                          : null,
                      icon: Icon(
                        Icons.add_rounded,
                        color: controller
                                .canIncrease
                            ? primaryColor
                            : secondaryText
                                .withValues(
                                alpha: 0.35,
                              ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // SUBTOTAL
  Widget _buildSubtotal() {
    return Obx(
      () {
        return Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
          decoration: BoxDecoration(
            gradient:
                const LinearGradient(
              colors: [
                lightPink,
                rosePink,
              ],
              begin:
                  Alignment.centerLeft,
              end:
                  Alignment.centerRight,
            ),
            borderRadius:
                BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Subtotal',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),

              Text(
                controller.formatRupiah(
                  controller.subtotal,
                ),
                style:
                    const TextStyle(
                  color: primaryColor,
                  fontSize: 18,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // BOTTOM ACTION
  Widget _buildBottomAction() {
    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(
          top: Radius.circular(28),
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
            final bool available =
                controller.hasStock;

            final bool loading =
                controller
                    .isAddingToCart.value;

            return Row(
              children: [
                // CART BUTTON
                SizedBox(
                  width: 54,
                  height: 54,
                  child: OutlinedButton(
                    onPressed:
                        controller.openCart,
                    style:
                        OutlinedButton.styleFrom(
                      padding:
                          EdgeInsets.zero,
                      foregroundColor:
                          primaryColor,
                      side: const BorderSide(
                        color: softPurple,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          17,
                        ),
                      ),
                    ),
                    child: const Icon(
                      Icons
                          .shopping_bag_outlined,
                      size: 22,
                    ),
                  ),
                ),

                const SizedBox(width: 11),

                // ADD TO CART
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child:
                        FilledButton(
                      onPressed:
                          available &&
                                  !loading
                              ? controller
                                  .addToCart
                              : null,
                      style:
                          FilledButton.styleFrom(
                        backgroundColor:
                            primaryColor,
                        disabledBackgroundColor:
                            secondaryText
                                .withValues(
                          alpha: 0.30,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            17,
                          ),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color:
                                    Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,
                              children: [
                                const Icon(
                                  Icons
                                      .add_shopping_cart_rounded,
                                  size: 20,
                                ),
                                const SizedBox(
                                  width: 7,
                                ),
                                Text(
                                  available
                                      ? 'Tambah ke Keranjang'
                                      : 'Stok Habis',
                                  style:
                                      const TextStyle(
                                    fontSize:
                                        13,
                                    fontWeight:
                                        FontWeight
                                            .w900,
                                  ),
                                ),
                              ],
                            ),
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