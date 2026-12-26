// Lo que quiere la gente de tu entorno y lo que hace por conseguirlo: se cambia
// de gimnasio, busca una promotora mayor, ayuda a los pequeños, coge un trabajo
// o te vuelve a nombrar. La meta y su fuerza, en lib/caracter.dart; aquí, lo que
// pasa de verdad en la partida y lo que tú llegas a saber.
//
//   · Nadie anuncia lo que quiere si es de callárselo: se descubre cuando lo
//     hace, cuando se abre contigo o por lo que decidís juntos.
//   · Lo hace o no según su carácter: la meta empuja, no obliga.
//   · Una cosa cada tres meses como mucho, para que se note.
//
// Las decisiones que salen de aquí, en lib/historias_de_metas.dart. Sin interfaz
// (test/metas_de_la_gente_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'consecuencias.dart';
import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'realismo_config.dart';
import 'traduccion/traducir.dart';
import 'tu_gente.dart';
import 'vivir_del_deporte.dart';
import 'world_sim.dart';

/// Meses entre una cosa y la siguiente.
const int kMesesEntreMetas = 3;

/// Lo que quiere alguien, contado por ti.
const Map<Meta, String> kLoQueQuiere = {
  Meta.serCampeon: 'Quiere un cinturón',
  Meta.ganarDinero: 'Quiere ganar dinero, y pronto',
  Meta.reconocimiento: 'Quiere que se hable de él',
  Meta.superarAUnRival: 'Tiene una cuenta pendiente',
  Meta.representarASuPais: 'Quiere pelear por su país',
  Meta.gimnasioDePrestigio: 'Quiere entrenar en un sitio mayor',
  Meta.buenEntrenador: 'Busca a alguien que le enseñe',
  Meta.carreraLarga: 'Quiere durar muchos años',
  Meta.saltoInternacional: 'Quiere pelear fuera',
  Meta.gimnasioPropio: 'Quiere abrir su propio gimnasio',
  Meta.ayudarAOtros: 'Quiere sacar adelante a los pequeños',
  Meta.estabilidad: 'Quiere un sueldo todos los meses',
  Meta.demostrar: 'Quiere callar a alguien',
  Meta.unRecord: 'Quiere un récord',
  Meta.legado: 'Quiere que se acuerden de él',
  Meta.ultimaOportunidad: 'Quiere una última oportunidad',
  Meta.recuperarLaConfianza: 'Quiere volver a creer en sí mismo',
};

extension MetasDeLaGente on Manager {
  /// Si sabes lo que quiere [id]: no es de callárselo y ya tenéis trato, o se
  /// fía de ti.
  bool sabesLoQueQuiere(int id) {
    if (!opciones.realismo.activo(Sistema.relaciones)) return false;
    final int confia = relacion(id, tuId).confianza;
    return metaQueSeCalla(metaDe(id), personalidad(id)) ? confia >= 62 : confia >= 50;
  }

  /// Lo que se ve de quien entrena contigo: cómo es y qué quiere. Null si aún
  /// no le conoces.
  String? loQueSeVeDe(Fighter f) {
    final int id = f.id;
    if (id <= 0 || !opciones.realismo.activo(Sistema.relaciones)) return null;
    final Personalidad p = personalidad(id);
    final l = [for (final r in kComoEsAlguien.keys) if ((p[r] - 50).abs() >= 14) r]
      ..sort((a, b) => (p[b] - 50).abs().compareTo((p[a] - 50).abs()));
    final partes = [
      if (l.isNotEmpty) traducir(p[l.first] > 50 ? kComoEsAlguien[l.first]!.$1 : kComoEsAlguien[l.first]!.$2),
      if (sabesLoQueQuiere(id)) traducir(kLoQueQuiere[metaDe(id)]!),
    ];
    return partes.isEmpty ? null : partes.join(' · ');
  }

  /// Quién puede moverse por su cuenta: ni tú, ni los tuyos con contrato
  /// contigo, ni quien tiene una pelea o una historia a medias.
  bool _vaPorLibre(Fighter f) =>
      f.name != currentFighter.name &&
      !rivalesFirmados.contains(f.name) &&
      f.name != currentOffer?.opponent.name &&
      f.name != ahijado &&
      !esTuHijo(f.name) &&
      !peleaHablada(f.name) &&
      !tieneAlgoContigo(f.name) &&
      !historias.abiertas.any((h) => h.quien == f.id) &&
      delMundo(f.name) != null;

  /// El mes de lo que quiere cada uno: alguno da el paso.
  void mesDeLasMetas(Random r) {
    if (!opciones.realismo.activo(Sistema.relaciones)) return;
    if (mesDeHoy - (consecuencias.huellas['metas']?.$1 ?? -99) < kMesesEntreMetas || r.nextInt(100) >= 45) return;
    final gente = [
      for (final id in tuCirculo)
        if (persona(id) case final Fighter f when _vaPorLibre(f)) f,
    ]..shuffle(r);
    for (final f in gente) {
      // La meta empuja según lo que le tira; el carácter decide si se atreve.
      final Personalidad p = personalidad(f.id);
      final double atreve = 0.35 * p.factor(Rasgo.ambicion, 0.4) * p.factor(Rasgo.impulsividad, 0.3);
      if (r.nextDouble() >= atreve) continue;
      if (daElPaso(f, metaDe(f.id), r)) {
        dejarHuella('metas');
        return;
      }
    }
  }

  /// [f] hace algo por su meta [m]. False si hoy no puede.
  bool daElPaso(Fighter f, Meta m, Random r) {
    final bool contigo = companeros.contains(f.name) && !entrenando && playerGym == null && opciones.realismo.activo(Sistema.companeros);
    switch (m) {
      case Meta.gimnasioDePrestigio || Meta.buenEntrenador:
        final Gym? aqui = currentGym;
        // Un leal aguanta más en el sitio de siempre.
        if (!contigo || aqui == null || equipo.length < 3 || personalidad(f.id)[Rasgo.lealtad] >= 68) return false;
        final mejores = [for (final g in gimnasiosAbiertos) if (g.tier.index > aqui.tier.index) g]
          ..sort((a, b) => a.tier.index.compareTo(b.tier.index));
        if (mejores.isEmpty) return false;
        final Gym va = mejores.first;
        seVaDelGimnasio(f, 48);
        recordar(TipoDeHecho.gimnasio, quien: [f], importancia: 2, datos: {'g': va.clave});
        if (!viveDeOtroDeporte) alBuzon(f.name, 'Me voy a ${va.name}. No es por vosotros: aquí ya no aprendo.', tipo: 'gente');
        return true;

      case Meta.saltoInternacional || Meta.ganarDinero || Meta.reconocimiento:
        final League? va = _mejorSitioPara(f, porDinero: m == Meta.ganarDinero);
        if (va == null) return false;
        final String de = _ligaDeEl(f)?.name ?? '';
        ficharPorOtraLiga(f, va);
        // Sus fichajes en la jaula no le llegan a quien vive de otra cosa.
        if (viveDeOtroDeporte) return true;
        alBuzon(
            f.name,
            m == Meta.ganarDinero
                ? 'Dejo $de. ${va.name} paga más, y esto dura lo que dura.'
                : 'Dejo $de y firmo con ${va.name}. Llevaba años queriéndolo.',
            tipo: 'gente');
        return true;

      case Meta.ayudarAOtros || Meta.legado:
        if (!contigo) return false;
        final chicos = [for (final x in equipo) if (x.name != f.name && x.age <= 23 && x.mediaGeneral < x.potentialCap) x];
        if (chicos.isEmpty) return false;
        final Fighter c = chicos[r.nextInt(chicos.length)];
        c
          ..striking = min(c.potentialCap, c.striking + 1)
          ..grappling = min(c.potentialCap, c.grappling + 1);
        recordar(TipoDeHecho.ayuda, quien: [f, c], importancia: 1);
        alBuzon('Tu gimnasio', '${f.name} se queda por las tardes con ${c.name}. No cobra nada, y se nota en los dos.', tipo: 'gente');
        return true;

      case Meta.estabilidad:
        if (!contigo || equipo.length < 3 || (_ligaDeEl(f)?.prestige ?? 99) >= 48) return false;
        quedaDeBaja(f, 6);
        alBuzon(f.name, 'He cogido un turno en un almacén. Medio año sin aparecer por allí, hasta que pague lo que debo.', tipo: 'gente');
        return true;

      case Meta.superarAUnRival || Meta.demostrar:
        if (!rivals.contains(f.name) || !peleasTu || calorCon(f.name) >= 60) return false;
        calentar(f.name, 12);
        recordar(TipoDeHecho.provocacion, quien: [f, tuId], importancia: 2);
        alBuzon('Prensa', '${f.name} te ha vuelto a nombrar en una entrevista. Nadie le había preguntado por ti.', tipo: 'gente');
        return true;

      case Meta.serCampeon || Meta.unRecord:
        // Le toca pelear por el cinturón: la pelea se pelea de verdad.
        final int ahora = mesDeHoy;
        bool descansado(Fighter x) => x.history.isEmpty || x.history.first.ano * 12 + x.history.first.mes - 1 < ahora - 1;
        if (f.rank < 1 || f.rank > 3 || (peleasTu && f.weightClass == currentFighter.weightClass) || !descansado(f)) return false;
        final Fighter? c = mundo.where((x) => x.rank == 0 && x.weightClass == f.weightClass && x.leagueTag == f.leagueTag).firstOrNull;
        if (c == null || !_vaPorLibre(c) || !descansado(c) || !disputarElCinturon(f)) return false;
        alBuzon(f.name, f.rank == 0 ? 'Lo tengo. Está aquí, encima de la mesa de la cocina.' : 'No ha podido ser. Hoy no me llames. Mañana volveré a pedirlo.',
            tipo: 'gente');
        return true;

      case Meta.gimnasioPropio:
        if (!contigo || f.age < 32 || equipo.length < 3) return false;
        seVaDelGimnasio(f, 60);
        alBuzon(f.name, 'He alquilado un local. Tiene goteras y es mío. Pásate cuando quieras, pero a entrenar ya no vuelvo.', tipo: 'gente');
        return true;

      case Meta.carreraLarga:
        if (!contigo || f.chin >= 95) return false;
        f.chin += 1;
        alBuzon('Tu gimnasio', '${f.name} ha dejado los asaltos duros. Dice que quiere seguir viniendo a los cuarenta, y ya se le nota mejor.', tipo: 'gente');
        return true;

      case Meta.representarASuPais:
        if (!contigo || equipo.length < 3 || f.grappling >= f.potentialCap) return false;
        f.grappling += 1;
        quedaDeBaja(f, 1);
        alBuzon(f.name, 'Me han llamado para entrenar un mes con la selección. No pagan nada y voy corriendo.', tipo: 'gente');
        return true;

      case Meta.recuperarLaConfianza:
        if (!contigo || !peleasTu || f.morale >= 80) return false;
        f.morale = min(100, f.morale + 15);
        recordar(TipoDeHecho.ayuda, quien: [tuId, f], importancia: 2);
        alBuzon(f.name, 'Gracias por quedarte ayer después de cerrar. Necesitaba ganarle un asalto a alguien, aunque te dejaras un poco.', tipo: 'gente');
        return true;

      case Meta.ultimaOportunidad:
        final League? hoy = _ligaDeEl(f);
        if (hoy == null || f.age < 34 || f.rank == 0 || f.leagueTag == 'UFA') return false;
        final bajan = [
          for (final x in availableLeagues)
            if (ligaActiva(x) && !const {'IMAF', 'DWC'}.contains(x.acronym) && x.prestige < hoy.prestige && x.prestige >= hoy.prestige - 30 &&
                objetivosMundo.containsKey('${x.acronym}|${f.weightClass}'))
              x,
        ]..sort((a, b) => b.prestige.compareTo(a.prestige));
        if (bajan.isEmpty) return false;
        ficharPorOtraLiga(f, bajan.first);
        if (!viveDeOtroDeporte) alBuzon(f.name, 'He firmado con ${bajan.first.name}. Es más pequeña y me da igual: quiero acabar peleando, no esperando.', tipo: 'gente');
        return true;
    }
  }

  League? _ligaDeEl(Fighter f) => availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull;

  /// Dónde le ficharían hoy: más arriba (o mejor pagado), con el récord y el
  /// nivel que piden, y donde hay gente de su peso. Con [aunqueNoSuba], quien ya
  /// está arriba también puede irse a otra de las grandes.
  League? _mejorSitioPara(Fighter f, {bool porDinero = false, bool aunqueNoSuba = false}) {
    final League? hoy = _ligaDeEl(f);
    if (hoy == null || f.rank == 0 || f.age > 34) return null;
    final Map<String, double> niveles = nivelesMundo;
    final l = [
      for (final x in availableLeagues)
        if (ligaActiva(x) &&
            !const {'IMAF', 'DWC', 'UFA'}.contains(x.acronym) &&
            x.acronym != hoy.acronym &&
            (x.prestige > hoy.prestige || (aunqueNoSuba && hoy.prestige >= 75 && x.prestige >= 60)) &&
            x.prestige <= hoy.prestige + 28 &&
            (!porDinero || x.basePurse > hoy.basePurse) &&
            objetivosMundo.containsKey('${x.acronym}|${f.weightClass}') &&
            recordParaFichar(f, x) &&
            nivelDe(f) >= (niveles['${x.acronym}|${f.weightClass}'] ?? niveles[x.acronym] ?? 70) - 3)
          x,
    ]..sort((a, b) => porDinero ? b.basePurse.compareTo(a.basePurse) : b.prestige.compareTo(a.prestige));
    return l.firstOrNull;
  }

  /// Si [f] tendría hoy adónde irse.
  bool tieneOfertasDeFuera(Fighter f) => dondeLeFicharian(f) != null;
  League? dondeLeFicharian(Fighter f) => _mejorSitioPara(f) ?? _mejorSitioPara(f, aunqueNoSuba: true);
}
