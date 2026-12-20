import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/auth/login.dart';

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
          if (res['message'] == "ACCOUNT_NOT_APPROVED_NEED_VERIFY") {
            Get.offNamed(
              AppRoute.verfiyCodeSignUp,
              arguments: {"email": res['email'] ?? email.text},
            );
            return;
          }

          if (res['data'] != null) {
            myServices.sharedPreferences.setString(
              "id",
              res['data']['users_id'].toString(),
            );
            myServices.sharedPreferences.setString(
              "username",
              res['data']['users_name'],
            );
            myServices.sharedPreferences.setString(
              "email",
              res['data']['users_email'],
            );
            myServices.sharedPreferences.setString(
              "phone",
              res['data']['users_phone'],
            );
            myServices.sharedPreferences.setString(
              "user_id",
              res['data']['users_id'].toString(),
            );
            myServices.sharedPreferences.setString(
              "user_username",
              res['data']['users_name'],
            );
            myServices.sharedPreferences.setString(
              "user_email",
              res['data']['users_email'],
            );
            myServices.sharedPreferences.setString(
              "user_phone",
              res['data']['users_phone'],
            );
            myServices.sharedPreferences.setString("user_step", "2");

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
