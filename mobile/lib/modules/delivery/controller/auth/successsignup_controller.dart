import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';

abstract class SuccessSignUpController extends GetxController {
  void goToPageLogin();
}

class SuccessSignUpControllerImp extends SuccessSignUpController {
  @override
  void goToPageLogin() {
    // Ø§Ù„Ø§Ù†ØªÙ‚Ø§Ù„ Ø¥Ù„Ù‰ ØµÙØ­Ø© ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„ Ù…Ø¹ Ø¥Ø²Ø§Ù„Ø© ÙƒÙ„ Ø§Ù„ØµÙØ­Ø§Øª Ø§Ù„Ø³Ø§Ø¨Ù‚Ø©
    Get.offAllNamed(AppRoute.login);
  }
}

