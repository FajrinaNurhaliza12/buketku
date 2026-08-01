import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../models/category_model.dart';
import '../../../models/product_model.dart';
import '../../../services/admin_products_service.dart';
import '../../../services/catalog_service.dart';
import '../../../services/product_image_service.dart';

class AdminProductsController
    extends GetxController {
  // =========================================================
  // SERVICES
  // =========================================================

  final AdminProductsService
      _adminProductsService =
      AdminProductsService();

  final CatalogService _catalogService =
      CatalogService();

  final ProductImageService
      _productImageService =
      ProductImageService();

  final ImagePicker _imagePicker =
      ImagePicker();

  // =========================================================
  // DATA
  // =========================================================

  final RxList<ProductModel> products =
      <ProductModel>[].obs;

  final RxList<CategoryModel> categories =
      <CategoryModel>[].obs;

  // =========================================================
  // LIST STATE
  // =========================================================

  final RxBool isLoadingProducts =
      true.obs;

  final RxBool isLoadingCategories =
      true.obs;

  final RxString errorMessage = ''.obs;

  final RxString searchKeyword = ''.obs;

  final RxString selectedFilterCategoryId =
      ''.obs;

  // =========================================================
  // FORM
  // =========================================================

  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController
      descriptionController =
      TextEditingController();

  final TextEditingController priceController =
      TextEditingController();

  final TextEditingController stockController =
      TextEditingController();

  final Rxn<ProductModel> editingProduct =
      Rxn<ProductModel>();

  final RxString selectedCategoryId =
      ''.obs;

  final RxBool formIsAvailable = true.obs;

  final RxBool formIsPopular = false.obs;

  // =========================================================
  // IMAGE
  // =========================================================

  final Rxn<XFile> selectedImage =
      Rxn<XFile>();

  final RxString currentImageUrl = ''.obs;

  final RxString currentImagePublicId =
      ''.obs;

  final RxBool isPickingImage = false.obs;

  final RxBool isUploadingImage = false.obs;

  // =========================================================
  // ACTION STATE
  // =========================================================

  final RxBool isSaving = false.obs;

  final RxString processingProductId =
      ''.obs;

  // =========================================================
  // SUBSCRIPTIONS
  // =========================================================

  StreamSubscription<List<ProductModel>>?
      _productsSubscription;

  StreamSubscription<List<CategoryModel>>?
      _categoriesSubscription;

  // =========================================================
  // GETTERS
  // =========================================================

  bool get isLoading {
    return isLoadingProducts.value ||
        isLoadingCategories.value;
  }

  bool get isEditing {
    return editingProduct.value != null;
  }

  String get formTitle {
    return isEditing
        ? 'Edit Produk'
        : 'Tambah Produk';
  }

  String get saveButtonLabel {
    return isEditing
        ? 'Simpan Perubahan'
        : 'Tambah Produk';
  }

  List<ProductModel> get filteredProducts {
    final String keyword =
        searchKeyword.value
            .trim()
            .toLowerCase();

    final String categoryId =
        selectedFilterCategoryId.value;

    return products.where(
      (ProductModel product) {
        final bool matchesKeyword =
            keyword.isEmpty ||
                product.name
                    .toLowerCase()
                    .contains(keyword) ||
                product.description
                    .toLowerCase()
                    .contains(keyword);

        final bool matchesCategory =
            categoryId.isEmpty ||
                product.categoryId ==
                    categoryId;

        return matchesKeyword &&
            matchesCategory;
      },
    ).toList();
  }

  // =========================================================
  // INIT
  // =========================================================

  @override
  void onInit() {
    super.onInit();

    listenProducts();
    listenCategories();
  }

  // =========================================================
  // PRODUCTS
  // =========================================================

  void listenProducts() {
    _productsSubscription?.cancel();

    isLoadingProducts.value = true;
    errorMessage.value = '';

    _productsSubscription =
        _adminProductsService
            .watchAllProducts()
            .listen(
      (List<ProductModel> data) {
        products.assignAll(data);

        isLoadingProducts.value = false;
      },
      onError: (Object error) {
        debugPrint(
          'Admin products error: $error',
        );

        errorMessage.value =
            'Produk belum berhasil dimuat.';

        isLoadingProducts.value = false;
      },
    );
  }

  // =========================================================
  // CATEGORIES
  // =========================================================

  void listenCategories() {
    _categoriesSubscription?.cancel();

    isLoadingCategories.value = true;

    _categoriesSubscription =
        _catalogService
            .watchUploadableCategories()
            .listen(
      (List<CategoryModel> data) {
        categories.assignAll(data);

        final String selectedFilter =
            selectedFilterCategoryId.value;

        if (selectedFilter.isNotEmpty &&
            !data.any(
              (CategoryModel category) =>
                  category.id ==
                  selectedFilter,
            )) {
          selectedFilterCategoryId.value =
              '';
        }

        isLoadingCategories.value = false;
      },
      onError: (Object error) {
        debugPrint(
          'Admin categories error: $error',
        );

        errorMessage.value =
            'Kategori produk belum berhasil dimuat.';

        isLoadingCategories.value = false;
      },
    );
  }

  Future<void> refreshData() async {
    listenProducts();
    listenCategories();

    await Future<void>.delayed(
      const Duration(
        milliseconds: 500,
      ),
    );
  }

  // =========================================================
  // SEARCH & FILTER
  // =========================================================

  void searchProduct(
    String value,
  ) {
    searchKeyword.value = value;
  }

  void changeCategoryFilter(
    String categoryId,
  ) {
    selectedFilterCategoryId.value =
        categoryId;
  }

  String getCategoryName(
    String categoryId,
  ) {
    for (final CategoryModel category
        in categories) {
      if (category.id == categoryId) {
        return category.name;
      }
    }

    return 'Kategori Tidak Ditemukan';
  }

  // =========================================================
  // PREPARE FORM
  // =========================================================

  void prepareCreateForm() {
    editingProduct.value = null;

    nameController.clear();
    descriptionController.clear();
    priceController.clear();
    stockController.clear();

    selectedCategoryId.value = '';

    selectedImage.value = null;

    currentImageUrl.value = '';
    currentImagePublicId.value = '';

    formIsAvailable.value = true;
    formIsPopular.value = false;
  }

  void prepareEditForm(
    ProductModel product,
  ) {
    editingProduct.value = product;

    nameController.text = product.name;

    descriptionController.text =
        product.description;

    priceController.text =
        product.price.toString();

    stockController.text =
        product.stock.toString();

    selectedCategoryId.value =
        product.categoryId;

    selectedImage.value = null;

    currentImageUrl.value =
        product.imageUrl;

    currentImagePublicId.value =
        product.imagePublicId;

    formIsAvailable.value =
        product.isAvailable;

    formIsPopular.value =
        product.isPopular;
  }

  // =========================================================
  // IMAGE PICKER
  // =========================================================

  Future<void> pickProductImage(
    ImageSource source,
  ) async {
    if (isPickingImage.value ||
        isSaving.value) {
      return;
    }

    isPickingImage.value = true;

    try {
      final XFile? image =
          await _imagePicker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1800,
      );

      if (image == null) {
        return;
      }

      final int imageSize =
          await image.length();

      const int maximumSize =
          10 * 1024 * 1024;

      if (imageSize > maximumSize) {
        _showError(
          'Gambar Terlalu Besar',
          'Ukuran gambar maksimal 10 MB.',
        );

        return;
      }

      selectedImage.value = image;
    } catch (error) {
      debugPrint(
        'Pick product image error: $error',
      );

      _showError(
        'Gambar Gagal Dipilih',
        'Gambar produk belum berhasil dipilih.',
      );
    } finally {
      isPickingImage.value = false;
    }
  }

  void removeSelectedImage() {
    if (isSaving.value) {
      return;
    }

    selectedImage.value = null;
  }

  // =========================================================
  // VALIDATORS
  // =========================================================

  String? validateName(
    String? value,
  ) {
    final String name =
        value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama produk wajib diisi';
    }

    if (name.length < 3) {
      return 'Nama produk minimal 3 karakter';
    }

    return null;
  }

  String? validateDescription(
    String? value,
  ) {
    final String description =
        value?.trim() ?? '';

    if (description.isEmpty) {
      return 'Deskripsi wajib diisi';
    }

    if (description.length < 10) {
      return 'Deskripsi minimal 10 karakter';
    }

    return null;
  }

  String? validatePrice(
    String? value,
  ) {
    final int? price =
        _parseNumber(value);

    if (price == null || price <= 0) {
      return 'Harga harus lebih dari nol';
    }

    return null;
  }

  String? validateStock(
    String? value,
  ) {
    final int? stock =
        _parseNumber(value);

    if (stock == null || stock < 0) {
      return 'Stok tidak valid';
    }

    return null;
  }

  int? _parseNumber(
    String? value,
  ) {
    final String cleanValue =
        (value ?? '').replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (cleanValue.isEmpty) {
      return null;
    }

    return int.tryParse(cleanValue);
  }

  // =========================================================
  // SAVE PRODUCT
  // =========================================================

  Future<bool> saveProduct() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    if (isSaving.value) {
      return false;
    }

    final bool formValid =
        formKey.currentState?.validate() ??
            false;

    if (!formValid) {
      return false;
    }

    final String categoryId =
        selectedCategoryId.value.trim();

    if (categoryId.isEmpty) {
      _showError(
        'Kategori Belum Dipilih',
        'Pilih kategori produk terlebih dahulu.',
      );

      return false;
    }

    final category = await _catalogService
        .getUploadableCategoryById(
      categoryId,
    );

    if (category == null) {
      _showError(
        'Kategori Tidak Diizinkan',
        'Kategori sudah tidak aktif atau tidak dapat menerima produk.',
      );

      return false;
    }

    if (!isEditing &&
        selectedImage.value == null) {
      _showError(
        'Gambar Belum Dipilih',
        'Pilih gambar produk terlebih dahulu.',
      );

      return false;
    }

    isSaving.value = true;

    try {
      String imageUrl =
          currentImageUrl.value.trim();

      String imagePublicId =
          currentImagePublicId.value.trim();

      final XFile? newImage =
          selectedImage.value;

      if (newImage != null) {
        isUploadingImage.value = true;

        final ProductImageUploadResult
            uploadResult =
            await _productImageService
                .uploadProductImage(
          newImage,
        );

        imageUrl =
            uploadResult.imageUrl;

        imagePublicId =
            uploadResult.imagePublicId;
      }

      if (imageUrl.isEmpty ||
          imagePublicId.isEmpty) {
        throw StateError(
          'Gambar produk belum tersedia.',
        );
      }

      final int price =
          _parseNumber(
            priceController.text,
          ) ??
          0;

      final int stock =
          _parseNumber(
            stockController.text,
          ) ??
          0;

      final ProductModel? currentProduct =
          editingProduct.value;

      if (currentProduct == null) {
        await _adminProductsService
            .createProduct(
          name: nameController.text,
          categoryId: category.id,
          description:
              descriptionController.text,
          price: price,
          stock: stock,
          imageUrl: imageUrl,
          imagePublicId: imagePublicId,
          isAvailable:
              formIsAvailable.value,
          isPopular:
              formIsPopular.value,
        );

        _showSuccess(
          'Produk Ditambahkan',
          'Produk langsung tersedia pada katalog pelanggan.',
        );
      } else {
        await _adminProductsService
            .updateProduct(
          productId: currentProduct.id,
          name: nameController.text,
          categoryId: category.id,
          description:
              descriptionController.text,
          price: price,
          stock: stock,
          imageUrl: imageUrl,
          imagePublicId: imagePublicId,
          isAvailable:
              formIsAvailable.value,
          isPopular:
              formIsPopular.value,
        );

        _showSuccess(
          'Produk Diperbarui',
          'Perubahan produk berhasil disimpan.',
        );
      }

      return true;
    } on StateError catch (error) {
      _showError(
        'Produk Gagal Disimpan',
        error.message.toString(),
      );

      return false;
    } catch (error) {
      debugPrint(
        'Save admin product error: $error',
      );

      _showError(
        'Produk Gagal Disimpan',
        'Terjadi kesalahan saat menyimpan produk.',
      );

      return false;
    } finally {
      isUploadingImage.value = false;
      isSaving.value = false;
    }
  }

  // =========================================================
  // DELETE PRODUCT
  // =========================================================

  Future<void> confirmDeleteProduct(
    ProductModel product,
  ) async {
    if (processingProductId.value
        .isNotEmpty) {
      return;
    }

    final bool? confirmed =
        await Get.dialog<bool>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(24),
        ),
        title: const Text(
          'Hapus Produk?',
          style: TextStyle(
            color: Color(0xFF554652),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          '${product.name} akan dihapus dari katalog pelanggan.',
          style: const TextStyle(
            color: Color(0xFF806F7A),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(
                result: false,
              );
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Get.back(
                result: true,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor:
                  const Color(0xFFB85C70),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    processingProductId.value =
        product.id;

    try {
      await _adminProductsService
          .deleteProduct(
        product.id,
      );

      _showSuccess(
        'Produk Dihapus',
        'Produk telah dihapus dari Firestore.',
      );
    } on StateError catch (error) {
      _showError(
        'Produk Gagal Dihapus',
        error.message.toString(),
      );
    } catch (error) {
      debugPrint(
        'Delete product error: $error',
      );

      _showError(
        'Produk Gagal Dihapus',
        'Terjadi kesalahan saat menghapus produk.',
      );
    } finally {
      processingProductId.value = '';
    }
  }

  // =========================================================
  // TOGGLE AVAILABILITY
  // =========================================================

  Future<void> toggleAvailability(
    ProductModel product,
  ) async {
    if (processingProductId.value
        .isNotEmpty) {
      return;
    }

    if (product.stock <= 0 &&
        !product.isAvailable) {
      _showError(
        'Stok Produk Habis',
        'Tambahkan stok terlebih dahulu sebelum mengaktifkan produk.',
      );

      return;
    }

    processingProductId.value =
        product.id;

    try {
      await _adminProductsService
          .updateAvailability(
        productId: product.id,
        isAvailable:
            !product.isAvailable,
      );
    } catch (error) {
      debugPrint(
        'Toggle availability error: $error',
      );

      _showError(
        'Status Gagal Diubah',
        'Ketersediaan produk belum berhasil diubah.',
      );
    } finally {
      processingProductId.value = '';
    }
  }

  // =========================================================
  // TOGGLE POPULAR
  // =========================================================

  Future<void> togglePopularity(
    ProductModel product,
  ) async {
    if (processingProductId.value
        .isNotEmpty) {
      return;
    }

    processingProductId.value =
        product.id;

    try {
      await _adminProductsService
          .updatePopularity(
        productId: product.id,
        isPopular: !product.isPopular,
      );
    } catch (error) {
      debugPrint(
        'Toggle popularity error: $error',
      );

      _showError(
        'Status Gagal Diubah',
        'Status produk populer belum berhasil diubah.',
      );
    } finally {
      processingProductId.value = '';
    }
  }

  // =========================================================
  // FORMAT RUPIAH
  // =========================================================

  String formatRupiah(
    int value,
  ) {
    final String formatted =
        value.toString().replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (Match match) =>
          '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  // =========================================================
  // NOTIFICATION
  // =========================================================

  void _showSuccess(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      backgroundColor:
          const Color(0xFFFBEFEF),
      colorText:
          const Color(0xFF554652),
      icon: const Icon(
        Icons.check_circle_rounded,
        color: Color(0xFF5E8F73),
      ),
    );
  }

  void _showError(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      backgroundColor:
          const Color(0xFFFFE2E2),
      colorText:
          const Color(0xFF554652),
      icon: const Icon(
        Icons.error_outline_rounded,
        color: Color(0xFFB85C70),
      ),
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void onClose() {
    _productsSubscription?.cancel();
    _categoriesSubscription?.cancel();

    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();

    super.onClose();
  }
}