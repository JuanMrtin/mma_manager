import 'app_lang.dart';

/// Texto de los eventos, traducido.
///
/// Cada evento son cuatro cadenas que se muestran juntas —título,
/// descripción y las dos opciones— más los textos de consecuencia, que van
/// dentro de la cadena de efectos.
///
/// Se guardan por bloques de cuatro en vez de con una clave por cadena: así
/// se traduce el evento entero de una sentada y no queda el título en inglés
/// con la descripción en español, que es el error típico cuando cada trozo
/// vive por su cuenta.
///
/// Orden: `[título, descripción, opción A, opción B]`.
///
/// Si a un idioma le falta un evento, cae a español.
/// [valores] rellena los huecos escritos como `{clave}`.
///
/// Hay eventos que llevan dentro una cantidad de dinero o el nombre de una
/// ciudad. Eso en el código original era interpolación de Dart (`$cash`), y la
/// interpolación se resuelve donde está escrita la cadena: al mover el texto a
/// este fichero se quedaría literalmente en `$cash`. Por eso los huecos van
/// marcados y se rellenan aquí.
List<String> evento(String id, [Map<String, String>? valores]) {
  final porIdioma = _ev[id];
  if (porIdioma == null) return const ['', '', '', ''];
  final base = porIdioma[appLang] ?? porIdioma['es'] ?? const ['', '', '', ''];
  if (valores == null || valores.isEmpty) return base;
  return base.map((t) {
    var s = t;
    valores.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }).toList();
}

/// Nota de consecuencia. Van aparte porque no siempre hay dos, y algunos
/// eventos tienen ramas según el dinero o el estado del peleador.
String notaEv(String id, [Map<String, String>? valores]) {
  final porIdioma = _notas[id];
  if (porIdioma == null) return '';
  var s = porIdioma[appLang] ?? porIdioma['es'] ?? '';
  valores?.forEach((k, v) => s = s.replaceAll('{$k}', v));
  return s;
}

int get eventosTraducidos => _ev.length;

/// Todas las cadenas del catálogo, en todos los idiomas, para los tests.
Iterable<String> get todosLosTextosDeEventos sync* {
  for (final porIdioma in _ev.values) {
    for (final cadenas in porIdioma.values) {
      yield* cadenas;
    }
  }
  for (final porIdioma in _notas.values) {
    yield* porIdioma.values;
  }
}

/// Eventos a los que les falta un idioma o que no traen las cuatro cadenas.
List<String> get eventosIncompletos {
  final malos = <String>[];
  _ev.forEach((id, porIdioma) {
    for (final l in kIdiomas) {
      final v = porIdioma[l];
      if (v == null || v.length != 4 || v.any((s) => s.trim().isEmpty)) {
        malos.add('$id/$l');
      }
    }
  });
  return malos;
}

List<String> get notasIncompletas => _notas.entries
    .where((e) => kIdiomas.any(
        (l) => !e.value.containsKey(l) || e.value[l]!.trim().isEmpty))
    .map((e) => e.key)
    .toList();

// ═══════════════════════════════════════════════════════════════════════════
// EVENTOS
// ═══════════════════════════════════════════════════════════════════════════

const Map<String, Map<String, List<String>>> _ev = {
  // ── La pelea firmada ──
  'rivalLesionado': {
    'es': [
      'Tu Rival se Lesiona',
      '{rival} se ha lesionado entrenando y no llega a la pelea. La promotora te ofrece a {nuevo} ({ficha}) en la misma fecha, o mover la pelea {dias} días para esperar a {rival}.',
      'Pelear contra {nuevo}',
      'Esperar a {rival}',
    ],
    'en': [
      'Your Opponent Is Injured',
      '{rival} got hurt in training and will not make the fight. The promotion offers you {nuevo} ({ficha}) on the same date, or moving the fight {dias} days back to wait for {rival}.',
      'Fight {nuevo}',
      'Wait for {rival}',
    ],
    'pt': [
      'Seu Rival se Lesiona',
      '{rival} se lesionou treinando e não chega à luta. A promoção te oferece {nuevo} ({ficha}) na mesma data, ou adiar a luta {dias} dias para esperar {rival}.',
      'Lutar contra {nuevo}',
      'Esperar {rival}',
    ],
  },
  'tentacionDopaje': {
    'es': [
      'Algo para Recuperar',
      'Uno del gimnasio te lleva aparte en el vestuario: tiene "algo para recuperar" que usan muchos. Seis semanas, {coste}. Entrenarías más y te cansarías menos. Durante unos {dias} días, un control te pillaría.',
      'Probarlo',
      'Ni hablar',
    ],
    'en': [
      'Something to Recover',
      'A guy from the gym pulls you aside in the locker room: he has "something to recover" that plenty of people use. Six weeks, {coste}. You would train harder and tire less. For about {dias} days, a test would catch you.',
      'Try it',
      'No way',
    ],
    'pt': [
      'Algo para Recuperar',
      'Um cara da academia te chama no vestiário: tem "algo para recuperar" que muitos usam. Seis semanas, {coste}. Você treinaria mais e cansaria menos. Durante uns {dias} dias, um exame te pegaria.',
      'Experimentar',
      'Nem pensar',
    ],
  },
  'videoDelRival': {
    'es': [
      'Vídeo de {rival}',
      'Tu entrenador ha juntado las últimas peleas de {rival}. Estudiarlas a fondo es una semana de pizarra en vez de guantes.',
      'Semana de vídeo',
      'Seguir entrenando duro',
    ],
    'en': [
      'Tape on {rival}',
      'Your coach has put together the last fights of {rival}. Studying them properly means a week at the whiteboard instead of in gloves.',
      'Week of tape',
      'Keep training hard',
    ],
    'pt': [
      'Vídeo de {rival}',
      'Seu treinador juntou as últimas lutas de {rival}. Estudá-las a fundo é uma semana de prancheta em vez de luvas.',
      'Semana de vídeo',
      'Continuar treinando duro',
    ],
  },
  'sparringLuchador': {
    'es': [
      'Un Sparring como {rival}',
      'Hay un luchador de fuera que derriba igual que {rival}. Traerlo dos semanas al gimnasio cuesta {coste}.',
      'Traerlo ({coste})',
      'Ahorrármelo',
    ],
    'en': [
      'A Partner Like {rival}',
      'There is an outside wrestler who shoots just like {rival}. Bringing him to the gym for two weeks costs {coste}.',
      'Bring him ({coste})',
      'Save the money',
    ],
    'pt': [
      'Um Sparring como {rival}',
      'Há um lutador de fora que derruba igual a {rival}. Trazê-lo por duas semanas à academia custa {coste}.',
      'Trazê-lo ({coste})',
      'Economizar',
    ],
  },
  'sparringPegador': {
    'es': [
      'Un Sparring como {rival}',
      'Hay un pegador de fuera que se mueve igual que {rival}. Traerlo dos semanas al gimnasio cuesta {coste}.',
      'Traerlo ({coste})',
      'Ahorrármelo',
    ],
    'en': [
      'A Partner Like {rival}',
      'There is an outside striker who moves just like {rival}. Bringing him to the gym for two weeks costs {coste}.',
      'Bring him ({coste})',
      'Save the money',
    ],
    'pt': [
      'Um Sparring como {rival}',
      'Há um trocador de fora que se movimenta igual a {rival}. Trazê-lo por duas semanas à academia custa {coste}.',
      'Trazê-lo ({coste})',
      'Economizar',
    ],
  },
  'vasPesado': {
    'es': [
      'Vas Pesado',
      'El nutricionista hace cuentas: siguiendo el plan llegarás a la semana de pelea con {llegada} y tendrás que sacar un {agua} de agua. Tu equipo puede pedir pelear a peso pactado, {limite}, a cambio de un 10% de tu bolsa ({multa}) para tu rival.',
      'Pedir el peso pactado',
      'Dieta de choque',
    ],
    'en': [
      'Running Heavy',
      'Your nutritionist does the maths: on the current plan you will reach fight week at {llegada} and have to cut {agua} in water. Your team can ask for a catchweight, {limite}, in exchange for 10% of your purse ({multa}) to your opponent.',
      'Ask for the catchweight',
      'Crash diet',
    ],
    'pt': [
      'Você Está Pesado',
      'O nutricionista faz as contas: seguindo o plano, você chegará à semana da luta com {llegada} e terá que tirar {agua} de água. Sua equipe pode pedir peso combinado, {limite}, em troca de 10% da sua bolsa ({multa}) para o rival.',
      'Pedir o peso combinado',
      'Dieta de choque',
    ],
  },
  'tobilloTorcido': {
    'es': [
      'Tobillo Torcido',
      'Te doblas el tobillo en el sparring. El fisio dice que es leve, pero que si sigues entrenando encima se puede complicar.',
      'Parar unos días',
      'Entrenar vendado',
    ],
    'en': [
      'Rolled Ankle',
      'You roll your ankle in sparring. The physio says it is minor, but training on it could make it worse.',
      'Rest a few days',
      'Train with it taped',
    ],
    'pt': [
      'Tornozelo Torcido',
      'Você torce o tornozelo no sparring. O fisio diz que é leve, mas que treinar em cima pode complicar.',
      'Parar uns dias',
      'Treinar enfaixado',
    ],
  },
  'diaDePrensa': {
    'es': [
      'Día de Prensa',
      'La promotora quiere que dediques un día entero a entrevistas para vender la pelea contra {rival}.',
      'Hacer las entrevistas',
      'Centrarme en entrenar',
    ],
    'en': [
      'Media Day',
      'The promotion wants you to spend a full day on interviews to sell the fight with {rival}.',
      'Do the interviews',
      'Focus on training',
    ],
    'pt': [
      'Dia de Imprensa',
      'A promoção quer que você dedique um dia inteiro a entrevistas para vender a luta contra {rival}.',
      'Dar as entrevistas',
      'Focar no treino',
    ],
  },
  'rivalProvoca': {
    'es': [
      '{rival} te Provoca',
      '{rival} sube un vídeo riéndose de ti y de tu equipo. Medio mundo espera tu respuesta.',
      'Contestarle',
      'Ignorarlo',
    ],
    'en': [
      '{rival} Calls You Out',
      '{rival} posts a video laughing at you and your team. Everyone is waiting for your reply.',
      'Fire back',
      'Ignore it',
    ],
    'pt': [
      '{rival} te Provoca',
      '{rival} posta um vídeo rindo de você e da sua equipe. Meio mundo espera sua resposta.',
      'Responder',
      'Ignorar',
    ],
  },

  // ── Sin pelea firmada ──
  'peleaUltimaHora': {
    'es': [
      'Pelea de Última Hora',
      'A tu promotora se le cae un peleador de un cartel dentro de {dias} días. Te ofrecen su sitio contra {rival} ({ficha}) por {bolsa}, un 20% más de lo normal. Con tan poco tiempo llegarías a la semana de pelea con {llegada}: un {agua} de agua.',
      'Aceptar la pelea',
      'Rechazarla',
    ],
    'en': [
      'Short-Notice Fight',
      'Your promotion has lost a fighter from a card in {dias} days. They offer you his spot against {rival} ({ficha}) for {bolsa}, 20% more than usual. With so little time you would reach fight week at {llegada}: {agua} of water to cut.',
      'Take the fight',
      'Turn it down',
    ],
    'pt': [
      'Luta de Última Hora',
      'Sua promoção perdeu um lutador de um card daqui a {dias} dias. Oferecem a vaga dele contra {rival} ({ficha}) por {bolsa}, 20% a mais que o normal. Com tão pouco tempo, você chegaria à semana da luta com {llegada}: {agua} de água.',
      'Aceitar a luta',
      'Recusar',
    ],
  },
  'vacaciones': {
    'es': [
      'Una Semana de Vacaciones',
      'Acabas de pelear y te ofrecen una semana en la playa con tu familia por {coste}. El cuerpo lo pide; la báscula, no tanto.',
      'Irte ({coste})',
      'Volver al gimnasio',
    ],
    'en': [
      'A Week Off',
      'You have just fought and you are offered a week at the beach with your family for {coste}. Your body wants it; the scale, not so much.',
      'Go ({coste})',
      'Back to the gym',
    ],
    'pt': [
      'Uma Semana de Férias',
      'Você acabou de lutar e te oferecem uma semana na praia com a família por {coste}. O corpo pede; a balança, nem tanto.',
      'Ir ({coste})',
      'Voltar à academia',
    ],
  },
  'campDagestan': {
    'es': [
      'Invitación desde Daguestán',
      'Un gimnasio de lucha de Majachkalá te invita a entrenar dos semanas con su equipo. Viaje y alojamiento: {coste}.',
      'Ir ({coste})',
      'Quedarme en casa',
    ],
    'en': [
      'Invitation from Dagestan',
      'A wrestling gym in Makhachkala invites you to train with its team for two weeks. Travel and lodging: {coste}.',
      'Go ({coste})',
      'Stay home',
    ],
    'pt': [
      'Convite do Daguestão',
      'Uma academia de luta de Makhachkala te convida para treinar duas semanas com a equipe. Viagem e hospedagem: {coste}.',
      'Ir ({coste})',
      'Ficar em casa',
    ],
  },
  'campTailandia': {
    'es': [
      'Invitación desde Tailandia',
      'Un gimnasio de muay thai de Bangkok te invita a entrenar dos semanas con sus peleadores. Viaje y alojamiento: {coste}.',
      'Ir ({coste})',
      'Quedarme en casa',
    ],
    'en': [
      'Invitation from Thailand',
      'A muay thai gym in Bangkok invites you to train with its fighters for two weeks. Travel and lodging: {coste}.',
      'Go ({coste})',
      'Stay home',
    ],
    'pt': [
      'Convite da Tailândia',
      'Uma academia de muay thai de Bangkok te convida para treinar duas semanas com seus lutadores. Viagem e hospedagem: {coste}.',
      'Ir ({coste})',
      'Ficar em casa',
    ],
  },
  'campBrasil': {
    'es': [
      'Invitación desde Brasil',
      'Una academia de jiu-jitsu de Río de Janeiro te invita a entrenar dos semanas. Viaje y alojamiento: {coste}.',
      'Ir ({coste})',
      'Quedarme en casa',
    ],
    'en': [
      'Invitation from Brazil',
      'A jiu-jitsu academy in Rio de Janeiro invites you to train for two weeks. Travel and lodging: {coste}.',
      'Go ({coste})',
      'Stay home',
    ],
    'pt': [
      'Convite do Brasil',
      'Uma academia de jiu-jítsu do Rio de Janeiro te convida para treinar duas semanas. Viagem e hospedagem: {coste}.',
      'Ir ({coste})',
      'Ficar em casa',
    ],
  },
  'clasesParticulares': {
    'es': [
      'Clases Particulares',
      'Un empresario quiere clases de defensa personal dos tardes por semana este mes. Paga {pago}.',
      'Dar las clases (+{pago})',
      'Descansar esas tardes',
    ],
    'en': [
      'Private Lessons',
      'A businessman wants self-defence lessons two afternoons a week this month. He pays {pago}.',
      'Teach them (+{pago})',
      'Rest those afternoons',
    ],
    'pt': [
      'Aulas Particulares',
      'Um empresário quer aulas de defesa pessoal duas tardes por semana este mês. Paga {pago}.',
      'Dar as aulas (+{pago})',
      'Descansar essas tardes',
    ],
  },
  'criticaEntrevista': {
    'es': [
      'Te Critican en una Entrevista',
      'Un peleador de tu división dice en una entrevista que no tienes nivel para estar donde estás.',
      'Contestarle',
      'Que hable el trabajo',
    ],
    'en': [
      'Called Out in an Interview',
      'A fighter from your division says in an interview that you do not belong where you are.',
      'Answer him',
      'Let the work talk',
    ],
    'pt': [
      'Te Criticam numa Entrevista',
      'Um lutador da sua divisão diz numa entrevista que você não tem nível para estar onde está.',
      'Responder',
      'Deixar o trabalho falar',
    ],
  },
  'dosDerrotas': {
    'es': [
      'Dos Derrotas Seguidas',
      'Dos derrotas seguidas pesan. Tu entrenador quiere cambiar cosas: más trabajo táctico, menos guerra.',
      'Cambiar el plan',
      'Confiar en lo de siempre',
    ],
    'en': [
      'Two Losses in a Row',
      'Two straight losses weigh on you. Your coach wants to change things: more tactical work, less brawling.',
      'Change the plan',
      'Trust what you know',
    ],
    'pt': [
      'Duas Derrotas Seguidas',
      'Duas derrotas seguidas pesam. Seu treinador quer mudar as coisas: mais trabalho tático, menos guerra.',
      'Mudar o plano',
      'Confiar no de sempre',
    ],
  },

  // ── Gimnasio ──
  'seminarioLucha': {
    'es': [
      'Seminario de Lucha',
      'Un excampeón de lucha olímpica da un seminario este fin de semana en tu ciudad. La entrada cuesta {coste}.',
      'Ir ({coste})',
      'No ir',
    ],
    'en': [
      'Wrestling Seminar',
      'A former Olympic wrestling champion is giving a seminar in your city this weekend. Entry is {coste}.',
      'Go ({coste})',
      'Skip it',
    ],
    'pt': [
      'Seminário de Wrestling',
      'Um ex-campeão olímpico de luta dá um seminário neste fim de semana na sua cidade. A entrada custa {coste}.',
      'Ir ({coste})',
      'Não ir',
    ],
  },
  'seminarioBoxeo': {
    'es': [
      'Seminario de Boxeo',
      'Un entrenador de boxeo que ha llevado a campeones del mundo da un seminario en tu ciudad. La entrada cuesta {coste}.',
      'Ir ({coste})',
      'No ir',
    ],
    'en': [
      'Boxing Seminar',
      'A boxing coach who has trained world champions is giving a seminar in your city. Entry is {coste}.',
      'Go ({coste})',
      'Skip it',
    ],
    'pt': [
      'Seminário de Boxe',
      'Um treinador de boxe que já levou campeões mundiais dá um seminário na sua cidade. A entrada custa {coste}.',
      'Ir ({coste})',
      'Não ir',
    ],
  },
  'novatoPideAyuda': {
    'es': [
      'Un Novato Pide Ayuda',
      'Un chaval nuevo del gimnasio te pide que te quedes después del entrenamiento a corregirle la guardia.',
      'Quedarte con él',
      'Irte a casa',
    ],
    'en': [
      'A Rookie Asks for Help',
      'A new kid at the gym asks you to stay after training and fix his guard.',
      'Stay with him',
      'Go home',
    ],
    'pt': [
      'Um Novato Pede Ajuda',
      'Um garoto novo da academia te pede para ficar depois do treino e corrigir a guarda dele.',
      'Ficar com ele',
      'Ir para casa',
    ],
  },
  'consejoVeterano': {
    'es': [
      'Consejo de un Veterano',
      'Un veterano del gimnasio con treinta peleas se ofrece a enseñarte cómo se gana un asalto igualado.',
      'Escucharle',
      'Prefiero aprender solo',
    ],
    'en': [
      'Advice from a Veteran',
      'A gym veteran with thirty fights offers to show you how to win a close round.',
      'Listen to him',
      'I will learn on my own',
    ],
    'pt': [
      'Conselho de um Veterano',
      'Um veterano da academia com trinta lutas se oferece para te ensinar como se ganha um round equilibrado.',
      'Ouvi-lo',
      'Prefiro aprender sozinho',
    ],
  },
  'companeroSeCalienta': {
    'es': [
      'Sparring que se Calienta',
      'Un compañero se viene arriba en el sparring y empieza a pegar de verdad.',
      'Devolvérsela',
      'Parar y avisar al entrenador',
    ],
    'en': [
      'Sparring Gets Heated',
      'A teammate gets carried away in sparring and starts throwing for real.',
      'Give it back',
      'Stop and tell the coach',
    ],
    'pt': [
      'Sparring Esquenta',
      'Um parceiro se empolga no sparring e começa a bater de verdade.',
      'Devolver',
      'Parar e avisar o treinador',
    ],
  },
  'fisioRecuperacion': {
    'es': [
      'Semana de Fisio',
      'Vas cargado. El fisio del gimnasio te ofrece una semana de masajes y recuperación por {coste}.',
      'Pagarla ({coste})',
      'Aguantar',
    ],
    'en': [
      'Physio Week',
      'You are worn down. The gym physio offers a week of massage and recovery for {coste}.',
      'Pay for it ({coste})',
      'Tough it out',
    ],
    'pt': [
      'Semana de Fisio',
      'Você está carregado. O fisio da academia oferece uma semana de massagens e recuperação por {coste}.',
      'Pagar ({coste})',
      'Aguentar',
    ],
  },
  'rodillasCargadas': {
    'es': [
      'Rodillas Cargadas',
      'Las rodillas ya no se recuperan como antes. El fisio te pide bajar la intensidad unos días.',
      'Bajar el ritmo',
      'Seguir igual',
    ],
    'en': [
      'Sore Knees',
      'Your knees do not recover like they used to. The physio wants you to ease off for a few days.',
      'Ease off',
      'Keep going',
    ],
    'pt': [
      'Joelhos Carregados',
      'Os joelhos já não se recuperam como antes. O fisio pede para baixar a intensidade uns dias.',
      'Baixar o ritmo',
      'Continuar igual',
    ],
  },

  // ── Dinero ──
  'fotosMarcaLocal': {
    'es': [
      'Sesión de Fotos',
      'Una tienda de deportes de tu ciudad quiere fotos tuyas para su escaparate y sus redes. Paga {pago} por una mañana.',
      'Hacer las fotos (+{pago})',
      'No me interesa',
    ],
    'en': [
      'Photo Shoot',
      'A sports shop in your city wants photos of you for its window and social media. It pays {pago} for a morning.',
      'Do the shoot (+{pago})',
      'Not interested',
    ],
    'pt': [
      'Sessão de Fotos',
      'Uma loja de esportes da sua cidade quer fotos suas para a vitrine e as redes. Paga {pago} por uma manhã.',
      'Fazer as fotos (+{pago})',
      'Não me interessa',
    ],
  },
  'cartaHacienda': {
    'es': [
      'Carta de Hacienda',
      'Hacienda revisa tu declaración del año pasado y te reclama {deuda}. Tu gestor cree que un recurso tiene opciones.',
      'Pagar ({deuda})',
      'Recurrir',
    ],
    'en': [
      'Tax Letter',
      'The tax office reviews your return from last year and claims {deuda}. Your accountant thinks an appeal has a chance.',
      'Pay ({deuda})',
      'Appeal',
    ],
    'pt': [
      'Carta da Receita',
      'A Receita revisa sua declaração do ano passado e cobra {deuda}. Seu contador acha que um recurso tem chance.',
      'Pagar ({deuda})',
      'Recorrer',
    ],
  },
  'cocheAveriado': {
    'es': [
      'Coche Averiado',
      'El coche se para camino del gimnasio. El taller pide {coste}.',
      'Arreglarlo ({coste})',
      'Ir en autobús un tiempo',
    ],
    'en': [
      'Car Breakdown',
      'Your car dies on the way to the gym. The garage wants {coste}.',
      'Fix it ({coste})',
      'Take the bus for a while',
    ],
    'pt': [
      'Carro Quebrado',
      'O carro para a caminho da academia. A oficina pede {coste}.',
      'Consertar ({coste})',
      'Ir de ônibus por um tempo',
    ],
  },

  // ── Fama ──
  'podcast': {
    'es': [
      'Invitación a un Podcast',
      'Un podcast de MMA con buena audiencia te invita a una charla de dos horas.',
      'Ir al podcast',
      'Rechazarlo',
    ],
    'en': [
      'Podcast Invitation',
      'An MMA podcast with a good audience invites you for a two-hour talk.',
      'Go on the podcast',
      'Decline',
    ],
    'pt': [
      'Convite para um Podcast',
      'Um podcast de MMA com boa audiência te convida para uma conversa de duas horas.',
      'Ir ao podcast',
      'Recusar',
    ],
  },
  'teleNacional': {
    'es': [
      'Programa de Televisión',
      'Un programa de máxima audiencia te invita a una entrevista en directo. Pagan {pago}.',
      'Ir a la tele (+{pago})',
      'No ir',
    ],
    'en': [
      'TV Show',
      'A prime-time show invites you for a live interview. They pay {pago}.',
      'Go on TV (+{pago})',
      'Pass',
    ],
    'pt': [
      'Programa de TV',
      'Um programa de horário nobre te convida para uma entrevista ao vivo. Pagam {pago}.',
      'Ir à TV (+{pago})',
      'Não ir',
    ],
  },
  'anuncioNacional': {
    'es': [
      'Anuncio Nacional',
      'Una marca deportiva quiere grabar un anuncio contigo: dos días de rodaje por {pago}.',
      'Rodar el anuncio (+{pago})',
      'Rechazarlo',
    ],
    'en': [
      'National Commercial',
      'A sports brand wants to shoot a commercial with you: two days of filming for {pago}.',
      'Shoot it (+{pago})',
      'Turn it down',
    ],
    'pt': [
      'Comercial Nacional',
      'Uma marca esportiva quer gravar um comercial com você: dois dias de filmagem por {pago}.',
      'Gravar (+{pago})',
      'Recusar',
    ],
  },
  'homenajeCampeon': {
    'es': [
      'Homenaje en tu Barrio',
      'Tu barrio quiere hacerte un homenaje como campeón de la {liga}: escenario, fotos y medio pueblo en la calle.',
      'Ir al homenaje',
      'Excusarte',
    ],
    'en': [
      'Hometown Tribute',
      'Your neighbourhood wants to honour you as {liga} champion: a stage, photos and half the town in the street.',
      'Attend',
      'Make an excuse',
    ],
    'pt': [
      'Homenagem no Bairro',
      'Seu bairro quer te homenagear como campeão da {liga}: palco, fotos e meia cidade na rua.',
      'Ir à homenagem',
      'Dar uma desculpa',
    ],
  },

  // ── Vida ──
  'bodaAmigo': {
    'es': [
      'Boda de un Amigo',
      'Se casa uno de tus mejores amigos. Banquete, barra libre y hasta las tantas.',
      'Ir a la boda',
      'Excusarte',
    ],
    'en': [
      'A Friend Gets Married',
      'One of your best friends is getting married. Banquet, open bar and a late night.',
      'Go to the wedding',
      'Make an excuse',
    ],
    'pt': [
      'Casamento de um Amigo',
      'Um dos seus melhores amigos vai se casar. Banquete, open bar e até tarde.',
      'Ir ao casamento',
      'Dar uma desculpa',
    ],
  },
  'familiaDeVisita': {
    'es': [
      'Tu Familia Viene a Verte',
      'Tu familia se planta en el gimnasio para verte entrenar y llevarte a comer.',
      'Pasar el día con ellos',
      'Entrenar igual',
    ],
    'en': [
      'Family Visit',
      'Your family turns up at the gym to watch you train and take you out to eat.',
      'Spend the day with them',
      'Train anyway',
    ],
    'pt': [
      'Sua Família Vem te Ver',
      'Sua família aparece na academia para te ver treinar e te levar para comer.',
      'Passar o dia com eles',
      'Treinar mesmo assim',
    ],
  },
  'charlaColegio': {
    'es': [
      'Charla en un Colegio',
      'El colegio de tu barrio te pide una charla sobre deporte y disciplina.',
      'Dar la charla',
      'No tengo tiempo',
    ],
    'en': [
      'School Talk',
      'The school in your neighbourhood asks you to give a talk about sport and discipline.',
      'Give the talk',
      'No time',
    ],
    'pt': [
      'Palestra numa Escola',
      'A escola do seu bairro te pede uma palestra sobre esporte e disciplina.',
      'Dar a palestra',
      'Não tenho tempo',
    ],
  },
  'ninoHospital': {
    'es': [
      'Visita al Hospital',
      'Un niño ingresado en el hospital de tu ciudad es fan tuyo, y su familia pregunta si podrías ir a verle.',
      'Ir a verle',
      'Mandarle unos guantes firmados',
    ],
    'en': [
      'Hospital Visit',
      'A boy in the hospital in your city is a fan of yours, and his family asks whether you could visit.',
      'Visit him',
      'Send him signed gloves',
    ],
    'pt': [
      'Visita ao Hospital',
      'Um menino internado no hospital da sua cidade é seu fã, e a família pergunta se você poderia visitá-lo.',
      'Visitá-lo',
      'Mandar luvas autografadas',
    ],
  },
  // ── Más eventos (22 de noviembre de 2026) ──
  'torneoGrappling': {
    'es': [
      'Torneo de Grappling',
      'Se celebra el {torneo}: sin golpes, cuadro de dieciséis y todo en un día. {como} El oro se lleva {premio}. No cuenta en tu récord de MMA, pero en el tapiz se aprende.',
      'Competir',
      'Esta vez no',
    ],
    'en': [
      'Grappling Tournament',
      'The {torneo} is on: no strikes, a sixteen-man bracket and all in one day. {como} Gold takes {premio}. It does not count on your MMA record, but you learn on the mats.',
      'Compete',
      'Not this time',
    ],
    'pt': [
      'Torneio de Grappling',
      'Acontece o {torneo}: sem golpes, chave de dezesseis e tudo num dia. {como} O ouro leva {premio}. Não conta no seu cartel de MMA, mas no tatame se aprende.',
      'Competir',
      'Desta vez não',
    ],
  },
  'sparringVisitante': {
    'es': [
      'Un Profesional de Visita',
      'Un peleador de otro gimnasio está de paso en la ciudad y pide guantes. Tiene nivel de las grandes y pega de verdad. Rondas duras de las que se aprende, o las dejas para otro día.',
      'Rondas con él',
      'Hoy no',
    ],
    'en': [
      'A Pro Drops By',
      'A fighter from another gym is passing through town and asks for some rounds. He has big-league level and he hits for real. Hard rounds you learn from, or you leave them for another day.',
      'Spar with him',
      'Not today',
    ],
    'pt': [
      'Um Profissional de Visita',
      'Um lutador de outra academia está de passagem pela cidade e pede luvas. Tem nível das grandes e bate de verdade. Rounds duros dos que se aprende, ou você deixa para outro dia.',
      'Treinar com ele',
      'Hoje não',
    ],
  },
  'documentalLocal': {
    'es': [
      'Un Día con la Cámara',
      'La televisión local quiere seguirte un día entero para un reportaje: entrenamiento, comida y casa. Da visibilidad, pero es un día perdido para el gimnasio.',
      'Que graben',
      'Prefiero entrenar',
    ],
    'en': [
      'A Day on Camera',
      'Local TV wants to follow you for a whole day for a feature: training, meals and home. It gets you seen, but it is a day lost for the gym.',
      'Let them film',
      'I would rather train',
    ],
    'pt': [
      'Um Dia com a Câmera',
      'A TV local quer te acompanhar um dia inteiro para uma reportagem: treino, refeições e casa. Dá visibilidade, mas é um dia perdido para a academia.',
      'Deixar gravar',
      'Prefiro treinar',
    ],
  },
  'firmasTienda': {
    'es': [
      'Firma de Autógrafos',
      'Una tienda de deportes te invita a firmar autógrafos un sábado por la mañana. Pagan {pago} y la cola llega a la puerta.',
      'Allí estaré',
      'No me apetece',
    ],
    'en': [
      'Autograph Signing',
      'A sports shop invites you to sign autographs on a Saturday morning. They pay {pago} and the queue reaches the door.',
      'I will be there',
      'Not in the mood',
    ],
    'pt': [
      'Sessão de Autógrafos',
      'Uma loja de esportes te convida para dar autógrafos num sábado de manhã. Pagam {pago} e a fila chega à porta.',
      'Estarei lá',
      'Não estou a fim',
    ],
  },
  'retoViral': {
    'es': [
      'El Reto de Moda',
      'Un streamer con millones de seguidores te reta en directo: cien burpees contra él, quien pierda se rapa. Es una tontería, pero todo el mundo lo está viendo.',
      'Acepto el reto',
      'Paso de tonterías',
    ],
    'en': [
      'The Trending Challenge',
      'A streamer with millions of followers challenges you live: a hundred burpees against him, and the loser shaves his head. It is silly, but everybody is watching.',
      'Challenge accepted',
      'I skip the nonsense',
    ],
    'pt': [
      'O Desafio da Moda',
      'Um streamer com milhões de seguidores te desafia ao vivo: cem burpees contra ele, quem perder raspa a cabeça. É bobagem, mas todo mundo está assistindo.',
      'Aceito o desafio',
      'Passo dessa',
    ],
  },
  'mudanzaGimnasio': {
    'es': [
      'Un Piso al Lado del Gimnasio',
      'Se queda libre un piso a dos calles del gimnasio. Te ahorrarías una hora de coche al día, pero la fianza y la mudanza son {coste}.',
      'Mudarme',
      'Me quedo donde estoy',
    ],
    'en': [
      'A Flat Next to the Gym',
      'A flat two streets from the gym has come free. You would save an hour of driving a day, but the deposit and the move come to {coste}.',
      'Move',
      'Stay where I am',
    ],
    'pt': [
      'Um Apartamento ao Lado da Academia',
      'Vagou um apartamento a duas ruas da academia. Você economizaria uma hora de carro por dia, mas o depósito e a mudança custam {coste}.',
      'Me mudar',
      'Fico onde estou',
    ],
  },
  'nuevaNutricionista': {
    'es': [
      'Una Nutricionista Nueva',
      'Una nutricionista que trabaja con peleadores te ofrece un plan de un mes: comidas pesadas, sin azúcar y a horas fijas. {coste}.',
      'Contratar el plan',
      'Sigo como voy',
    ],
    'en': [
      'A New Nutritionist',
      'A nutritionist who works with fighters offers you a one-month plan: weighed meals, no sugar and fixed times. {coste}.',
      'Hire the plan',
      'I will carry on as I am',
    ],
    'pt': [
      'Uma Nutricionista Nova',
      'Uma nutricionista que trabalha com lutadores te oferece um plano de um mês: refeições pesadas, sem açúcar e em horários fixos. {coste}.',
      'Contratar o plano',
      'Sigo como estou',
    ],
  },
  'clinicaInfantil': {
    'es': [
      'Clase para los Chavales',
      'El club del barrio te pide que des una clase a los niños el sábado. Ni un euro, pero media escuela te tiene de fondo de pantalla.',
      'Dar la clase',
      'Necesito descansar',
    ],
    'en': [
      'A Class for the Kids',
      'The neighbourhood club asks you to teach the kids a class on Saturday. Not a cent, but half the school has you as their phone wallpaper.',
      'Teach the class',
      'I need to rest',
    ],
    'pt': [
      'Aula para a Criançada',
      'O clube do bairro pede que você dê uma aula para as crianças no sábado. Nem um centavo, mas metade da escola tem você de papel de parede.',
      'Dar a aula',
      'Preciso descansar',
    ],
  },
  'pullaEnRedes': {
    'es': [
      'Te Nombran en Redes',
      'Un peleador de tu peso se burla de ti en un vídeo: dice que te escondes y que no pelearías con él ni pagando. Tus seguidores esperan respuesta.',
      'Contestar',
      'Ignorarlo',
    ],
    'en': [
      'Called Out Online',
      'A fighter from your division mocks you in a video: he says you are hiding and that you would not fight him even for money. Your followers are waiting for an answer.',
      'Reply',
      'Ignore it',
    ],
    'pt': [
      'Te Citam nas Redes',
      'Um lutador do seu peso zomba de você num vídeo: diz que você se esconde e que não lutaria com ele nem pagando. Seus seguidores esperam resposta.',
      'Responder',
      'Ignorar',
    ],
  },
  'comentaristaTele': {
    'es': [
      'Comentar una Velada',
      'La cadena que emite {liga} te quiere en la mesa de comentaristas para la velada del sábado. Pagan {pago} y te pasas la noche viendo peleas de cerca.',
      'Ponerme el micro',
      'No es lo mío',
    ],
    'en': [
      'Commentate a Card',
      'The channel that broadcasts {liga} wants you at the commentary desk for Saturday\'s card. They pay {pago} and you spend the night watching fights up close.',
      'Put on the headset',
      'Not my thing',
    ],
    'pt': [
      'Comentar um Evento',
      'O canal que transmite {liga} te quer na mesa de comentaristas no evento de sábado. Pagam {pago} e você passa a noite vendo lutas de perto.',
      'Colocar o microfone',
      'Não é a minha',
    ],
  },
  'excompaneroRival': {
    'es': [
      'Un Antiguo Compañero de {rival}',
      'Alguien que entrenó años con {rival} te escribe: conoce sus manías en el campamento y te las cuenta por {coste}. No es ilegal, pero tampoco bonito.',
      'Pagar y escuchar',
      'Gano a mi manera',
    ],
    'en': [
      'An Old Teammate of {rival}',
      'Someone who trained for years with {rival} messages you: he knows his habits in camp and will tell you for {coste}. It is not illegal, but it is not pretty either.',
      'Pay and listen',
      'I win my way',
    ],
    'pt': [
      'Um Ex-Companheiro de {rival}',
      'Alguém que treinou anos com {rival} te escreve: conhece as manias dele no camp e te conta por {coste}. Não é ilegal, mas também não é bonito.',
      'Pagar e ouvir',
      'Venço do meu jeito',
    ],
  },
};

// ═══════════════════════════════════════════════════════════════════════════
// NOTAS DE CONSECUENCIA
// ═══════════════════════════════════════════════════════════════════════════

const Map<String, Map<String, String>> _notas = {
  'sinDinero': {
    'es': 'No tienes los {coste} que hacen falta. Lo dejas pasar.',
    'en': 'You do not have the {coste} it takes. You let it go.',
    'pt': 'Você não tem os {coste} necessários. Deixa passar.',
  },
  'ahorras': {
    'es': 'Te quedas con el dinero.',
    'en': 'You keep the money.',
    'pt': 'Você fica com o dinheiro.',
  },
  'tentacionDopaje.a': {
    'es': 'Empieza el ciclo. Durante {dias} días cualquier control puede acabar en positivo.',
    'en': 'The cycle starts. For {dias} days any test could come back positive.',
    'pt': 'Começa o ciclo. Durante {dias} dias qualquer exame pode dar positivo.',
  },
  'tentacionDopaje.b': {
    'es': 'Le dices que no. Lo que tengas, que sea tuyo.',
    'en': 'You say no. Whatever you have, it is yours.',
    'pt': 'Você diz não. O que você tiver, que seja seu.',
  },
  'rivalLesionado.a': {
    'es': 'Tu rival ahora es {nuevo}. La fecha no cambia.',
    'en': 'Your opponent is now {nuevo}. The date stays the same.',
    'pt': 'Seu rival agora é {nuevo}. A data não muda.',
  },
  'rivalLesionado.b': {
    'es': 'La pelea contra {rival} se retrasa {dias} días. Más campamento.',
    'en': 'The fight with {rival} moves {dias} days back. More camp.',
    'pt': 'A luta contra {rival} é adiada {dias} dias. Mais camp.',
  },
  'vasPesado.a': {
    'es': 'Tu rival acepta. La pelea será a peso pactado, {limite}, y no es por ningún cinturón.',
    'en': 'Your opponent agrees. The fight will be at a catchweight, {limite}, with no belt at stake.',
    'pt': 'Seu rival aceita. A luta será em peso combinado, {limite}, sem cinturão em jogo.',
  },
  'vasPesado.b': {
    'es': 'Una semana a dieta de choque: pesas {peso}, y medio kilo de lo perdido es músculo.',
    'en': 'A week of crash dieting: you weigh {peso}, and half a kilo of what you lost is muscle.',
    'pt': 'Uma semana de dieta de choque: você pesa {peso}, e meio quilo do que perdeu é músculo.',
  },
  'tobilloTorcido.a': {
    'es': 'Pierdes unos días de campamento, pero el tobillo se cura.',
    'en': 'You lose a few days of camp, but the ankle heals.',
    'pt': 'Você perde uns dias de camp, mas o tornozelo se cura.',
  },
  'tobilloTorcido.b1': {
    'es': 'El tobillo se resiente y el fisio te para.',
    'en': 'The ankle gives out and the physio shuts you down.',
    'pt': 'O tornozelo não aguenta e o fisio te para.',
  },
  'tobilloTorcido.b2': {
    'es': 'Aguanta. Terminas la semana vendado.',
    'en': 'It holds. You finish the week taped up.',
    'pt': 'Aguenta. Você termina a semana enfaixado.',
  },
  'diaDePrensa.b': {
    'es': 'La promotora no lo olvida.',
    'en': 'The promotion will not forget it.',
    'pt': 'A promoção não esquece.',
  },
  'rivalProvoca.b': {
    'es': 'No le das el gusto.',
    'en': 'You do not give him the satisfaction.',
    'pt': 'Você não dá esse gosto a ele.',
  },
  'peleaUltimaHora.a': {
    'es': 'Pelea firmada contra {rival} dentro de {dias} días.',
    'en': 'Fight signed against {rival} in {dias} days.',
    'pt': 'Luta assinada contra {rival} daqui a {dias} dias.',
  },
  'peleaUltimaHora.b': {
    'es': 'La promotora busca a otro.',
    'en': 'The promotion looks for someone else.',
    'pt': 'A promoção procura outro.',
  },
  'vacaciones.b': {
    'es': 'Ni un día parado.',
    'en': 'Not a single day off.',
    'pt': 'Nem um dia parado.',
  },
  'clasesParticulares.b': {
    'es': 'Las tardes libres te sientan bien.',
    'en': 'The free afternoons do you good.',
    'pt': 'As tardes livres te fazem bem.',
  },
  'criticaEntrevista.b': {
    'es': 'Ni una palabra.',
    'en': 'Not a word.',
    'pt': 'Nem uma palavra.',
  },
  'dosDerrotas.b': {
    'es': 'Volvéis a lo básico y recuperas la confianza.',
    'en': 'You go back to basics and get your confidence back.',
    'pt': 'Vocês voltam ao básico e você recupera a confiança.',
  },
  'novatoPideAyuda.b': {
    'es': 'Mañana será.',
    'en': 'Another day.',
    'pt': 'Fica para amanhã.',
  },
  'consejoVeterano.b': {
    'es': 'Se encoge de hombros.',
    'en': 'He shrugs.',
    'pt': 'Ele dá de ombros.',
  },
  'companeroSeCalienta.a1': {
    'es': 'Te pilla un golpe malo.',
    'en': 'You eat a bad shot.',
    'pt': 'Você toma um golpe feio.',
  },
  'companeroSeCalienta.a2': {
    'es': 'Le paras los pies. El gimnasio entero lo ha visto.',
    'en': 'You put him in his place. The whole gym saw it.',
    'pt': 'Você coloca ele no lugar. A academia inteira viu.',
  },
  'companeroSeCalienta.b': {
    'es': 'El entrenador le baja los humos.',
    'en': 'The coach calms him down.',
    'pt': 'O treinador acalma ele.',
  },
  'rodillasCargadas.b1': {
    'es': 'La rodilla dice basta.',
    'en': 'The knee says enough.',
    'pt': 'O joelho diz chega.',
  },
  'rodillasCargadas.b2': {
    'es': 'Aguantan, de momento.',
    'en': 'They hold, for now.',
    'pt': 'Aguentam, por enquanto.',
  },
  'fotosMarcaLocal.b': {
    'es': 'Buscarán a otro.',
    'en': 'They will find someone else.',
    'pt': 'Vão procurar outro.',
  },
  'cartaHacienda.b1': {
    'es': 'Ganas el recurso: solo pagas al gestor.',
    'en': 'You win the appeal: you only pay the accountant.',
    'pt': 'Você ganha o recurso: só paga o contador.',
  },
  'cartaHacienda.b2': {
    'es': 'Pierdes el recurso y pagas con recargo.',
    'en': 'You lose the appeal and pay a surcharge.',
    'pt': 'Você perde o recurso e paga com multa.',
  },
  'cocheAveriado.a': {
    'es': 'Te lo devuelven en dos días.',
    'en': 'You get it back in two days.',
    'pt': 'Devolvem em dois dias.',
  },
  'cocheAveriado.b': {
    'es': 'Una hora más de viaje cada día.',
    'en': 'An extra hour of travel every day.',
    'pt': 'Uma hora a mais de viagem por dia.',
  },
  'podcast.b': {
    'es': 'Otra vez será.',
    'en': 'Maybe next time.',
    'pt': 'Fica para a próxima.',
  },
  'teleNacional.b': {
    'es': 'Llamarán a otro peleador.',
    'en': 'They will call another fighter.',
    'pt': 'Vão chamar outro lutador.',
  },
  'anuncioNacional.b': {
    'es': 'La marca busca otra cara.',
    'en': 'The brand looks for another face.',
    'pt': 'A marca procura outro rosto.',
  },
  'homenajeCampeon.b': {
    'es': 'Lo celebran sin ti.',
    'en': 'They celebrate without you.',
    'pt': 'Comemoram sem você.',
  },
  'bodaAmigo.b': {
    'es': 'No se lo toma bien.',
    'en': 'He does not take it well.',
    'pt': 'Ele não leva numa boa.',
  },
  'familiaDeVisita.b': {
    'es': 'Te ven entrenar desde la grada y se van.',
    'en': 'They watch you train from the side and leave.',
    'pt': 'Eles te veem treinar da arquibancada e vão embora.',
  },
  'charlaColegio.b': {
    'es': 'Lo entienden.',
    'en': 'They understand.',
    'pt': 'Eles entendem.',
  },
  'ninoHospital.b': {
    'es': 'Te mandan una foto suya con los guantes puestos.',
    'en': 'They send you a photo of him wearing the gloves.',
    'pt': 'Mandam uma foto dele com as luvas.',
  },
  'sparringVisitante.a': {
    'es': 'Sales con la cara caliente y la cabeza llena de cosas nuevas.',
    'en': 'You come out with a warm face and a head full of new things.',
    'pt': 'Você sai com o rosto quente e a cabeça cheia de coisas novas.',
  },
  'sparringVisitante.b': {
    'es': 'Le das las gracias. Otro día será.',
    'en': 'You thank him. Another day.',
    'pt': 'Você agradece. Fica para outro dia.',
  },
  'documentalLocal.b': {
    'es': 'Les dices que mejor otra semana. En el gimnasio lo agradecen.',
    'en': 'You tell them another week would be better. The gym appreciates it.',
    'pt': 'Você diz que é melhor outra semana. Na academia agradecem.',
  },
  'firmasTienda.b': {
    'es': 'Te quedas en casa. La tienda busca a otro.',
    'en': 'You stay at home. The shop finds someone else.',
    'pt': 'Você fica em casa. A loja procura outro.',
  },
  'retoViral.a': {
    'es': 'Ganas por diez burpees. El vídeo da la vuelta al mundo y él sale calvo.',
    'en': 'You win by ten burpees. The video goes around the world and he comes out bald.',
    'pt': 'Você vence por dez burpees. O vídeo roda o mundo e ele sai careca.',
  },
  'retoViral.b': {
    'es': 'Ni contestas. Tus compañeros se ríen un rato a tu costa.',
    'en': 'You do not even reply. Your teammates laugh at you for a while.',
    'pt': 'Você nem responde. Seus companheiros riem um pouco às suas custas.',
  },
  'mudanzaGimnasio.a': {
    'es': 'Cajas, escaleras y una semana rara. Luego, a cinco minutos del gimnasio.',
    'en': 'Boxes, stairs and a strange week. Then, five minutes from the gym.',
    'pt': 'Caixas, escadas e uma semana estranha. Depois, a cinco minutos da academia.',
  },
  'nuevaNutricionista.a': {
    'es': 'Un mes comiendo al gramo. La báscula lo nota.',
    'en': 'A month eating to the gram. The scale notices.',
    'pt': 'Um mês comendo no grama. A balança percebe.',
  },
  'clinicaInfantil.a': {
    'es': 'Veinte chavales imitando tu guardia. Sales con la moral por las nubes.',
    'en': 'Twenty kids copying your guard. You leave with your morale through the roof.',
    'pt': 'Vinte crianças imitando sua guarda. Você sai com a moral lá em cima.',
  },
  'clinicaInfantil.b': {
    'es': 'Fin de semana de sofá. El club lo entiende.',
    'en': 'A weekend on the sofa. The club understands.',
    'pt': 'Fim de semana de sofá. O clube entende.',
  },
  'pullaEnRedes.a': {
    'es': 'Tu respuesta tiene más visitas que su vídeo. La promotora toma nota.',
    'en': 'Your reply gets more views than his video. The promotion takes note.',
    'pt': 'Sua resposta tem mais visualizações que o vídeo dele. A organização anota.',
  },
  'pullaEnRedes.b': {
    'es': 'No le das ni un segundo. Él sigue hablando solo.',
    'en': 'You do not give him a second. He keeps talking to himself.',
    'pt': 'Você não dá nem um segundo. Ele continua falando sozinho.',
  },
  'comentaristaTele.a': {
    'es': 'Una noche entera mirando peleas con otros ojos. Algo se te queda.',
    'en': 'A whole night watching fights with different eyes. Something sticks.',
    'pt': 'Uma noite inteira vendo lutas com outros olhos. Algo fica.',
  },
  'comentaristaTele.b': {
    'es': 'Lo ves desde el sofá, como siempre.',
    'en': 'You watch it from the sofa, as always.',
    'pt': 'Você assiste do sofá, como sempre.',
  },
  'excompaneroRival.a': {
    'es': 'Te cuenta cómo se cansa, a qué hora se viene abajo y qué mano baja. Apuntado.',
    'en': 'He tells you how he tires, when he fades and which hand he drops. Noted.',
    'pt': 'Ele conta como cansa, quando desaba e qual mão abaixa. Anotado.',
  },
  'excompaneroRival.b': {
    'es': 'Le dices que no. Si ganas, que sea limpio.',
    'en': 'You say no. If you win, it will be clean.',
    'pt': 'Você diz não. Se vencer, que seja limpo.',
  },
  'torneoGrappling.invitado': {
    'es': 'Te invitan: no pagas inscripción.',
    'en': 'You are invited: no entry fee.',
    'pt': 'Você foi convidado: não paga inscrição.',
  },
  'torneoGrappling.inscripcion': {
    'es': 'La inscripción cuesta {coste}.',
    'en': 'Entry costs {coste}.',
    'pt': 'A inscrição custa {coste}.',
  },
  'torneoGrappling.b': {
    'es': 'Lo ves por internet desde el sofá.',
    'en': 'You watch it online from the sofa.',
    'pt': 'Você assiste pela internet do sofá.',
  },
};
