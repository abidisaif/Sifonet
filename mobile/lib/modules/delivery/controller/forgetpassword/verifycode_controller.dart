import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/auth/resend_verify_code.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/forgetpassword/verifycode.dart';

abstract class VerifyCodeController extends GetxController {
  goToResetPassword(String verifyCode);
}

class VerifyCodeControllerImp extends VerifyCodeController {
  String? email;

  VerifyCodeForgetPasswordData verifyCodeForgetPasswordData =
      VerifyCodeForgetPasswordData(Get.find());

  ResendVerifyCodeData resendVerifyCodeData = ResendVerifyCodeData(Get.find());

  StatusRequest? statusRequest;

  @override
  void onInit() {
    email = Get.arguments['email'];
    super.onInit();
  }

  @override
  goToResetPassword(String verifyCode) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await verifyCodeForgetPasswordData.postData(
      email!,
      verifyCode,
    );

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == "success") {
        Get.offNamed(AppRoute.resetPassword, arguments: {"email": email});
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

    var response = await resendVerifyCodeData.postData(email!);
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      Get.rawSnackbar(title: "success".tr, messageText: Text("code_resent".tr));
    }

    update();
  }
}
