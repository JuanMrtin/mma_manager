/// Lo que comparten las pantallas del online: nombres, avisos y errores.
library;

import 'package:flutter/material.dart';

import '../../fight_engine.dart';
import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';

const List<String> kNombreDeDivision = [
  'Amateur',
  'Regional',
  'Nacional',
  'Continental',
  'Mundial',
  'Élite',
  'Leyenda',
];

const List<String> kNombreDeAtributo = [
  'Golpeo',
  'Lucha',
  'Sumisión',
  'Defensa de derribo',
  'Pegada',
  'Cardio',
  'Mandíbula',
  'Inteligencia',
];

String nombreDelEstilo(EstiloOnline e) => switch (e) {
  EstiloOnline.completo => 'Completo',
  EstiloOnline.striker => 'Boxeador',
  EstiloOnline.kickboxer => 'Kickboxer',
  EstiloOnline.wrestler => 'Luchador',
  EstiloOnline.grappler => 'Grappler',
  EstiloOnline.bjj => 'Jiu-jitsu',
};

String nombreDeTactica(Tactic t) => switch (t) {
  Tactic.balanced => 'Equilibrado',
  Tactic.seekKnockout => 'Buscar el KO',
  Tactic.takedownHeavy => 'Derribar',
  Tactic.keepDistance => 'Mantener la distancia',
};

/// Lo que se le dice al jugador ante cada código de error.
String textoDelError(Object e) => switch (e is ErrorOnline ? e.codigo : '') {
  'sin_conexion' => 'Sin conexión. Revisa internet y vuelve a probar.',
  'nombre_repetido' => 'Ese nombre ya está cogido.',
  'nombre_no_valido' => 'Ese nombre no vale. Usa de 3 a 20 letras o números.',
  'reparto_invalido' => 'El reparto de puntos no vale.',
  'sin_monedas' => 'No te llegan los puntos de entrenamiento.',
  'tope_de_division' => 'No tienes ninguna mejora desbloqueada ahora mismo.',
  'tope_de_atributo' => 'Ese atributo ya está al máximo.',
  'ya_cambiado' => 'Ya has cambiado de estilo esta temporada.',
  'fuera_de_plazo' => 'Se ha acabado el tiempo para elegir.',
  'pelea_acabada' => 'La pelea ya ha terminado.',
  'sin_temporada' => 'No hay temporada abierta ahora mismo.',
  'titulo_no_ganado' => 'Ese título todavía no lo has ganado.',
  'color_bloqueado' => 'Ese color se abre en una división más alta.',
  'codigo_no_existe' => 'Ese código no existe.',
  'eres_tu' => 'Ese es tu propio código.',
  'pelea_pendiente' => 'Tienes una pelea a medias. Pulsa «Buscar pelea» para acabarla.',
  'mision_sin_acabar' => 'Todavía no has acabado esa misión.',
  'ya_cobrada' => 'Ya habías cobrado esa misión.',
  'mision_no_disponible' => 'Esa misión ya no está.',
  'ya_tienes_gimnasio' => 'Ya estás en un gimnasio.',
  'gimnasio_lleno' => 'Ese gimnasio está lleno.',
  'gimnasio_no_existe' => 'Ese gimnasio ya no existe.',
  'no_eres_el_lider' => 'Eso solo lo puede hacer el líder.',
  'ya_hay_guerra' => 'Ya hay una guerra en marcha.',
  'sin_guerra' => 'No hay ninguna guerra en marcha.',
  'ya_atacado' => 'A ese rival ya le has atacado.',
  'sin_ataques' => 'Ya has usado tus dos ataques.',
  'no_estas_alineado' => 'No estás en esta guerra.',
  'tamano_no_valido' => 'La guerra es de 10, 20 o 30.',
  'no_es_tu_pelea' => 'Esa pelea no es tuya.',
  _ => 'Algo ha fallado. Vuelve a probar.',
};

/// El aviso de un fallo, abajo y breve.
void avisarError(BuildContext context, Object e) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Tx(textoDelError(e), style: AppTheme.body(size: 14))));
}

/// Un diálogo de sí o no.
Future<bool> preguntar(
  BuildContext context,
  String titulo,
  String detalle, {
  required String si,
  String no = 'Cancelar',
  bool peligro = false,
}) async {
  final bool? r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Tx(titulo, style: AppTheme.display(size: 20)),
      content: Tx(detalle, style: AppTheme.body(size: 14)),
      actions: [
        BotonesDeDialogo(
          si: si,
          no: no,
          peligro: peligro,
          alSi: () => Navigator.pop(c, true),
          alNo: () => Navigator.pop(c, false),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// El marco de una pantalla del online: barra con título y el contenido en una
/// lista, con la acción principal fija abajo.
class MarcoOnline extends StatelessWidget {
  const MarcoOnline({
    super.key,
    required this.titulo,
    required this.hijos,
    this.abajo,
    this.atras = true,
    this.noche = false,
    this.piel,
  });

  final String titulo;
  final List<Widget> hijos;
  final Widget? abajo;
  final bool atras;

  /// El pabellón de noche detrás, para los momentos grandes; [piel] tiñe su luz.
  final bool noche;
  final Color? piel;

  @override
  Widget build(BuildContext context) {
    final Widget pantalla = Scaffold(
      backgroundColor: noche ? Colors.transparent : AppColors.bg,
      appBar: AppBar(
        backgroundColor: noche ? Colors.transparent : null,
        automaticallyImplyLeading: atras,
        title: Tx(titulo, style: AppTheme.display(size: 20)),
      ),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(AppSpace.lg), children: hijos),
      ),
      bottomNavigationBar: abajo == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, 8, AppSpace.lg, AppSpace.md),
                child: abajo,
              ),
            ),
    );
    return noche ? FondoMarca(noche: true, piel: piel, child: pantalla) : pantalla;
  }
}
