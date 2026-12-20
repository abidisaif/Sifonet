import 'package:flutter/material.dart';
import 'package:sifonet/controller/favorite_controller.dart';
import 'package:sifonet/controller/home_controller.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/items_data.dart';
import 'package:get/get.dart';
import 'package:sifonet/data/model/itemsmodel.dart';

abstract class ItemsController extends GetxController {
  intialData();
  changeCat(int val, String catval);
  getItems(String? categoryid); // السماح بالقيمة الفارغة
  goToPageProductDetails(ItemsModel itemsModel);
}

class ItemsControllerImp extends SearchMixController {
  List categories = [];
  String? catid;
  int? selectedCat;

  List data = [];

  // تعيين قيمة افتراضية لتجنب LateInitializationError
  StatusRequest statusRequest = StatusRequest.none;
  MyServices myServices = Get.find();

  ItemsData testData = ItemsData(Get.find());
  String deleverytime = "";

  @override
  void onInit() {
    search = TextEditingController();
    intialData();
    super.onInit();
  }

  @override
  intialData() {
    deleverytime = myServices.sharedPreferences.getString("deliveryTime") ?? "";
    var args = Get.arguments ?? {}; // ← مهم جداً
    categories = args['categories'] ?? [];
    selectedCat = args['selectedcat'] ?? 0;
    catid = args['catid']?.toString() ?? "";

    getItems(catid);
  }

  @override
  changeCat(val, catval) {
    selectedCat = val;
    catid = catval;

    getItems(catid);

    update();
  }

  @override
  getItems(String? categoryid) async {
    data.clear();

    statusRequest = StatusRequest.loading;
    update();

    var response = await testData.getData(
      categoryid ?? "",
      myServices.sharedPreferences.getString("id")!,
    );
    print("=============================== Controller $response ");

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        data.addAll(response['data']);

        // ✅ مزامنة favorite مع السيرفر
        FavoriteController favController = Get.find();

        for (var item in response['data']) {
          favController.setFavorite(
            item['items_id'].toString(),
            item['favorite'].toString() == "1" ? 1 : 0,
          );
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }

    update();
  }

  @override
  goToPageProductDetails(itemsModel) {
    Get.toNamed("productdetails", arguments: {"itemsmodel": itemsModel});
  }
}
