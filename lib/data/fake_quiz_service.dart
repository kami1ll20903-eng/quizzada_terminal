import '../excecoes.dart';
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

    // Retorne aqui a sua lista de MapaJson das perguntas da v1!
    return [];
  }

  @override
  Future<List<MapaJson>> buscarRanking() async {
    await Future.delayed(const Duration(seconds: 3));

    return [
      {'nome': 'Bia', 'pontos': 90},
      {'nome': 'Caio', 'pontos': 60},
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