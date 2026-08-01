import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/category_model.dart';
import '../../../models/product_model.dart';
import '../../../models/user_model.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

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
      key: controller.scaffoldKey,
      backgroundColor: backgroundColor,

      // DRAWER
      drawer: _buildDrawer(),

      body: Stack(
        children: [
          // DEKORASI BACKGROUND
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: softPurple.withValues(alpha: 0.22),
              ),
            ),
          ),

          Positioned(
            top: 350,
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
              onRefresh: () async {
                await Future<void>.delayed(
                  const Duration(milliseconds: 400),
                );
              },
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
                        14,
                        20,
                        0,
                      ),
                      child: _buildHeader(),
                    ),
                  ),

                  // GREETING
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        22,
                        20,
                        0,
                      ),
                      child: _buildGreeting(),
                    ),
                  ),

                  // INFO CARD
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        18,
                        20,
                        0,
                      ),
                      child: _buildInfoCard(),
                    ),
                  ),

                  // CATEGORY TITLE
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        27,
                        20,
                        0,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kategori Buket',
                                  style: TextStyle(
                                    color: darkText,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Pilih kategori sesuai buket yang kamu cari.',
                                  style: TextStyle(
                                    color: secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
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
                                onPressed: controller.clearCategory,
                                child: const Text(
                                  'Reset',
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

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 14),
                  ),

                  // CATEGORY LIST
                  SliverToBoxAdapter(
                    child: _buildCategories(),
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

                  // PRODUCT SECTION TITLE
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        27,
                        20,
                        14,
                      ),
                      child: _buildProductTitle(),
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

      // NAVBAR HOME
      bottomNavigationBar: _buildHomeBottomNavigation(),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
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
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.14),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_florist_rounded,
            color: primaryColor,
            size: 27,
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
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Hadiah indah, cerita bermakna',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        // PROFILE / DRAWER
        Obx(
          () {
            final UserModel? user =
                controller.session.currentUser.value;

            final bool guest =
                controller.session.isGuest.value;

            final String photoUrl =
                user?.photoUrl.trim() ?? '';

            return InkWell(
              onTap: controller.openDrawer,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: softPurple.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    _buildSmallAvatar(
                      photoUrl: photoUrl,
                      guest: guest,
                    ),
                    const SizedBox(width: 7),
                    const Icon(
                      Icons.menu_rounded,
                      color: primaryColor,
                      size: 19,
                    ),
                    const SizedBox(width: 3),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSmallAvatar({
    required String photoUrl,
    required bool guest,
  }) {
    if (!guest && photoUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          photoUrl,
          width: 34,
          height: 34,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return _defaultSmallAvatar();
          },
        ),
      );
    }

    return _defaultSmallAvatar();
  }

  Widget _defaultSmallAvatar() {
    return const CircleAvatar(
      radius: 17,
      backgroundColor: lightPink,
      child: Icon(
        Icons.person_rounded,
        color: primaryColor,
        size: 19,
      ),
    );
  }

  // GREETING
  Widget _buildGreeting() {
    return Obx(
      () {
        final UserModel? user =
            controller.session.currentUser.value;

        final bool guest =
            controller.session.isGuest.value;

        final String name =
            user?.name.trim() ?? '';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              guest || name.isEmpty
                  ? 'Halo, Tamu 👋'
                  : 'Halo, $name 👋',
              style: const TextStyle(
                color: darkText,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              guest
                  ? 'Temukan buket yang cocok untuk momen spesialmu.'
                  : 'Buket cantik apa yang kamu cari hari ini?',
              style: const TextStyle(
                color: secondaryText,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ],
        );
      },
    );
  }

  // INFO CARD
  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            rosePink,
            lightPink,
            softPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.13),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buket untuk setiap momen 💐',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                SizedBox(height: 7),

                Text(
                  'Pilih kategori favoritmu dan temukan buket yang paling cocok.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.local_florist_rounded,
              color: primaryColor,
              size: 40,
            ),
          ),
        ],
      ),
    );
  }

  // CATEGORIES
  Widget _buildCategories() {
    return Obx(
      () {
        if (controller.isLoadingCategories.value) {
          return const SizedBox(
            height: 94,
            child: Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            ),
          );
        }

        if (controller.categories.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: _EmptyBox(
              icon: Icons.category_outlined,
              title: 'Kategori belum tersedia',
              subtitle:
                  'Data kategori belum ditemukan di Firebase.',
            ),
          );
        }

        return SizedBox(
          height: 94,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final CategoryModel category =
                  controller.categories[index];

              final bool selected =
                  controller.selectedCategoryId.value ==
                      category.id;

              return AnimatedScale(
                scale: selected ? 1.04 : 1.0,
                duration: const Duration(
                  milliseconds: 180,
                ),
                curve: Curves.easeOut,
                child: InkWell(
                  onTap: () {
                    controller.selectCategory(
                      category.id,
                    );
                  },
                  borderRadius: BorderRadius.circular(22),
                  child: AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 220,
                    ),
                    curve: Curves.easeOut,
                    width: 150,
                    margin: const EdgeInsets.only(
                      right: 12,
                      top: 3,
                      bottom: 3,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? primaryColor
                          : Colors.white.withValues(
                              alpha: 0.82,
                            ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: selected
                            ? primaryColor
                            : softPurple.withValues(
                                alpha: 0.40,
                              ),
                        width: selected ? 1.8 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: selected
                              ? primaryColor.withValues(
                                  alpha: 0.25,
                                )
                              : darkText.withValues(
                                  alpha: 0.04,
                                ),
                          blurRadius: selected ? 16 : 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(
                            milliseconds: 220,
                          ),
                          width: 39,
                          height: 39,
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white
                                    .withValues(alpha: 0.92)
                                : lightPink,
                            borderRadius:
                                BorderRadius.circular(13),
                          ),
                          child: Icon(
                            selected
                                ? Icons.check_rounded
                                : Icons.local_florist_rounded,
                            color: primaryColor,
                            size: 21,
                          ),
                        ),

                        const SizedBox(width: 9),

                        Expanded(
                          child: Text(
                            category.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : darkText,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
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
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: softPurple.withValues(alpha: 0.38),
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
              contentPadding:
                  const EdgeInsets.symmetric(
                vertical: 15,
              ),
              hintText: 'Cari nama buket...',
              hintStyle: const TextStyle(
                color: secondaryText,
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: primaryColor,
              ),
              suffixIcon: hasSearch
                  ? IconButton(
                      onPressed:
                          controller.clearSearch,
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

  // PRODUCT TITLE
  Widget _buildProductTitle() {
    return Row(
      children: [
        Expanded(
          child: Obx(
            () {
              final bool hasCategory =
                  controller.selectedCategoryId
                      .value.isNotEmpty;

              final bool hasSearch =
                  controller.searchKeyword
                      .value.isNotEmpty;

              return Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    hasCategory || hasSearch
                        ? 'Hasil Produk'
                        : 'Pilihan Untukmu',
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    hasCategory || hasSearch
                        ? '${controller.filteredProductCount} produk ditemukan'
                        : 'Beberapa buket pilihan dari BuketKu.',
                    style: const TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        TextButton(
          onPressed: controller.openCatalog,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lihat Semua',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 3),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: primaryColor,
                size: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // PRODUCTS
  Widget _buildProducts() {
    return Obx(
      () {
        if (controller.isLoadingProducts.value) {
          return const SizedBox(
            height: 240,
            child: Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            ),
          );
        }

        final List<ProductModel> products =
            controller.homeProducts;

        if (products.isEmpty) {
          return const _EmptyBox(
            icon: Icons.search_off_rounded,
            title: 'Produk tidak ditemukan',
            subtitle:
                'Coba pilih kategori lain atau ubah kata pencarian.',
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 13,
            mainAxisSpacing: 14,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final ProductModel product =
                products[index];

            return _ProductCard(
              product: product,

              // PERUBAHAN:
              // CARD PRODUK HOME -> KATALOG
              onTap: controller.openCatalog,
            );
          },
        );
      },
    );
  }

  // DRAWER
  Widget _buildDrawer() {
    return Drawer(
      width: 305,
      backgroundColor: backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildDrawerHeader(),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  14,
                  14,
                  14,
                  10,
                ),
                children: [
                  _drawerItem(
                    icon: Icons.home_rounded,
                    title: 'Beranda',
                    active: true,
                    onTap: controller.openHome,
                  ),

                  _drawerItem(
                    icon: Icons.storefront_rounded,
                    title: 'Katalog Buket',
                    onTap: controller.openCatalog,
                  ),

                  _drawerItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Pesanan Saya',
                    onTap: controller.openOrders,
                  ),

                  _drawerItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Profil',
                    onTap: controller.openProfile,
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                    child: Divider(),
                  ),

                  _drawerItem(
                    icon: Icons.info_outline_rounded,
                    title: 'Tentang BuketKu',
                    onTap: controller.openAbout,
                  ),
                ],
              ),
            ),

            Obx(
              () {
                final bool loggedIn =
                    controller
                            .session.currentUser.value !=
                        null &&
                    !controller.session.isGuest.value;

                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    18,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: loggedIn
                        ? OutlinedButton.icon(
                            onPressed: controller
                                .showLogoutConfirmation,
                            icon: const Icon(
                              Icons.logout_rounded,
                            ),
                            label: const Text(
                              'Keluar dari Akun',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.w800,
                              ),
                            ),
                            style:
                                OutlinedButton.styleFrom(
                              foregroundColor:
                                  const Color(
                                0xFF9A5267,
                              ),
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  16,
                                ),
                              ),
                            ),
                          )
                        : FilledButton.icon(
                            onPressed:
                                controller.openLogin,
                            icon: const Icon(
                              Icons.login_rounded,
                            ),
                            label: const Text(
                              'Masuk ke Akun',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.w800,
                              ),
                            ),
                            style:
                                FilledButton.styleFrom(
                              backgroundColor:
                                  primaryColor,
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  16,
                                ),
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // DRAWER HEADER
  Widget _buildDrawerHeader() {
    return Obx(
      () {
        final UserModel? user =
            controller.session.currentUser.value;

        final bool guest =
            controller.session.isGuest.value;

        final String name =
            user?.name.trim() ?? '';

        final String email =
            user?.email.trim() ?? '';

        final String photo =
            user?.photoUrl.trim() ?? '';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(
            20,
            22,
            20,
            20,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                rosePink,
                softPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildDrawerAvatar(
                photoUrl: photo,
                guest: guest,
              ),

              const SizedBox(height: 13),

              Text(
                guest || name.isEmpty
                    ? 'Tamu BuketKu'
                    : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                guest || email.isEmpty
                    ? 'Masuk untuk menikmati semua fitur'
                    : email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrawerAvatar({
    required String photoUrl,
    required bool guest,
  }) {
    return Container(
      width: 67,
      height: 67,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: !guest && photoUrl.isNotEmpty
            ? Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return _drawerDefaultAvatar();
                },
              )
            : _drawerDefaultAvatar(),
      ),
    );
  }

  Widget _drawerDefaultAvatar() {
    return Container(
      color: lightPink,
      child: const Icon(
        Icons.person_rounded,
        color: primaryColor,
        size: 34,
      ),
    );
  }

  // DRAWER ITEM
  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        tileColor: active
            ? lightPink.withValues(alpha: 0.75)
            : Colors.transparent,
        leading: Icon(
          icon,
          color: active
              ? primaryColor
              : secondaryText,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: active
                ? primaryColor
                : darkText,
            fontWeight: active
                ? FontWeight.w800
                : FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: secondaryText,
          size: 19,
        ),
      ),
    );
  }

  // NAVBAR HOME
  Widget _buildHomeBottomNavigation() {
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
          selectedIndex: 0,
          onDestinationSelected:
              controller.changeBottomNavigation,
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
            color: Colors.white.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: HomeView.softPurple.withValues(
                alpha: 0.25,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: HomeView.darkText.withValues(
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
                                      color: HomeView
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
                        top: 9,
                        left: 9,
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
                              color:
                                  HomeView.primaryColor,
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
                        color: HomeView.darkText,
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
                        color:
                            HomeView.primaryColor,
                        fontSize: 13.5,
                        fontWeight:
                            FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          color:
                              HomeView.secondaryText,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Stok ${product.stock}',
                          style: const TextStyle(
                            color: HomeView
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

  Widget _imagePlaceholder() {
    return Container(
      color: HomeView.lightPink,
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          color: HomeView.primaryColor,
          size: 43,
        ),
      ),
    );
  }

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
// EMPTY BOX
class _EmptyBox extends StatelessWidget {
  const _EmptyBox({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: HomeView.softPurple.withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: HomeView.primaryColor,
            size: 40,
          ),

          const SizedBox(height: 11),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: HomeView.darkText,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: HomeView.secondaryText,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}