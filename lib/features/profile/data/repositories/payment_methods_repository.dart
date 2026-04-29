import '../models/payment_method.dart';
import '../sources/payment_methods_remote_data_source.dart';

class PaymentMethodsRepository {
  PaymentMethodsRepository(this._remote);
  final PaymentMethodsRemoteDataSource _remote;

  Future<List<PaymentMethodInfo>> list() => _remote.list();
  Future<String> createSetupIntent() => _remote.createSetupIntent();
  Future<void> detach(String id) => _remote.detach(id);
}
