import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/forgetpassword/resetpassword.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

abstract class ResetPasswordController extends GetxController {
  resetpassword();
  goToSuccessResetPassword();
}

class ResetPasswordControllerImp extends ResetPasswordController {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  ResetPasswordData resetPasswordData = ResetPasswordData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  late TextEditingController password;
  late TextEditingController repassword;

  String? email;

  @override
  resetpassword() {
    // ÙŠÙ…ÙƒÙ† Ø¥Ø¶Ø§ÙØ© ØªØ­Ù‚Ù‚ Ù…Ø¨Ø§Ø´Ø± Ù‡Ù†Ø§ Ø¹Ù†Ø¯ Ø§Ù„ÙƒØªØ§Ø¨Ø© Ø¥Ø°Ø§ Ø£Ø±Ø¯Øª
  }

  @override
  goToSuccessResetPassword() async {
    String pass = password.text.trim();
    String rePass = repassword.text.trim();

    // ØªØ­Ù‚Ù‚ Ù…Ù† ØµØ­Ø© Ø§Ù„Ù†Ù…ÙˆØ°Ø¬
    if (!formstate.currentState!.validate()) {
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "please_fill_all_fields".tr,
      );
      return;
    }

    // ØªØ­Ù‚Ù‚ Ù…Ù† ØªØ·Ø§Ø¨Ù‚ ÙƒÙ„Ù…Ø§Øª Ø§Ù„Ù…Ø±ÙˆØ±
    if (pass != rePass) {
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "passwords_do_not_match".tr,
      );
      return;
    }

    // Ø§Ù„ØªØ­Ù‚Ù‚ Ù…Ù† Ø¹Ø¯Ù… Ø¥Ø±Ø³Ø§Ù„ ÙƒÙ„Ù…Ø© Ù…Ø±ÙˆØ± ÙØ§Ø±ØºØ©
    if (pass.isEmpty) {
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "password_cannot_be_empty".tr,
      );
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await resetPasswordData.postdata(email!, pass);
    print("================ ResetPassword Controller Response: $response");
    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        Get.offNamed(AppRoute.successResetpassword);
      } else {
        Get.defaultDialog(
          title: "warning".tr,
          middleText: "failed_to_reset_password_try_again".tr,
        );
        statusRequest = StatusRequest.failure;
      }
    } else {
      // ÙØ´Ù„ ÙÙŠ Ø§Ù„Ø§ØªØµØ§Ù„ Ø£Ùˆ Ø®Ø·Ø£ ÙÙŠ Ø§Ù„Ø³ÙŠØ±ÙØ±
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "network_or_server_error".tr,
      );
    }

    update();
  }

  @override
  void onInit() {
    email = Get.arguments['email'];
    password = TextEditingController();
    repassword = TextEditingController();
    super.onInit();
  }

  @override
  void dispose() {
    password.dispose();
    repassword.dispose();
    super.dispose();
  }
}
