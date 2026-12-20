import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/middleware/mymiddleware.dart';

import 'package:sifonet/modules/admin/view/screen/auth/forgetpassword/forgetpassword.dart';
import 'package:sifonet/modules/admin/view/screen/auth/login.dart';
import 'package:sifonet/modules/admin/view/screen/auth/forgetpassword/resetpassword.dart';
import 'package:sifonet/modules/admin/view/screen/auth/signup.dart';
import 'package:sifonet/modules/admin/view/screen/auth/forgetpassword/success_resetpassword.dart';
import 'package:sifonet/modules/admin/view/screen/auth/success_signup.dart';
import 'package:sifonet/modules/admin/view/screen/auth/forgetpassword/verifycode.dart';
import 'package:sifonet/modules/admin/view/screen/auth/verifycodesignup.dart';
import 'package:sifonet/modules/admin/view/screen/categories/add.dart';
import 'package:sifonet/modules/admin/view/screen/categories/edit.dart';
import 'package:sifonet/modules/admin/view/screen/categories/view.dart';
import 'package:sifonet/modules/admin/view/screen/home.dart';
import 'package:sifonet/modules/admin/view/screen/items/add.dart';
import 'package:sifonet/modules/admin/view/screen/items/edit.dart';
import 'package:sifonet/modules/admin/view/screen/items/view.dart';
import 'package:sifonet/modules/admin/view/screen/delivery/add.dart';
import 'package:sifonet/modules/admin/view/screen/delivery/edit.dart';
import 'package:sifonet/modules/admin/view/screen/delivery/view.dart';
import 'package:sifonet/modules/admin/view/screen/dashboard/dashboard.dart';
import 'package:sifonet/modules/admin/view/screen/users/view.dart';

import 'package:sifonet/modules/admin/view/screen/language.dart';
import 'package:sifonet/modules/admin/view/screen/onboarding.dart';
import 'package:sifonet/modules/admin/view/screen/orders/screen.dart';
import 'package:sifonet/modules/admin/view/screen/report/report.dart';
import 'package:sifonet/modules/admin/view/screen/ai_decision.dart';
import 'package:sifonet/modules/admin/view/screen/producers/view.dart';
import 'package:sifonet/modules/admin/view/screen/producers/add.dart';
import 'package:sifonet/modules/admin/view/screen/producers/edit.dart';
import 'package:sifonet/modules/admin/view/screen/coupon/view.dart';
import 'package:sifonet/modules/admin/view/screen/coupon/add.dart';
import 'package:sifonet/modules/admin/view/screen/coupon/edit.dart';

import 'package:get/get.dart';
import 'package:sifonet/modules/admin/view/screen/orders/archive.dart';
import 'package:sifonet/modules/admin/view/screen/orders/details.dart';
import 'package:sifonet/modules/admin/view/screen/orders/pending.dart';
import 'package:sifonet/modules/delivery/view/screen/orders/tracking.dart';

List<GetPage<dynamic>>? routes = [
  GetPage(
    name: "/",
    page: () => const Language(),
    middlewares: [MyMiddleWare()],
  ),
  //GetPage(name: "/", page: () => Cart()),
  //  Auth
  GetPage(name: AppRoute.login, page: () => const Login()),
  GetPage(name: AppRoute.signUp, page: () => const SignUp()),
  GetPage(name: AppRoute.forgetPassword, page: () => const ForgetPassword()),
  GetPage(name: AppRoute.verfiyCode, page: () => const VerifyCode()),
  GetPage(name: AppRoute.resetPassword, page: () => const ResetPassword()),
  GetPage(
    name: AppRoute.successResetpassword,
    page: () => const SuccessResetPassword(),
  ),
  GetPage(name: AppRoute.successSignUp, page: () => const SuccessSignUp()),
  GetPage(name: AppRoute.onBoarding, page: () => const OnBoarding()),
  GetPage(
    name: AppRoute.verfiyCodeSignUp,
    page: () => const VerfiyCodeSignUp(),
  ),
  //
  GetPage(name: AppRoute.homepage, page: () => const HomePage()),
  // GetPage(name: AppRoute.items, page: () => const Items()),
  // GetPage(name: AppRoute.productdetails, page: () => const ProductDetails()),
  // GetPage(name: AppRoute.myfavroite, page: () => const MyFavorite()),
  // GetPage(name: AppRoute.cart, page: () => const Cart()),
  //
  //GetPage(name: AppRoute.addressview, page: () => const AddressView()),
  // GetPage(name: AppRoute.addressadd, page: () => const AddressAdd()),
  //GetPage(
  // name: AppRoute.addressadddetails,
  // page: () => const AddressAddDetails(),
  //),
  //GetPage(name: AppRoute.checkout, page: () => const Checkout()),
  GetPage(name: AppRoute.orderspending, page: () => const OrdersPending()),
  GetPage(name: AppRoute.ordersdetails, page: () => const OrdersDetails()),
  GetPage(name: AppRoute.ordersarchive, page: () => const OrdersArchiveView()),
  GetPage(name: AppRoute.ordersarchive, page: () => const OrdersArchiveView()),
  GetPage(name: AppRoute.tracking, page: () => const OrdersTracking()),

  // Categories
  GetPage(name: AppRoute.categoriesview, page: () => const CategoriesView()),
  GetPage(name: AppRoute.categoriesadd, page: () => const CategoriesAdd()),
  GetPage(name: AppRoute.categoriesedit, page: () => const CategoriesEdit()),
  // Items
  GetPage(name: AppRoute.itemsview, page: () => const ItemsView()),
  GetPage(name: AppRoute.itemsadd, page: () => const ItemsAdd()),
  GetPage(name: AppRoute.itemsedit, page: () => const ItemsEdit()),
  // Delivery
  GetPage(name: AppRoute.deliveryview, page: () => const DeliveryView()),
  GetPage(name: AppRoute.deliveryadd, page: () => const DeliveryAdd()),
  GetPage(name: AppRoute.deliveryedit, page: () => const DeliveryEdit()),
  // Users
  GetPage(name: AppRoute.usersview, page: () => const UsersView()),
  // Producers (Producteurs locaux)
  GetPage(name: AppRoute.producersview, page: () => const ProducersView()),
  GetPage(name: AppRoute.producersadd, page: () => const ProducersAdd()),
  GetPage(name: AppRoute.producersedit, page: () => const ProducersEdit()),
  GetPage(name: AppRoute.couponview, page: () => const CouponView()),
  GetPage(name: AppRoute.couponadd, page: () => const CouponAdd()),
  GetPage(name: AppRoute.couponedit, page: () => const CouponEdit()),
  GetPage(name: AppRoute.dashboard, page: () => const DashboardScreen()),
  // Orders
  GetPage(name: AppRoute.ordershome, page: () => const OrderScreen()),
  // Reports
  GetPage(name: AppRoute.reports, page: () => const ReportScreen()),
  // AI Decision
  GetPage(name: AppRoute.aiDecision, page: () => const AiDecisionPage()),
];
