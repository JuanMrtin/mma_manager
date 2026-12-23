part of 'resumen_animado.dart';

// ═══════════════════════════════════════════════════════════════════════════
// Los luchadores en 3D
// ═══════════════════════════════════════════════════════════════════════════
//
// Con "Luchadores en 3D" encendido en Ajustes (`AppPrefs.peleas3d`), los
// momentos de pie (golpes, caídas, KO, decisión y el derribo) se ven con
// luchadores renderizados en Blender en vez del dibujo: atlas WebP con cada
// fotograma recortado (tool/sprites3d/empaquetar.py) y lo medido de cada clip
// (tool/sprites3d/coreografia.py). El pabellón, la jaula, la cámara, los
// rótulos, los destellos y el sonido son los mismos del dibujo. Las llaves, el
// suelo y el sprawl siguen con el dibujo: no hay clips que valgan para eso.
//
// Golpe y reacción van a la vez porque se colocan con lo medido: el golpe cae
// en el fotograma en que el puño llega más lejos, la reacción empieza a
// moverse un fotograma después (`_Pareja3d.desde`) y los dos están a la
// distancia justa para que el guante toque la cara (`_Pareja3d.hueco`). Solo
// se usan las parejas que pasaron la medida (tool/sprites3d/parejas.md). El
// sonido, el temblor y el destello salen de esos mismos instantes: el guion
// del momento se rehace con ellos ([_Coreo.guion]).
//
// Medidas en metros, de lado: h hacia donde mira el luchador en su atlas, z
// hacia arriba, desde su cadera en el primer fotograma (el anclaje del atlas).
// En la escena, en alturas de luchador (1,80 m = 1).

const double _uPorMetro = 1 / 1.80;

class _Impacto3d {
  final double t, h, z;

  /// [tipo]: directo, gancho, uppercut, codo, rodilla, patada_alta,
  /// patada_media o patada_baja (de coreografia.py).
  final String miembro, objetivo, tipo;
  const _Impacto3d(this.t, this.miembro, this.objetivo, this.h, this.z, [this.tipo = '']);
}

/// Lo medido de un clip: cuánto dura, dónde está la cadera en cada fotograma
/// (a 30 por segundo), cuándo llega a la lona y sus golpes.
class _Clip3d {
  final String nombre;
  final double dur;
  final Float32List cad, cab;
  final double? suelo;
  final List<_Impacto3d> imp;
  _Clip3d(this.nombre, this.dur, this.cad, this.cab, this.suelo, this.imp);

  /// De coreografia.json (centímetros a 30 fps).
  factory _Clip3d.de(String nombre, Map<String, dynamic> c) {
    Float32List metros(Object? l) {
      final List<dynamic> pts = l as List<dynamic>? ?? const [];
      final Float32List m = Float32List(pts.length * 2);
      for (int i = 0; i < pts.length; i++) {
        final List<dynamic> p = pts[i] as List<dynamic>;
        m[i * 2] = (p[0] as num) / 100;
        m[i * 2 + 1] = (p[1] as num) / 100;
      }
      return m;
    }

    return _Clip3d(nombre, (c['dur'] as num).toDouble(), metros(c['cad']), metros(c['cab']),
        (c['suelo'] as num?)?.toDouble(), [
      for (final x in (c['imp'] as List<dynamic>? ?? const []))
        _Impacto3d((x['t'] as num).toDouble(), x['m'] as String, x['o'] as String, (x['h'] as num).toDouble(),
            (x['z'] as num).toDouble(), x['k'] as String? ?? ''),
    ]);
  }

  double cadH(double t) => _en(cad, t, 0);
  double cadZ(double t) => _en(cad, t, 1);
  double cabH(double t) => cab.isEmpty ? cadH(t) : _en(cab, t, 0);

  /// Lo más adelante que llegan su cadera o su cabeza desde el segundo [t]
  /// (hacia donde mira; en una caída hacia delante, mucho).
  double adelanteDesde(double t) {
    double m = -9;
    for (int i = (t * 30).floor().clamp(0, cad.length ~/ 2 - 1); i < cad.length ~/ 2; i++) {
      m = max(m, cad[i * 2]);
      if (i * 2 < cab.length) m = max(m, cab[i * 2]);
    }
    return m;
  }

  static double _en(Float32List l, double t, int k) {
    final int n = l.length ~/ 2;
    final double f = (t * 30).clamp(0.0, (n - 1).toDouble());
    final int i = f.floor();
    final int j = min(i + 1, n - 1);
    final double w = f - i;
    return l[i * 2 + k] * (1 - w) + l[j * 2 + k] * w;
  }
}

/// Una pareja golpe-reacción que pasó la medida.
class _Pareja3d {
  final String golpe, reaccion, fuerza, objetivo;
  final int impacto;

  /// El instante de la reacción en el que llega el golpe (justo antes de que
  /// empiece a moverse), y la distancia entre los dos anclajes para que el
  /// golpe toque.
  final double desde, hueco;
  /// Lo bien que va esta reacción con este golpe (2: la suya, como un gancho
  /// que echa la cabeza de lado; 1: vale; 0: solo si no hay otra).
  final int afin;
  const _Pareja3d(this.golpe, this.impacto, this.reaccion, this.objetivo, this.desde, this.hueco, this.fuerza,
      [this.afin = 1]);

  static _Pareja3d de(Map<String, dynamic> x) => _Pareja3d(x['g'] as String, x['i'] as int, x['r'] as String,
      x['o'] as String, (x['desde'] as num).toDouble(), (x['hueco'] as num).toDouble(), x['fuerza'] as String,
      (x['afin'] as num?)?.toInt() ?? 1);

  /// Un bloqueo o una esquiva: el golpe no entra. Empieza antes del golpe
  /// (lo ve venir), desde el principio del clip.
  bool get defensa => fuerza == 'bloqueo' || fuerza == 'esquiva';
}

/// Un clip en el atlas de un personaje: por fotograma, la página, el recorte y
/// dónde va el recorte respecto al anclaje.
class _Atlas3d {
  final double fps, ppm, anclaX, anclaY;
  final List<String> paginas;
  final Float32List f;
  _Atlas3d(this.fps, this.ppm, this.anclaX, this.anclaY, this.paginas, this.f);
  int get n => f.length ~/ 7;

  /// El fotograma del clip en su instante [ct].
  int fotograma(double ct) => (ct * fps).floor().clamp(0, n - 1);

  String paginaDe(int fotograma) => paginas[f[fotograma * 7].toInt()];
}

/// Una capa del escenario renderizado: sus tiras (cada una, una imagen de
/// 2048 px de ancho como mucho) y dónde va cada una en la escena (alturas de
/// luchador, con el centro de la lona en el origen). Los rectángulos se hacen
/// una vez: pintarla no crea nada.
class _Capa3d {
  final List<String> paginas;
  final List<Rect> src, dst;

  /// Lo que ocupa entera.
  final Rect caja;
  _Capa3d(this.paginas, this.src, this.dst) : caja = dst.reduce((a, b) => a.expandToInclude(b));

  static _Capa3d? de(Object? j) {
    if (j is! Map<String, dynamic>) return null;
    final List<dynamic> a = j['ancla'] as List<dynamic>;
    final double esc = _uPorMetro / (j['ppm'] as num).toDouble(), alto = (j['alto'] as num).toDouble();
    final double ax = (a[0] as num).toDouble(), ay = (a[1] as num).toDouble();
    final List<String> paginas = [];
    final List<Rect> src = [], dst = [];
    for (final t in j['trozos'] as List<dynamic>) {
      final double x = (t[1] as num).toDouble(), w = (t[2] as num).toDouble();
      paginas.add(t[0] as String);
      src.add(Rect.fromLTWH(0, 0, w, alto));
      dst.add(Rect.fromLTWH((x - ax) * esc, -ay * esc, w * esc, alto * esc));
    }
    return paginas.isEmpty ? null : _Capa3d(paginas, src, dst);
  }

  bool get lista => paginas.every(Sprites3d._imagenes.containsKey);

  void pintar(Canvas canvas, Paint paint) {
    for (int i = 0; i < paginas.length; i++) {
      final ui.Image? im = Sprites3d._imagenes[paginas[i]];
      if (im != null) canvas.drawImageRect(im, src[i], dst[i], paint);
    }
  }
}

(Map<String, dynamic>, Map<String, dynamic>) _decodificar3d((String, String) textos) =>
    (jsonDecode(textos.$1) as Map<String, dynamic>, jsonDecode(textos.$2) as Map<String, dynamic>);

/// Los datos y las imágenes de los luchadores en 3D. Las imágenes se
/// decodifican antes de abrir el resumen ([ResumenAnimado.tenerListo]) y se
/// sueltan al salir de la pelea y del resumen ([soltar]).
class Sprites3d {
  Sprites3d._();

  static Map<String, _Clip3d>? _clips;
  static List<_Pareja3d> _parejas = const [];
  static final Map<String, Map<String, _Atlas3d>> _atlas = {};

  /// El escenario: la jaula con la lona y, detrás, el pabellón.
  static _Capa3d? _jaula, _lejos;
  static Set<String> get _paginasDelEscenario => {...?_jaula?.paginas, ...?_lejos?.paginas};

  /// Las dos capas del escenario, decodificadas.
  static bool get _escenarioListo => (_jaula?.lista ?? false) && (_lejos?.lista ?? false);
  static Future<void>? _leyendo;

  /// Las páginas decodificadas, la última usada al final.
  static final Map<String, ui.Image> _imagenes = {};
  static final Map<String, Future<void>> _enCamino = {};
  static int _bytes = 0;

  /// Lo que puede ocupar lo decodificado sin que se use. Lo del momento que
  /// se ve y el siguiente se queda siempre (cada uno, 50-200 MB).
  static const int _tope = 64 << 20;

  static bool get _hayDatos => _clips != null && _atlas.isNotEmpty;

  static Future<void> _leerDatos() => _leyendo ??= () async {
        try {
          final String a = await rootBundle.loadString('assets/sprites3d/indice.json');
          final String b = await rootBundle.loadString('assets/sprites3d/coreografia.json');
          final (Map<String, dynamic> ind, Map<String, dynamic> cor) =
              kIsWeb ? _decodificar3d((a, b)) : await compute(_decodificar3d, (a, b));
          final Map<String, _Clip3d> clips = {};
          (cor['clips'] as Map<String, dynamic>).forEach((nombre, v) {
            clips[nombre] = _Clip3d.de(nombre, v as Map<String, dynamic>);
          });
          _parejas = [
            for (final x in cor['parejas'] as List<dynamic>) _Pareja3d.de(x as Map<String, dynamic>),
          ];
          (ind['personajes'] as Map<String, dynamic>).forEach((pj, v) {
            final Map<String, _Atlas3d> suyos = _atlas[pj] = {};
            (v as Map<String, dynamic>).forEach((nombre, a) {
              final Map<String, dynamic> m = a as Map<String, dynamic>;
              final List<dynamic> fs = m['f'] as List<dynamic>;
              final Float32List f = Float32List(fs.length * 7);
              for (int i = 0; i < fs.length; i++) {
                final List<dynamic> e = fs[i] as List<dynamic>;
                for (int k = 0; k < 7; k++) {
                  f[i * 7 + k] = (e[k] as num).toDouble();
                }
              }
              final List<dynamic> ancla = m['ancla'] as List<dynamic>;
              suyos[nombre] = _Atlas3d((m['fps'] as num).toDouble(), (m['ppm'] as num).toDouble(),
                  (ancla[0] as num).toDouble(), (ancla[1] as num).toDouble(), [
                for (final p in m['paginas'] as List<dynamic>) p as String,
              ], f);
            });
          });
          final Map<String, dynamic>? esc = ind['escenario'] as Map<String, dynamic>?;
          _jaula = _Capa3d.de(esc?['jaula']);
          _lejos = _Capa3d.de(esc?['lejos']);
          _clips = clips;
        } catch (e) {
          // Sin los atlas (o con unos rotos), el dibujo de siempre.
          debugPrint('sprites3d: sin datos ($e)');
          _clips = null;
        }
      }();

  /// Decodifica las páginas que faltan de [nombres].
  static Future<void> _cargar(Iterable<String> nombres) => Future.wait([
        for (final n in nombres) _cargarPagina(n),
      ]);

  static Future<void> _cargarPagina(String nombre) {
    final ui.Image? ya = _imagenes.remove(nombre);
    if (ya != null) {
      _imagenes[nombre] = ya;
      return Future<void>.value();
    }
    return _enCamino[nombre] ??= () async {
      try {
        final ui.ImmutableBuffer buf = await ui.ImmutableBuffer.fromAsset('assets/sprites3d/$nombre');
        final ui.ImageDescriptor d = await ui.ImageDescriptor.encoded(buf);
        final ui.Codec codec = await d.instantiateCodec();
        final ui.FrameInfo fi = await codec.getNextFrame();
        codec.dispose();
        d.dispose();
        buf.dispose();
        await _subir(fi.image);
        _imagenes[nombre] = fi.image;
        _bytes += fi.image.width * fi.image.height * 4;
      } catch (e) {
        debugPrint('sprites3d: no se pudo abrir $nombre ($e)');
      } finally {
        _enCamino.remove(nombre);
      }
    }();
  }

  /// Sube [im] a la tarjeta gráfica ya, pintando un punto suyo fuera de la
  /// pantalla: si no, la sube el primer fotograma que la usa y ese fotograma
  /// se para (medido: hasta 0,4 s en el emulador con cada golpe nuevo).
  static Future<void> _subir(ui.Image im) async {
    final ui.PictureRecorder rec = ui.PictureRecorder();
    Canvas(rec).drawImageRect(im, const Rect.fromLTWH(0, 0, 1, 1), const Rect.fromLTWH(0, 0, 1, 1), Paint());
    final ui.Picture pic = rec.endRecording();
    final ui.Image punto = await pic.toImage(1, 1);
    punto.dispose();
    pic.dispose();
  }

  /// Si se pasa del tope, fuera las que hace más que no se usan (menos las
  /// de [enUso]).
  static void _recortar(Set<String> enUso) {
    for (final String n in _imagenes.keys.toList()) {
      if (_bytes <= _tope) break;
      if (enUso.contains(n)) continue;
      final ui.Image im = _imagenes.remove(n)!;
      _bytes -= im.width * im.height * 4;
      im.dispose();
    }
  }

  /// Suelta todas las imágenes (al salir de la pelea o del resumen).
  static void soltar() {
    for (final ui.Image im in _imagenes.values) {
      im.dispose();
    }
    _imagenes.clear();
    _bytes = 0;
  }

  /// Para los tests, con los atlas de verdad: las páginas que carga el
  /// momento k, las que se pintan (a 60 por segundo) y las que tienen en total
  /// sus clips.
  @visibleForTesting
  static Future<({Set<String> carga, Set<String> pinta, Set<String> clips})?> probarPaginas(MomentoClave m,
      {ArmaDeFinal? arma}) async {
    await _leerDatos();
    final _Coreo? c = _coreo([m], 0, false, arma, false);
    if (c == null) return null;
    final Set<String> pinta = {}, clips = {};
    for (final (_Pista p, String pj) in [(c.actor, c.pjActor), (c.receptor, c.pjReceptor)]) {
      for (double t = 0; t <= c.guion.ms / 1000; t += 1 / 60) {
        final _Tramo tr = p.en(t);
        if (tr.oculto) continue;
        final _Atlas3d a = _atlas[pj]![tr.dibujo ?? tr.clip]!;
        pinta.add(a.paginaDe(a.fotograma(tr.clipEn(t))));
        clips.addAll(a.paginas);
      }
    }
    return (carga: c.paginas, pinta: pinta, clips: clips);
  }

  static bool _todasListas(_Coreo c) => c.paginas.every(_imagenes.containsKey);

  /// Para los tests: lee los datos de [coreografia] (el JSON de
  /// coreografia.py) con un atlas vacío para cada clip, sin imágenes.
  @visibleForTesting
  static void probarCon(String coreografia) {
    _hechas.clear();
    _atlas.clear();
    _leyendo = null;
    final Map<String, dynamic> cor = jsonDecode(coreografia) as Map<String, dynamic>;
    _clips = {
      for (final MapEntry<String, dynamic> e in (cor['clips'] as Map<String, dynamic>).entries)
        e.key: _Clip3d.de(e.key, e.value as Map<String, dynamic>),
    };
    _parejas = [
      for (final x in cor['parejas'] as List<dynamic>) _Pareja3d.de(x as Map<String, dynamic>),
    ];
    for (final pj in ['A', 'B']) {
      _atlas[pj] = {for (final c in _clips!.keys) c: _Atlas3d(15, 233, 0, 0, ['$pj.webp'], Float32List(7))};
    }
  }

  /// Para los tests: la coreografía del momento k, y dónde está cada uno en
  /// cada golpe. Cada golpe dice el hueco medido y el que hay de verdad entre
  /// los anclajes, y en qué instante va la reacción y en cuál tenía que ir.
  /// Si el clip está en el atlas de los dos personajes (para los tests).
  @visibleForTesting
  static bool hayClip(String clip) => _atlas.isNotEmpty && _atlas.values.every((a) => a.containsKey(clip));

  @visibleForTesting
  static List<Map<String, Object>>? probar(List<MomentoClave> ms, int k,
      {bool empate = false, ArmaDeFinal? arma, bool soloPunos = false}) {
    final _Coreo? c = _coreo(ms, k, empate, arma, soloPunos);
    if (c == null) return null;
    return [
      for (final x in c.comprobar)
        () {
          final double t = x['t']! as double;
          final bool delActor = x['delActor']! as bool;
          final _Pista pa = delActor ? c.actor : c.receptor, pd = delActor ? c.receptor : c.actor;
          final _Tramo ta = pa.en(t), td = pd.en(t);
          return {
            ...x,
            'clipDelQuePega': ta.clip,
            'instanteDelGolpe': ta.clipEn(t),
            'clipDelQueRecibe': td.clip,
            'instanteDeLaReaccion': td.clipEn(t),
            'huecoDeVerdad': (td.xEn(t) - ta.xEn(t)).abs(),
            'mismoLado': (td.xEn(t) - ta.xEn(t)) * (delActor ? 1 : -1) > 0,
          };
        }(),
    ];
  }

  /// Para los tests: la pista de cada uno (clip y desde cuándo).
  @visibleForTesting
  static List<List<(String, double)>>? pistas(List<MomentoClave> ms, int k,
      {bool empate = false, ArmaDeFinal? arma, bool soloPunos = false}) {
    final _Coreo? c = _coreo(ms, k, empate, arma, soloPunos);
    if (c == null) return null;
    return [
      for (final p in [c.actor, c.receptor])
        [for (final t in p.tramos) (t.clip, t.t0)],
    ];
  }

  // ── Las coreografías ──────────────────────────────────────────────────────

  static final Map<String, _Coreo?> _hechas = {};

  /// El personaje de cada esquina: el que viste el color del rival es el
  /// rival. Hay dos renderizados: A (calzona azul) y B (roja).
  static String get _pjRival => AppTheme.rival == AppColors.cornerRed ? 'B' : 'A';
  static String get _pjTuyo => _pjRival == 'A' ? 'B' : 'A';

  static String _clave(List<MomentoClave> ms, int k, bool empate, ArmaDeFinal? arma, bool soloPunos) =>
      '${ResumenAnimado._claveDelMovimiento(ms, k, empate, arma, true, soloPunos)}|$_pjRival';

  /// La coreografía del momento k, o null si va con el dibujo.
  static _Coreo? _coreo(List<MomentoClave> ms, int k, bool empate, ArmaDeFinal? arma, bool soloPunos) {
    if (!_hayDatos) return null;
    final String clave = _clave(ms, k, empate, arma, soloPunos);
    if (_hechas.containsKey(clave)) return _hechas[clave];
    if (_hechas.length > 40) _hechas.clear();
    _Coreo? c;
    try {
      final MomentoClave m = ms[k];
      final bool actuaElRival = m.tono < 0 && !(m.tipo == TipoDeMomento.decision && empate);
      c = _Coreografo(
        guion: _guionDelMomento(ms, k, empate, arma, soloPunos: soloPunos),
        momento: m,
        arma: _armaDelMomento(ms, k, arma),
        empate: empate,
        // Siempre la misma para el mismo momento (Object.hash cambia de una
        // ejecución a otra).
        semilla: clave.codeUnits.fold<int>(0x811c9dc5, (h, c) => ((h ^ c) * 0x01000193) & 0x7fffffff),
        pjActor: actuaElRival ? _pjRival : _pjTuyo,
        pjReceptor: actuaElRival ? _pjTuyo : _pjRival,
      ).hacer();
    } catch (e) {
      debugPrint('sprites3d: coreografía imposible ($e)');
      c = null;
    }
    return _hechas[clave] = c;
  }

  /// Las páginas de los momentos [desde] a [desde] + [cuantos] - 1.
  static Set<String> _paginasDe(List<MomentoClave> ms, int desde, int cuantos, bool empate, ArmaDeFinal? arma,
      bool soloPunos) {
    final Set<String> paginas = {};
    for (int k = max(0, desde); k < min(ms.length, desde + cuantos); k++) {
      paginas.addAll(_coreo(ms, k, empate, arma, soloPunos)?.paginas ?? const []);
    }
    return paginas;
  }

  /// Prepara los momentos en 3D: los datos, la coreografía y las imágenes del
  /// primero (las de los demás, al llegar al anterior: [alEmpezar]). Todas a
  /// la vez no caben en un móvil modesto.
  static Future<void> preparar(List<MomentoClave> ms, {bool empate = false, ArmaDeFinal? arma, bool soloPunos = false}) async {
    if (!ResumenAnimado.en3d) return;
    await _leerDatos();
    if (!_hayDatos) return;
    await _cargar({..._paginasDelEscenario, ..._paginasDe(ms, 0, 1, empate, arma, soloPunos)});
  }

  /// Al empezar el momento k: sus imágenes, ya; las del siguiente, mientras
  /// se ve; las de antes, fuera si pasan del tope. Termina cuando están las
  /// de k (enseguida si ya estaban).
  static Future<void> alEmpezar(List<MomentoClave> ms, int k, bool empate, ArmaDeFinal? arma, bool soloPunos) async {
    if (!ResumenAnimado.en3d) return;
    await _leerDatos();
    if (!_hayDatos) return;
    final Set<String> ahora = {..._paginasDelEscenario, ..._paginasDe(ms, k, 1, empate, arma, soloPunos)};
    final Set<String> luego = _paginasDe(ms, k + 1, 1, empate, arma, soloPunos);
    _recortar({...ahora, ...luego});
    await _cargar(ahora);
    _cargar(luego).ignore();
  }

  /// Si el momento k se verá en 3D (con los datos ya leídos; si no, no se sabe
  /// aún y se dice que no).
  static bool _en3d(List<MomentoClave> ms, int k, bool empate, ArmaDeFinal? arma, bool soloPunos) =>
      ResumenAnimado.en3d && _hayDatos && _coreo(ms, k, empate, arma, soloPunos) != null;

  /// La coreografía del momento si ya se puede pintar (datos e imágenes).
  static _Coreo? _lista(List<MomentoClave> ms, int k, bool empate, ArmaDeFinal? arma, bool soloPunos) {
    if (!ResumenAnimado.en3d || !_hayDatos) return null;
    final _Coreo? c = _coreo(ms, k, empate, arma, soloPunos);
    return c != null && _todasListas(c) ? c : null;
  }
}

/// Lo que se ve en 3D: todo menos lo que pasa en el suelo sin acabar la
/// pelea (la llave que no entra, el sprawl, la reversión), que no tiene
/// animaciones. De las sumisiones que acaban la pelea, por ahora solo la
/// palanca de brazo ([ArmaDeFinal.armbar]); las demás llaves se añadirán más
/// adelante y mientras tanto se cuentan con texto. El ground and pound final
/// sí: el derribo y el que gana celebra.
bool _seVeEn3d(TipoDeMomento tipo, ArmaDeFinal? arma) =>
    tipo != TipoDeMomento.sumision &&
    tipo != TipoDeMomento.sprawl &&
    tipo != TipoDeMomento.reversion &&
    (tipo != TipoDeMomento.sumisionFinal || arma == ArmaDeFinal.armbar);

// ── La coreografía de un momento ─────────────────────────────────────────────

/// Un trozo de la pista de un luchador: un clip desde [t0] (segundos del
/// guion) empezando en su instante [c0]. El anclaje (sus pies) se desliza
/// entre los puntos de [xs]: así llega a la distancia del siguiente golpe.
class _Tramo {
  final String clip;
  final double t0, c0, dur;
  final bool bucle, espejo;

  /// El atlas que se pinta, si no es el de [clip] (que da las medidas): en la
  /// palanca, los dos van en la misma imagen.
  final String? dibujo;

  /// No se pinta (va dentro de la imagen del otro), pero cuenta para la cámara.
  final bool oculto;

  /// (instante, anclaje en metros), en orden. Entre dos, suave.
  final List<(double, double)> xs;
  _Tramo(this.clip, this.t0, this.c0, this.dur, double x,
      {required this.espejo, this.bucle = false, this.dibujo, this.oculto = false})
      : xs = [(t0, x)];

  double xEn(double t) {
    if (t <= xs.first.$1) return xs.first.$2;
    for (int i = 0; i < xs.length - 1; i++) {
      final (double ta, double xa) = xs[i];
      final (double tb, double xb) = xs[i + 1];
      if (t <= tb) return tb - ta < 1e-6 ? xb : xa + (xb - xa) * Curves.easeInOut.transform(((t - ta) / (tb - ta)).clamp(0.0, 1.0));
    }
    return xs.last.$2;
  }

  /// El instante del clip en [t]: en bucle da la vuelta; si no, se queda en
  /// el último fotograma (el que cae, en la lona).
  double clipEn(double t) {
    final double c = c0 + (t - t0);
    if (bucle) return c % dur;
    return c.clamp(0.0, max(0.0, dur - 1 / 30));
  }

  double get signo => espejo ? -1 : 1;
}

class _Pista {
  final List<_Tramo> tramos = [];
  _Tramo en(double t) {
    for (int i = tramos.length - 1; i > 0; i--) {
      if (t >= tramos[i].t0) return tramos[i];
    }
    return tramos.first;
  }

  /// Las páginas del atlas de [pj] que se ven de 0 a [total] segundos: de cada
  /// clip, solo las del trozo que sale (una caída larga ocupa 45 MB y a veces
  /// solo se ve el principio).
  Set<String> paginasDe(String pj, double total) {
    final Set<String> r = {};
    for (int i = 0; i < tramos.length; i++) {
      final _Tramo tr = tramos[i];
      if (tr.oculto) continue;
      final _Atlas3d a = Sprites3d._atlas[pj]![tr.dibujo ?? tr.clip]!;
      if (a.n == 0 || a.paginas.length == 1) {
        r.addAll(a.paginas);
        continue;
      }
      // Medio fotograma a cada paso (no se salta ninguno) y uno de margen.
      final double fin = (i + 1 < tramos.length ? tramos[i + 1].t0 : total) + 1 / a.fps;
      for (double t = i == 0 ? 0 : tr.t0; t <= fin; t += 0.5 / a.fps) {
        r.add(a.paginaDe(a.fotograma(tr.clipEn(t))));
      }
    }
    return r;
  }
}

/// Lo que se ve de un momento en 3D: las dos pistas, el guion con los golpes
/// donde caen de verdad, dónde fue cada golpe y las páginas que necesita.
class _Coreo {
  final _Pista actor, receptor;
  final _Guion guion;
  final List<Offset> donde;
  final String pjActor, pjReceptor;
  final Set<String> paginas;

  /// El de delante: el que actúa, salvo que se diga otra cosa.
  final bool receptorDelante;

  /// Cada golpe, para comprobarlo: cuándo, quién, qué clips, dónde tenía
  /// que estar el que pega y en qué instante tenía que estar la reacción.
  final List<Map<String, Object>> comprobar;
  _Coreo(this.actor, this.receptor, this.guion, this.donde, this.pjActor, this.pjReceptor, this.paginas,
      {this.receptorDelante = false, this.comprobar = const []});
}

/// Un clip de golpe y, para cada golpe suyo que se ve, su reacción. [clave]
/// es el que cae en el instante del guion.
class _Plan {
  final String clip;

  /// Cada golpe que se ve (su índice en el clip) con las reacciones que
  /// valen: al colocarlo se elige la que menos obliga a moverse al que pega.
  final List<(int, List<_Pareja3d>)> imps;
  final int clave;
  const _Plan(this.clip, this.imps, this.clave);
}

/// Un golpe del guion, ya con quién lo da.
class _Ev {
  final double t, fuerza;
  final bool delActor;
  final _Parte parte;
  _Ev(this.t, this.fuerza, this.delActor, this.parte);
}

class _Lado {
  final _Pista pista = _Pista();

  /// Hacia dónde mira: el que actúa a la derecha (1), el otro a la izquierda.
  final double s;

  /// Desde cuándo puede empezar otra cosa.
  double libre = 0;

  /// En un derribo, cuándo acaba el clip del que derriba (ya de pie).
  double libreDelDerribo = 0;
  final String guardia;
  final double faseGuardia;
  _Lado(this.s, this.guardia, this.faseGuardia);
}

class _Coreografo {
  final _Guion guion;
  final MomentoClave momento;
  final ArmaDeFinal? arma;
  final bool empate;
  final String pjActor, pjReceptor;
  final Random azar;
  _Coreografo({
    required this.guion,
    required this.momento,
    required this.arma,
    required this.empate,
    required int semilla,
    required this.pjActor,
    required this.pjReceptor,
  }) : azar = Random(semilla);

  Map<String, _Clip3d> get _clips => Sprites3d._clips!;
  late final double total = guion.ms / 1000;
  late final _Lado act = _Lado(1, _elige(['Fighting Idle', 'Mma Guardia parado']), 0);
  late final _Lado rec = _Lado(-1, _elige(['Fighting Idle', 'Mma Guardia parado']), 0.7);
  final List<_Golpe> golpes = [];
  final List<Offset> donde = [];
  final List<Map<String, Object>> comprobar = [];
  String? _ultimoGolpe;

  T2 _elige<T2>(List<T2> l) => l[azar.nextInt(l.length)];

  bool _hay(String clip) =>
      _clips.containsKey(clip) &&
      (Sprites3d._atlas[pjActor]?.containsKey(clip) ?? false) &&
      (Sprites3d._atlas[pjReceptor]?.containsKey(clip) ?? false);

  // ── Las pistas ──

  /// Dónde está la cadera de [l] en [t] (metros, en la escena).
  double cadera(_Lado l, double t) {
    final _Tramo tr = l.pista.en(t);
    return tr.xEn(t) + tr.signo * _clips[tr.clip]!.cadH(tr.clipEn(t));
  }

  /// Pone [clip] en la pista de [l] desde [t0]: corta lo anterior y, si no se
  /// da [x], sigue donde estaba la cadera.
  _Tramo poner(_Lado l, String clip, double t0,
      {double c0 = 0, bool bucle = false, double? x, bool? espejo, String? dibujo, bool oculto = false}) {
    final _Clip3d c = _clips[clip]!;
    final bool esp = espejo ?? l.s < 0;
    final double xc = l.pista.tramos.isEmpty ? 0 : cadera(l, t0) - (esp ? -1 : 1) * c.cadH(c0);
    l.pista.tramos.removeWhere((tr) => tr.t0 >= t0 - 1e-6);
    final _Tramo tr = _Tramo(clip, t0, c0, c.dur, x ?? xc, espejo: esp, bucle: bucle, dibujo: dibujo, oculto: oculto);
    l.pista.tramos.add(tr);
    return tr;
  }

  /// En guardia hasta [t] si lo último ya ha acabado (no después de caer).
  void guardiaHasta(_Lado l, double t) {
    if (l.pista.tramos.isEmpty) return;
    final _Tramo u = l.pista.tramos.last;
    if (u.bucle) return;
    final double fin = u.t0 + u.dur - u.c0;
    if (fin < t - 0.05 && !_seQuedaEnElSuelo(u.clip)) {
      poner(l, l.guardia, fin, c0: l.faseGuardia, bucle: true);
    }
  }

  bool _seQuedaEnElSuelo(String clip) => _clips[clip]?.suelo != null;

  /// Lleva el anclaje de [l] a [x] en [t]: en la guardia de antes, si da
  /// tiempo (se acerca o se aleja moviéndose), y si no, al empezar el clip.
  void llevar(_Lado l, _Tramo nuevo, double xQuiere, double t, double hasta) {
    final double d = xQuiere - nuevo.xs.first.$2;
    if (d.abs() < 0.005) return;
    final int i = l.pista.tramos.indexOf(nuevo);
    final _Tramo? antes = i > 0 ? l.pista.tramos[i - 1] : null;
    if (antes != null && antes.bucle && t - antes.t0 >= 0.3) {
      final double a = max(antes.t0, t - 0.7);
      final double xa = antes.xEn(a);
      antes.xs
        ..removeWhere((p) => p.$1 >= a)
        ..add((a, xa))
        ..add((t - 0.04, xa + d));
      nuevo.xs[0] = (nuevo.t0, nuevo.xs[0].$2 + d);
      return;
    }
    nuevo.xs
      ..clear()
      ..add((nuevo.t0, xQuiere - d))
      ..add((hasta, xQuiere));
  }

  // ── Elegir golpe y reacción ──

  static const Map<_Parte, List<String>> _miembros = {
    _Parte.manoD: ['puno_L'],
    _Parte.manoT: ['puno_R'],
    _Parte.codoT: ['codo_R', 'codo_L'],
    _Parte.rodillaT: ['rod_R', 'rod_L'],
    _Parte.pieT: ['pie_R', 'pie_L'],
    _Parte.pieD: ['pie_L', 'pie_R'],
  };

  /// Lo que se deja seguir un clip de golpe después de su último golpe: lo
  /// que tarda en volver a la guardia.
  static const double _corte = 0.45;

  /// Las reacciones medidas al golpe [i] de [clip] con alguna de [fuerzas],
  /// las que van mejor con ese golpe primero (y las de la fuerza que va antes
  /// en la lista, a igualdad).
  List<_Pareja3d> _reaccionesA(String clip, int i, List<String> fuerzas) {
    final List<_Pareja3d> l = [
      for (final p in Sprites3d._parejas)
        if (p.golpe == clip && p.impacto == i && fuerzas.contains(p.fuerza) && _hay(p.reaccion) && !atraviesa(p)) p,
    ];
    final Map<_Pareja3d, double> orden = {
      for (final p in l) p: -p.afin * 10.0 + fuerzas.indexOf(p.fuerza) + (p.reaccion == _ultimaReaccion ? 3 : 0) + azar.nextDouble(),
    };
    return l..sort((x, y) => orden[x]!.compareTo(orden[y]!));
  }

  /// Si el que recibe, al reaccionar, se le echa encima al que pega: un KO que
  /// cae hacia delante, la cabeza o la cadera a menos de 40 cm de la cadera
  /// del otro. Esa pareja no se usa: que caiga donde no hay nadie. Quien se
  /// queda de rodillas (el hígado, un rodillazo) puede acabar a sus pies, a
  /// 15 cm: no le atraviesa, se dobla delante de él.
  bool atraviesa(_Pareja3d p) => cercania(p) < minimoDe(p);

  /// Lo más cerca que llega quien recibe (cabeza o cadera) a la cadera de
  /// quien pega, en metros.
  double cercania(_Pareja3d p) {
    final _Clip3d? cr = _clips[p.reaccion], cg = _clips[p.golpe];
    if (cr == null || cg == null || cg.imp.length <= p.impacto) return 9;
    return p.hueco - cg.cadH(cg.imp[p.impacto].t) - cr.adelanteDesde(p.desde);
  }

  double minimoDe(_Pareja3d p) {
    final _Clip3d? cr = _clips[p.reaccion];
    return cr != null && cr.cadZ(cr.dur) > 0.5 ? 0.15 : 0.40;
  }

  String? _ultimaReaccion;

  /// Un clip de golpe con la reacción de cada golpe suyo que se ve. Un clip
  /// con varios golpes es una combinación: cada golpe lleva su reacción, y
  /// ninguno se queda en el aire.
  _Plan? _armar(_Pareja3d p, bool decisivo) {
    final _Clip3d c = _clips[p.golpe]!;
    final double ti = c.imp[p.impacto].t;
    final List<(int, List<_Pareja3d>)> imps = [];
    if (decisivo) {
      // Después del que acaba, nada: el otro ya se va al suelo.
      if (c.imp.any((x) => x.t > ti && x.t <= ti + _corte)) return null;
      for (int j = 0; j < c.imp.length; j++) {
        if (c.imp[j].t >= ti) continue;
        final List<_Pareja3d> q = _reaccionesA(p.golpe, j, const ['leve', 'fuerte']);
        if (q.isEmpty) return null;
        imps.add((j, q));
      }
      imps.add((p.impacto, [p]));
      return _Plan(p.golpe, imps, imps.length - 1);
    }
    // Si no, el primero del clip, y los que le siguen de seguido.
    if (c.imp.any((x) => x.t < ti)) return null;
    imps.add((p.impacto, [p]));
    double ultimo = ti;
    for (int j = 0; j < c.imp.length; j++) {
      final double tj = c.imp[j].t;
      if (tj <= ti) continue;
      if (tj > ultimo + _corte) break;
      final List<_Pareja3d> q = _reaccionesA(p.golpe, j, const ['leve', 'fuerte']);
      if (q.isEmpty) return null;
      imps.add((j, q));
      ultimo = tj;
    }
    return _Plan(p.golpe, imps, 0);
  }

  _Plan? elegir(_Parte parte, List<String> objetivos, List<String> fuerzas,
      {required bool decisivo, Set<String> evitar = const {}}) {
    final List<String> pedidos = _miembros[parte] ?? const ['puno_L'];
    String familia(String m) => m.split('_').first;
    // Primero con lo que pide el guion; si no hay, con la misma familia
    // (cualquier puño) y, si tampoco, con lo que haya.
    final bool cerca = pedidos.any((m) => m.startsWith('rod') || m.startsWith('codo'));
    final List<bool Function(String)> niveles = [
      (m) => pedidos.contains(m),
      (m) => pedidos.any((x) => familia(x) == familia(m)),
      // Lo de cerca (rodilla, codo) no se cambia por una patada.
      (m) => !cerca || !m.startsWith('pie'),
    ];
    // Leve y fuerte van juntas: manda que la reacción sea la de ese golpe
    // (un gancho, de lado; un uppercut, hacia arriba) y, a igualdad, la
    // fuerza pedida. Las defensas y las caídas, cada una en su sitio.
    final List<List<String>> tandas = [];
    for (final String fz in fuerzas) {
      final bool normal = fz == 'leve' || fz == 'fuerte';
      if (normal && tandas.isNotEmpty && tandas.last.every((x) => x == 'leve' || x == 'fuerte')) {
        tandas.last.add(fz);
      } else {
        tandas.add([fz]);
      }
    }
    // Manda el arma: antes un rodillazo al cuerpo que un puñetazo a la
    // cabeza (un KO de rodilla que acabe con un puño no se entiende); y un KO
    // de gancho o de uppercut, primero con ese golpe. Luego, la fuerza
    // (defensa, golpe, KO) y el sitio.
    final String? tipoPedido = decisivo ? _tipoDelArma : null;
    for (final bool soloTipo in [if (tipoPedido != null) true, false]) {
      for (int n = 0; n < niveles.length; n++) {
        final bool Function(String) vale = niveles[n];
        for (final List<String> tanda in tandas) {
          // Una defensa solo contra el golpe pedido (o su familia): si no
          // hay, el golpe entra limpio (la tanda siguiente), no otro golpe
          // cualquiera.
          final bool defensa = tanda.every((x) => x == 'bloqueo' || x == 'esquiva');
          if (defensa && n == niveles.length - 1) continue;
          for (final String obj in objetivos) {
          final List<_Pareja3d> l = [
            for (final p in Sprites3d._parejas)
              if (tanda.contains(p.fuerza) &&
                  p.objetivo == obj &&
                  !atraviesa(p) &&
                  !evitar.contains(p.golpe) &&
                  _hay(p.golpe) &&
                  _hay(p.reaccion) &&
                  _clips[p.golpe]!.imp.length > p.impacto &&
                  (!soloTipo || _clips[p.golpe]!.imp[p.impacto].tipo == tipoPedido) &&
                  vale(_clips[p.golpe]!.imp[p.impacto].miembro))
                p,
          ];
          // La más afín primero; que no se repita el mismo golpe ni la misma
          // reacción dos veces seguidas; y, si no, al azar.
          final Map<_Pareja3d, double> orden = {
            for (final p in l)
              p: -p.afin * 10.0 +
                  tanda.indexOf(p.fuerza) +
                  (p.golpe == _ultimoGolpe ? 5 : 0) +
                  (p.reaccion == _ultimaReaccion ? 3 : 0) +
                  azar.nextDouble() * 2,
          };
          l.sort((x, y) => orden[x]!.compareTo(orden[y]!));
          for (final p in l) {
            final _Plan? plan = _armar(p, decisivo);
            if (plan != null) {
              _ultimoGolpe = p.golpe;
              _ultimaReaccion = p.reaccion;
              return plan;
            }
          }
        }
      }
    }
    }
    return null;
  }

  /// A qué va cada golpe: la cabeza casi siempre con las manos; las patadas,
  /// según el arma.
  List<String> objetivosDe(_Parte parte, bool decisivo) {
    if (decisivo) {
      switch (arma) {
        case ArmaDeFinal.higado:
          return ['body'];
        case ArmaDeFinal.patadaBaja:
          return ['pierna', 'body'];
        case ArmaDeFinal.patadaAlta:
          return ['head', 'body'];
        default:
          return ['head', 'body'];
      }
    }
    final double r = azar.nextDouble();
    return switch (parte) {
      _Parte.pieT || _Parte.pieD => r < 0.4 ? ['body', 'head', 'pierna'] : (r < 0.7 ? ['pierna', 'body'] : ['head', 'body']),
      _Parte.rodillaT => ['body', 'head'],
      _ => r < 0.7 ? ['head', 'body'] : ['body', 'head'],
    };
  }

  /// El tipo de golpe con el que acaba un KO (uno de gancho, con un gancho;
  /// uno de patada baja, con una patada a la pierna).
  String? get _tipoDelArma => switch (arma) {
        ArmaDeFinal.cruzado => 'directo',
        ArmaDeFinal.gancho => 'gancho',
        ArmaDeFinal.uppercut => 'uppercut',
        ArmaDeFinal.patadaBaja => 'patada_baja',
        _ => null,
      };

  /// La parte con la que acaba según el arma del final.
  _Parte parteDelArma(_Parte deGuion) => switch (arma) {
        ArmaDeFinal.patadaAlta || ArmaDeFinal.patadaBaja => _Parte.pieT,
        ArmaDeFinal.rodilla => _Parte.rodillaT,
        ArmaDeFinal.codo => _Parte.codoT,
        ArmaDeFinal.cruzado || ArmaDeFinal.gancho || ArmaDeFinal.uppercut || ArmaDeFinal.higado => _Parte.manoT,
        _ => deGuion,
      };

  // ── El momento ──

  _Coreo? hacer() {
    final TipoDeMomento tipo = momento.tipo;
    // En el suelo no hay animaciones: las llaves que no acaban la pelea, el
    // sprawl y la reversión no se ven en 3D (ver [ResumenAnimado.seVe]).
    if (!_seVeEn3d(tipo, arma)) return null;
    if (!_hay(act.guardia) || !_hay(rec.guardia)) return null;
    poner(act, act.guardia, 0, c0: act.faseGuardia, bucle: true, x: -0.55);
    poner(rec, rec.guardia, 0, c0: rec.faseGuardia, bucle: true, x: 0.55);

    // El final en el suelo (una llave, golpes abajo): lo derriba, se levanta
    // y celebra; el otro se queda en la lona.
    final bool finalEnElSuelo = tipo == TipoDeMomento.sumisionFinal || (tipo == TipoDeMomento.ko && arma == ArmaDeFinal.gnp);
    if (tipo == TipoDeMomento.sumisionFinal && arma == ArmaDeFinal.armbar && palanca()) {
      // La palanca de brazo, entera: ya en el suelo, hasta que palmea.
    } else if (finalEnElSuelo) {
      if (!derribo()) return null;
      act.libre = act.libreDelDerribo;
      celebrar(act, max(act.libre, guion.tRotulo * total - 0.25));
    } else if (tipo == TipoDeMomento.derribos) {
      if (!derribo()) return null;
    } else {
      golpesDelGuion(tipo);
    }
    if (tipo == TipoDeMomento.decision) decision();
    if (tipo == TipoDeMomento.ko) celebrar(act, max(act.libre, guion.tRotulo * total - 0.25));
    guardiaHasta(act, total);
    guardiaHasta(rec, total);
    centrar();
    return terminar(receptorDelante: tipo == TipoDeMomento.derribos);
  }

  void golpesDelGuion(TipoDeMomento tipo) {
    final List<_Ev> evs = [
      for (final g in guion.golpes)
        if (!g.suelo && _pegan.contains(g.parte) && (g.delActor || guion.losDosPegan))
          _Ev(g.t * total, g.fuerza, g.delActor, g.parte),
    ]..sort((a, b) => a.t.compareTo(b.t));
    final bool conFinal = tipo == TipoDeMomento.ko || tipo == TipoDeMomento.caida;
    double tFuerte = -1;
    double fz = -1;
    for (final e in evs) {
      if (e.delActor && e.fuerza >= fz) {
        fz = e.fuerza;
        tFuerte = e.t;
      }
    }
    // En la decisión, solo hasta que se separan a esperar.
    final double hasta = tipo == TipoDeMomento.decision ? 0.46 * total : total - 0.3;
    for (final e in evs) {
      if (e.t > hasta) continue;
      final bool decisivo = conFinal && e.delActor && (e.t - tFuerte).abs() < 1e-6;
      // Lo que ya va dentro de una combinación de antes, ya está.
      if (!decisivo && e.t < (e.delActor ? act : rec).libre - _corte) continue;
      final _Parte parte = decisivo ? parteDelArma(e.parte) : e.parte;
      final List<String> fuerzas = decisivo
          ? (tipo == TipoDeMomento.ko
              ? (arma == ArmaDeFinal.higado || arma == ArmaDeFinal.patadaBaja
                  ? ['caida', 'ko', 'fuerte']
                  : ['ko', 'caida', 'fuerte'])
              : ['caida', 'fuerte'])
          : [
              // Uno de cada tres que no deciden, lo para o lo esquiva.
              if (e.fuerza < 0.8 && azar.nextDouble() < 0.33) ...(azar.nextBool() ? ['bloqueo', 'esquiva'] : ['esquiva', 'bloqueo']),
              ...(e.fuerza >= 0.8 ? ['fuerte', 'leve'] : ['leve', 'fuerte']),
            ];
      final List<String> objetivos = objetivosDe(parte, decisivo);
      final Set<String> probados = {};
      for (int intento = 0; intento < 8; intento++) {
        final _Plan? plan = elegir(parte, objetivos, fuerzas, decisivo: decisivo, evitar: probados);
        if (plan == null) break;
        if (golpe(e, plan, decisivo: decisivo, limite: decisivo || !conFinal || tFuerte < e.t ? null : tFuerte - 0.6)) {
          break;
        }
        probados.add(plan.clip);
      }
    }
  }

  /// En una combinación, lo más que se desliza el que pega entre golpe y
  /// golpe (medio paso: más se nota que patina).
  static const double _pasoMaximo = 0.28;

  /// Un clip de golpe con sus reacciones. Si no cabe en su sitio, se retrasa
  /// un poco o, si no es el decisivo, se deja (true: hecho). Si la
  /// combinación obliga al que pega a deslizarse demasiado, false: otro clip.
  bool golpe(_Ev e, _Plan plan, {required bool decisivo, double? limite}) {
    final _Lado a = e.delActor ? act : rec, d = e.delActor ? rec : act;
    final _Clip3d cg = _clips[plan.clip]!;
    // La reacción entra dos fotogramas antes de su golpe, ya en el instante
    // del clip en que va a empezar a moverse (algunos, como el KO, tienen
    // medio segundo quieto al principio).
    // Una defensa, desde su principio.
    double antesDe(_Pareja3d p) => p.defensa ? p.desde : min(p.desde, 2 / 30);
    // Defenderse y que el siguiente golpe de la combinación entre cortaría
    // la defensa a medias: solo golpes sueltos.
    if (plan.imps.first.$2.first.defensa && plan.imps.length > 1) return false;
    final double antes0 = plan.imps.first.$2.map(antesDe).reduce(max);
    final double tPrimero = cg.imp[plan.imps.first.$1].t, tClave = cg.imp[plan.imps[plan.clave].$1].t;
    final double tUltimo = cg.imp[plan.imps.last.$1].t;
    double tg0 = max(e.t - tClave, max(a.libre, d.libre - (tPrimero - antes0)));
    tg0 = max(tg0, max(0.05, antes0 + 0.05 - tPrimero));
    final double tImpClave = tg0 + tClave;
    if (!decisivo &&
        (tImpClave > e.t + 0.4 || (limite != null && tg0 + tUltimo > limite) || tg0 + tUltimo > total - 0.25)) {
      return true;
    }
    guardiaHasta(a, tg0);
    guardiaHasta(d, tg0 + tPrimero - antes0);

    // El ensayo: para cada golpe, la reacción con la que el que pega menos
    // se mueve desde el golpe anterior, y dónde queda cada uno.
    final List<_Pareja3d> elegidas = [];
    final List<double> xRs = [], xQs = [], tr0s = [];
    for (int k = 0; k < plan.imps.length; k++) {
      final (int j, List<_Pareja3d> opciones) = plan.imps[k];
      final double tImp = tg0 + cg.imp[j].t;
      _Pareja3d? mejor;
      double mejorNota = double.infinity, xR = 0, xQ = 0, tr0 = 0;
      for (final _Pareja3d p in opciones) {
        final double antes = antesDe(p), c0 = p.desde - antes, t0 = tImp - antes;
        final double caderaD = k == 0
            ? cadera(d, t0)
            : xRs[k - 1] + d.s * _clips[elegidas[k - 1].reaccion]!.cadH(elegidas[k - 1].desde - antesDe(elegidas[k - 1]) + t0 - tr0s[k - 1]);
        final double x = caderaD - d.s * _clips[p.reaccion]!.cadH(c0);
        final double q = x - a.s * p.hueco;
        final double paso = k == 0 ? 0 : (q - xQs[k - 1]).abs() + azar.nextDouble() * 0.03;
        if (k > 0 && paso > _pasoMaximo) continue;
        // La reacción de ese golpe antes que otra, si no obliga a deslizarse
        // mucho más.
        final double nota = paso + (2 - p.afin) * 0.25;
        if (nota < mejorNota) {
          mejorNota = nota;
          mejor = p;
          xR = x;
          xQ = q;
          tr0 = t0;
        }
      }
      if (mejor == null) return false;
      elegidas.add(mejor);
      xRs.add(xR);
      xQs.add(xQ);
      tr0s.add(tr0);
    }

    final _Tramo g = poner(a, plan.clip, tg0);
    double tr0 = tg0, antes = 0, c0 = 0;
    for (int k = 0; k < plan.imps.length; k++) {
      final int j = plan.imps[k].$1;
      final _Pareja3d p = elegidas[k];
      final _Impacto3d im = cg.imp[j];
      final double tImp = tg0 + im.t;
      antes = antesDe(p);
      c0 = p.desde - antes;
      tr0 = tImp - antes;
      // El que recibe: sigue donde está.
      guardiaHasta(d, tr0);
      final _Tramo r = poner(d, p.reaccion, tr0, c0: c0);
      final double xR = r.xs.first.$2;
      // El que pega, a la distancia justa: su puño en la cara del otro, justo
      // en el instante del golpe. En una combinación, se ajusta un poco entre
      // golpe y golpe.
      final double xQuiere = xR - a.s * p.hueco;
      if (k == 0) llevar(a, g, xQuiere, tg0, tg0 + min(im.t * 0.7, 0.3));
      g.xs
        ..removeWhere((x) => x.$1 >= tImp - 1e-6)
        ..add((tImp, xQuiere));
      final bool clave = k == plan.clave;
      // La esquiva no suena ni tiembla; el bloqueo, un golpe sordo en los guantes.
      if (p.fuerza != 'esquiva') {
        golpes.add(_Golpe(
            tImp / total,
            e.parte,
            p.fuerza == 'bloqueo' ? 0.2 : (clave ? (decisivo ? 1 : e.fuerza) : (p.fuerza == 'leve' ? 0.4 : 0.7)),
            delActor: e.delActor));
      }
      comprobar.add({
        't': tImp,
        'delActor': e.delActor,
        'golpe': p.golpe,
        'reaccion': p.reaccion,
        'objetivo': p.objetivo,
        'hueco': p.hueco,
        'desde': p.desde,
        'impactoDelClip': im.t,
        'paso': k == 0 ? 0.0 : (xQuiere - xQs[k - 1]).abs(),
        'afin': p.afin,
        'tipo': im.tipo,
        // Lo más cerca que llega quien recibe a la cadera de quien pega.
        'cerca': cercania(p),
        'minimo': minimoDe(p),
      });
      if (p.fuerza != 'esquiva') donde.add(Offset((xQuiere + a.s * (im.h - 0.03)) * _uPorMetro, -im.z * _uPorMetro));
    }
    final _Pareja3d ultima = elegidas.last;
    a.libre = tg0 + min(cg.dur, tUltimo + 0.4);
    final _Clip3d cr = _clips[ultima.reaccion]!;
    final bool cae = cr.suelo != null;
    d.libre = cae ? total : tr0 + min(cr.dur - c0, antes + (ultima.fuerza == 'leve' ? 0.45 : 0.75));
    if (cae) {
      final double tSuelo = tr0 + cr.suelo! - c0;
      if (tSuelo < total) {
        golpes.add(_Golpe(tSuelo / total, _Parte.cadera, 0.85, delActor: !e.delActor, suelo: true));
        donde.add(Offset(cadera(d, tSuelo) * _uPorMetro, 0));
      }
      // En una caída, se levanta para acabar.
      if (momento.tipo == TipoDeMomento.caida && _hay('Getting Up')) {
        final _Clip3d gu = _clips['Getting Up']!;
        // El clip empieza tumbado y quieto: se entra justo antes de que la
        // cadera empiece a subir. Un respiro en la lona y arriba; si no da
        // tiempo a levantarse del todo, acaba a medio levantar.
        double c0 = 0;
        while (c0 < gu.dur - 0.5 && gu.cadZ(c0) < gu.cadZ(0) + 0.03) {
          c0 += 1 / 30;
        }
        c0 = max(0, c0 - 0.1);
        final double tArriba = max(tSuelo + 0.25, total - (gu.dur - c0) - 0.15);
        if (tArriba < total - 0.5) {
          poner(d, 'Getting Up', tArriba, c0: c0);
          d.libre = tArriba + gu.dur - c0;
        }
      }
    }
    return true;
  }

  /// El derribo: una pareja renderizada con la misma cámara. Los dos en
  /// espejo sobre el mismo anclaje (el sitio del que cae).
  bool derribo() {
    final List<(String, String)> parejas = [
      for (final (String n) in ['derribo', 'derribo_largo'])
        if (_hay('$n ataca') && _hay('$n recibe')) ('$n ataca', '$n recibe'),
    ];
    if (parejas.isEmpty) return false;
    final (String ca, String cr) = parejas.first;
    final _Clip3d cR = _clips[cr]!;
    final _Golpe? suelo = guion.golpes.where((g) => g.suelo).firstOrNull;
    final double tSuelo = suelo == null ? 0.55 * total : suelo.t * total;
    final double t0 = max(0.45, tSuelo - (cR.suelo ?? 1.3));
    guardiaHasta(rec, t0);
    guardiaHasta(act, t0);
    final _Tramo r = poner(rec, cr, t0, espejo: true);
    final double xV = r.xs.first.$2;
    final _Tramo a = poner(act, ca, t0, espejo: true);
    llevar(act, a, xV, t0, t0 + 0.2);
    act.libre = rec.libre = total;
    act.libreDelDerribo = t0 + _clips[ca]!.dur;
    if (cR.suelo != null && t0 + cR.suelo! < total) {
      golpes.add(_Golpe((t0 + cR.suelo!) / total, _Parte.cadera, 0.85, delActor: false, suelo: true));
      donde.add(Offset(cadera(rec, t0 + cR.suelo!) * _uPorMetro, 0));
    }
    return true;
  }

  /// La palanca de brazo (`tool/sprites3d/llaves`, pulida con
  /// `pulir_palanca.py`): el que gana, de espaldas con el otro de rodillas en
  /// su guardia, le coge el brazo, le pasa la pierna por encima de la cabeza,
  /// lo tumba y se lo estira; el otro palmea. Los dos van en la misma imagen (se tapan como
  /// de verdad): la pinta el que gana y el que pierde no se pinta, pero su
  /// cuerpo cuenta para la cámara. El rótulo, cuando empieza a palmear.
  bool palanca() {
    if (!_clips.containsKey('palanca') || !_clips.containsKey('palanca gana')) return false;
    if (!(Sprites3d._atlas[pjActor]?.containsKey('palanca') ?? false)) return false;
    poner(rec, 'palanca', 0, espejo: true, x: 0, oculto: true);
    poner(act, 'palanca gana', 0, espejo: true, x: 0, dibujo: 'palanca');
    act.libre = rec.libre = total;
    tRotuloPropio = min(0.9, _palmea / total);
    return true;
  }

  /// Cuándo empieza a palmear en la palanca (fotograma 60 del clip, a 30 por
  /// segundo: la mano ya está en la espinilla del que gana).
  static const double _palmea = 60 / 30;

  /// El instante del rótulo, si el 3D lo pone en otro sitio que el dibujo.
  double? tRotuloPropio;

  /// La decisión: se separan, esperan y el árbitro levanta la mano. El que
  /// gana celebra y el otro baja la cabeza (empate: los dos celebran).
  void decision() {
    final double tEspera = max(0.5 * total, max(act.libre, rec.libre));
    final double tMano = guion.tRotulo * total - 0.15;
    for (final _Lado l in [act, rec]) {
      if (_hay('Idle')) {
        poner(l, 'Idle', tEspera, c0: l == act ? 0 : 0.9, bucle: true);
        l.libre = tEspera;
      }
    }
    if (tMano < total - 0.5) {
      celebrar(act, tMano);
      if (empate) {
        celebrar(rec, tMano);
      } else if (_hay('Defeat')) {
        poner(rec, 'Defeat', tMano);
        rec.libre = total;
      }
    }
  }

  void celebrar(_Lado l, double t) {
    if (t > total - 0.4) return;
    final List<String> l2 = [
      for (final c in ['Victory', 'Taunt', 'Taunt (1)', 'Dancing Running Man', 'Macarena Dance'])
        if (_hay(c)) c,
    ];
    if (l2.isEmpty) return;
    guardiaHasta(l, t);
    poner(l, _elige(l2), t);
    l.libre = total;
  }

  /// Que el golpe decisivo (o el primero) caiga en el centro de la escena.
  void centrar() {
    double x = 0;
    final int k = golpes.lastIndexWhere((g) => !g.suelo && g.fuerza >= 1);
    if (k >= 0) {
      x = donde[k].dx / _uPorMetro;
    } else if (golpes.isNotEmpty) {
      x = donde.first.dx / _uPorMetro;
    } else {
      x = (cadera(act, 0) + cadera(rec, 0)) / 2;
    }
    final double mover = -x + 0.05;
    for (final _Lado l in [act, rec]) {
      for (final tr in l.pista.tramos) {
        for (int i = 0; i < tr.xs.length; i++) {
          tr.xs[i] = (tr.xs[i].$1, tr.xs[i].$2 + mover);
        }
      }
    }
    for (int i = 0; i < donde.length; i++) {
      donde[i] = donde[i].translate(mover * _uPorMetro, 0);
    }
  }

  _Coreo terminar({required bool receptorDelante}) {
    // Los golpes del guion de dibujo cambian por los que caen de verdad; lo
    // demás (planos, rótulo, sonidos) se queda.
    final List<int> orden = List<int>.generate(golpes.length, (i) => i)..sort((a, b) => golpes[a].t.compareTo(golpes[b].t));
    final _Guion g = _Guion(
      ms: guion.ms,
      claves: guion.claves,
      golpes: [for (final i in orden) golpes[i]],
      planos: guion.planos,
      sonidos: guion.sonidos,
      foto: guion.foto,
      tRotulo: tRotuloPropio ?? guion.tRotulo,
      rotulo: guion.rotulo,
      grande: guion.grande,
      llave: guion.llave,
      junta: guion.junta,
      apuro: guion.apuro,
      agarres: guion.agarres,
      soloHombro: guion.soloHombro,
      losDosPegan: guion.losDosPegan,
    );
    final Set<String> paginas = {...act.pista.paginasDe(pjActor, total), ...rec.pista.paginasDe(pjReceptor, total)};
    return _Coreo(act.pista, rec.pista, g, [for (final i in orden) donde[i]], pjActor, pjReceptor, paginas,
        receptorDelante: receptorDelante, comprobar: comprobar);
  }
}

// ── Pintar ───────────────────────────────────────────────────────────────────

/// Un luchador en un instante: la página, el recorte y dónde va.
class _Sprite3d {
  final ui.Image imagen;
  final double sx, sy, sw, sh;

  /// El anclaje en la escena (x) y la escala (alturas de luchador por píxel).
  final double x, escala, dx, dy;
  final bool espejo;

  /// Su cadera (para la sombra), lo alta que está y dónde tiene la cabeza
  /// (para la cámara).
  final double cadera, altura, cabeza;
  const _Sprite3d(this.imagen, this.sx, this.sy, this.sw, this.sh, this.x, this.escala, this.dx, this.dy, this.espejo,
      this.cadera, this.altura, this.cabeza);
}

class _Pintor3d {
  static final Float32List _rst = Float32List(4);
  static final Float32List _rect = Float32List(4);
  static final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  static void luchador(Canvas canvas, _Sprite3d s) {
    canvas.save();
    canvas.translate(s.x, 0);
    if (s.espejo) canvas.scale(-1, 1);
    _rst[0] = s.escala;
    _rst[1] = 0;
    _rst[2] = s.dx;
    _rst[3] = s.dy;
    _rect[0] = s.sx;
    _rect[1] = s.sy;
    _rect[2] = s.sx + s.sw;
    _rect[3] = s.sy + s.sh;
    canvas.drawRawAtlas(s.imagen, _rst, _rect, null, null, null, _paint);
    canvas.restore();
  }

  /// El pabellón, detrás de todo: se mueve menos que la jaula con la cámara
  /// (está lejos) y tiembla menos.
  static void lejos(Canvas canvas, Size s, double u, double zoom, Offset foco, Offset temblor) {
    final _Capa3d? c = Sprites3d._lejos;
    if (c == null) return;
    canvas.save();
    canvas.translate(s.width / 2 + temblor.dx * 0.35, s.height * 0.60 + temblor.dy * 0.35);
    canvas.scale(_zoomLejos(zoom) * u);
    canvas.translate(-foco.dx * _lejosX, -_focoLejosY(foco.dy));
    c.pintar(canvas, _paintEscenario);
    canvas.restore();
  }

  /// Cómo sigue el pabellón a la cámara: se acerca la mitad y se desplaza
  /// un 80 %.
  static double _zoomLejos(double zoom) => 1 + (zoom - 1) * 0.5;
  static const double _lejosX = 0.8;
  static double _focoLejosY(double fy) => (fy + 0.45) * _lejosX - 0.45;

  /// La lona y la jaula, con la escena (en sus coordenadas).
  static void jaula(Canvas canvas) => Sprites3d._jaula?.pintar(canvas, _paintEscenario);

  /// Sin suavizar los bordes: las tiras se tocan sin raya entre ellas.
  static final Paint _paintEscenario = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  /// El zoom y el foco más cercanos a los pedidos con los que no se ve nada
  /// fuera del escenario (con un 3 % de margen para el temblor).
  static (double, Offset) encuadrar(Size s, double zoom, Offset foco) {
    final _Capa3d? j = Sprites3d._jaula, l = Sprites3d._lejos;
    if (j == null || l == null || s.isEmpty) return (zoom, foco);
    final double u = _Escena._unidad(s) / 1.03;
    double z = zoom;
    for (int i = 0; i < 16; i++) {
      final double zl = _zoomLejos(z);
      final double mx = s.width / (2 * u * z), abajo = 0.4 * s.height / (u * z);
      final double mxl = s.width / (2 * u * zl), arribaL = 0.6 * s.height / (u * zl), abajoL = 0.4 * s.height / (u * zl);
      // Arriba, la jaula es transparente: manda el pabellón.
      final double x0 = max(j.caja.left + mx, (l.caja.left + mxl) / _lejosX);
      final double x1 = min(j.caja.right - mx, (l.caja.right - mxl) / _lejosX);
      final double y0 = (l.caja.top + arribaL + 0.45) / _lejosX - 0.45;
      final double y1 = min(j.caja.bottom - abajo, (l.caja.bottom - abajoL + 0.45) / _lejosX - 0.45);
      if (x0 <= x1 && y0 <= y1) return (z, Offset(foco.dx.clamp(x0, x1), foco.dy.clamp(y0, y1)));
      z *= 1.05;
    }
    return (z, foco);
  }

  static void sombra(Canvas canvas, _Sprite3d s) {
    // De pie, una sombra corta y oscura; tumbado, larga.
    final double tumbado = ((0.9 - s.altura) / 0.6).clamp(0.0, 1.0);
    final double ancho = 0.30 + 0.45 * tumbado;
    _ovaloSuave(canvas, Rect.fromCenter(center: Offset(s.cadera, 0), width: ancho, height: 0.07),
        Colors.black.withValues(alpha: 0.5), 0.025);
  }
}

extension _En3d on _ResumenAnimadoState {
  /// El sprite de un luchador en [t] (segundos del guion), o null si falta su
  /// imagen.
  _Sprite3d? _sprite(_Pista pista, String pj, double t, bool espejoEscena) {
    final _Tramo tr = pista.en(t);
    if (tr.oculto) return null;
    final _Atlas3d? a = Sprites3d._atlas[pj]?[tr.dibujo ?? tr.clip];
    final _Clip3d? c = Sprites3d._clips?[tr.clip];
    if (a == null || c == null || a.n == 0) return null;
    final double ct = tr.clipEn(t);
    final int k = a.fotograma(ct);
    final int o = k * 7;
    final ui.Image? im = Sprites3d._imagenes[a.paginaDe(k)];
    if (im == null) return null;
    final double esc = _uPorMetro / a.ppm;
    final double ex = espejoEscena ? -1 : 1;
    final double xAncla = tr.xEn(t) * _uPorMetro * ex;
    final bool espejo = tr.espejo != espejoEscena;
    final double cad = (tr.xEn(t) + tr.signo * c.cadH(ct)) * _uPorMetro * ex;
    return _Sprite3d(im, a.f[o + 1], a.f[o + 2], a.f[o + 3], a.f[o + 4], xAncla, esc, (a.f[o + 5] - a.anclaX) * esc,
        (a.f[o + 6] - a.anclaY) * esc, espejo, cad, c.cadZ(ct), (tr.xEn(t) + tr.signo * c.cabH(ct)) * _uPorMetro * ex);
  }

  /// Como `_fotograma`, con los luchadores en 3D.
  /// De dónde a dónde llega (metros, sin espejo; cadera, cabeza y, tumbado,
  /// pies) quien sigue la pista [p] en el segundo [t], y a qué altura la cadera.
  static (double, double, double) _cuerpoEn(_Pista p, double t) {
    final _Tramo tr = p.en(t);
    final _Clip3d? c = Sprites3d._clips?[tr.clip];
    final double x = tr.xEn(t);
    if (c == null) return (x, x, 0.9);
    final double ct = tr.clipEn(t);
    final double cad = x + tr.signo * c.cadH(ct), cab = x + tr.signo * c.cabH(ct), z = c.cadZ(ct);
    // Tumbado, los pies quedan al otro lado de la cadera, más lejos que la
    // cabeza (la pierna es más larga que el tronco): que también quepan.
    final double tumbado = ((0.6 - z) / 0.3).clamp(0.0, 1.0);
    final double pies = cad + (cad - cab) * 1.3 * tumbado;
    return (min(min(cad, cab), pies), max(max(cad, cab), pies), z);
  }

  /// La cámara de la retransmisión en 3D: los dos luchadores, de la cabeza a
  /// los pies, ocupando media pantalla de alto; se abre solo lo que haga falta
  /// para que quepan los dos (también uno tumbado) y se adelanta a lo que va a
  /// pasar (mira medio segundo antes y después), así que no da tirones. Del
  /// guion solo toma el acercamiento en el golpe que decide.
  (double, Offset) _camara3d(_Coreo c, _Guion g, double t, double ts, Size escena, double empujon, Offset mecer) {
    final double u = _Escena._unidad(escena);
    final double total = g.ms / 1000;
    const List<double> desfases = [-0.45, -0.22, 0, 0.22, 0.45];
    const List<double> pesos = [1, 2, 3, 2, 1];
    double medio = 0, peso = 0, ancho = 0;
    // El que manda si no caben los dos: el que está en la lona (o el que
    // recibe), siempre entero.
    // (Medio segundo alrededor, como lo demás: sin tirones.)
    final double protaZ = min(_cuerpoEn(c.actor, ts).$3, _cuerpoEn(c.receptor, ts).$3);
    final bool protaActor = _cuerpoEn(c.actor, ts).$3 < _cuerpoEn(c.receptor, ts).$3 - 0.25;
    double protaIzq = 0, protaDer = 0;
    for (int i = 0; i < desfases.length; i++) {
      final double tt = (ts + desfases[i]).clamp(0.0, total);
      final (double a1, double a2, _) = _cuerpoEn(c.actor, tt);
      final (double r1, double r2, _) = _cuerpoEn(c.receptor, tt);
      protaIzq += (protaActor ? min(a1, a2) : min(r1, r2)) * _uPorMetro * pesos[i];
      protaDer += (protaActor ? max(a1, a2) : max(r1, r2)) * _uPorMetro * pesos[i];
      final double izq = min(min(a1, a2), min(r1, r2)) * _uPorMetro, der = max(max(a1, a2), max(r1, r2)) * _uPorMetro;
      medio += (izq + der) / 2 * pesos[i];
      peso += pesos[i];
      ancho = max(ancho, der - izq);
    }
    medio /= peso;
    protaIzq /= peso;
    protaDer /= peso;
    // De alto, el luchador ocupa la mitad de la pantalla; de ancho, caben los
    // dos con brazos y piernas (un cuarto de luchador a cada lado).
    final double deAlto = (0.5 * escena.height / u).clamp(1.0, 1.45);
    final double deAncho = escena.width / (u * (ancho + 0.5));
    // El acercamiento del guion en el golpe que decide (hasta un 15 %).
    final double acerca = (g.camara(t).$1 / g.camara(0).$1).clamp(1.0, 1.15);
    final double zoom = max(1.05, min(deAlto, deAncho)) * acerca * (1 + 0.05 * empujon);
    // Si no caben, el que manda entero (con un sexto de luchador de aire) y
    // el otro, lo que quepa.
    final double mitad = escena.width / (2 * u * zoom);
    // (Tumbado, los brazos y el pelo pasan de la cabeza: más aire.)
    final double aire = protaZ < 0.6 ? 0.3 : 0.12;
    final double desde = protaDer + aire - mitad, hasta = protaIzq - aire + mitad;
    if (desde <= hasta) medio = medio.clamp(desde, hasta);
    // La mitad del luchador, un poco por debajo del centro (arriba van los
    // nombres y el rótulo).
    final Offset foco = Offset(medio, -0.5 + 0.04 * escena.height / (u * zoom)) + mecer / zoom;
    if (!Sprites3d._escenarioListo) return (zoom, foco);
    return _Pintor3d.encuadrar(escena, zoom, foco);
  }

  _Fotograma _fotograma3d(double real, _Coreo c) {
    final _Guion g = c.guion;
    final double t = g.tDe(real);
    final double ts = t * g.ms / 1000;
    final bool espejo = _actuaElRival;
    final double seg = real * g.ms / 1000;
    final _Sprite3d? sa = _sprite(c.actor, c.pjActor, ts, espejo);
    final _Sprite3d? sr = _sprite(c.receptor, c.pjReceptor, ts, espejo);

    final List<_Efecto> efectos = [];
    double temblor = 0, fogonazo = 0, empujon = 0;
    for (int k = 0; k < g.golpes.length; k++) {
      final _Golpe golpe = g.golpes[k];
      if (t < golpe.t) continue;
      final double edad = (real - g.realDe(golpe.t)) * g.ms / 1000;
      if (edad > 0.6) continue;
      final Offset p = c.donde[k];
      final double hacia = (golpe.delActor ? 1 : -1) * (espejo ? -1 : 1);
      efectos.add(_Efecto(Offset(espejo ? -p.dx : p.dx, p.dy), edad / 0.6, golpe.fuerza, golpe.suelo, k * 31 + _i * 7, hacia));
      if (edad < 0.35) temblor += golpe.fuerza * golpe.fuerza * 9 * (1 - edad / 0.35);
      if (!golpe.suelo && edad < 0.3) empujon = max(empujon, golpe.fuerza * (1 - edad / 0.3));
      if (golpe.fuerza >= 1 && !golpe.suelo && edad < 0.12) fogonazo = max(fogonazo, 0.32 * (1 - edad / 0.12));
    }
    if (_quieto) {
      temblor = 0;
      fogonazo = 0;
      empujon = 0;
    }
    final Size? escena = _Escena._ultimaEscena;
    final (double zoom, Offset foco) = escena == null
        ? g.camara(t)
        : _camara3d(c, g, t, ts, escena, empujon, _quieto ? Offset.zero : Offset(sin(seg * 0.9) * 0.006, cos(seg * 0.7) * 0.004));
    final double segRotulo = (real - g.realDe(g.tRotulo)) * g.ms / 1000;
    final bool ganasTu = !_actuaElRival && !(_m.tipo == TipoDeMomento.decision && widget.empate);
    final bool esFinal = g.grande;
    final double lento = _quieto ? 0 : g.lentoEn(t);
    return _Fotograma(
      seg: seg,
      lento: lento,
      cortinilla: _quieto || seg > _ResumenAnimadoState._cortinilla ? -1 : seg / _ResumenAnimadoState._cortinilla,
      dueleActor: 0,
      dueleReceptor: 0,
      zoom: zoom,
      foco: Offset(espejo ? -foco.dx : foco.dx, foco.dy),
      temblor: Offset(sin(seg * 93) * temblor, cos(seg * 71) * temblor * 0.7),
      actor: _quietos3d,
      receptor: _quietos3d,
      arbitro: null,
      capas: _Capas.normal,
      atrasDelante: 0,
      guantesEncima: const [],
      soloHombro: false,
      arcos: const [],
      apuro: 0,
      dondeAprieta: null,
      aspectoActor: espejo ? _aspectoRival : _aspectoTuyo,
      aspectoReceptor: espejo ? _aspectoTuyo : _aspectoRival,
      efectos: efectos,
      fogonazo: fogonazo,
      rayos: esFinal && segRotulo >= 0 ? (_quieto ? 1 : (segRotulo / 0.4).clamp(0.0, 1.0)) : 0,
      segRotulo: max(0, segRotulo),
      confeti: esFinal && ganasTu && segRotulo >= 0 ? (_quieto ? 1.2 : segRotulo) : -1,
      colorConfeti: _colorDelActor,
      bullicio: esFinal && segRotulo >= 0 ? 1 : (temblor / 9).clamp(0.0, 1.0),
      escenario3d: Sprites3d._escenarioListo,
      sprites: [
        // El de atrás primero.
        if (c.receptorDelante) ...[?sa, ?sr] else ...[?sr, ?sa],
      ],
    );
  }
}

/// Huesos de relleno para el fotograma en 3D (no se pintan).
final _Huesos _quietos3d = _Huesos.de(_guardia(0));
