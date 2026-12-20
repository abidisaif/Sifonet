import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class CouponData {
  final Crud crud;

  CouponData(this.crud);

  getData() async {
    var response = await crud.postData(AppLink.couponview, {});
    return response.fold((l) => l, (r) => r);
  }

  add(Map data) async {
    var response = await crud.postData(AppLink.couponadd, data);
    return response.fold((l) => l, (r) => r);
  }

  edit(Map data) async {
    var response = await crud.postData(AppLink.couponedit, data);
    return response.fold((l) => l, (r) => r);
  }

  delete(Map data) async {
    var response = await crud.postData(AppLink.coupondelete, data);
    return response.fold((l) => l, (r) => r);
  }
}
