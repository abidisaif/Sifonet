// controller/auth/success_resetpassword_controller.dart
import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';

abstract class SuccessResetPasswordController extends GetxController {
  void goToLogin();
}

class SuccessResetPasswordControllerImp extends SuccessResetPasswordController {
  @override
  void goToLogin() {
    // Ø­Ø°Ù Ø§Ù„ÙƒÙˆÙ†ØªØ±ÙˆÙ„Ø± Ù„ØªØ¬Ù†Ø¨ Duplicate GlobalKey
    Get.delete<SuccessResetPasswordControllerImp>();
    Get.offAllNamed(AppRoute.login);
  }
}

