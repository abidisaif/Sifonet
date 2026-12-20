import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class ReportData {
  Crud crud;
  ReportData(this.crud);

  Future<dynamic> getStats({
    required String period,
    String? orderStatus,
    String? entityScope,
    String? productId,
    String? producerId,
  }) async {
    final Map<String, dynamic> payload = {'period': period};

    if (orderStatus != null && orderStatus.isNotEmpty && orderStatus != 'all') {
      payload['order_status'] = orderStatus;
    }
    if (entityScope != null && entityScope.isNotEmpty && entityScope != 'all') {
      payload['entity_scope'] = entityScope;
    }
    if (productId != null && productId.isNotEmpty && productId != 'all') {
      payload['product_id'] = productId;
    }
    if (producerId != null && producerId.isNotEmpty && producerId != 'all') {
      payload['producer_id'] = producerId;
    }

    var response = await crud.postData(AppLink.reportStats, payload);
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getInsights({required String period}) async {
    final Map<String, dynamic> payload = {'period': period};
    var response = await crud.postData(AppLink.analyticsInsights, payload);
    return response.fold((l) => l, (r) => r);
  }
}
