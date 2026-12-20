import 'package:flutter/material.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/auth/resend_verify_code.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/auth/verfiycodesignup.dart';
import 'package:get/get.dart';

abstract class VerifyCodeSignUpController extends GetxController {
  void checkCode(String code);
  void goToSuccessSignUp(String verifyCode);
}

class VerifyCodeSignUpControllerImp extends VerifyCodeSignUpController {
  final VerifyCodeSignUpData verifyCodeSignUpData = VerifyCodeSignUpData(
    Get.find(),
  );

  final ResendVerifyCodeData resendVerifyCodeData = ResendVerifyCodeData(
    Get.find(),
  );

  late String email;
  StatusRequest statusRequest = StatusRequest.none;

  @override
  void onInit() {
    email = Get.arguments['email'];
    super.onInit();
  }

  @override
  void checkCode(String code) {
    goToSuccessSignUp(code);
  }

  @override
  void goToSuccessSignUp(String verifyCode) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await verifyCodeSignUpData.postData(email, verifyCode);
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == "success") {
        Get.offNamed(AppRoute.successSignUp);
      } else {
        Get.defaultDialog(
          title: "warning".tr,
          middleText: "verify_code_not_correct".tr,
        );
        statusRequest = StatusRequest.failure;
      }
    }

    update();
  }

  /// ðŸ”¥ Ø¥Ø¹Ø§Ø¯Ø© Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„ÙƒÙˆØ¯
  resendCode() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await resendVerifyCodeData.postData(email);
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      Get.rawSnackbar(title: "success".tr, messageText: Text("code_resent".tr));
    }

    update();
  }
}
