// controller/auth/success_resetpassword_controller.dart
import 'package:get/get.dart';
import 'package:sifonet/core/constant/routes.dart';

abstract class SuccessResetPasswordController extends GetxController {
  void goToLogin();
}

class SuccessResetPasswordControllerImp extends SuccessResetPasswordController {
  @override
  void goToLogin() {
    // حذف الكونترولر لتجنب Duplicate GlobalKey
    Get.delete<SuccessResetPasswordControllerImp>();
    Get.offAllNamed(AppRoute.login);
  }
}
