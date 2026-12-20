import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyMiddleWare extends GetMiddleware {
  @override
  int? get priority => 1;

  final MyServices myServices = Get.find();

  void _hydrateDeliveryProfile() {
    final String? id = myServices.sharedPreferences.getString("delivery_id");
    final String? username = myServices.sharedPreferences.getString(
      "delivery_username",
    );
    final String? email = myServices.sharedPreferences.getString(
      "delivery_email",
    );
    final String? phone = myServices.sharedPreferences.getString(
      "delivery_phone",
    );

    if (id != null) myServices.sharedPreferences.setString("id", id);
    if (username != null) {
      myServices.sharedPreferences.setString("username", username);
    }
    if (email != null) myServices.sharedPreferences.setString("email", email);
    if (phone != null) myServices.sharedPreferences.setString("phone", phone);
  }

  @override
  RouteSettings? redirect(String? route) {
    String? step = myServices.sharedPreferences.getString("delivery_step");

    // step = 2 => logged in
    if (step == "2") {
      _hydrateDeliveryProfile();
      return const RouteSettings(name: AppRoute.homepage);
    }

    // step = 1 => onboarding completed, go login
    if (step == "1") {
      return const RouteSettings(name: AppRoute.login);
    }

    // first launch => show onboarding first
    if (step == null) {
      return const RouteSettings(name: AppRoute.onBoarding);
    }

    return null;
  }
}
