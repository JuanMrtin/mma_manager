// ============================================================================
// CATÁLOGO DE EVENTOS ALEATORIOS
//
// Antes esto era un `switch` de 33 casos dentro de manager.dart con dos
// problemas gordos:
//
//  1. **El jugador no veía nada.** La UI llamaba al handler y refrescaba. Si
//     el efecto era +2 de disciplina, no había forma de saber que había
//     pasado algo: parecía que el botón no hacía nada.
//  2. **Algunas opciones de verdad no hacían nada.** Media docena solo
//     cerraban el evento, y las que costaban dinero fallaban EN SILENCIO si
//     no llegabas: `if (m.money >= 3000) { ... }` sin rama else.
//
// Ahora cada opción devuelve el texto de lo que ha hecho, y ese texto lo
// construye el propio `_Efecto` a medida que aplica los cambios: es imposible
// que lo que se enseña se desvíe de lo que se ha aplicado. Ninguna rama puede
// quedarse vacía porque el tipo de retorno obliga a decir algo.
//
// Los eventos son builders que pueden devolver null cuando no encajan con el
// estado de la partida (uno de campeón sin cinturón, uno de deudas con la
// cuenta llena). El selector baraja y coge el primero que aplique, así que los
// eventos contextuales solo salen cuando tienen sentido.
// ============================================================================
import 'dart:math';
import 'manager.dart';
import 'eventos_texto.dart';

/// Devuelve null si el evento no encaja con la situación actual.
typedef EventBuilder = RandomEvent? Function(Manager m, Random rng);

// ============================================================================
// Aplicador de efectos: muta y narra a la vez.
// ============================================================================
class _Efecto {
  final Manager m;
  final List<String> _partes = [];
  _Efecto(this.m);

  _Efecto dinero(int n) {
    m.money += n;
    _partes.add(n >= 0 ? '+\$$n' : '-\$${-n}');
    return this;
  }

  _Efecto moral(int n) {
    m.currentFighter.morale = (m.currentFighter.morale + n).clamp(0, 100);
    _partes.add('${_s(n)} moral');
    return this;
  }

  _Efecto fatiga(int n) {
    m.fatigue = (m.fatigue + n).clamp(0.0, 100.0);
    _partes.add('${_s(n)} fatiga');
    return this;
  }

  _Efecto carisma(int n) {
    m.currentFighter.charisma = (m.currentFighter.charisma + n).clamp(0, 99);
    _partes.add('${_s(n)} carisma');
    return this;
  }

  _Efecto disciplina(int n) {
    m.currentFighter.discipline = (m.currentFighter.discipline + n).clamp(0, 99);
    _partes.add('${_s(n)} disciplina');
    return this;
  }

  _Efecto iq(int n) {
    m.currentFighter.fightIq = (m.currentFighter.fightIq + n).clamp(0, 99);
    _partes.add('${_s(n)} visión de pelea');
    return this;
  }

  _Efecto cardio(int n) {
    m.currentFighter.cardio = (m.currentFighter.cardio + n)
        .clamp(0, m.currentFighter.maxCardio);
    _partes.add('${_s(n)} cardio');
    return this;
  }

  _Efecto chin(int n) {
    m.currentFighter.chin =
        (m.currentFighter.chin + n).clamp(0, m.currentFighter.maxChin);
    _partes.add('${_s(n)} barbilla');
    return this;
  }

  _Efecto pegada(int n) {
    m.currentFighter.striking = (m.currentFighter.striking + n).clamp(0, 99);
    _partes.add('${_s(n)} striking');
    return this;
  }

  _Efecto lucha(int n) {
    m.currentFighter.grappling = (m.currentFighter.grappling + n).clamp(0, 99);
    _partes.add('${_s(n)} lucha');
    return this;
  }

  _Efecto sumisiones(int n) {
    m.currentFighter.submissions =
        (m.currentFighter.submissions + n).clamp(0, 99);
    _partes.add('${_s(n)} sumisiones');
    return this;
  }

  _Efecto potencia(int n) {
    m.currentFighter.power =
        (m.currentFighter.power + n).clamp(0, m.currentFighter.maxPower);
    _partes.add('${_s(n)} potencia');
    return this;
  }

  _Efecto defensaDerribo(int n) {
    m.currentFighter.takedownDefense =
        (m.currentFighter.takedownDefense + n).clamp(0, 99);
    _partes.add('${_s(n)} defensa de derribo');
    return this;
  }

  _Efecto reputacion(int n) {
    m.bonusReputation += n;
    _partes.add('${_s(n)} reputación');
    return this;
  }

  _Efecto seguidores(int n) {
    if (n >= 0) {
      m.currentFighter.gainFollowers(n);
    } else {
      m.currentFighter.socialMediaFollowers =
          (m.currentFighter.socialMediaFollowers + n).clamp(0, 1 << 30);
    }
    final String k = '${(n.abs() / 1000).round()}K';
    _partes.add(n >= 0 ? '+$k seguidores' : '-$k seguidores');
    return this;
  }

  _Efecto lesion(int semanas) {
    m.injuredWeeks = (m.injuredWeeks + semanas).clamp(0, 52);
    _partes.add('$semanas ${semanas == 1 ? "semana" : "semanas"} de baja');
    return this;
  }

  _Efecto propension(int n) {
    m.currentFighter.injuryProneness =
        (m.currentFighter.injuryProneness + n).clamp(0, 99);
    // injuryProneness es RESISTENCIA a lesionarse: más es mejor.
    _partes.add(n >= 0 ? '+$n resistencia a lesiones' : '$n resistencia a lesiones');
    return this;
  }

  /// Frase narrativa que no corresponde a ningún número.
  _Efecto nota(String t) {
    _partes.add(t);
    return this;
  }

  _Efecto noticia(String t) {
    m.addSocialNews(t);
    return this;
  }

  String get texto => _partes.isEmpty ? 'Sin consecuencias.' : _partes.join(' · ');

  static String _s(int n) => n >= 0 ? '+$n' : '$n';
}

_Efecto _e(Manager m) => _Efecto(m);

/// Atajo para el caso "cuesta dinero": si no llega, no se traga la elección en
/// silencio — se dice claramente y hay una consecuencia real (frustración).
String _sinFondos(Manager m, int coste, String queQuerias) {
  return _e(m)
      .moral(-5)
      .nota(notaEv('sinDinero',
          {'coste': '\$$coste', 'que': queQuerias}))
      .texto;
}

// ============================================================================
// EL CATÁLOGO
// ============================================================================

/// Envuelve un evento que solo tiene sentido con una pelea firmada.
///
/// Sin esto salían cosas como "llegar bien al sábado" o "cancelan tu pelea"
/// en mitad de un parón, con el panel diciendo "Esperando la llamada de los
/// promotores". Devolver null hace que el generador pruebe con otro evento.
///
/// OJO al ampliar la lista de frases: comparar "el camp" como subcadena casa
/// también con "el campeonato" y "el campamento", y acaba exigiendo pelea a
/// eventos genéricos que deben poder salir en un parón.
EventBuilder _soloConPelea(EventBuilder b) =>
    (m, rng) => m.scheduledFight == null ? null : b(m, rng);

final List<EventBuilder> kEventBuilders = <EventBuilder>[
  // ── Prensa, redes y fama ────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('polemicaRedes')[0],
        evento('polemicaRedes')[1],
        evento('polemicaRedes')[2],
        evento('polemicaRedes')[3],
        (m) => _e(m)
            .carisma(5)
            .seguidores(25000 + rng.nextInt(30) * 1000)
            .moral(-10)
            .noticia('${m.currentFighter.name} responde al fuego con fuego. El pique escala.')
            .texto,
        (m) => _e(m).disciplina(3).moral(3).nota(notaEv('polemicaRedes.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('podcast')[0],
        evento('podcast')[1],
        evento('podcast')[2],
        evento('podcast')[3],
        (m) => _e(m)
            .carisma(5)
            .seguidores(20000 + rng.nextInt(50) * 1000)
            .fatiga(4)
            .texto,
        (m) => _e(m).disciplina(2).iq(1).nota(notaEv('podcast.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('videoViral')[0],
        evento('videoViral')[1],
        evento('videoViral')[2],
        evento('videoViral')[3],
        (m) => _e(m)
            .seguidores(40000 + rng.nextInt(m.currentFighter.charisma + 1) * 1500)
            .carisma(2)
            .moral(8)
            .texto,
        (m) => _e(m)
            .seguidores(22000)
            .disciplina(2)
            .noticia('${m.currentFighter.name} se hace viral y no dice nada. Eso también habla.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('apodoMeme')[0],
        evento('apodoMeme')[1],
        evento('apodoMeme')[2],
        evento('apodoMeme')[3],
        (m) => _e(m)
            .dinero(2500 + rng.nextInt(8) * 500)
            .carisma(3)
            .seguidores(45000)
            .moral(-4)
            .nota(notaEv('apodoMeme.a'))
            .texto,
        (m) => _e(m).disciplina(3).seguidores(-8000).nota(notaEv('apodoMeme.b')).texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('provocacionRival')[0],
        evento('provocacionRival')[1],
        evento('provocacionRival')[2],
        evento('provocacionRival')[3],
        (m) => _e(m)
            .carisma(2)
            .moral(8)
            .seguidores(30000 + rng.nextInt(25) * 1000)
            .noticia('🔥 El pique entre ${m.currentFighter.name} y su rival está en todos los titulares.')
            .texto,
        (m) => _e(m).disciplina(3).iq(1).texto,
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('planFiltrado')[0],
        evento('planFiltrado')[1],
        evento('planFiltrado')[2],
        evento('planFiltrado')[3],
        (m) => _e(m)
            .iq(3)
            .fatiga(12)
            .moral(-6)
            .nota(notaEv('planFiltrado.a'))
            .texto,
        (m) => _e(m)
            .disciplina(2)
            .iq(-1)
            .nota(notaEv('planFiltrado.b'))
            .texto,
      )),

  (m, rng) => RandomEvent(
        evento('reportajeBarrio')[0],
        evento('reportajeBarrio')[1],
        evento('reportajeBarrio')[2],
        evento('reportajeBarrio')[3],
        (m) => _e(m)
            .carisma(4)
            .seguidores(35000)
            .moral(-8)
            .nota(notaEv('reportajeBarrio.a'))
            .texto,
        (m) => _e(m).carisma(1).disciplina(2).seguidores(8000).texto,
      ),

  (m, rng) => RandomEvent(
        evento('videoAntiguo')[0],
        evento('videoAntiguo')[1],
        evento('videoAntiguo')[2],
        evento('videoAntiguo')[3],
        (m) => _e(m)
            .carisma(2)
            .moral(-5)
            .reputacion(1)
            .noticia('${m.currentFighter.name} da la cara por un vídeo antiguo. Se le reconoce el gesto.')
            .texto,
        (m) => _e(m)
            .seguidores(-15000)
            .disciplina(2)
            .nota(notaEv('videoAntiguo.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('comentarEvento')[0],
        evento('comentarEvento')[1],
        evento('comentarEvento')[2],
        evento('comentarEvento')[3],
        (m) => _e(m)
            .dinero(1800)
            .carisma(3)
            .iq(2)
            .seguidores(12000)
            .nota(notaEv('comentarEvento.a'))
            .texto,
        (m) => _e(m).disciplina(2).fatiga(6).nota(notaEv('comentarEvento.b')).texto,
      ),

  // ── Dinero y negocios ───────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('anuncioSpot')[0],
        evento('anuncioSpot')[1],
        evento('anuncioSpot')[2],
        evento('anuncioSpot')[3],
        (m) => _e(m).dinero(5000).fatiga(8).carisma(1).texto,
        (m) => _e(m).moral(5).disciplina(2).texto,
      ),

  (m, rng) {
    final int cash = 1500 + rng.nextInt(4) * 500;
    return RandomEvent(
      evento('marcaLocal', {'cash': '\$$cash'})[0],
      evento('marcaLocal', {'cash': '\$$cash'})[1],
      evento('marcaLocal', {'cash': '\$$cash'})[2],
      evento('marcaLocal', {'cash': '\$$cash'})[3],
      (m) => _e(m).dinero(cash).carisma(1).texto,
      (m) => _e(m).disciplina(2).moral(2).texto,
    );
  },

  (m, rng) => RandomEvent(
        evento('clasesParticulares')[0],
        evento('clasesParticulares')[1],
        evento('clasesParticulares')[2],
        evento('clasesParticulares')[3],
        (m) => _e(m)
            .dinero(1200)
            .fatiga(10)
            .iq(1)
            .nota(notaEv('clasesParticulares.a'))
            .texto,
        (m) => _e(m).fatiga(-12).moral(6).texto,
      ),

  (m, rng) => RandomEvent(
        evento('clinicaMma')[0],
        evento('clinicaMma')[1],
        evento('clinicaMma')[2],
        evento('clinicaMma')[3],
        (m) {
          if (m.money < 8000) return _sinFondos(m, 8000, 'entrar en el negocio');
          return _e(m)
              .dinero(-8000)
              .carisma(3)
              .reputacion(4)
              .seguidores(25000)
              .noticia('💼 ${m.currentFighter.name} abre una clínica de MMA con un socio local.')
              .texto;
        },
        (m) => _e(m)
            .disciplina(1)
            .nota(notaEv('clinicaMma.b'))
            .texto,
      ),

  (m, rng) {
    final int deuda = 3000 + rng.nextInt(6) * 500;
    return RandomEvent(
      evento('cartaHacienda', {'deuda': '\$$deuda'})[0],
      evento('cartaHacienda', {'deuda': '\$$deuda'})[1],
      evento('cartaHacienda', {'deuda': '\$$deuda'})[2],
      evento('cartaHacienda', {'deuda': '\$$deuda'})[3],
      (m) => _e(m)
          .dinero(-deuda)
          .moral(-5)
          .disciplina(2)
          .nota(notaEv('cartaHacienda.a'))
          .texto,
      (m) => _e(m)
          .dinero(-(deuda * 1.4).round())
          .moral(-12)
          .nota(notaEv('cartaHacienda.b'))
          .texto,
    );
  },

  (m, rng) => RandomEvent(
        evento('companeroPideDinero')[0],
        evento('companeroPideDinero')[1],
        evento('companeroPideDinero')[2],
        evento('companeroPideDinero')[3],
        (m) {
          if (m.money < 800) return _sinFondos(m, 800, 'echarle un cable');
          return _e(m)
              .dinero(-800)
              .moral(8)
              .nota(notaEv('companeroPideDinero.a'))
              .texto;
        },
        (m) => _e(m).moral(-6).nota(notaEv('companeroPideDinero.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('robanCoche')[0],
        evento('robanCoche')[1],
        evento('robanCoche')[2],
        evento('robanCoche')[3],
        (m) {
          if (m.money < 2500) return _sinFondos(m, 2500, 'reponer el material');
          return _e(m).dinero(-2500).moral(-6).texto;
        },
        (m) => _e(m)
            .moral(-12)
            .disciplina(2)
            .nota(notaEv('robanCoche.b'))
            .texto,
      ),

  (m, rng) => (m.money < 60000)
      ? null
      : RandomEvent(
          evento('tentacionCoche')[0],
          evento('tentacionCoche')[1],
          evento('tentacionCoche')[2],
          evento('tentacionCoche')[3],
          (m) => _e(m)
              .dinero(-45000)
              .moral(20)
              .carisma(3)
              .seguidores(30000)
              .disciplina(-3)
              .nota(notaEv('tentacionCoche.a'))
              .texto,
          (m) => _e(m)
              .disciplina(4)
              .iq(1)
              .nota(notaEv('tentacionCoche.b'))
              .texto,
        ),

  (m, rng) => (m.money > 2000)
      ? null
      : RandomEvent(
          evento('prestamoTurbio')[0],
          evento('prestamoTurbio')[1],
          evento('prestamoTurbio')[2],
          evento('prestamoTurbio')[3],
          (m) => _e(m)
              .dinero(6000)
              .moral(-10)
              .disciplina(-3)
              .nota(notaEv('prestamoTurbio.a'))
              .texto,
          (m) => _e(m)
              .disciplina(4)
              .moral(-4)
              .nota(notaEv('prestamoTurbio.b'))
              .texto,
        ),

  // ── Entrenamiento y cuerpo ──────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('seminarioLegendario')[0],
        evento('seminarioLegendario')[1],
        evento('seminarioLegendario')[2],
        evento('seminarioLegendario')[3],
        (m) {
          if (m.money < 3000) return _sinFondos(m, 3000, 'la entrada');
          return _e(m).dinero(-3000).lucha(2).iq(3).texto;
        },
        (m) => _e(m)
            .disciplina(1)
            .nota(notaEv('seminarioLegendario.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('entrenoExtremo')[0],
        evento('entrenoExtremo')[1],
        evento('entrenoExtremo')[2],
        evento('entrenoExtremo')[3],
        (m) {
          if (rng.nextInt(100) < 62) {
            return _e(m).cardio(2).fatiga(30).moral(5).texto;
          }
          return _e(m)
              .lesion(2)
              .fatiga(40)
              .nota(notaEv('entrenoExtremo.b'))
              .texto;
        },
        (m) => _e(m).disciplina(-2).fatiga(-5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('sustoSparring')[0],
        evento('sustoSparring')[1],
        evento('sustoSparring')[2],
        evento('sustoSparring')[3],
        (m) => _e(m).fatiga(10).iq(1).texto,
        (m) {
          if (rng.nextBool()) {
            return _e(m)
                .lesion(2)
                .fatiga(20)
                .noticia('${m.currentFighter.name} sufre un percance en el sparring.')
                .texto;
          }
          return _e(m).chin(2).moral(5).fatiga(20).texto;
        },
      ),

  (m, rng) {
    final camps = ['Bangkok', 'Las Vegas', 'Ámsterdam', 'Tokio', 'São Paulo', 'Dagestán'];
    final ciudad = camps[rng.nextInt(camps.length)];
    return RandomEvent(
      evento('campEnCiudad', {'ciudad': ciudad})[0],
      evento('campEnCiudad', {'ciudad': ciudad})[1],
      evento('campEnCiudad', {'ciudad': ciudad})[2],
      evento('campEnCiudad', {'ciudad': ciudad})[3],
      (m) {
        if (m.money < 3000) return _sinFondos(m, 3000, 'el viaje');
        return _e(m)
            .dinero(-3000)
            .iq(4)
            .cardio(2)
            .disciplina(2)
            .seguidores(20000)
            .fatiga(15)
            .noticia('✈️ ${m.currentFighter.name} vuelve de $ciudad con el nivel cambiado.')
            .texto;
      },
      (m) => _e(m).moral(5).fatiga(-8).texto,
    );
  },

  (m, rng) => RandomEvent(
        evento('campAltura')[0],
        evento('campAltura')[1],
        evento('campAltura')[2],
        evento('campAltura')[3],
        (m) {
          if (m.money < 4000) return _sinFondos(m, 4000, 'el campamento');
          return _e(m).dinero(-4000).cardio(4).fatiga(25).moral(-5).texto;
        },
        (m) => _e(m).disciplina(1).fatiga(-5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('excampeonGuantes')[0],
        evento('excampeonGuantes')[1],
        evento('excampeonGuantes')[2],
        evento('excampeonGuantes')[3],
        (m) {
          if (rng.nextInt(100) < 75) {
            return _e(m)
                .iq(3)
                .pegada(1)
                .moral(6)
                .fatiga(12)
                .nota(notaEv('excampeonGuantes.a'))
                .texto;
          }
          return _e(m)
              .lesion(1)
              .iq(2)
              .fatiga(15)
              .nota(notaEv('excampeonGuantes.b'))
              .texto;
        },
        (m) => _e(m).disciplina(2).moral(-3).texto,
      ),

  (m, rng) => RandomEvent(
        evento('crossBoxeo')[0],
        evento('crossBoxeo')[1],
        evento('crossBoxeo')[2],
        evento('crossBoxeo')[3],
        (m) => _e(m).pegada(2).potencia(1).lucha(-1).fatiga(10).texto,
        (m) => _e(m).disciplina(2).iq(1).texto,
      ),

  (m, rng) => RandomEvent(
        evento('seleccionGrappling')[0],
        evento('seleccionGrappling')[1],
        evento('seleccionGrappling')[2],
        evento('seleccionGrappling')[3],
        (m) => _e(m)
            .lucha(2)
            .sumisiones(2)
            .fatiga(18)
            .reputacion(2)
            .noticia('${m.currentFighter.name} compite en el nacional de grappling.')
            .texto,
        (m) => _e(m).disciplina(2).fatiga(-5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('especialistaTdd')[0],
        evento('especialistaTdd')[1],
        evento('especialistaTdd')[2],
        evento('especialistaTdd')[3],
        (m) {
          if (m.money < 1500) return _sinFondos(m, 1500, 'las sesiones');
          return _e(m).dinero(-1500).defensaDerribo(3).fatiga(8).texto;
        },
        (m) => _e(m)
            .disciplina(1)
            .fatiga(-4)
            .nota(notaEv('especialistaTdd.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('fisioConfianza')[0],
        evento('fisioConfianza')[1],
        evento('fisioConfianza')[2],
        evento('fisioConfianza')[3],
        (m) {
          if (m.money < 2000) return _sinFondos(m, 2000, 'el ciclo');
          return _e(m).dinero(-2000).fatiga(-45).moral(10).propension(2).texto;
        },
        (m) => _e(m)
            .fatiga(5)
            .nota(notaEv('fisioConfianza.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('crioterapia')[0],
        evento('crioterapia')[1],
        evento('crioterapia')[2],
        evento('crioterapia')[3],
        (m) {
          if (m.money < 1200) return _sinFondos(m, 1200, 'el bono');
          return _e(m).dinero(-1200).fatiga(-25).propension(1).texto;
        },
        (m) => _e(m).fatiga(-10).moral(2).texto,
      ),

  (m, rng) => RandomEvent(
        evento('psicologo')[0],
        evento('psicologo')[1],
        evento('psicologo')[2],
        evento('psicologo')[3],
        (m) {
          if (m.money < 1500) return _sinFondos(m, 1500, 'el ciclo');
          return _e(m).dinero(-1500).moral(15).iq(2).disciplina(2).texto;
        },
        (m) => _e(m).moral(-3).nota(notaEv('psicologo.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('nutricionistaNuevo')[0],
        evento('nutricionistaNuevo')[1],
        evento('nutricionistaNuevo')[2],
        evento('nutricionistaNuevo')[3],
        (m) {
          if (m.money < 900) return _sinFondos(m, 900, 'el nutricionista');
          return _e(m).dinero(-900).cardio(2).fatiga(-10).texto;
        },
        (m) => _e(m)
            .fatiga(6)
            .nota(notaEv('nutricionistaNuevo.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('suplementosDudosos')[0],
        evento('suplementosDudosos')[1],
        evento('suplementosDudosos')[2],
        evento('suplementosDudosos')[3],
        (m) {
          if (rng.nextInt(100) < 30) {
            return _e(m)
                .lesion(4)
                .moral(-25)
                .reputacion(-6)
                .noticia('⚠️ ${m.currentFighter.name} da positivo por un suplemento contaminado. Suspensión.')
                .texto;
          }
          return _e(m).cardio(2).potencia(2).moral(-5).texto;
        },
        (m) => _e(m).disciplina(4).moral(3).texto,
      ),

  (m, rng) => RandomEvent(
        evento('gimnasioRoto')[0],
        evento('gimnasioRoto')[1],
        evento('gimnasioRoto')[2],
        evento('gimnasioRoto')[3],
        (m) {
          if (m.money < 1000) return _sinFondos(m, 1000, 'la reparación');
          return _e(m).dinero(-1000).moral(4).nota(notaEv('gimnasioRoto.a')).texto;
        },
        (m) => _e(m)
            .fatiga(10)
            .moral(-8)
            .nota(notaEv('gimnasioRoto.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('tormentaGym')[0],
        evento('tormentaGym')[1],
        evento('tormentaGym')[2],
        evento('tormentaGym')[3],
        (m) => _e(m).disciplina(3).fatiga(6).cardio(1).texto,
        (m) => _e(m).fatiga(-20).moral(8).disciplina(-1).texto,
      ),

  // ── Cuerpo, peso y salud ────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('intoxicacion')[0],
        evento('intoxicacion')[1],
        evento('intoxicacion')[2],
        evento('intoxicacion')[3],
        (m) {
          if (m.money < 1000) return _sinFondos(m, 1000, 'el hospital');
          return _e(m).dinero(-1000).fatiga(8).texto;
        },
        (m) => _e(m).moral(-20).fatiga(25).cardio(-1).texto,
      ),

  (m, rng) => RandomEvent(
        evento('accidenteCasa')[0],
        evento('accidenteCasa')[1],
        evento('accidenteCasa')[2],
        evento('accidenteCasa')[3],
        (m) => _e(m)
            .lesion(1)
            .propension(2)
            .nota(notaEv('accidenteCasa.a'))
            .texto,
        (m) {
          if (rng.nextInt(100) < 45) {
            return _e(m)
                .lesion(3)
                .propension(-3)
                .nota(notaEv('accidenteCasa.b'))
                .texto;
          }
          return _e(m).fatiga(15).nota(notaEv('accidenteCasa.c')).texto;
        },
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('viejaLesion')[0],
        evento('viejaLesion')[1],
        evento('viejaLesion')[2],
        evento('viejaLesion')[3],
        (m) {
          if (m.money < 2000) return _sinFondos(m, 2000, 'la revisión');
          return _e(m).dinero(-2000).propension(5).fatiga(-10).texto;
        },
        (m) {
          if (rng.nextInt(3) == 0) {
            return _e(m).lesion(3).fatiga(15).propension(-2).texto;
          }
          return _e(m).fatiga(15).nota(notaEv('viejaLesion.b')).texto;
        },
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('corteInfernal')[0],
        evento('corteInfernal')[1],
        evento('corteInfernal')[2],
        evento('corteInfernal')[3],
        (m) => _e(m)
            .cardio(-2)
            .fatiga(28)
            .moral(-8)
            .nota(notaEv('corteInfernal.a'))
            .texto,
        (m) => _e(m)
            .fatiga(12)
            .disciplina(3)
            .nota(notaEv('corteInfernal.b'))
            .texto,
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('catchweight')[0],
        evento('catchweight')[1],
        evento('catchweight')[2],
        evento('catchweight')[3],
        (m) => _e(m)
            .dinero(4000)
            .reputacion(2)
            .moral(-5)
            .nota(notaEv('catchweight.a'))
            .texto,
        (m) => _e(m)
            .disciplina(3)
            .reputacion(-1)
            .nota(notaEv('catchweight.b'))
            .texto,
      )),

  (m, rng) => RandomEvent(
        evento('antidopaje5am')[0],
        evento('antidopaje5am')[1],
        evento('antidopaje5am')[2],
        evento('antidopaje5am')[3],
        (m) => _e(m).disciplina(2).fatiga(6).texto,
        (m) => _e(m).carisma(5).disciplina(-5).seguidores(12000).texto,
      ),

  // ── Vida personal ───────────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('cenaFamiliar')[0],
        evento('cenaFamiliar')[1],
        evento('cenaFamiliar')[2],
        evento('cenaFamiliar')[3],
        (m) => _e(m).moral(15).fatiga(3).texto,
        (m) => _e(m).disciplina(2).moral(-6).texto,
      ),

  (m, rng) => RandomEvent(
        evento('parejaPideTiempo')[0],
        evento('parejaPideTiempo')[1],
        evento('parejaPideTiempo')[2],
        evento('parejaPideTiempo')[3],
        (m) => _e(m).moral(20).fatiga(-10).texto,
        (m) => _e(m).disciplina(3).moral(-10).texto,
      ),

  (m, rng) => RandomEvent(
        evento('cumpleanos')[0],
        evento('cumpleanos')[1],
        evento('cumpleanos')[2],
        evento('cumpleanos')[3],
        (m) => _e(m).moral(18).fatiga(20).disciplina(-3).texto,
        (m) => _e(m).moral(8).disciplina(2).fatiga(-5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('hermanoQuiereEntrenar')[0],
        evento('hermanoQuiereEntrenar')[1],
        evento('hermanoQuiereEntrenar')[2],
        evento('hermanoQuiereEntrenar')[3],
        (m) => _e(m)
            .moral(12)
            .fatiga(6)
            .iq(1)
            .nota(notaEv('hermanoQuiereEntrenar.a'))
            .texto,
        (m) => _e(m).disciplina(1).moral(-4).texto,
      ),

  (m, rng) => RandomEvent(
        evento('cartaFan')[0],
        evento('cartaFan')[1],
        evento('cartaFan')[2],
        evento('cartaFan')[3],
        (m) => _e(m).carisma(2).moral(20).seguidores(12000).texto,
        (m) => _e(m).moral(25).iq(1).texto,
      ),

  (m, rng) => RandomEvent(
        evento('charlaColegio')[0],
        evento('charlaColegio')[1],
        evento('charlaColegio')[2],
        evento('charlaColegio')[3],
        (m) => _e(m).carisma(3).moral(12).reputacion(2).fatiga(4).texto,
        (m) => _e(m).moral(-5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('hospitalInfantil')[0],
        evento('hospitalInfantil')[1],
        evento('hospitalInfantil')[2],
        evento('hospitalInfantil')[3],
        (m) => _e(m).carisma(3).moral(18).reputacion(2).texto,
        (m) => _e(m).moral(-8).texto,
      ),

  (m, rng) => RandomEvent(
        evento('peleaDeBar')[0],
        evento('peleaDeBar')[1],
        evento('peleaDeBar')[2],
        evento('peleaDeBar')[3],
        (m) {
          if (rng.nextBool()) {
            return _e(m).carisma(8).seguidores(20000).texto;
          }
          return _e(m)
              .lesion(1)
              .moral(-10)
              .reputacion(-2)
              .nota(notaEv('peleaDeBar.a'))
              .texto;
        },
        (m) => _e(m).carisma(-5).disciplina(3).texto,
      ),

  // ── Carrera y decisiones grandes ────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('hollywood')[0],
        evento('hollywood')[1],
        evento('hollywood')[2],
        evento('hollywood')[3],
        (m) => _e(m)
            .dinero(15000)
            .carisma(10)
            .seguidores(60000)
            .fatiga(20)
            .cardio(-1)
            .nota(notaEv('hollywood.a'))
            .texto,
        (m) => _e(m).disciplina(5).moral(3).texto,
      ),

  (m, rng) => RandomEvent(
        evento('documentalCarrera')[0],
        evento('documentalCarrera')[1],
        evento('documentalCarrera')[2],
        evento('documentalCarrera')[3],
        (m) => _e(m)
            .seguidores(50000 + rng.nextInt(30) * 1000)
            .carisma(4)
            .fatiga(14)
            .texto,
        (m) => _e(m).disciplina(3).iq(1).texto,
      ),

  (m, rng) => RandomEvent(
        evento('realityShow')[0],
        evento('realityShow')[1],
        evento('realityShow')[2],
        evento('realityShow')[3],
        (m) => _e(m)
            .dinero(20000)
            .seguidores(120000)
            .carisma(6)
            .cardio(-3)
            .disciplina(-4)
            .fatiga(15)
            .noticia('📺 ${m.currentFighter.name} entra en un reality. El gimnasio no opina lo mismo.')
            .texto,
        (m) => _e(m).disciplina(4).reputacion(1).texto,
      ),

  (m, rng) => RandomEvent(
        evento('videojuegoLicencia')[0],
        evento('videojuegoLicencia')[1],
        evento('videojuegoLicencia')[2],
        evento('videojuegoLicencia')[3],
        (m) => _e(m).dinero(7000).seguidores(40000).carisma(2).texto,
        (m) => _e(m).disciplina(2).nota(notaEv('videojuegoLicencia.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('otroAgente')[0],
        evento('otroAgente')[1],
        evento('otroAgente')[2],
        evento('otroAgente')[3],
        (m) => _e(m).reputacion(3).carisma(2).seguidores(15000).moral(-5).texto,
        (m) => _e(m).moral(10).disciplina(2).texto,
      ),

  (m, rng) => RandomEvent(
        evento('coachSeMarcha')[0],
        evento('coachSeMarcha')[1],
        evento('coachSeMarcha')[2],
        evento('coachSeMarcha')[3],
        (m) {
          if (m.money < 5000) return _sinFondos(m, 5000, 'la mudanza');
          return _e(m)
              .dinero(-5000)
              .iq(3)
              .disciplina(2)
              .moral(-8)
              .nota(notaEv('coachSeMarcha.a'))
              .texto;
        },
        (m) => _e(m)
            .moral(-12)
            .iq(-1)
            .nota(notaEv('coachSeMarcha.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('beefVestuario')[0],
        evento('beefVestuario')[1],
        evento('beefVestuario')[2],
        evento('beefVestuario')[3],
        (m) {
          if (rng.nextInt(100) < 60) {
            return _e(m).moral(8).reputacion(1).fatiga(12).texto;
          }
          return _e(m)
              .lesion(1)
              .moral(-10)
              .nota(notaEv('beefVestuario.a'))
              .texto;
        },
        (m) => _e(m).disciplina(3).iq(1).moral(4).texto,
      ),

  (m, rng) => RandomEvent(
        evento('promotorTurbio')[0],
        evento('promotorTurbio')[1],
        evento('promotorTurbio')[2],
        evento('promotorTurbio')[3],
        (m) => _e(m)
            .moral(-20)
            .disciplina(-5)
            .reputacion(-3)
            .nota(notaEv('promotorTurbio.a'))
            .texto,
        (m) => _e(m)
            .disciplina(5)
            .moral(10)
            .reputacion(2)
            .nota(notaEv('promotorTurbio.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('cazatalentos')[0],
        evento('cazatalentos')[1],
        evento('cazatalentos')[2],
        evento('cazatalentos')[3],
        (m) {
          if (rng.nextInt(100) < 55) {
            return _e(m)
                .reputacion(5)
                .moral(10)
                .fatiga(18)
                .noticia('Un ojeador se marcha del gym preguntando por ${m.currentFighter.name}.')
                .texto;
          }
          return _e(m)
              .fatiga(22)
              .moral(-8)
              .nota(notaEv('cazatalentos.a'))
              .texto;
        },
        (m) => _e(m)
            .reputacion(2)
            .disciplina(2)
            .nota(notaEv('cazatalentos.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('exhibicionBoxeo')[0],
        evento('exhibicionBoxeo')[1],
        evento('exhibicionBoxeo')[2],
        evento('exhibicionBoxeo')[3],
        (m) => _e(m)
            .dinero(12000)
            .seguidores(70000)
            .carisma(4)
            .reputacion(-3)
            .fatiga(12)
            .nota(notaEv('exhibicionBoxeo.a'))
            .texto,
        (m) => _e(m).reputacion(2).disciplina(3).texto,
      ),

  (m, rng) => RandomEvent(
        evento('eventoBenefico')[0],
        evento('eventoBenefico')[1],
        evento('eventoBenefico')[2],
        evento('eventoBenefico')[3],
        (m) => _e(m).carisma(3).reputacion(3).moral(12).fatiga(10).texto,
        (m) => _e(m).moral(-6).texto,
      ),

  (m, rng) => RandomEvent(
        evento('firmaAutografos')[0],
        evento('firmaAutografos')[1],
        evento('firmaAutografos')[2],
        evento('firmaAutografos')[3],
        (m) => _e(m).dinero(800).seguidores(9000).carisma(1).fatiga(4).texto,
        (m) => _e(m).fatiga(-4).texto,
      ),

  (m, rng) => RandomEvent(
        evento('sesionFotos')[0],
        evento('sesionFotos')[1],
        evento('sesionFotos')[2],
        evento('sesionFotos')[3],
        (m) => _e(m).carisma(3).seguidores(15000).reputacion(2).fatiga(6).texto,
        (m) => _e(m)
            .reputacion(-2)
            .nota(notaEv('sesionFotos.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('acusacionEspionaje')[0],
        evento('acusacionEspionaje')[1],
        evento('acusacionEspionaje')[2],
        evento('acusacionEspionaje')[3],
        (m) => _e(m).carisma(2).seguidores(18000).moral(-4).texto,
        (m) => _e(m)
            .reputacion(-2)
            .disciplina(2)
            .nota(notaEv('acusacionEspionaje.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('cursoReglas')[0],
        evento('cursoReglas')[1],
        evento('cursoReglas')[2],
        evento('cursoReglas')[3],
        (m) {
          if (m.money < 600) return _sinFondos(m, 600, 'el curso');
          return _e(m).dinero(-600).iq(3).disciplina(1).texto;
        },
        (m) => _e(m)
            .fatiga(-3)
            .nota(notaEv('cursoReglas.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('esquinaCompanero')[0],
        evento('esquinaCompanero')[1],
        evento('esquinaCompanero')[2],
        evento('esquinaCompanero')[3],
        (m) => _e(m)
            .iq(2)
            .moral(8)
            .fatiga(6)
            .nota(notaEv('esquinaCompanero.a'))
            .texto,
        (m) => _e(m).disciplina(2).moral(-5).texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('cancelanPelea')[0],
        evento('cancelanPelea')[1],
        evento('cancelanPelea')[2],
        evento('cancelanPelea')[3],
        (m) => _e(m)
            .reputacion(2)
            .fatiga(10)
            .moral(-5)
            .noticia('${m.currentFighter.name} pide rival de repuesto de inmediato. La promotora lo agradece.')
            .texto,
        (m) => _e(m).fatiga(-25).moral(-10).texto,
      )),

  (m, rng) => RandomEvent(
        evento('semanaNegra')[0],
        evento('semanaNegra')[1],
        evento('semanaNegra')[2],
        evento('semanaNegra')[3],
        (m) => _e(m).iq(2).disciplina(1).fatiga(8).texto,
        (m) => _e(m).fatiga(-20).moral(15).texto,
      ),

  (m, rng) => RandomEvent(
        evento('semanaGracia')[0],
        evento('semanaGracia')[1],
        evento('semanaGracia')[2],
        evento('semanaGracia')[3],
        (m) => _e(m).cardio(2).potencia(1).fatiga(18).texto,
        (m) => _e(m).iq(1).moral(8).fatiga(-5).texto,
      ),

  // Este evento y el del retiro de un rival cambian la descripción según una
  // condición, así que no valía sustituir cuatro cadenas seguidas: se elige el
  // bloque entero y se reparte. Así la variante sigue traducida completa.
  (m, rng) {
    final e = rng.nextBool()
        ? evento('rumoresDivisionSube')
        : evento('rumoresDivisionBaja');
    return RandomEvent(
        e[0],
        e[1],
        e[2],
        e[3],
        (m) => _e(m).seguidores(22000).carisma(2).reputacion(2).moral(-3).texto,
        (m) => _e(m).disciplina(2).moral(6).texto,
      );
  },

  (m, rng) => RandomEvent(
        evento('consejoVeterano')[0],
        evento('consejoVeterano')[1],
        evento('consejoVeterano')[2],
        evento('consejoVeterano')[3],
        (m) => _e(m).iq(3).disciplina(2).moral(5).texto,
        (m) => _e(m).moral(-4).nota(notaEv('consejoVeterano.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('crisisConfianza')[0],
        evento('crisisConfianza')[1],
        evento('crisisConfianza')[2],
        evento('crisisConfianza')[3],
        (m) => _e(m).iq(3).moral(-8).disciplina(2).texto,
        (m) => _e(m).moral(10).iq(-1).texto,
      ),

  (m, rng) => RandomEvent(
        evento('sparringLesionado')[0],
        evento('sparringLesionado')[1],
        evento('sparringLesionado')[2],
        evento('sparringLesionado')[3],
        (m) {
          if (m.money < 1800) return _sinFondos(m, 1800, 'traer sparring de fuera');
          return _e(m).dinero(-1800).pegada(1).lucha(1).fatiga(12).texto;
        },
        (m) => _e(m)
            .fatiga(5)
            .iq(-1)
            .nota(notaEv('sparringLesionado.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('convencionAm')[0],
        evento('convencionAm')[1],
        evento('convencionAm')[2],
        evento('convencionAm')[3],
        (m) {
          if (m.money < 700) return _sinFondos(m, 700, 'la entrada');
          return _e(m).dinero(-700).iq(2).sumisiones(1).carisma(1).texto;
        },
        (m) => _e(m).fatiga(-5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('patrocinadorCambio')[0],
        evento('patrocinadorCambio')[1],
        evento('patrocinadorCambio')[2],
        evento('patrocinadorCambio')[3],
        (m) => _e(m)
            .dinero(3000)
            .potencia(1)
            .defensaDerribo(-2)
            .nota(notaEv('patrocinadorCambio.a'))
            .texto,
        (m) => _e(m).disciplina(3).iq(1).dinero(-1000).nota(notaEv('patrocinadorCambio.b')).texto,
      ),

  (m, rng) => RandomEvent(
        evento('fanAeropuerto')[0],
        evento('fanAeropuerto')[1],
        evento('fanAeropuerto')[2],
        evento('fanAeropuerto')[3],
        (m) => _e(m).carisma(2).seguidores(6000).moral(4).texto,
        (m) => _e(m)
            .seguidores(-9000)
            .moral(-5)
            .nota(notaEv('fanAeropuerto.b'))
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('meetAndGreet')[0],
        evento('meetAndGreet')[1],
        evento('meetAndGreet')[2],
        evento('meetAndGreet')[3],
        (m) => _e(m).seguidores(25000).carisma(1).moral(12).fatiga(5).texto,
        (m) => _e(m).disciplina(3).texto,
      ),

  (m, rng) {
    final e = m.currentFighter.losses > 0
        ? evento('retiroRivalQueTeGano')
        : evento('retiroVeteranoRespetado');
    return RandomEvent(
        e[0],
        e[1],
        e[2],
        e[3],
        (m) => _e(m).carisma(3).moral(10).reputacion(1).texto,
        (m) => _e(m).disciplina(2).texto,
      );
  },

  _soloConPelea((m, rng) => RandomEvent(
        evento('diaTranquilo')[0],
        evento('diaTranquilo')[1],
        evento('diaTranquilo')[2],
        evento('diaTranquilo')[3],
        (m) => _e(m).iq(1).fatiga(-10).texto,
        (m) => _e(m).moral(10).fatiga(-15).texto,
      )),

  // ── Contextuales: solo salen si encajan ─────────────────────────────────
  (m, rng) => (m.currentFighter.titleWins == 0)
      ? null
      : RandomEvent(
          evento('desfileCiudad')[0],
          evento('desfileCiudad')[1],
          evento('desfileCiudad')[2],
          evento('desfileCiudad')[3],
          (m) => _e(m)
              .carisma(5)
              .moral(20)
              .reputacion(4)
              .seguidores(50000)
              .fatiga(6)
              .noticia('🏅 ${m.currentFighter.name} recibe el homenaje de su ciudad.')
              .texto,
          (m) => _e(m).disciplina(3).moral(5).texto,
        ),

  (m, rng) => (m.currentLoseStreak < 2)
      ? null
      : RandomEvent(
          evento('dudaVestuario', {'rachas': m.currentLoseStreak.toString()})[0],
          evento('dudaVestuario', {'rachas': m.currentLoseStreak.toString()})[1],
          evento('dudaVestuario', {'rachas': m.currentLoseStreak.toString()})[2],
          evento('dudaVestuario', {'rachas': m.currentLoseStreak.toString()})[3],
          (m) => _e(m)
              .disciplina(4)
              .fatiga(20)
              .moral(-5)
              .nota(notaEv('dudaVestuario.a'))
              .texto,
          (m) => _e(m)
              .moral(15)
              .iq(2)
              .fatiga(-15)
              .nota(notaEv('dudaVestuario.b'))
              .texto,
        ),

  (m, rng) => (m.currentFighter.losses > 0 || m.currentFighter.wins < 6)
      ? null
      : RandomEvent(
          evento('pesoInvicto')[0],
          evento('pesoInvicto')[1],
          evento('pesoInvicto')[2],
          evento('pesoInvicto')[3],
          (m) => _e(m)
              .carisma(4)
              .seguidores(35000)
              .moral(-8)
              .nota('Cuanto más lo dices, más pesa la mochila.')
              .texto,
          (m) => _e(m).disciplina(3).moral(8).iq(1).texto,
        ),

  (m, rng) => (m.currentFighter.age < 33)
      ? null
      : RandomEvent(
          evento('charlaCoach')[0],
          evento('charlaCoach')[1],
          evento('charlaCoach')[2],
          evento('charlaCoach')[3],
          (m) => _e(m).fatiga(-18).iq(2).propension(3).texto,
          (m) => _e(m)
              .fatiga(12)
              .propension(-3)
              .nota('El cuerpo a esta edad no perdona igual.')
              .texto,
        ),

  (m, rng) => (!m.isProfessional)
      ? null
      : RandomEvent(
          evento('imagenGimnasio')[0],
          evento('imagenGimnasio')[1],
          evento('imagenGimnasio')[2],
          evento('imagenGimnasio')[3],
          (m) => _e(m).dinero(2500).carisma(2).seguidores(15000).texto,
          (m) => _e(m).disciplina(1).texto,
        ),

  // ══════════════════════════════════════════════════════════════════════
  // SEGUNDA TANDA
  //
  // Mas decisiones del tipo "un borracho la lia en un pub": situaciones
  // concretas donde eliges y se nota. Todas con consecuencia medible en las
  // dos ramas — el test del catalogo no deja pasar ninguna que no la tenga.
  // ══════════════════════════════════════════════════════════════════════

  // ── Calle y confrontacion ───────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('chavalReta')[0],
        evento('chavalReta')[1],
        evento('chavalReta')[2],
        evento('chavalReta')[3],
        (m) => _e(m)
            .carisma(3)
            .seguidores(18000)
            .disciplina(2)
            .noticia('El vídeo de \${m.currentFighter.name} desactivando una bronca con una sonrisa corre por todas partes.')
            .texto,
        (m) => _e(m)
            .reputacion(-3)
            .seguidores(25000)
            .moral(-8)
            .nota('Lo grabaron. Sales como el matón, no como el profesional.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('roboMetro')[0],
        evento('roboMetro')[1],
        evento('roboMetro')[2],
        evento('roboMetro')[3],
        (m) {
          if (rng.nextInt(100) < 65) {
            return _e(m)
                .reputacion(4)
                .carisma(3)
                .seguidores(40000)
                .noticia('🦸 \${m.currentFighter.name} frena un robo en el metro. La prensa lo cuenta en portada.')
                .texto;
          }
          return _e(m)
              .lesion(2)
              .reputacion(2)
              .nota('Uno llevaba navaja. Te llevas un corte en el antebrazo y dos semanas de baja.')
              .texto;
        },
        (m) => _e(m)
            .disciplina(2)
            .moral(-10)
            .nota('Es lo sensato. No evita que te acuerdes esta noche.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('porteroProvoca')[0],
        evento('porteroProvoca')[1],
        evento('porteroProvoca')[2],
        evento('porteroProvoca')[3],
        (m) => _e(m).disciplina(3).fatiga(-3).texto,
        (m) => _e(m)
            .reputacion(-2)
            .seguidores(12000)
            .moral(-5)
            .nota('Se lía una discusion tonta y alguien la sube a redes.')
            .texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('accidenteTrafico')[0],
        evento('accidenteTrafico')[1],
        evento('accidenteTrafico')[2],
        evento('accidenteTrafico')[3],
        (m) => _e(m)
            .reputacion(3)
            .fatiga(10)
            .moral(8)
            .nota('Llegas tarde y con las manos sucias, pero llegas.')
            .texto,
        (m) => _e(m)
            .moral(-15)
            .disciplina(1)
            .nota('Das el peso sin problema. No dejas de pensar en ello.')
            .texto,
      )),

  // ── Dilemas del vestuario ───────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('companeroSeDopa')[0],
        evento('companeroSeDopa')[1],
        evento('companeroSeDopa')[2],
        evento('companeroSeDopa')[3],
        (m) => _e(m)
            .disciplina(3)
            .iq(1)
            .moral(-5)
            .nota('Se enfada, pero al mes te lo agradece.')
            .texto,
        (m) => _e(m)
            .moral(-8)
            .propension(-1)
            .nota('Sigues entrenando con el. El sparring cada vez es más bestia.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('puestoDeOtro')[0],
        evento('puestoDeOtro')[1],
        evento('puestoDeOtro')[2],
        evento('puestoDeOtro')[3],
        (m) => _e(m)
            .dinero(4000)
            .reputacion(3)
            .moral(-12)
            .nota('El vestuario se entera. Nadie te dice nada, y eso es peor.')
            .texto,
        (m) => _e(m)
            .moral(10)
            .disciplina(2)
            .reputacion(-1)
            .nota('La promotora toma nota de que dijiste que no.')
            .texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('novatoEnCamp')[0],
        evento('novatoEnCamp')[1],
        evento('novatoEnCamp')[2],
        evento('novatoEnCamp')[3],
        (m) => _e(m)
            .fatiga(6)
            .iq(1)
            .moral(6)
            .nota('Ensenarle te ordena la cabeza. Y te aprieta en el sparring ligero.')
            .texto,
        (m) => _e(m).fatiga(-4).disciplina(1).texto,
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('coachSeEquivoca')[0],
        evento('coachSeEquivoca')[1],
        evento('coachSeEquivoca')[2],
        evento('coachSeEquivoca')[3],
        (m) => _e(m)
            .carisma(2)
            .iq(1)
            .moral(-6)
            .nota('Queda raro. El coach no te mira igual esa semana.')
            .texto,
        (m) => _e(m).disciplina(3).iq(1).texto,
      )),

  (m, rng) => RandomEvent(
        evento('repartoBolsa')[0],
        evento('repartoBolsa')[1],
        evento('repartoBolsa')[2],
        evento('repartoBolsa')[3],
        (m) => _e(m)
            .dinero(-1500)
            .moral(8)
            .iq(1)
            .nota('El ambiente del gym mejora de golpe.')
            .texto,
        (m) => _e(m)
            .disciplina(2)
            .moral(-6)
            .nota('Tienes razón y aun así se respira tensión.')
            .texto,
      ),

  // ── Riesgo y salud ──────────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('sparringPesado')[0],
        evento('sparringPesado')[1],
        evento('sparringPesado')[2],
        evento('sparringPesado')[3],
        (m) {
          if (rng.nextInt(100) < 55) {
            return _e(m).chin(2).defensaDerribo(1).fatiga(20).moral(8).texto;
          }
          return _e(m)
              .lesion(2)
              .fatiga(25)
              .nota('Te aplasta contra la reja y algo cruje en las costillas.')
              .texto;
        },
        (m) => _e(m).disciplina(2).fatiga(-5).texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('golpeMano')[0],
        evento('golpeMano')[1],
        evento('golpeMano')[2],
        evento('golpeMano')[3],
        (m) {
          if (m.money < 800) return _sinFondos(m, 800, 'la radiografía');
          return _e(m).dinero(-800).propension(3).fatiga(-5).texto;
        },
        (m) {
          if (rng.nextInt(100) < 40) {
            return _e(m)
                .lesion(4)
                .potencia(-2)
                .nota('Era una fisura. Ahora es una fractura en condiciones.')
                .texto;
          }
          return _e(m).fatiga(10).potencia(-1).nota('Aguanta. Duele todo el camp.').texto;
        },
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('infiltracion')[0],
        evento('infiltracion')[1],
        evento('infiltracion')[2],
        evento('infiltracion')[3],
        (m) => _e(m)
            .cardio(1)
            .propension(-4)
            .moral(5)
            .nota('Llegas entero al sábado. La rodilla te lo cobrará más adelante.')
            .texto,
        (m) => _e(m)
            .fatiga(8)
            .propension(2)
            .nota('Peleas con molestias, pero sin hipotecar la rodilla.')
            .texto,
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('mareoCorte')[0],
        evento('mareoCorte')[1],
        evento('mareoCorte')[2],
        evento('mareoCorte')[3],
        (m) => _e(m)
            .fatiga(-15)
            .propension(3)
            .moral(-8)
            .nota('El equipo se asusta. Das el peso por los pelos.')
            .texto,
        (m) => _e(m)
            .cardio(-2)
            .fatiga(25)
            .propension(-3)
            .nota('Das el peso. Llegas al sábado con el deposito en reserva.')
            .texto,
      )),

  // ── Dinero y tentaciones ────────────────────────────────────────────────
  _soloConPelea((m, rng) => RandomEvent(
        evento('apostarPorTi')[0],
        evento('apostarPorTi')[1],
        evento('apostarPorTi')[2],
        evento('apostarPorTi')[3],
        (m) {
          if (m.money < 3000) return _sinFondos(m, 3000, 'la apuesta');
          if (rng.nextInt(100) < 55) {
            return _e(m)
                .dinero(2400)
                .moral(-6)
                .nota('Sale bien y te llevas el doble. Duermes peor.')
                .texto;
          }
          return _e(m)
              .dinero(-3000)
              .moral(-15)
              .nota('Pierdes la apuesta antes incluso de subirte a la jaula.')
              .texto;
        },
        (m) => _e(m).disciplina(4).iq(1).texto,
      )),

  (m, rng) => RandomEvent(
        evento('marcaVapeo')[0],
        evento('marcaVapeo')[1],
        evento('marcaVapeo')[2],
        evento('marcaVapeo')[3],
        (m) => _e(m)
            .dinero(6000)
            .reputacion(-4)
            .seguidores(-20000)
            .nota('El dinero entra. Un par de medios te crujen por ello.')
            .texto,
        (m) => _e(m)
            .reputacion(3)
            .carisma(2)
            .noticia('\${m.currentFighter.name} rechaza un patrocinio de vapeo. "Mis seguidores son crios."')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('relojCaro')[0],
        evento('relojCaro')[1],
        evento('relojCaro')[2],
        evento('relojCaro')[3],
        (m) => _e(m)
            .carisma(2)
            .seguidores(10000)
            .moral(-4)
            .nota('Lo llevas puesto. Y te preguntas que va a pedirte a cambio.')
            .texto,
        (m) => _e(m)
            .disciplina(3)
            .reputacion(1)
            .nota('Se lo devuelves. Se queda tocado, pero te respeta.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('dineroDeCasa')[0],
        evento('dineroDeCasa')[1],
        evento('dineroDeCasa')[2],
        evento('dineroDeCasa')[3],
        (m) {
          if (m.money < 4000) return _sinFondos(m, 4000, 'ayudar en casa');
          return _e(m).dinero(-4000).moral(12).disciplina(1).texto;
        },
        (m) => _e(m)
            .moral(-15)
            .fatiga(5)
            .nota('Lo entienden. Tú no acabas de perdonartelo.')
            .texto,
      ),

  // ── Prensa y exposicion ─────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('trampaPeriodista')[0],
        evento('trampaPeriodista')[1],
        evento('trampaPeriodista')[2],
        evento('trampaPeriodista')[3],
        (m) => _e(m)
            .carisma(4)
            .seguidores(35000)
            .reputacion(-2)
            .nota('Media internet te aplaude y la otra media te entierra.')
            .texto,
        (m) => _e(m)
            .disciplina(2)
            .seguidores(-5000)
            .nota('Sales limpio y aburrido. Nadie comparte eso.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('comparanLeyenda')[0],
        evento('comparanLeyenda')[1],
        evento('comparanLeyenda')[2],
        evento('comparanLeyenda')[3],
        (m) => _e(m)
            .seguidores(28000)
            .carisma(3)
            .moral(-6)
            .nota('Ahora te miden con esa vara. Cada fallo se ve el doble.')
            .texto,
        (m) => _e(m).disciplina(3).iq(1).moral(5).texto,
      ),

  (m, rng) => RandomEvent(
        evento('debateTv')[0],
        evento('debateTv')[1],
        evento('debateTv')[2],
        evento('debateTv')[3],
        (m) {
          if (rng.nextInt(100) < 60) {
            return _e(m).carisma(5).seguidores(45000).reputacion(2).fatiga(6).texto;
          }
          return _e(m)
              .carisma(-2)
              .seguidores(20000)
              .moral(-10)
              .nota('Te come en directo. El corte se hace viral y no a tu favor.')
              .texto;
        },
        (m) => _e(m).disciplina(2).seguidores(-4000).texto,
      ),

  (m, rng) => RandomEvent(
        evento('youtuberJaula')[0],
        evento('youtuberJaula')[1],
        evento('youtuberJaula')[2],
        evento('youtuberJaula')[3],
        (m) => _e(m)
            .seguidores(85000)
            .dinero(3500)
            .reputacion(-2)
            .fatiga(8)
            .texto,
        (m) => _e(m).reputacion(2).disciplina(2).texto,
      ),

  (m, rng) => RandomEvent(
        evento('fotosVestuario')[0],
        evento('fotosVestuario')[1],
        evento('fotosVestuario')[2],
        evento('fotosVestuario')[3],
        (m) => _e(m)
            .carisma(4)
            .seguidores(50000)
            .moral(-5)
            .noticia('\${m.currentFighter.name} cuenta en primera persona lo que se siente al perder. La gente se vuelca.')
            .texto,
        (m) => _e(m)
            .disciplina(2)
            .seguidores(-10000)
            .nota('Las retiran. Ya las había visto medio mundo.')
            .texto,
      ),

  // ── Carrera ─────────────────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('rivalSuperior')[0],
        evento('rivalSuperior')[1],
        evento('rivalSuperior')[2],
        evento('rivalSuperior')[3],
        (m) => _e(m)
            .dinero(6000)
            .reputacion(5)
            .moral(-8)
            .fatiga(10)
            .nota('Te la juegas. Si sales vivo de esta, cambias de categoría.')
            .texto,
        (m) => _e(m)
            .disciplina(3)
            .iq(2)
            .reputacion(-1)
            .nota('La promotora esperaba otra respuesta.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('cambiarGimnasio')[0],
        evento('cambiarGimnasio')[1],
        evento('cambiarGimnasio')[2],
        evento('cambiarGimnasio')[3],
        (m) => _e(m)
            .iq(3)
            .lucha(1)
            .pegada(1)
            .moral(-12)
            .nota('Subes de nivel. En tu gym de siempre no te lo perdonan.')
            .texto,
        (m) => _e(m)
            .moral(12)
            .disciplina(2)
            .nota('Te quedas. Los tuyos lo celebran como una victoria.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('peleasExtranjero')[0],
        evento('peleasExtranjero')[1],
        evento('peleasExtranjero')[2],
        evento('peleasExtranjero')[3],
        (m) => _e(m)
            .dinero(5000)
            .fatiga(20)
            .seguidores(20000)
            .reputacion(3)
            .texto,
        (m) => _e(m)
            .fatiga(-5)
            .reputacion(-2)
            .nota('Te quedas. Y la promotora se lo apunta.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('managerPromesa')[0],
        evento('managerPromesa')[1],
        evento('managerPromesa')[2],
        evento('managerPromesa')[3],
        (m) {
          if (rng.nextInt(100) < 40) {
            return _e(m)
                .reputacion(6)
                .seguidores(20000)
                .dinero(-1500)
                .nota('Es de verdad quien dice ser. Empieza a mover cosas.')
                .texto;
          }
          return _e(m)
              .dinero(-2500)
              .moral(-12)
              .reputacion(-2)
              .nota('Se lleva el adelanto y desaparece. Clásico.')
              .texto;
        },
        (m) => _e(m).disciplina(3).iq(1).texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('pagarPorBajarPeso')[0],
        evento('pagarPorBajarPeso')[1],
        evento('pagarPorBajarPeso')[2],
        evento('pagarPorBajarPeso')[3],
        (m) => _e(m)
            .dinero(5000)
            .cardio(-3)
            .fatiga(25)
            .propension(-3)
            .nota('El dinero está. El cuerpo protesta cada día del camp.')
            .texto,
        (m) => _e(m).disciplina(2).fatiga(-6).texto,
      )),

  (m, rng) => RandomEvent(
        evento('tituloInterino')[0],
        evento('tituloInterino')[1],
        evento('tituloInterino')[2],
        evento('tituloInterino')[3],
        (m) => _e(m)
            .reputacion(5)
            .fatiga(18)
            .moral(10)
            .nota('Estás dentro. Vas con la preparación a medias.')
            .texto,
        (m) => _e(m)
            .disciplina(3)
            .iq(2)
            .reputacion(-2)
            .nota('Se lo dan a otro. Tu llegas entero a la siguiente.')
            .texto,
      ),

  // ── Cabeza ──────────────────────────────────────────────────────────────
  _soloConPelea((m, rng) => RandomEvent(
        evento('suenoRoto')[0],
        evento('suenoRoto')[1],
        evento('suenoRoto')[2],
        evento('suenoRoto')[3],
        (m) => _e(m)
            .fatiga(-15)
            .iq(-1)
            .nota('Duermes. Te levantas espeso toda la semana.')
            .texto,
        (m) => _e(m)
            .fatiga(15)
            .disciplina(2)
            .nota('Entrenas hecho polvo. El coach lo nota.')
            .texto,
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('miedoAntesPelea')[0],
        evento('miedoAntesPelea')[1],
        evento('miedoAntesPelea')[2],
        evento('miedoAntesPelea')[3],
        (m) => _e(m)
            .moral(12)
            .iq(2)
            .nota('El coach te cuenta que a el le pasaba igual. Pesa menos compartido.')
            .texto,
        (m) => _e(m)
            .fatiga(10)
            .moral(-8)
            .disciplina(1)
            .nota('Lo llevas solo. Se hace largo.')
            .texto,
      )),

  (m, rng) => RandomEvent(
        evento('terapiaGrupo')[0],
        evento('terapiaGrupo')[1],
        evento('terapiaGrupo')[2],
        evento('terapiaGrupo')[3],
        (m) => _e(m).moral(12).iq(2).fatiga(3).texto,
        (m) => _e(m)
            .disciplina(1)
            .fatiga(4)
            .nota('Sigues como estabas. Que es justamente el problema.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('viejoRivalVuelve')[0],
        evento('viejoRivalVuelve')[1],
        evento('viejoRivalVuelve')[2],
        evento('viejoRivalVuelve')[3],
        (m) => _e(m)
            .seguidores(30000)
            .reputacion(3)
            .fatiga(8)
            .moral(-5)
            .texto,
        (m) => _e(m).disciplina(2).iq(1).moral(6).texto,
      ),

  // ── Curiosidades y sabor ────────────────────────────────────────────────
  (m, rng) => RandomEvent(
        evento('perroAbandonado')[0],
        evento('perroAbandonado')[1],
        evento('perroAbandonado')[2],
        evento('perroAbandonado')[3],
        (m) => _e(m)
            .dinero(-400)
            .moral(15)
            .fatiga(4)
            .noticia('\${m.currentFighter.name} adopta al perro del gimnasio. Ya tiene más seguidores que muchos peleadores.')
            .texto,
        (m) => _e(m)
            .moral(-4)
            .disciplina(1)
            .nota('Se lo llevan. El gym se queda raro sin el.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('arbitrarInfantil')[0],
        evento('arbitrarInfantil')[1],
        evento('arbitrarInfantil')[2],
        evento('arbitrarInfantil')[3],
        (m) => _e(m).iq(2).carisma(2).reputacion(2).fatiga(5).texto,
        (m) => _e(m).fatiga(8).disciplina(2).texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('documentalRival')[0],
        evento('documentalRival')[1],
        evento('documentalRival')[2],
        evento('documentalRival')[3],
        (m) => _e(m)
            .iq(3)
            .moral(-4)
            .nota('Le ves las costuras. Y también a su hija de tres años.')
            .texto,
        (m) => _e(m)
            .disciplina(2)
            .moral(4)
            .nota('Prefieres que siga siendo un nombre en un cartel.')
            .texto,
      )),

  _soloConPelea((m, rng) => RandomEvent(
        evento('restauranteGratis')[0],
        evento('restauranteGratis')[1],
        evento('restauranteGratis')[2],
        evento('restauranteGratis')[3],
        (m) => _e(m)
            .dinero(400)
            .moral(10)
            .cardio(-1)
            .fatiga(8)
            .nota('Mereciera la pena o no, ese chuleton lo recordaras.')
            .texto,
        (m) => _e(m).dinero(400).disciplina(2).texto,
      )),

  (m, rng) => RandomEvent(
        evento('carteCancelado')[0],
        evento('carteCancelado')[1],
        evento('carteCancelado')[2],
        evento('carteCancelado')[3],
        (m) => _e(m)
            .reputacion(2)
            .fatiga(12)
            .dinero(-500)
            .nota('Mueves cielo y tierra. Algo saldra.')
            .texto,
        (m) => _e(m)
            .fatiga(-20)
            .moral(-12)
            .nota('Ocho semanas a la basura. Al menos descansas.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('guanteNinoEnfermo')[0],
        evento('guanteNinoEnfermo')[1],
        evento('guanteNinoEnfermo')[2],
        evento('guanteNinoEnfermo')[3],
        (m) => _e(m)
            .moral(20)
            .carisma(3)
            .reputacion(2)
            .fatiga(6)
            .texto,
        (m) => _e(m)
            .dinero(-60)
            .moral(6)
            .nota('Llega el guante. No es lo mismo y lo sabes.')
            .texto,
      ),

  (m, rng) => RandomEvent(
        evento('companeroPideMentir')[0],
        evento('companeroPideMentir')[1],
        evento('companeroPideMentir')[2],
        evento('companeroPideMentir')[3],
        (m) => _e(m)
            .reputacion(-5)
            .moral(-10)
            .nota('Cuela. Pero ahora tu nombre esta pegado al suyo.')
            .texto,
        (m) => _e(m)
            .disciplina(4)
            .moral(-6)
            .nota('El equipo se parte en dos y tú estás en el lado incómodo.')
            .texto,
      ),

  _soloConPelea((m, rng) => RandomEvent(
        evento('entrenarFamosos')[0],
        evento('entrenarFamosos')[1],
        evento('entrenarFamosos')[2],
        evento('entrenarFamosos')[3],
        (m) => _e(m)
            .dinero(3000)
            .fatiga(18)
            .carisma(2)
            .nota('El dinero viene bien. El camp se resiente.')
            .texto,
        (m) => _e(m).disciplina(3).fatiga(-6).texto,
      )),

  (m, rng) => RandomEvent(
        evento('portadaRevista')[0],
        evento('portadaRevista')[1],
        evento('portadaRevista')[2],
        evento('portadaRevista')[3],
        (m) => _e(m)
            .seguidores(40000)
            .carisma(3)
            .dinero(1200)
            .moral(-4)
            .nota('Sales guapisimo. El grupo del gym no perdona.')
            .texto,
        (m) => _e(m).disciplina(2).seguidores(-3000).texto,
      ),

  // ── Contextuales nuevos ─────────────────────────────────────────────────
  (m, rng) => (m.currentFighter.wins < 3)
      ? null
      : RandomEvent(
          evento('consejoAOtros')[0],
          evento('consejoAOtros')[1],
          evento('consejoAOtros')[2],
          evento('consejoAOtros')[3],
          (m) => _e(m).carisma(2).moral(8).iq(1).fatiga(4).texto,
          (m) => _e(m).fatiga(-3).disciplina(1).texto,
        ),

  (m, rng) => (m.currentFighter.socialMediaFollowers < 80000)
      ? null
      : RandomEvent(
          evento('haterCruzaLinea')[0],
          evento('haterCruzaLinea')[1],
          evento('haterCruzaLinea')[2],
          evento('haterCruzaLinea')[3],
          (m) => _e(m)
              .dinero(-600)
              .moral(6)
              .reputacion(1)
              .nota('Abogado, denuncia y a otra cosa. Cuesta dinero y tiempo.')
              .texto,
          (m) => _e(m)
              .moral(-10)
              .disciplina(2)
              .nota('Bloqueas. Se abre otra cuenta a la semana siguiente.')
              .texto,
        ),

  (m, rng) => (m.money < 25000)
      ? null
      : RandomEvent(
          evento('montarGimnasio')[0],
          evento('montarGimnasio')[1],
          evento('montarGimnasio')[2],
          evento('montarGimnasio')[3],
          (m) {
            if (m.money < 18000) return _sinFondos(m, 18000, 'abrir el local');
            return _e(m)
                .dinero(-18000)
                .reputacion(5)
                .carisma(3)
                .fatiga(12)
                .noticia('🥊 \${m.currentFighter.name} abre su propio gimnasio. Un plan para cuando llegue el final.')
                .texto;
          },
          (m) => _e(m).disciplina(2).iq(1).texto,
        ),

  (m, rng) => (m.currentFighter.wins + m.currentFighter.losses < 8)
      ? null
      : RandomEvent(
          evento('escribirLibro')[0],
          evento('escribirLibro')[1],
          evento('escribirLibro')[2],
          evento('escribirLibro')[3],
          (m) => _e(m)
              .dinero(2500)
              .carisma(3)
              .seguidores(18000)
              .fatiga(10)
              .texto,
          (m) => _e(m).disciplina(2).fatiga(-4).texto,
        ),

  (m, rng) => (m.currentFighter.age > 26)
      ? null
      : RandomEvent(
          evento('universidadOJaula')[0],
          evento('universidadOJaula')[1],
          evento('universidadOJaula')[2],
          evento('universidadOJaula')[3],
          (m) => _e(m)
              .dinero(-1800)
              .iq(3)
              .fatiga(15)
              .nota('Un plan B por si esto no sale. Y menos horas de gym.')
              .texto,
          (m) => _e(m)
              .disciplina(4)
              .cardio(1)
              .moral(-5)
              .nota('Todo a una carta. Como siempre.')
              .texto,
        ),
];

/// Elige un evento que encaje con la situación. Baraja y devuelve el primero
/// aplicable; si ninguno lo es (imposible en la práctica), cae al día tranquilo.
RandomEvent buildRandomEvent(Manager m, Random rng) {
  final orden = List<EventBuilder>.from(kEventBuilders)..shuffle(rng);
  for (final b in orden) {
    final ev = b(m, rng);
    if (ev != null) return ev;
  }
  return RandomEvent(
    evento('diaTranquilo2')[0],
    evento('diaTranquilo2')[1],
    evento('diaTranquilo2')[2],
    evento('diaTranquilo2')[3],
    (m) => _e(m).iq(1).fatiga(-10).texto,
    (m) => _e(m).moral(8).fatiga(-12).texto,
  );
}

// ============================================================================
// MOMENTOS: sucesos que NO interrumpen
//
// El problema de "más contenido" es que la vía obvia — subir la frecuencia de
// los eventos con popup — hace que avanzar días se convierta en cerrar
// ventanas. Los momentos son la otra mitad: pasan solos, se aplican solos y se
// leen de un vistazo en el Dashboard. Cero toques.
//
// Sus efectos son pequeños a propósito (±1 punto, algo de fatiga o moral,
// calderilla). No deciden una carrera, pero acumulados hacen que las semanas
// entre peleas pesen: el cuerpo se carga, la moral se mueve y hay que
// gestionarlo. Esa es la forma de que el juego avance más despacio sin que
// avanzar sea un peaje.
// ============================================================================

/// Devuelve la línea a mostrar, o null si el momento no encaja ahora.
typedef MomentBuilder = String? Function(Manager m, Random rng);

final List<MomentBuilder> kMomentBuilders = <MomentBuilder>[
  // ── Gimnasio y cuerpo ───────────────────────────────────────────────────
  (m, r) => _e(m).fatiga(4).nota('Doble sesión. Las piernas se quejan.').texto,
  (m, r) => _e(m).fatiga(-6).nota('Sesión ligera de movilidad. El cuerpo lo agradece.').texto,
  (m, r) => _e(m).iq(1).nota('Tarde de vídeo con el coach analizando a tu división.').texto,
  (m, r) => _e(m).cardio(1).fatiga(6).nota('Series en la pista hasta vaciarte.').texto,
  (m, r) => _e(m).lucha(1).fatiga(5).nota('Rondas de lucha con el equipo de wrestling.').texto,
  (m, r) => _e(m).sumisiones(1).fatiga(4).nota('Sesión de solo grappling. Cae el gi empapado.').texto,
  (m, r) => _e(m).pegada(1).fatiga(5).nota('Mil repeticiones del mismo cruzado en el saco.').texto,
  (m, r) => _e(m).defensaDerribo(1).fatiga(4).nota('Sprawls hasta que el coach se cansa antes que tú.').texto,
  (m, r) => _e(m).potencia(1).fatiga(7).nota('Trabajo de fuerza explosiva. Mañana no te levantas.').texto,
  (m, r) => _e(m).chin(1).fatiga(6).nota('Sparring duro. Comes más de lo que te gustaría.').texto,
  (m, r) => _e(m).fatiga(-10).moral(3).nota('Día libre de verdad. Sofá y nada más.').texto,
  (m, r) => _e(m).fatiga(8).moral(-3).nota('Noche mala. Duermes cuatro horas y entrenas igual.').texto,
  (m, r) => _e(m).disciplina(1).nota('Llegas el primero al gym toda la semana.').texto,
  (m, r) => _e(m).fatiga(-5).propension(1).nota('Sesión de fisio incluida en la cuota. Bien aprovechada.').texto,
  (m, r) => _e(m).moral(4).nota('El coach te dice delante de todos que has mejorado.').texto,
  (m, r) => _e(m).moral(-4).nota('Un chaval nuevo te aguanta el ritmo. No sienta bien.').texto,
  (m, r) => _e(m).iq(1).nota('Te quedas viendo entrenar a los veteranos. Se aprende mirando.').texto,
  (m, r) => _e(m).fatiga(5).nota('Rueda de sparring con cinco compañeros seguidos.').texto,

  // ── Dinero pequeño ──────────────────────────────────────────────────────
  (m, r) => _e(m).dinero(-60).nota('Renovación de la licencia federativa.').texto,
  (m, r) => _e(m).dinero(-90).nota('Reconocimiento médico obligatorio.').texto,
  (m, r) => _e(m).dinero(-45).nota('Guantes nuevos: los viejos ya olían a rendición.').texto,
  (m, r) => _e(m).dinero(-70).nota('Se te rompe el protector bucal en pleno sparring.').texto,
  (m, r) => _e(m).dinero(150).nota('Una tienda del barrio te compra unas fotos para su escaparate.').texto,
  (m, r) => _e(m).dinero(120).nota('Das una clase suelta a un grupo de principiantes.').texto,
  (m, r) => _e(m).dinero(-110).nota('Multa de tráfico volviendo del gym de madrugada.').texto,
  (m, r) => _e(m).dinero(140).nota('Vendes material viejo por internet.').texto,

  // ── Redes y prensa, sin decisión ────────────────────────────────────────
  (m, r) => _e(m).seguidores(2000 + r.nextInt(6) * 1000).nota('Subes un clip de sparring y funciona.').texto,
  (m, r) => _e(m).seguidores(1500).carisma(1).nota('Un perfil grande de MMA comparte una foto tuya.').texto,
  (m, r) => _e(m).seguidores(-1200).nota('Semana sin publicar nada. El algoritmo no perdona.').texto,
  (m, r) => _e(m).seguidores(3000).nota('Sales de fondo en el vídeo de otro peleador y te etiquetan.').texto,
  (m, r) => _e(m).carisma(1).nota('Una radio local te llama cinco minutos al aire.').texto,
  (m, r) => _e(m).seguidores(2500).moral(2).nota('Un comentario tuyo se hace pequeño-viral en el grupo del gym.').texto,

  // ── Vida ────────────────────────────────────────────────────────────────
  (m, r) => _e(m).moral(5).nota('Comida familiar de domingo. Desconectas dos horas.').texto,
  (m, r) => _e(m).moral(-5).nota('Discusión en casa por las horas que echas fuera.').texto,
  (m, r) => _e(m).moral(3).fatiga(-4).nota('Paseo largo sin móvil. Hacía falta.').texto,
  (m, r) => _e(m).moral(-3).nota('Un amigo se casa y tú estás en corte de peso.').texto,
  (m, r) => _e(m).moral(4).nota('Te reconocen en la frutería del barrio. Sonríes todo el día.').texto,
  (m, r) => _e(m).disciplina(1).moral(-2).nota('Dices que no a una cena. Otra vez.').texto,

  // ── Contextuales ────────────────────────────────────────────────────────
  (m, r) => m.injuredWeeks > 0
      ? _e(m).moral(-4).nota('Otra semana viendo entrenar a los demás desde el banquillo.').texto
      : null,
  (m, r) => m.fatigue > 70
      ? _e(m).moral(-4).nota('Estás fundido y se nota en todo lo que haces.').texto
      : null,
  (m, r) => m.fatigue < 15
      ? _e(m).moral(3).iq(1).nota('Llegas fresco a cada sesión. Así se entrena bien.').texto
      : null,
  (m, r) => m.money < 0
      ? _e(m).moral(-5).nota('Otra llamada del banco. Cuesta concentrarse.').texto
      : null,
  (m, r) => m.currentFighter.socialMediaFollowers > 200000
      ? _e(m).seguidores(4000).nota('Tu cuenta crece sola. Ya no hace falta empujar.').texto
      : null,
  (m, r) => m.scheduledFight != null
      ? _e(m).fatiga(4).moral(2).nota('Cuenta atrás para la pelea. El gym va a otra intensidad.').texto
      : null,
  (m, r) => m.currentFighter.age >= 34
      ? _e(m).fatiga(4).nota('Recuperarse a tu edad lleva un día más de lo que llevaba.').texto
      : null,
];

/// Momento aleatorio, o null si ninguno aplica.
String? buildMoment(Manager m, Random rng) {
  final orden = List<MomentBuilder>.from(kMomentBuilders)..shuffle(rng);
  for (final b in orden) {
    final t = b(m, rng);
    if (t != null) return t;
  }
  return null;
}
