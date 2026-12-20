// controller/auth/resetpassword_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';

abstract class ResetPasswordController extends GetxController {
  void resetPassword();
  void goToSuccessResetPassword();
}

class ResetPasswordControllerImp extends ResetPasswordController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController password;
  late TextEditingController repassword;

  @override
  void onInit() {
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

  @override
  void resetPassword() {
    if (formKey.currentState!.validate()) {
      if (password.text.trim() == repassword.text.trim()) {
        goToSuccessResetPassword();
      } else {
        Get.snackbar(
          "error".tr,
          "passwords_do_not_match".tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } else {
      Get.snackbar(
        "error".tr,
        "please_fill_all_fields".tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  void goToSuccessResetPassword() {
    // Ø­Ø°Ù Ø§Ù„ÙƒÙˆÙ†ØªØ±ÙˆÙ„Ø± Ù„ØªØ¬Ù†Ø¨ Duplicate GlobalKey
    Get.delete<ResetPasswordControllerImp>();
    Get.offNamed(AppRoute.successResetpassword);
  }
}
