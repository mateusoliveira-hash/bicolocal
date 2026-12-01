import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bicolocal/models/bico.dart';
import 'package:bicolocal/main.dart';

void main() {
  // Banco falso em memória: os testes nunca acessam o Firebase real.
  late FakeFirebaseFirestore firestore;
  setUp(() => firestore = FakeFirebaseFirestore());

  testWidgets('Filtro por categoria mostra só os bicos dela', (tester) async {
    await tester.pumpWidget(BicoLocalApp(firestore: firestore));

    expect(find.text('Cortar grama do quintal'), findsOneWidget);
    expect(find.text('Trocar chuveiro'), findsOneWidget);

    final chipReparos = find.widgetWithText(ChoiceChip, 'Reparos');
    await tester.ensureVisible(chipReparos);
    await tester.tap(chipReparos);
    await tester.pump();

    expect(find.text('Trocar chuveiro'), findsOneWidget);
    expect(find.text('Limpar calhas'), findsOneWidget);
    expect(find.text('Cortar grama do quintal'), findsNothing);
  });

  testWidgets('Tocar num bico abre os detalhes', (tester) async {
    await tester.pumpWidget(BicoLocalApp(firestore: firestore));

    await tester.tap(find.text('Trocar chuveiro'));
    await tester.pumpAndSettle();

    expect(find.text('Detalhes do bico'), findsOneWidget);
    expect(
      find.text('Chuveiro novo já comprado, só precisa instalar.'),
      findsOneWidget,
    );
    expect(find.text('Tenho interesse'), findsOneWidget);
  });

  testWidgets('Publicar bico adiciona na lista', (tester) async {
    await tester.pumpWidget(BicoLocalApp(firestore: firestore));

    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();

    // Enviar vazio mostra os erros de validação
    final botao = find.widgetWithText(FilledButton, 'Publicar');
    await tester.ensureVisible(botao);
    await tester.tap(botao);
    await tester.pump();
    expect(find.text('Campo obrigatório'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Pintar muro',
    );
    final categoria = find.widgetWithText(
      DropdownButtonFormField<String>,
      'Categoria',
    );
    await tester.ensureVisible(categoria);
    await tester.tap(categoria);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reparos').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descrição'),
      'Muro de 10 metros',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Bairro'),
      'Centro',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor (R\$)'),
      '80',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Seu nome'),
      'Lia',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'WhatsApp (DDD + número)'),
      '47 99999-0000',
    );

    await tester.ensureVisible(botao);
    await tester.tap(botao);
    await tester.pumpAndSettle();

    expect(find.text('Pintar muro'), findsOneWidget);
    expect(find.text('Bico publicado!'), findsOneWidget);
  });

  testWidgets('Bicos salvos no Firestore aparecem na lista', (tester) async {
    final salvo = Bico(
      titulo: 'Montar guarda-roupa',
      descricao: 'Guarda-roupa de 6 portas.',
      categoria: 'Outros',
      bairro: 'Centro',
      valor: 100,
      data: DateTime(2026, 12, 5),
      contratante: 'Rui',
      whatsapp: '5547999990000',
    );
    await firestore.collection('bicos').add({
      ...salvo.toJson(),
      'criadoEm': DateTime(2026, 12, 1).toIso8601String(),
    });

    await tester.pumpWidget(BicoLocalApp(firestore: firestore));
    await tester.pumpAndSettle();

    expect(find.text('Montar guarda-roupa'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Outros'), findsOneWidget);
  });

  testWidgets('Busca filtra por texto e avisa quando não acha', (tester) async {
    await tester.pumpWidget(BicoLocalApp(firestore: firestore));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'chuveiro');
    await tester.pump();
    expect(find.text('Trocar chuveiro'), findsOneWidget);
    expect(find.text('Cortar grama do quintal'), findsNothing);

    await tester.enterText(find.byType(TextField), 'piscina');
    await tester.pump();
    expect(find.text('Nenhum bico encontrado.'), findsOneWidget);
  });

  testWidgets('Feedback é salvo no Firestore', (tester) async {
    await tester.pumpWidget(BicoLocalApp(firestore: firestore));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Enviar sugestão'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
    await tester.pump();
    expect(find.text('Escreva sua sugestão'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sua sugestão'),
      'Poderia ter filtro por bairro',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar'));
    await tester.pumpAndSettle();

    final feedbacks = await firestore.collection('feedbacks').get();
    expect(feedbacks.docs.single['mensagem'], 'Poderia ter filtro por bairro');
    expect(find.text('Obrigado pelo feedback!'), findsOneWidget);
  });
}
