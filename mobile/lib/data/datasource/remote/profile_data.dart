import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class ProfileData {
  final Crud crud;

  ProfileData(this.crud);

  Future<Map<String, dynamic>> updateProfile(
    String id,
    String username,
    String email,
    String phone,
  ) async {
    final response = await crud.postData(AppLink.profileUpdate, {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
    });

    return response.fold(
      (l) => <String, dynamic>{
        'status': 'fail',
        'message': 'NETWORK_OR_SERVER_ERROR',
      },
      (r) => Map<String, dynamic>.from(r),
    );
  }
}
