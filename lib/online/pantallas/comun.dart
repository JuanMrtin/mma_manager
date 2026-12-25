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
  'Amateur', 'Regional', 'Nacional', 'Continental', 'Mundial', 'Élite', 'Leyenda',
];

const List<String> kNombreDeAtributo = [
  'Golpeo', 'Lucha', 'Sumisión', 'Defensa de derribo', 'Pegada', 'Cardio', 'Mandíbula', 'Inteligencia',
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
      'tope_de_division' => 'Has llegado al tope de tu división. Sube para seguir mejorando.',
      'tope_de_atributo' => 'Ese atributo ya está al máximo.',
      'ya_cambiado' => 'Ya has cambiado de estilo esta temporada.',
      'fuera_de_plazo' => 'Se ha acabado el tiempo para elegir.',
      'pelea_acabada' => 'La pelea ya ha terminado.',
      'sin_temporada' => 'No hay temporada abierta ahora mismo.',
      _ => 'Algo ha fallado. Vuelve a probar.',
    };

/// El aviso de un fallo, abajo y breve.
void avisarError(BuildContext context, Object e) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Tx(textoDelError(e), style: AppTheme.body(size: 14))));
}

/// Un diálogo de sí o no.
Future<bool> preguntar(BuildContext context, String titulo, String detalle,
    {required String si, String no = 'Cancelar', bool peligro = false}) async {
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
  const MarcoOnline(
      {super.key,
      required this.titulo,
      required this.hijos,
      this.abajo,
      this.atras = true,
      this.noche = false,
      this.piel});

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
