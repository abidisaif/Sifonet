import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class SignupData {
  Crud crud;
  SignupData(this.crud);
  Future<Object> postdata(
    String username,
    String password,
    String email,
    String phone,
  ) async {
    var response = await crud.postData(AppLink.signUp, {
      "username": username,
      "password": password,
      "email": email,
      "phone": phone,
    });
    return response.fold((l) => l, (r) => r);
  }
}

