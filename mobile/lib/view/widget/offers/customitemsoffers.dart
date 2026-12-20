import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/favorite_controller.dart';

import 'package:sifonet/controller/offers_controller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/core/constant/imgaeasset.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/data/model/itemsmodel.dart';
import 'package:sifonet/linkapi.dart';
import 'package:flutter/material.dart';

class CustomListItemsoffer extends GetView<OffersController> {
  final ItemsModel itemsModel;
  const CustomListItemsoffer({super.key, required this.itemsModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.toNamed(
          AppRoute.productdetails,
          arguments: {"itemsmodel": itemsModel},
        );
      },
      child: Card(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 120,
                    width: double.infinity,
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
