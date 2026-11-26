import 'package:flutter/material.dart';

import '../models/bico.dart';

const categoriasBico = [
  'Eventos',
  'Jardinagem',
  'Limpeza',
  'Mudança',
  'Reparos',
  'Outros',
];

class PublicarBicoPage extends StatefulWidget {
  const PublicarBicoPage({super.key});

  @override
  State<PublicarBicoPage> createState() => _PublicarBicoPageState();
}

class _PublicarBicoPageState extends State<PublicarBicoPage> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _bairroController = TextEditingController();
  final _valorController = TextEditingController();
  final _nomeController = TextEditingController();
  final _whatsappController = TextEditingController();

  String? _categoria;
  DateTime _data = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    _bairroController.dispose();
    _valorController.dispose();
    _nomeController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }

  String? _validarValor(String? valor) {
    final numero = double.tryParse((valor ?? '').replaceAll(',', '.'));
    if (numero == null || numero <= 0) {
      return 'Informe um valor válido';
    }
    return null;
  }

  String? _validarWhatsapp(String? valor) {
    final digitos = (valor ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitos.length < 10 || digitos.length > 11) {
      return 'Informe DDD + número';
    }
    return null;
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (escolhida != null) {
      setState(() => _data = escolhida);
    }
  }

  void _publicar() {
    if (!_formKey.currentState!.validate()) return;

    final digitos = _whatsappController.text.replaceAll(RegExp(r'\D'), '');
    final bico = Bico(
      titulo: _tituloController.text.trim(),
      descricao: _descricaoController.text.trim(),
      categoria: _categoria!,
      bairro: _bairroController.text.trim(),
      valor: double.parse(_valorController.text.replaceAll(',', '.')),
      data: _data,
      contratante: _nomeController.text.trim(),
      whatsapp: '55$digitos',
    );

    Navigator.pop(context, bico);
  }

  @override
  Widget build(BuildContext context) {
    final dataTexto =
        '${_data.day.toString().padLeft(2, '0')}/${_data.month.toString().padLeft(2, '0')}/${_data.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Publicar bico'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: _obrigatorio,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: [
                  for (final c in categoriasBico)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (valor) => setState(() => _categoria = valor),
                validator: (valor) =>
                    valor == null ? 'Escolha uma categoria' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
                validator: _obrigatorio,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bairroController,
                decoration: const InputDecoration(labelText: 'Bairro'),
                validator: _obrigatorio,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _valorController,
                decoration: const InputDecoration(labelText: 'Valor (R\$)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validarValor,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text('Data: $dataTexto'),
                trailing: TextButton(
                  onPressed: _escolherData,
                  child: const Text('Alterar'),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(labelText: 'Seu nome'),
                validator: _obrigatorio,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _whatsappController,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp (DDD + número)',
                ),
                keyboardType: TextInputType.phone,
                validator: _validarWhatsapp,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _publicar, child: const Text('Publicar')),
            ],
          ),
        ),
      ),
    );
  }
}
