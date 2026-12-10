import 'dart:io';
import 'dart:math';

import 'package:quizzada_terminal/data/fake_quiz_service.dart';
import 'package:quizzada_terminal/data/quiz_service.dart';
import 'package:quizzada_terminal/dificuldade.dart';
import 'package:quizzada_terminal/excecoes.dart';
import 'package:quizzada_terminal/jogador.dart';
import 'package:quizzada_terminal/partida.dart';
import 'package:quizzada_terminal/pergunta.dart';

String lerTextoNaoVazio(String prompt) {
  while (true) {
    stdout.write(prompt);
    final entrada = stdin.readLineSync();
    final textoLimpo = entrada?.trim() ?? '';
    if (textoLimpo.isNotEmpty) {
      return textoLimpo;
    }
    print('Aviso: A entrada não pode ser vazia. Tente novamente.');
  }
}

String escolherTema() {
  const temas = [
    'Engenharia de Controle e Automação',
    'Engenharia de Computação',
    'Engenharia Elétrica',
    'Engenharia Mecânica',
  ];

  print('\nEscolha o tema das perguntas:');
  for (var i = 0; i < temas.length; i++) {
    print('  ${i + 1}) ${temas[i]}');
  }

  while (true) {
    final entrada = lerTextoNaoVazio('Digite o número do tema (1 a 4): ');
    final opcao = int.tryParse(entrada);
    if (opcao != null && opcao >= 1 && opcao <= temas.length) {
      return temas[opcao - 1];
    }
    print('Aviso: Opção inválida. Escolha um número entre 1 e 4.');
  }
}

int validarRespostaLetra(String? entrada) {
  final limpo = entrada?.trim().toUpperCase() ?? '';
  if (limpo.isEmpty) {
    throw RespostaInvalidaException('Aviso: Digite uma letra.');
  }
  if (limpo.length > 1) {
    throw RespostaInvalidaException(
      'Aviso: Digite apenas uma letra (A, B, C ou D).',
    );
  }
  const letrasValidas = ['A', 'B', 'C', 'D'];
  final indice = letrasValidas.indexOf(limpo);
  if (indice == -1) {
    throw RespostaInvalidaException(
      'Aviso: "$limpo" não é uma alternativa. Use A, B, C, D.',
    );
  }
  return indice;
}

int lerRespostaAlternativa() {
  while (true) {
    stdout.write('Sua resposta (A, B, C ou D): ');
    final entrada = stdin.readLineSync();
    try {
      return validarRespostaLetra(entrada);
    } on RespostaInvalidaException catch (e) {
      print(e.mensagem);
    }
  }
}

void exibirPergunta(Pergunta pergunta, int numeroAtual, int total) {
  const letras = ['A', 'B', 'C', 'D'];
  print(
    '\nPergunta $numeroAtual/$total (${pergunta.dificuldade.rotulo}, ${pergunta.dificuldade.pontos} pts)',
  );
  print(pergunta.texto);
  for (var i = 0; i < pergunta.alternativas.length; i++) {
    print('  ${letras[i]}) ${pergunta.alternativas[i]}');
  }
}

List<Pergunta> sortearPerguntasPorJogador(
  List<Pergunta> todasDoTema,
  Random random,
) {
  final faceis =
      todasDoTema.where((p) => p.dificuldade == Dificuldade.facil).toList()
        ..shuffle(random);
  final medias =
      todasDoTema.where((p) => p.dificuldade == Dificuldade.media).toList()
        ..shuffle(random);
  final dificeis =
      todasDoTema.where((p) => p.dificuldade == Dificuldade.dificil).toList()
        ..shuffle(random);

  return [...faceis.take(2), ...medias.take(2), ...dificeis.take(2)];
}

Future<void> aguardarSala(QuizService service) async {
  print('\nSala aberta. Esperando os outros jogadores...');
  var totalNaSala = 1;

  await for (final nome in service.jogadoresEntrando()) {
    totalNaSala++;
    print('$nome entrou ($totalNaSala na sala)');
  }
}

Future<List<List<MapaJson>>?> carregarDadosComTentativas(
  QuizService service,
) async {
  for (var tentativa = 1; tentativa <= 3; tentativa++) {
    print('Carregando perguntas e ranking... (tentativa $tentativa)');
    final stopwatch = Stopwatch()..start();

    try {
      final resultados = await Future.wait([
        service.buscarPerguntas(),
        service.buscarRanking(),
      ]);

      stopwatch.stop();
      print('Carregado em ${stopwatch.elapsed.inSeconds} segundos.\n');
      return resultados;
    } on ServidorIndisponivelException catch (e) {
      stopwatch.stop();
      print('Erro: ${e.mensagem}');
    }
  }

  return null;
}

void exibirRankingFinal(Jogador voce, List<MapaJson> rankingMaps) {
  final ranking = rankingMaps.map((m) => Jogador.fromMap(m)).toList();
  ranking.add(voce);

  ranking.sort((a, b) => b.pontos.compareTo(a.pontos));

  print('\n=== Ranking ===');
  for (var i = 0; i < ranking.length; i++) {
    final jogador = ranking[i];
    final marcador = identical(jogador, voce) ? '  ← você' : '';
    print('${i + 1}º ${jogador.nome}: ${jogador.pontos} pts$marcador');
  }
}

Future<void> main() async {
  print('=== BEM-VINDO AO QUIZZADA TERMINAL ===\n');

  final QuizService service = FakeQuizService();

  final nomeUsuario = lerTextoNaoVazio('Seu nome: ');
  final voce = Jogador(nome: nomeUsuario);

  await aguardarSala(service);

  final dadosServidor = await carregarDadosComTentativas(service);
  if (dadosServidor == null) {
    print(
      '\nNão foi possível conectar ao servidor após 3 tentativas. Encerrando o jogo.',
    );
    return;
  }

  final perguntasMaps = dadosServidor[0];
  final rankingMaps = dadosServidor[1];

  final temaEscolhido = escolherTema();
  final random = Random();

  final todasPerguntas = perguntasMaps
      .map((map) => Pergunta.fromMap(map))
      .toList();

  final perguntasDoTema = todasPerguntas
      .where(
        (p) => p.tema == temaEscolhido && p.dificuldade != Dificuldade.bonus,
      )
      .toList();

  final perguntasSorteio = sortearPerguntasPorJogador(perguntasDoTema, random);
  final partida = Partida(jogadores: [voce], perguntas: perguntasSorteio);

  const letras = ['A', 'B', 'C', 'D'];

  for (var i = 0; i < perguntasSorteio.length; i++) {
    final pergunta = perguntasSorteio[i];
    exibirPergunta(pergunta, i + 1, perguntasSorteio.length);

    final indiceResposta = lerRespostaAlternativa();
    if (indiceResposta == pergunta.indiceCorreta) {
      final ganhos = pergunta.dificuldade.pontos;
      voce.pontos += ganhos;
      voce.acertos += 1;
      print('Acertou! +$ganhos pontos');
    } else {
      print(
        'Errou! A resposta certa era ${letras[pergunta.indiceCorreta]}) '
        '${pergunta.alternativas[pergunta.indiceCorreta]}',
      );
    }
  }

  final totalPossivel = partida.calcularTotalPossivelPorJogador(
    perguntasSorteio,
  );
  print('\n=== Placar ===');
  print(
    '${voce.nome}: ${voce.pontos}/$totalPossivel pontos, '
    '${voce.acertos}/${perguntasSorteio.length} acertos',
  );

  exibirRankingFinal(voce, rankingMaps);
}
