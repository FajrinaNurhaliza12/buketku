import 'package:get/get.dart';

import '../modules/admin_dashboard/bindings/admin_dashboard_binding.dart';
import '../modules/admin_dashboard/views/admin_dashboard_view.dart';
import '../modules/admin_orders/bindings/admin_orders_binding.dart';
import '../modules/admin_orders/views/admin_orders_view.dart';
import '../modules/admin_products/bindings/admin_products_binding.dart';
import '../modules/admin_products/views/admin_products_view.dart';
import '../modules/admin_profile/bindings/admin_profile_binding.dart';
import '../modules/admin_profile/views/admin_profile_view.dart';
import '../modules/cart/bindings/cart_binding.dart';
import '../modules/cart/views/cart_view.dart';
import '../modules/catalog/bindings/catalog_binding.dart';
import '../modules/catalog/views/catalog_view.dart';
import '../modules/checkout/bindings/checkout_binding.dart';
import '../modules/checkout/views/checkout_view.dart';
import '../modules/edit_profile/bindings/edit_profile_binding.dart';
import '../modules/edit_profile/views/edit_profile_view.dart';
import '../modules/forgot_password/bindings/forgot_password_binding.dart';
import '../modules/forgot_password/views/forgot_password_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/orders/bindings/orders_binding.dart';
import '../modules/orders/views/orders_view.dart';
import '../modules/payment/bindings/payment_binding.dart';
import '../modules/payment/views/payment_view.dart';
import '../modules/product_detail/bindings/product_detail_binding.dart';
import '../modules/product_detail/views/product_detail_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/saved_addresses/bindings/saved_addresses_binding.dart';
import '../modules/saved_addresses/views/saved_addresses_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL =
      Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () =>
          const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () =>
          const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () =>
          const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () =>
          const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () =>
          const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: _Paths.EDIT_PROFILE,
      page: () =>
          const EditProfileView(),
      binding:
          EditProfileBinding(),
    ),
    GetPage(
      name: _Paths.CATALOG,
      page: () =>
          const CatalogView(),
      binding: CatalogBinding(),
    ),
    GetPage(
      name: _Paths.PRODUCT_DETAIL,
      page: () =>
          const ProductDetailView(),
      binding:
          ProductDetailBinding(),
    ),
    GetPage(
      name: _Paths.CART,
      page: () =>
          const CartView(),
      binding: CartBinding(),
    ),
    GetPage(
      name: _Paths.CHECKOUT,
      page: () =>
          const CheckoutView(),
      binding: CheckoutBinding(),
    ),
    GetPage(
      name: _Paths.PAYMENT,
      page: () =>
          const PaymentView(),
      binding: PaymentBinding(),
    ),
    GetPage(
      name: _Paths.ORDERS,
      page: () =>
          const OrdersView(),
      binding: OrdersBinding(),
    ),
    GetPage(
      name:
          _Paths.ADMIN_DASHBOARD,
      page: () =>
          const AdminDashboardView(),
      binding:
          AdminDashboardBinding(),
    ),
    GetPage(
      name:
          _Paths.ADMIN_PRODUCTS,
      page: () =>
          const AdminProductsView(),
      binding:
          AdminProductsBinding(),
    ),
    GetPage(
      name:
          _Paths.ADMIN_ORDERS,
      page: () =>
          const AdminOrdersView(),
      binding:
          AdminOrdersBinding(),
    ),
    GetPage(
      name:
          _Paths.ADMIN_PROFILE,
      page: () =>
          const AdminProfileView(),
      binding:
          AdminProfileBinding(),
    ),
    GetPage(
      name:
          _Paths.SAVED_ADDRESSES,
      page: () =>
          const SavedAddressesView(),
      binding:
          SavedAddressesBinding(),
    ),
    GetPage(
      name:
          _Paths.FORGOT_PASSWORD,
      page: () =>
          const ForgotPasswordView(),
      binding:
          ForgotPasswordBinding(),
    ),
  ];
}