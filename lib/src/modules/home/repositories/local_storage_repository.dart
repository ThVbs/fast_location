import 'package:hive/hive.dart';
import '../../../shared/storage/app_storage.dart';
import '../model/address_model.dart';

class LocalStorageRepository {
  final Box _box = Hive.box(AppStorage.boxName);

  Future<void> saveAddress(AddressModel address) async {
    final cleanCep = address.cep.replaceAll(RegExp(r'[^0-9]'), '');
    await _box.put(cleanCep, address.toJson());
  }

  AddressModel? getAddress(String cep) {
    final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');
    final data = _box.get(cleanCep);
    
    if (data != null) {
      return AddressModel.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  List<AddressModel> getAllAddresses() {
    return _box.values.map((e) {
      return AddressModel.fromJson(Map<String, dynamic>.from(e));
    }).toList();
  }
}