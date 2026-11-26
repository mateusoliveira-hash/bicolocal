import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/bico.dart';

class DetalheBicoPage extends StatelessWidget {
  final Bico bico;

  const DetalheBicoPage({super.key, required this.bico});

  Future<void> _abrirWhatsapp(BuildContext context) async {
    final mensagem =
        'Olá, ${bico.contratante}! Vi o seu bico "${bico.titulo}" no BicoLocal e tenho interesse.';
    final url = Uri.https('wa.me', '/${bico.whatsapp}', {'text': mensagem});

    final abriu = await launchUrl(url, mode: LaunchMode.externalApplication);

    if (!abriu && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o Whatsapp.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do bico'),
        backgroundColor: tema.colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(bico.titulo, style: tema.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            bico.valorFormatado,
            style: tema.textTheme.titleLarge?.copyWith(
              color: tema.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.category),
            title: Text(bico.categoria),
          ),
          ListTile(leading: const Icon(Icons.place), title: Text(bico.bairro)),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(bico.dataFormatada),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(bico.contratante),
          ),
          const Divider(),
          Text('Descrição', style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(bico.descricao, style: tema.textTheme.bodyLarge),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _abrirWhatsapp(context),
            icon: const Icon(Icons.chat),
            label: const Text('Tenho interesse'),
          ),
        ),
      ),
    );
  }
}
