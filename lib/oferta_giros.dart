// Lo que se tuerce o se endereza mientras alguien de tu equipo se piensa si se
// va: suben la oferta, sale en las noticias, te llama alguien de su casa,
// aparece un vídeo viejo... Como mucho dos por historia, y solo los que
// encajan con lo que pasa. (lib/oferta_al_tecnico.dart lleva las reglas.)
import 'dart:math';

import 'fighter.dart';
import 'manager.dart';
import 'memoria.dart';
import 'oferta_al_tecnico.dart';
import 'oferta_frases.dart';
import 'tecnicos_de_la_partida.dart';

/// Los giros que caben en una historia.
const int kGiros = 2;

class _Giro {
  final String clave;
  final String texto;

  /// Lo que empuja: arriba, a quedarse.
  final double palabras;
  final void Function()? y;
  const _Giro(this.clave, this.texto, this.palabras, [this.y]);
}

extension GirosDeLaOferta on Manager {
  /// Cada avance con algo en el aire. Devuelve lo que ha pasado, o null.
  String? quizaUnGiro(OfertaAlTecnico o, Random r) {
    if (o.giros.length >= kGiros || r.nextInt(100) >= 15) return null;
    final List<_Giro> l = _girosPosibles(o, r);
    if (l.isEmpty) return null;
    return _pasa(o, l[r.nextInt(l.length)]);
  }

  /// Para los tests: todos los que podrían pasar ahora.
  List<String> girosQueCaben(OfertaAlTecnico o) => [for (final g in _girosPosibles(o, Random(1))) g.clave];

  String _pasa(OfertaAlTecnico o, _Giro g) {
    o
      ..giros.add(g.clave)
      ..palabras += g.palabras
      ..dicho.add((0, g.texto));
    if (o.fase == Fase.sobreLaMesa) o.visto = false;
    momento(g.texto);
    g.y?.call();
    return g.texto;
  }

  List<_Giro> _girosPosibles(OfertaAlTecnico o, Random r) {
    final String n = o.quien;
    final bool fuera = o.destino == Destino.otroGimnasio;
    final bool deVerdad = fuera && !o.farol;
    final List<Fighter> gente = equipo;
    final String colega = gente.isEmpty ? '' : gente[r.nextInt(gente.length)].name;
    final List<String> resto = [for (final (x, _) in cuerpoTecnico) if (x != n) x];
    final String peleador = nombreDeId(o.peleador);
    final int meses = estadoDe(n).meses;
    void sube(double x) => o.ofrecen = redondeaOferta(o.ofrecen * x);

    return [
      if (deVerdad && o.trato.plus > o.antes.plus)
        _Giro('suben', 'Los otros se han enterado de lo tuyo y han subido la oferta.', -0.1, () => sube(1.2)),
      if (deVerdad) _Giro('dos', 'Se ha metido otro gimnasio más. Ahora son dos los que quieren a $n.', -0.15, () => sube(1.1)),
      if (!o.porOtros)
        _Giro('prensa', 'Lo de $n ha salido en las noticias. Ya lo sabe todo el mundo.', -0.1,
            () => noticia('$n podría dejar a $tuNombreDeSiempre')),
      if (o.fachada != null)
        _Giro('llamada', 'Te llama alguien de la familia de $n: «No es lo que te ha contado.»', 0, () {
          o
            ..fachada = null
            ..dicho.add((0, loQueLePasa(o.motivo)));
        }),
      if (colega.isNotEmpty) ...[
        _Giro('pide', '$colega le ha pedido a $n, delante de todos, que se quede.', 0.3),
        _Giro('anima', '$colega le ha dicho a $n que se vaya, que aquí nadie le va a dar las gracias.', -0.25),
      ],
      if (peleador.isNotEmpty) _Giro('foto', 'Circula una foto de $n con $peleador. Se dan la mano.', -0.3),
      if (o.motivo != Motivo.familia && r.nextInt(3) == 0)
        _Giro('hospital', 'Han llamado a $n del hospital. Es su padre.', 0, () => pendingEvent ??= _elHospital(n)),
      if (meses >= 12)
        _Giro('video', '$n ha encontrado el vídeo de vuestro primer entrenamiento. Lo ha visto entero, dos veces.', 0.35),
      if (meses >= 24) _Giro('guantes', '$n ha sacado de un cajón los guantes de vuestra primera victoria.', 0.3),
      if (o.farol && !o.comprobado)
        _Giro('nota', 'Alguien ha dejado una nota en tu taquilla: «A $n no le ha llamado nadie.»', 0, () => o.comprobado = true),
      if (resto.isNotEmpty)
        _Giro('tambien', '${resto.first} pregunta si para cobrar más hay que amenazar con irse.', 0,
            () => cambiarLealtad(resto.first, -4)),
      _Giro('crio', 'Una cría del gimnasio le ha preguntado a $n si es verdad que se va. No ha sabido qué decirle.', 0.25),
      if (o.gancho == Gancho.unMillonario)
        _Giro('coche', 'Un coche con los cristales negros ha venido a buscar a $n. Lo ha visto todo el gimnasio.', -0.3),
      _Giro('borrado', '$n te ha escrito a las cuatro de la mañana. Cuando lo abres, ya lo ha borrado.', 0),
      if (fuera) _Giro('pizarra', '$n ha escrito dos nombres en la pizarra: el tuyo y otro. Luego ha borrado el otro.', 0.2),
      if (o.destino == Destino.viajar || o.destino == Destino.conLosSuyos)
        _Giro('billete', 'Hay un billete encima de la mesa de $n. Solo de ida.', -0.3),
      if (o.gancho == Gancho.unViejoConocido)
        _Giro('viejo', 'Te escribe quien se quiere llevar a $n: «No es nada personal.»', -0.15),
      if (o.destino == Destino.television)
        _Giro('antena', '$n ha salido cinco minutos en antena. Lo ha hecho muy bien, y eso es lo malo.', -0.25),
      if (o.destino == Destino.conSuPupilo)
        _Giro('nerviosa', 'Has visto entrenar a ese pupilo. $n no exageraba.', -0.1),
      if (o.destino == Destino.suLocal) _Giro('casero', 'El casero ha pedido a $n el doble por el local.', 0.4),
      if (o.motivo == Motivo.choque || o.motivo == Motivo.celos)
        _Giro('grito', '$n ha tenido otra discusión en el vestuario. Esta vez se ha oído desde la calle.', -0.3),
      if (o.motivo == Motivo.miedo) _Giro('susto', '$n ha parado tu sparring por un golpe que no era nada.', -0.15),
      if (loQueSuenas > 0.6) _Giro('bufanda', 'En la última velada han coreado el nombre de $n. Se ha puesto de espaldas para que no le vieran.', 0.2),
    ];
  }

  /// El día más largo de los suyos. No es para ganar puntos.
  RandomEvent _elHospital(String n) => RandomEvent(
        'El padre de $n',
        'Está en urgencias. $n ha salido corriendo sin la chaqueta.\nEl hospital está a cuarenta minutos.',
        'Ir al hospital',
        'Escribirle y dejarle espacio',
        (m) {
          m.fatigue = (m.fatigue + 5).clamp(0.0, 100.0);
          m.cambiarLealtad(n, 12);
          m.tecnicos.oferta?.palabras += 0.4;
          return 'Pasáis la noche en dos sillas de plástico, sin hablar de peleas. A las seis dicen que ya está mejor.';
        },
        (m) {
          m.cambiarLealtad(n, 2);
          return 'Contesta al día siguiente: «Ya está mejor. Gracias por preguntar.»';
        },
      );

  /// Con una pelea por medio mientras se lo piensa, la noche cuenta.
  void laNocheCuenta({required bool gano}) {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.giros.contains('noche')) return;
    if (o.fase != Fase.sobreLaMesa && o.fase != Fase.pensando) return;
    o
      ..giros.add('noche')
      ..palabras += gano ? 0.45 : -0.3
      ..dicho.add((
        0,
        gano
            ? 'Ganáis. En la jaula, entre el ruido, ${o.quien} te abraza un segundo más de lo normal.'
            : 'Perdéis. ${o.quien} te quita los guantes sin decir una palabra.'
      ));
    if (o.espera) o.toca = min(o.toca, currentAbsWeek + 3);
  }
}
