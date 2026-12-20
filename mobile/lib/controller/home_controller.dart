import 'package:flutter/cupertino.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/home_data.dart';
import 'package:sifonet/data/datasource/remote/producers_data.dart';
import 'package:get/get.dart';
import 'package:sifonet/data/model/itemsmodel.dart';

abstract class HomeController extends SearchMixController {
  initialData();
  getdata();
  goToItems(List categories, int selectedCat, String categoryid);
}

class HomeControllerImp extends HomeController {
  MyServices myServices = Get.find();

  String? username;
  String? id;
  String titleHomeCard = "";
  String bodyHomeCard = "";
  String deliveryTime = "";

  HomeData homedata = HomeData(Get.find());
  ProducersData producersData = ProducersData(Get.find());

  // List data = [];
  List categories = [];
  List items = [];
  List settingsdata = [];
  List producers = [];
  // List items = [];

  @override
  initialData() {
    username = myServices.sharedPreferences.getString("username");
    id = myServices.sharedPreferences.getString("id");
  }

  @override
  void onInit() {
    search = TextEditingController();
    getdata();
    initialData();
    super.onInit();
  }

  @override
  getdata() async {
    statusRequest = StatusRequest.loading;
    titleHomeCard = "home_card_title".tr;
    bodyHomeCard = "home_card_body".tr;
    var response = await homedata.getData();
    print("=============================== Controller $response ");
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        categories.clear();
        items.clear();
        settingsdata.clear();
        categories.addAll(response['categories']);
        items.addAll(response['items']);
        settingsdata.addAll(response['settings']);
        if (settingsdata.isNotEmpty) {
          deliveryTime = settingsdata[0]['settings_deliverytime'].toString();

          myServices.sharedPreferences.setString("deliveryTime", deliveryTime);
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }

    var producersResponse = await producersData.getData();
    if (producersResponse is Map && producersResponse['status'] == 'success') {
      producers.clear();
      producers.addAll(producersResponse['data']);
    }
    update();
  }

  @override
  goToItems(List categories, int selectedCat, String catid) {
    Get.toNamed(
      AppRoute.items,
      arguments: {
        "categories": categories,
        "selectedcat": selectedCat,
        "catid": catid,
      },
    );
  }

  goToPageProductDetails(itemsModel) {
    Get.toNamed("productdetails", arguments: {"itemsmodel": itemsModel});
  }
}

class SearchMixController extends GetxController {
  TextEditingController? search;

  List<ItemsModel> listdata = [];
  late StatusRequest statusRequest;
  HomeData homedata = HomeData(Get.find());

  bool isSearch = false;

  searchData() async {
    statusRequest = StatusRequest.loading;
    var response = await homedata.searchData(search!.text);
    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest &&
        response['status'] == "success") {
      listdata.clear();
      List responsedata = response['data'];
      listdata.addAll(responsedata.map((e) => ItemsModel.fromJson(e)));
    }
    update();
  }

  checkSearch(String val) {
    if (val.isEmpty) {
      statusRequest = StatusRequest.none;
      isSearch = false;
    }
    update();
  }

  onSearchItems() {
    if (search!.text.isEmpty) return;
    isSearch = true;
    searchData();
  }
}
