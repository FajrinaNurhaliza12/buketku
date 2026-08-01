import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/user_model.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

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
  Widget build(BuildContext context) {
    return Obx(
      () {
        final UserModel? user =
            controller
                .session
                .currentUser
                .value;

        final bool guest =
            controller
                .session
                .isGuest
                .value;

        if (user == null || guest) {
          return const SizedBox.shrink();
        }

        return Scaffold(
          backgroundColor:
              backgroundColor,

          body: Stack(
            children: [
              // BACKGROUND DECORATION
              Positioned(
                top: -100,
                right: -70,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration:
                      BoxDecoration(
                    shape:
                        BoxShape.circle,
                    color: softPurple
                        .withValues(
                      alpha: 0.26,
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 370,
                left: -80,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration:
                      BoxDecoration(
                    shape:
                        BoxShape.circle,
                    color: rosePink
                        .withValues(
                      alpha: 0.27,
                    ),
                  ),
                ),
              ),

              // CONTENT
              SafeArea(
                bottom: false,
                child: CustomScrollView(
                  physics:
                      const BouncingScrollPhysics(),
                  slivers: [
                    // HEADER
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          20,
                          18,
                          20,
                          0,
                        ),
                        child:
                            _buildHeader(),
                      ),
                    ),

                    // PROFILE CARD
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          20,
                          22,
                          20,
                          0,
                        ),
                        child:
                            _buildProfileCard(),
                      ),
                    ),

                    // EDIT PROFILE
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          20,
                          24,
                          20,
                          0,
                        ),
                        child:
                            _buildEditProfileButton(),
                      ),
                    ),

                    // INFORMASI AKUN TITLE
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            EdgeInsets
                                .fromLTRB(
                          20,
                          29,
                          20,
                          0,
                        ),
                        child: Text(
                          'Informasi Akun',
                          style:
                              TextStyle(
                            color:
                                darkText,
                            fontSize:
                                18,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            EdgeInsets
                                .fromLTRB(
                          20,
                          4,
                          20,
                          14,
                        ),
                        child: Text(
                          'Data akun tersimpan di Firebase.',
                          style:
                              TextStyle(
                            color:
                                secondaryText,
                            fontSize:
                                11.5,
                          ),
                        ),
                      ),
                    ),

                    // INFORMASI AKUN
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal:
                              20,
                        ),
                        child:
                            _buildAccountInformation(),
                      ),
                    ),

                    // KEAMANAN TITLE
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            EdgeInsets
                                .fromLTRB(
                          20,
                          29,
                          20,
                          14,
                        ),
                        child: Text(
                          'Akun & Keamanan',
                          style:
                              TextStyle(
                            color:
                                darkText,
                            fontSize:
                                18,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                      ),
                    ),

                    // KEAMANAN
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal:
                              20,
                        ),
                        child:
                            _buildAccountSecurity(),
                      ),
                    ),

                    // LOGOUT
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          20,
                          25,
                          20,
                          14,
                        ),
                        child:
                            _buildLogoutButton(),
                      ),
                    ),

                    // DELETE ACCOUNT
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          20,
                          0,
                          20,
                          120,
                        ),
                        child:
                            _buildDeleteAccountButton(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // NAVBAR KHUSUS PROFILE
          bottomNavigationBar:
              _buildProfileBottomNavigation(),
        );
      },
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
            gradient:
                const LinearGradient(
              colors: [
                lightPink,
                rosePink,
                softPurple,
              ],
              begin:
                  Alignment.topLeft,
              end:
                  Alignment.bottomRight,
            ),
            borderRadius:
                BorderRadius.circular(
              17,
            ),
          ),
          child: const Icon(
            Icons.person_rounded,
            color: primaryColor,
            size: 27,
          ),
        ),

        const SizedBox(width: 12),

        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Profil Saya',
                style: TextStyle(
                  color: darkText,
                  fontSize: 23,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),

              SizedBox(height: 2),

              Text(
                'Kelola identitas dan keamanan akun',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: lightPink.withValues(
              alpha: 0.70,
            ),
            borderRadius:
                BorderRadius.circular(
              30,
            ),
          ),
          child: Text(
            controller.roleLabel,
            style: const TextStyle(
              color: primaryColor,
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // PROFILE CARD
  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        22,
      ),
      decoration: BoxDecoration(
        gradient:
            const LinearGradient(
          colors: [
            rosePink,
            lightPink,
            softPurple,
          ],
          stops: [
            0,
            0.52,
            1,
          ],
          begin: Alignment.topLeft,
          end:
              Alignment.bottomRight,
        ),
        borderRadius:
            BorderRadius.circular(
          32,
        ),
        boxShadow: [
          BoxShadow(
            color:
                primaryColor.withValues(
              alpha: 0.17,
            ),
            blurRadius: 28,
            offset:
                const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -45,
            child: Container(
              width: 145,
              height: 145,
              decoration:
                  BoxDecoration(
                shape:
                    BoxShape.circle,
                color: Colors.white
                    .withValues(
                  alpha: 0.20,
                ),
              ),
            ),
          ),

          Row(
            children: [
              _buildAvatar(),

              const SizedBox(
                width: 17,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    const Text(
                      'Selamat datang,',
                      style:
                          TextStyle(
                        color:
                            secondaryText,
                        fontSize:
                            11.5,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      controller
                          .displayName,
                      maxLines: 2,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        color:
                            darkText,
                        fontSize:
                            21,
                        fontWeight:
                            FontWeight
                                .w900,
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    Text(
                      controller.email,
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        color:
                            secondaryText,
                        fontSize:
                            11.5,
                      ),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal:
                            11,
                        vertical: 7,
                      ),
                      decoration:
                          BoxDecoration(
                        color: Colors
                            .white
                            .withValues(
                          alpha:
                              0.46,
                        ),
                        borderRadius:
                            BorderRadius
                                .circular(
                          30,
                        ),
                      ),
                      child: Row(
                        mainAxisSize:
                            MainAxisSize
                                .min,
                        children: [
                          Icon(
                            controller
                                    .isGoogleUser
                                ? Icons
                                    .g_mobiledata_rounded
                                : Icons
                                    .lock_outline_rounded,
                            color:
                                primaryColor,
                            size: 17,
                          ),

                          const SizedBox(
                            width: 5,
                          ),

                          Text(
                            controller
                                .providerLabel,
                            style:
                                const TextStyle(
                              color:
                                  darkText,
                              fontSize:
                                  10,
                              fontWeight:
                                  FontWeight
                                      .w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // AVATAR
  Widget _buildAvatar() {
    final String photoUrl =
        controller.photoUrl;

    return Container(
      width: 88,
      height: 88,
      padding: const EdgeInsets.all(
        4,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.80,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color:
                darkText.withValues(
              alpha: 0.12,
            ),
            blurRadius: 18,
            offset:
                const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: photoUrl.isNotEmpty
            ? Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) {
                  return _buildInitialAvatar();
                },
              )
            : _buildInitialAvatar(),
      ),
    );
  }

  // INITIAL AVATAR
  Widget _buildInitialAvatar() {
    return Container(
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            lightPink,
            rosePink,
            softPurple,
          ],
        ),
      ),
      child: Text(
        controller.firstLetter,
        style: const TextStyle(
          color: primaryColor,
          fontSize: 33,
          fontWeight:
              FontWeight.w900,
        ),
      ),
    );
  }

  // EDIT PROFILE BUTTON
  Widget _buildEditProfileButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed:
            controller.openEditProfile,
        icon: const Icon(
          Icons.edit_outlined,
          size: 19,
        ),
        label: Text(
          controller.isGoogleUser
              ? 'Lengkapi Nomor HP'
              : 'Edit Profil',
          style: const TextStyle(
            fontWeight:
                FontWeight.w800,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor:
              primaryColor,
          foregroundColor:
              Colors.white,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              17,
            ),
          ),
        ),
      ),
    );
  }

  // ACCOUNT INFORMATION
  Widget _buildAccountInformation() {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.78,
        ),
        borderRadius:
            BorderRadius.circular(
          27,
        ),
        boxShadow: [
          BoxShadow(
            color:
                darkText.withValues(
              alpha: 0.055,
            ),
            blurRadius: 20,
            offset:
                const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        children: [
          _InformationTile(
            icon: Icons
                .person_outline_rounded,
            label: 'Nama lengkap',
            value:
                controller.displayName,
          ),

          const _InformationDivider(),

          _InformationTile(
            icon: Icons
                .alternate_email_rounded,
            label: 'Email',
            value:
                controller.email,
          ),

          const _InformationDivider(),

          _InformationTile(
            icon:
                Icons.phone_outlined,
            label: 'Nomor HP',
            value:
                controller.phone,
          ),

          const _InformationDivider(),

          _InformationTile(
            icon:
                Icons.badge_outlined,
            label: 'Tipe akun',
            value:
                controller.roleLabel,
          ),
        ],
      ),
    );
  }

  // ACCOUNT SECURITY
  Widget _buildAccountSecurity() {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.78,
        ),
        borderRadius:
            BorderRadius.circular(
          27,
        ),
      ),
      child: Column(
        children: [
          _InformationTile(
            icon:
                controller.isGoogleUser
                    ? Icons
                        .g_mobiledata_rounded
                    : Icons
                        .password_rounded,
            label: 'Metode masuk',
            value:
                controller.providerLabel,
          ),

          const _InformationDivider(),

          const _InformationTile(
            icon:
                Icons.cloud_done_outlined,
            label: 'Database',
            value: 'Firebase',
          ),

          const _InformationDivider(),

          const _InformationTile(
            icon: Icons
                .verified_user_outlined,
            label: 'Status sesi',
            value: 'Aktif',
          ),
        ],
      ),
    );
  }

  // LOGOUT BUTTON
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: OutlinedButton.icon(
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
              primaryColor,
          backgroundColor:
              softPurple.withValues(
            alpha: 0.13,
          ),
          side: const BorderSide(
            color: softPurple,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              17,
            ),
          ),
        ),
      ),
    );
  }

  // DELETE ACCOUNT BUTTON
  Widget _buildDeleteAccountButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: OutlinedButton.icon(
        onPressed: controller
            .showDeleteAccountConfirmation,
        icon: const Icon(
          Icons
              .delete_forever_outlined,
        ),
        label: const Text(
          'Hapus Akun',
          style: TextStyle(
            fontWeight:
                FontWeight.w800,
          ),
        ),
        style:
            OutlinedButton.styleFrom(
          foregroundColor:
              const Color(
            0xFFA75169,
          ),
          backgroundColor:
              lightPink.withValues(
            alpha: 0.40,
          ),
          side: const BorderSide(
            color: Color(
              0xFFDCAEB9,
            ),
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              17,
            ),
          ),
        ),
      ),
    );
  }

  // NAVBAR KHUSUS PROFILE
  Widget _buildProfileBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius
                .vertical(
          top: Radius.circular(
            28,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color:
                darkText.withValues(
              alpha: 0.09,
            ),
            blurRadius: 25,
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
        child: NavigationBar(
          height: 72,

          // Profile aktif
          selectedIndex: 3,

          onDestinationSelected:
              controller
                  .changeBottomNavigation,

          backgroundColor:
              Colors.transparent,

          elevation: 0,

          indicatorColor:
              lightPink,

          destinations: const [
            // BERANDA
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
                color:
                    secondaryText,
              ),
              selectedIcon: Icon(
                Icons.home_rounded,
                color:
                    primaryColor,
              ),
              label: 'Beranda',
            ),

            // KATALOG
            NavigationDestination(
              icon: Icon(
                Icons
                    .storefront_outlined,
                color:
                    secondaryText,
              ),
              selectedIcon: Icon(
                Icons.storefront_rounded,
                color:
                    primaryColor,
              ),
              label: 'Katalog',
            ),

            // PESANAN
            NavigationDestination(
              icon: Icon(
                Icons
                    .receipt_long_outlined,
                color:
                    secondaryText,
              ),
              selectedIcon: Icon(
                Icons
                    .receipt_long_rounded,
                color:
                    primaryColor,
              ),
              label: 'Pesanan',
            ),

            // PROFILE
            NavigationDestination(
              icon: Icon(
                Icons
                    .person_outline_rounded,
                color:
                    secondaryText,
              ),
              selectedIcon: Icon(
                Icons.person_rounded,
                color:
                    primaryColor,
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

// INFORMATION TILE
class _InformationTile
    extends StatelessWidget {
  const _InformationTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color:
                  ProfileView.lightPink,
              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),
            child: Icon(
              icon,
              color: ProfileView
                  .primaryColor,
              size: 21,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  label,
                  style:
                      const TextStyle(
                    color: ProfileView
                        .secondaryText,
                    fontSize: 10.5,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  value,
                  maxLines: 2,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    color:
                        ProfileView
                            .darkText,
                    fontSize: 13,
                    fontWeight:
                        FontWeight
                            .w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// INFORMATION DIVIDER
class _InformationDivider
    extends StatelessWidget {
  const _InformationDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      color:
          ProfileView.softPurple
              .withValues(
        alpha: 0.30,
      ),
    );
  }
}