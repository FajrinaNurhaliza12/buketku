import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../../controllers/session_controller.dart';
import '../../../models/address_model.dart';
import '../../../services/address_service.dart';

class SavedAddressesController
    extends GetxController {
  final AddressService _addressService =
      AddressService();

  final SessionController session =
      Get.find<SessionController>();

  // DATA
  final RxList<AddressModel> addresses =
      <AddressModel>[].obs;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  final RxString processingAddressId =
      ''.obs;

  StreamSubscription<List<AddressModel>>?
      _addressSubscription;

  // MODE
  bool selectionMode = false;

  bool _openCreateRequested = false;
  bool _openCreateConsumed = false;

  // FORM
  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController
      labelController =
      TextEditingController();

  final TextEditingController
      recipientNameController =
      TextEditingController();

  final TextEditingController
      phoneController =
      TextEditingController();

  final TextEditingController
      addressController =
      TextEditingController();

  final TextEditingController
      addressNoteController =
      TextEditingController();

  final Rxn<AddressModel> editingAddress =
      Rxn<AddressModel>();

  final Rxn<double> latitude =
      Rxn<double>();

  final Rxn<double> longitude =
      Rxn<double>();

  final RxBool formIsDefault = false.obs;

  final RxBool isGettingLocation =
      false.obs;

  final RxBool isSaving = false.obs;

  // INIT
  @override
  void onInit() {
    super.onInit();

    final dynamic arguments =
        Get.arguments;

    if (arguments is Map) {
      selectionMode =
          arguments['selectionMode'] ==
              true;

      _openCreateRequested =
          arguments['openCreate'] ==
              true;
    }

    listenAddresses();
  }

  bool consumeOpenCreateRequest() {
    if (!_openCreateRequested ||
        _openCreateConsumed) {
      return false;
    }

    _openCreateConsumed = true;

    return true;
  }

  // LISTEN ADDRESS
  void listenAddresses() {
    _addressSubscription?.cancel();

    isLoading.value = true;
    errorMessage.value = '';

    try {
      _addressSubscription =
          _addressService
              .watchAddresses()
              .listen(
        (
          List<AddressModel> data,
        ) {
          addresses.assignAll(
            data,
          );

          isLoading.value = false;
        },
        onError: (
          Object error,
        ) {
          debugPrint(
            'Address stream error: $error',
          );

          errorMessage.value =
              'Alamat belum berhasil dimuat.';

          isLoading.value = false;
        },
      );
    } catch (error) {
      debugPrint(
        'Listen address error: $error',
      );

      errorMessage.value =
          'Sesi pengguna tidak ditemukan.';

      isLoading.value = false;
    }
  }

  Future<void> refreshAddresses() async {
    listenAddresses();

    await Future<void>.delayed(
      const Duration(
        milliseconds: 400,
      ),
    );
  }

  // PREPARE CREATE
  void prepareCreateForm() {
    editingAddress.value = null;

    labelController.text =
        'Rumah';

    recipientNameController.clear();
    phoneController.clear();
    addressController.clear();
    addressNoteController.clear();

    final user =
        session.currentUser.value;

    if (user != null) {
      recipientNameController.text =
          user.name.trim();

      phoneController.text =
          user.phone.trim();
    }

    latitude.value = null;
    longitude.value = null;

    formIsDefault.value =
        addresses.isEmpty;
  }

  // PREPARE EDIT
  void prepareEditForm(
    AddressModel address,
  ) {
    editingAddress.value =
        address;

    labelController.text =
        address.label;

    recipientNameController.text =
        address.recipientName;

    phoneController.text =
        address.phone;

    addressController.text =
        address.address;

    addressNoteController.text =
        address.addressNote;

    latitude.value =
        address.latitude;

    longitude.value =
        address.longitude;

    formIsDefault.value =
        address.isDefault;
  }

  bool get isEditing {
    return editingAddress.value != null;
  }

  String get formTitle {
    return isEditing
        ? 'Edit Alamat'
        : 'Tambah Alamat';
  }

  String get saveButtonLabel {
    return isEditing
        ? 'Simpan Perubahan'
        : 'Simpan Alamat';
  }

  bool get hasLocation {
    return latitude.value != null &&
        longitude.value != null;
  }

  // GPS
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
        _showError(
          'GPS Tidak Aktif',
          'Aktifkan GPS perangkat terlebih dahulu.',
        );

        await Geolocator
            .openLocationSettings();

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
        _showError(
          'Izin Lokasi Ditolak',
          'Izin lokasi diperlukan untuk menyimpan alamat.',
        );

        return;
      }

      if (permission ==
          LocationPermission
              .deniedForever) {
        _showError(
          'Izin Lokasi Dinonaktifkan',
          'Aktifkan izin lokasi BuketKu melalui pengaturan aplikasi.',
        );

        await Geolocator
            .openAppSettings();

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

      latitude.value =
          position.latitude;

      longitude.value =
          position.longitude;
    } catch (error) {
      debugPrint(
        'Address GPS error: $error',
      );

      _showError(
        'Lokasi Gagal Diambil',
        'Titik lokasi belum berhasil diperoleh.',
      );
    } finally {
      isGettingLocation.value = false;
    }
  }

  // VALIDATION
  String? validateLabel(
    String? value,
  ) {
    final String label =
        value?.trim() ?? '';

    if (label.isEmpty) {
      return 'Label alamat wajib diisi';
    }

    return null;
  }

  String? validateName(
    String? value,
  ) {
    final String name =
        value?.trim() ?? '';

    if (name.length < 3) {
      return 'Nama penerima minimal 3 karakter';
    }

    return null;
  }

  String? validatePhone(
    String? value,
  ) {
    final String phone =
        (value ?? '').replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (phone.length < 9 ||
        phone.length > 15) {
      return 'Nomor telepon tidak valid';
    }

    return null;
  }

  String? validateAddress(
    String? value,
  ) {
    final String address =
        value?.trim() ?? '';

    if (address.length < 10) {
      return 'Alamat harus lebih lengkap';
    }

    return null;
  }

  // SAVE
  Future<bool> saveAddress() async {
    FocusManager.instance.primaryFocus
        ?.unfocus();

    if (isSaving.value) {
      return false;
    }

    final bool valid =
        formKey.currentState
                ?.validate() ??
            false;

    if (!valid) {
      return false;
    }

    if (!hasLocation) {
      _showError(
        'Lokasi Belum Dipilih',
        'Ambil titik GPS alamat terlebih dahulu.',
      );

      return false;
    }

    isSaving.value = true;

    try {
      final AddressModel? current =
          editingAddress.value;

      if (current == null) {
        await _addressService
            .createAddress(
          label:
              labelController.text,
          recipientName:
              recipientNameController
                  .text,
          phone:
              phoneController.text,
          address:
              addressController.text,
          addressNote:
              addressNoteController
                  .text,
          latitude:
              latitude.value!,
          longitude:
              longitude.value!,
          isDefault:
              formIsDefault.value,
        );
      } else {
        await _addressService
            .updateAddress(
          addressId: current.id,
          label:
              labelController.text,
          recipientName:
              recipientNameController
                  .text,
          phone:
              phoneController.text,
          address:
              addressController.text,
          addressNote:
              addressNoteController
                  .text,
          latitude:
              latitude.value!,
          longitude:
              longitude.value!,
          isDefault:
              formIsDefault.value,
        );
      }

      return true;
    } on StateError catch (error) {
      _showError(
        'Alamat Gagal Disimpan',
        error.message,
      );

      return false;
    } catch (error) {
      debugPrint(
        'Save address error: $error',
      );

      _showError(
        'Alamat Gagal Disimpan',
        'Terjadi kesalahan saat menyimpan alamat.',
      );

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // SELECT
  void selectAddress(
    AddressModel address,
  ) {
    if (selectionMode) {
      Get.back<AddressModel>(
        result: address,
      );

      return;
    }

    if (!address.isDefault) {
      setDefaultAddress(
        address,
      );
    }
  }

  // DEFAULT
  Future<void> setDefaultAddress(
    AddressModel address,
  ) async {
    if (processingAddressId
        .value.isNotEmpty) {
      return;
    }

    processingAddressId.value =
        address.id;

    try {
      await _addressService
          .setDefaultAddress(
        address.id,
      );
    } catch (error) {
      debugPrint(
        'Set default address error: $error',
      );

      _showError(
        'Alamat Utama Gagal Diubah',
        'Silakan coba kembali.',
      );
    } finally {
      processingAddressId.value =
          '';
    }
  }

  // DELETE
  Future<void> confirmDelete(
    AddressModel address,
  ) async {
    final bool? confirmed =
        await Get.dialog<bool>(
      AlertDialog(
        backgroundColor:
            const Color(0xFFFBEFEF),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            24,
          ),
        ),
        title: const Text(
          'Hapus Alamat?',
          style: TextStyle(
            color: Color(
              0xFF554652,
            ),
            fontWeight:
                FontWeight.w900,
          ),
        ),
        content: Text(
          'Alamat ${address.label} akan dihapus.',
          style: const TextStyle(
            color: Color(
              0xFF806F7A,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(
                result: false,
              );
            },
            child: const Text(
              'Batal',
            ),
          ),
          FilledButton(
            onPressed: () {
              Get.back(
                result: true,
              );
            },
            style:
                FilledButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFFB85C70,
              ),
            ),
            child: const Text(
              'Hapus',
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    processingAddressId.value =
        address.id;

    try {
      await _addressService
          .deleteAddress(
        address,
      );
    } catch (error) {
      debugPrint(
        'Delete address error: $error',
      );

      _showError(
        'Alamat Gagal Dihapus',
        'Silakan coba kembali.',
      );
    } finally {
      processingAddressId.value =
          '';
    }
  }

  void _showError(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition:
          SnackPosition.TOP,
      margin: const EdgeInsets.all(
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
    );
  }

  @override
  void onClose() {
    _addressSubscription?.cancel();

    labelController.dispose();
    recipientNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    addressNoteController.dispose();

    super.onClose();
  }
}