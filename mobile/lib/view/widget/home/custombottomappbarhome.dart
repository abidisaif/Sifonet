import 'package:sifonet/controller/homescreen_controller.dart';
import 'package:sifonet/view/widget/home/custombuttonappbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomBottomAppBarHome extends StatelessWidget {
  const CustomBottomAppBarHome({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeScreenControllerImp>(
      builder: (controller) => BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            ...List.generate(controller.bottomappbar.length + 1, (index) {
              // ضبط الـ index بسبب الفراغ الأوسط
              int i = index > 2 ? index - 1 : index;

              // الفراغ الأوسط للـ FAB
              if (index == 2) {
                return const SizedBox(width: 60);
              }

              final String titleKey =
                  controller.bottomappbar[i]['title'] as String;
              final IconData iconData =
                  controller.bottomappbar[i]['icon'] as IconData;

              return Expanded(
                child: CustomButtonAppBar(
                  textbutton: titleKey.tr,
                  icondata: iconData,
                  onPressed: () => controller.changePage(i),
                  active: controller.currentpage == i,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
