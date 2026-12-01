# BicoLocal

**Bicos da sua região em um só lugar.**

Aplicativo móvel em Flutter que conecta quem precisa de um serviço rápido (contratantes) a quem procura renda extra com bicos (trabalhadores) em Rio do Sul e região — substituindo a busca em grupos de mensagens, onde as ofertas se perdem.

Projeto de extensão da disciplina **Desenvolvimento para Plataformas Móveis** (Sistemas de Informação — UNIDAVI), vinculado ao programa **II. Desenvolvimento Regional**.

<p>
  <img src="docs/prints/mobile-1.png" alt="Lista de bicos" width="45%">
  <img src="docs/prints/mobile-2.png" alt="Lista filtrada por categoria" width="45%">
</p>

## Funcionalidades

- Lista de bicos com **busca por texto** e **filtro por categoria**
- Detalhes do bico e botão **"Tenho interesse"**, que abre o WhatsApp do contratante com uma mensagem pronta
- **Publicação de bicos** com validação dos campos e escolha de data no calendário
- Bicos salvos na nuvem (**Firebase Cloud Firestore**) e atualizados **em tempo real** em todos os aparelhos
- Tela **"Enviar sugestão"**: a comunidade envia feedbacks que orientam as próximas versões
- **Modo escuro** automático, nome e ícone próprios

## Tecnologias

| Tecnologia | Uso |
|---|---|
| Flutter / Dart | Interface e lógica (Android, iOS e web) |
| Firebase Cloud Firestore | Banco de dados na nuvem, com regras de segurança |
| url_launcher | Abertura do WhatsApp |
| fake_cloud_firestore | Banco falso para os testes automatizados |

## Como rodar

Pré-requisitos: [Flutter](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/mateusoliveira-hash/bicolocal.git
cd bicolocal/bicolocal
flutter pub get
flutter run                          # celular Android conectado
flutter run -d web-server            # ou no navegador
```

Testes automatizados:

```bash
flutter test
```

## Estrutura

```
bicolocal/            # app Flutter
├── lib/
│   ├── main.dart
│   ├── models/bico.dart
│   └── screens/      # lista, detalhes, publicar, sugestão
├── test/
└── firestore.rules   # regras de segurança do banco
docs/                 # planejamento, relatório e prints
```

A documentação completa (problema, requisitos, decisões de projeto, limitações e próximos passos) está em [`docs/planejamento.md`](docs/planejamento.md).

## Próximos passos

- Login anônimo e tela "Meus bicos", para o autor concluir o próprio bico
- Coleta de feedbacks com contratantes e trabalhadores da região
- Filtro por bairro

## Equipe

- Mateus V. de Oliveira — programação, documentação e slides
- Gabriel M. Machado da Silva — apresentação
- Marcelo Schwartz — vídeo de demonstração

Professor: Sandro Alencar Fernandes
