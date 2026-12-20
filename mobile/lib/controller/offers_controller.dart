import 'package:flutter/widgets.dart';
import 'package:sifonet/controller/home_controller.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/offers_data.dart';
import 'package:get/get.dart';
import 'package:sifonet/data/model/itemsmodel.dart';

class OffersController extends SearchMixController {
  OfferData offerData = OfferData(Get.find());
  MyServices myServices = Get.find();

  List<ItemsModel> data = [];
  List<ItemsModel> filteredData = [];

  late StatusRequest statusRequest;
  String selectedFilter = 'all';

  void applyFilter(String filter) {
    selectedFilter = filter;
    _refreshFilteredData();
    update();
  }

  void _refreshFilteredData() {
    filteredData = List<ItemsModel>.from(data);

    switch (selectedFilter) {
      case 'high':
        filteredData = filteredData
            .where((item) => (item.itemsDiscount ?? 0) >= 30)
            .toList();
        break;
      case 'medium':
        filteredData = filteredData
            .where(
              (item) =>
                  (item.itemsDiscount ?? 0) >= 10 &&
                  (item.itemsDiscount ?? 0) < 30,
            )
            .toList();
        break;
      case 'low':
        filteredData = filteredData
            .where(
              (item) =>
                  (item.itemsDiscount ?? 0) > 0 &&
                  (item.itemsDiscount ?? 0) < 10,
            )
            .toList();
        break;
      case 'all':
      default:
        break;
    }
  }

  Future<void> getData() async {
    statusRequest = StatusRequest.loading;
    data.clear();

    var response = await offerData.getData(
      myServices.sharedPreferences.getString("id") ?? "",
    );

    print("=============================== Controller $response ");

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        List listdata2 = response['data'];

        data.addAll(listdata2.map((e) => ItemsModel.fromJson(e)));
        _refreshFilteredData();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  @override
  void onInit() {
    search = TextEditingController();
    getData();
    super.onInit();
  }
}
