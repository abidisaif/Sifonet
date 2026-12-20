import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class OrdersArchiveData {
  Crud crud;
  OrdersArchiveData(this.crud);
  getData(String userid) async {
    var response = await crud.postData(AppLink.ordersarchive, {"id": userid});
    return response.fold((l) => l, (r) => r);
  }

  rating(String orderid, String comment, String rating) async {
    var response = await crud.postData(AppLink.rating, {
      "id": orderid,
      "rating": rating,
      "comment": comment,
    });
    return response.fold((l) => l, (r) => r);
  }
}
