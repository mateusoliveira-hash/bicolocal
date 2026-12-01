import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/bico.dart';
import 'detalhe_bico_page.dart';
import 'feedback_page.dart';
import 'publicar_bico_page.dart';

class ListaBicosPage extends StatefulWidget {
  final FirebaseFirestore firestore;

  const ListaBicosPage({super.key, required this.firestore});

  @override
  State<ListaBicosPage> createState() => _ListaBicosPageState();
}

class _ListaBicosPageState extends State<ListaBicosPage> {
  String? _categoriaSelecionada; //Null = todas
  String _busca = '';
  List<Bico> _publicados = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _assinatura;

  CollectionReference<Map<String, dynamic>> get _colecao =>
      widget.firestore.collection('bicos');

  @override
  void initState() {
    super.initState();
    // Escuta a coleção: qualquer bico publicado (em qualquer celular) aparece aqui.
    _assinatura = _colecao
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .listen((snapshot) {
          setState(() {
            _publicados = snapshot.docs
                .map((doc) => Bico.fromJson(doc.data()))
                .toList();
          });
        });
  }

  @override
  void dispose() {
    _assinatura?.cancel();
    super.dispose();
  }

  Future<void> _abrirPublicar() async {
    final novo = await Navigator.push<Bico>(
      context,
      MaterialPageRoute(builder: (context) => const PublicarBicoPage()),
    );

    if (novo == null) return;
    await _colecao.add({
      ...novo.toJson(),
      'criadoEm': DateTime.now().toIso8601String(),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Bico publicado!')));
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
        actions: [
          IconButton(
            icon: const Icon(Icons.feedback_outlined),
            tooltip: 'Enviar sugestão',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FeedbackPage(firestore: widget.firestore),
              ),
            ),
          ),
        ],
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
