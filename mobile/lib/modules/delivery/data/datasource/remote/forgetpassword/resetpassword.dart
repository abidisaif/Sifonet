import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class ResetPasswordData {
  Crud crud;
  ResetPasswordData(this.crud);

  postdata(String email, String password) async {
    var response = await crud.postData(AppLink.resetPassword, {
      "email": email.trim(),
      "password": password.trim(),
    });
    return response.fold((l) => l, (r) => r);
  }
}

