import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/address_model.dart';
import '../../../models/checkout_model.dart';
import '../../../routes/app_pages.dart';
import '../../../services/address_service.dart';
import '../../cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  // SESSION
  final SessionController session =
      Get.find<SessionController>();

  // GLOBAL CART
  final CartController cartController =
      Get.find<CartController>();

  // ADDRESS SERVICE
  final AddressService _addressService =
      AddressService();

  // FORM
  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController recipientNameController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController addressController =
      TextEditingController();

  final TextEditingController addressNoteController =
      TextEditingController();

  // SAVED ADDRESS
  final Rxn<AddressModel> selectedSavedAddress =
      Rxn<AddressModel>();

  final RxBool isLoadingSavedAddress =
      true.obs;

  final RxString savedAddressError =
      ''.obs;

  // LOCATION & MAP
  final Rxn<double> latitude =
      Rxn<double>();

  final Rxn<double> longitude =
      Rxn<double>();

  final RxBool isGettingLocation =
      false.obs;

  final RxBool isMapReady =
      false.obs;

  final MapController mapController =
      MapController();

  /// Posisi tengah Indonesia sebelum pelanggan mengambil GPS.
  /// Koordinat ini hanya untuk tampilan awal peta dan tidak
  /// disimpan sebagai lokasi pelanggan.
  static const LatLng defaultMapCenter =
      LatLng(
    -2.548926,
    118.0148634,
  );

  // INIT
  @override
  void onInit() {
    super.onInit();

    cartController.ensureCartListener();

    _fillUserData();

    loadPreferredAddress();
  }

  // USER DATA
  void _fillUserData() {
    final user =
        session.currentUser.value;

    if (user == null) {
      return;
    }

    final String name =
        user.name.trim();

    final String phone =
        user.phone.trim();

    if (name.isNotEmpty) {
      recipientNameController.text =
          name;
    }

    if (phone.isNotEmpty) {
      phoneController.text =
          phone;
    }
  }

  // LOAD SAVED ADDRESS
  Future<void> loadPreferredAddress() async {
    isLoadingSavedAddress.value = true;
    savedAddressError.value = '';

    try {
      final AddressModel? address =
          await _addressService
              .getPreferredAddress();

      if (address == null) {
        selectedSavedAddress.value =
            null;

        return;
      }

      applySavedAddress(
        address,
      );
    } on StateError catch (error) {
      debugPrint(
        'Load preferred address state error: '
        '${error.message}',
      );

      selectedSavedAddress.value =
          null;

      savedAddressError.value =
          'Alamat tersimpan belum berhasil dimuat.';
    } catch (error) {
      debugPrint(
        'Load preferred address error: $error',
      );

      selectedSavedAddress.value =
          null;

      savedAddressError.value =
          'Alamat tersimpan belum berhasil dimuat.';
    } finally {
      isLoadingSavedAddress.value =
          false;
    }
  }

  // APPLY SAVED ADDRESS
  void applySavedAddress(
    AddressModel address,
  ) {
    selectedSavedAddress.value =
        address;

    recipientNameController.text =
        address.recipientName;

    phoneController.text =
        address.phone;

    addressController.text =
        address.address;

    addressNoteController.text =
        address.addressNote;

    if (isValidCoordinate(
      address.latitude,
      address.longitude,
    )) {
      setLocation(
        latitudeValue:
            address.latitude,
        longitudeValue:
            address.longitude,
      );
    } else {
      clearLocation();
    }

    savedAddressError.value = '';
  }

  // OPEN SAVED ADDRESSES
  Future<void> openSavedAddresses({
    bool openCreate = false,
  }) async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    final dynamic result =
        await Get.toNamed(
      Routes.SAVED_ADDRESSES,
      arguments: <String, dynamic>{
        'selectionMode': true,
        'openCreate': openCreate,
      },
    );

    if (result is AddressModel) {
      applySavedAddress(
        result,
      );

      return;
    }

    await loadPreferredAddress();
  }

  // SAVED ADDRESS LABEL
  String get selectedAddressLabel {
    final AddressModel? address =
        selectedSavedAddress.value;

    if (address == null) {
      return 'Belum ada alamat tersimpan';
    }

    final String label =
        address.label.trim();

    if (label.isEmpty) {
      return 'Alamat Pengiriman';
    }

    return label;
  }

  // CART
  int get totalQuantity {
    return cartController.totalQuantity;
  }

  int get totalPrice {
    return cartController.totalPrice;
  }

  int get totalProducts {
    return cartController.totalProducts;
  }

  bool get cartIsEmpty {
    return cartController.cartItems.isEmpty;
  }

  // LOCATION
  bool get hasLocation {
    final double? latitudeValue =
        latitude.value;

    final double? longitudeValue =
        longitude.value;

    if (latitudeValue == null ||
        longitudeValue == null) {
      return false;
    }

    return isValidCoordinate(
      latitudeValue,
      longitudeValue,
    );
  }

  String get locationText {
    if (!hasLocation) {
      return 'Lokasi belum dipilih';
    }

    return '${latitude.value!.toStringAsFixed(6)}, '
        '${longitude.value!.toStringAsFixed(6)}';
  }

  LatLng get selectedMapPoint {
    if (!hasLocation) {
      return defaultMapCenter;
    }

    return LatLng(
      latitude.value!,
      longitude.value!,
    );
  }

  double get selectedMapZoom {
    return hasLocation ? 17 : 5;
  }

  bool isValidCoordinate(
    double latitudeValue,
    double longitudeValue,
  ) {
    final bool latitudeValid =
        latitudeValue >= -90 &&
            latitudeValue <= 90;

    final bool longitudeValid =
        longitudeValue >= -180 &&
            longitudeValue <= 180;

    final bool isZeroPoint =
        latitudeValue == 0 &&
            longitudeValue == 0;

    return latitudeValid &&
        longitudeValid &&
        !isZeroPoint;
  }

  // MAP
  void onMapReady() {
    isMapReady.value = true;

    if (!hasLocation) {
      return;
    }

    Future<void>.delayed(
      Duration.zero,
      moveMapToSelectedLocation,
    );
  }

  void moveMapToSelectedLocation() {
    if (!isMapReady.value ||
        !hasLocation) {
      return;
    }

    try {
      mapController.move(
        selectedMapPoint,
        17,
      );
    } catch (error) {
      debugPrint(
        'Map belum siap dipindahkan: $error',
      );
    }
  }

  void selectLocationFromMap(
    TapPosition tapPosition,
    LatLng point,
  ) {
    setLocation(
      latitudeValue:
          point.latitude,
      longitudeValue:
          point.longitude,
    );
  }

  Future<void> openLocationInMaps() async {
    if (!hasLocation) {
      _showLocationMessage(
        title: 'Lokasi Belum Dipilih',
        message:
            'Ambil lokasi GPS atau pilih titik pada peta terlebih dahulu.',
        isError: true,
      );

      return;
    }

    final Uri mapUri =
        Uri.https(
      'www.google.com',
      '/maps/search/',
      <String, String>{
        'api': '1',
        'query':
            '${latitude.value},${longitude.value}',
      },
    );

    await _launchExternalUrl(
      mapUri,
      errorMessage:
          'Lokasi belum berhasil dibuka di aplikasi peta.',
    );
  }

  Future<void> openOpenStreetMapCopyright() async {
    final Uri uri =
        Uri.parse(
      'https://www.openstreetmap.org/copyright',
    );

    await _launchExternalUrl(
      uri,
      errorMessage:
          'Informasi OpenStreetMap belum berhasil dibuka.',
    );
  }

  Future<void> _launchExternalUrl(
    Uri uri, {
    required String errorMessage,
  }) async {
    try {
      final bool opened =
          await launchUrl(
        uri,
        mode:
            LaunchMode.externalApplication,
      );

      if (!opened) {
        throw StateError(
          errorMessage,
        );
      }
    } catch (error) {
      debugPrint(
        'Gagal membuka URL $uri: $error',
      );

      _showLocationMessage(
        title:
            'Tautan Tidak Dapat Dibuka',
        message: errorMessage,
        isError: true,
      );
    }
  }

  // GET GPS
  Future<void> getCurrentLocation() async {
    if (isGettingLocation.value) {
      return;
    }

    isGettingLocation.value = true;

    try {
      final bool serviceEnabled =
          await Geolocator
              .isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.snackbar(
          'GPS Tidak Aktif',
          'Aktifkan lokasi/GPS pada perangkat terlebih dahulu.',
          snackPosition:
              SnackPosition.TOP,
          margin:
              const EdgeInsets.all(
            16,
          ),
          backgroundColor:
              const Color(
            0xFFFFE2E2,
          ),
          colorText:
              const Color(
            0xFF554652,
          ),
          duration:
              const Duration(
            seconds: 4,
          ),
          mainButton:
              TextButton(
            onPressed: () async {
              await Geolocator
                  .openLocationSettings();
            },
            child:
                const Text(
              'BUKA',
              style:
                  TextStyle(
                color:
                    Color(
                  0xFF9678A8,
                ),
                fontWeight:
                    FontWeight
                        .w900,
              ),
            ),
          ),
        );

        return;
      }

      LocationPermission permission =
          await Geolocator
              .checkPermission();

      if (permission ==
          LocationPermission.denied) {
        permission =
            await Geolocator
                .requestPermission();
      }

      if (permission ==
          LocationPermission.denied) {
        _showLocationMessage(
          title:
              'Izin Lokasi Ditolak',
          message:
              'Izin lokasi diperlukan untuk menentukan titik pengiriman.',
          isError: true,
        );

        return;
      }

      if (permission ==
          LocationPermission
              .deniedForever) {
        Get.snackbar(
          'Izin Lokasi Dinonaktifkan',
          'Aktifkan izin lokasi BuketKu melalui pengaturan aplikasi.',
          snackPosition:
              SnackPosition.TOP,
          margin:
              const EdgeInsets.all(
            16,
          ),
          backgroundColor:
              const Color(
            0xFFFFE2E2,
          ),
          colorText:
              const Color(
            0xFF554652,
          ),
          duration:
              const Duration(
            seconds: 5,
          ),
          mainButton:
              TextButton(
            onPressed: () async {
              await Geolocator
                  .openAppSettings();
            },
            child:
                const Text(
              'PENGATURAN',
              style:
                  TextStyle(
                color:
                    Color(
                  0xFF9678A8,
                ),
                fontWeight:
                    FontWeight
                        .w900,
              ),
            ),
          ),
        );

        return;
      }

      const LocationSettings settings =
          LocationSettings(
        accuracy:
            LocationAccuracy.high,
        distanceFilter: 0,
      );

      final Position position =
          await Geolocator
              .getCurrentPosition(
        locationSettings: settings,
      );

      setLocation(
        latitudeValue:
            position.latitude,
        longitudeValue:
            position.longitude,
      );

      _showLocationMessage(
        title: 'Lokasi Berhasil',
        message:
            'Titik lokasi pengiriman berhasil diambil.',
        isError: false,
      );
    } catch (error) {
      debugPrint(
        'Gagal mengambil GPS: $error',
      );

      _showLocationMessage(
        title:
            'Gagal Mengambil Lokasi',
        message:
            'Lokasi perangkat belum berhasil diperoleh. Silakan coba kembali.',
        isError: true,
      );
    } finally {
      isGettingLocation.value =
          false;
    }
  }

  void setLocation({
    required double latitudeValue,
    required double longitudeValue,
  }) {
    if (!isValidCoordinate(
      latitudeValue,
      longitudeValue,
    )) {
      _showLocationMessage(
        title:
            'Koordinat Tidak Valid',
        message:
            'Titik lokasi yang dipilih tidak dapat digunakan.',
        isError: true,
      );

      return;
    }

    latitude.value =
        latitudeValue;

    longitude.value =
        longitudeValue;

    if (isMapReady.value) {
      Future<void>.delayed(
        Duration.zero,
        moveMapToSelectedLocation,
      );
    }
  }

  void clearLocation() {
    latitude.value = null;
    longitude.value = null;

    if (!isMapReady.value) {
      return;
    }

    Future<void>.delayed(
      Duration.zero,
      () {
        try {
          mapController.move(
            defaultMapCenter,
            5,
          );
        } catch (error) {
          debugPrint(
            'Map belum siap dikembalikan: $error',
          );
        }
      },
    );
  }

  void _showLocationMessage({
    required String title,
    required String message,
    required bool isError,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition:
          SnackPosition.TOP,
      margin:
          const EdgeInsets.all(
        16,
      ),
      backgroundColor: isError
          ? const Color(
              0xFFFFE2E2,
            )
          : const Color(
              0xFFFBEFEF,
            ),
      colorText:
          const Color(
        0xFF554652,
      ),
      icon: Icon(
        isError
            ? Icons
                .error_outline_rounded
            : Icons
                .location_on_rounded,
        color: isError
            ? const Color(
                0xFFB85C70,
              )
            : const Color(
                0xFF9678A8,
              ),
      ),
    );
  }

  // VALIDATORS
  String? validateRecipientName(
    String? value,
  ) {
    final String name =
        value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama penerima wajib diisi.';
    }

    if (name.length < 3) {
      return 'Nama penerima terlalu pendek.';
    }

    return null;
  }

  String? validatePhone(
    String? value,
  ) {
    final String phone =
        value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Nomor HP wajib diisi.';
    }

    final String numbersOnly =
        phone.replaceAll(
      RegExp(
        r'[^0-9]',
      ),
      '',
    );

    if (numbersOnly.length < 9) {
      return 'Nomor HP tidak valid.';
    }

    if (numbersOnly.length > 15) {
      return 'Nomor HP terlalu panjang.';
    }

    return null;
  }

  String? validateAddress(
    String? value,
  ) {
    final String address =
        value?.trim() ?? '';

    if (address.isEmpty) {
      return 'Alamat lengkap wajib diisi.';
    }

    if (address.length < 10) {
      return 'Masukkan alamat yang lebih lengkap.';
    }

    return null;
  }

  // VALIDATE CHECKOUT
  bool validateCheckout() {
    if (cartController.cartItems.isEmpty) {
      Get.snackbar(
        'Keranjang Kosong',
        'Tidak ada produk yang dapat diproses.',
        snackPosition:
            SnackPosition.TOP,
        margin:
            const EdgeInsets.all(
          16,
        ),
      );

      return false;
    }

    final bool formValid =
        formKey.currentState
                ?.validate() ??
            false;

    if (!formValid) {
      return false;
    }

    if (!hasLocation) {
      _showLocationMessage(
        title:
            'Lokasi Belum Dipilih',
        message:
            'Tambahkan titik lokasi pengiriman terlebih dahulu.',
        isError: true,
      );

      return false;
    }

    return true;
  }

  // BUILD CHECKOUT
  CheckoutModel? buildCheckoutData() {
    if (!validateCheckout()) {
      return null;
    }

    return CheckoutModel(
      recipientName:
          recipientNameController
              .text
              .trim(),
      phone:
          phoneController
              .text
              .trim(),
      address:
          addressController
              .text
              .trim(),
      addressNote:
          addressNoteController
              .text
              .trim(),
      latitude: latitude.value,
      longitude: longitude.value,
      items: List.unmodifiable(
        cartController.cartItems,
      ),
      totalQuantity:
          cartController.totalQuantity,
      totalPrice:
          cartController.totalPrice,
    );
  }

  // PAYMENT
  void continueToPayment() {
    final CheckoutModel?
        checkoutData =
        buildCheckoutData();

    if (checkoutData == null) {
      return;
    }

    Get.toNamed(
      Routes.PAYMENT,
      arguments: checkoutData,
    );
  }

  // FORMAT RUPIAH
  String formatRupiah(
    int value,
  ) {
    final String formatted =
        value
            .toString()
            .replaceAllMapped(
      RegExp(
        r'(\d)(?=(\d{3})+(?!\d))',
      ),
      (
        Match match,
      ) {
        return '${match[1]}.';
      },
    );

    return 'Rp$formatted';
  }

  // DISPOSE
  @override
  void onClose() {
    recipientNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    addressNoteController.dispose();
    mapController.dispose();

    super.onClose();
  }
}