import 'package:get/get.dart';
import 'package:sifonet/core/constant/routes.dart';

abstract class SuccessSignUpController extends GetxController {
  void goToPageLogin();
}

class SuccessSignUpControllerImp extends SuccessSignUpController {
  @override
  void goToPageLogin() {
    // الانتقال إلى صفحة تسجيل الدخول مع إزالة كل الصفحات السابقة
    Get.offAllNamed(AppRoute.login);
  }
}
