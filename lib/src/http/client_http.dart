import 'package:dio/dio.dart';

class ClientHttp {
  late Dio dio;

  ClientHttp() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://viacep.com.br/ws',
        connectTimeout: 5000,
      ),
    );
  }
}