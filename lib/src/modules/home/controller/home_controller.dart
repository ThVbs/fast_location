// ignore_for_file: library_private_types_in_public_api
import 'package:mobx/mobx.dart';
import '../model/address_model.dart';
import '../service/cep_service.dart';

part 'home_controller.g.dart';

class HomeController = _HomeControllerBase with _$HomeController;

abstract class _HomeControllerBase with Store {
  final CepService service;

  _HomeControllerBase(this.service);

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @observable
  AddressModel? lastAddress;

  @action
  Future<void> searchCep(String cep) async {
    isLoading = true;
    errorMessage = null;
    lastAddress = null;

    try {
      final result = await service.searchAndSaveCep(cep);
      lastAddress = result;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
    }
  }
}