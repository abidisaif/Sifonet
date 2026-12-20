import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class CouponData {
  Crud crud;
  CouponData(this.crud);

  getData() async {
    var response = await crud.postData(AppLink.couponview, {});
    return response.fold((l) => l, (r) => r);
  }
}
