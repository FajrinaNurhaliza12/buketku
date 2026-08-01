import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/category_model.dart';
import '../../../models/product_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/catalog_controller.dart';

class CatalogView extends GetView<CatalogController> {
  const CatalogView({super.key});

  static const Color backgroundColor = Color(0xFFFBEFEF);
  static const Color lightPink = Color(0xFFFFE2E2);
  static const Color rosePink = Color(0xFFF5CBCB);
  static const Color softPurple = Color(0xFFC5B3D3);

  static const Color primaryColor = Color(0xFF9678A8);
  static const Color darkText = Color(0xFF554652);
  static const Color secondaryText = Color(0xFF806F7A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: Stack(
        children: [
          // BACKGROUND DECORATION
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: softPurple.withValues(alpha: 0.20),
              ),
            ),
          ),

          Positioned(
            bottom: 100,
            left: -90,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rosePink.withValues(alpha: 0.20),
              ),
            ),
          ),

          // CONTENT
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: primaryColor,
              onRefresh: controller.refreshCatalog,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // HEADER
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        16,
                        20,
                        0,
                      ),
                      child: _buildHeader(),
                    ),
                  ),

                  // TITLE
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        24,
                        20,
                        0,
                      ),
                      child: Text(
                        'Katalog Buket',
                        style: TextStyle(
                          color: darkText,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        6,
                        20,
                        0,
                      ),
                      child: Text(
                        'Temukan buket favorit untuk setiap momen spesial.',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),

                  // SEARCH
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        0,
                      ),
                      child: _buildSearch(),
                    ),
                  ),

                  // CATEGORY TITLE
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        24,
                        20,
                        12,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Kategori',
                              style: TextStyle(
                                color: darkText,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),

                          Obx(
                            () {
                              if (controller
                                  .selectedCategoryId
                                  .value
                                  .isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return TextButton(
                                onPressed:
                                    controller.showAllCategories,
                                child: const Text(
                                  'Semua',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // CATEGORY LIST
                  SliverToBoxAdapter(
                    child: _buildCategories(),
                  ),

                  // PRODUCT TITLE
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        25,
                        20,
                        14,
                      ),
                      child: _buildProductHeader(),
                    ),
                  ),

                  // PRODUCT GRID
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        120,
                      ),
                      child: _buildProducts(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // NAVBAR KHUSUS CATALOG
      bottomNavigationBar: _buildCatalogBottomNavigation(),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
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
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.local_florist_rounded,
            color: primaryColor,
            size: 25,
          ),
        ),

        const SizedBox(width: 11),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BuketKu',
                style: TextStyle(
                  color: darkText,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Katalog bunga & hadiah',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),

        // CART ICON
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: controller.openCart,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: softPurple.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: primaryColor,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // SEARCH
  Widget _buildSearch() {
    return Obx(
      () {
        final bool hasSearch =
            controller.searchKeyword.value.isNotEmpty;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: softPurple.withValues(alpha: 0.40),
            ),
            boxShadow: [
              BoxShadow(
                color: darkText.withValues(alpha: 0.05),
                blurRadius: 15,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: TextField(
            controller: controller.searchController,
            onChanged: controller.searchProduct,
            textInputAction: TextInputAction.search,
            style: const TextStyle(
              color: darkText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 15,
              ),
              hintText: 'Cari nama buket...',
              hintStyle: const TextStyle(
                color: secondaryText,
                fontSize: 12.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: primaryColor,
              ),
              suffixIcon: hasSearch
                  ? IconButton(
                      onPressed: controller.clearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: primaryColor,
                        size: 20,
                      ),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }

  // CATEGORIES
  Widget _buildCategories() {
    return Obx(
      () {
        if (controller.isLoadingCategories.value) {
          return const SizedBox(
            height: 65,
            child: Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            ),
          );
        }

        if (controller.categories.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Kategori belum tersedia.',
              style: TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
          );
        }

        return SizedBox(
          height: 48,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: controller.categories.length + 1,
            itemBuilder: (context, index) {
              // SEMUA
              if (index == 0) {
                final bool selected =
                    controller.selectedCategoryId.value.isEmpty;

                return _CategoryChip(
                  title: 'Semua',
                  selected: selected,
                  icon: Icons.apps_rounded,
                  onTap: controller.showAllCategories,
                );
              }

              // FIRESTORE CATEGORY
              final CategoryModel category =
                  controller.categories[index - 1];

              final bool selected =
                  controller.selectedCategoryId.value ==
                      category.id;

              return _CategoryChip(
                title: category.name,
                selected: selected,
                icon: Icons.local_florist_rounded,
                onTap: () {
                  controller.selectCategory(
                    category.id,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  // PRODUCT HEADER
  Widget _buildProductHeader() {
    return Obx(
      () {
        final int count =
            controller.filteredProducts.length;

        return Row(
          children: [
            const Expanded(
              child: Text(
                'Semua Produk',
                style: TextStyle(
                  color: darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: lightPink,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count produk',
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // PRODUCTS
  Widget _buildProducts() {
    return Obx(
      () {
        if (controller.isLoadingProducts.value) {
          return const SizedBox(
            height: 260,
            child: Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            ),
          );
        }

        final List<ProductModel> products =
            controller.filteredProducts;

        if (products.isEmpty) {
          return _buildEmptyProducts();
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 13,
            mainAxisSpacing: 14,
            childAspectRatio: 0.67,
          ),
          itemBuilder: (context, index) {
            final ProductModel product =
                products[index];

            return _ProductCard(
              product: product,
              onTap: () {
                controller.openProduct(
                  product,
                );
              },
            );
          },
        );
      },
    );
  }

  // EMPTY PRODUCTS
  Widget _buildEmptyProducts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: softPurple.withValues(alpha: 0.25),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            color: primaryColor,
            size: 46,
          ),

          SizedBox(height: 12),

          Text(
            'Produk tidak ditemukan',
            style: TextStyle(
              color: darkText,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Coba gunakan kata pencarian atau kategori yang berbeda.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVBAR
  Widget _buildCatalogBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(alpha: 0.09),
            blurRadius: 25,
            offset: const Offset(0, -7),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          height: 72,

          // Catalog aktif.
          selectedIndex: 1,

          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                Get.offAllNamed(
                  Routes.HOME,
                );
                break;

              case 1:
                // Sudah di Catalog.
                break;

              case 2:
                controller.openOrders();
                break;

              case 3:
                controller.openProfile();
                break;
            }
          },

          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: lightPink,

          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
                color: secondaryText,
              ),
              selectedIcon: Icon(
                Icons.home_rounded,
                color: primaryColor,
              ),
              label: 'Beranda',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.storefront_outlined,
                color: secondaryText,
              ),
              selectedIcon: Icon(
                Icons.storefront_rounded,
                color: primaryColor,
              ),
              label: 'Katalog',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.receipt_long_outlined,
                color: secondaryText,
              ),
              selectedIcon: Icon(
                Icons.receipt_long_rounded,
                color: primaryColor,
              ),
              label: 'Pesanan',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.person_outline_rounded,
                color: secondaryText,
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

// CATEGORY CHIP
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.title,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.03 : 1,
      duration: const Duration(
        milliseconds: 180,
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          right: 10,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(
                milliseconds: 200,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? CatalogView.primaryColor
                    : Colors.white.withValues(
                        alpha: 0.88,
                      ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? CatalogView.primaryColor
                      : CatalogView.softPurple.withValues(
                          alpha: 0.38,
                        ),
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: CatalogView.primaryColor
                              .withValues(alpha: 0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.check_rounded
                        : icon,
                    color: selected
                        ? Colors.white
                        : CatalogView.primaryColor,
                    size: 16,
                  ),

                  const SizedBox(width: 6),

                  Text(
                    title,
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : CatalogView.darkText,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// PRODUCT CARD
class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(
              alpha: 0.92,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: CatalogView.softPurple.withValues(
                alpha: 0.24,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: CatalogView.darkText.withValues(
                  alpha: 0.055,
                ),
                blurRadius: 15,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // IMAGE
              Expanded(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                        child: product.imageUrl
                                .trim()
                                .isEmpty
                            ? _imagePlaceholder()
                            : Image.network(
                                product.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) {
                                  return _imagePlaceholder();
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
                                      color: CatalogView
                                          .primaryColor,
                                      strokeWidth: 2,
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),

                    if (product.isPopular)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white
                                .withValues(alpha: 0.92),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Populer',
                            style: TextStyle(
                              color: CatalogView
                                  .primaryColor,
                              fontSize: 8.5,
                              fontWeight:
                                  FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // INFORMATION
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  11,
                  12,
                  13,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CatalogView.darkText,
                        fontSize: 12.5,
                        fontWeight:
                            FontWeight.w800,
                        height: 1.25,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _formatRupiah(
                        product.price,
                      ),
                      style: const TextStyle(
                        color: CatalogView
                            .primaryColor,
                        fontSize: 13.5,
                        fontWeight:
                            FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          color: CatalogView
                              .secondaryText,
                          size: 12,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          'Stok ${product.stock}',
                          style: const TextStyle(
                            color: CatalogView
                                .secondaryText,
                            fontSize: 9.5,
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
    );
  }

  // IMAGE PLACEHOLDER
  Widget _imagePlaceholder() {
    return Container(
      color: CatalogView.lightPink,
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          color: CatalogView.primaryColor,
          size: 43,
        ),
      ),
    );
  }

  // FORMAT PRICE
  static String _formatRupiah(int value) {
    final String number =
        value.toString();

    final String formatted =
        number.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
  }
}