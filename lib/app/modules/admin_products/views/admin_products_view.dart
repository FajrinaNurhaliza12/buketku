import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../models/product_model.dart';
import '../../../widgets/admin_bottom_navigation.dart';
import '../controllers/admin_products_controller.dart';

class AdminProductsView
    extends GetView<AdminProductsController> {
  const AdminProductsView({
    super.key,
  });

  static const Color background =
      Color(0xFFFBEFEF);

  static const Color primary =
      Color(0xFF9678A8);

  static const Color darkText =
      Color(0xFF554652);

  static const Color softText =
      Color(0xFF806F7A);

  static const Color softPurple =
      Color(0xFFC5B3D3);

  static const Color lightPink =
      Color(0xFFFFE2E2);

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar:
          const AdminBottomNavigation(
        selectedIndex: 1,
      ),
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor:
            Colors.transparent,
        elevation: 0,
        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Produk Admin',
              style: TextStyle(
                color: darkText,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'Kelola produk katalog BuketKu',
              style: TextStyle(
                color: softText,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed:
                controller.refreshData,
            tooltip: 'Muat ulang',
            icon: const Icon(
              Icons.refresh_rounded,
              color: primary,
            ),
          ),
        ],
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _openCreateForm,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(
          Icons.add_rounded,
        ),
        label: const Text(
          'Tambah Produk',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Obx(
          () {
            if (controller.isLoading) {
              return const Center(
                child:
                    CircularProgressIndicator(
                  color: primary,
                ),
              );
            }

            if (controller
                .errorMessage.value.isNotEmpty) {
              return _buildErrorState();
            }

            return Column(
              children: [
                _buildSearch(),

                _buildCategoryFilters(),

                Expanded(
                  child:
                      _buildProductList(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // =========================================================
  // SEARCH
  // =========================================================

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        8,
      ),
      child: TextField(
        onChanged:
            controller.searchProduct,
        decoration: InputDecoration(
          hintText:
              'Cari nama atau deskripsi produk',
          hintStyle: const TextStyle(
            color: softText,
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: primary,
          ),
          filled: true,
          fillColor:
              Colors.white.withValues(
            alpha: 0.82,
          ),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(18),
            borderSide: BorderSide(
              color: softPurple.withValues(
                alpha: 0.45,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // CATEGORY FILTERS
  // =========================================================

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 6,
        ),
        children: [
          Obx(
            () => _CategoryChip(
              label: 'Semua',
              selected: controller
                  .selectedFilterCategoryId
                  .value
                  .isEmpty,
              onTap: () {
                controller
                    .changeCategoryFilter(
                  '',
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          ...controller.categories.map(
            (category) {
              return Padding(
                padding:
                    const EdgeInsets.only(
                  right: 8,
                ),
                child: Obx(
                  () => _CategoryChip(
                    label: category.name,
                    selected: controller
                            .selectedFilterCategoryId
                            .value ==
                        category.id,
                    onTap: () {
                      controller
                          .changeCategoryFilter(
                        category.id,
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PRODUCT LIST
  // =========================================================

  Widget _buildProductList() {
    final List<ProductModel> products =
        controller.filteredProducts;

    if (products.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          24,
          70,
          24,
          120,
        ),
        children: const [
          Icon(
            Icons.inventory_2_outlined,
            color: softPurple,
            size: 70,
          ),
          SizedBox(height: 18),
          Text(
            'Produk tidak ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Tambahkan produk baru atau ubah pencarian dan filter kategori.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: softText,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      color: primary,
      onRefresh: controller.refreshData,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          18,
          8,
          18,
          110,
        ),
        itemCount: products.length,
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
          return _buildProductCard(
            products[index],
          );
        },
      ),
    );
  }

  // =========================================================
  // PRODUCT CARD
  // =========================================================

  Widget _buildProductCard(
    ProductModel product,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.84,
        ),
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: softPurple.withValues(
            alpha: 0.45,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
                child: Image.network(
                  product.imageUrl,
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                  ) {
                    return Container(
                      width: 88,
                      height: 88,
                      color: lightPink,
                      child: const Icon(
                        Icons
                            .image_not_supported_outlined,
                        color: primary,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration:
                          BoxDecoration(
                        color: lightPink,
                        borderRadius:
                            BorderRadius
                                .circular(
                          20,
                        ),
                      ),
                      child: Text(
                        controller
                            .getCategoryName(
                          product.categoryId,
                        ),
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          color: primary,
                          fontSize: 9.5,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      product.name,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: darkText,
                        fontSize: 15,
                        fontWeight:
                            FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      controller.formatRupiah(
                        product.price,
                      ),
                      style: const TextStyle(
                        color: primary,
                        fontSize: 14,
                        fontWeight:
                            FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Stok: ${product.stock}',
                      style: TextStyle(
                        color: product.stock > 0
                            ? softText
                            : const Color(
                                0xFFB85C70,
                              ),
                        fontSize: 11,
                        fontWeight:
                            FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                color: background,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: softText,
                ),
                onSelected: (
                  String value,
                ) {
                  if (value == 'edit') {
                    _openEditForm(
                      product,
                    );
                  }

                  if (value == 'delete') {
                    controller
                        .confirmDeleteProduct(
                      product,
                    );
                  }
                },
                itemBuilder:
                    (BuildContext context) {
                  return const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            color: primary,
                          ),
                          SizedBox(width: 10),
                          Text('Edit Produk'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Color(
                              0xFFB85C70,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('Hapus Produk'),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(
            height: 1,
            color: lightPink,
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Expanded(
                child: _StatusButton(
                  icon: product.isAvailable
                      ? Icons
                          .visibility_rounded
                      : Icons
                          .visibility_off_rounded,
                  label: product.isAvailable
                      ? 'Tersedia'
                      : 'Nonaktif',
                  active:
                      product.isAvailable,
                  onTap: () {
                    controller
                        .toggleAvailability(
                      product,
                    );
                  },
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: _StatusButton(
                  icon: product.isPopular
                      ? Icons.star_rounded
                      : Icons
                          .star_border_rounded,
                  label: product.isPopular
                      ? 'Populer'
                      : 'Biasa',
                  active:
                      product.isPopular,
                  onTap: () {
                    controller
                        .togglePopularity(
                      product,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // OPEN FORM
  // =========================================================

  void _openCreateForm() {
    controller.prepareCreateForm();

    _showProductForm();
  }

  void _openEditForm(
    ProductModel product,
  ) {
    controller.prepareEditForm(
      product,
    );

    _showProductForm();
  }

  void _showProductForm() {
    Get.bottomSheet<void>(
      const _ProductFormSheet(),
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent,
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: primary,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              controller
                  .errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: softText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed:
                  controller.refreshData,
              style:
                  FilledButton.styleFrom(
                backgroundColor: primary,
              ),
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label:
                  const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// CATEGORY CHIP
// ===========================================================

class _CategoryChip
    extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(30),
      child: AnimatedContainer(
        duration:
            const Duration(
          milliseconds: 180,
        ),
        padding:
            const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AdminProductsView.primary
              : Colors.white,
          borderRadius:
              BorderRadius.circular(30),
          border: Border.all(
            color:
                AdminProductsView.softPurple,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : AdminProductsView
                    .softText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// ===========================================================
// STATUS BUTTON
// ===========================================================

class _StatusButton
    extends StatelessWidget {
  const _StatusButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(14),
      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: active
              ? AdminProductsView
                  .softPurple
                  .withValues(
                    alpha: 0.35,
                  )
              : AdminProductsView
                  .lightPink,
          borderRadius:
              BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color:
                  AdminProductsView.primary,
              size: 17,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow:
                    TextOverflow.ellipsis,
                style: const TextStyle(
                  color:
                      AdminProductsView
                          .darkText,
                  fontSize: 10,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// PRODUCT FORM
// ===========================================================

class _ProductFormSheet
    extends GetView<
        AdminProductsController> {
  const _ProductFormSheet();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context)
                    .height *
                0.92,
      ),
      decoration: const BoxDecoration(
        color:
            AdminProductsView.background,
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Obx(
          () => Form(
            key: controller.formKey,
            child: ListView(
              padding:
                  EdgeInsets.fromLTRB(
                20,
                13,
                20,
                MediaQuery.viewInsetsOf(
                      context,
                    ).bottom +
                    28,
              ),
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration:
                        BoxDecoration(
                      color:
                          AdminProductsView
                              .softPurple,
                      borderRadius:
                          BorderRadius
                              .circular(
                        20,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.formTitle,
                        style:
                            const TextStyle(
                          color:
                              AdminProductsView
                                  .darkText,
                          fontSize: 20,
                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          controller.isSaving.value
                              ? null
                              : Get.back,
                      icon: const Icon(
                        Icons.close_rounded,
                        color:
                            AdminProductsView
                                .softText,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                _buildImagePicker(),

                const SizedBox(height: 18),

                TextFormField(
                  controller:
                      controller
                          .nameController,
                  validator:
                      controller.validateName,
                  textInputAction:
                      TextInputAction.next,
                  decoration:
                      _inputDecoration(
                    label: 'Nama Produk',
                    icon: Icons
                        .inventory_2_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory(),
                  isExpanded: true,
                  validator: (
                    String? value,
                  ) {
                    if (value == null ||
                        value.isEmpty) {
                      return 'Kategori wajib dipilih';
                    }

                    return null;
                  },
                  decoration:
                      _inputDecoration(
                    label:
                        'Kategori Produk',
                    icon:
                        Icons.category_outlined,
                  ),
                  items: controller.categories
                      .map(
                    (category) {
                      return DropdownMenuItem<
                          String>(
                        value: category.id,
                        child: Text(
                          category.name,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                        ),
                      );
                    },
                  ).toList(),
                  onChanged:
                      controller.isSaving.value
                          ? null
                          : (
                              String?
                                  value,
                            ) {
                              controller
                                      .selectedCategoryId
                                      .value =
                                  value ?? '';
                            },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller:
                      controller
                          .descriptionController,
                  validator: controller
                      .validateDescription,
                  minLines: 3,
                  maxLines: 5,
                  decoration:
                      _inputDecoration(
                    label:
                        'Deskripsi Produk',
                    icon: Icons
                        .description_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child:
                          TextFormField(
                        controller:
                            controller
                                .priceController,
                        validator:
                            controller
                                .validatePrice,
                        keyboardType:
                            TextInputType
                                .number,
                        decoration:
                            _inputDecoration(
                          label: 'Harga',
                          icon: Icons
                              .payments_outlined,
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    Expanded(
                      child:
                          TextFormField(
                        controller:
                            controller
                                .stockController,
                        validator:
                            controller
                                .validateStock,
                        keyboardType:
                            TextInputType
                                .number,
                        decoration:
                            _inputDecoration(
                          label: 'Stok',
                          icon: Icons
                              .warehouse_outlined,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                _buildSwitchTile(
                  title:
                      'Tampilkan di katalog',
                  subtitle:
                      'Produk dapat dilihat pelanggan jika stok tersedia.',
                  value: controller
                      .formIsAvailable
                      .value,
                  onChanged:
                      controller.isSaving.value
                          ? null
                          : (
                              bool value,
                            ) {
                              controller
                                      .formIsAvailable
                                      .value =
                                  value;
                            },
                ),

                const SizedBox(height: 10),

                _buildSwitchTile(
                  title:
                      'Produk populer',
                  subtitle:
                      'Produk ditampilkan pada bagian populer.',
                  value: controller
                      .formIsPopular.value,
                  onChanged:
                      controller.isSaving.value
                          ? null
                          : (
                              bool value,
                            ) {
                              controller
                                      .formIsPopular
                                      .value =
                                  value;
                            },
                ),

                const SizedBox(height: 22),

                FilledButton(
                  onPressed:
                      controller.isSaving.value
                          ? null
                          : () async {
                              final bool
                                  success =
                                  await controller
                                      .saveProduct();

                              if (success &&
                                  Get.isBottomSheetOpen ==
                                      true) {
                                Get.back();
                              }
                            },
                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        AdminProductsView
                            .primary,
                    padding:
                        const EdgeInsets
                            .symmetric(
                      vertical: 16,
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
                  child:
                      controller.isSaving.value
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                                color:
                                    Colors.white,
                              ),
                            )
                          : Text(
                              controller
                                  .saveButtonLabel,
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight
                                        .w900,
                              ),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _selectedCategory() {
    final String selectedId =
        controller
            .selectedCategoryId.value;

    final bool exists =
        controller.categories.any(
      (category) =>
          category.id == selectedId,
    );

    return exists ? selectedId : null;
  }

  Widget _buildImagePicker() {
    final XFile? selectedImage =
        controller.selectedImage.value;

    final String currentImageUrl =
        controller.currentImageUrl.value;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Gambar Produk',
          style: TextStyle(
            color:
                AdminProductsView.darkText,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 9),

        Container(
          width: double.infinity,
          height: 190,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(20),
            border: Border.all(
              color: AdminProductsView
                  .softPurple,
            ),
          ),
          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(19),
            child: selectedImage != null
                ? Image.file(
                    File(
                      selectedImage.path,
                    ),
                    fit: BoxFit.cover,
                  )
                : currentImageUrl.isNotEmpty
                    ? Image.network(
                        currentImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (
                          BuildContext
                              context,
                          Object error,
                          StackTrace?
                              stackTrace,
                        ) {
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed:
                    controller.isSaving.value
                        ? null
                        : () {
                            controller
                                .pickProductImage(
                              ImageSource
                                  .gallery,
                            );
                          },
                style:
                    OutlinedButton.styleFrom(
                  foregroundColor:
                      AdminProductsView
                          .primary,
                  side: const BorderSide(
                    color:
                        AdminProductsView
                            .softPurple,
                  ),
                ),
                icon: const Icon(
                  Icons
                      .photo_library_outlined,
                ),
                label:
                    const Text('Galeri'),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: OutlinedButton.icon(
                onPressed:
                    controller.isSaving.value
                        ? null
                        : () {
                            controller
                                .pickProductImage(
                              ImageSource
                                  .camera,
                            );
                          },
                style:
                    OutlinedButton.styleFrom(
                  foregroundColor:
                      AdminProductsView
                          .primary,
                  side: const BorderSide(
                    color:
                        AdminProductsView
                            .softPurple,
                  ),
                ),
                icon: const Icon(
                  Icons.camera_alt_outlined,
                ),
                label:
                    const Text('Kamera'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return const ColoredBox(
      color:
          AdminProductsView.lightPink,
      child: Center(
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color:
                  AdminProductsView.primary,
              size: 42,
            ),
            SizedBox(height: 8),
            Text(
              'Pilih gambar produk',
              style: TextStyle(
                color:
                    AdminProductsView
                        .softText,
                fontSize: 12,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>?
        onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.78,
        ),
        borderRadius:
            BorderRadius.circular(17),
        border: Border.all(
          color: AdminProductsView
              .softPurple
              .withValues(
                alpha: 0.5,
              ),
        ),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: const TextStyle(
            color:
                AdminProductsView.darkText,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color:
                AdminProductsView.softText,
            fontSize: 10,
            height: 1.4,
          ),
        ),
        value: value,
        activeThumbColor:
            AdminProductsView.primary,
        onChanged: onChanged,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AdminProductsView.softText,
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: AdminProductsView.primary,
      ),
      filled: true,
      fillColor:
          Colors.white.withValues(
        alpha: 0.84,
      ),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(17),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(17),
        borderSide: BorderSide(
          color: AdminProductsView
              .softPurple
              .withValues(
                alpha: 0.55,
              ),
        ),
      ),
      focusedBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(17),
        borderSide: const BorderSide(
          color:
              AdminProductsView.primary,
          width: 1.5,
        ),
      ),
    );
  }
}