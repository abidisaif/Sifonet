import 'package:sifonet/controller/favorite_controller.dart';
import 'package:sifonet/controller/items_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/data/model/itemsmodel.dart';
import 'package:sifonet/view/screen/home.dart';
import 'package:sifonet/view/widget/customappbar.dart';
import 'package:sifonet/view/widget/items/customlistitems.dart';
import 'package:sifonet/view/widget/items/listcategoirseitems.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Items extends StatelessWidget {
  const Items({super.key});

  @override
  Widget build(BuildContext context) {
    ItemsControllerImp controller = Get.put(ItemsControllerImp());

    FavoriteController controllerFav = Get.put(FavoriteController());

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(15),
        child: ListView(
          children: [
            CustomAppBar(
              mycontroller: controller.search!,
              titleappbar: "find_product".tr,
              // onPressedIcon: () {},
              onPressedSearch: () {
                controller.onSearchItems();
              },

              onChanged: (val) {
                controller.checkSearch(val);
              },

              onPressedIconFavorite: () {
                Get.toNamed(AppRoute.myfavroite);
              },
            ),

            const SizedBox(height: 20),
            Text(
              "filter_by_category".tr,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "tap_category_to_filter".tr,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            const ListCategoriesItems(),
            GetBuilder<ItemsControllerImp>(
              builder: (controller) => HandlingDataView(
                statusRequest: controller.statusRequest,
                widget: !controller.isSearch
                    ? GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.data.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.7,
                            ),
                        itemBuilder: (BuildContext context, index) {
                          controllerFav.isFavorite[controller
                                  .data[index]['items_id']] =
                              controller.data[index]['favorite'];
                          return CustomListItems(
                            itemsModel: ItemsModel.fromJson(
                              controller.data[index],
                            ),
                          );
                        },
                      )
                    : ListItemsSearch(listdatamodel: controller.listdata),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
