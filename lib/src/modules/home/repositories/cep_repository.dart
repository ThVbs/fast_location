import 'package:dio/dio.dart';
import '../../../http/client_http.dart';
import '../model/address_model.dart';

class CepRepository {
  final ClientHttp clientHttp;

  CepRepository(this.clientHttp);

  Future<AddressModel?> fetchAddressByCep(String cep) async {
    try {
      final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');
      final response = await clientHttp.dio.get('/$cleanCep/json/');

      if (response.data.containsKey('erro')) {
        return null;
      }
      return AddressModel.fromJson(response.data);
    } on DioError catch (e) {
      throw Exception('Erro ao buscar o CEP: ${e.message}');
    }
  }
}