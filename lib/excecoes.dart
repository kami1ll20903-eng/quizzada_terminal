class RespostaInvalidaException implements Exception {
  final String mensagem;
  RespostaInvalidaException(this.mensagem);

  @override
  String toString() => mensagem;
}

class ServidorIndisponivelException implements Exception {
  final String mensagem;
  ServidorIndisponivelException([this.mensagem = 'Servidor indisponível.']);

  @override
  String toString() => mensagem;
}
