import 'package:sifonet/modules/admin/view/screen/orders/accepted.dart';
import 'package:sifonet/modules/admin/view/screen/orders/archive.dart';
import 'package:sifonet/modules/admin/view/screen/orders/pending.dart';
import 'package:sifonet/modules/admin/controller/orders/accepted_controller.dart';
import 'package:sifonet/modules/admin/controller/orders/archive_controller.dart';
import 'package:sifonet/modules/admin/controller/orders/pending_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class OrderScreenController extends GetxController {
  changePage(int currentpage);
}

class OrderScreenControllerImp extends OrderScreenController {
  int currentpage = 0;

  List<Widget> listPage = [
    const OrdersPending(),
    const OrdersAccepted(),
    const OrdersArchiveView(),
  ];

  // âœ… Ù…ØªÙˆØ§ÙÙ‚ 100% Ù…Ø¹ CustomBottomAppBarHome
  List bottomappbar = [
    {"title": "orders_pending_tab".tr, "icon": Icons.home},
    {
      "title": "orders_accepted_tab".tr,
      "icon": Icons.add_shopping_cart_outlined,
    },
    {"title": "orders_archive_tab".tr, "icon": Icons.archive_outlined},
  ];

  @override
  changePage(int i) {
    currentpage = i;
    update();

    if (i == 0 && Get.isRegistered<OrdersPendingController>()) {
      Get.find<OrdersPendingController>().getOrders();
    } else if (i == 1 && Get.isRegistered<OrdersAcceptedController>()) {
      Get.find<OrdersAcceptedController>().getOrders();
    } else if (i == 2 && Get.isRegistered<OrdersArchiveController>()) {
      Get.find<OrdersArchiveController>().getOrders();
    }
  }
}
