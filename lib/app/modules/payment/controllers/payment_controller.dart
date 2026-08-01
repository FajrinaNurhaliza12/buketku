import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../models/checkout_model.dart';
import '../../../routes/app_pages.dart';
import '../../../services/order_service.dart';

class PaymentController extends GetxController {
  // CLOUDINARY
  static const String cloudName = 'phrfjxys';

  static const String uploadPreset =
      'buketku_payment_proofs';

  // SERVICES
  final OrderService _orderService =
      OrderService();

  final ImagePicker _imagePicker =
      ImagePicker();

  // CHECKOUT DATA
  CheckoutModel? checkoutData;

  // PAYMENT PROOF
  final Rxn<XFile> selectedProof =
      Rxn<XFile>();

  final RxBool isPickingProof =
      false.obs;

  final RxBool isUploadingProof =
      false.obs;

  final RxDouble uploadProgress =
      0.0.obs;

  // CLOUDINARY RESULT
  final RxString paymentProofUrl =
      ''.obs;

  final RxString paymentProofPublicId =
      ''.obs;

  // ORDER
  final RxBool isCreatingOrder =
      false.obs;

  final RxString createdOrderId =
      ''.obs;

  // INIT
  @override
  void onInit() {
    super.onInit();

    _loadCheckoutData();
  }

  // LOAD CHECKOUT DATA
  void _loadCheckoutData() {
    final dynamic argument =
        Get.arguments;

    if (argument is CheckoutModel) {
      checkoutData = argument;
      return;
    }

    debugPrint(
      'PaymentController: CheckoutModel tidak ditemukan.',
    );
  }

  // STATUS
  bool get hasCheckoutData {
    return checkoutData != null;
  }

  bool get hasSelectedProof {
    return selectedProof.value != null;
  }

  bool get hasUploadedProof {
    return paymentProofUrl.value
            .trim()
            .isNotEmpty &&
        paymentProofPublicId.value
            .trim()
            .isNotEmpty;
  }

  bool get orderCreated {
    return createdOrderId.value
        .trim()
        .isNotEmpty;
  }

  // TOTAL
  int get totalPrice {
    return checkoutData?.totalPrice ?? 0;
  }

  int get totalQuantity {
    return checkoutData
            ?.totalQuantity ??
        0;
  }

  // PICK PAYMENT PROOF
  Future<void> pickPaymentProof() async {
    if (isPickingProof.value ||
        isUploadingProof.value ||
        isCreatingOrder.value ||
        orderCreated) {
      return;
    }

    isPickingProof.value = true;

    try {
      final XFile? image =
          await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
        maxWidth: 2200,
      );

      if (image == null) {
        return;
      }

      final File file =
          File(image.path);

      final bool exists =
          await file.exists();

      if (!exists) {
        Get.snackbar(
          'File Tidak Ditemukan',
          'Bukti pembayaran tidak dapat dibaca.',
          snackPosition:
              SnackPosition.TOP,
          margin:
              const EdgeInsets.all(16),
          backgroundColor:
              const Color(0xFFFFE2E2),
          colorText:
              const Color(0xFF554652),
        );

        return;
      }

      // MAX 10 MB
      final int fileLength =
          await file.length();

      const int maxFileSize =
          10 * 1024 * 1024;

      if (fileLength > maxFileSize) {
        Get.snackbar(
          'File Terlalu Besar',
          'Ukuran bukti pembayaran maksimal 10 MB.',
          snackPosition:
              SnackPosition.TOP,
          margin:
              const EdgeInsets.all(16),
          backgroundColor:
              const Color(0xFFFFE2E2),
          colorText:
              const Color(0xFF554652),
        );

        return;
      }

      selectedProof.value = image;

      paymentProofUrl.value = '';
      paymentProofPublicId.value = '';

      uploadProgress.value = 0;

      Get.snackbar(
        'Bukti Dipilih',
        'Periksa kembali gambar sebelum mengunggah.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFBEFEF),
        colorText:
            const Color(0xFF554652),
        icon: const Icon(
          Icons.image_outlined,
          color: Color(0xFF9678A8),
        ),
      );
    } catch (error) {
      debugPrint(
        'Gagal memilih bukti pembayaran: $error',
      );

      Get.snackbar(
        'Gagal Membuka Galeri',
        'Bukti pembayaran belum berhasil dipilih.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF554652),
      );
    } finally {
      isPickingProof.value = false;
    }
  }

  // REMOVE PROOF
  void removeSelectedProof() {
    if (isUploadingProof.value ||
        isCreatingOrder.value ||
        orderCreated) {
      return;
    }

    selectedProof.value = null;

    paymentProofUrl.value = '';
    paymentProofPublicId.value = '';

    uploadProgress.value = 0;
  }

  // UPLOAD PAYMENT PROOF
  Future<bool> uploadPaymentProof() async {
    if (isUploadingProof.value ||
        isCreatingOrder.value ||
        orderCreated) {
      return false;
    }

    final XFile? image =
        selectedProof.value;

    if (image == null) {
      Get.snackbar(
        'Bukti Belum Dipilih',
        'Pilih screenshot bukti pembayaran terlebih dahulu.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF554652),
      );

      return false;
    }

    isUploadingProof.value = true;
    uploadProgress.value = 0.15;

    try {
      final Uri uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/'
        '$cloudName/image/upload',
      );

      final http.MultipartRequest request =
          http.MultipartRequest(
        'POST',
        uri,
      );

      request.fields['upload_preset'] =
          uploadPreset;

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          image.path,
        ),
      );

      uploadProgress.value = 0.45;

      final http.StreamedResponse response =
          await request.send();

      uploadProgress.value = 0.80;

      final String body =
          await response.stream
              .bytesToString();

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        debugPrint(
          'Cloudinary upload gagal '
          '${response.statusCode}: $body',
        );

        throw Exception(
          'CLOUDINARY_UPLOAD_FAILED',
        );
      }

      final Map<String, dynamic> data =
          jsonDecode(body)
              as Map<String, dynamic>;

      final String secureUrl =
          data['secure_url']
                  ?.toString()
                  .trim() ??
              '';

      final String publicId =
          data['public_id']
                  ?.toString()
                  .trim() ??
              '';

      if (secureUrl.isEmpty ||
          publicId.isEmpty) {
        throw Exception(
          'INVALID_CLOUDINARY_RESPONSE',
        );
      }

      paymentProofUrl.value =
          secureUrl;

      paymentProofPublicId.value =
          publicId;

      uploadProgress.value = 1;

      Get.snackbar(
        'Bukti Berhasil Diunggah',
        'Bukti pembayaran sudah tersimpan. Lanjutkan untuk membuat pesanan.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFBEFEF),
        colorText:
            const Color(0xFF554652),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF9678A8),
        ),
      );

      return true;
    } catch (error) {
      debugPrint(
        'Upload payment proof error: $error',
      );

      paymentProofUrl.value = '';
      paymentProofPublicId.value = '';

      uploadProgress.value = 0;

      Get.snackbar(
        'Upload Gagal',
        'Bukti pembayaran belum berhasil diunggah. Periksa koneksi internet lalu coba kembali.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF554652),
      );

      return false;
    } finally {
      isUploadingProof.value = false;
    }
  }

  // CREATE ORDER
  Future<void> createOrder() async {
    if (isCreatingOrder.value ||
        orderCreated) {
      return;
    }

    final CheckoutModel? checkout =
        checkoutData;

    if (checkout == null) {
      Get.snackbar(
        'Data Tidak Lengkap',
        'Data checkout tidak ditemukan.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF554652),
      );

      return;
    }

    if (!hasUploadedProof) {
      Get.snackbar(
        'Bukti Belum Diunggah',
        'Unggah bukti pembayaran terlebih dahulu.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF554652),
      );

      return;
    }

    isCreatingOrder.value = true;

    try {
      final String orderId =
          await _orderService.createOrder(
        checkoutData:
            checkout,

        paymentProofUrl:
            paymentProofUrl.value,

        paymentProofPublicId:
            paymentProofPublicId.value,
      );

      createdOrderId.value =
          orderId;

      _showOrderSuccessDialog(
        orderId,
      );
    } on StateError catch (error) {
      debugPrint(
        'Create order state error: $error',
      );

      _handleOrderError(
        error.message,
      );
    } catch (error) {
      debugPrint(
        'Create order error: $error',
      );

      Get.snackbar(
        'Pesanan Gagal Dibuat',
        'Transaksi belum berhasil disimpan. Periksa koneksi internet lalu coba kembali.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(16),
        backgroundColor:
            const Color(0xFFFFE2E2),
        colorText:
            const Color(0xFF554652),
      );
    } finally {
      isCreatingOrder.value = false;
    }
  }

  // ORDER ERROR HANDLER
  void _handleOrderError(
    String message,
  ) {
    String title =
        'Pesanan Gagal Dibuat';

    String description =
        'Transaksi belum dapat diproses.';

    if (message.contains(
      'INSUFFICIENT_STOCK:',
    )) {
      final List<String> parts =
          message.split(':');

      final String productName =
          parts.length > 1
              ? parts[1]
              : 'Produk';

      final String stock =
          parts.length > 2
              ? parts[2]
              : '0';

      title =
          'Stok Tidak Cukup';

      description =
          'Stok $productName saat ini hanya $stock. Kembali ke keranjang dan sesuaikan jumlah.';
    } else if (message.contains(
      'PRICE_CHANGED:',
    )) {
      final List<String> parts =
          message.split(':');

      final String productName =
          parts.length > 1
              ? parts[1]
              : 'produk';

      title =
          'Harga Produk Berubah';

      description =
          'Harga $productName telah berubah. Silakan kembali ke keranjang dan periksa harga terbaru.';
    } else if (message.contains(
      'PRODUCT_NOT_AVAILABLE:',
    )) {
      final List<String> parts =
          message.split(':');

      final String productName =
          parts.length > 1
              ? parts[1]
              : 'Produk';

      title =
          'Produk Tidak Tersedia';

      description =
          '$productName sudah tidak tersedia untuk dipesan.';
    } else if (message.contains(
      'PRODUCT_NOT_FOUND:',
    )) {
      title =
          'Produk Tidak Ditemukan';

      description =
          'Salah satu produk pada transaksi sudah tidak tersedia.';
    } else if (message.contains(
      'USER_NOT_LOGGED_IN',
    )) {
      title =
          'Sesi Berakhir';

      description =
          'Silakan masuk kembali sebelum membuat pesanan.';
    } else if (message.contains(
          'TOTAL_PRICE_CHANGED',
        ) ||
        message.contains(
          'INVALID_TOTAL_PRICE',
        )) {
      title =
          'Total Transaksi Berubah';

      description =
          'Total pembayaran sudah berubah. Silakan kembali ke keranjang dan lakukan checkout kembali.';
    }

    Get.snackbar(
      title,
      description,
      snackPosition:
          SnackPosition.TOP,
      margin:
          const EdgeInsets.all(16),
      backgroundColor:
          const Color(0xFFFFE2E2),
      colorText:
          const Color(0xFF554652),
      duration:
          const Duration(seconds: 5),
    );
  }

  // SUCCESS DIALOG
  void _showOrderSuccessDialog(
    String orderId,
  ) {
    if (Get.isDialogOpen == true) {
      return;
    }

    Get.dialog<void>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),

        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(28),
        ),

        title: const Column(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor:
                  Color(0xFFFFE2E2),
              child: Icon(
                Icons.check_circle_rounded,
                color:
                    Color(0xFF9678A8),
                size: 39,
              ),
            ),

            SizedBox(height: 15),

            Text(
              'Pesanan Berhasil Dibuat',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Color(0xFF554652),
                fontSize: 20,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ],
        ),

        content: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const Text(
              'Bukti pembayaran berhasil dikirim. Pesanan langsung dibuat dan sedang diproses.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Color(0xFF806F7A),
                fontSize: 12.5,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(
                13,
              ),
              decoration:
                  BoxDecoration(
                color:
                    Colors.white,
                borderRadius:
                    BorderRadius.circular(
                  15,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'ID Pesanan',
                    style: TextStyle(
                      color:
                          Color(
                        0xFF806F7A,
                      ),
                      fontSize: 9.5,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    orderId,
                    textAlign:
                        TextAlign.center,
                    style:
                        const TextStyle(
                      color:
                          Color(
                        0xFF554652,
                      ),
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 14,
            ),

            const Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  color:
                      Color(
                    0xFF9678A8,
                  ),
                  size: 17,
                ),

                SizedBox(width: 7),

                Expanded(
                  child: Text(
                    'Status: Pesanan Diproses',
                    style:
                        TextStyle(
                      color:
                          Color(
                        0xFF554652,
                      ),
                      fontSize: 10.5,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        actionsAlignment:
            MainAxisAlignment.center,

        actions: [
          FilledButton.icon(
            onPressed: () {
              Get.back();

              Get.offAllNamed(
                Routes.ORDERS,
              );
            },
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFF9678A8,
              ),
              foregroundColor:
                  Colors.white,
            ),
            icon: const Icon(
              Icons.receipt_long_rounded,
              size: 18,
            ),
            label: const Text(
              'Lihat Pesanan',
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // FORMAT RUPIAH
  String formatRupiah(
    int value,
  ) {
    final String number =
        value.toString();

    final String formatted =
        number.replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (match) =>
          '${match[1]}.',
    );

    return 'Rp$formatted';
  }
}