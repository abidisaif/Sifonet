import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/myfavoritecontroller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/data/model/myfavorite.dart';
import 'package:sifonet/linkapi.dart';

class CustomListFavoriteItems extends StatelessWidget {
  final MyFavoriteModel itemsModel;

  const CustomListFavoriteItems({Key? key, required this.itemsModel})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  "${AppLink.imagestItems}/${itemsModel.itemsImage}",
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),

            const SizedBox(height: 6),

            /// NAME
            Text(
              localizedText(itemsModel.itemsName, itemsModel.itemsNameAr),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            /// PRICE + DELETE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${itemsModel.itemsPrice} ${"currency_tnd".tr}",
                  style: const TextStyle(
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    Get.find<MyFavoriteController>().deleteFromFavorite(
                      itemsModel.favoriteId!,
                    );
                  },
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
