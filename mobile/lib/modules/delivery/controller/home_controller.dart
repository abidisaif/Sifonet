import 'package:flutter/cupertino.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/home_data.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/data/model/itemsmodel.dart';

abstract class HomeController extends SearchMixController {}

class HomeControllerImp extends HomeController {}

class SearchMixController extends GetxController {
  // TextEditingController? search;

  // List<ItemsModel> listdata = [];
  // late StatusRequest statusRequest;
  // HomeData homedata = HomeData(Get.find());

  // bool isSearch = false;

  // searchData() async {
  //   statusRequest = StatusRequest.loading;
  //   var response = await homedata.searchData(search!.text);
  //   statusRequest = handlingData(response);

  //   if (StatusRequest.success == statusRequest &&
  //       response['status'] == "success") {
  //     listdata.clear();
  //     List responsedata = response['data'];
  //     listdata.addAll(responsedata.map((e) => ItemsModel.fromJson(e)));
  //   }
  //   update();
  // }

  // checkSearch(String val) {
  //   if (val.isEmpty) {
  //     statusRequest = StatusRequest.none;
  //     isSearch = false;
  //   }
  //   update();
  // }

  // onSearchItems() {
  //   if (search!.text.isEmpty) return;
  //   isSearch = true;
  //   searchData();
  // }
}

