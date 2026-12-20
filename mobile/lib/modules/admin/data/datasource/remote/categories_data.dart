import 'dart:io';

import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class CategoriesData {
  Crud crud;
  CategoriesData(this.crud);

  get() async {
    var response = await crud.postData(AppLink.categoriesview, {});
    return response.fold((l) => l, (r) => r);
  }

  add(Map data, File file) async {
    var response = await crud.addRequestWithImageOne(
      AppLink.categoriesadd,
      Map<String, dynamic>.from(data),
      file,
    );
    return response.fold((l) => l, (r) => r);
  }

  delete(Map data) async {
    var response = await crud.postData(AppLink.categoriesdelete, data);
    return response.fold((l) => l, (r) => r);
  }

  edit(Map data, [File? file]) async {
    var response;
    if (file == null) {
      response = await crud.postData(AppLink.categoriesedit, data);
    } else {
      response = await crud.addRequestWithImageOne(
        AppLink.categoriesedit,
        Map<String, dynamic>.from(data),
        file,
      );
    }
    return response.fold((l) => l, (r) => r);
  }
}

