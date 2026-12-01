import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FeedbackPage extends StatefulWidget {
  final FirebaseFirestore firestore;

  const FeedbackPage({super.key, required this.firestore});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _mensagemController = TextEditingController();
  final _nomeController = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _mensagemController.dispose();
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _enviando = true);
    await widget.firestore.collection('feedbacks').add({
      'mensagem': _mensagemController.text.trim(),
      'nome': _nomeController.text.trim(),
      'criadoEm': DateTime.now().toIso8601String(),
    });
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Obrigado pelo feedback!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enviar sugestão'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sua opinião ajuda a melhorar o BicoLocal para a comunidade '
                'de Rio do Sul. Conte o que funcionou, o que faltou ou que '
                'tipo de bico você gostaria de encontrar.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mensagemController,
                decoration: const InputDecoration(labelText: 'Sua sugestão'),
                maxLines: 4,
                validator: (valor) => valor == null || valor.trim().isEmpty
                    ? 'Escreva sua sugestão'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Seu nome (opcional)',
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _enviando ? null : _enviar,
                child: const Text('Enviar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
