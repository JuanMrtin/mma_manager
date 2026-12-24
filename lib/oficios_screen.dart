// Después de pelear, en pantalla: quién te coge el teléfono, para quién puedes
// trabajar y qué nombre puedes levantar; y cómo te va en cada oficio. Lo que
// ocurre está en lib/oficios_de_la_partida.dart. (test/oficios_pantalla_test.dart)
//
// Lo que se te da no lleva número: se dice con lo que ven los demás.
import 'package:flutter/material.dart';

import 'fighter.dart' show cifraCorta;
import 'league.dart';
import 'manager.dart';
import 'oficios.dart';
import 'oficios_de_la_partida.dart';
import 'representantes.dart';
import 'representantes_de_la_partida.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';

(String, IconData, Escena) _caraDe(Camino c) => switch (c) {
      Camino.entrenador => ('Entrenar', Icons.sports, Escena.entreno),
      Camino.mesa => ('El micrófono', Icons.mic, Escena.prensa),
      Camino.promotora => ('Tu promotora', Icons.stadium, Escena.pabellon),
      Camino.agencia => ('Representar', Icons.handshake, Escena.firma),
    };

/// Cómo te va en [c]: el escalón, lo que dicen de ti y, en una agencia ajena,
/// para quién trabajas. Va en la página de cada oficio.
class TarjetaDelOficio extends StatelessWidget {
  final Manager m;
  final Camino camino;
  final void Function(String que) alCambiar;
  const TarjetaDelOficio(this.m, this.camino, {super.key, required this.alCambiar});

  @override
  Widget build(BuildContext context) {
    final (String titulo, IconData icono, _) = _caraDe(camino);
    final (String escalon, int? faltan) = m.escalonEn(camino);
    final int meses = m.oficios.meses[camino] ?? 0;
    final Oficina? casa = camino == Camino.agencia ? m.tuCasaDeAgentes : null;
    final escalones = kEscalones[camino]!;
    final int voy = escalones.indexWhere((e) => e.$2 == escalon);
    return PanelCard(
      key: Key('oficio-${camino.name}'),
      etiqueta: titulo,
      icono: icono,
      extra: meses < 1
          ? traducir('Recién llegado')
          : meses < 12
              ? '$meses ${traducir(meses == 1 ? 'mes' : 'meses')}'
              : '${meses ~/ 12} ${traducir(meses < 24 ? 'año' : 'años')}',
      children: [
        Tx(escalon, style: AppTheme.display(size: 19)),
        const SizedBox(height: 8),
        Row(children: [
          for (int i = 0; i < escalones.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: Container(height: 5, color: i <= voy ? AppColors.gold : AppColors.border)),
          ],
        ]),
        const SizedBox(height: 8),
        Tx(loQueVenEnTi(camino, m.oficioEn(camino)), style: AppTheme.body(size: 13, color: AppColors.silver)),
        if (faltan != null) ...[
          const SizedBox(height: 6),
          Tx(faltan == 1 ? 'A una meta del siguiente escalón.' : 'A $faltan metas del siguiente escalón.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
        if (casa != null) ...[
          const SizedBox(height: 10),
          Tx('Trabajas en ${casa.nombre}. De cada 100 de comisión, ${m.oficios.parte} son de la casa; ella paga la oficina y tu sueldo.',
              style: AppTheme.body(size: 12.5, color: AppColors.text)),
          const SizedBox(height: 10),
          GhostButton(
            key: const Key('irtePorTuCuenta'),
            label: 'Irte por tu cuenta',
            icon: Icons.logout,
            onPressed: () async {
              final bool? ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Tx('Tu nombre en la puerta'),
                  content: const Tx('Cada cliente decidirá si se va contigo o se queda con la casa.'),
                  actions: [
                    BotonesDeDialogo(
                        claveSi: const Key('siMeVoy'),
                        si: 'ME VOY',
                        alSi: () => Navigator.of(ctx).pop(true),
                        no: 'AHORA NO',
                        alNo: () => Navigator.of(ctx).pop(false)),
                  ],
                ),
              );
              if (ok == true) alCambiar(m.irtePorTuCuenta());
            },
          ),
        ],
      ],
    );
  }
}

enum PaginaDeOficios { llevas, agencias, rescates }

class OficiosScreen extends StatefulWidget {
  final Manager manager;
  final PaginaDeOficios pagina;

  /// Al empezar un trabajo desde aquí (abre los negocios).
  final Future<void> Function()? alEmpezar;
  const OficiosScreen({super.key, required this.manager, this.pagina = PaginaDeOficios.llevas, this.alEmpezar});

  @override
  State<OficiosScreen> createState() => _OficiosScreenState();
}

class _OficiosScreenState extends State<OficiosScreen> {
  late PaginaDeOficios _p = widget.pagina;
  Manager get m => widget.manager;

  Future<void> _empieza(String titulo, String texto, String si, bool Function() yaEsta, String Function() que) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(titulo),
        content: Tx(texto),
        actions: [
          BotonesDeDialogo(
              claveSi: const Key('siAlOficio'),
              si: si,
              alSi: () => Navigator.of(ctx).pop(true),
              no: 'AHORA NO',
              alNo: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    late String r;
    setState(() => r = que());
    avisar(context, r, app: 'Después de pelear', icono: Icons.work, color: AppColors.gold);
    if (yaEsta()) await widget.alEmpezar?.call();
  }

  @override
  Widget build(BuildContext context) {
    Widget chip(PaginaDeOficios p, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto, key: Key('oficios_${p.name}'), elegida: _p == p, onTap: () => setState(() => _p = p)),
        );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
                tooltip: traducir('Volver'),
              ),
              const Expanded(
                child: CabeceraConFoto('Después de pelear', subtitulo: 'Lo que te llevas y lo que no', foto: Escena.historia, clave: 'oficios', baja: true),
              ),
            ]),
          ),
          SizedBox(
            height: 50,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
              chip(PaginaDeOficios.llevas, 'Lo que te llevas'),
              chip(PaginaDeOficios.agencias, 'Para otro'),
              chip(PaginaDeOficios.rescates, 'Rescatar'),
            ]),
          ),
          Expanded(
            child: ListaPorPartes(
              clave: PageStorageKey(_p),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: switch (_p) {
                PaginaDeOficios.llevas => _llevas(),
                PaginaDeOficios.agencias => _agencias(),
                PaginaDeOficios.rescates => _rescates(),
              },
            ),
          ),
        ]),
      ),
    );
  }

  List<Widget> _llevas() {
    final List<Contacto> l = m.loQueTeLlevas;
    return [
      PanelCard(etiqueta: 'Lo que ven en ti', icono: Icons.visibility, children: [
        for (final (i, c) in Camino.values.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(_caraDe(c).$2, size: 18, color: AppColors.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(_caraDe(c).$1, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                Tx(loQueVenEnTi(c, m.oficioEn(c)), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
              ]),
            ),
          ]),
        ],
        const SizedBox(height: 12),
        Tx('Es lo que se ve desde fuera. Lo demás se aprende dentro.', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      ]),
      PanelCard(etiqueta: 'Quién descuelga', icono: Icons.phone_in_talk, extra: l.isEmpty ? null : '${l.length}', children: [
        if (l.isEmpty)
          const EmptyNote(icono: Icons.phone_disabled, texto: 'Nadie, de momento. También se empieza así.')
        else
          for (final c in l.take(14))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                if (c.persona != null)
                  CaraDePersona(c.nombre, tam: 34, color: AppColors.gold, peleador: true)
                else
                  const SizedBox(width: 34, height: 34, child: Icon(Icons.business, size: 20, color: AppColors.gold)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    Tx(c.porque, style: AppTheme.body(size: 12, color: AppColors.muted)),
                  ]),
                ),
              ]),
            ),
      ]),
    ];
  }

  List<Widget> _agencias() {
    final List<Oficina> l = m.agenciasQueTeCogen;
    if (l.isEmpty) {
      return [
        OctaCard(
          child: EmptyNote(
              icono: Icons.badge,
              texto: m.estasEn(Camino.agencia) ? 'Ya tienes mesa y teléfono.' : 'Ninguna agencia busca a nadie ahora mismo.'),
        ),
      ];
    }
    return [
      for (final o in l)
        PanelCard(
          key: Key('casa-${o.clave}'),
          etiqueta: o.nombre,
          icono: Icons.badge,
          extra: o == m.tuOficina ? traducir('Te llevaba a ti') : null,
          children: [
            Row(children: [
              CaraDePersona(o.lleva, tam: 44, color: AppColors.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Tx('${o.lleva} te ofrece una mesa, un sueldo de ${fmtDinero(kSueldoEnLaAgencia)} al mes y su agenda.',
                    style: AppTheme.body(size: 13, color: AppColors.text)),
              ),
            ]),
            const SizedBox(height: 8),
            Tx('De cada 100 de comisión que traigas, $kParteDeLaCasa se quedan aquí. Si en un año largo no traes a nadie, la mesa es para otro.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 10),
            GhostButton(
              key: Key('entrar-${o.clave}'),
              label: 'Sentarte aquí',
              icon: Icons.chair_alt,
              onPressed: () => _empieza(o.nombre, 'Trabajarás con el nombre de otro, y la casa se lleva su parte de lo que traigas.', 'ACEPTAR',
                  () => m.estasEn(Camino.agencia), () => m.entrarEnUnaAgencia(o)),
            ),
          ],
        ),
    ];
  }

  Widget _cifra(String que, int n) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx(que, style: AppTheme.label(color: AppColors.muted)),
        Text(fmtDinero(n), style: AppTheme.stat(size: 18, color: AppColors.gold)),
      ]);

  List<Widget> _rescates() {
    final List<League> l = m.promotorasQueSeRescatan;
    if (l.isEmpty) {
      return [
        OctaCard(
          child: EmptyNote(
              icono: Icons.stadium,
              texto: m.estasEn(Camino.promotora)
                  ? 'Ya tienes una promotora que sacar adelante.'
                  : 'No hay ninguna promotora cerrada. Cuando una caiga, su nombre se podrá comprar aquí.'),
        ),
      ];
    }
    return [
      for (final x in l)
        PanelCard(
          key: Key('rescate-${x.acronym}'),
          etiqueta: x.name,
          icono: Icons.stadium,
          acento: AppColors.warning,
          extra: traducir('Cerrada'),
          children: [
            Tx('El nombre, lo que debía y quien quiera volver.', style: AppTheme.body(size: 13, color: AppColors.text)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _cifra('Cuesta', precioDelRescate(x.prestige))),
              const SizedBox(width: 14),
              Expanded(child: _cifra('Debe', deudaDelRescate(x.prestige))),
            ]),
            const SizedBox(height: 10),
            GhostButton(
              key: Key('rescatar-${x.acronym}'),
              label: 'Levantar la persiana',
              icon: Icons.key,
              onPressed: m.money < precioDelRescate(x.prestige)
                  ? null
                  : () => _empieza(
                      x.name,
                      'Compras el nombre por \$${cifraCorta(precioDelRescate(x.prestige))} y heredas \$${cifraCorta(deudaDelRescate(x.prestige))} de deudas.',
                      'COMPRARLA',
                      () => m.estasEn(Camino.promotora),
                      () => m.rescatarPromotora(x)),
            ),
          ],
        ),
    ];
  }
}
