import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/middleware/mymiddleware.dart';

import 'package:sifonet/modules/delivery/view/screen/auth/forgetpassword/forgetpassword.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/login.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/forgetpassword/resetpassword.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/signup.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/forgetpassword/success_resetpassword.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/success_signup.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/forgetpassword/verifycode.dart';
import 'package:sifonet/modules/delivery/view/screen/auth/verifycodesignup.dart';

import 'package:sifonet/modules/delivery/view/screen/homescreen.dart';

import 'package:sifonet/modules/delivery/view/screen/onboarding.dart';
import 'package:sifonet/modules/delivery/view/screen/orders/tracking.dart';

import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/view/screen/orders/archive.dart';
import 'package:sifonet/modules/delivery/view/screen/orders/details.dart';
import 'package:sifonet/modules/delivery/view/screen/orders/pending.dart';

List<GetPage<dynamic>>? routes = [
  GetPage(
    name: "/",
    page: () => const OnBoarding(),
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
  GetPage(name: AppRoute.homepage, page: () => const HomeScreen()),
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
  GetPage(name: AppRoute.tracking, page: () => const OrdersTracking()),
];

