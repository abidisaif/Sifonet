import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/auth/login.dart';

abstract class LoginController extends GetxController {
  void login();
  void goToSignUp();
  void goToForgetPassword();
}

class LoginControllerImp extends LoginController {
  LoginData loginData = LoginData(Get.find());

  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  late TextEditingController email;
  late TextEditingController password;

  bool isShowPassword = true;

  MyServices myServices = Get.find();

  StatusRequest statusRequest = StatusRequest.none;

  void togglePasswordVisibility() {
    isShowPassword = !isShowPassword;
    update();
  }

  @override
  void onInit() {
    email = TextEditingController();
    password = TextEditingController();
    super.onInit();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  void goToSignUp() {
    Get.offNamed(AppRoute.signUp);
  }

  @override
  void goToForgetPassword() {
    Get.toNamed(AppRoute.forgetPassword);
  }

  @override
  void login() async {
    if (formstate.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await loginData.postData(email.text, password.text);

      // âœ… Ø§Ù„ØªØ­ÙˆÙŠÙ„ Ø§Ù„ØµØ­ÙŠØ­ Ø¨Ø¯ÙˆÙ† Ø£Ø®Ø·Ø§Ø¡
      Map<String, dynamic> res;
      if (response is Map<String, dynamic>) {
        res = response;
      } else {
        res = {};
      }

      print("Login Response: $res");

      statusRequest = handlingData(res);

      if (statusRequest == StatusRequest.success) {
        if (res['status'] == "success") {
          // âœ… 1. Ø§Ù„Ø­Ø³Ø§Ø¨ ØºÙŠØ± Ù…ÙØ¹Ù„
          if (res['message'] == "ACCOUNT_NOT_APPROVED_NEED_VERIFY") {
            Get.offNamed(
              AppRoute.verfiyCodeSignUp,
              arguments: {"email": res['email'] ?? email.text},
            );
            return;
          }

          // âœ… 2. Login Ø·Ø¨ÙŠØ¹ÙŠ (Ø§Ù„Ø­Ø³Ø§Ø¨ Ù…ÙØ¹Ù„)
          if (res['data'] != null) {
            myServices.sharedPreferences.setString(
              "id",
              res['data']['delivery_id'].toString(),
            );
            myServices.sharedPreferences.setString(
              "username",
              res['data']['delivery_name'].toString(),
            );
            myServices.sharedPreferences.setString(
              "email",
              res['data']['delivery_email'].toString(),
            );
            myServices.sharedPreferences.setString(
              "phone",
              res['data']['delivery_phone'].toString(),
            );
            myServices.sharedPreferences.setString(
              "delivery_id",
              res['data']['delivery_id'].toString(),
            );
            myServices.sharedPreferences.setString(
              "delivery_username",
              res['data']['delivery_name'].toString(),
            );
            myServices.sharedPreferences.setString(
              "delivery_email",
              res['data']['delivery_email'].toString(),
            );
            myServices.sharedPreferences.setString(
              "delivery_phone",
              res['data']['delivery_phone'].toString(),
            );
            myServices.sharedPreferences.setString("delivery_step", "2");

            Get.offAllNamed(AppRoute.homepage);
          }
        } else {
          Get.defaultDialog(
            title: "warning".tr,
            middleText: res['message'] ?? "email_or_password_incorrect".tr,
          );
          statusRequest = StatusRequest.failure;
        }
      }

      update();
    } else {
      print("Form is not valid");
    }
  }
}
