// Los reportajes en la app Prensa: la fila de la sección «A fondo» y la página
// que se lee, con una foto por trozo. Lo que cuentan, en lib/reportajes.dart.
import 'package:flutter/material.dart';

import '../manager.dart';
import '../memoria.dart';
import '../reportajes.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../vitrina_screen.dart' show fechaDe;
import '../widgets/anim.dart';
import '../widgets/imagenes_apps.dart';
import '../widgets/tx.dart';
import 'estilo_apps.dart';

Escena escenaDeReportaje(TipoDeReportaje t) => switch (t) {
      TipoDeReportaje.reinado => Escena.celebra,
      TipoDeReportaje.rivalidad => Escena.careo,
      TipoDeReportaje.gimnasio || TipoDeReportaje.escuela => Escena.entreno,
      TipoDeReportaje.epoca || TipoDeReportaje.promotora => Escena.pabellon,
      TipoDeReportaje.adios || TipoDeReportaje.dondeEstan => Escena.historia,
      TipoDeReportaje.entrevista => Escena.prensa,
    };

String claseDeReportaje(TipoDeReportaje t) => switch (t) {
      TipoDeReportaje.reinado => 'Un reinado',
      TipoDeReportaje.rivalidad => 'Una rivalidad',
      TipoDeReportaje.gimnasio => 'Un gimnasio',
      TipoDeReportaje.escuela => 'Un maestro',
      TipoDeReportaje.epoca => 'Una época',
      TipoDeReportaje.promotora => 'Lo que cerró',
      TipoDeReportaje.adios => 'Un adiós',
      TipoDeReportaje.dondeEstan => 'Los de entonces',
      TipoDeReportaje.entrevista => 'Entrevista',
    };

TextStyle _titulo(double t) =>
    AppTheme.body(size: t, color: NewsColors.texto, weight: FontWeight.w800, height: 1.2).copyWith(fontStyle: FontStyle.normal);

/// Un reportaje en la lista: foto ancha, de qué va y el título.
class FilaReportaje extends StatelessWidget {
  final Manager m;
  final Reportaje r;
  final VoidCallback onTap;
  const FilaReportaje(this.m, this.r, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final forma = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: MarcaAlApoyar(
        forma: RoundedRectangleBorder(borderRadius: forma),
        child: InkWell(
          borderRadius: forma,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(color: NewsColors.tarjeta, borderRadius: forma),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: SizedBox(height: 118, child: FotoDeEscena(escenaDeReportaje(r.tipo), r.huella, color: AppColors.gold)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Tx(claseDeReportaje(r.tipo), style: AppTheme.label(size: 11, color: AppColors.gold))),
                    if (!r.leido) Container(width: 8, height: 8, decoration: const BoxDecoration(color: NewsColors.directo, shape: BoxShape.circle)),
                  ]),
                  const SizedBox(height: 4),
                  Tx(m.tituloDe(r), style: _titulo(18)),
                  const SizedBox(height: 4),
                  Tx(m.pieDe(r), style: AppTheme.body(size: 13, color: NewsColors.secundario)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class PaginaReportaje extends StatelessWidget {
  final Manager m;
  final Reportaje r;
  const PaginaReportaje(this.m, this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    final trozos = m.trozosDe(r);
    final caras = [for (final id in {r.a, r.b}) if (id > 0 && m.nombreDeId(id).isNotEmpty) id];
    return Scaffold(
      backgroundColor: NewsColors.fondo,
      appBar: AppBar(
        backgroundColor: NewsColors.fondo,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Tx('A fondo', style: AppTheme.display(size: 18, color: AppColors.gold, spacing: 1)),
      ),
      body: ListView(
        key: const Key('paginaReportaje'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(height: 190, child: FotoDeEscena(escenaDeReportaje(r.tipo), r.huella, color: AppColors.gold)),
          ),
          const SizedBox(height: 14),
          Tx(claseDeReportaje(r.tipo), style: AppTheme.label(size: 12, color: AppColors.gold)),
          const SizedBox(height: 4),
          Tx(m.tituloDe(r), style: _titulo(25)),
          const SizedBox(height: 8),
          Tx(m.pieDe(r), style: AppTheme.body(size: 15, color: NewsColors.secundario, height: 1.4)),
          const SizedBox(height: 12),
          Row(children: [
            for (final id in caras)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: CaraDePersona(m.nombreDeId(id), tam: 44, color: AppColors.gold, peleador: true),
              ),
            Expanded(
              child: Text('${fechaDe(r.cuando)}  ·  ${2 + trozos.length} ${traducir('min de lectura')}',
                  style: AppTheme.body(size: 12, color: NewsColors.secundario)),
            ),
          ]),
          for (final t in trozos) ...[
            const SizedBox(height: 22),
            Row(children: [
              Container(width: 4, height: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(child: Tx(t.titulo, style: _titulo(18))),
            ]),
            const SizedBox(height: 8),
            for (final s in t.lineas) _linea(s),
          ],
        ],
      ),
    );
  }

  Widget _linea(String s) {
    if (!s.startsWith('«')) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Tx(s, style: AppTheme.body(size: 15.5, color: NewsColors.texto, height: 1.5)),
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
      decoration: const BoxDecoration(border: Border(left: BorderSide(color: AppColors.gold, width: 3))),
      child: Tx(s,
          style: AppTheme.body(size: 17, color: NewsColors.texto, height: 1.4, weight: FontWeight.w600).copyWith(fontStyle: FontStyle.italic)),
    );
  }
}
