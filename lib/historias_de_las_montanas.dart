// Lo que pasa mientras estás en las montañas (lib/fuera_de_casa.dart): otra
// gente, otro maestro y los tuyos lejos. Cada una sale una vez, y en medio año
// caben cinco o seis de las ocho.
//
// Una frase por línea. (test/fuera_de_casa_test.dart)
part of 'historias_escenas.dart';

/// Lo que se lee un día cualquiera allí, y lo que deja.
const List<(String, int, int)> _kDiasEnLasMontanas = [
  ('Agua del río a las cinco de la mañana. No te acostumbras.', -3, 1),
  ('Cuatro horas de lucha y una de subir piedras.', 7, 0),
  ('Cenas pan, carne y sopa. Repites tres veces.', -5, 2),
  ('Nadie habla tu idioma. En el tatami no hace falta.', 3, 2),
  ('Un niño de doce años te derriba. Su abuelo aplaude.', 4, -2),
  ('Hoy no se ve el pueblo por la niebla. Se entrena igual.', 5, 0),
  ('Lavas la ropa a mano. Tarda dos días en secarse.', 0, -1),
  ('Por la noche se oyen los perros y nada más.', -4, 1),
  ('Las orejas ya no te duelen. Mala señal, dice uno.', 4, 1),
  ('Té, brasas y una historia que no entiendes. Te ríes con todos.', -3, 3),
];

extension EscenasDeLasMontanas on Manager {
  /// Un día allí, en una línea.
  String unDiaEnLasMontanas() {
    final (String t, int fat, int mor) = _kDiasEnLasMontanas[azarDeHistorias.nextInt(_kDiasEnLasMontanas.length)];
    fatigue = (fatigue + fat).clamp(0.0, 100.0);
    currentFighter.morale = (currentFighter.morale + mor).clamp(0, 100);
    return t;
  }

  /// La decisión que toca allí, si toca.
  void avanceEnLasMontanas() {
    final FueraDeCasa? x = fuera;
    if (x == null || currentAbsWeek < x.siguiente || injuredWeeks > 0) return;
    final int van = currentAbsWeek - x.desde, quedan = x.hasta - currentAbsWeek;
    final Cercano? c = cercano(x.quien);
    final bool hayC = c != null && c.esta;
    final bool nieva = month >= 11 || month <= 3;
    final String? t = entrenadorPrincipal?.nombre;
    final List<String> caben = [
      if (van < 20) 'primera',
      if (van >= 10 && t != null) 'maestro',
      if (van >= 6 && equipo.isNotEmpty) 'barro',
      if (van >= 10 && hayC && quedan > 25) 'cobertura',
      if (van >= 14 && nieva) 'nieve',
      if (van >= 20 && t != null) 'boda',
      if (van >= 30 && quedan > 14 && hayC) 'recado',
      if (van >= 20 && equipo.length > 1) 'cuchillo',
      if (quedan <= 16 && t != null) 'quedarte',
    ]..removeWhere(x.contadas.contains);
    if (caben.isEmpty) return;
    final String cual = caben.contains('primera')
        ? 'primera'
        : caben.contains('quedarte')
            ? 'quedarte'
            : caben[azarDeHistorias.nextInt(caben.length)];
    pendingEvent = escenaDeLasMontanas(cual, c);
  }

  RandomEvent escenaDeLasMontanas(String cual, Cercano? c) {
    final FueraDeCasa x = fuera!;
    final String t = entrenadorPrincipal?.nombre ?? '';
    final Fighter? otro = equipo.isEmpty ? null : equipo[x.contadas.length % equipo.length];
    final String el = otro?.name ?? '';
    // Hasta que eliges no cuenta: si se cierra el juego, vuelve a salir.
    RandomEvent una(String titulo, String texto, String a, String b, String Function() siA, String Function() siB) {
      String hecha(String Function() f) {
        x
          ..contadas.add(cual)
          ..siguiente = currentAbsWeek + 11 + azarDeHistorias.nextInt(8);
        return f();
      }

      return RandomEvent(titulo, texto, a, b, (_) => hecha(siA), (_) => hecha(siB));
    }

    void conElla(int cerca, int tension) {
      c?.acercar(cerca);
      if (vida.conPareja) vida.tension = (vida.tension + tension).clamp(0, 100);
    }

    return switch (cual) {
      'primera' => una(
          'Catorce camas y una estufa',
          'Dormís todos en la misma sala. A las cuatro suena una campana y nadie protesta.\nFuera están a bajo cero.',
          'Levantarte con la campana',
          'Guardar fuerzas la primera semana',
          () {
            asi(Rasgo.disciplina, 5);
            return 'Cuando sales, ya están corriendo. Uno te tira unos guantes de lana.\n${_deja(this, fatiga: 12, cardio: 1, disciplina: 2)}';
          },
          () {
            asi(Rasgo.prudencia, 4);
            return 'Nadie te dice nada. Tu plato llega el último.\n${_deja(this, moral: -6, fatiga: -8)}';
          },
        ),
      'maestro' => una(
          'Tres semanas sin dar un golpe',
          '$t solo te deja caminar, agarrar y caer.\nLos demás ya hacen asaltos.',
          'Confiar en él',
          'Pedirle un asalto hoy',
          () {
            asi(Rasgo.paciencia, 6);
            return 'A la cuarta semana te derriban y no te caes. No sabes ni cómo.\n${_deja(this, lucha: 1, moral: 3, disciplina: 1)}';
          },
          () {
            asi(Rasgo.ego, 4);
            return 'Te lo da. Dura cuarenta segundos y los pasas mirando el techo.\n${_deja(this, moral: -5, iq: 1)}';
          },
        ),
      'barro' => una(
          'De cara al barro',
          '$el te ha hundido la cara en el suelo delante de todos.\nEspera de pie a que te levantes.',
          'Levantarte y pedir otra',
          'Preguntarle cómo lo hace',
          () {
            asi(Rasgo.perseverancia, 6);
            return 'Otra. Y otra. A la novena te da la mano para subir.\n${_deja(this, fatiga: 12, disciplina: 2, moral: 2)}';
          },
          () {
            asi(Rasgo.humildad, 5);
            recordar(TipoDeHecho.respeto, quien: [if (otro != null) otro, tuId], importancia: 2);
            return 'Te lo enseña con las manos, porque no habláis lo mismo.\n${_deja(this, lucha: 1, iq: 1)}';
          },
        ),
      'cobertura' => una(
          'Una raya de cobertura',
          'A una hora de camino, en lo alto, el teléfono pilla señal. Tienes nueve mensajes de ${c!.nombre}.\n'
              'Los domingos son el único día de descanso.',
          'Subir a llamar todos los domingos',
          'Guardar el teléfono en la maleta',
          () {
            x.contadas.add('llamas');
            conElla(12, -12);
            return 'Se corta cada dos minutos. Os da igual.\n${_deja(this, moral: 7, fatiga: 6, ritmo: -8, meses: 4, porque: 'Los domingos, a buscar señal')}';
          },
          () {
            conElla(-12, 12);
            asi(Rasgo.ambicion, 5);
            return 'Dejas de mirar la hora. Empiezas a mirar el cielo.\n${_deja(this, ritmo: 10, meses: 4, porque: 'Sin teléfono')}';
          },
        ),
      'nieve' => una(
          'Tres metros de nieve',
          'La carretera está cortada y queda comida para seis días.\nEl pueblo sale a abrir paso con palas.',
          'Coger una pala',
          'Quedarte entrenando',
          () {
            final bool mal = _suerte(18);
            if (mal) injuredWeeks = max(injuredWeeks, 5);
            asi(Rasgo.cooperacion, 6);
            return mal
                ? 'Abrís el paso al cuarto día. La espalda te dura hasta el quinto.\n${_deja(this, moral: 6, fatiga: 12)}'
                : 'Cuatro días cavando. Desde entonces te saludan por tu nombre.\n${_deja(this, moral: 9, fatiga: 14, cardio: 1)}';
          },
          () {
            asi(Rasgo.ego, 4);
            return 'Llega el camión. Hay sitio en la mesa, pero nadie se corre para hacértelo.\n${_deja(this, moral: -8, lucha: 1)}';
          },
        ),
      'boda' => una(
          'Una boda de tres días',
          'Se casa una sobrina de $t y va el valle entero.\nTe sientan en la mesa de la familia.',
          'Quedarte los tres días',
          'Saludar y volver a entrenar',
          () {
            asi(Rasgo.sociabilidad, 6);
            return 'Te sacan a bailar algo que no conoces. A la segunda noche ya lo conoces.\n${_deja(this, moral: 12, disciplina: -1)}';
          },
          () {
            asi(Rasgo.disciplina, 5);
            return 'Entrenas con la música de fondo. $t te ve por la ventana y levanta la mano.\n${_deja(this, moral: -3, disciplina: 2, fatiga: 6)}';
          },
        ),
      'cuchillo' => una(
          'La última ración',
          '$el lleva dos días sin cenar: le toca bajar de peso y pelea por mil dólares.\nEsta noche te pide la tuya para después del pesaje.',
          'Dársela',
          'Decirle que tú también entrenas',
          () {
            asi(Rasgo.generosidad, 6);
            recordar(TipoDeHecho.ayuda, quien: [tuId, if (otro != null) otro], importancia: 2);
            return 'Gana en noventa segundos. Vuelve con un cordero para todos.\n${_deja(this, moral: 9, fatiga: 5)}';
          },
          () {
            asi(Rasgo.competitividad, 4);
            return 'Asiente. Es lo que él te habría dicho a ti.\n${_deja(this, moral: -3, fatiga: -6, disciplina: 1)}';
          },
        ),
      'recado' => una(
          'Un recado escrito a mano',
          'Lo sube el del pan: a ${c!.nombre} le operan pasado mañana.\nPone que no es grave. Lo pone dos veces.',
          'Hacer la maleta y volver',
          'Quedarte hasta el final',
          () {
            conElla(26, -30);
            asi(Rasgo.lealtad, 8);
            for (final h in historias.abiertas.where((h) => h.tipo == TipoDeHistoria.lejos).toList()) {
              acabarHistoria(h, Desenlace.amistad);
            }
            dejarDeNotar(_kEnLasMontanas);
            final int hechos = currentAbsWeek - x.desde;
            volverACasa();
            final String g = currentGym?.name ?? '';
            return 'Nueve horas de autobús. Llegas cuando abre los ojos.\nVuelves a entrenar en $g, y las llamadas de la promotora también vuelven.\n'
                '${_deja(this, moral: 6, fatiga: 8, techo: hechos >= 45 ? 1 : 0, porque: 'Lo que dio tiempo a aprender en las montañas')}';
          },
          () {
            conElla(-24, 26);
            c.cosas.add('resentido');
            asi(Rasgo.ambicion, 8);
            return 'Contestas con otro recado. Tarda cuatro días en bajar. Salió bien.\n${_deja(this, moral: -9, disciplina: 1)}';
          },
        ),
      _ => una(
          '«Un año más y no te gana nadie»',
          '$t no repite las cosas, y esto te lo ha dicho dos veces.\nTu billete de vuelta es para dentro de unas semanas.',
          'Quedarte tres meses más',
          'Volver cuando tocaba',
          () {
            conElla(-14, 18);
            asi(Rasgo.ambicion, 6);
            quedarteMas(45);
            return 'Rompes el billete. ${c == null ? 'En casa' : c.nombre} se entera por carta.\n'
                '${_deja(this, moral: -3, lucha: 1, ritmo: 25, meses: 4, porque: _kEnLasMontanas)}';
          },
          () {
            conElla(5, -6);
            return '$t asiente y te regala una cuerda de saltar que tiene más años que tú.\n${_deja(this, moral: 6)}';
          },
        ),
    };
  }
}
