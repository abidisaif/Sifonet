import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:get/get.dart';

class SettingsController extends GetxController {
  MyServices myServices = Get.find();

  logout() {
    myServices.sharedPreferences.setString("user_step", "1");
    myServices.sharedPreferences.remove("user_id");
    myServices.sharedPreferences.remove("user_username");
    myServices.sharedPreferences.remove("user_email");
    myServices.sharedPreferences.remove("user_phone");
    myServices.sharedPreferences.remove("id");
    myServices.sharedPreferences.remove("username");
    myServices.sharedPreferences.remove("email");
    myServices.sharedPreferences.remove("phone");
    Get.offAllNamed(AppRoute.login);
  }
}
