import 'package:sifonet/controller/myfavoritecontroller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/view/widget/customappbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/view/widget/myfavorite/customlistfavoriteitems.dart';

class MyFavorite extends StatelessWidget {
  const MyFavorite({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(MyFavoriteController());
    return Scaffold(
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: GetBuilder<MyFavoriteController>(
          builder: ((controller) => ListView(
            children: [
              // CustomAppBar(
              //   titleappbar: "Find Product",
              //   onPressedSearch: () {},
              //   onPressedIconFavorite: () {
              //     Get.toNamed(AppRoute.myfavroite);
              //   },
              // ),
              SizedBox(height: 20),
              HandlingDataView(
                statusRequest: controller.statusRequest,
                widget: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.data.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.6, // ⭐ مهم جدًا
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    return CustomListFavoriteItems(
                      itemsModel: controller.data[index],
                    );
                  },
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }
}
