// Medio año en las montañas: mientras dura no estás en tu gimnasio, ni con tu
// gente, ni con tu equipo, y nada de lo de aquí te puede pasar allí. Entrenas en
// otro sitio de verdad ([kEscuelaDeLasMontanas], con su maestro y su gente) y al
// volver te espera lo tuyo, con lo que haya cambiado sin ti.
//
// Aquí, qué se deja y cómo se vuelve. Lo que pasa allí se lee en
// lib/historias_de_las_montanas.dart. Va en Consecuencias.fuera y se guarda.
// (test/fuera_de_casa_test.dart)
import 'dart:math';

import 'catalogo.dart';
import 'cercanos.dart';
import 'consecuencias.dart';
import 'fighter.dart';
import 'gym.dart';
import 'historias.dart';
import 'manager.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'gimnasios_de_la_partida.dart';

/// Trabajos que no te dejan irte.
const List<String> kPagosDeTusNoches = ['Tu otro trabajo', 'Clases de la noche'];

/// Medio año, en avances de dos días.
const int kMedioAno = 90;

class FueraDeCasa {
  /// Hasta qué avance, y desde cuál.
  int hasta;
  final int desde;

  /// Lo que dejaste: gimnasio (y desde qué mes estabas), gente y preparador.
  final String gimnasio, personal;
  final int gimnasioDesde;
  final List<int> gente;

  /// Quien se quedó esperándote, por su número.
  final int quien;

  /// Cuándo cabe la siguiente decisión, y las que ya han salido.
  int siguiente;
  final Set<String> contadas;

  FueraDeCasa({
    required this.hasta,
    required this.desde,
    required this.gimnasio,
    required this.personal,
    required this.gimnasioDesde,
    required this.gente,
    required this.quien,
    required this.siguiente,
    Set<String>? contadas,
  }) : contadas = contadas ?? {};

  Map<String, dynamic> toJson() => {
        'n': [hasta, desde, gimnasioDesde, quien, siguiente],
        'g': [gimnasio, personal],
        'gente': gente,
        'c': [...contadas],
      };

  static FueraDeCasa? fromJson(Object? r) {
    if (r is! Map || r['n'] is! List || r['g'] is! List) return null;
    final List<int> n = [for (final x in r['n'] as List) if (x is num) x.toInt()];
    final List<String> g = [...(r['g'] as List).whereType<String>()];
    if (n.length != 5 || g.length != 2) return null;
    List<Object?> lista(String k) => r[k] is List ? r[k] as List : const [];
    return FueraDeCasa(
      hasta: n[0],
      desde: n[1],
      gimnasioDesde: n[2],
      quien: n[3],
      siguiente: n[4],
      gimnasio: g[0],
      personal: g[1],
      gente: [for (final x in lista('gente')) if (x is num) x.toInt()],
      contadas: {...lista('c').whereType<String>()},
    );
  }
}

extension LejosDeCasa on Manager {
  FueraDeCasa? get fuera => peleasTu ? consecuencias.fuera : null;

  /// Los meses que te quedan entrenando en las montañas (0: estás en casa).
  int get mesesLejos {
    final FueraDeCasa? x = fuera;
    return x == null ? 0 : max(1, ((x.hasta - currentAbsWeek) / 15).ceil());
  }

  /// Unos días en otro sitio: allí, en un campamento fuera o de sparring.
  bool get estasFuera => fuera != null || campamentoFuera != null || deSparring != null || (parado?.lejos ?? false);

  /// Si puedes irte sin dejar nada a medias.
  bool get puedesIrteLejos =>
      fuera == null &&
      !vivesEnOtroPais &&
      playerGym == null &&
      currentGym != null &&
      segundaVida == null &&
      scheduledFight == null &&
      injuredWeeks == 0 &&
      parado == null &&
      !casa.estan.any((c) => c.cosas.contains('enCasa')) &&
      !consecuencias.pagos.any((p) => kPagosDeTusNoches.contains(p.concepto)) &&
      currentLeague != null &&
      fightsLeftOnContract > 0 &&
      currentOffer == null &&
      currentLeagueOffer == null &&
      pendingSponsorOffer == null &&
      vida.bebeEnCamino == 0 &&
      reality == null &&
      nacional == null &&
      !enGrandPrix &&
      !isInKots &&
      tecnicos.oferta == null &&
      tecnicos.acabo == null &&
      !sinEntrenador &&
      !historias.abiertas.any((h) => h.tipo.ocupaTusNoches);

  void irteLejos(int quien) {
    final Gym antes = currentGym!;
    consecuencias.fuera = FueraDeCasa(
      hasta: currentAbsWeek + kMedioAno,
      desde: currentAbsWeek,
      gimnasio: antes.clave,
      personal: [for (final s in personal) s.clave].join(','),
      gimnasioDesde: mesDeHoy - mesesEnElGimnasio,
      gente: [for (final f in equipo) idDe(f)],
      quien: quien,
      siguiente: currentAbsWeek + 4,
    );
    // Tu equipo se queda, y ese tiempo no cobra: allí te lleva el maestro.
    currentStaff = availableStaff.first;
    irseA(kEscuelaDeLasMontanas, conTuEntrenador: false);
    _todoEspera(currentAbsWeek + kMedioAno);
    addSocialNews('${currentFighter.name} desaparece: se va medio año a entrenar a las montañas.');
  }

  /// Tres meses más allí.
  void quedarteMas(int avances) {
    final FueraDeCasa x = consecuencias.fuera!;
    x.hasta += avances;
    for (final h in historias.abiertas) {
      if (h.tipo == TipoDeHistoria.lejos) h.toca = x.hasta;
    }
    _todoEspera(x.hasta);
  }

  /// Lo que tenías a medias aquí sigue cuando vuelvas.
  void _todoEspera(int hasta) {
    enfriarLasOfertas(hasta - currentAbsWeek);
    for (final h in historias.abiertas) {
      if (h.tipo != TipoDeHistoria.lejos && h.toca < hasta + 6) h.toca = hasta + 6 + azarDeHistorias.nextInt(20);
    }
  }

  /// Vuelves a tu gimnasio con los tuyos. Si ha pasado bastante, alguien se
  /// habrá ido y habrá llegado otro: los devuelve («quien se fue>quien llegó»).
  String volverACasa() {
    final FueraDeCasa? x = consecuencias.fuera;
    if (x == null) return '';
    consecuencias.fuera = null;
    if (isRetired) return '';
    final Gym? suyo = gimnasioGuardado(x.gimnasio, null) ?? gymPorClave(x.gimnasio);
    final List<String> gente = [
      for (final id in x.gente)
        if (persona(id) case final Fighter f when delMundo(f.name) != null && !noVuelve(f)) f.name,
    ];
    String seFue = '';
    if (currentAbsWeek - x.desde >= kMedioAno ~/ 2 && gente.length > 1) {
      seFue = gente.removeAt(azarDeHistorias.nextInt(gente.length));
    }
    if (suyo == null || !sePuedeEntrenarEn(suyo)) {
      irseA(availableGyms.firstWhere((g) => g.minReputation == 0 && sePuedeEntrenarEn(g)), con: gente, conTuEntrenador: false);
    } else {
      irseA(suyo, con: gente, conTuEntrenador: false);
      consecuencias.gimnasioDesde = x.gimnasioDesde;
    }
    companeros.remove(seFue);
    olvidarSparrings();
    for (final String clave in x.personal.split(',')) {
      final GymStaff suyo = personalGuardado(clave, null);
      if (!noVolveria(suyo.name)) contratarPersonal(suyo);
    }
    final String llega = companeros.where((n) => !gente.contains(n)).firstOrNull ?? '';
    return seFue.isEmpty ? '' : '$seFue>$llega';
  }

  /// Cada mes que pasas allí, los tuyos están un poco más lejos. Menos si bajas
  /// a llamar.
  void mesLejosDeLosTuyos() {
    final bool llamas = consecuencias.fuera?.contadas.contains('llamas') ?? false;
    for (final c in casa.estan) {
      if (c.papel != Papel.pareja) c.acercar(llamas ? -1 : -2);
    }
    if (vida.conPareja) vida.tension = (vida.tension + (llamas ? 1 : 5)).clamp(0, 100);
  }
}
