import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyMiddleWare extends GetMiddleware {
  @override
  int? get priority => 1;

  final MyServices myServices = Get.find();

  void _hydrateAdminProfile() {
    final String? id = myServices.sharedPreferences.getString("admin_id");
    final String? username = myServices.sharedPreferences.getString(
      "admin_username",
    );
    final String? email = myServices.sharedPreferences.getString("admin_email");
    final String? phone = myServices.sharedPreferences.getString("admin_phone");

    if (id != null) myServices.sharedPreferences.setString("id", id);
    if (username != null) {
      myServices.sharedPreferences.setString("username", username);
    }
    if (email != null) myServices.sharedPreferences.setString("email", email);
    if (phone != null) myServices.sharedPreferences.setString("phone", phone);
  }

  @override
  RouteSettings? redirect(String? route) {
    String? step = myServices.sharedPreferences.getString("admin_step");
    String? onboarding = myServices.sharedPreferences.getString(
      "admin_onboarding",
    );

    // âœ… Ø¥Ø°Ø§ ÙƒØ§Ù† Ù…Ø³Ø¬Ù„ Ø¯Ø®ÙˆÙ„ â†’ ØµÙØ­Ø© Ø±Ø¦ÙŠØ³ÙŠØ©
    if (step == "2") {
      _hydrateAdminProfile();
      return const RouteSettings(name: AppRoute.homepage);
    }

    // âœ… Ø£ÙˆÙ„ ØªØ´ØºÙŠÙ„ ÙÙ‚Ø· â†’ ØµÙØ­Ø© OnBoarding
    if (onboarding != "1") {
      return const RouteSettings(name: AppRoute.onBoarding);
    }

    // âœ… Ø¥Ø°Ø§ Ù„Ù… ÙŠØ³Ø¬Ù„ Ø¨Ø¹Ø¯ â†’ ØµÙØ­Ø© ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„
    if (step == "1" || step == null) {
      return const RouteSettings(name: AppRoute.login);
    }

    return null;
  }
}
