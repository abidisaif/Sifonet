import 'package:sifonet/modules/delivery/controller/homescreen_controller.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/view/widget/home/custombuttonappbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomBottomAppBarHome extends StatelessWidget {
  const CustomBottomAppBarHome({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeScreenControllerImp>(
      builder: (controller) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColor.thirdColor),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(
              children: [
                ...List.generate(controller.bottomappbar.length, (index) {
                  return Expanded(
                    child: CustomButtonAppBar(
                      textbutton:
                          controller.bottomappbar[index]['title'] as String,
                      icondata: controller.bottomappbar[index]['icon'],
                      onPressed: () => controller.changePage(index),
                      active: controller.currentpage == index,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
