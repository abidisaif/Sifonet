import 'package:sifonet/controller/items_controller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/data/model/categoriesmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ListCategoriesItems extends GetView<ItemsControllerImp> {
  const ListCategoriesItems({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemCount: controller.categories.length + 1,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          if (index == 0) {
            return AllCategories(i: 0);
          }

          return Categories(
            i: index,
            categoriesModel: CategoriesModel.fromJson(
              controller.categories[index - 1],
            ),
          );
        },
      ),
    );
  }
}

class AllCategories extends GetView<ItemsControllerImp> {
  final int? i;
  const AllCategories({super.key, required this.i});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        controller.changeCat(i!, "");
      },
      child: Column(
        children: [
          GetBuilder<ItemsControllerImp>(
            builder: (controller) => Container(
              padding: const EdgeInsets.only(right: 10, left: 10, bottom: 5),
              decoration: controller.selectedCat == i
                  ? const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    )
                  : null,
              child: Text(
                "all_products".tr,
                style: const TextStyle(fontSize: 20, color: AppColor.grey2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Categories extends GetView<ItemsControllerImp> {
  final CategoriesModel categoriesModel;
  final int? i;
  const Categories({super.key, required this.categoriesModel, required this.i});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // controller.goToItems(controller.categories, i!);
        controller.changeCat(i!, categoriesModel.categoriesId!);
      },
      child: Column(
        children: [
          GetBuilder<ItemsControllerImp>(
            builder: (controller) => Container(
              padding: EdgeInsets.only(right: 10, left: 10, bottom: 5),
              decoration: controller.selectedCat == i
                  ? BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    )
                  : null,
              child: Text(
                localizedText(
                  categoriesModel.categoriesName,
                  categoriesModel.categoriesNameAr,
                ),
                style: const TextStyle(fontSize: 20, color: AppColor.grey2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
