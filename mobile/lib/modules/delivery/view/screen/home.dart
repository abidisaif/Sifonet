import 'package:cached_network_image/cached_network_image.dart';
import 'package:sifonet/modules/delivery/controller/home_controller.dart';
import 'package:sifonet/modules/delivery/core/class/handlingdataview.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/data/model/itemsmodel.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    HomeControllerImp controller = Get.put(HomeControllerImp());
    return GetBuilder<HomeControllerImp>(
      builder: (controller) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: ListView(children: [
           
          ],
        ),
      ),
    );
  }
}

