import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/favorite_controller.dart';
import 'package:sifonet/controller/offers_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/view/screen/home.dart';
import 'package:sifonet/view/widget/customappbar.dart';
import 'package:sifonet/view/widget/offers/customitemsoffers.dart';

class OffersView extends StatelessWidget {
  const OffersView({super.key});

  @override
  Widget build(BuildContext context) {
    FavoriteController controllerFav = Get.put(FavoriteController());
    return GetBuilder<OffersController>(
      init: OffersController(),
      builder: (controller) => Scaffold(
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 10),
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
              SizedBox(height: 20),
              Text(
                "filter_by_reduction".tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "tap_offer_filter".tr,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _OfferFilterChip(
                      label: "all_products".tr,
                      selected: controller.selectedFilter == 'all',
                      onTap: () => controller.applyFilter('all'),
                    ),
                    _OfferFilterChip(
                      label: "offer_high_reduction".tr,
                      selected: controller.selectedFilter == 'high',
                      onTap: () => controller.applyFilter('high'),
                    ),
                    _OfferFilterChip(
                      label: "offer_medium_reduction".tr,
                      selected: controller.selectedFilter == 'medium',
                      onTap: () => controller.applyFilter('medium'),
                    ),
                    _OfferFilterChip(
                      label: "offer_low_reduction".tr,
                      selected: controller.selectedFilter == 'low',
                      onTap: () => controller.applyFilter('low'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              !controller.isSearch
                  ? HandlingDataView(
                      statusRequest: controller.statusRequest,
                      widget: ListView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: controller.filteredData.length,
                        itemBuilder: (context, index) => CustomListItemsoffer(
                          itemsModel: controller.filteredData[index],
                        ),
                      ),
                    )
                  : ListItemsSearch(listdatamodel: controller.listdata),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OfferFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
