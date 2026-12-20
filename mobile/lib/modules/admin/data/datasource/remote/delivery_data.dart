import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class DeliveryData {
  Crud crud;
  DeliveryData(this.crud);

  getData() async {
    var response = await crud.postData(AppLink.deliveryview, {});
    return response.fold((l) => l, (r) => r);
  }

  add(Map data) async {
    var response = await crud.postData(AppLink.deliveryadd, data);
    return response.fold((l) => l, (r) => r);
  }

  edit(Map data) async {
    var response = await crud.postData(AppLink.deliveryedit, data);
    return response.fold((l) => l, (r) => r);
  }

  delete(Map data) async {
    var response = await crud.postData(AppLink.deliverydelete, data);
    return response.fold((l) => l, (r) => r);
  }

  approve(Map data) async {
    var response = await crud.postData(AppLink.deliveryapprove, data);
    return response.fold((l) => l, (r) => r);
  }
}

