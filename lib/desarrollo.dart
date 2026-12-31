// El desarrollo del peleador, sin UI: una foto de sus atributos al empezar
// cada mes, para ver cómo ha cambiado (lib/home/desarrollo.dart la pinta).
// Solo mira: no usa el azar ni toca nada del peleador.
import 'disciplinas.dart' show Deporte, nombreDeHabilidadEn;
import 'fighter.dart';

/// Los atributos que se enseñan, con su nombre, en el orden de la ficha.
const List<(String, String)> kAtributosDeLaFicha = [
  ('striking', 'Golpeo'),
  ('power', 'Poder de KO'),
  ('grappling', 'Lucha'),
  ('submissions', 'Sumisiones'),
  ('takedownDefense', 'Defensa derribo'),
  ('cardio', 'Cardio'),
  ('chin', 'Barbilla'),
  ('fightIq', 'Fight IQ'),
  ('discipline', 'Disciplina'),
  ('charisma', 'Carisma'),
  ('injuryProneness', 'Resistencia'),
];

/// Lo que se guarda de un peleador en un momento: los atributos, las
/// habilidades del gimnasio y la media.
Map<String, int> valoresDe(Fighter f) => {
      'striking': f.striking,
      'power': f.power,
      'grappling': f.grappling,
      'submissions': f.submissions,
      'takedownDefense': f.takedownDefense,
      'cardio': f.cardio,
      'chin': f.chin,
      'fightIq': f.fightIq,
      'discipline': f.discipline,
      'charisma': f.charisma,
      'injuryProneness': f.injuryProneness,
      'media': f.mediaGeneral,
      for (final e in f.subSkills.entries) e.key: e.value,
    };

/// Cómo estaba un peleador al empezar un mes.
class FotoDelMes {
  final String quien;
  final int ano;
  final int mes;
  final int edad;
  final Map<String, int> valores;

  const FotoDelMes({required this.quien, required this.ano, required this.mes, required this.edad, required this.valores});

  /// Meses desde el año 0: para restar fechas.
  int get indice => ano * 12 + mes - 1;

  Map<String, dynamic> toJson() => {'q': quien, 'a': ano, 'm': mes, 'e': edad, 'v': valores};

  static FotoDelMes? fromJson(dynamic d) {
    if (d is! Map) return null;
    final v = d['v'];
    if (v is! Map) return null;
    return FotoDelMes(
      quien: '${d['q'] ?? ''}',
      ano: (d['a'] as num?)?.toInt() ?? 0,
      mes: (d['m'] as num?)?.toInt() ?? 1,
      edad: (d['e'] as num?)?.toInt() ?? 0,
      valores: {for (final e in v.entries) '${e.key}': (e.value as num?)?.toInt() ?? 0},
    );
  }
}

/// Diez años de fotos: de sobra para la gráfica, y la partida no crece sin fin.
const int kFotosQueSeGuardan = 120;

/// La foto de [f] para el mes que empieza. Si ya había una de ese mes, la
/// cambia; si hay demasiadas, se va la más vieja.
void apuntarFoto(List<FotoDelMes> fotos, Fighter f, {required int ano, required int mes}) {
  fotos.removeWhere((x) => x.quien == f.name && x.ano == ano && x.mes == mes);
  fotos.add(FotoDelMes(quien: f.name, ano: ano, mes: mes, edad: f.age, valores: valoresDe(f)));
  while (fotos.length > kFotosQueSeGuardan) {
    fotos.removeAt(0);
  }
}

/// Las fotos de [f], de la más vieja a la más nueva.
List<FotoDelMes> fotosDe(List<FotoDelMes> fotos, Fighter f) =>
    [for (final x in fotos) if (x.quien == f.name) x]..sort((a, b) => a.indice.compareTo(b.indice));

/// La foto más reciente que tenga al menos [meses] meses respecto a hoy.
FotoDelMes? fotoDeHace(List<FotoDelMes> deEl, {required int ano, required int mes, required int meses}) {
  final int hoy = ano * 12 + mes - 1;
  FotoDelMes? mejor;
  for (final x in deEl) {
    if (hoy - x.indice >= meses) mejor = x;
  }
  return mejor;
}

/// Lo que ha cambiado cada valor desde [antes] hasta hoy.
Map<String, int> cambiosDesde(FotoDelMes antes, Fighter f) {
  final Map<String, int> hoy = valoresDe(f);
  return {
    for (final e in hoy.entries)
      if (antes.valores.containsKey(e.key)) e.key: e.value - antes.valores[e.key]!,
  };
}

/// El nombre de cualquier valor guardado: atributo, habilidad o la media.
String nombreDelValor(String clave, [Deporte? d]) {
  if (clave == 'media') return 'Media';
  for (final (k, nombre) in kAtributosDeLaFicha) {
    if (k == clave) return nombre;
  }
  return nombreDeHabilidadEn(clave, d);
}

/// En qué punto de la carrera está: sube, en su mejor momento o cuesta
/// mantenerse. Sale de la edad a la que empieza su declive
/// ([Fighter.edadDelDeclive]): un cuerpo resistente aguanta más.
enum EtapaDeCarrera { creciendo, plenitud, veterano, ultimosAnos }

EtapaDeCarrera etapaDe(int edad, int declive) => edad < declive - 6
    ? EtapaDeCarrera.creciendo
    : edad < declive
        ? EtapaDeCarrera.plenitud
        : edad < declive + 4
            ? EtapaDeCarrera.veterano
            : EtapaDeCarrera.ultimosAnos;

String nombreDeEtapa(EtapaDeCarrera e) => switch (e) {
      EtapaDeCarrera.creciendo => 'Creciendo',
      EtapaDeCarrera.plenitud => 'En su plenitud',
      EtapaDeCarrera.veterano => 'Veterano',
      EtapaDeCarrera.ultimosAnos => 'Últimos años',
    };

String explicacionDeEtapa(EtapaDeCarrera e) => switch (e) {
      EtapaDeCarrera.creciendo => 'El cuerpo aún acompaña: cada mes de trabajo se nota.',
      EtapaDeCarrera.plenitud => 'Los mejores años. Lo que se gana ahora es lo que se lleva a las grandes noches.',
      EtapaDeCarrera.veterano => 'La edad empieza a cobrarse el físico: cardio, barbilla, poder y golpeo bajan cada seis meses.',
      EtapaDeCarrera.ultimosAnos => 'Cada medio año cuesta más. La cabeza y la experiencia sostienen lo que el cuerpo pierde.',
    };
