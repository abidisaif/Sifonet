import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class VerifyCodeForgetPasswordData {
  Crud crud;
  VerifyCodeForgetPasswordData(this.crud);

  Future postData(String email, String code) async {
    var response = await crud.postData(AppLink.verifycodeforgetpassword, {
      "email": email,
      "code": code,
    });
    return response.fold((l) => l, (r) => r);
  }
}

