import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class OfferData {
  Crud crud;

  OfferData(this.crud);

  getData(String userid) async {
    var response = await crud.postData(AppLink.offers, {"userid": userid});
    return response.fold((l) => l, (r) => r);
  }
}
