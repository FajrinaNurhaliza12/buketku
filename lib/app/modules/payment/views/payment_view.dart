import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/checkout_model.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  static const Color backgroundColor = Color(0xFFFBEFEF);
  static const Color lightPink = Color(0xFFFFE2E2);
  static const Color rosePink = Color(0xFFF5CBCB);
  static const Color softPurple = Color(0xFFC5B3D3);

  static const Color primaryColor = Color(0xFF9678A8);
  static const Color darkText = Color(0xFF554652);
  static const Color secondaryText = Color(0xFF806F7A);

  @override
  Widget build(BuildContext context) {
    if (!controller.hasCheckoutData) {
      return _buildInvalidCheckout();
    }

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
                10,
              ),
              child: _buildHeader(),
            ),

            // CONTENT
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  18,
                  8,
                  18,
                  135,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // TOTAL
                    _buildPaymentTotalCard(),

                    const SizedBox(height: 25),

                    // PAYMENT
                    _buildSectionTitle(
                      icon: Icons.payments_outlined,
                      title: 'Pembayaran',
                      subtitle:
                          'Lakukan pembayaran sesuai total transaksi.',
                    ),

                    const SizedBox(height: 13),

                    _buildPaymentInstruction(),

                    const SizedBox(height: 25),

                    // DELIVERY
                    _buildSectionTitle(
                      icon: Icons.local_shipping_outlined,
                      title: 'Tujuan Pengiriman',
                      subtitle:
                          'Pastikan kembali data penerima pesanan.',
                    ),

                    const SizedBox(height: 13),

                    _buildDeliverySummary(),

                    const SizedBox(height: 25),

                    // PAYMENT PROOF
                    _buildSectionTitle(
                      icon: Icons.receipt_long_outlined,
                      title: 'Bukti Pembayaran',
                      subtitle:
                          'Screenshot pembayaran lalu unggah buktinya.',
                    ),

                    const SizedBox(height: 13),

                    _buildPaymentProofCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM ACTION
      bottomNavigationBar: _buildBottomSection(),
    );
  }

  // INVALID CHECKOUT
  Widget _buildInvalidCheckout() {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration:
                      const BoxDecoration(
                    color: lightPink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: primaryColor,
                    size: 50,
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Data Checkout Tidak Ditemukan',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    color: darkText,
                    fontSize: 20,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Kembali ke checkout dan lengkapi data pengiriman terlebih dahulu.',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: Get.back,
                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        primaryColor,
                  ),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                  ),
                  label: const Text(
                    'Kembali',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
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
                    .withValues(
                  alpha: 0.85,
                ),
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
                border: Border.all(
                  color:
                      softPurple.withValues(
                    alpha: 0.35,
                  ),
                ),
              ),
              child: const Icon(
                Icons
                    .arrow_back_ios_new_rounded,
                color: primaryColor,
                size: 18,
              ),
            ),
          ),
        ),

        const SizedBox(width: 13),

        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Pembayaran',
                style: TextStyle(
                  color: darkText,
                  fontSize: 21,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Selesaikan pembayaran pesanan',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),

        Container(
          width: 44,
          height: 44,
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
                BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons
                .account_balance_wallet_outlined,
            color: primaryColor,
            size: 22,
          ),
        ),
      ],
    );
  }

  // SECTION TITLE
  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: lightPink,
            borderRadius:
                BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: primaryColor,
            size: 21,
          ),
        ),

        const SizedBox(width: 11),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 16,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                subtitle,
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 10.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // TOTAL PAYMENT
  Widget _buildPaymentTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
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
        borderRadius:
            BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color:
                primaryColor.withValues(
              alpha: 0.15,
            ),
            blurRadius: 22,
            offset:
                const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                color: primaryColor,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Total yang harus dibayar',
                style: TextStyle(
                  color: darkText,
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            controller.formatRupiah(
              controller.totalPrice,
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: primaryColor,
              fontSize: 30,
              fontWeight:
                  FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${controller.totalQuantity} item',
            style: const TextStyle(
              color: secondaryText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // PAYMENT INSTRUCTION
  Widget _buildPaymentInstruction() {
    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _instructionItem(
            number: '1',
            text:
                'Lakukan pembayaran sesuai total yang tertera.',
          ),

          const SizedBox(height: 15),

          _instructionItem(
            number: '2',
            text:
                'Setelah pembayaran berhasil, ambil screenshot bukti transaksi.',
          ),

          const SizedBox(height: 15),

          _instructionItem(
            number: '3',
            text:
                'Pilih screenshot tersebut melalui bagian Bukti Pembayaran.',
          ),

          const SizedBox(height: 15),

          _instructionItem(
            number: '4',
            text:
                'Unggah bukti pembayaran.',
          ),

          const SizedBox(height: 15),

          _instructionItem(
            number: '5',
            text:
                'Setelah bukti berhasil diunggah, tekan Buat Pesanan.',
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: lightPink.withValues(
                alpha: 0.55,
              ),
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),
            child: const Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: primaryColor,
                  size: 18,
                ),

                SizedBox(width: 9),

                Expanded(
                  child: Text(
                    'Pesanan baru tercatat setelah bukti berhasil diunggah dan tombol Buat Pesanan ditekan.',
                    style: TextStyle(
                      color:
                          secondaryText,
                      fontSize: 10.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _instructionItem({
    required String number,
    required String text,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration:
              const BoxDecoration(
            color: lightPink,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: primaryColor,
              fontSize: 11,
              fontWeight:
                  FontWeight.w900,
            ),
          ),
        ),

        const SizedBox(width: 11),

        Expanded(
          child: Padding(
            padding:
                const EdgeInsets.only(
              top: 4,
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: darkText,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // DELIVERY SUMMARY
  Widget _buildDeliverySummary() {
    final CheckoutModel checkout =
        controller.checkoutData!;

    return _buildWhiteCard(
      child: Column(
        children: [
          _infoRow(
            icon:
                Icons.person_outline_rounded,
            label: 'Penerima',
            value:
                checkout.recipientName,
          ),

          const _PaymentDivider(),

          _infoRow(
            icon: Icons.phone_outlined,
            label: 'Nomor HP',
            value: checkout.phone,
          ),

          const _PaymentDivider(),

          _infoRow(
            icon: Icons.home_outlined,
            label: 'Alamat',
            value: checkout.address,
          ),

          if (checkout.addressNote
              .trim()
              .isNotEmpty) ...[
            const _PaymentDivider(),

            _infoRow(
              icon:
                  Icons.signpost_outlined,
              label: 'Patokan',
              value:
                  checkout.addressNote,
            ),
          ],

          const _PaymentDivider(),

          _infoRow(
            icon:
                Icons.location_on_outlined,
            label: 'Koordinat GPS',
            value:
                '${checkout.latitude?.toStringAsFixed(6)}, '
                '${checkout.longitude?.toStringAsFixed(6)}',
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 11,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: lightPink,
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 18,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      const TextStyle(
                    color:
                        secondaryText,
                    fontSize: 9.5,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  value,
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
          ),
        ],
      ),
    );
  }

  // PAYMENT PROOF
  Widget _buildPaymentProofCard() {
    return Obx(
      () {
        final proof =
            controller.selectedProof.value;

        final bool picking =
            controller
                .isPickingProof.value;

        final bool uploading =
            controller
                .isUploadingProof.value;

        final bool creating =
            controller
                .isCreatingOrder.value;

        final bool uploaded =
            controller.hasUploadedProof;

        final bool orderCreated =
            controller.orderCreated;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: uploaded
                ? lightPink.withValues(
                    alpha: 0.55,
                  )
                : Colors.white.withValues(
                    alpha: 0.88,
                  ),
            borderRadius:
                BorderRadius.circular(24),
            border: Border.all(
              color: uploaded
                  ? primaryColor.withValues(
                      alpha: 0.45,
                    )
                  : softPurple.withValues(
                      alpha: 0.30,
                    ),
            ),
          ),
          child: Column(
            children: [
              if (proof == null)
                _buildEmptyProof()
              else
                _buildProofPreview(
                  proof.path,
                ),

              const SizedBox(height: 15),

              // BELUM PILIH GAMBAR
              if (proof == null)
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child:
                      FilledButton.icon(
                    onPressed: picking ||
                            creating ||
                            orderCreated
                        ? null
                        : controller
                            .pickPaymentProof,
                    style:
                        FilledButton.styleFrom(
                      backgroundColor:
                          primaryColor,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          15,
                        ),
                      ),
                    ),
                    icon: picking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons
                                .photo_library_outlined,
                          ),
                    label: Text(
                      picking
                          ? 'Membuka Galeri...'
                          : 'Pilih Bukti dari Galeri',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                  ),
                )

              // SUDAH PILIH GAMBAR
              else ...[
                Row(
                  children: [
                    Expanded(
                      child:
                          OutlinedButton.icon(
                        onPressed: uploading ||
                                creating ||
                                orderCreated
                            ? null
                            : controller
                                .pickPaymentProof,
                        icon: const Icon(
                          Icons
                              .change_circle_outlined,
                          size: 18,
                        ),
                        label: const Text(
                          'Ganti',
                        ),
                        style:
                            OutlinedButton.styleFrom(
                          foregroundColor:
                              primaryColor,
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child:
                          OutlinedButton.icon(
                        onPressed: uploading ||
                                creating ||
                                orderCreated
                            ? null
                            : controller
                                .removeSelectedProof,
                        icon: const Icon(
                          Icons
                              .delete_outline_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'Hapus',
                        ),
                        style:
                            OutlinedButton.styleFrom(
                          foregroundColor:
                              const Color(
                            0xFFA75169,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // UPLOAD SUCCESS
                if (uploaded) ...[
                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(
                      12,
                    ),
                    decoration:
                        BoxDecoration(
                      color: Colors.white
                          .withValues(
                        alpha: 0.72,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        15,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons
                              .check_circle_rounded,
                          color:
                              primaryColor,
                          size: 20,
                        ),

                        SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            'Bukti pembayaran berhasil tersimpan di Cloudinary.',
                            style:
                                TextStyle(
                              color:
                                  darkText,
                              fontSize:
                                  10.5,
                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (orderCreated) ...[
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(
                      12,
                    ),
                    decoration:
                        BoxDecoration(
                      color: Colors.white
                          .withValues(
                        alpha: 0.72,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        15,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons
                              .receipt_long_rounded,
                          color:
                              primaryColor,
                          size: 20,
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              const Text(
                                'Pesanan sudah tercatat',
                                style:
                                    TextStyle(
                                  color:
                                      darkText,
                                  fontSize:
                                      10.5,
                                  fontWeight:
                                      FontWeight
                                          .w800,
                                ),
                              ),
                              const SizedBox(
                                height: 3,
                              ),
                              Text(
                                controller
                                    .createdOrderId
                                    .value,
                                style:
                                    const TextStyle(
                                  color:
                                      secondaryText,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  // EMPTY PROOF
  Widget _buildEmptyProof() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 30,
      ),
      decoration: BoxDecoration(
        color:
            backgroundColor.withValues(
          alpha: 0.50,
        ),
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color:
              softPurple.withValues(
            alpha: 0.35,
          ),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons
                .add_photo_alternate_outlined,
            color: primaryColor,
            size: 45,
          ),

          SizedBox(height: 12),

          Text(
            'Belum ada bukti pembayaran',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 13,
              fontWeight:
                  FontWeight.w900,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Pilih screenshot pembayaran dari galeri.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  // PROOF PREVIEW
  Widget _buildProofPreview(
    String path,
  ) {
    return ClipRRect(
      borderRadius:
          BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        constraints:
            const BoxConstraints(
          minHeight: 180,
          maxHeight: 360,
        ),
        color: lightPink,
        child: Image.file(
          File(path),
          fit: BoxFit.contain,
          errorBuilder: (
            context,
            error,
            stackTrace,
          ) {
            return const SizedBox(
              height: 200,
              child: Center(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .center,
                  children: [
                    Icon(
                      Icons
                          .broken_image_outlined,
                      color:
                          primaryColor,
                      size: 42,
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Gambar tidak dapat ditampilkan.',
                      style:
                          TextStyle(
                        color:
                            secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // BOTTOM SECTION
  Widget _buildBottomSection() {
    return Obx(
      () {
        final bool selected =
            controller.hasSelectedProof;

        final bool uploading =
            controller
                .isUploadingProof.value;

        final bool uploaded =
            controller.hasUploadedProof;

        final bool creating =
            controller
                .isCreatingOrder.value;

        final bool created =
            controller.orderCreated;

        // BUTTON ACTION
        VoidCallback? action;

        if (!selected ||
            uploading ||
            creating ||
            created) {
          action = null;
        } else if (!uploaded) {
          action = () {
            controller
                .uploadPaymentProof();
          };
        } else {
          action = () {
            controller.createOrder();
          };
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(
            18,
            11,
            18,
            15,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                const BorderRadius.vertical(
              top: Radius.circular(27),
            ),
            boxShadow: [
              BoxShadow(
                color:
                    darkText.withValues(
                  alpha: 0.08,
                ),
                blurRadius: 24,
                offset:
                    const Offset(0, -7),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                // TOTAL
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total Pembayaran',
                        style:
                            TextStyle(
                          color:
                              secondaryText,
                          fontSize: 10.5,
                        ),
                      ),
                    ),

                    Text(
                      controller
                          .formatRupiah(
                        controller
                            .totalPrice,
                      ),
                      style:
                          const TextStyle(
                        color:
                            primaryColor,
                        fontSize: 19,
                        fontWeight:
                            FontWeight
                                .w900,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child:
                      FilledButton.icon(
                    onPressed: action,
                    style:
                        FilledButton.styleFrom(
                      backgroundColor:
                          primaryColor,
                      disabledBackgroundColor:
                          secondaryText
                              .withValues(
                        alpha: 0.28,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          17,
                        ),
                      ),
                    ),

                    // ICON / LOADING
                    icon: uploading ||
                            creating
                        ? const SizedBox(
                            width: 19,
                            height: 19,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2.2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : Icon(
                            created
                                ? Icons
                                    .check_circle_rounded
                                : uploaded
                                    ? Icons
                                        .receipt_long_rounded
                                    : Icons
                                        .cloud_upload_outlined,
                            size: 20,
                          ),

                    // LABEL
                    label: Text(
                      _bottomButtonText(
                        selected:
                            selected,
                        uploading:
                            uploading,
                        uploaded:
                            uploaded,
                        creating:
                            creating,
                        created:
                            created,
                      ),
                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w900,
                      ),
                    ),
                  ),
                ),

                // UPLOAD PROGRESS
                if (uploading) ...[
                  const SizedBox(height: 9),

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                    child:
                        LinearProgressIndicator(
                      value: controller
                          .uploadProgress
                          .value,
                      minHeight: 5,
                      backgroundColor:
                          lightPink,
                      color:
                          primaryColor,
                    ),
                  ),
                ],

                // READY TO CREATE
                if (uploaded &&
                    !creating &&
                    !created) ...[
                  const SizedBox(height: 8),

                  const Text(
                    'Bukti sudah berhasil diunggah. Tekan Buat Pesanan untuk menyimpan transaksi.',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      color:
                          secondaryText,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // BUTTON TEXT
  String _bottomButtonText({
    required bool selected,
    required bool uploading,
    required bool uploaded,
    required bool creating,
    required bool created,
  }) {
    if (creating) {
      return 'Membuat Pesanan...';
    }

    if (uploading) {
      return 'Mengunggah Bukti...';
    }

    if (created) {
      return 'Pesanan Berhasil Dibuat';
    }

    if (uploaded) {
      return 'Buat Pesanan';
    }

    if (selected) {
      return 'Unggah Bukti Pembayaran';
    }

    return 'Pilih Bukti Pembayaran';
  }

  // WHITE CARD
  Widget _buildWhiteCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.88,
        ),
        borderRadius:
            BorderRadius.circular(24),
        border: Border.all(
          color:
              softPurple.withValues(
            alpha: 0.25,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color:
                darkText.withValues(
              alpha: 0.04,
            ),
            blurRadius: 15,
            offset:
                const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }
}

// DIVIDER
class _PaymentDivider extends StatelessWidget {
  const _PaymentDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      color:
          PaymentView.softPurple
              .withValues(
        alpha: 0.25,
      ),
    );
  }
}