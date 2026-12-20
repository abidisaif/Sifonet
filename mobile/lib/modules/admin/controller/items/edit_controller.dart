import 'dart:io';

import 'package:sifonet/modules/admin/controller/items/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/core/functions/uploadfile.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/categories_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/items_data.dart';
import 'package:sifonet/modules/admin/data/model/categoriesmodel.dart';
import 'package:sifonet/modules/admin/data/model/itemsmodel.dart';
import 'package:drop_down_list/drop_down_list.dart';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemsEditController extends GetxController {
  ItemsData itemsData = ItemsData(Get.find());

  List<SelectedListItem> dropdownlist = [];
  List<CategoriesModel> categories = [];

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController namear;
  late TextEditingController desc;
  late TextEditingController descar;
  late TextEditingController count;
  late TextEditingController price;
  late TextEditingController discount;

  TextEditingController? catname;
  TextEditingController? catid;

  StatusRequest? statusRequest = StatusRequest.none;

  File? file;

  // âœ… Ø§Ù„Ù…ÙˆØ¯Ø§Ù„ Ø§Ù„Ø­Ø§Ù„ÙŠ (item)
  ItemsModel? itemsModel;

  // ================= IMAGE =================
  showoptionImage() {
    showBottomMenu(chooseImageCamera, chooseImageGallery);
  }

  chooseImageCamera() async {
    file = await imageUploadCamera();
    update();
  }

  chooseImageGallery() async {
    file = await fileUploadGallery(false);
    update();
  }

  // ================= EDIT =================
  Future<void> editData() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      Map<String, dynamic> data = {
        "id": itemsModel!.itemsId.toString(), // âœ… Ù…Ù‡Ù…
        "name": name.text,
        "namear": namear.text,
        "desc": desc.text,
        "descar": descar.text,
        "count": count.text,
        "price": price.text,
        "discount": discount.text,
        "catid": catid!.text,
        "imageold": itemsModel?.itemsImage ?? "", // âœ… Ù…Ù‡Ù…
      };

      // ðŸ‘‡ debug
      print("=========== EDIT DATA ===========");
      print(data);
      print("================================");

      var response = await itemsData.edit(data, file);

      print("=============================== $response");

      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == "success") {
          Get.offNamed(AppRoute.itemsview);
          Get.find<ItemsController>().getData();
        } else {
          statusRequest = StatusRequest.failure;
        }
      }

      update();
    }
  }

  // ================= GET CATEGORIES =================
  Future<void> getCategories() async {
    CategoriesData categoriesData = CategoriesData(Get.find());

    statusRequest = StatusRequest.loading;
    update();

    var response = await categoriesData.get();

    print("=============================== $response");

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        List listdata = response['data'];

        categories = listdata.map((e) => CategoriesModel.fromJson(e)).toList();

        dropdownlist.clear();

        for (var item in categories) {
          dropdownlist.add(SelectedListItem(data: item.categoriesName!));
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }

    update();
  }

  // ================= INIT =================
  @override
  void onInit() {
    itemsModel = Get.arguments['itemsModel']; // âœ… Ù…Ù‡Ù…

    getCategories();

    name = TextEditingController(text: itemsModel!.itemsName);
    namear = TextEditingController(text: itemsModel!.itemsNameAr);
    desc = TextEditingController(text: itemsModel!.itemsDesc);
    descar = TextEditingController(text: itemsModel!.itemsDescAr);
    price = TextEditingController(text: itemsModel!.itemsPrice.toString());
    count = TextEditingController(text: itemsModel!.itemsCount.toString());
    discount = TextEditingController(
      text: itemsModel!.itemsDiscount.toString(),
    );

    catid = TextEditingController(text: itemsModel!.categoriesId);
    catname = TextEditingController(text: itemsModel!.categoriesName);

    super.onInit();
  }

  // ================= DROPDOWN =================
  showDropdown(context) {
    DropDownState(
      dropDown: DropDown(
        data: dropdownlist,
        onSelected: (selectedItems) {
          SelectedListItem selected = selectedItems[0];

          // Ø§Ù„Ø§Ø³Ù…
          catname!.text = selected.data;

          // Ù†Ù„Ù‚Ù‰ index
          int index = dropdownlist.indexWhere(
            (element) => element.data == selected.data,
          );

          // Ù†Ø¬ÙŠØ¨ id
          catid!.text = categories[index].categoriesId!;

          print("=========== SELECTED CATEGORY ===========");
          print("Name: ${catname!.text}");
          print("ID: ${catid!.text}");
          print("========================================");
        },
      ),
    ).showModal(context);
  }
}

