import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../shared/colors/app_colors.dart';
import '../../../shared/metrics/app_metrics.dart';
import '../../home/repositories/local_storage_repository.dart';
import '../controller/history_controller.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final HistoryController _controller;

  @override
  void initState() {
    super.initState();
    // Instancia o repositório local e passa para o controller
    final localRepo = LocalStorageRepository();
    _controller = HistoryController(localRepo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Histórico de Consultas', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.black,
        iconTheme: const IconThemeData(color: AppColors.gold), // Cor da setinha de voltar
      ),
      body: Observer(
        builder: (_) {
          if (_controller.addresses.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum endereço consultado ainda.',
                style: TextStyle(color: AppColors.darkGrey, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppMetrics.paddingMedium),
            itemCount: _controller.addresses.length,
            itemBuilder: (context, index) {
              final address = _controller.addresses[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: AppMetrics.paddingMedium),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppMetrics.borderRadius)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppMetrics.paddingMedium),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.black,
                    child: Icon(Icons.location_on, color: AppColors.gold),
                  ),
                  title: Text(address.cep, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${address.logradouro}\n${address.bairro}, ${address.localidade} - ${address.uf}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}