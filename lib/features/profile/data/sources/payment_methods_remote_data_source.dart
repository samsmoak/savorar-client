import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/payment_method.dart';

class PaymentMethodsRemoteDataSource {
  PaymentMethodsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<PaymentMethodInfo>> list() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.myPaymentMethods,
    );
    final list = res.data?['payment_methods'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(PaymentMethodInfo.fromJson)
        .toList(growable: false);
  }

  Future<String> createSetupIntent() async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.myPaymentMethodSetupIntent,
    );
    return res.data?['client_secret'] as String? ?? '';
  }

  Future<void> detach(String id) async {
    await _client.delete<void>(ApiEndpoints.myPaymentMethodById(id));
  }
}
