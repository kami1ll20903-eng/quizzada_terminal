enum Dificuldade {
  facil(rotulo: 'Fácil', pontos: 10),
  media(rotulo: 'Média', pontos: 20),
  dificil(rotulo: 'Difícil', pontos: 30),
  bonus(rotulo: 'Bônus', pontos: 50);

  final String rotulo;
  final int pontos;

  const Dificuldade({required this.rotulo, required this.pontos});

  static Dificuldade fromString(String valor) {
    return switch (valor.toLowerCase().trim()) {
      'facil' => Dificuldade.facil,
      'media' => Dificuldade.media,
      'dificil' => Dificuldade.dificil,
      'bonus' => Dificuldade.bonus,
      _ => throw ArgumentError('Dificuldade inválida: "$valor"'),
    };
  }
}
