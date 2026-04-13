import '../model/address_model.dart';
import '../repositories/cep_repository.dart';
import '../repositories/local_storage_repository.dart';

class CepService {
  final CepRepository apiRepository;
  final LocalStorageRepository localRepository;

  CepService({
    required this.apiRepository,
    required this.localRepository,
  });

  Future<AddressModel> searchAndSaveCep(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleanCep.length != 8) {
      throw Exception('CEP inválido. Digite 8 números.');
    }

    final localData = localRepository.getAddress(cleanCep);
    if (localData != null) {
      return localData;
    }

    final apiData = await apiRepository.fetchAddressByCep(cleanCep);
    
    if (apiData == null) {
      throw Exception('CEP não encontrado na base de dados.');
    }

    await localRepository.saveAddress(apiData);
    return apiData;
  }
}