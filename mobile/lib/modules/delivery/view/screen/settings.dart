import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/localization/changelocal.dart';
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showLanguageSheet(BuildContext context) {
    final LocaleController localeController = Get.find<LocaleController>();

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.smartphone),
                  title: Text("41".tr),
                  onTap: () {
                    localeController.followDeviceLanguage();
                    Get.back();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text("42".tr),
                  onTap: () {
                    localeController.changeLang("ar");
                    Get.back();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text("43".tr),
                  onTap: () {
                    localeController.changeLang("en");
                    Get.back();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text("44".tr),
                  onTap: () {
                    localeController.changeLang("fr");
                    Get.back();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _logout() {
    final MyServices myServices = Get.find<MyServices>();
    myServices.sharedPreferences.setString("delivery_step", "1");
    myServices.sharedPreferences.remove("delivery_id");
    myServices.sharedPreferences.remove("delivery_username");
    myServices.sharedPreferences.remove("delivery_email");
    myServices.sharedPreferences.remove("delivery_phone");
    myServices.sharedPreferences.remove("id");
    myServices.sharedPreferences.remove("username");
    myServices.sharedPreferences.remove("email");
    myServices.sharedPreferences.remove("phone");
    Get.offAllNamed(AppRoute.login);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.thirdColor),
          ),
          child: Text("54".tr, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColor.thirdColor),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.language,
                  color: AppColor.primaryColor,
                ),
                title: Text("53".tr),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showLanguageSheet(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColor.secondColor),
                title: Text("49".tr),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Get.defaultDialog(
                    title: "49".tr,
                    middleText: "50".tr,
                    textCancel: "51".tr,
                    textConfirm: "52".tr,
                    onConfirm: _logout,
                    confirmTextColor: Colors.white,
                    buttonColor: AppColor.primaryColor,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
