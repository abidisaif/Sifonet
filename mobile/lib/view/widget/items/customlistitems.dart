import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:sifonet/controller/favorite_controller.dart';
import 'package:sifonet/controller/items_controller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/core/constant/imgaeasset.dart';
import 'package:sifonet/data/model/itemsmodel.dart';
import 'package:sifonet/linkapi.dart';
import 'package:flutter/material.dart';

class CustomListItems extends GetView<ItemsControllerImp> {
  final ItemsModel itemsModel;
  const CustomListItems({super.key, required this.itemsModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        controller.goToPageProductDetails(itemsModel);
      },
      child: Card(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔵 أهم شيء: Expanded يمنع Overflow داخل Grid
                  Expanded(
                    child: CachedNetworkImage(
                      imageUrl:
                          "${AppLink.imagestItems}/${itemsModel.itemsImage!}",
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // اسم المنتوج
                  Text(
                    localizedText(itemsModel.itemsName, itemsModel.itemsNameAr),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColor.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // التقييم
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 5),
                        child: Icon(Icons.timer_sharp, color: AppColor.grey),
                      ),
                      Text(
                        "${controller.deleverytime} Min",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: "sans"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // السعر + القلب
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${itemsModel.itemsPriceDiscount} ${"currency_tnd".tr}",
                        style: TextStyle(
                          color: AppColor.primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      GetBuilder<FavoriteController>(
                        builder: (controller) => IconButton(
                          onPressed: () {
                            if (controller.isFavorite[itemsModel.itemsId] ==
                                1) {
                              controller.setFavorite(itemsModel.itemsId, 0);
                              controller.removeFavorite(itemsModel.itemsId!);
                            } else {
                              controller.setFavorite(itemsModel.itemsId, 1);
                              controller.addFavorite(itemsModel.itemsId!);
                            }
                          },
                          icon: Icon(
                            controller.isFavorite[itemsModel.itemsId] == 1
                                ? Icons.favorite
                                : Icons.favorite_border_outlined,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (itemsModel.itemsDiscount != 0)
              Positioned(
                top: 4,
                left: 4,
                child: Image.asset(AppImageAsset.saleOne, width: 40),
              ),
          ],
        ),
      ),
    );
  }
}
