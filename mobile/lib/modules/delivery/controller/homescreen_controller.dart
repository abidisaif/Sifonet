import 'package:sifonet/modules/delivery/view/screen/orders/accepted.dart';
import 'package:sifonet/modules/delivery/controller/orders/accepted_controller.dart';
import 'package:sifonet/modules/delivery/controller/orders/pending_controller.dart';
import 'package:sifonet/modules/delivery/view/screen/orders/pending.dart';
import 'package:sifonet/modules/delivery/view/screen/settings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class HomeScreenController extends GetxController {
  changePage(int currentpage);
}

class HomeScreenControllerImp extends HomeScreenController {
  int currentpage = 0;

  List<Widget> listPage = [
    const OrdersPending(),
    const OrdersAccepted(),
    const SettingsScreen(),
  ];

  // âœ… Ù…ØªÙˆØ§ÙÙ‚ 100% Ù…Ø¹ CustomBottomAppBarHome
  List bottomappbar = [
    {"title": "46", "icon": Icons.home},
    {"title": "47", "icon": Icons.add_shopping_cart_outlined},
    {"title": "48", "icon": Icons.settings},
  ];

  @override
  changePage(int i) {
    currentpage = i;

    if (i == 0) {
      if (Get.isRegistered<OrdersPendingController>()) {
        Get.find<OrdersPendingController>().refrehOrder();
      }
    } else if (i == 1) {
      if (Get.isRegistered<OrdersAcceptedController>()) {
        Get.find<OrdersAcceptedController>().refrehOrder();
      }
    }

    update();
  }
}
