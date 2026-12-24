// La última pelea, en pantalla: anunciarla (contra quién, dónde y quién va
// contigo) y, cuando acaba, decidir en la jaula. Las reglas, en
// lib/ultima_pelea.dart.
import 'package:flutter/material.dart';

import 'cercanos.dart';
import 'manager.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'ultima_pelea.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/tx.dart';

String _porque(PorQueEl p) => switch (p) {
      PorQueEl.teGano => 'Te ganó y nunca hubo otra.',
      PorQueEl.enemigo => 'Os tenéis ganas desde hace años.',
      PorQueEl.elMejor => 'El más alto que te pueden poner.',
      PorQueEl.elJoven => 'Viene de abajo y lo quiere todo.',
    };

class AnunciarLaUltimaScreen extends StatefulWidget {
  final Manager manager;
  const AnunciarLaUltimaScreen({super.key, required this.manager});

  @override
  State<AnunciarLaUltimaScreen> createState() => _AnunciarLaUltimaScreenState();
}

class _AnunciarLaUltimaScreenState extends State<AnunciarLaUltimaScreen> {
  Manager get m => widget.manager;

  // Se miran una vez: recorren tu historial y el ranking.
  late final List<RivalDeLaUltima> _rivales = m.rivalesDeLaUltima;
  late final List<CiudadDeLaUltima> _ciudades = m.ciudadesDeLaUltima;
  late final List<Acompanante> _gente = m.quienTeAcompana;
  int _rival = 0, _ciudad = 0, _quien = 0;

  Widget _opciones(String etiqueta, IconData icono, int cuantas, int elegida, ValueChanged<int> alElegir,
          (String, String, String?) Function(int) de) =>
      PanelCard(
        etiqueta: etiqueta,
        icono: icono,
        children: [
          for (int i = 0; i < cuantas; i++)
            () {
              final (String titulo, String detalle, String? nota) = de(i);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TarjetaDeOpcion(
                  key: Key('ultima_${icono.codePoint}_$i'),
                  icono: icono,
                  titulo: titulo,
                  detalle: detalle,
                  nota: nota,
                  elegida: elegida == i,
                  alElegir: () => setState(() => alElegir(i)),
                ),
              );
            }(),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final f = m.currentFighter;
    return Scaffold(
      appBar: AppBar(title: const Tx('Tu última pelea')),
      body: ListaPorPartes(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        children: [
          Tx('${f.wins}-${f.losses}-${f.draws}, ${f.age} años. Una noche más y se acabó.',
              style: AppTheme.body(size: 14, color: AppColors.silver, height: 1.4)),
          const SizedBox(height: 12),
          _opciones('CONTRA QUIÉN', Icons.sports_mma, _rivales.length, _rival, (i) => _rival = i, (i) {
            final r = _rivales[i];
            return (r.el.name, _porque(r.porque), '${r.el.wins}-${r.el.losses}  ·  OVR ${r.el.mediaGeneral}');
          }),
          _opciones('DÓNDE', Icons.location_on, _ciudades.length, _ciudad, (i) => _ciudad = i,
              (i) => (_ciudades[i].sede.nombre, _ciudades[i].porque, 'Bolsa: ${fmtDinero(m.bolsaDeLaUltima(_ciudades[i]))}')),
          _opciones('QUIÉN VA CONTIGO', Icons.groups, _gente.length, _quien, (i) => _quien = i,
              (i) => (_gente[i].nombre, _gente[i].porque, null)),
          Tx('Tu esquina de siempre también va. La pelea será en tres meses.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted, height: 1.35)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: CtaButton(
            key: const Key('anunciarLaUltima'),
            label: 'Anunciarla',
            icon: Icons.campaign,
            onPressed: _rivales.isEmpty
                ? null
                : () {
                    m.anunciarLaUltima(_rivales[_rival].el, _ciudades[_ciudad], _gente[_quien]);
                    sfx(Sfx.success);
                    Haptics.exito();
                    Navigator.of(context).pop(true);
                  },
          ),
        ),
      ),
    );
  }
}

/// La jaula, cuando acaba. No se sale sin decidir.
class DespuesDeLaUltimaScreen extends StatelessWidget {
  final Manager manager;
  const DespuesDeLaUltimaScreen({super.key, required this.manager});

  @override
  Widget build(BuildContext context) {
    final m = manager;
    final UltimaPelea u = m.ultimaPelea!;
    final int oferta = m.ofertaPorUnaMas;
    final Cercano? promesa = m.aQuienSeLoPrometiste;
    void acaba(VoidCallback que) {
      que();
      Navigator.of(context).pop();
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: FondoMarca(
          noche: true,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TituloMarca(u.gano ? 'La has ganado' : 'Se acabó', size: 34),
                  const SizedBox(height: 14),
                  OctaCard(
                    foto: u.gano ? Escena.celebra : null,
                    fotoClave: m.currentFighter.name,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(
                          u.gano
                              ? 'El pabellón está de pie. Dijiste que era la última y te acercan el micrófono.'
                              : 'Nadie se ha ido. Aplauden igual que si hubieras ganado, y te acercan el micrófono.',
                          style: AppTheme.body(size: 15, height: 1.45)),
                      if (promesa != null) ...[
                        const SizedBox(height: 10),
                        Tx('${promesa.nombre} te mira desde la primera fila. Se lo prometiste.',
                            style: AppTheme.body(size: 14, color: AppColors.gold, height: 1.4)),
                      ],
                      if (oferta > 0) ...[
                        const SizedBox(height: 10),
                        Tx('El de la promotora te dice una cifra al oído: ${fmtDinero(oferta)}. «Una más».',
                            style: AppTheme.body(size: 14, color: AppColors.silver, height: 1.4)),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 14),
                  CtaButton(
                    key: const Key('ultimaCumplir'),
                    label: 'Dejar las guantillas en la lona',
                    onPressed: () => acaba(m.cumplirYRetirarte),
                  ),
                  const SizedBox(height: 10),
                  if (oferta > 0) ...[
                    CtaButton(key: const Key('ultimaUnaMas'), label: 'Una más', onPressed: () => acaba(m.unaMas)),
                    const SizedBox(height: 10),
                  ],
                  CtaButton(
                      key: const Key('ultimaSeguir'),
                      label: 'Decir que no te retiras',
                      onPressed: () => acaba(m.seguirComoSiNada)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
