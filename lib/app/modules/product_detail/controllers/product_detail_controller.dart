import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/product_model.dart';
import '../../../routes/app_pages.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductDetailController
    extends GetxController {
  // GLOBAL CART
  final CartController cartController =
      Get.find<CartController>();

  // PRODUCT
  late final ProductModel product;

  // STATE
  final RxInt quantity =
      1.obs;

  final RxBool isAddingToCart =
      false.obs;

  // INIT
  @override
  void onInit() {
    super.onInit();

    _loadProduct();
    cartController.ensureCartListener();
  }

  // LOAD PRODUCT
  void _loadProduct() {
    final dynamic argument =
        Get.arguments;

    if (argument is ProductModel) {
      product = argument;
      return;
    }

    Get.snackbar(
      'Produk Tidak Ditemukan',
      'Data produk tidak tersedia.',
      snackPosition:
          SnackPosition.TOP,
      margin: const EdgeInsets.all(
        16,
      ),
      backgroundColor:
          Colors.white,
      colorText: const Color(
        0xFF554652,
      ),
    );

    Future<void>.delayed(
      const Duration(
        milliseconds: 300,
      ),
      () {
        if (Get.key.currentState
                ?.canPop() ??
            false) {
          Get.back();
        }
      },
    );
  }

  // STOCK
  bool get hasStock {
    return product.stock > 0 &&
        product.isAvailable;
  }

  bool get canIncrease {
    return hasStock &&
        quantity.value <
            product.stock;
  }

  bool get canDecrease {
    return quantity.value > 1;
  }

  // QUANTITY
  void increaseQuantity() {
    if (!hasStock) {
      Get.snackbar(
        'Stok Habis',
        'Produk ini sedang tidak tersedia.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(
          16,
        ),
      );

      return;
    }

    if (quantity.value >=
        product.stock) {
      Get.snackbar(
        'Stok Maksimal',
        'Jumlah pesanan tidak dapat melebihi stok yang tersedia.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(
          16,
        ),
      );

      return;
    }

    quantity.value++;
  }

  void decreaseQuantity() {
    if (quantity.value <= 1) {
      return;
    }

    quantity.value--;
  }

  // SUBTOTAL
  int get subtotal {
    return product.price *
        quantity.value;
  }

  // FORMAT RUPIAH
  String formatRupiah(
    int value,
  ) {
    final String formatted =
        value.toString().replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (Match match) {
        return '${match[1]}.';
      },
    );

    return 'Rp$formatted';
  }

  // ADD TO CART
  Future<void> addToCart() async {
    if (!hasStock) {
      Get.snackbar(
        'Stok Habis',
        'Produk ini sedang tidak dapat ditambahkan ke keranjang.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(
          16,
        ),
      );

      return;
    }

    if (isAddingToCart.value) {
      return;
    }

    isAddingToCart.value = true;

    try {
      final bool success =
          await cartController.addProduct(
        product: product,
        quantity: quantity.value,
      );

      if (!success) {
        return;
      }

      quantity.value = 1;
    } finally {
      isAddingToCart.value = false;
    }
  }

  // OPEN CART
  void openCart() {
    Get.toNamed(
      Routes.CART,
    );
  }
}