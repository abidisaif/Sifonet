import 'dart:io';

import 'package:sifonet/modules/admin/controller/items/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/core/functions/uploadfile.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/categories_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/items_data.dart';
import 'package:sifonet/modules/admin/data/model/categoriesmodel.dart';
import 'package:drop_down_list/drop_down_list.dart';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemsAddController extends GetxController {
  ItemsData itemsData = ItemsData(Get.find());

  List<SelectedListItem> dropdownlist = [];
  List<CategoriesModel> categories =
      []; // âœ… Ù†Ø®Ø²Ù† Ø§Ù„Ø¯Ø§ØªØ§ Ø§Ù„Ø£ØµÙ„ÙŠØ©

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  late TextEditingController dropdownname;
  late TextEditingController dropdownid;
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

  // ================= ADD =================
  Future<void> addData() async {
    if (formState.currentState!.validate()) {
      if (file == null) {
        Get.snackbar("error".tr, "please_choose_image".tr);
        return;
      }

      statusRequest = StatusRequest.loading;
      update();

      Map<String, dynamic> data = {
        "name": name.text,
        "namear": namear.text,
        "desc": desc.text,
        "descar": descar.text,
        "count": count.text,
        "price": price.text,
        "discount": discount.text,
        "catid": catid!.text, // âœ… Ù…Ù‡Ù…
        "datenow": DateTime.now().toString(),
      };

      var response = await itemsData.add(data, file!);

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
          dropdownlist.add(
            SelectedListItem(
              data: item.categoriesName!, // ðŸ‘ˆ Ø§Ù„Ø§Ø³Ù…
            ),
          );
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
    getCategories();

    name = TextEditingController();
    namear = TextEditingController();
    desc = TextEditingController();
    descar = TextEditingController();
    price = TextEditingController();
    count = TextEditingController();
    discount = TextEditingController();

    dropdownname = TextEditingController();
    dropdownid = TextEditingController();

    catid = TextEditingController();
    catname = TextEditingController();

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
          dropdownname.text = selected.data;

          // Ù†Ù„Ù‚Ù‰ index Ø§Ù„ØµØ­ÙŠØ­
          int index = dropdownlist.indexWhere(
            (element) => element.data == selected.data,
          );

          // Ù†Ø¬ÙŠØ¨ id Ù…Ù† Ø§Ù„Ù‚Ø§Ø¦Ù…Ø© Ø§Ù„Ø£ØµÙ„ÙŠØ©
          catid!.text = categories[index].categoriesId!;
          catname!.text = categories[index].categoriesName!;

          print("=========== SELECTED CATEGORY ===========");
          print("Name: ${catname!.text}");
          print("ID: ${catid!.text}");
          print("========================================");
        },
      ),
    ).showModal(context);
  }
}
