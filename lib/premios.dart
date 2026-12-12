// La gala de fin de año, traída de Draft to Glory: premio a premio, los
// nominados, el sobre y el ganador. Solo se celebra si el jugador está nominado
// a algo; si no, el año se cierra con una noticia y sin interrumpir.

/// Bono de la noche que reparte la promotora tras la velada.
const String bonoActuacion = 'Actuación de la noche';
const String bonoPelea = 'Pelea de la noche';

class NominadoPremio {
  final String nombre;
  final String detalle;
  final bool eresTu;
  final double nota;

  const NominadoPremio({
    required this.nombre,
    required this.detalle,
    required this.nota,
    this.eresTu = false,
  });
}

class PremioGala {
  final String titulo;
  final String lema;

  /// De mejor a peor. El primero es el ganador.
  final List<NominadoPremio> nominados;

  const PremioGala({required this.titulo, required this.lema, required this.nominados});

  NominadoPremio get ganador => nominados.first;
  bool get ganaste => ganador.eresTu;
}

class GalaAnual {
  final int ano;
  final List<PremioGala> premios;

  /// Lo que te llevas por cada premio ganado.
  final int dineroPorPremio;

  const GalaAnual({required this.ano, required this.premios, required this.dineroPorPremio});

  int get ganados => premios.where((p) => p.ganaste).length;
}

/// Un premio en el palmarés del jugador.
class PremioGanado {
  final int ano;
  final String titulo;

  const PremioGanado(this.ano, this.titulo);
}

/// Un campeón de una división, de cuando ganó el cinturón a cuando lo perdió.
class Reinado {
  final String nombre;
  final int desdeMes;
  final int desdeAno;
  int hastaMes;
  int hastaAno;
  int defensas;

  Reinado({
    required this.nombre,
    required this.desdeMes,
    required this.desdeAno,
    this.hastaMes = 0,
    this.hastaAno = 0,
    this.defensas = 0,
  });

  bool get vigente => hastaAno == 0;
}
