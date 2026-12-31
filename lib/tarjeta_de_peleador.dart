// Lo que sale en la tarjeta para compartir de un peleador: quién es, lo que
// ha ganado y dónde está hoy. Sale de la partida tal como está; no se guarda.
//
// Sin UI: la pinta widgets/tarjeta_peleador_ui.dart.
import 'aspecto.dart';
import 'cambio_de_deporte.dart';
import 'deportes_de_la_partida.dart';
import 'disciplinas.dart';
import 'en_casa.dart';
import 'fighter.dart';
import 'manager.dart';
import 'peso.dart';
import 'vivir_del_deporte.dart';

class DatosDeTarjeta {
  const DatosDeTarjeta({
    required this.nombre,
    required this.apodo,
    required this.categoria,
    required this.record,
    required this.estado,
    required this.donde,
    required this.cifras,
    required this.ano,
    this.org = '',
    this.siglas = '',
    this.peso = '',
    this.campeon = false,
    this.interino = false,
    this.aspecto,
    this.deporte,
    this.perro,
  });

  final String nombre, apodo;

  /// El peso, o el deporte si vives de otro.
  final String categoria;

  final String record;

  /// «CAMPEÓN», «N.º 4 DEL RANKING»... Vacío si no hay nada que decir.
  final String estado;

  /// La promotora (o la federación) donde estás.
  final String donde;

  /// Hasta tres cifras grandes, cada una con su rótulo. Las que son cero no
  /// salen.
  final List<({String valor, String rotulo})> cifras;

  final int ano;

  /// Para dibujar el cinturón si eres campeón.
  final String org, siglas, peso;
  final bool campeon, interino;
  final AspectoElegido? aspecto;
  final Deporte? deporte;

  /// Tu perro, si hay uno en casa: sale en la foto.
  final Perro? perro;

  static DatosDeTarjeta de(Manager m) {
    final Fighter f = m.currentFighter;
    final Deporte? d = m.deportePrincipal;
    final String seguidores = _corto(f.socialMediaFollowers);
    if (d != null) {
      final ficha = m.fichaDe(d);
      final titulos = ficha.titulos.where((t) => t.puesto1).length;
      final org = ficha.contrato == null ? null : orgDeDeporte(ficha.contrato!.org);
      return DatosDeTarjeta(
        nombre: f.name,
        apodo: f.nickname,
        categoria: kDisciplinas[d]!.nombre,
        record: ficha.record,
        estado: m.isRetired ? 'RETIRADO' : (ficha.campeon ? 'CAMPEÓN' : ''),
        donde: org?.nombre ?? '',
        cifras: [
          if (titulos > 0) (valor: '$titulos', rotulo: 'TÍTULOS'),
          (valor: '${ficha.total}', rotulo: 'PELEAS'),
          (valor: seguidores, rotulo: 'SEGUIDORES'),
        ],
        ano: m.year,
        peso: nombrePeso(f.weightClass),
        campeon: ficha.campeon,
        aspecto: f.aspecto,
        deporte: d,
        perro: m.perro,
      );
    }
    final liga = m.currentLeague;
    final bool campeon = liga != null && f.rank == 0;
    final bool interino = liga != null && !campeon && m.eresCampeonInterino;
    return DatosDeTarjeta(
      nombre: f.name,
      apodo: f.nickname,
      categoria: nombrePeso(f.weightClass),
      record: '${f.wins}-${f.losses}-${f.draws}',
      estado: m.isRetired
          ? 'RETIRADO'
          : campeon
              ? 'CAMPEÓN'
              : interino
                  ? 'CAMPEÓN INTERINO'
                  : (liga != null && f.rank <= 15 ? 'N.º ${f.rank} DEL RANKING' : ''),
      donde: liga?.siglas ?? '',
      cifras: [
        if (f.titleWins > 0) (valor: '${f.titleWins}', rotulo: 'CINTURONES'),
        if (f.kos > 0) (valor: '${f.kos}', rotulo: 'NOCAUTS'),
        if (f.subs > 0) (valor: '${f.subs}', rotulo: 'SUMISIONES'),
        (valor: seguidores, rotulo: 'SEGUIDORES'),
      ].take(3).toList(),
      ano: m.year,
      org: liga?.acronym ?? '',
      siglas: liga?.siglas ?? '',
      peso: nombrePeso(f.weightClass),
      campeon: campeon || interino,
      interino: interino,
      aspecto: f.aspecto,
      perro: m.perro,
    );
  }

  static String _corto(int n) => n >= 1000000
      ? '${(n / 1000000).toStringAsFixed(1)}M'
      : n >= 10000
          ? '${(n / 1000).round()}K'
          : n >= 1000
              ? '${(n / 1000).toStringAsFixed(1)}K'
              : '$n';
}
