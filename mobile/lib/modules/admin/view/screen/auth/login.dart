import 'package:sifonet/modules/admin/controller/auth/login_controller.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/functions/alertexitapp.dart';
import 'package:sifonet/modules/admin/core/functions/validinput.dart';
import 'package:sifonet/modules/admin/view/widget/auth/custombuttomauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/customtextbodyauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/customtextformauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/customtexttitleauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/logoauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/textsignup.dart';
import 'package:sifonet/modules/admin/core/localization/changelocal.dart';
import 'package:sifonet/core/navigation/role_switcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Login extends StatelessWidget {
  const Login({super.key});

  void _showLanguageSheet(BuildContext context, LocaleController controller) {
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
                  controller.changeLang('ar');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text('english'.tr),
                onTap: () {
                  controller.changeLang('en');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text('french'.tr),
                onTap: () {
                  controller.changeLang('fr');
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
    LoginControllerImp controller = Get.put(LoginControllerImp());
    final LocaleController localeController = Get.find<LocaleController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () async {
            await RoleSwitcher.backToRolePicker();
          },
          icon: const Icon(Icons.arrow_back),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgroundcolor,
        elevation: 0.0,
        actions: [
          IconButton(
            onPressed: () => _showLanguageSheet(context, localeController),
            icon: const Icon(Icons.language),
          ),
        ],
        title: Text(
          '9'.tr,
          style: Theme.of(
            context,
          ).textTheme.displayLarge!.copyWith(color: AppColor.grey),
        ),
      ),
      body: WillPopScope(
        onWillPop: alertExitApp,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
          child: Form(
            key: controller.formstate,
            child: ListView(
              children: [
                const LogoAuth(),
                const SizedBox(height: 20),
                CustomTextTitleAuth(text: "10".tr),
                const SizedBox(height: 10),
                CustomTextBodyAuth(text: "11".tr),
                const SizedBox(height: 15),
                CustomTextFormAuth(
                  isNumber: false,
                  valid: (val) {
                    return validInput(val!, 5, 100, "email");
                  },
                  mycontroller: controller.email,
                  hinttext: "12".tr,
                  iconData: Icons.email_outlined,
                  labeltext: "18".tr,
                ),
                GetBuilder<LoginControllerImp>(
                  builder: (controller) => CustomTextFormAuth(
                    obscureText: controller.isShowPassword,
                    onTapIcon: () {
                      // ØªÙ… ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ø§Ø³ØªØ¯Ø¹Ø§Ø¡ Ù‡Ù†Ø§
                      controller.togglePasswordVisibility();
                    },
                    isNumber: false,
                    valid: (val) {
                      return validInput(val!, 5, 30, "password");
                    },
                    mycontroller: controller.password,
                    hinttext: "13".tr,
                    iconData: Icons.lock_outline,
                    labeltext: "19".tr,
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.goToForgetPassword();
                  },
                  child: Text("14".tr, textAlign: TextAlign.right),
                ),
                CustomButtomAuth(
                  text: "15".tr,
                  onPressed: () {
                    controller.login();
                  },
                ),
                const SizedBox(height: 40),
                CustomTextSignUpOrSignIn(
                  textone: "16".tr,
                  texttwo: "17".tr,
                  onTap: () {
                    controller.goToSignUp();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
