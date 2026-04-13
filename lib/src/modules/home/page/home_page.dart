import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:geocoding/geocoding.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/colors/app_colors.dart';
import '../../../shared/metrics/app_metrics.dart';
import '../../../http/client_http.dart';
import '../controller/home_controller.dart';
import '../repositories/cep_repository.dart';
import '../repositories/local_storage_repository.dart';
import '../service/cep_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _cepController = TextEditingController();
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    final clientHttp = ClientHttp();
    final apiRepo = CepRepository(clientHttp);
    final localRepo = LocalStorageRepository();
    final service = CepService(apiRepository: apiRepo, localRepository: localRepo);
    _controller = HomeController(service);
  }

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
  }

  Future<void> _openMap() async {
    final address = _controller.lastAddress;
    if (address == null) return;

    final fullAddress = '${address.logradouro}, ${address.bairro}, ${address.localidade} - ${address.uf}';

    try {
      List<Location> locations = await locationFromAddress(fullAddress);
      if (locations.isNotEmpty) {
        final location = locations.first;
        final availableMaps = await MapLauncher.installedMaps;
        
        if (availableMaps.isNotEmpty) {
          await availableMaps.first.showMarker(
            coords: Coords(location.latitude, location.longitude),
            title: fullAddress,
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível traçar a rota no mapa.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('FastLocation', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppColors.gold),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.history),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppMetrics.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _cepController,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: 'Digite o CEP (Apenas Números)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppMetrics.borderRadius)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: AppColors.black),
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    _controller.searchCep(_cepController.text);
                  },
                ),
              ),
            ),
            const SizedBox(height: AppMetrics.paddingLarge),
            Expanded(
              child: Observer(
                builder: (_) {
                  if (_controller.isLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.gold));
                  }

                  if (_controller.errorMessage != null) {
                    return Center(
                      child: Text(
                        _controller.errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final address = _controller.lastAddress;
                  if (address != null) {
                    return Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppMetrics.borderRadius)),
                      child: Padding(
                        padding: const EdgeInsets.all(AppMetrics.paddingMedium),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Último Endereço Consultado:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkGrey)),
                            const Divider(),
                            Text('CEP: ${address.cep}'),
                            Text('Logradouro: ${address.logradouro}'),
                            Text('Bairro: ${address.bairro}'),
                            Text('Localidade: ${address.localidade} - ${address.uf}'),
                            const SizedBox(height: AppMetrics.paddingMedium),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.black,
                                foregroundColor: AppColors.gold,
                              ),
                              onPressed: _openMap,
                              icon: const Icon(Icons.map),
                              label: const Text('Traçar Rota'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const Center(child: Text('Nenhum endereço consultado.'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}