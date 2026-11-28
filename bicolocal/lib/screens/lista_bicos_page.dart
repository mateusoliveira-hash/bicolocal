import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bico.dart';
import 'detalhe_bico_page.dart';
import 'publicar_bico_page.dart';

class ListaBicosPage extends StatefulWidget {
  const ListaBicosPage({super.key});

  @override
  State<ListaBicosPage> createState() => _ListaBicosPageState();
}

class _ListaBicosPageState extends State<ListaBicosPage> {
  static const _chavePublicados = 'bicos_publicados';

  String? _categoriaSelecionada; //Null = todas
  String _busca = '';
  final List<Bico> _publicados = [];

  @override
  void initState() {
    super.initState();
    _carregarPublicados();
  }

  Future<void> _carregarPublicados() async {
    final prefs = await SharedPreferences.getInstance();
    final salvos = prefs.getStringList(_chavePublicados) ?? [];
    if (!mounted) return;
    setState(() {
      _publicados.addAll(
        salvos.map((texto) => Bico.fromJson(jsonDecode(texto))),
      );
    });
  }

  Future<void> _salvarPublicados() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _chavePublicados,
      _publicados.map((bico) => jsonEncode(bico.toJson())).toList(),
    );
  }

  Future<void> _abrirPublicar() async {
    final novo = await Navigator.push<Bico>(
      context,
      MaterialPageRoute(builder: (context) => const PublicarBicoPage()),
    );

    if (novo != null && mounted) {
      setState(() => _publicados.insert(0, novo));
      _salvarPublicados();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Bico publicado!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final todos = [..._publicados, ...bicosFicticios];
    final categorias = todos.map((b) => b.categoria).toSet().toList()..sort();

    final termo = _busca.trim().toLowerCase();
    final bicos = todos.where((b) {
      final naCategoria =
          _categoriaSelecionada == null || b.categoria == _categoriaSelecionada;
      final naBusca =
          termo.isEmpty ||
          '${b.titulo} ${b.descricao} ${b.bairro}'.toLowerCase().contains(
            termo,
          );
      return naCategoria && naBusca;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('BicoLocal'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar por título, descrição ou bairro',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (texto) => setState(() => _busca = texto),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: _categoriaSelecionada == null,
                  onSelected: (_) =>
                      setState(() => _categoriaSelecionada = null),
                ),
                for (final categoria in categorias)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(categoria),
                      selected: _categoriaSelecionada == categoria,
                      onSelected: (_) =>
                          setState(() => _categoriaSelecionada = categoria),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: bicos.isEmpty
                ? const Center(child: Text('Nenhum bico encontrado.'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: bicos.length,
                    itemBuilder: (context, index) {
                      final bico = bicos[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(bico.titulo),
                          subtitle: Text(
                            '${bico.categoria} • ${bico.bairro} • ${bico.dataFormatada}',
                          ),
                          trailing: Text(
                            bico.valorFormatado,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetalheBicoPage(bico: bico),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirPublicar,
        icon: const Icon(Icons.add),
        label: const Text('Publicar'),
      ),
    );
  }
}
