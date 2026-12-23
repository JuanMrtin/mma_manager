// Dónde es cada campeonato, cada año: los mundiales y los continentales cambian
// de ciudad, como los de verdad; los circuitos tienen una por prueba. Lo que ya
// tiene sede puesta va en [_puestas]; lo demás sale del año y siempre es la
// misma. Sin interfaz (test/calendario_de_deportes_test.dart).
import 'continentes.dart';
import 'disciplinas.dart';
import 'sede.dart';

const _manama = Sede('Manama', 'Bahréin', 3), _lasVegas = Sede('Las Vegas', 'EE.UU.', -8), _baku = Sede('Bakú', 'Azerbaiyán', 4), _taskent = Sede('Taskent', 'Uzbekistán', 5);
const _astana = Sede('Astaná', 'Kazajistán', 5), _budapest = Sede('Budapest', 'Hungría', 1), _paris = Sede('París', 'Francia', 1), _estambul = Sede('Estambul', 'Turquía', 3);
const _abuDabi = Sede('Abu Dabi', 'Emiratos', 4), _tokio = Sede('Tokio', 'Japón', 9), _bangkok = Sede('Bangkok', 'Tailandia', 7), _roma = Sede('Roma', 'Italia', 1);
const _belgrado = Sede('Belgrado', 'Serbia', 1), _madrid = Sede('Madrid', 'España', 1), _elCairo = Sede('El Cairo', 'Egipto', 2), _casablanca = Sede('Casablanca', 'Marruecos', 1);

/// Los Juegos que ya tienen ciudad; los de después, por turno.
const Map<int, Sede> _losJuegos = {2028: Sede('Los Ángeles', 'EE.UU.', -8), 2032: Sede('Brisbane', 'Australia', 10)};
const List<Sede> _juegosDespues = [_estambul, _madrid, Sede('Nueva Delhi', 'India', 5), _elCairo, Sede('Toronto', 'Canadá', -5), Sede('Seúl', 'Corea del Sur', 9), Sede('Berlín', 'Alemania', 1)];

/// Las que ya están dadas: organización y año.
const Map<String, Sede> _puestas = {
  'lucha.2026': _manama, 'lucha.2027': _lasVegas,
  'jd.mundial.2026': _baku,
  'sambo.2026': _taskent,
  'ba.mundial.2027': _astana, 'ba.final.2026': _taskent,
  'ma.mundial.2026': Sede('Kuala Lumpur', 'Malasia', 8),
  'gr.mundial.2026': Sede('Cracovia', 'Polonia', 1),
  'kr.copa.2026': Sede('Hangzhou', 'China', 8),
  'sd.copa.2026': Sede('Macao', 'China', 8), 'sd.copa.2027': Sede('Haikou', 'China', 8),
};

/// Un mundial va dando la vuelta al mundo.
const List<Sede> _mundo = [
  _paris, _tokio, _estambul, _abuDabi, _budapest, _lasVegas, _astana, _madrid, _bangkok, _belgrado, _baku, _elCairo,
  Sede('Seúl', 'Corea del Sur', 9), Sede('Río de Janeiro', 'Brasil', -3), _taskent, _roma,
];

const Map<String, List<Sede>> _porContinente = {
  'Europa': [Sede('Sofía', 'Bulgaria', 2), Sede('Varsovia', 'Polonia', 1), _budapest, Sede('Zagreb', 'Croacia', 1), _roma, _belgrado, _madrid, Sede('Múnich', 'Alemania', 1), Sede('Lisboa', 'Portugal', 0)],
  'América': [Sede('Ciudad de Panamá', 'Panamá', -5), Sede('Lima', 'Perú', -5), Sede('Santiago', 'Chile', -4), Sede('Monterrey', 'México', -6), Sede('Santo Domingo', 'República Dominicana', -4), Sede('Río de Janeiro', 'Brasil', -3)],
  'Asia': [_bangkok, _taskent, _astana, Sede('Nueva Delhi', 'India', 5), Sede('Yakarta', 'Indonesia', 7), Sede('Seúl', 'Corea del Sur', 9)],
  'África': [_casablanca, _elCairo, Sede('Túnez', 'Túnez', 1), Sede('Dakar', 'Senegal', 0), Sede('Luanda', 'Angola', 1)],
};

/// Los circuitos: cada mes, en un sitio.
const Map<String, Map<int, Sede>> _pruebas = {
  'jd.circuito': {2: _paris, 5: _astana, 10: _abuDabi, 12: _tokio},
  'jd.premio': {1: Sede('Lisboa', 'Portugal', 0), 3: Sede('Linz', 'Austria', 1), 9: Sede('Zagreb', 'Croacia', 1)},
  'kr.circuito': {1: _estambul, 3: _roma, 6: Sede('Rabat', 'Marruecos', 1)},
  'tk.circuito': {6: _roma, 9: _paris, 11: _astana},
  'ba.copa': {2: Sede('Foz do Iguaçu', 'Brasil', -3), 4: _astana, 6: Sede('Guiyang', 'China', 8)},
  'lb.serie': {1: Sede('Zagreb', 'Croacia', 1), 2: Sede('Tirana', 'Albania', 1), 6: _budapest},
  'gc.serie': {1: Sede('Zagreb', 'Croacia', 1), 2: Sede('Tirana', 'Albania', 1), 6: _budapest},
};

/// Lo que se hace a la vez va a la misma ciudad: las dos luchas y los dos sambos.
String _campeonato(OrgDeporte o) => switch (o.clave) {
      'lb.mundial' || 'gc.mundial' => 'lucha',
      'sb.mundial' || 'cs.mundial' => 'sambo',
      'lb.continental' || 'gc.continental' => 'luchaC',
      'sb.continental' || 'cs.continental' => 'samboC',
      'sb.copa' || 'cs.copa' => 'samboCopa',
      _ => o.clave,
    };

/// Los que no se mueven aunque los lleve una federación.
const Set<String> _fijas = {'jj.mundial', 'gr.sinkimono', 'ss.mundial'};

/// La sede de [o] en [mes] de [ano], para quien compite por [pais]; null, la de
/// siempre.
Sede? sedeDelAno(OrgDeporte o, int ano, int mes, String pais) {
  if (o.ciudad.isEmpty || o.meses.isEmpty) return null;
  if (o.esElOlimpico && hayJuegos(ano)) return _losJuegos[ano] ?? _juegosDespues[(ano ~/ 4) % _juegosDespues.length];
  final Sede? prueba = _pruebas[o.clave]?[mes];
  if (prueba != null) return prueba;
  final String c = _campeonato(o);
  final Sede? puesta = _puestas['$c.$ano'];
  if (puesta != null) return puesta;
  int turno(int n) => (ano ~/ o.cada * 5 + c.codeUnits.fold<int>(0, (s, x) => s + x)) % n;
  if (o.continental) {
    final l = _porContinente[continenteDe(pais)]!;
    return l[turno(l.length)];
  }
  final bool seMueve = o.nivel == NivelDeOrg.mundial && (o.tipo == TipoDeOrg.federacion || o.clave == 'gr.mundial') && !_fijas.contains(o.clave);
  return seMueve ? _mundo[turno(_mundo.length)] : null;
}
