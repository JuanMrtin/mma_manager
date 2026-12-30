// Los más grandes de la historia de cada deporte y los salones de la fama que
// existen de verdad, con el sitio en el que te deja tu carrera. Los datos están
// en lib/historicos.dart. (test/historicos_test.dart)
import 'dart:math';

import 'package:flutter/material.dart';

import 'disciplinas.dart';
import 'historia_de_la_partida.dart';
import 'historicos.dart';
import 'honores.dart';
import 'legado.dart';
import 'manager.dart';
import 'memoria.dart';
import 'name_overrides.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'vitrina_screen.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/tx.dart';

/// Desde qué nota una carrera entra en la conversación.
const int kNotaParaLaHistoria = 65;

/// El puesto en el que te deja una nota de 0 a 100 en una lista de [cuantos];
/// [cuantos] + 1, justo detrás del último; null, todavía fuera. Arriba cuesta
/// mucho más subir un puesto que abajo.
int? puestoEnLaHistoria(int nota, int cuantos) {
  if (nota < kNotaParaLaHistoria) return null;
  final double f = min(1.0, (nota - kNotaParaLaHistoria) / (99 - kNotaParaLaHistoria));
  return cuantos + 1 - (f * f * cuantos).round();
}

/// Lo que dice tu carrera en [d] (null, la jaula), de 0 a 100. Cuenta solo lo
/// de ese deporte: un cinturón de boxeo no te sube en la historia de la jaula.
int notaParaLaHistoria(Manager m, Deporte? d) {
  if (m.entrenador != null) return 0;
  if (d != null) return m.votosEnElSalon(d);
  m.ponerAlDiaLaVitrina();
  final f = m.currentFighter;
  final g = loGanado(m.vitrina.de(m.idDe(f)).where((p) => p.disciplina == 'mma'), f.history, sobreCampeones: m.campeonesALosQueGano(f).length);
  final int nota = enEscala(g.puntos);
  // Sin haber mandado nunca arriba del todo no se entra en esa lista.
  return g.mundiales == 0 ? min(nota, kNotaParaLaHistoria - 1) : nota;
}

/// Si ya tienes tu sitio en el salón de [d].
bool enElSalonDeVerdad(Manager m, Deporte? d) => d == null ? m.eternos.esta(m.tuId, 'UFA') : m.tieneHonor('salon.${d.name}');

class HistoricosScreen extends StatefulWidget {
  final Manager manager;

  /// Con qué deporte se abre; null, la jaula.
  final Deporte? deporte;
  const HistoricosScreen({super.key, required this.manager, this.deporte});

  @override
  State<HistoricosScreen> createState() => _HistoricosScreenState();
}

class _HistoricosScreenState extends State<HistoricosScreen> {
  static final List<Deporte?> _todos = kMejoresDeSiempre.keys.toList();
  late Deporte? _d = kMejoresDeSiempre.containsKey(widget.deporte) ? widget.deporte : null;
  Manager get m => widget.manager;

  String _nombre(Deporte? d) => d == null ? 'MMA' : disciplina(d).nombre;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            CabeceraDeHistoria('Los más grandes', 'La historia de verdad de cada deporte', Escena.historia, _d ?? 'historia'),
            Expanded(
              child: ListaPorPartes(
                clave: PageStorageKey('historicos_${_d?.name}'),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SelectorDeOpcion<int>(
                      key: const Key('historicos_deporte'),
                      etiqueta: 'Deporte',
                      icono: Icons.public,
                      valor: _todos.indexOf(_d),
                      opciones: [for (int i = 0; i < _todos.length; i++) i],
                      titulo: (i) => _nombre(_todos[i]),
                      alElegir: (i) => setState(() => _d = _todos[i]),
                    ),
                  ),
                  _ranking(),
                  _salon(),
                ],
              ),
            ),
          ]),
        ),
      );

  Widget _ranking() {
    final List<Leyenda> l = kMejoresDeSiempre[_d]!;
    final int nota = notaParaLaHistoria(m, _d);
    final int? tuyo = puestoEnLaHistoria(nota, l.length);
    final List<Widget> filas = [
      for (int i = 0; i < l.length; i++) _fila(NameOverrides.de(l[i].nombre), _cuenta(l[i]), l[i].nota),
    ];
    if (tuyo != null) filas.insert(tuyo - 1, _fila(m.currentFighter.name, 'Con lo que llevas: $nota de 100', '', tu: true));
    return PanelCard(
      etiqueta: 'Los mejores de siempre',
      icono: Icons.format_list_numbered,
      acento: AppColors.gold,
      children: [
        for (int i = 0; i < filas.length; i++)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 30, child: Text('${i + 1}', style: AppTheme.stat(size: 17, color: i < 3 ? AppColors.gold : AppColors.muted))),
            Expanded(child: filas[i]),
          ]),
        if (tuyo == null && m.entrenador == null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Tx('Tu carrera aquí vale $nota de 100. Para entrar en la conversación hacen falta $kNotaParaLaHistoria.', style: AppTheme.body(size: 12.5, color: AppColors.muted, height: 1.35)),
          ),
      ],
    );
  }

  /// El país y lo que se puede contar de él.
  String _cuenta(Leyenda y) => [
        traducir(y.pais),
        if (y.oros == 1) traducir('1 oro olímpico') else if (y.oros > 1) traducir('${y.oros} oros olímpicos'),
        if (y.mundiales == 1) traducir('1 título mundial') else if (y.mundiales > 1) traducir('${y.mundiales} títulos mundiales'),
      ].join(' · ');

  Widget _fila(String nombre, String debajo, String nota, {bool tu = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nombre, style: AppTheme.body(size: 14.5, color: tu ? AppColors.gold : AppColors.text, weight: FontWeight.w700)),
          Tx(debajo, style: AppTheme.body(size: 12, color: AppColors.silver)),
          if (nota.isNotEmpty) Tx(nota, style: AppTheme.body(size: 12, color: AppColors.muted, height: 1.3)),
        ]),
      );

  Widget _salon() {
    final SalonReal? s = kSalonesDeVerdad[_d];
    if (s == null) {
      return const OctaCard(child: EmptyNote(icono: Icons.account_balance, texto: 'Este deporte no tiene un salón de la fama oficial: aquí solo van sus leyendas.'));
    }
    final bool tu = m.entrenador == null && enElSalonDeVerdad(m, _d);
    return PanelCard(
      etiqueta: 'Salón de la fama',
      icono: Icons.account_balance,
      children: [
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Tx(s.nombre, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700))),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (tu) _placa(m.currentFighter.name, AppColors.gold),
          for (final n in s.miembros) _placa(NameOverrides.de(n), AppColors.silver),
        ]),
      ],
    );
  }

  Widget _placa(String nombre, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: ShapeDecoration(shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: c.withValues(alpha: 0.5)))),
        child: Text(nombre, style: AppTheme.body(size: 12.5, color: c, weight: FontWeight.w600)),
      );
}
