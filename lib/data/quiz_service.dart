typedef MapaJson = Map<String, dynamic>;

abstract class QuizService {
  Future<List<MapaJson>> buscarPerguntas();
  Future<List<MapaJson>> buscarRanking();
  Stream<String> jogadoresEntrando();
}
