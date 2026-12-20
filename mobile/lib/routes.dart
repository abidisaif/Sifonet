import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/middleware/mymiddleware.dart';
import 'package:sifonet/view/address/add.dart';
import 'package:sifonet/view/address/adddetails.dart';
import 'package:sifonet/view/address/edit.dart';
import 'package:sifonet/view/address/view.dart';
import 'package:sifonet/view/screen/auth/forgetpassword/forgetpassword.dart';
import 'package:sifonet/view/screen/auth/login.dart';
import 'package:sifonet/view/screen/auth/forgetpassword/resetpassword.dart';
import 'package:sifonet/view/screen/auth/signup.dart';
import 'package:sifonet/view/screen/auth/forgetpassword/success_resetpassword.dart';
import 'package:sifonet/view/screen/auth/success_signup.dart';
import 'package:sifonet/view/screen/auth/forgetpassword/verifycode.dart';
import 'package:sifonet/view/screen/auth/verifycodesignup.dart';
import 'package:sifonet/view/screen/cart.dart';
import 'package:sifonet/view/screen/assistant/chatbot.dart';
import 'package:sifonet/view/screen/checkout.dart';
import 'package:sifonet/view/screen/homescreen.dart';
import 'package:sifonet/view/screen/items.dart';
import 'package:sifonet/view/screen/language.dart';
import 'package:sifonet/view/screen/myfavorite.dart';
import 'package:sifonet/view/screen/offers.dart';
import 'package:sifonet/view/screen/onboarding.dart';
import 'package:sifonet/view/screen/profile.dart';
import 'package:sifonet/view/screen/producerdetails.dart';
import 'package:get/get.dart';
import 'package:sifonet/view/screen/orders/archive.dart';
import 'package:sifonet/view/screen/orders/details.dart';
import 'package:sifonet/view/screen/orders/pending.dart';
import 'package:sifonet/view/screen/productdetails.dart';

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
  GetPage(name: AppRoute.homepage, page: () => const HomeScreen()),
  GetPage(name: AppRoute.items, page: () => const Items()),
  GetPage(name: AppRoute.offers, page: () => const OffersView()),
  GetPage(name: AppRoute.productdetails, page: () => const ProductDetails()),
  GetPage(name: AppRoute.producerdetails, page: () => const ProducerDetails()),
  GetPage(name: AppRoute.myfavroite, page: () => const MyFavorite()),
  GetPage(name: AppRoute.cart, page: () => const Cart()),
  GetPage(name: AppRoute.chatbot, page: () => const ChatBotScreen()),
  GetPage(name: AppRoute.profile, page: () => const ProfileScreen()),
  //
  GetPage(name: AppRoute.addressview, page: () => const AddressView()),
  GetPage(name: AppRoute.addressadd, page: () => const AddressAdd()),
  GetPage(
    name: AppRoute.addressadddetails,
    page: () => const AddressAddDetails(),
  ),
  GetPage(name: AppRoute.addressedit, page: () => const AddressEdit()),
  GetPage(name: AppRoute.checkout, page: () => const Checkout()),
  GetPage(name: AppRoute.orderspending, page: () => const OrdersPending()),
  GetPage(name: AppRoute.ordersdetails, page: () => const OrdersDetails()),
  GetPage(name: AppRoute.ordersarchive, page: () => const OrdersArchiveView()),
];
