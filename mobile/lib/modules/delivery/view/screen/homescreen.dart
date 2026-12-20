import 'package:sifonet/modules/delivery/controller/homescreen_controller.dart';
import 'package:sifonet/modules/delivery/core/localization/changelocal.dart';
import 'package:sifonet/core/navigation/role_switcher.dart';
import 'package:sifonet/modules/delivery/view/widget/home/custombottomappbarhome.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(HomeScreenControllerImp());
    final LocaleController localeController = Get.find<LocaleController>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          RoleSwitcher.backToRolePicker();
        }
      },
      child: GetBuilder<HomeScreenControllerImp>(
        builder: (controller) => Scaffold(
          appBar: AppBar(
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xffFFD8D2)),
              ),
              child: Text("45".tr),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xffFFD8D2)),
                ),
                child: PopupMenuButton<String>(
                  icon: const Icon(Icons.language),
                  onSelected: (value) {
                    if (value == "system") {
                      localeController.followDeviceLanguage();
                    } else {
                      localeController.changeLang(value);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: "system", child: Text("41".tr)),
                    PopupMenuItem(value: "ar", child: Text("42".tr)),
                    PopupMenuItem(value: "en", child: Text("43".tr)),
                    PopupMenuItem(value: "fr", child: Text("44".tr)),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: const CustomBottomAppBarHome(),
          body: controller.listPage.elementAt(controller.currentpage),
        ),
      ),
    );
  }
}
