// Lo de tu gente, en pantalla: la conversación cuando se quieren llevar a
// alguien, cómo acaba, a quién pones en su sitio y la ficha de cada persona.
// Aquí solo se pinta: lo que pasa está en lib/tecnicos_de_la_partida.dart.
//
// La conversación va saliendo frase a frase, y hasta que no acaba no hay nada
// que tocar: primero se escucha. Nunca se enseña una probabilidad.
import 'dart:async';

import 'package:flutter/material.dart';

import 'equipo_tecnico.dart';
import 'manager.dart';
import 'memoria.dart';
import 'app_lang.dart';
import 'archivo.dart';
import 'oferta_al_tecnico.dart';
import 'oferta_frases.dart';
import 'realismo_config.dart';
import 'save_game.dart';
import 'sfx_service.dart';
import 'tecnico.dart';
import 'tecnicos_de_la_partida.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/anim.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/desplazar.dart';
import 'widgets/glow_bar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

/// Lo dicho, ya en el idioma del juego y con sus comillas.
String _entreComillas(String s) => appLang == 'en' ? '“${traducir(s)}”' : '«${traducir(s)}»';


Future<void> _guarda(Manager m) async {
  try {
    await SaveGame.save(m);
  } catch (_) {
    // Se guarda con la siguiente acción.
  }
}

/// La foto del sitio donde habláis.
Escena _escenaDe(int voz) => const [
      Escena.entreno, Escena.prensa, Escena.historia, Escena.entreno, Escena.entreno, Escena.historia, Escena.entreno,
      Escena.pabellon, Escena.historia, Escena.historia, Escena.historia, Escena.pabellon, Escena.prensa, Escena.historia,
      Escena.prensa, Escena.historia, //
    ][voz.abs() % 16];

Escena _escenaDelFinal(Final f) => switch (f) {
      Final.seVaBien => Escena.historia,
      Final.seVaMal || Final.traicion || Final.leEchas => Escena.pabellon,
      Final.osVaisJuntos => Escena.firma,
      _ => Escena.entreno,
    };

/// La cabecera: la foto a todo lo ancho, con la cara y el nombre encima.
class _Plano extends StatelessWidget {
  final Escena foto;
  final int clave;
  final String nombre;
  final String debajo;
  final double alto;
  const _Plano({required this.foto, required this.clave, required this.nombre, required this.debajo, this.alto = 210});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: alto,
        child: Stack(fit: StackFit.expand, children: [
          FotoDeEscena(foto, clave, alignment: const Alignment(0, -0.2)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Color(0x22000000), Color(0xE6000000), AppColors.bg],
                stops: [0, 0.35, 0.86, 1],
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: 4,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.text),
              tooltip: traducir('Volver'),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 10,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              CaraDePersona(nombre, tam: 66, color: AppTheme.skin.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(nombre.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 23)),
                  Tx(debajo, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                ]),
              ),
            ]),
          ),
        ]),
      );
}

/// Una frase de la conversación: quien narra, la otra persona o tú.
class _Frase extends StatelessWidget {
  final int quien;
  final String texto;
  const _Frase(this.quien, this.texto);

  @override
  Widget build(BuildContext context) {
    if (quien == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 18),
        child: Tx(texto,
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 13, color: AppColors.silver).copyWith(fontStyle: FontStyle.italic, height: 1.35)),
      );
    }
    final bool tu = quien == 2;
    final Color c = tu ? AppTheme.skin.ink : AppColors.chalk;
    return Align(
      alignment: tu ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.86,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.fromLTRB(13, 9, 13, 10),
          decoration: ShapeDecoration(
            color: tu ? AppTheme.skin.primary.withValues(alpha: 0.16) : AppColors.card,
            shape: CorteBorder(cut: 9, side: BorderSide(color: tu ? c.withValues(alpha: 0.45) : AppColors.border)),
          ),
          child: Text(_entreComillas(texto),
              textAlign: tu ? TextAlign.right : TextAlign.left,
              style: AppTheme.body(size: 15, color: tu ? AppColors.text : c, weight: FontWeight.w500).copyWith(height: 1.32)),
        ),
      ),
    );
  }
}

/// Una cifra que sube o baja hasta donde toca.
class CifraQueCambia extends StatelessWidget {
  final int de;
  final int a;
  final double tam;
  final Color color;
  const CifraQueCambia({super.key, required this.de, required this.a, this.tam = 24, this.color = AppColors.text});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: de.toDouble(), end: a.toDouble()),
        duration: AppMotion.of(context, const Duration(milliseconds: 900)),
        curve: AppMotion.enter,
        builder: (_, x, __) => Text('\$${cifraClara(x.round())}', style: AppTheme.stat(size: tam, color: color)),
      );
}

// ── LA CONVERSACIÓN ─────────────────────────────────────────────────────────

class OfertaTecnicoScreen extends StatefulWidget {
  final Manager manager;
  const OfertaTecnicoScreen({super.key, required this.manager});

  @override
  State<OfertaTecnicoScreen> createState() => _OfertaTecnicoScreenState();
}

class _OfertaTecnicoScreenState extends State<OfertaTecnicoScreen> {
  final ScrollController _desliza = ScrollController();
  late final OfertaAlTecnico _o;
  late Trato _t;
  final GlobalKey _ultima = GlobalKey();
  Timer? _reloj;
  int _dichas = 0;
  bool _mas = false;

  Manager get m => widget.manager;
  bool get _hablando => _dichas < _o.dicho.length;
  bool get _abierta => m.tecnicos.oferta == _o && _o.fase == Fase.sobreLaMesa;

  @override
  void initState() {
    super.initState();
    _o = m.tecnicos.oferta!;
    _t = _o.trato.copia();
    _dichas = _o.visto ? _o.dicho.length : 0;
    _o.visto = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _sigue());
  }

  @override
  void dispose() {
    _reloj?.cancel();
    _desliza.dispose();
    super.dispose();
  }

  /// Saca la frase siguiente y deja tiempo para leerla.
  void _sigue() {
    if (!mounted || !_hablando) return;
    final Duration d = AppMotion.of(context, const Duration(milliseconds: 1));
    setState(() => _dichas = d == Duration.zero ? _o.dicho.length : _dichas + 1);
    if (!_hablando) return _aLoUltimo();
    if (_dichas > 2) alFinal(_desliza, context);
    final int letras = _o.dicho[_dichas - 1].$2.length;
    _reloj = Timer(Duration(milliseconds: (500 + letras * 22).clamp(800, 2400)), _sigue);
  }

  void _deGolpe() {
    _reloj?.cancel();
    setState(() => _dichas = _o.dicho.length);
    _aLoUltimo();
  }

  /// Lo último que se ha dicho, a la vista: debajo salen ya las opciones.
  void _aLoUltimo() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final BuildContext? c = _ultima.currentContext;
        if (c != null && c.mounted) aLaVista(c);
      });

  void _haz(void Function() f, {Sfx sonido = Sfx.confirm}) {
    sfx(sonido);
    Haptics.confirma();
    f();
    _t = _o.trato.copia();
    _mas = false;
    _o.visto = true;
    _guarda(m);
    // Se ha decidido aquí mismo: se cuenta sin salir a buscarlo.
    if (m.tecnicos.acabo != null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ComoAcaboScreen(manager: m)));
      return;
    }
    setState(() {});
    _reloj?.cancel();
    _sigue();
  }

  int get _paso => ((_o.base * 0.08) / 50).ceil().clamp(1, 20) * 50;

  Widget _comparacion() {
    final int tiene = m.pagaDe(_o.quien, plus: _t.plus);
    final bool porPelea = m.cobraPorPelea(_o.quien);
    final bool sube = _t.plus > _o.antes.plus;
    Widget lado(String titulo, Widget cifra, List<String> lineas, {required bool tuyo}) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
            decoration: ShapeDecoration(
              color: AppColors.surface,
              shape: CorteBorder(
                  cut: 10, side: BorderSide(color: tuyo ? AppTheme.skin.ink.withValues(alpha: 0.6) : AppTheme.rival.withValues(alpha: 0.6))),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 10, color: AppColors.silver)),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: cifra),
              for (final l in lineas)
                Padding(padding: const EdgeInsets.only(top: 3), child: Tx(l, style: AppTheme.body(size: 11.5, color: AppColors.silver))),
            ]),
          ),
        );
    final String sitio = switch (_o.destino) {
      _ when _o.fachada != null || (_o.farol && !_o.comprobado) => 'No te ha dicho dónde',
      Destino.dejarlo => 'Dejar los gimnasios',
      Destino.conSuPupilo => 'Por su cuenta',
      Destino.television => 'La televisión',
      Destino.seleccion => 'La selección',
      Destino.viajar => 'Ver mundo',
      _ when _o.farol => 'No existe',
      _ => m.nombreDelSitio(_o.sitio),
    };
    final String con = _o.fachada != null ? '' : m.nombreDeId(_o.peleador);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        lado(porPelea ? 'Allí, por pelea' : 'Allí, al mes', Text('\$${cifraClara(m.enSuPaga(_o.quien, _o.ofrecen))}', style: AppTheme.stat(size: 25, color: AppTheme.rival)),
            [sitio, if (con.isNotEmpty) 'Con $con'],
            tuyo: false),
        const SizedBox(width: 8),
        lado(
            porPelea ? 'Contigo, por pelea' : 'Contigo, al mes',
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              if (sube) ...[
                Text('\$${cifraClara(m.pagaDe(_o.quien, plus: _o.antes.plus))}',
                    style: AppTheme.stat(size: 15, color: AppColors.muted).copyWith(decoration: TextDecoration.lineThrough)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Icon(Icons.arrow_forward, size: 14, color: AppColors.gold)),
              ],
              CifraQueCambia(key: ValueKey(tiene), de: tiene, a: tiene, tam: 25, color: sube ? AppColors.gold : AppColors.text),
            ]),
            [
              if (_t.porcentaje > 0) 'Y el ${_t.porcentaje}% de cada bolsa',
              for (final g in _t.gestos) nombreDelGesto(g),
              if (_t.porcentaje == 0 && _t.gestos.isEmpty) sube ? 'De tu bolsillo' : 'Lo de siempre',
            ],
            tuyo: true),
      ]),
    );
  }

  Widget _loQuePones() {
    final int golpe = m.pagoDeGolpe(_o, _t);
    void cambia(void Function() f) {
      Haptics.seleccion();
      setState(f);
    }

    return PanelCard(
      etiqueta: 'Lo que pones tú',
      icono: Icons.handshake,
      children: [
        Tx(m.cobraPorPelea(_o.quien) ? 'Más dinero por pelea' : 'Más sueldo al mes', style: AppTheme.body(size: 13, color: AppColors.silver)),
        const SizedBox(height: 6),
        Contador(
          valor: '+\$${cifraClara(m.deMas(_o.quien, _t.plus))}',
          ancho: true,
          tamano: 22,
          claveMenos: const Key('menosSueldo'),
          claveMas: const Key('masSueldo'),
          color: _t.plus > _o.antes.plus ? AppColors.gold : null,
          alMenos: _t.plus > _o.antes.plus ? () => cambia(() => _t.plus = (_t.plus - _paso).clamp(_o.antes.plus, 1 << 30)) : null,
          alMas: _t.plus < _o.base * 4 ? () => cambia(() => _t.plus += _paso) : null,
        ),
        const SizedBox(height: 8),
        if (_o.ofrecen > _o.base + _t.plus)
          GhostButton(
            key: const Key('igualar'),
            label: 'Igualar lo que le ofrecen',
            height: 40,
            onPressed: () => cambia(() => _t.plus = _o.ofrecen - _o.base),
          ),
        const SizedBox(height: 10),
        if (!m.entrenando) ...[
          Tx('Parte de tus bolsas', style: AppTheme.body(size: 13, color: AppColors.silver)),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final int p in const [0, 2, 5, 8, 10])
              if (p >= _o.antes.porcentaje) ChipCinta('$p%', elegida: _t.porcentaje == p, onTap: () => cambia(() => _t.porcentaje = p)),
          ]),
          const SizedBox(height: 12),
        ],
        Tx('Y algo más', style: AppTheme.body(size: 13, color: AppColors.silver)),
        const SizedBox(height: 4),
        for (final g in m.gestosPara(_o))
          Pressable(
            key: ValueKey('gesto-${g.name}'),
            sonido: Sfx.select,
            onTap: () => cambia(() => _t.gestos.contains(g) ? _t.gestos.remove(g) : _t.gestos.add(g)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                CasillaDeMarca(marcada: _t.gestos.contains(g), lado: 20),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(nombreDelGesto(g), style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600)),
                    Tx(detalleDelGesto(g), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ]),
                ),
                if (costeDelGesto(g, sueldo: _o.base + _t.plus, mercado: m.mercadoDe(_o.quien)) case final int c when c > 0)
                  Text('\$${cifraClara(c)}', style: AppTheme.stat(size: 14, color: AppColors.gold)),
              ]),
            ),
          ),
        if (golpe > m.money)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Tx('No tienes tanto dinero ahora mismo.', style: AppTheme.body(size: 12, color: AppColors.danger)),
          ),
      ],
    );
  }

  Widget _otrasSalidas() {
    final String? noche = m.recuerdoJuntos(_o.quien, voz: _o.voz);
    final bool gimnasio = _o.destino == Destino.otroGimnasio && _o.fachada == null;
    Widget fila(String clave, IconData i, String t, String d, void Function() f, {Color? color, Sfx sonido = Sfx.confirm}) =>
        FilaLinea(key: Key(clave), icono: i, titulo: t, detalle: d, color: color, onTap: () => _haz(f, sonido: sonido));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 4),
      if (!_o.preguntado)
        fila('quePasa', Icons.hearing, 'Preguntar qué le pasa de verdad', 'A veces lo primero que se cuenta no es lo que pesa.', m.preguntarQuePasa),
      if (noche != null && !_o.recordado)
        fila('recordar', Icons.photo_album, 'Recordarle una noche vuestra', 'Si estáis bien, ayuda. Si no, molesta.', m.recordarleLoVuestro),
      if (m.puedesPedirTiempo) fila('esperar', Icons.hourglass_bottom, 'Pedirle que espere a la pelea', 'Lo que pase esa noche contará.', m.pedirTiempo),
      if (m.puedesIrteTambien)
        FilaLinea(
          key: const Key('irteTambien'),
          icono: Icons.directions_walk,
          titulo: 'Irte tú también',
          detalle: 'Cambias de gimnasio y sigue en tu esquina.',
          color: AppColors.gold,
          onTap: () => _pregunta('Os vais juntos', 'Dejas tu gimnasio y a tus compañeros hoy mismo.', 'Irme', () => _haz(m.irteTambien)),
        ),
      GhostButton(
        key: const Key('masSalidas'),
        label: _mas ? 'Menos opciones' : 'Más opciones',
        icon: _mas ? Icons.expand_less : Icons.expand_more,
        height: 42,
        onPressed: () => setState(() => _mas = !_mas),
      ),
      if (_mas)
        AlAparecer(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 8),
            if (gimnasio && !_o.comprobado)
              FilaLinea(
                key: const Key('preguntarPorAhi'),
                icono: Icons.travel_explore,
                titulo: 'Preguntar por ahí si es verdad',
                detalle: 'Se puede enterar.',
                onTap: () => _haz(() {
                  for (final l in m.preguntarPorAhi().split('\n')) {
                    if (l.isNotEmpty) _o.dicho.add((0, l));
                  }
                }),
              ),
            if (gimnasio && !_o.llamaste) fila('llamarALosOtros', Icons.call, 'Llamar tú a los otros', 'Pueden echarse atrás, o subir la oferta.', m.llamarALosOtros),
            if (!_o.mediaron && m.equipo.isNotEmpty)
              fila('mediar', Icons.group, 'Pedirle a alguien del gimnasio que hable', 'Depende de cómo se lleven.', m.pedirAUnCompanero),
            if (!_o.plantado) fila('plantarse', Icons.front_hand, 'Plantarte', 'Decirle que sin ti no le habría llamado nadie.', m.plantarse),
            fila('bendicion', Icons.volunteer_activism, 'Decirle que se vaya en paz', 'Sin rencor. Casi seguro que se va.', m.darleTuBendicion),
            FilaLinea(
              key: const Key('echarle'),
              icono: Icons.logout,
              titulo: 'Despedir ahora mismo',
              detalle: 'No esperas a que decida.',
              color: AppColors.danger,
              onTap: _confirmaEcharle,
            ),
          ]),
        ),
    ]);
  }

  Future<void> _pregunta(String titulo, String texto, String si, VoidCallback alSi, {bool peligro = false}) => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Tx(titulo, style: AppTheme.display(size: 20)),
          content: Tx(texto, style: AppTheme.body(size: 14)),
          actions: [
            BotonesDeDialogo(
              no: 'Volver',
              alNo: () => Navigator.pop(ctx),
              si: si,
              claveSi: const Key('siSeguro'),
              peligro: peligro,
              alSi: () {
                Navigator.pop(ctx);
                alSi();
              },
            ),
          ],
        ),
      );

  void _confirmaEcharle() => _pregunta('Despedir a ${_o.quien}',
      'Se irá hoy.\nEl resto del equipo se dará cuenta de cómo lo has hecho.', 'Despedir', () => _haz(m.echarle), peligro: true);

  @override
  Widget build(BuildContext context) {
    final bool cambia = !_t.igualQue(_o.trato);
    final bool sinDinero = m.pagoDeGolpe(_o, _t) > m.money;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: PistaDeMas(
              child: ListView(controller: _desliza, padding: EdgeInsets.zero, children: [
                _Plano(foto: _escenaDe(_o.voz), clave: _o.voz, nombre: _o.quien, debajo: _o.papel),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _hablando ? _deGolpe : null,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (int i = 0; i < _dichas && i < _o.dicho.length; i++)
                        EntranceFade(key: ValueKey('frase$i'), child: _Frase(_o.dicho[i].$1, _o.dicho[i].$2)),
                      SizedBox(key: _ultima, height: _hablando ? 60 : 1),
                    ]),
                  ),
                ),
                if (!_hablando)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _comparacion(),
                      const SizedBox(height: 10),
                      if (_abierta) ...[
                        Row(children: [
                          const Icon(Icons.schedule, size: 15, color: AppColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Tx(_o.espera && m.diasParaContestar > 20 ? 'Espera a la pelea.' : 'Contesta en ${m.diasParaContestar} días, o decidirá sin ti.',
                                style: AppTheme.body(size: 12, color: AppColors.warning)),
                          ),
                          Tx('Te escucha ${kRondas - _o.rondas} ${kRondas - _o.rondas == 1 ? 'vez' : 'veces'} más', style: AppTheme.body(size: 12, color: AppColors.muted)),
                        ]),
                        const SizedBox(height: 10),
                        _loQuePones(),
                        _otrasSalidas(),
                      ] else
                        const EmptyNote(icono: Icons.hourglass_empty, texto: 'Se lo está pensando.\nTe lo dirá a la cara dentro de unos días.'),
                    ]),
                  ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: _hablando
                ? GhostButton(key: const Key('deGolpe'), label: 'Seguir', icon: Icons.fast_forward, onPressed: _deGolpe)
                : !_abierta
                    ? CtaButton(label: 'Volver', onPressed: () => Navigator.of(context).pop())
                    : cambia
                        ? CtaButton(
                            key: const Key('decirselo'),
                            label: 'Decírselo',
                            icon: Icons.handshake,
                            onPressed: sinDinero ? null : () => _haz(() => m.ponerSobreLaMesa(_t)),
                          )
                        : CtaButton(
                            key: const Key('queLoPiense'),
                            label: 'Dejar que lo piense',
                            icon: Icons.nightlight_round,
                            onPressed: () => _haz(m.dejarQueLoPiense),
                          ),
          ),
        ]),
      ),
    );
  }
}

// ── CÓMO ACABA ──────────────────────────────────────────────────────────────

class ComoAcaboScreen extends StatelessWidget {
  final Manager manager;
  const ComoAcaboScreen({super.key, required this.manager});

  @override
  Widget build(BuildContext context) {
    final ComoAcabo? a = manager.tecnicos.acabo;
    if (a == null) return const Scaffold(backgroundColor: AppColors.bg);
    final Color color = a.seVa ? AppColors.danger : (a.fin == Final.seCae || a.fin == Final.seQuedaAvisando ? AppColors.warning : AppColors.success);
    final bool sube = a.cobra > a.cobraba && !a.seVa;
    return PopScope(
      onPopInvokedWithResult: (_, __) {
        manager.tecnicos.acabo = null;
        _guarda(manager);
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: PistaDeMas(
                child: ListView(padding: EdgeInsets.zero, children: [
                  _Plano(foto: _escenaDelFinal(a.fin), clave: a.voz ~/ 5, nombre: a.quien, debajo: a.papel, alto: 250),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      EntranceFade(
                        child: Text(_entreComillas(a.frase),
                            textAlign: TextAlign.center,
                            style: AppTheme.body(size: 18, color: AppColors.text, weight: FontWeight.w500).copyWith(height: 1.35)),
                      ),
                      const SizedBox(height: 18),
                      EntranceFade(
                        index: 3,
                        child: Tx(nombreDelFinal(a.fin).toUpperCase(),
                            key: const Key('comoAcaba'), textAlign: TextAlign.center, style: AppTheme.display(size: 30, color: color)),
                      ),
                      const SizedBox(height: 16),
                      if (sube)
                        EntranceFade(
                          index: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                            decoration: ShapeDecoration(
                              color: AppColors.gold.withValues(alpha: 0.09),
                              shape: CorteBorder(cut: 11, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.55))),
                            ),
                            child: Column(children: [
                              Tx(manager.cobraPorPelea(a.quien) ? 'LO QUE COBRA POR PELEA' : 'LO QUE COBRA AL MES', style: AppTheme.label(size: 10, color: AppColors.gold)),
                              const SizedBox(height: 4),
                              FittedBox(
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text('\$${cifraClara(a.cobraba)}', style: AppTheme.stat(size: 22, color: AppColors.muted)),
                                  const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.arrow_forward, color: AppColors.gold, size: 20)),
                                  CifraQueCambia(de: a.cobraba, a: a.cobra, tam: 32, color: AppColors.gold),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < a.cambia.length; i++)
                        EntranceFade(
                          index: 6 + i,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Padding(padding: const EdgeInsets.only(top: 6), child: SlashMark(color: color, width: 5, height: 9)),
                              const SizedBox(width: 10),
                              Expanded(child: Tx(a.cambia[i], style: AppTheme.body(size: 14, color: AppColors.chalk))),
                            ]),
                          ),
                        ),
                    ]),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              child: manager.sinEntrenador && manager.tecnicos.aspirantes.isNotEmpty
                  ? CtaButton(
                      key: const Key('buscarSustituto'),
                      label: 'Buscar quien te entrene',
                      siguiente: true,
                      onPressed: () {
                        manager.tecnicos.acabo = null;
                        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ElegirEntrenadorScreen(manager: manager)));
                      },
                    )
                  : CtaButton(key: const Key('seguirSinMas'), label: 'Seguir', onPressed: () => Navigator.of(context).pop()),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── QUIÉN LLEGA ─────────────────────────────────────────────────────────────

class ElegirEntrenadorScreen extends StatelessWidget {
  final Manager manager;
  const ElegirEntrenadorScreen({super.key, required this.manager});

  @override
  Widget build(BuildContext context) {
    final m = manager;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(14, 10, 14, 24), children: [
          Row(children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.text),
              tooltip: traducir('Volver sin decidir'),
            ),
            const SizedBox(width: 4),
            const Expanded(child: CabeceraConFoto('¿Quién te entrena?', foto: Escena.entreno, clave: 4)),
          ]),
          const SizedBox(height: 4),
          Tx('Si no eliges antes de ${((m.tecnicos.eligeAntes - m.currentAbsWeek) * 2).clamp(0, 99)} días, se queda la primera opción.',
              style: AppTheme.body(size: 12.5, color: AppColors.warning)),
          const SizedBox(height: 10),
          for (final a in m.tecnicos.aspirantes)
            if (m.tecnicos.fichas[a.clave] case final Tecnico t)
              PanelCard(
                key: ValueKey('aspirante-${a.porQue.name}'),
                etiqueta: switch (a.porQue) {
                  PorQueSuena.deLaCasa => 'De la casa',
                  PorQueSuena.conNombre => 'Un nombre',
                  PorQueSuena.conOficio => 'Oficio',
                  PorQueSuena.recomendado => 'Con recomendación',
                },
                icono: Icons.sports_mma,
                acento: a.porQue == PorQueSuena.recomendado ? AppColors.gold : null,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CaraDePersona(t.nombre, tam: 58, color: AppTheme.skin.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.nombre, style: AppTheme.display(size: 20)),
                        Tx('${m.year - t.nacio} años', style: AppTheme.body(size: 12, color: AppColors.muted)),
                        const SizedBox(height: 4),
                        Tx(quienFue(t), style: AppTheme.body(size: 13, color: AppColors.chalk)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Tx(comoEnsena(t), style: AppTheme.body(size: 13, color: AppColors.silver)),
                  Tx(cuantoSuena(t), style: AppTheme.body(size: 13, color: AppColors.silver)),
                  Tx(
                      switch (a.porQue) {
                        PorQueSuena.deLaCasa => 'Ya te conoce: no perdéis tiempo.',
                        PorQueSuena.recomendado => 'Te lo ha recomendado quien se va.',
                        _ => 'Tardaréis un par de meses en entenderos.',
                      },
                      style: AppTheme.body(size: 13, color: AppColors.silver)),
                  const SizedBox(height: 10),
                  CtaButton(
                    key: ValueKey('elegir-${a.porQue.name}'),
                    label: a.plus > 0 ? 'Llamar  ·  \$${cifraClara(a.plus)}/${traducir('mes')}' : 'Llamar',
                    icon: Icons.call,
                    height: 48,
                    onPressed: () {
                      sfx(Sfx.success);
                      Haptics.exito();
                      final String s = m.elegirEntrenador(a);
                      _guarda(m);
                      Navigator.of(context).pop();
                      avisar(context, s);
                    },
                  ),
                ],
              ),
        ]),
      ),
    );
  }
}

// ── LA FICHA ────────────────────────────────────────────────────────────────

class FichaTecnicoScreen extends StatefulWidget {
  final Manager manager;
  final String nombre;
  const FichaTecnicoScreen({super.key, required this.manager, required this.nombre});

  @override
  State<FichaTecnicoScreen> createState() => _FichaTecnicoScreenState();
}

class _FichaTecnicoScreenState extends State<FichaTecnicoScreen> {
  final ScrollController _desliza = ScrollController();
  int? _plus;
  String _dice = '';

  Manager get m => widget.manager;
  String get n => widget.nombre;

  @override
  void dispose() {
    _desliza.dispose();
    super.dispose();
  }

  void _haz(String Function() f) {
    Haptics.confirma();
    sfx(Sfx.confirm);
    setState(() {
      _dice = f();
      _plus = null;
    });
    alPrincipio(_desliza, context);
    _guarda(m);
  }

  @override
  Widget build(BuildContext context) {
    final String papel = m.cuerpoTecnico.where((x) => x.$1 == n).firstOrNull?.$2 ?? '';
    final Tecnico? t = m.tecnicos.porNombre(n);
    final EstadoDelMiembro e = m.estadoDe(n);
    final int base = m.baseDe(n);
    final int plus = _plus ?? e.subida;
    final int paso = ((base * 0.1) / 50).ceil().clamp(1, 20) * 50;
    final bool completo = papel.isNotEmpty && m.tecnicos.oferta?.quien != n;
    final List<Hecho> historia = m.archivo.entre(m.tuId, m.idPorNombre(n)).reversed.take(6).toList();
    final Color cl = e.lealtad >= 60 ? AppColors.success : (e.lealtad >= 40 ? AppColors.warning : AppColors.danger);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(controller: _desliza, padding: EdgeInsets.zero, children: [
          _Plano(foto: Escena.entreno, clave: m.idPorNombre(n), nombre: n, debajo: papel),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_dice.isNotEmpty)
                EntranceFade(
                  key: ValueKey(_dice),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(children: [for (final l in _dice.split('\n')) _Frase(0, l)]),
                  ),
                ),
              PanelCard(etiqueta: 'Quién es', icono: Icons.person, children: [
                if (t != null) ...[
                  Tx('${m.year - t.nacio} años', style: AppTheme.body(size: 12, color: AppColors.muted)),
                  const SizedBox(height: 3),
                  Tx(quienFue(t), style: AppTheme.body(size: 14, color: AppColors.text)),
                  const SizedBox(height: 5),
                  Tx(comoEnsena(t), style: AppTheme.body(size: 13, color: AppColors.silver)),
                  Tx(cuantoSuena(t), style: AppTheme.body(size: 13, color: AppColors.silver)),
                  if (t.contado && t.lleva != LoQueLleva.nada) ...[
                    const SizedBox(height: 5),
                    Tx(loQueLleva(t), style: AppTheme.body(size: 13, color: AppColors.gold)),
                  ],
                ] else
                  Align(alignment: Alignment.centerLeft, child: TagChip(nombreDelCaracter(caracterDelMiembro(n)))),
              ]),
              PanelCard(etiqueta: 'Contigo', icono: Icons.favorite, children: [
                GlowBar(value: e.lealtad / 100, color: cl, height: 7),
                const SizedBox(height: 5),
                Tx(estadoDeLealtad(e.lealtad), style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w600)),
                Tx(e.meses < 2 ? 'Acabáis de empezar.' : 'Lleváis ${e.meses} meses juntos.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                if (e.sabes != null) ...[
                  const SizedBox(height: 6),
                  Tx(loQueLePasa(e.sabes!), style: AppTheme.body(size: 13, color: AppColors.warning)),
                ],
                for (final g in e.acuerdos) Tx(nombreDelGesto(g), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                for (final p in e.promesas)
                  Tx(p.que == Gesto.promesaNombre ? 'Le debes un agradecimiento en público.' : 'Le debes una promotora mayor.',
                      style: AppTheme.body(size: 12.5, color: AppColors.warning)),
              ]),
              if (completo) ...[
                PanelCard(etiqueta: 'Lo que cobra', icono: Icons.payments, children: [
                  FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Row(children: [
                    Text('\$${cifraClara(m.pagaDe(n))}',
                        style: plus == e.subida
                            ? AppTheme.stat(size: 27)
                            : AppTheme.stat(size: 17, color: AppColors.muted).copyWith(decoration: TextDecoration.lineThrough)),
                    if (plus != e.subida) ...[
                      const Padding(padding: EdgeInsets.symmetric(horizontal: 7), child: Icon(Icons.arrow_forward, size: 17, color: AppColors.gold)),
                      CifraQueCambia(
                          key: ValueKey(plus), de: m.pagaDe(n, plus: plus), a: m.pagaDe(n, plus: plus), tam: 27, color: plus > e.subida ? AppColors.gold : AppColors.danger),
                    ],
                    const SizedBox(width: 6),
                    Tx(m.cadaCuanto(n), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                  ])),
                  Tx(
                      t != null && m.playerGym == null
                          ? 'Su gimnasio le paga \$${cifraClara(base)}. Lo demás sale de tu bolsillo.'
                          : 'Lo pagas tú.',
                      style: AppTheme.body(size: 12, color: AppColors.muted)),
                  if (e.porcentaje > 0) Tx('Y el ${e.porcentaje}% de cada bolsa.', style: AppTheme.body(size: 12, color: AppColors.gold)),
                  const SizedBox(height: 9),
                  Contador(
                    valor: '+\$${cifraClara(m.deMas(n, plus))}',
                    ancho: true,
                    tamano: 20,
                    claveMas: const Key('fichaMasSueldo'),
                    claveMenos: const Key('fichaMenosSueldo'),
                    alMenos: plus > 0 ? () => setState(() => _plus = (plus - paso).clamp(0, 1 << 30)) : null,
                    alMas: plus < base * 4 ? () => setState(() => _plus = plus + paso) : null,
                  ),
                  if (plus != e.subida) ...[
                    const SizedBox(height: 9),
                    CtaButton(
                      key: const Key('fichaPonerSueldo'),
                      label: plus > e.subida ? 'Subirle el sueldo' : 'Bajarle el sueldo',
                      height: 46,
                      color: plus > e.subida ? AppColors.gold : AppColors.danger,
                      onColor: AppColors.bg,
                      onPressed: () => _haz(() => m.ponerleSueldo(n, plus)),
                    ),
                  ],
                  if (e.sueldos.length > 1) ...[
                    const SizedBox(height: 10),
                    // Del mismo mes, solo el último.
                    for (final MapEntry(key: mes, value: x)
                        in {for (final (mes, x) in e.sueldos) mes: x}.entries.toList().reversed.take(4))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(children: [
                          Text('${mes % 12 + 1}/${mes ~/ 12}', style: AppTheme.body(size: 12, color: AppColors.muted)),
                          const Spacer(),
                          Text('\$${cifraClara(m.pagaDe(n, plus: x))}', style: AppTheme.stat(size: 13, color: AppColors.silver)),
                        ]),
                      ),
                  ],
                ]),
                FilaLinea(
                  key: const Key('fichaPreguntar'),
                  icono: Icons.chat_bubble_outline,
                  titulo: 'Preguntarle cómo está',
                  detalle: m.puedesPreguntarle(n) ? 'Sin prisa, después de entrenar.' : 'Ya habéis hablado este mes.',
                  onTap: m.puedesPreguntarle(n) ? () => _haz(() => m.preguntarle(n)) : null,
                ),
                FilaLinea(
                  key: const Key('fichaReconocer'),
                  icono: Icons.mic,
                  titulo: 'Darle las gracias en público',
                  detalle: m.puedesReconocer(n) ? 'Su nombre, delante de un micrófono.' : 'Lo hiciste hace poco.',
                  onTap: m.puedesReconocer(n) ? () => _haz(() => m.reconocerEnPublico(n)) : null,
                ),
                FilaLinea(
                  key: const Key('fichaDias'),
                  icono: Icons.luggage,
                  titulo: 'Darle dos semanas libres',
                  detalle: m.puedesDarleDias(n)
                      ? 'Entrenarás algo peor hasta que vuelva.'
                      : (m.scheduledFight != null ? 'Con una pelea cerca, no.' : 'Las tuvo hace poco.'),
                  onTap: m.puedesDarleDias(n) ? () => _haz(() => m.darleDias(n)) : null,
                ),
                if (t != null && m.playerGym == null)
                  FilaLinea(
                    key: const Key('fichaCambiar'),
                    icono: Icons.logout,
                    titulo: 'Cambiar de entrenador',
                    detalle: m.scheduledFight != null ? 'Con una pelea cerca, no.' : 'Se irá hoy, y no se le olvidará.',
                    color: AppColors.danger,
                    onTap: m.scheduledFight != null ? null : _cambiar,
                  ),
              ],
              if (historia.isNotEmpty)
                PanelCard(etiqueta: 'Vuestra historia', icono: Icons.history, children: [
                  for (final h in historia)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(width: 62, child: Text('${h.mes % 12 + 1}/${h.mes ~/ 12}', style: AppTheme.stat(size: 12, color: AppColors.muted))),
                        Expanded(child: Tx(m.contarlo(h, m.idPorNombre(n)), style: AppTheme.body(size: 13, color: AppColors.chalk))),
                      ]),
                    ),
                ]),
            ]),
          ),
        ]),
      ),
    );
  }

  void _cambiar() => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Tx('Cambiar de entrenador', style: AppTheme.display(size: 20)),
          content: Tx('$n se irá hoy.\nEntrenarás peor unos meses.', style: AppTheme.body(size: 14)),
          actions: [
            BotonesDeDialogo(
              no: 'Volver',
              alNo: () => Navigator.pop(ctx),
              si: 'Decírselo',
              peligro: true,
              alSi: () {
                Navigator.pop(ctx);
                m.prescindirDelEntrenador();
                _guarda(m);
                if (m.tecnicos.acabo != null) {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ComoAcaboScreen(manager: m)));
                }
              },
            ),
          ],
        ),
      );
}

// ── EN EL INICIO ────────────────────────────────────────────────────────────

/// Lo que haya de tu equipo que mirar hoy: han decidido, quieren hablar, se lo
/// piensan o falta alguien en tu esquina. Null si nada.
class TarjetaDelEquipo extends StatelessWidget {
  final Manager manager;

  /// Al volver de la pantalla.
  final VoidCallback alVolver;
  const TarjetaDelEquipo({super.key, required this.manager, required this.alVolver});

  static bool hayAlgo(Manager m) {
    if (m.modoDelEquipo == Modo.apagado) return false;
    final OfertaAlTecnico? o = m.tecnicos.oferta;
    return m.tecnicos.acabo != null ||
        (o != null && o.fase != Fase.rumor && o.fase != Fase.fingiendo) ||
        (m.sinEntrenador && m.tecnicos.aspirantes.isNotEmpty);
  }

  Future<void> _abre(BuildContext context, Widget w) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
    alVolver();
  }

  @override
  Widget build(BuildContext context) {
    final m = manager;
    final ComoAcabo? a = m.tecnicos.acabo;
    final OfertaAlTecnico? o = m.tecnicos.oferta;
    Widget quien(String n, String texto) => Row(children: [
          CaraDePersona(n, tam: 50, color: AppTheme.skin.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 19)),
              Tx(texto, style: AppTheme.body(size: 13, color: AppColors.silver)),
            ]),
          ),
        ]);
    if (a != null) {
      return PanelCard(
        key: const Key('tecnicoHaDecidido'),
        etiqueta: a.fin == Final.rechaza ? 'Te quiere contar algo' : 'Ya ha decidido',
        icono: Icons.meeting_room,
        acento: AppColors.gold,
        foto: Escena.historia,
        fotoClave: a.voz,
        children: [
          quien(a.quien, 'Te espera en el vestuario.'),
          const SizedBox(height: 10),
          CtaButton(
            key: const Key('irAEscucharle'),
            label: 'Entrar',
            siguiente: true,
            onPressed: () => _abre(context, ComoAcaboScreen(manager: m)),
          ),
        ],
      );
    }
    if (o != null && o.fase == Fase.sobreLaMesa) {
      return PanelCard(
        key: const Key('tecnicoQuiereHablar'),
        etiqueta: o.porOtros ? 'Hay rumores' : 'Quiere hablar',
        icono: Icons.record_voice_over,
        acento: AppColors.warning,
        foto: _escenaDe(o.voz),
        fotoClave: o.voz,
        extra: '${m.diasParaContestar} ${traducir('días')}',
        children: [
          quien(o.quien, o.porOtros ? 'Te has enterado por las noticias.' : 'A solas, cuando puedas.'),
          const SizedBox(height: 10),
          CtaButton(
            key: const Key('hablarConElTecnico'),
            label: o.rondas == 0 ? 'Hablar' : 'Seguir hablando',
            siguiente: true,
            onPressed: () => _abre(context, OfertaTecnicoScreen(manager: m)),
          ),
        ],
      );
    }
    if (o != null) {
      return PanelCard(
        key: const Key('tecnicoPensando'),
        etiqueta: o.fase == Fase.hastaLaPelea ? 'La última juntos' : 'Se lo está pensando',
        icono: Icons.hourglass_bottom,
        children: [quien(o.quien, o.fase == Fase.hastaLaPelea ? 'Estará en tu esquina esta pelea. Después se va.' : 'Te dirá algo en unos días.')],
      );
    }
    if (!m.sinEntrenador) return const SizedBox.shrink();
    return PanelCard(
      key: const Key('faltaEntrenador'),
      etiqueta: 'Falta alguien en tu esquina',
      icono: Icons.person_search,
      acento: AppColors.warning,
      foto: Escena.entreno,
      fotoClave: 3,
      children: [
        Tx('Nadie te corrige. Se nota en cada sesión.', style: AppTheme.body(size: 13, color: AppColors.silver)),
        const SizedBox(height: 10),
        CtaButton(
          key: const Key('elegirEntrenador'),
          label: 'Ver quién puede entrenarte',
          siguiente: true,
          onPressed: () => _abre(context, ElegirEntrenadorScreen(manager: m)),
        ),
      ],
    );
  }
}

/// Tu gente, cada cual con su fila: en el gimnasio y en la app de la esquina.
class FilasDelEquipo extends StatelessWidget {
  final Manager manager;
  final VoidCallback alVolver;
  const FilasDelEquipo({super.key, required this.manager, required this.alVolver});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (n, rol) in manager.cuerpoTecnico)
          Pressable(
            key: ValueKey('tecnico-$rol'),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => FichaTecnicoScreen(manager: manager, nombre: n)));
              alVolver();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                CaraDePersona(n, tam: 42, color: AppTheme.skin.primary),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600)),
                    Tx(rol, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    // En un gimnasio ajeno tú solo pones lo que le has subido.
                    if (manager.playerGym == null && n == manager.entrenadorPrincipal?.nombre)
                      Tx(manager.subidaDe(n) > 0 ? 'Tú pones la subida; el resto, su gimnasio' : 'Lo paga su gimnasio',
                          style: AppTheme.body(size: 11, color: AppColors.muted)),
                    const SizedBox(height: 4),
                    GlowBar(
                      value: manager.estadoDe(n).lealtad / 100,
                      color: manager.estadoDe(n).lealtad >= 60
                          ? AppColors.success
                          : (manager.estadoDe(n).lealtad >= 40 ? AppColors.warning : AppColors.danger),
                      height: 4,
                    ),
                  ]),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Tx(manager.textoDeLaPaga(n), style: AppTheme.stat(size: 14, color: AppColors.silver)),
                  if (manager.estadoDe(n).subida > 0)
                    Text('+\$${cifraClara(manager.deMas(n, manager.subidaDe(n)))}', style: AppTheme.stat(size: 11, color: AppColors.gold)),
                ]),
                const Icon(Icons.chevron_right, size: 20, color: AppColors.muted),
              ]),
            ),
          ),
      ]);
}
