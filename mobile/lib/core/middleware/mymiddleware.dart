import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyMiddleWare extends GetMiddleware {
  @override
  int? get priority => 1;

  final MyServices myServices = Get.find();

  void _hydrateUserProfile() {
    final String? id = myServices.sharedPreferences.getString("user_id");
    final String? username = myServices.sharedPreferences.getString(
      "user_username",
    );
    final String? email = myServices.sharedPreferences.getString("user_email");
    final String? phone = myServices.sharedPreferences.getString("user_phone");

    if (id != null) myServices.sharedPreferences.setString("id", id);
    if (username != null) {
      myServices.sharedPreferences.setString("username", username);
    }
    if (email != null) myServices.sharedPreferences.setString("email", email);
    if (phone != null) myServices.sharedPreferences.setString("phone", phone);
  }

  @override
  RouteSettings? redirect(String? route) {
    String? step = myServices.sharedPreferences.getString("user_step");

    if (step == "2") {
      _hydrateUserProfile();
      return const RouteSettings(name: AppRoute.homepage);
    }

    if (step == "1") {
      return const RouteSettings(name: AppRoute.login);
    }

    // ✅ أول تشغيل فقط → صفحة onboarding
    if (step == null) {
      return const RouteSettings(name: AppRoute.onBoarding);
    }

    return null;
  }
}
