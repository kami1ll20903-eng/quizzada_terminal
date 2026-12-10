import '../excecoes.dart';
import 'dados_perguntas.dart';
import 'quiz_service.dart';

class FakeQuizService implements QuizService {
  final int falhasAntesDeResponder;
  int _tentativas = 0;

  FakeQuizService({this.falhasAntesDeResponder = 1});

  @override
  Future<List<MapaJson>> buscarPerguntas() async {
    await Future.delayed(const Duration(seconds: 2));

    if (_tentativas < falhasAntesDeResponder) {
      _tentativas++;
      throw ServidorIndisponivelException('O servidor não respondeu.');
    }

    return dadosPerguntas;
  }

  @override
  Future<List<MapaJson>> buscarRanking() async {
    await Future.delayed(const Duration(seconds: 3));

    return [
      {'nome': 'Bia', 'pontos': 60},
      {'nome': 'Caio', 'pontos': 45},
      {'nome': 'Duda', 'pontos': 30},
    ];
  }

  @override
  Stream<String> jogadoresEntrando() async* {
    final jogadores = ['Bia', 'Caio', 'Duda'];
    for (final nome in jogadores) {
      await Future.delayed(const Duration(seconds: 1));
      yield nome;
    }
  }
}
