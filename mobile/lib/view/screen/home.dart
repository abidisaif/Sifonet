import 'package:cached_network_image/cached_network_image.dart';
import 'package:sifonet/controller/favorite_controller.dart';
import 'package:sifonet/controller/home_controller.dart';
import 'package:sifonet/controller/offers_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/data/model/itemsmodel.dart';
import 'package:sifonet/linkapi.dart';
import 'package:sifonet/view/widget/customappbar.dart';
import 'package:sifonet/view/widget/home/customcardhome.dart';
import 'package:sifonet/view/widget/home/customtitlehome.dart';
import 'package:sifonet/view/widget/home/listcategorieshome.dart';
import 'package:sifonet/view/widget/home/listitemshome.dart';
import 'package:sifonet/view/widget/home/listproducershome.dart';
import 'package:sifonet/view/widget/offers/customitemsoffers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    HomeControllerImp controller = Get.put(HomeControllerImp());
    Get.put(FavoriteController());
    return GetBuilder<HomeControllerImp>(
      builder: (controller) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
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
              onPressedIconChat: () {
                Get.toNamed(AppRoute.chatbot);
              },
            ),

            HandlingDataView(
              statusRequest: controller.statusRequest,
              widget: !controller.isSearch
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomCardHome(
                          title: "home_card_title".tr,
                          body: "home_card_body".tr,
                        ),
                        CustomTitleHome(title: "categories".tr),
                        const ListCategoriesHome(),
                        CustomTitleHome(title: "top_selling".tr),
                        const ListItemsHome(),
                        CustomTitleHome(title: "offer".tr),
                        GetBuilder<OffersController>(
                          init: OffersController(),
                          builder: (offerController) => HandlingDataView(
                            statusRequest: offerController.statusRequest,
                            widget: SizedBox(
                              height: 260,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: offerController.data.length,
                                itemBuilder: (context, index) => SizedBox(
                                  width: 220,
                                  child: CustomListItemsoffer(
                                    itemsModel: offerController.data[index],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        CustomTitleHome(title: "producers_local".tr),
                        const ListProducersHome(),
                      ],
                    )
                  : ListItemsSearch(listdatamodel: controller.listdata),
            ),
          ],
        ),
      ),
    );
  }
}

class ListItemsSearch extends GetView<HomeControllerImp> {
  final List<ItemsModel> listdatamodel;
  const ListItemsSearch({Key? key, required this.listdatamodel})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: listdatamodel.length,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return InkWell(
          onTap: () {
            controller.goToPageProductDetails(listdatamodel[index]);
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 20),
            child: Card(
              child: Container(
                padding: EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: CachedNetworkImage(
                        imageUrl:
                            "${AppLink.imagestItems}/${listdatamodel[index].itemsImage}",
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: ListTile(
                        title: Text(
                          localizedText(
                            listdatamodel[index].itemsName,
                            listdatamodel[index].itemsNameAr,
                          ),
                        ),
                        subtitle: Text(
                          localizedText(
                            listdatamodel[index].categoriesName,
                            listdatamodel[index].categoriesNameAr,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
