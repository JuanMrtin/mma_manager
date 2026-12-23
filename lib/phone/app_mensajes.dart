// La app de mensajes, con el aspecto de una app de mensajería de verdad en
// modo oscuro: la lista de chats (buscar, filtros, globos de no leídos, doble
// check), y cada conversación con sus burbujas, la hora, "escribiendo…" y las
// respuestas que puedes dar abajo. Aviso del jugador: "que se parezca a
// WhatsApp y que puedas contestar, con varias opciones según el mensaje".
//
// Los mensajes y lo que pasa al contestar están en lib/mensajes.dart y en
// `Manager.responderMensaje`.
import '../creadores.dart';
import '../widgets/aviso_movil.dart';
import '../widgets/canal_ui.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../manager.dart';
import '../mensajes.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../widgets/anim.dart';
import '../widgets/tx.dart';
import 'estilo_apps.dart';

const List<String> _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

/// El texto de un mensaje en el idioma de la partida: frase a frase.
String textoDe(Mensaje x) => x.partes.map(traducir).join(' ');

bool _esGrupo(String chat) => chat == kGrupoFamilia || chat == kGrupoVestuario || chat == kGrupoEstablo;

bool _esNumero(String chat) => chat.startsWith('+');

/// La foto de un contacto: sus iniciales en un círculo de color, un icono de
/// grupo o el de un número que no tienes guardado.
class AvatarDeChat extends StatelessWidget {
  final String nombre;
  final double tam;
  const AvatarDeChat(this.nombre, {super.key, this.tam = 48});

  @override
  Widget build(BuildContext context) {
    if (creadorDeFirma(nombre) case final Creador c) return FotoDeCreador(c, tam: tam);
    final bool grupo = _esGrupo(nombre);
    final bool numero = _esNumero(nombre);
    final Color c = numero ? ChatColors.secundario : ChatColors.deNombre(nombre);
    final List<String> palabras = nombre.split(' ').where((w) => w.isNotEmpty).toList();
    final String iniciales =
        palabras.isEmpty ? '?' : (palabras.length == 1 ? palabras.first[0] : '${palabras[0][0]}${palabras[1][0]}').toUpperCase();
    return Container(
      width: tam,
      height: tam,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: numero ? ChatColors.burbuja : c.withValues(alpha: 0.22),
      ),
      alignment: Alignment.center,
      child: grupo || numero
          ? Icon(grupo ? Icons.groups : Icons.person, color: c, size: tam * 0.55)
          : Text(iniciales,
              style: AppTheme.body(size: tam * 0.36, color: c, weight: FontWeight.w700).copyWith(fontStyle: FontStyle.normal)),
    );
  }
}

/// El día de un mensaje: "Hoy", "ayer" o la fecha.
String _dia(Manager m, Mensaje x, {bool corto = false}) {
  final int hoy = (m.year * 12 + m.month) * 32 + m.week * 2;
  final int suyo = (x.ano * 12 + x.mes) * 32 + x.dia;
  if (suyo == hoy) return corto ? x.horaTexto : traducir('Hoy');
  if (hoy - suyo <= 2 && hoy - suyo > 0) return traducir('ayer');
  return corto ? '${x.dia}/${x.mes}' : '${x.dia} ${_meses[(x.mes - 1).clamp(0, 11)]} ${x.ano}';
}

enum _Filtro { todos, sinLeer, grupos }

/// La lista de chats.
class AppMensajes extends StatefulWidget {
  final Manager manager;
  final VoidCallback? alCambiar;
  const AppMensajes({super.key, required this.manager, this.alCambiar});

  @override
  State<AppMensajes> createState() => _AppMensajesState();
}

class _AppMensajesState extends State<AppMensajes> {
  _Filtro _filtro = _Filtro.todos;
  String _busca = '';

  Manager get m => widget.manager;

  @override
  Widget build(BuildContext context) {
    // Un chat por conversación, con su último mensaje (la lista va del más
    // reciente al más antiguo).
    final Map<String, List<Mensaje>> chats = {};
    for (final x in m.mensajes) {
      if (m.chatsBloqueados.contains(x.chat)) continue;
      (chats[x.chat] ??= []).add(x);
    }
    final List<MapEntry<String, List<Mensaje>>> lista = chats.entries.where((e) {
      final int sinLeer = e.value.where((x) => !x.leido).length;
      if (_filtro == _Filtro.sinLeer && sinLeer == 0 && !e.value.any((x) => x.pendiente)) return false;
      if (_filtro == _Filtro.grupos && !_esGrupo(e.key)) return false;
      if (_busca.isNotEmpty && !traducir(e.key).toLowerCase().contains(_busca.toLowerCase())) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.value.first.momento.compareTo(a.value.first.momento));

    return ColoredBox(
      key: const Key('appMensajes'),
      color: ChatColors.fondo,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Container(
            height: 40,
            decoration: BoxDecoration(color: ChatColors.burbuja, borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              const Icon(Icons.search, color: ChatColors.secundario, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const Key('buscarChat'),
                  onChanged: (t) => setState(() => _busca = t),
                  style: AppTheme.body(size: 14, color: ChatColors.texto),
                  cursorColor: ChatColors.acento,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: traducir('Buscar'),
                    hintStyle: AppTheme.body(size: 14, color: ChatColors.secundario),
                  ),
                ),
              ),
            ]),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
          child: Row(children: [
            for (final (f, texto) in [(_Filtro.todos, 'Todos'), (_Filtro.sinLeer, 'Sin leer'), (_Filtro.grupos, 'Grupos')])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  key: Key('filtroChat-${f.name}'),
                  onTap: () => setState(() => _filtro = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: _filtro == f ? ChatColors.chipActivo : ChatColors.burbuja,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Tx(texto,
                        style: AppTheme.body(
                            size: 13,
                            color: _filtro == f ? ChatColors.acento : ChatColors.secundario,
                            weight: FontWeight.w600)),
                  ),
                ),
              ),
          ]),
        ),
        Expanded(
          child: lista.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.forum_outlined, color: ChatColors.secundario, size: 44),
                    const SizedBox(height: 12),
                    Tx('Sin chats todavía',
                        style: AppTheme.body(size: 15, color: ChatColors.texto, weight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Tx('Aquí te escribirán tu familia, tu equipo, tus rivales y la prensa.',
                        textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: ChatColors.secundario)),
                  ]),
                )
              : ListView.builder(
                  key: const Key('listaDeChats'),
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: lista.length,
                  itemBuilder: (_, i) => _filaDeChat(lista[i].key, lista[i].value),
                ),
        ),
      ]),
    );
  }

  Widget _filaDeChat(String chat, List<Mensaje> msgs) {
    final Mensaje ultimo = msgs.first;
    final int sinLeer = msgs.where((x) => !x.leido).length;
    final bool pendiente = msgs.any((x) => x.pendiente);
    final bool silenciado = m.chatsSilenciados.contains(chat);
    final String previo = '${ultimo.mio || !_esGrupo(chat) ? '' : '${traducir(ultimo.de)}: '}${textoDe(ultimo)}';
    return MarcaAlApoyar(child: InkWell(
      key: Key('chat-$chat'),
      onTap: () {
        sfx(Sfx.select);
        setState(() => m.leerConversacion(chat));
        widget.alCambiar?.call();
        Navigator.of(context)
            .push(MaterialPageRoute<void>(
                builder: (_) => ConversacionScreen(manager: m, chat: chat, alCambiar: widget.alCambiar)))
            .then((_) {
          if (mounted) setState(() {});
        });
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
        child: Row(children: [
          AvatarDeChat(chat),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Tx(chat,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 15.5, color: ChatColors.texto, weight: FontWeight.w600)),
                ),
                const SizedBox(width: 6),
                Text(_dia(m, ultimo, corto: true),
                    style: AppTheme.body(
                        size: 11.5, color: sinLeer > 0 ? ChatColors.acento : ChatColors.secundario)),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                if (ultimo.mio) ...[
                  const Icon(Icons.done_all, size: 16, color: ChatColors.visto),
                  const SizedBox(width: 3),
                ],
                Expanded(
                  child: Text(previo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(
                          size: 13.5,
                          color: sinLeer > 0 ? ChatColors.texto : ChatColors.secundario,
                          weight: sinLeer > 0 ? FontWeight.w500 : FontWeight.w400)),
                ),
                if (silenciado) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.volume_off, size: 16, color: ChatColors.secundario),
                ],
                if (pendiente && sinLeer == 0) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.reply, size: 17, color: ChatColors.acento),
                ],
                if (sinLeer > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: silenciado ? ChatColors.secundario : ChatColors.acento,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text('$sinLeer',
                        style: AppTheme.body(size: 11.5, color: ChatColors.fondo, weight: FontWeight.w700)),
                  ),
                ],
              ]),
            ]),
          ),
        ]),
      ),
    ));
  }
}

/// Una conversación.
class ConversacionScreen extends StatefulWidget {
  final Manager manager;
  final String chat;
  final VoidCallback? alCambiar;
  const ConversacionScreen({super.key, required this.manager, required this.chat, this.alCambiar});

  @override
  State<ConversacionScreen> createState() => _ConversacionScreenState();
}

class _ConversacionScreenState extends State<ConversacionScreen> {
  /// La contestación que llega: se ve "escribiendo…" y luego aparece.
  Mensaje? _llegando;
  Timer? _timer;

  Manager get m => widget.manager;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _responder(Mensaje x, int i) {
    if (_llegando != null) return;
    final Respuesta r = x.opciones[i];
    Haptics.seleccion();
    final Mensaje? vuelta = m.responderMensaje(x, i);
    widget.alCambiar?.call();
    if (r.silenciosa) {
      avisar(context, r.efecto.contains('!bloquear')
              ? 'Has bloqueado este número.'
              : (_esGrupo(widget.chat) ? 'Grupo silenciado.' : 'Dejaste el mensaje en visto.'));
      if (r.efecto.contains('!bloquear')) {
        Navigator.of(context).maybePop();
        return;
      }
    }
    if (vuelta == null) {
      setState(() {});
      return;
    }
    // Lo que tarda en escribir: más cuanto más largo, y nada con "reducir
    // movimiento".
    final Duration d = AppMotion.of(context, Duration(milliseconds: (700 + vuelta.texto.length * 18).clamp(900, 2400)));
    if (d == Duration.zero) {
      setState(() {});
      return;
    }
    setState(() => _llegando = vuelta);
    _timer = Timer(d, () {
      if (!mounted) return;
      sfx(Sfx.select);
      setState(() => _llegando = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final String chat = widget.chat;
    final bool grupo = _esGrupo(chat);
    // Del más antiguo al más reciente, sin la contestación que aún se escribe.
    final List<Mensaje> todos = [
      for (final x in m.mensajes.reversed)
        if (x.chat == chat && !identical(x, _llegando)) x,
    ];
    final Mensaje? pendiente = todos.where((x) => x.pendiente).lastOrNull;
    final Set<String> miembros = {for (final x in todos) if (!x.mio) x.de};
    final String subtitulo = _llegando != null
        ? (grupo ? '${traducir(_llegando!.de)} ${traducir('escribiendo…')}' : traducir('escribiendo…'))
        : grupo
            ? miembros.map(traducir).join(', ')
            : _esNumero(chat)
                ? traducir('Número desconocido')
                : _tipoDe(todos);

    return Scaffold(
      key: const Key('conversacion'),
      backgroundColor: ChatColors.fondo,
      appBar: AppBar(
        backgroundColor: ChatColors.barra,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          key: const Key('volverDelChat'),
          icon: const Icon(Icons.arrow_back, color: ChatColors.texto),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Row(children: [
          AvatarDeChat(chat, tam: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(chat,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 16, color: ChatColors.texto, weight: FontWeight.w600)
                      .copyWith(fontStyle: FontStyle.normal)),
              Text(subtitulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 12, color: _llegando != null ? ChatColors.acento : ChatColors.secundario)
                      .copyWith(fontStyle: FontStyle.normal)),
            ]),
          ),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: CustomPaint(
            painter: const _FondoDeChat(),
            child: ListView(
              key: const Key('mensajesDelChat'),
              reverse: true,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              children: [
                if (_llegando != null) _escribiendo(grupo ? _llegando!.de : null),
                ..._burbujas(todos, grupo).reversed,
                Center(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(24, 6, 24, 10),
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                    decoration: BoxDecoration(color: ChatColors.chip, borderRadius: BorderRadius.circular(8)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.lock, size: 12, color: ChatColors.aviso),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Tx('Los mensajes están cifrados. Nadie fuera de este chat puede leerlos.',
                            textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: ChatColors.aviso)),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(top: false, child: _barraDeRespuesta(pendiente)),
      ]),
    );
  }

  static final Mensaje _nada = Mensaje(de: '', texto: '', ano: 0, mes: 0, dia: 0);

  String _tipoDe(List<Mensaje> l) {
    final String t = l.lastWhere((x) => !x.mio, orElse: () => _nada).tipo;
    return traducir(switch (t) {
      TipoDeChat.entrenador => 'Entrenador',
      TipoDeChat.periodista => 'Periodista',
      TipoDeChat.rival => 'Rival',
      TipoDeChat.pupilo => 'Pupilo',
      TipoDeChat.agente => 'Agente',
      TipoDeChat.pareja => 'Pareja',
      TipoDeChat.amigo => 'Amigo',
      TipoDeChat.familia => 'Familia',
      _ => 'en línea',
    });
  }

  List<Widget> _burbujas(List<Mensaje> l, bool grupo) {
    final List<Widget> w = [];
    for (int i = 0; i < l.length; i++) {
      final Mensaje x = l[i];
      final Mensaje? antes = i > 0 ? l[i - 1] : null;
      final bool otroDia = antes == null || antes.ano != x.ano || antes.mes != x.mes || antes.dia != x.dia;
      if (otroDia) {
        w.add(Center(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: ChatColors.chip, borderRadius: BorderRadius.circular(8)),
            child: Text(_dia(m, x), style: AppTheme.body(size: 11.5, color: ChatColors.secundario, weight: FontWeight.w600)),
          ),
        ));
      }
      final bool primero = otroDia || antes.mio != x.mio || antes.de != x.de;
      w.add(_Burbuja(x, primero: primero, nombre: grupo && !x.mio && primero ? x.de : null));
    }
    return w;
  }

  Widget _escribiendo(String? quien) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          key: const Key('escribiendo'),
          margin: const EdgeInsets.only(top: 4, bottom: 4),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: const BoxDecoration(
            color: ChatColors.burbuja,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
          ),
          child: const _TresPuntos(),
        ),
      );

  /// Abajo: las respuestas posibles, o la barra de escribir apagada.
  Widget _barraDeRespuesta(Mensaje? pendiente) {
    final bool bloqueado = m.chatsBloqueados.contains(widget.chat);
    if (pendiente == null || _llegando != null || bloqueado) {
      return Container(
        color: ChatColors.fondo,
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: ChatColors.burbuja, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            const Icon(Icons.chat_bubble_outline, color: ChatColors.secundario, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Tx(bloqueado ? 'Has bloqueado este número.' : 'Nada que contestar ahora',
                  style: AppTheme.body(size: 14, color: ChatColors.secundario)),
            ),
          ]),
        ),
      );
    }
    return Container(
      key: const Key('respuestasDelChat'),
      decoration: const BoxDecoration(
        color: ChatColors.barra,
        border: Border(top: BorderSide(color: ChatColors.divisor)),
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Tx('Elige qué contestar',
              style: AppTheme.body(size: 12, color: ChatColors.secundario, weight: FontWeight.w600)),
        ),
        for (final (i, r) in pendiente.opciones.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: r.silenciosa ? Colors.transparent : ChatColors.burbuja,
              borderRadius: BorderRadius.circular(20),
              child: MarcaAlApoyar(forma: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), child: InkWell(
                key: Key('respuesta-$i'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => _responder(pendiente, i),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  decoration: r.silenciosa
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ChatColors.divisor),
                        )
                      : null,
                  child: Row(children: [
                    Icon(
                        r.efecto.contains('!bloquear')
                            ? Icons.block
                            : r.efecto.contains('!visto')
                                ? (_esGrupo(widget.chat) ? Icons.volume_off : Icons.done_all)
                                : Icons.reply,
                        size: 18,
                        color: r.efecto.contains('!bloquear')
                            ? AppColors.danger
                            : (r.silenciosa ? ChatColors.secundario : ChatColors.acento)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Tx(r.texto,
                          style: AppTheme.body(
                              size: 14,
                              color: r.silenciosa ? ChatColors.secundario : ChatColors.texto,
                              weight: FontWeight.w500)),
                    ),
                  ]),
                ),
              )),
            ),
          ),
      ]),
    );
  }
}

/// Una burbuja: entrante a la izquierda, tuya a la derecha y en verde; la
/// primera de una racha lleva el pico; en los grupos, el nombre de quien habla.
class _Burbuja extends StatelessWidget {
  final Mensaje x;
  final bool primero;
  final String? nombre;
  const _Burbuja(this.x, {required this.primero, this.nombre});

  @override
  Widget build(BuildContext context) {
    final bool mio = x.mio;
    const Radius r = Radius.circular(10);
    return Align(
      alignment: mio ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: Container(
          margin: EdgeInsets.only(top: primero ? 6 : 2),
          padding: const EdgeInsets.fromLTRB(9, 6, 8, 5),
          decoration: BoxDecoration(
            color: mio ? ChatColors.burbujaMia : ChatColors.burbuja,
            borderRadius: BorderRadius.only(
              topLeft: !mio && primero ? Radius.zero : r,
              topRight: mio && primero ? Radius.zero : r,
              bottomLeft: r,
              bottomRight: r,
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            if (nombre != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Tx(nombre!,
                    style: AppTheme.body(size: 12.5, color: ChatColors.deNombre(nombre!), weight: FontWeight.w700)),
              ),
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              children: [
                Text(textoDe(x), style: AppTheme.body(size: 14.5, color: ChatColors.texto, height: 1.3)),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(x.horaTexto, style: AppTheme.body(size: 10.5, color: ChatColors.secundario)),
                    if (mio) ...[
                      const SizedBox(width: 3),
                      const Icon(Icons.done_all, size: 15, color: ChatColors.visto),
                    ],
                  ]),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

/// Los tres puntos de "escribiendo…". Se paran al salir de la pantalla y, con
/// "reducir movimiento", ni se mueven.
class _TresPuntos extends StatefulWidget {
  const _TresPuntos();
  @override
  State<_TresPuntos> createState() => _TresPuntosState();
}

class _TresPuntosState extends State<_TresPuntos> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.of(context, AppMotion.medium) == Duration.zero) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(mainAxisSize: MainAxisSize.min, children: [
          for (int i = 0; i < 3; i++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ChatColors.secundario.withValues(
                    alpha: 0.35 + 0.65 * (((_c.value * 3 - i) % 3) < 1 ? 1 - ((_c.value * 3 - i) % 3) : 0)),
              ),
            ),
        ]),
      );
}

/// El fondo de la conversación: un dibujo muy suave, como el de las apps de
/// mensajería (guantes, estrellas y círculos repartidos).
class _FondoDeChat extends CustomPainter {
  const _FondoDeChat();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = ChatColors.texto.withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const double paso = 56;
    int k = 0;
    // Todo en un trazo: son más de cien dibujitos y está detrás del chat.
    final Path dibujo = Path();
    for (double y = 12; y < size.height; y += paso) {
      for (double x = (k.isEven ? 10 : 38); x < size.width; x += paso) {
        switch ((x ~/ paso + y ~/ paso) % 3) {
          case 0:
            dibujo.addOval(Rect.fromCircle(center: Offset(x, y), radius: 6));
          case 1:
            dibujo.addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 12, height: 9), const Radius.circular(3)));
          default:
            dibujo
              ..moveTo(x - 5, y)
              ..lineTo(x + 5, y)
              ..moveTo(x, y - 5)
              ..lineTo(x, y + 5);
        }
      }
      k++;
    }
    canvas.drawPath(dibujo, p);
  }

  @override
  bool shouldRepaint(covariant _FondoDeChat oldDelegate) => false;
}
