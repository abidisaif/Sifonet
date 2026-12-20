import 'package:sifonet/modules/admin/core/constant/imgaeasset.dart';
import 'package:sifonet/modules/admin/core/services/services.dart';
import 'package:sifonet/modules/admin/view/widget/home/cardadmin.dart';
import 'package:sifonet/modules/admin/core/localization/changelocal.dart';
import 'package:sifonet/core/navigation/role_switcher.dart';

import 'package:sifonet/modules/admin/controller/home_controller.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _showLanguageSheet(BuildContext context) {
    final LocaleController localeController = Get.find<LocaleController>();

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('arabic'.tr),
                onTap: () {
                  localeController.changeLang('ar');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text('english'.tr),
                onTap: () {
                  localeController.changeLang('en');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text('french'.tr),
                onTap: () {
                  localeController.changeLang('fr');
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _logout() {
    final myServices = Get.find<MyServices>();
    myServices.sharedPreferences.setString("admin_step", "1");
    myServices.sharedPreferences.remove("admin_id");
    myServices.sharedPreferences.remove("admin_username");
    myServices.sharedPreferences.remove("admin_email");
    myServices.sharedPreferences.remove("admin_phone");
    myServices.sharedPreferences.remove("id");
    myServices.sharedPreferences.remove("username");
    myServices.sharedPreferences.remove("email");
    myServices.sharedPreferences.remove("phone");
    Get.offAllNamed(AppRoute.login);
  }

  @override
  Widget build(BuildContext context) {
    Get.put(HomeControllerImp());
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          RoleSwitcher.backToRolePicker();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("39".tr),
          actions: [
            IconButton(
              onPressed: () => _showLanguageSheet(context),
              icon: const Icon(Icons.language),
              tooltip: 'language'.tr,
            ),
            IconButton(
              onPressed: () {
                Get.defaultDialog(
                  title: "logout".tr,
                  middleText: "logout_confirm_message".tr,
                  textCancel: "dialog_cancel".tr,
                  textConfirm: "dialog_confirm".tr,
                  onConfirm: _logout,
                  confirmTextColor: Colors.white,
                );
              },
              icon: const Icon(Icons.logout),
              tooltip: "logout".tr,
            ),
          ],
        ),
        body: ListView(
          children: [
            GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisExtent: 150,
              ),

              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,

              children: [
                CardAdminHome(
                  url: AppImageAsset.categories,
                  title: "40".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.categoriesview);
                  },
                ),
                CardAdminHome(
                  url: AppImageAsset.products,
                  title: "41".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.itemsview);
                  },
                ),
                CardAdminHome(
                  url: AppImageAsset.checklist,
                  title: "42".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.ordershome);
                  },
                ),

                CardAdminHome(
                  url: AppImageAsset.team,
                  title: "43".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.deliveryview);
                  },
                ),

                CardAdminHome(
                  url: AppImageAsset.avatar,
                  title: "users_list_title".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.usersview);
                  },
                ),

                CardAdminHome(
                  url: AppImageAsset.products,
                  title: "producers_local_title".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.producersview);
                  },
                ),

                CardAdminHome(
                  url: AppImageAsset.saleOne,
                  title: 'coupons'.tr,
                  onClick: () {
                    Get.toNamed(AppRoute.couponview);
                  },
                ),

                CardAdminHome(
                  url: AppImageAsset.analysis,
                  title: "44".tr,
                  onClick: () {
                    Get.toNamed(AppRoute.reports);
                  },
                ),
                CardAdminHome(
                  url: AppImageAsset.analysis,
                  title: 'ai_decision'.tr,
                  onClick: () {
                    Get.toNamed(AppRoute.aiDecision);
                  },
                ),
                CardAdminHome(
                  url: AppImageAsset.notification,
                  title: "dashboard_title".tr,
                  icon: Icons.dashboard_outlined,
                  onClick: () {
                    Get.toNamed(AppRoute.dashboard);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
