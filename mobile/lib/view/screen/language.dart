import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/localization/changelocal.dart';
import 'package:sifonet/view/widget/language/custombuttomlang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Language extends StatelessWidget {
  const Language({super.key});

  @override
  Widget build(BuildContext context) {
    final LocaleController controller = Get.find<LocaleController>();

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "1".tr,
              style: Theme.of(context).textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            CustomButtonLang(
              textbutton: "Ar",
              onPressed: () {
                controller.changeLang("ar");
                Get.offNamed(AppRoute.onBoarding);
              },
            ),
            const SizedBox(height: 10),
            CustomButtonLang(
              textbutton: "En",
              onPressed: () {
                controller.changeLang("en");
                Get.offNamed(AppRoute.onBoarding);
              },
            ),
          ],
        ),
      ),
    );
  }
}
