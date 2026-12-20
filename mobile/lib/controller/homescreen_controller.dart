import 'package:sifonet/view/screen/home.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/view/screen/notification.dart';
import 'package:sifonet/view/screen/offers.dart';
import 'package:sifonet/view/screen/settings.dart';

abstract class HomeScreenController extends GetxController {
  changePage(int currentpage);
}

class HomeScreenControllerImp extends HomeScreenController {
  int currentpage = 0;

  List<Widget> listPage = [
    const HomePage(),
    NotificationView(),
    OffersView(),
    Settings(),
  ];

  // ✅ متوافق 100% مع CustomBottomAppBarHome
  List bottomappbar = [
    {"title": "home", "icon": Icons.home},
    {"title": "notification", "icon": Icons.notifications_active_outlined},
    {"title": "offers", "icon": Icons.offline_bolt_outlined},
    {"title": "settings", "icon": Icons.settings},
  ];

  @override
  changePage(int i) {
    currentpage = i;
    update();
  }
}
