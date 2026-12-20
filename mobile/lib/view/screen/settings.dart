import 'package:sifonet/controller/settings_controller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/constant/imgaeasset.dart';
import 'package:sifonet/core/localization/changelocal.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:url_launcher/url_launcher.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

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
                title: Text("arabic".tr),
                onTap: () {
                  localeController.changeLang('ar');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text("english".tr),
                onTap: () {
                  localeController.changeLang('en');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text("french".tr),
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

  @override
  Widget build(BuildContext context) {
    SettingsController controller = Get.put(SettingsController());
    return Container(
      child: ListView(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(height: Get.width / 3, color: AppColor.primaryColor),
              Positioned(
                top: Get.width / 3.9,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[100],
                    backgroundImage: AssetImage(AppImageAsset.avatar),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 100),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Card(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ListTile(
                  //   // onTap: () {},
                  //   trailing: Switch(onChanged: (val) {}, value: true),
                  //   title: Text("Disable Notificatios"),
                  // ),
                  ListTile(
                    onTap: () {
                      Get.toNamed(AppRoute.orderspending);
                    },
                    trailing: Icon(Icons.card_travel),
                    title: Text("orders".tr),
                  ),

                  ListTile(
                    onTap: () {
                      Get.toNamed(AppRoute.ordersarchive);
                    },
                    trailing: Icon(Icons.card_travel),
                    title: Text("archive".tr),
                  ),

                  ListTile(
                    onTap: () {
                      Get.toNamed(AppRoute.addressview);
                    },
                    trailing: Icon(Icons.location_on_outlined),
                    title: Text("address".tr),
                  ),
                  ListTile(
                    onTap: () => _showLanguageSheet(context),
                    trailing: Icon(Icons.language),
                    title: Text("language".tr),
                  ),
                  ListTile(
                    onTap: () {
                      Get.defaultDialog(
                        title: "about_us".tr,
                        content: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            "about_us_description".tr,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                    trailing: Icon(Icons.help_outline_rounded),
                    title: Text("about_us".tr),
                  ),
                  ListTile(
                    onTap: () async {
                      await launchUrl(Uri.parse("tel:+21622578687"));
                    },
                    trailing: Icon(Icons.phone_callback_outlined),
                    title: Text("contact_us".tr),
                  ),
                  ListTile(
                    onTap: () {
                      Get.toNamed(AppRoute.profile);
                    },
                    trailing: Icon(Icons.person_outline),
                    title: Text("profile".tr),
                  ),
                  ListTile(
                    onTap: () {
                      controller.logout();
                    },
                    title: Text("logout".tr),
                    trailing: Icon(Icons.exit_to_app),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
