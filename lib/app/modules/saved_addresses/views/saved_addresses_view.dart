import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/address_model.dart';
import '../controllers/saved_addresses_controller.dart';

class SavedAddressesView
    extends GetView<SavedAddressesController> {
  const SavedAddressesView({
    super.key,
  });

  static const Color background =
      Color(0xFFFBEFEF);

  static const Color lightPink =
      Color(0xFFFFE2E2);

  static const Color rosePink =
      Color(0xFFF5CBCB);

  static const Color softPurple =
      Color(0xFFC5B3D3);

  static const Color primary =
      Color(0xFF9678A8);

  static const Color darkText =
      Color(0xFF554652);

  static const Color softText =
      Color(0xFF806F7A);

  @override
  Widget build(
    BuildContext context,
  ) {
    if (controller
        .consumeOpenCreateRequest()) {
      WidgetsBinding.instance
          .addPostFrameCallback(
        (_) {
          _openCreateForm();
        },
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor:
            Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Get.back<void>();
          },
          icon: const Icon(
            Icons
                .arrow_back_ios_new_rounded,
            color: primary,
          ),
        ),
        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Alamat Tersimpan',
              style: TextStyle(
                color: darkText,
                fontSize: 19,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
            Text(
              'Pilih alamat pengiriman',
              style: TextStyle(
                color: softText,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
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
          'Tambah Alamat',
          style: TextStyle(
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),
      body: Obx(
        () {
          if (controller.isLoading.value) {
            return const Center(
              child:
                  CircularProgressIndicator(
                color: primary,
              ),
            );
          }

          if (controller
              .errorMessage
              .value
              .isNotEmpty) {
            return _buildError();
          }

          if (controller
              .addresses.isEmpty) {
            return _buildEmpty();
          }

          final List<AddressModel>
              addresses =
              controller.addresses
                  .toList();

          return RefreshIndicator(
            color: primary,
            onRefresh:
                controller.refreshAddresses,
            child: ListView.separated(
              physics:
                  const AlwaysScrollableScrollPhysics(
                parent:
                    BouncingScrollPhysics(),
              ),
              padding:
                  const EdgeInsets.fromLTRB(
                18,
                12,
                18,
                110,
              ),
              itemCount:
                  addresses.length,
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
                return _buildAddressCard(
                  addresses[index],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddressCard(
    AddressModel address,
  ) {
    return Obx(
      () {
        final bool processing =
            controller
                    .processingAddressId
                    .value ==
                address.id;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: processing
                ? null
                : () {
                    controller
                        .selectAddress(
                      address,
                    );
                  },
            borderRadius:
                BorderRadius.circular(
              22,
            ),
            child: Container(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              decoration: BoxDecoration(
                color:
                    Colors.white.withValues(
                  alpha: 0.88,
                ),
                borderRadius:
                    BorderRadius.circular(
                  22,
                ),
                border: Border.all(
                  color: address.isDefault
                      ? primary
                      : softPurple
                          .withValues(
                          alpha: 0.35,
                        ),
                  width:
                      address.isDefault
                          ? 1.4
                          : 1,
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
                        width: 43,
                        height: 43,
                        decoration:
                            BoxDecoration(
                          color:
                              lightPink,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            14,
                          ),
                        ),
                        child: const Icon(
                          Icons
                              .location_on_rounded,
                          color: primary,
                        ),
                      ),

                      const SizedBox(
                        width: 11,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    address
                                        .label,
                                    overflow:
                                        TextOverflow
                                            .ellipsis,
                                    style:
                                        const TextStyle(
                                      color:
                                          darkText,
                                      fontSize:
                                          14,
                                      fontWeight:
                                          FontWeight
                                              .w900,
                                    ),
                                  ),
                                ),

                                if (address
                                    .isDefault) ...[
                                  const SizedBox(
                                    width: 7,
                                  ),
                                  Container(
                                    padding:
                                        const EdgeInsets
                                            .symmetric(
                                      horizontal:
                                          8,
                                      vertical:
                                          4,
                                    ),
                                    decoration:
                                        BoxDecoration(
                                      color:
                                          softPurple
                                              .withValues(
                                        alpha:
                                            0.35,
                                      ),
                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                        20,
                                      ),
                                    ),
                                    child:
                                        const Text(
                                      'Utama',
                                      style:
                                          TextStyle(
                                        color:
                                            primary,
                                        fontSize:
                                            8.5,
                                        fontWeight:
                                            FontWeight
                                                .w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            const SizedBox(
                              height: 3,
                            ),

                            Text(
                              '${address.recipientName} • ${address.phone}',
                              style:
                                  const TextStyle(
                                color:
                                    softText,
                                fontSize:
                                    10,
                              ),
                            ),
                          ],
                        ),
                      ),

                      PopupMenuButton<
                          String>(
                        color: background,
                        onSelected: (
                          String value,
                        ) {
                          if (value ==
                              'edit') {
                            _openEditForm(
                              address,
                            );
                          }

                          if (value ==
                              'delete') {
                            controller
                                .confirmDelete(
                              address,
                            );
                          }
                        },
                        itemBuilder: (
                          BuildContext
                              context,
                        ) {
                          return const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text(
                                'Edit Alamat',
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Hapus Alamat',
                              ),
                            ),
                          ];
                        },
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 13,
                  ),

                  Text(
                    address.address,
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 11.5,
                      height: 1.5,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),

                  if (address.addressNote
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(
                      height: 6,
                    ),
                    Text(
                      'Patokan: ${address.addressNote}',
                      style:
                          const TextStyle(
                        color: softText,
                        fontSize: 10,
                      ),
                    ),
                  ],

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    '${address.latitude.toStringAsFixed(6)}, '
                    '${address.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                      color: softText,
                      fontSize: 9.5,
                    ),
                  ),

                  if (!address.isDefault &&
                      !controller
                          .selectionMode) ...[
                    const SizedBox(
                      height: 12,
                    ),
                    OutlinedButton(
                      onPressed: processing
                          ? null
                          : () {
                              controller
                                  .setDefaultAddress(
                                address,
                              );
                            },
                      style:
                          OutlinedButton.styleFrom(
                        foregroundColor:
                            primary,
                        side:
                            const BorderSide(
                          color:
                              softPurple,
                        ),
                      ),
                      child: const Text(
                        'Jadikan Alamat Utama',
                      ),
                    ),
                  ],

                  if (controller
                      .selectionMode) ...[
                    const SizedBox(
                      height: 12,
                    ),
                    SizedBox(
                      width:
                          double.infinity,
                      child: FilledButton(
                        onPressed:
                            processing
                                ? null
                                : () {
                                    controller
                                        .selectAddress(
                                      address,
                                    );
                                  },
                        style:
                            FilledButton
                                .styleFrom(
                          backgroundColor:
                              primary,
                        ),
                        child:
                            const Text(
                          'Gunakan Alamat Ini',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return RefreshIndicator(
      color: primary,
      onRefresh:
          controller.refreshAddresses,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          30,
          100,
          30,
          110,
        ),
        children: const [
          Icon(
            Icons
                .location_off_outlined,
            color: primary,
            size: 70,
          ),
          SizedBox(
            height: 18,
          ),
          Text(
            'Belum Ada Alamat',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 18,
              fontWeight:
                  FontWeight.w900,
            ),
          ),
          SizedBox(
            height: 7,
          ),
          Text(
            'Tekan tombol Tambah Alamat untuk menyimpan alamat pengiriman.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: softText,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return RefreshIndicator(
      color: primary,
      onRefresh:
          controller.refreshAddresses,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          30,
          100,
          30,
          110,
        ),
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: primary,
            size: 65,
          ),
          const SizedBox(
            height: 18,
          ),
          Text(
            controller
                .errorMessage.value,
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              color: softText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _openCreateForm() {
    controller.prepareCreateForm();

    _showForm();
  }

  void _openEditForm(
    AddressModel address,
  ) {
    controller.prepareEditForm(
      address,
    );

    _showForm();
  }

  void _showForm() {
    Get.bottomSheet<void>(
      const _AddressFormSheet(),
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent,
    );
  }
}

class _AddressFormSheet
    extends GetView<
        SavedAddressesController> {
  const _AddressFormSheet();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context)
                    .height *
                0.93,
      ),
      decoration: const BoxDecoration(
        color:
            SavedAddressesView.background,
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(
            30,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Obx(
          () {
            return Form(
              key: controller.formKey,
              child: ListView(
                padding:
                    EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.viewInsetsOf(
                        context,
                      ).bottom +
                      25,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration:
                          BoxDecoration(
                        color:
                            SavedAddressesView
                                .softPurple,
                        borderRadius:
                            BorderRadius
                                .circular(
                          20,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 17,
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller
                              .formTitle,
                          style:
                              const TextStyle(
                            color:
                                SavedAddressesView
                                    .darkText,
                            fontSize:
                                20,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed:
                            controller
                                    .isSaving
                                    .value
                                ? null
                                : () {
                                    Get.back<
                                        void>();
                                  },
                        icon: const Icon(
                          Icons
                              .close_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  TextFormField(
                    controller:
                        controller
                            .labelController,
                    validator:
                        controller
                            .validateLabel,
                    decoration:
                        _decoration(
                      'Label Alamat',
                      Icons
                          .bookmark_outline,
                    ),
                  ),

                  const SizedBox(
                    height: 13,
                  ),

                  TextFormField(
                    controller:
                        controller
                            .recipientNameController,
                    validator:
                        controller
                            .validateName,
                    decoration:
                        _decoration(
                      'Nama Penerima',
                      Icons
                          .person_outline,
                    ),
                  ),

                  const SizedBox(
                    height: 13,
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
                    decoration:
                        _decoration(
                      'Nomor Telepon',
                      Icons
                          .phone_outlined,
                    ),
                  ),

                  const SizedBox(
                    height: 13,
                  ),

                  TextFormField(
                    controller:
                        controller
                            .addressController,
                    validator:
                        controller
                            .validateAddress,
                    minLines: 3,
                    maxLines: 5,
                    decoration:
                        _decoration(
                      'Alamat Lengkap',
                      Icons
                          .home_outlined,
                    ),
                  ),

                  const SizedBox(
                    height: 13,
                  ),

                  TextFormField(
                    controller:
                        controller
                            .addressNoteController,
                    minLines: 2,
                    maxLines: 3,
                    decoration:
                        _decoration(
                      'Patokan Alamat',
                      Icons
                          .signpost_outlined,
                    ),
                  ),

                  const SizedBox(
                    height: 15,
                  ),

                  Container(
                    padding:
                        const EdgeInsets
                            .all(
                      14,
                    ),
                    decoration:
                        BoxDecoration(
                      color: Colors.white
                          .withValues(
                        alpha: 0.82,
                      ),
                      borderRadius:
                          BorderRadius
                              .circular(
                        18,
                      ),
                      border:
                          Border.all(
                        color:
                            SavedAddressesView
                                .softPurple,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const Text(
                          'Titik Lokasi',
                          style:
                              TextStyle(
                            color:
                                SavedAddressesView
                                    .darkText,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                        const SizedBox(
                          height: 7,
                        ),
                        Text(
                          controller
                                  .hasLocation
                              ? '${controller.latitude.value!.toStringAsFixed(6)}, '
                                  '${controller.longitude.value!.toStringAsFixed(6)}'
                              : 'Lokasi belum diambil',
                          style:
                              const TextStyle(
                            color:
                                SavedAddressesView
                                    .softText,
                            fontSize:
                                11,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          width:
                              double.infinity,
                          child:
                              OutlinedButton
                                  .icon(
                            onPressed:
                                controller
                                        .isGettingLocation
                                        .value
                                    ? null
                                    : controller
                                        .getCurrentLocation,
                            icon: controller
                                    .isGettingLocation
                                    .value
                                ? const SizedBox(
                                    width:
                                        17,
                                    height:
                                        17,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth:
                                          2,
                                    ),
                                  )
                                : const Icon(
                                    Icons
                                        .my_location_rounded,
                                  ),
                            label: Text(
                              controller
                                      .hasLocation
                                  ? 'Perbarui Lokasi'
                                  : 'Ambil Lokasi GPS',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  SwitchListTile(
                    contentPadding:
                        EdgeInsets.zero,
                    title: const Text(
                      'Jadikan alamat utama',
                      style: TextStyle(
                        color:
                            SavedAddressesView
                                .darkText,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                    value: controller
                        .formIsDefault
                        .value,
                    activeThumbColor:
                        SavedAddressesView
                            .primary,
                    onChanged:
                        controller
                                .isSaving
                                .value
                            ? null
                            : (
                                bool value,
                              ) {
                                controller
                                        .formIsDefault
                                        .value =
                                    value;
                              },
                  ),

                  const SizedBox(
                    height: 17,
                  ),

                  FilledButton(
                    onPressed:
                        controller
                                .isSaving
                                .value
                            ? null
                            : () async {
                                final bool
                                    success =
                                    await controller
                                        .saveAddress();

                                if (success &&
                                    Get.isBottomSheetOpen ==
                                        true) {
                                  Get.back<
                                      void>();
                                }
                              },
                    style:
                        FilledButton
                            .styleFrom(
                      backgroundColor:
                          SavedAddressesView
                              .primary,
                      padding:
                          const EdgeInsets
                              .symmetric(
                        vertical: 16,
                      ),
                    ),
                    child: controller
                            .isSaving.value
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child:
                                CircularProgressIndicator(
                              color:
                                  Colors.white,
                              strokeWidth:
                                  2,
                            ),
                          )
                        : Text(
                            controller
                                .saveButtonLabel,
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color:
            SavedAddressesView.primary,
      ),
      filled: true,
      fillColor:
          Colors.white.withValues(
        alpha: 0.82,
      ),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          17,
        ),
        borderSide: BorderSide.none,
      ),
      enabledBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          17,
        ),
        borderSide:
            const BorderSide(
          color:
              SavedAddressesView
                  .softPurple,
        ),
      ),
    );
  }
}