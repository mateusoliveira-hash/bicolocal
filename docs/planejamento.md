# BicoLocal — Documentação do Projeto e Planejamento

**Disciplina:** Desenvolvimento para Plataformas Móveis — Prof. Sandro Alencar Fernandes\
**Curso:** Bacharelado em Sistemas de Informação — UNIDAVI\
**Programa de extensão:** II. Desenvolvimento Regional\
**Equipe:** Mateus V. de Oliveira, Gabriel M. Machado da Silva, Marcelo Schwartz\
**Repositório:** https://github.com/mateusoliveira-hash/bicolocal

---

## 1. Problema

Em Rio do Sul e região, quem precisa de um serviço rápido (cortar grama, ajudar numa mudança, fazer uma faxina, pequenos reparos) e quem procura uma renda extra com bicos se encontram, hoje, principalmente em **grupos de mensagens** (WhatsApp, Facebook).

Esse modelo é ineficiente:

- as ofertas se perdem no meio de conversas e mensagens antigas;
- não há como filtrar por tipo de serviço, bairro ou data;
- quem procura bico precisa estar em vários grupos ao mesmo tempo;
- quem contrata não alcança pessoas fora dos grupos de que participa.

## 2. Proposta de solução

Um aplicativo móvel que **centraliza as ofertas de bicos da região** e conecta diretamente **contratantes** e **trabalhadores**.

O contratante publica o bico; o trabalhador encontra, filtra e entra em contato. O contato acontece pelo **WhatsApp**, ferramenta que o público já usa, o que dispensa a construção de um chat próprio e mantém o app simples.

## 3. Público-alvo

- **Contratantes:** moradores e pequenos comércios que precisam de serviços pontuais.
- **Trabalhadores:** pessoas em busca de renda extra ou trabalho informal na região.

## 4. Escopo do MVP (Produto Mínimo Viável)

| Entregue no MVP | Fora do escopo (versões futuras) |
|---|---|
| Publicar um bico (título, descrição, categoria, bairro, valor, data, WhatsApp) | Login e tela "Meus bicos" |
| Listar bicos, filtrar por categoria e buscar por texto | Chat dentro do app |
| Ver detalhes de um bico | Pagamentos |
| Botão "Tenho interesse" que abre o WhatsApp do contratante | Avaliações e reputação |
| Bicos armazenados na nuvem e atualizados em tempo real | Mapa e geolocalização |
| Envio de sugestões pela comunidade | Notificações push |

## 5. Requisitos

### Funcionais

| Código | Requisito | Situação |
|---|---|---|
| RF01 | O sistema deve listar os bicos disponíveis | Entregue |
| RF02 | O sistema deve permitir filtrar os bicos por categoria e buscar por texto | Entregue |
| RF03 | O sistema deve exibir os detalhes de um bico | Entregue |
| RF04 | O sistema deve abrir uma conversa no WhatsApp com o contratante a partir do bico | Entregue |
| RF05 | O usuário deve poder publicar um bico, com validação dos campos | Entregue |
| RF06 | O usuário deve poder ver e concluir os bicos que publicou | Próxima versão |
| RF07 | O usuário deve poder se autenticar no app | Próxima versão |
| RF08 | O usuário deve poder enviar sugestões de melhoria para a equipe | Entregue |

### Não funcionais

| Código | Requisito | Situação |
|---|---|---|
| RNF01 | Aplicativo híbrido desenvolvido em Flutter (Android, iOS e web) | Entregue |
| RNF02 | Dados armazenados em nuvem (Firebase Cloud Firestore), visíveis em todos os aparelhos | Entregue |
| RNF03 | Interface em português, simples e legível, com modo escuro automático | Entregue |
| RNF04 | Regras de segurança no banco: dados validados e sem alteração indevida | Entregue |
| RNF05 | Testes automatizados das funcionalidades principais | Entregue (6 testes) |

## 6. Telas

| # | Tela | Requisitos | Situação |
|---|---|---|---|
| 1 | Lista de bicos (busca + filtro por categoria) | RF01, RF02 | Implementada |
| 2 | Detalhes do bico + botão "Tenho interesse" | RF03, RF04 | Implementada |
| 3 | Publicar bico (formulário com validação e calendário) | RF05 | Implementada |
| 4 | Enviar sugestão | RF08 | Implementada |
| 5 | Meus bicos | RF06 | Próxima versão |

## 7. Arquitetura e tecnologias

- **Flutter / Dart** — interface e lógica do app (um único código para Android, iOS e web).
- **Firebase Cloud Firestore** — banco de dados na nuvem (região São Paulo), com duas coleções:
  - `bicos`: bicos publicados; a lista escuta a coleção em **tempo real**, então um bico publicado em um aparelho aparece em todos os outros sem recarregar;
  - `feedbacks`: sugestões enviadas pela comunidade, visíveis apenas para a equipe no console do Firebase.
- **Regras de segurança do Firestore** — qualquer pessoa pode ler e publicar bicos (com campos obrigatórios e valores válidos); ninguém altera ou apaga bicos pelo app; feedbacks podem ser enviados, mas não lidos publicamente.
- **url_launcher** — abertura do WhatsApp com mensagem pronta.
- **flutter_launcher_icons** — nome e ícone próprios do app.
- **fake_cloud_firestore** — banco falso em memória usado nos testes automatizados.
- **Git + GitHub** — versionamento.

Estrutura do código:

```
bicolocal/
├── lib/
│   ├── main.dart                     # inicialização do Firebase e tema (claro/escuro)
│   ├── firebase_options.dart         # configuração gerada pelo FlutterFire
│   ├── models/bico.dart              # classe Bico, conversão JSON e dados de exemplo
│   └── screens/                      # uma tela por arquivo
│       ├── lista_bicos_page.dart
│       ├── detalhe_bico_page.dart
│       ├── publicar_bico_page.dart
│       └── feedback_page.dart
├── test/widget_test.dart             # testes automatizados
└── firestore.rules                   # regras de segurança do banco
```

### Decisões de projeto

- **WhatsApp em vez de chat próprio:** resolve a conversa com uma ferramenta que o público já domina e reduz muito a complexidade.
- **MVP primeiro:** o fluxo principal (encontrar → contatar → publicar) funcionando bem antes de recursos secundários.
- **Evolução em etapas:** primeiro dados de exemplo em memória, depois armazenamento local no aparelho e, por fim, a nuvem (Firebase). A conversão para JSON criada na etapa local foi reaproveitada sem mudanças no Firestore.
- **Sem apagar pelo app enquanto não há login:** como o app ainda não identifica quem publicou cada bico, liberar a exclusão permitiria que qualquer pessoa apagasse bicos de outras. A remoção de bicos concluídos é feita pela equipe no console do Firebase até a implementação da tela "Meus bicos".

## 8. Ciclo de melhoria com a comunidade

O BicoLocal adota um **ciclo contínuo de melhoria com a comunidade**, coerente com a proposta de extensão:

1. contratantes e trabalhadores da região usam o app;
2. enviam sugestões pela tela **"Enviar sugestão"**;
3. a equipe analisa os feedbacks no console do Firebase;
4. as sugestões viram prioridades das próximas versões.

O mecanismo de coleta já está implementado no app. A coleta com usuários reais da região ainda não foi realizada e é o próximo passo do projeto.

## 9. Testes

Seis testes automatizados (`flutter test`) verificam: filtro por categoria, navegação para os detalhes, publicação de bico com validação, exibição de bicos vindos do banco, busca por texto (incluindo o aviso de "nenhum bico encontrado") e envio de feedback. Os testes usam um Firestore falso em memória, então não dependem de internet nem alteram o banco real.

## 10. Limitações conhecidas

- Sem login: o app não identifica o autor de cada bico (por isso não há exclusão pelo app).
- A busca diferencia acentos ("mudanca" não encontra "Mudança").
- Os bicos de exemplo do código continuam aparecendo junto com os publicados.

## 11. Próximos passos

1. Login anônimo (Firebase Authentication) e tela **"Meus bicos"**, com opção de marcar como concluído — apenas o autor poderá alterar o próprio bico.
2. Coletar feedbacks reais de contratantes e trabalhadores de Rio do Sul e priorizar melhorias a partir deles.
3. Filtro por bairro e busca sem diferenciar acentos.
4. Remover os bicos de exemplo quando houver uso real.

## 12. Cronograma realizado

| Data | Atividade |
|---|---|
| 23/10 | Escolha do tema e definição do MVP |
| 24–27/10 | Configuração do ambiente (Flutter, JDK, Git/GitHub) e criação do projeto |
| 02/11 | Modelo de dados e tela de lista com filtro |
| 03/11 | **Entrega 1** |
| 26/11 | Tela de detalhes com WhatsApp e formulário de publicação |
| 28/11 | Nome e ícone do app, armazenamento local, busca, modo escuro e apresentação |
| 01/12 | Integração com Firebase (nuvem e tempo real), tela de sugestões, regras de segurança — **Entrega final** |

## 13. Divisão de tarefas

| Integrante | Responsabilidades |
|---|---|
| Mateus V. de Oliveira | Programação, repositório, documentação e slides |
| Gabriel M. Machado da Silva | Apresentação final |
| Marcelo Schwartz | Gravação e edição do vídeo de demonstração |
