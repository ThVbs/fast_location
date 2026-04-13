// ignore_for_file: library_private_types_in_public_api
import 'package:mobx/mobx.dart';
import '../../home/model/address_model.dart';
import '../../home/repositories/local_storage_repository.dart';

part 'history_controller.g.dart';

class HistoryController = _HistoryControllerBase with _$HistoryController;

abstract class _HistoryControllerBase with Store {
  final LocalStorageRepository localRepository;

  _HistoryControllerBase(this.localRepository) {
    // Carregamento automático assim que a classe é instanciada
    loadHistory();
  }

  // Uma lista reativa do MobX
  @observable
  ObservableList<AddressModel> addresses = ObservableList<AddressModel>();

  @action
  void loadHistory() {
    final data = localRepository.getAllAddresses();
    addresses.clear();
    addresses.addAll(data);
  }
}