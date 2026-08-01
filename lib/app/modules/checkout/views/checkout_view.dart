import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../models/address_model.dart';
import '../../../models/cart_item_model.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView
    extends GetView<CheckoutController> {
  const CheckoutView({
    super.key,
  });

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
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets
                      .fromLTRB(
                18,
                14,
                18,
                10,
              ),
              child: _buildHeader(),
            ),
            Expanded(
              child: Form(
                key: controller.formKey,
                child:
                    SingleChildScrollView(
                  physics:
                      const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets
                          .fromLTRB(
                    18,
                    8,
                    18,
                    130,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      _buildSectionTitle(
                        icon: Icons
                            .bookmark_added_outlined,
                        title:
                            'Alamat Tersimpan',
                        subtitle:
                            'Pilih alamat atau tambahkan alamat baru.',
                      ),
                      const SizedBox(
                        height: 13,
                      ),
                      _buildSavedAddressCard(),
                      const SizedBox(
                        height: 25,
                      ),
                      _buildSectionTitle(
                        icon: Icons
                            .person_pin_outlined,
                        title:
                            'Data Penerima',
                        subtitle:
                            'Pastikan data penerima sudah benar.',
                      ),
                      const SizedBox(
                        height: 13,
                      ),
                      _buildRecipientCard(),
                      const SizedBox(
                        height: 25,
                      ),
                      _buildSectionTitle(
                        icon: Icons
                            .home_work_outlined,
                        title:
                            'Alamat Pengiriman',
                        subtitle:
                            'Alamat terpilih dapat disesuaikan untuk transaksi ini.',
                      ),
                      const SizedBox(
                        height: 13,
                      ),
                      _buildAddressCard(),
                      const SizedBox(
                        height: 25,
                      ),
                      _buildSectionTitle(
                        icon: Icons
                            .location_on_outlined,
                        title:
                            'Titik Lokasi',
                        subtitle:
                            'Gunakan GPS atau ketuk peta untuk memilih titik pengiriman.',
                      ),
                      const SizedBox(
                        height: 13,
                      ),
                      _buildLocationCard(),
                      const SizedBox(
                        height: 25,
                      ),
                      _buildSectionTitle(
                        icon: Icons
                            .shopping_bag_outlined,
                        title:
                            'Pesanan Kamu',
                        subtitle:
                            'Periksa kembali produk sebelum pembayaran.',
                      ),
                      const SizedBox(
                        height: 13,
                      ),
                      _buildOrderItems(),
                      const SizedBox(
                        height: 25,
                      ),
                      _buildTransactionSummary(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          _buildBottomSection(),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Get.back<void>();
            },
            borderRadius:
                BorderRadius.circular(
              16,
            ),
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
                  color: softPurple
                      .withValues(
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
        const SizedBox(
          width: 13,
        ),
        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Checkout',
                style: TextStyle(
                  color: darkText,
                  fontSize: 21,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
              SizedBox(
                height: 2,
              ),
              Text(
                'Lengkapi data pengiriman',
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
                BorderRadius.circular(
              16,
            ),
          ),
          child: const Icon(
            Icons.local_florist_rounded,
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
                BorderRadius.circular(
              14,
            ),
          ),
          child: Icon(
            icon,
            color: primaryColor,
            size: 21,
          ),
        ),
        const SizedBox(
          width: 11,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    const TextStyle(
                  color: darkText,
                  fontSize: 16,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
              const SizedBox(
                height: 3,
              ),
              Text(
                subtitle,
                style:
                    const TextStyle(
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

  // SAVED ADDRESS
  Widget _buildSavedAddressCard() {
    return Obx(
      () {
        final bool loading =
            controller
                .isLoadingSavedAddress
                .value;

        final String error =
            controller
                .savedAddressError
                .value;

        final AddressModel? address =
            controller
                .selectedSavedAddress
                .value;

        if (loading) {
          return _buildWhiteCard(
            child: const SizedBox(
              height: 70,
              child: Center(
                child:
                    CircularProgressIndicator(
                  color:
                      primaryColor,
                  strokeWidth: 2.5,
                ),
              ),
            ),
          );
        }

        return _buildWhiteCard(
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 47,
                    height: 47,
                    decoration:
                        BoxDecoration(
                      color: address !=
                              null
                          ? softPurple
                              .withValues(
                              alpha:
                                  0.38,
                            )
                          : lightPink,
                      borderRadius:
                          BorderRadius
                              .circular(
                        15,
                      ),
                    ),
                    child: Icon(
                      address != null
                          ? Icons
                              .location_on_rounded
                          : Icons
                              .location_off_outlined,
                      color:
                          primaryColor,
                    ),
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          controller
                              .selectedAddressLabel,
                          style:
                              const TextStyle(
                            color:
                                darkText,
                            fontSize: 13,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Text(
                          address == null
                              ? error
                                      .isNotEmpty
                                  ? error
                                  : 'Tambahkan alamat agar tidak perlu mengetik ulang.'
                              : address
                                  .address,
                          maxLines: 2,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            color:
                                secondaryText,
                            fontSize: 10,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 13,
              ),
              Row(
                children: [
                  Expanded(
                    child:
                        OutlinedButton
                            .icon(
                      onPressed: () {
                        controller
                            .openSavedAddresses();
                      },
                      style:
                          OutlinedButton
                              .styleFrom(
                        foregroundColor:
                            primaryColor,
                        side:
                            const BorderSide(
                          color:
                              softPurple,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            14,
                          ),
                        ),
                      ),
                      icon:
                          const Icon(
                        Icons
                            .list_alt_rounded,
                        size: 18,
                      ),
                      label: Text(
                        address == null
                            ? 'Pilih Alamat'
                            : 'Ganti Alamat',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Material(
                    color: primaryColor,
                    borderRadius:
                        BorderRadius
                            .circular(
                      14,
                    ),
                    child: InkWell(
                      onTap: () {
                        controller
                            .openSavedAddresses(
                          openCreate:
                              true,
                        );
                      },
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                      child:
                          const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons
                              .add_rounded,
                          color:
                              Colors.white,
                          size: 25,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // RECIPIENT
  Widget _buildRecipientCard() {
    return _buildWhiteCard(
      child: Column(
        children: [
          TextFormField(
            controller: controller
                .recipientNameController,
            validator: controller
                .validateRecipientName,
            textInputAction:
                TextInputAction.next,
            style: const TextStyle(
              color: darkText,
              fontSize: 13,
            ),
            decoration:
                _inputDecoration(
              label:
                  'Nama Penerima',
              hint:
                  'Contoh: Fajrina Nurhaliza',
              icon: Icons
                  .person_outline_rounded,
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          TextFormField(
            controller:
                controller
                    .phoneController,
            validator:
                controller
                    .validatePhone,
            keyboardType:
                TextInputType.phone,
            textInputAction:
                TextInputAction.next,
            style: const TextStyle(
              color: darkText,
              fontSize: 13,
            ),
            decoration:
                _inputDecoration(
              label: 'Nomor HP',
              hint:
                  'Contoh: 081234567890',
              icon:
                  Icons.phone_outlined,
            ),
          ),
        ],
      ),
    );
  }

  // ADDRESS
  Widget _buildAddressCard() {
    return _buildWhiteCard(
      child: Column(
        children: [
          TextFormField(
            controller:
                controller
                    .addressController,
            validator:
                controller
                    .validateAddress,
            minLines: 3,
            maxLines: 5,
            textInputAction:
                TextInputAction.newline,
            style: const TextStyle(
              color: darkText,
              fontSize: 13,
            ),
            decoration:
                _inputDecoration(
              label:
                  'Alamat Lengkap',
              hint:
                  'Nama jalan, RT/RW, desa/kelurahan, kecamatan, kota/kabupaten...',
              icon:
                  Icons.home_outlined,
              alignLabelWithHint:
                  true,
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          TextFormField(
            controller: controller
                .addressNoteController,
            minLines: 2,
            maxLines: 3,
            style: const TextStyle(
              color: darkText,
              fontSize: 13,
            ),
            decoration:
                _inputDecoration(
              label:
                  'Patokan Alamat',
              hint:
                  'Contoh: Rumah pagar putih depan minimarket',
              icon: Icons
                  .signpost_outlined,
              alignLabelWithHint:
                  true,
            ),
          ),
        ],
      ),
    );
  }

  // LOCATION & MAP
  Widget _buildLocationCard() {
    return Obx(
      () {
        final bool loading =
            controller
                .isGettingLocation
                .value;

        final bool hasLocation =
            controller.hasLocation;

        final LatLng selectedPoint =
            controller
                .selectedMapPoint;

        return Container(
          width: double.infinity,
          padding:
              const EdgeInsets.all(
            17,
          ),
          decoration: BoxDecoration(
            color: hasLocation
                ? lightPink.withValues(
                    alpha: 0.60,
                  )
                : Colors.white
                    .withValues(
                    alpha: 0.88,
                  ),
            borderRadius:
                BorderRadius.circular(
              24,
            ),
            border: Border.all(
              color: hasLocation
                  ? primaryColor
                      .withValues(
                      alpha: 0.45,
                    )
                  : softPurple
                      .withValues(
                      alpha: 0.30,
                    ),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              Row(
                children: [
                  Container(
                    width: 49,
                    height: 49,
                    decoration:
                        BoxDecoration(
                      color: hasLocation
                          ? primaryColor
                          : lightPink,
                      borderRadius:
                          BorderRadius
                              .circular(
                        16,
                      ),
                    ),
                    child: Icon(
                      hasLocation
                          ? Icons
                              .location_on_rounded
                          : Icons
                              .my_location_rounded,
                      color: hasLocation
                          ? Colors.white
                          : primaryColor,
                    ),
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          hasLocation
                              ? 'Titik pengiriman dipilih'
                              : 'Lokasi belum ditentukan',
                          style:
                              const TextStyle(
                            color:
                                darkText,
                            fontSize: 13,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Text(
                          hasLocation
                              ? controller
                                  .locationText
                              : 'Tekan GPS atau ketuk titik pada peta.',
                          style:
                              const TextStyle(
                            color:
                                secondaryText,
                            fontSize:
                                10.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Container(
                width:
                    double.infinity,
                height: 245,
                clipBehavior:
                    Clip.antiAlias,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEFE8F2,
                  ),
                  borderRadius:
                      BorderRadius
                          .circular(
                    19,
                  ),
                  border:
                      Border.all(
                    color:
                        softPurple,
                  ),
                ),
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController:
                          controller
                              .mapController,
                      options:
                          MapOptions(
                        initialCenter:
                            selectedPoint,
                        initialZoom:
                            controller
                                .selectedMapZoom,
                        minZoom: 3,
                        maxZoom: 19,
                        onMapReady:
                            controller
                                .onMapReady,
                        onTap:
                            controller
                                .selectLocationFromMap,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'com.example.buketku_jmp',
                          maxNativeZoom:
                              19,
                        ),
                        if (hasLocation)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point:
                                    selectedPoint,
                                width: 58,
                                height: 58,
                                alignment:
                                    Alignment
                                        .topCenter,
                                child:
                                    const Icon(
                                  Icons
                                      .location_on_rounded,
                                  color:
                                      primaryColor,
                                  size: 50,
                                  shadows: [
                                    Shadow(
                                      color:
                                          Colors
                                              .white,
                                      blurRadius:
                                          5,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        SimpleAttributionWidget(
                          source:
                              const Text(
                            'OpenStreetMap contributors',
                          ),
                          onTap: () {
                            controller
                                .openOpenStreetMapCopyright();
                          },
                          backgroundColor:
                              Colors.white
                                  .withValues(
                            alpha: 0.82,
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      right: 58,
                      child:
                          IgnorePointer(
                        child:
                            Container(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal:
                                10,
                            vertical: 7,
                          ),
                          decoration:
                              BoxDecoration(
                            color: Colors
                                .white
                                .withValues(
                              alpha:
                                  0.90,
                            ),
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                          child:
                              const Text(
                            'Ketuk peta untuk mengubah titik pengiriman',
                            maxLines: 2,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                TextStyle(
                              color:
                                  darkText,
                              fontSize:
                                  9.5,
                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Material(
                        color:
                            Colors.white,
                        borderRadius:
                            BorderRadius
                                .circular(
                          13,
                        ),
                        child: InkWell(
                          onTap:
                              hasLocation
                                  ? controller
                                      .moveMapToSelectedLocation
                                  : null,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            13,
                          ),
                          child:
                              const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons
                                  .center_focus_strong_rounded,
                              color:
                                  primaryColor,
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              const Text(
                'Geser dan perbesar peta, lalu ketuk lokasi rumah atau tujuan pengiriman yang tepat.',
                style: TextStyle(
                  color:
                      secondaryText,
                  fontSize: 9.5,
                  height: 1.45,
                ),
              ),
              if (hasLocation) ...[
                const SizedBox(
                  height: 14,
                ),
                Row(
                  children: [
                    Expanded(
                      child:
                          _coordinateBox(
                        label:
                            'Latitude',
                        value: controller
                            .latitude
                            .value!
                            .toStringAsFixed(
                          6,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child:
                          _coordinateBox(
                        label:
                            'Longitude',
                        value: controller
                            .longitude
                            .value!
                            .toStringAsFixed(
                          6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(
                height: 15,
              ),
              SizedBox(
                width:
                    double.infinity,
                height: 48,
                child:
                    FilledButton.icon(
                  onPressed: loading
                      ? null
                      : controller
                          .getCurrentLocation,
                  style:
                      FilledButton
                          .styleFrom(
                    backgroundColor:
                        primaryColor,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        15,
                      ),
                    ),
                  ),
                  icon: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth:
                                2,
                            color:
                                Colors
                                    .white,
                          ),
                        )
                      : Icon(
                          hasLocation
                              ? Icons
                                  .refresh_rounded
                              : Icons
                                  .my_location_rounded,
                        ),
                  label: Text(
                    loading
                        ? 'Mengambil Lokasi...'
                        : hasLocation
                            ? 'Perbarui dari GPS'
                            : 'Ambil Lokasi Saya',
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight
                              .w800,
                    ),
                  ),
                ),
              ),
              if (hasLocation) ...[
                const SizedBox(
                  height: 10,
                ),
                SizedBox(
                  width:
                      double.infinity,
                  height: 46,
                  child:
                      OutlinedButton
                          .icon(
                    onPressed:
                        controller
                            .openLocationInMaps,
                    style:
                        OutlinedButton
                            .styleFrom(
                      foregroundColor:
                          primaryColor,
                      side:
                          const BorderSide(
                        color:
                            softPurple,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                          15,
                        ),
                      ),
                    ),
                    icon:
                        const Icon(
                      Icons
                          .map_outlined,
                      size: 19,
                    ),
                    label:
                        const Text(
                      'Buka Titik di Maps',
                      style:
                          TextStyle(
                        fontWeight:
                            FontWeight
                                .w800,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _coordinateBox({
    required String label,
    required String value,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(
        11,
      ),
      decoration: BoxDecoration(
        color: Colors.white
            .withValues(
          alpha: 0.70,
        ),
        borderRadius:
            BorderRadius.circular(
          14,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                const TextStyle(
              color: secondaryText,
              fontSize: 9,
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
              fontSize: 11,
              fontWeight:
                  FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ORDER ITEMS
  Widget _buildOrderItems() {
    return Obx(
      () {
        final List<CartItemModel>
            items =
            controller
                .cartController
                .cartItems
                .toList();

        if (items.isEmpty) {
          return _buildWhiteCard(
            child:
                const Center(
              child: Padding(
                padding:
                    EdgeInsets
                        .symmetric(
                  vertical: 20,
                ),
                child: Text(
                  'Keranjang kosong.',
                  style:
                      TextStyle(
                    color:
                        secondaryText,
                  ),
                ),
              ),
            ),
          );
        }

        return Column(
          children: items.map(
            (
              CartItemModel item,
            ) {
              return Padding(
                padding:
                    const EdgeInsets
                        .only(
                  bottom: 11,
                ),
                child:
                    _buildOrderItem(
                  item,
                ),
              );
            },
          ).toList(),
        );
      },
    );
  }

  Widget _buildOrderItem(
    CartItemModel item,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(
        12,
      ),
      decoration: BoxDecoration(
        color: Colors.white
            .withValues(
          alpha: 0.88,
        ),
        borderRadius:
            BorderRadius.circular(
          20,
        ),
        border: Border.all(
          color: softPurple
              .withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius:
                BorderRadius.circular(
              14,
            ),
            child: SizedBox(
              width: 68,
              height: 68,
              child: item.imageUrl
                      .trim()
                      .isEmpty
                  ? _imagePlaceholder()
                  : Image.network(
                      item.imageUrl,
                      fit:
                          BoxFit.cover,
                      errorBuilder: (
                        BuildContext
                            context,
                        Object error,
                        StackTrace?
                            stackTrace,
                      ) {
                        return _imagePlaceholder();
                      },
                    ),
            ),
          ),
          const SizedBox(
            width: 12,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    color: darkText,
                    fontSize: 12.5,
                    fontWeight:
                        FontWeight
                            .w800,
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  '${item.quantity} x '
                  '${controller.formatRupiah(item.price)}',
                  style:
                      const TextStyle(
                    color:
                        secondaryText,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(
                  height: 6,
                ),
                Text(
                  controller
                      .formatRupiah(
                    item.subtotal,
                  ),
                  style:
                      const TextStyle(
                    color:
                        primaryColor,
                    fontSize: 12.5,
                    fontWeight:
                        FontWeight
                            .w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: lightPink,
      child: const Center(
        child: Icon(
          Icons
              .local_florist_rounded,
          color: primaryColor,
          size: 30,
        ),
      ),
    );
  }

  // TRANSACTION SUMMARY
  Widget _buildTransactionSummary() {
    return Obx(
      () {
        final int totalProducts =
            controller.totalProducts;

        final int totalQuantity =
            controller.totalQuantity;

        final int totalPrice =
            controller.totalPrice;

        return Container(
          width: double.infinity,
          padding:
              const EdgeInsets.all(
            18,
          ),
          decoration: BoxDecoration(
            gradient:
                const LinearGradient(
              colors: [
                lightPink,
                rosePink,
                softPurple,
              ],
              begin:
                  Alignment.topLeft,
              end: Alignment
                  .bottomRight,
            ),
            borderRadius:
                BorderRadius.circular(
              25,
            ),
          ),
          child: Column(
            children: [
              _summaryRow(
                label:
                    'Jenis produk',
                value:
                    '$totalProducts produk',
              ),
              const SizedBox(
                height: 10,
              ),
              _summaryRow(
                label:
                    'Jumlah barang',
                value:
                    '$totalQuantity item',
              ),
              const Padding(
                padding:
                    EdgeInsets
                        .symmetric(
                  vertical: 13,
                ),
                child: Divider(
                  color:
                      Colors.white54,
                ),
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total Pembayaran',
                      style:
                          TextStyle(
                        color:
                            darkText,
                        fontSize: 14,
                        fontWeight:
                            FontWeight
                                .w900,
                      ),
                    ),
                  ),
                  Text(
                    controller
                        .formatRupiah(
                      totalPrice,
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
            ],
          ),
        );
      },
    );
  }

  Widget _summaryRow({
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style:
                const TextStyle(
              color: secondaryText,
              fontSize: 11.5,
            ),
          ),
        ),
        Text(
          value,
          style:
              const TextStyle(
            color: darkText,
            fontSize: 11.5,
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // BOTTOM SECTION
  Widget _buildBottomSection() {
    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        11,
        18,
        15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius
                .vertical(
          top: Radius.circular(
            27,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText
                .withValues(
              alpha: 0.08,
            ),
            blurRadius: 24,
            offset:
                const Offset(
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
            final bool empty =
                controller.cartIsEmpty;

            final int total =
                controller.totalPrice;

            return Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total',
                        style:
                            TextStyle(
                          color:
                              secondaryText,
                          fontSize:
                              11,
                        ),
                      ),
                    ),
                    Text(
                      controller
                          .formatRupiah(
                        total,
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
                const SizedBox(
                  height: 10,
                ),
                SizedBox(
                  width:
                      double.infinity,
                  height: 52,
                  child:
                      FilledButton
                          .icon(
                    onPressed: empty
                        ? null
                        : controller
                            .continueToPayment,
                    style:
                        FilledButton
                            .styleFrom(
                      backgroundColor:
                          primaryColor,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                          17,
                        ),
                      ),
                    ),
                    icon:
                        const Icon(
                      Icons
                          .payments_outlined,
                      size: 20,
                    ),
                    label:
                        const Text(
                      'Lanjut Pembayaran',
                      style:
                          TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight
                                .w900,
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

  // CARD
  Widget _buildWhiteCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(
        17,
      ),
      decoration: BoxDecoration(
        color: Colors.white
            .withValues(
          alpha: 0.88,
        ),
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        border: Border.all(
          color: softPurple
              .withValues(
            alpha: 0.25,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText
                .withValues(
              alpha: 0.04,
            ),
            blurRadius: 15,
            offset:
                const Offset(
              0,
              7,
            ),
          ),
        ],
      ),
      child: child,
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint:
          alignLabelWithHint,
      labelStyle:
          const TextStyle(
        color: secondaryText,
        fontSize: 12,
      ),
      hintStyle: TextStyle(
        color: secondaryText
            .withValues(
          alpha: 0.65,
        ),
        fontSize: 11,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryColor,
        size: 21,
      ),
      filled: true,
      fillColor: backgroundColor
          .withValues(
        alpha: 0.55,
      ),
      border:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        borderSide:
            BorderSide.none,
      ),
      enabledBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        borderSide: BorderSide(
          color: softPurple
              .withValues(
            alpha: 0.24,
          ),
        ),
      ),
      focusedBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        borderSide:
            const BorderSide(
          color: primaryColor,
          width: 1.4,
        ),
      ),
      errorBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        borderSide:
            const BorderSide(
          color:
              Color(0xFFB85C70),
        ),
      ),
      focusedErrorBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        borderSide:
            const BorderSide(
          color:
              Color(0xFFB85C70),
          width: 1.4,
        ),
      ),
    );
  }
}