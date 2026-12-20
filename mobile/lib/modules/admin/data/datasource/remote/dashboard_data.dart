import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class DashboardData {
  final Crud crud;

  DashboardData(this.crud);

  Future<dynamic> getStats() async {
    final response = await crud.postData(AppLink.dashboardStats, {});
    return response.fold((l) => l, (r) => r);
  }
}

