import 'dart:io';

import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class ProducersData {
  Crud crud;
  ProducersData(this.crud);

  get() async {
    var response = await crud.postData(AppLink.producersview, {});
    return response.fold((l) => l, (r) => r);
  }

  add(Map data, File file) async {
    var response = await crud.addRequestWithImageOne(
      AppLink.producersadd,
      Map<String, dynamic>.from(data),
      file,
    );
    return response.fold((l) => l, (r) => r);
  }

  delete(Map data) async {
    var response = await crud.postData(AppLink.producersdelete, data);
    return response.fold((l) => l, (r) => r);
  }

  edit(Map data, [File? file]) async {
    var response;
    if (file == null) {
      response = await crud.postData(AppLink.producersedit, data);
    } else {
      response = await crud.addRequestWithImageOne(
        AppLink.producersedit,
        Map<String, dynamic>.from(data),
        file,
      );
    }
    return response.fold((l) => l, (r) => r);
  }
}
