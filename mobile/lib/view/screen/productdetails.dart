import 'package:sifonet/controller/productdetails_controller.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/view/widget/productdetails/priceandcount.dart';
import 'package:sifonet/view/widget/productdetails/toppageproductdetails.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductDetails extends StatelessWidget {
  const ProductDetails({super.key});

  @override
  Widget build(BuildContext context) {
    ProductDetailsControllerImp controller = Get.put(
      ProductDetailsControllerImp(),
    );
    return Scaffold(
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        height: 40,
        child: MaterialButton(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          color: AppColor.secondColor,
          onPressed: () {
            Get.toNamed(AppRoute.cart);
          },
          child: Text(
            "go_to_cart".tr,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: GetBuilder<ProductDetailsControllerImp>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: ListView(
            children: [
              const TopProductPageDetails(),
              const SizedBox(height: 100),
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedText(
                        controller.itemsModel.itemsName,
                        controller.itemsModel.itemsNameAr,
                      ),
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        color: AppColor.fourthColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    PriceAndCountItems(
                      onAdd: () {
                        controller.add();
                      },
                      onRemove: () {
                        controller.remove();
                      },
                      price: "${controller.itemsModel.itemsPriceDiscount}",
                      count: "${controller.countitems}",
                    ),
                    const SizedBox(height: 10),
                    Text(
                      List.filled(
                        5,
                        localizedText(
                          controller.itemsModel.itemsDesc,
                          controller.itemsModel.itemsDescAr,
                        ),
                      ).join(' '),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 10),
                    // Text(
                    //   "Color",
                    //   style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    //     color: AppColor.fourthColor,
                    //   ),
                    // ),
                    // const SizedBox(height: 10),
                    // const SubitemsList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
