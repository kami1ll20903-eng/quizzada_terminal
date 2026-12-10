class Jogador {
  final String nome;
  int pontos;
  int acertos;

  Jogador({required this.nome, this.pontos = 0, this.acertos = 0});

  factory Jogador.fromMap(Map<String, dynamic> map) {
    return Jogador(
      nome: map['nome'] as String? ?? 'Desconhecido',
      pontos: map['pontos'] as int? ?? 0,
      acertos: map['acertos'] as int? ?? 0,
    );
  }
}
