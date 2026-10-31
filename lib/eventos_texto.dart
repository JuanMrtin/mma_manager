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
  'polemicaRedes': {
    'es': [
      'Polémica en Redes',
      'Un rival del top 10 insulta a tu equipo en redes. La prensa espera tu respuesta.',
      'Contestarle con todo',
      'Ignorarlo y entrenar',
    ],
    'en': [
      'Social Media Storm',
      'A top-10 rival insults your team online. The press is waiting for your answer.',
      'Fire back at him',
      'Ignore it and train',
    ],
    'pt': [
      'Polêmica nas Redes',
      'Um rival do top 10 insulta sua equipe nas redes. A imprensa espera sua resposta.',
      'Responder com tudo',
      'Ignorar e treinar',
    ],
  },
  'podcast': {
    'es': [
      'Invitación a Podcast de MMA',
      'El mayor podcast de MMA en español quiere entrevistarte una tarde entera.',
      'Aceptar la entrevista',
      'Declinar — no es el momento',
    ],
    'en': [
      'MMA Podcast Invitation',
      'The biggest MMA podcast around wants you for a full afternoon interview.',
      'Take the interview',
      'Turn it down — bad timing',
    ],
    'pt': [
      'Convite para Podcast de MMA',
      'O maior podcast de MMA quer te entrevistar uma tarde inteira.',
      'Aceitar a entrevista',
      'Recusar — não é a hora',
    ],
  },
  'videoViral': {
    'es': [
      'Vídeo Viral',
      'Un clip tuyo entrenando se hace viral. Miles de personas descubren quién eres.',
      'Publicar un agradecimiento',
      'Ignorarlo — el trabajo habla solo',
    ],
    'en': [
      'Gone Viral',
      'A clip of you training blows up. Thousands of people just found out who you are.',
      'Post a thank you',
      'Ignore it — the work speaks for itself',
    ],
    'pt': [
      'Vídeo Viral',
      'Um clipe seu treinando viraliza. Milhares de pessoas descobrem quem você é.',
      'Publicar um agradecimento',
      'Ignorar — o trabalho fala sozinho',
    ],
  },
  'apodoMeme': {
    'es': [
      'Tu Apodo se Convierte en Meme',
      'Alguien ha hecho un montaje con tu apodo y no para de circular. Medio internet se ríe; la otra mitad quiere camisetas.',
      'Seguirle el juego y venderlas',
      'Cortarlo — no soy un payaso',
    ],
    'en': [
      'Your Nickname Becomes a Meme',
      'Someone made an edit with your nickname and it will not stop spreading. Half the internet is laughing; the other half wants shirts.',
      'Play along and sell them',
      'Shut it down — I am not a clown',
    ],
    'pt': [
      'Seu Apelido Virou Meme',
      'Alguém fez uma montagem com seu apelido e não para de circular. Metade da internet ri; a outra metade quer camisetas.',
      'Entrar na brincadeira e vender',
      'Cortar — não sou palhaço',
    ],
  },
  'provocacionRival': {
    'es': [
      'Provocación del Rival',
      'Tu próximo rival publica un clip tuyo perdiendo: "Así va a terminar esto el sábado."',
      'Responder y subir la apuesta',
      'Silencio — que hable la jaula',
    ],
    'en': [
      'The Rival Talks',
      'Your next opponent posts a clip of you losing: "This is how Saturday ends."',
      'Answer and raise the stakes',
      'Say nothing — let the cage talk',
    ],
    'pt': [
      'Provocação do Rival',
      'Seu próximo rival publica um clipe seu perdendo: "É assim que sábado vai terminar."',
      'Responder e subir a aposta',
      'Silêncio — que fale o cage',
    ],
  },
  'planFiltrado': {
    'es': [
      'Se Filtra tu Plan de Pelea',
      'Alguien de dentro ha soltado detalles de tu preparación. Tu rival ya sabe por dónde vas a ir.',
      'Cambiar el plan entero (tiempo y cabeza)',
      'Seguir igual — que lo sepan',
    ],
    'en': [
      'Your Game Plan Leaks',
      'Someone on the inside gave away details of your camp. Your opponent knows what is coming.',
      'Rebuild the whole plan (time and focus)',
      'Stick with it — let them know',
    ],
    'pt': [
      'Seu Plano de Luta Vaza',
      'Alguém de dentro soltou detalhes da sua preparação. Seu rival já sabe por onde você vai.',
      'Mudar o plano inteiro (tempo e cabeça)',
      'Seguir igual — que saibam',
    ],
  },
  'reportajeBarrio': {
    'es': [
      'Reportaje sobre tu Barrio',
      'Un periodista quiere hacer un reportaje sobre de dónde vienes. Va a remover cosas que no cuentas nunca.',
      'Abrirte del todo',
      'Solo lo deportivo',
    ],
    'en': [
      'A Story About Where You Grew Up',
      'A journalist wants to write about where you come from. It will dig up things you never talk about.',
      'Open up completely',
      'Keep it to the fighting',
    ],
    'pt': [
      'Reportagem sobre seu Bairro',
      'Um jornalista quer fazer uma reportagem sobre de onde você vem. Vai mexer em coisas que você nunca conta.',
      'Se abrir por completo',
      'Só o lado esportivo',
    ],
  },
  'videoAntiguo': {
    'es': [
      'Vídeo Antiguo Comprometido',
      'Aparece un vídeo tuyo de hace años diciendo tonterías de crío. Se está compartiendo.',
      'Salir y pedir perdón',
      'No entrar al trapo',
    ],
    'en': [
      'An Old Video Surfaces',
      'A video of you from years ago talking nonsense as a kid turns up. It is going around.',
      'Come out and apologise',
      'Do not take the bait',
    ],
    'pt': [
      'Vídeo Antigo Comprometedor',
      'Aparece um vídeo seu de anos atrás falando bobagem de moleque. Está circulando.',
      'Vir a público e pedir desculpa',
      'Não entrar na provocação',
    ],
  },
  'comentarEvento': {
    'es': [
      'Te Ofrecen Comentar un Evento',
      'Una cadena quiere que comentes las peleas del sábado como analista invitado.',
      'Aceptar (\\\$1.800)',
      'Rechazar — ese día entreno',
    ],
    'en': [
      'Offered a Commentary Seat',
      'A network wants you on the desk for Saturday as a guest analyst.',
      'Accept (\\\$1,800)',
      'Turn it down — I train that day',
    ],
    'pt': [
      'Convite para Comentar um Evento',
      'Um canal quer você comentando as lutas de sábado como analista convidado.',
      'Aceitar (\\\$1.800)',
      'Recusar — nesse dia eu treino',
    ],
  },
  'anuncioSpot': {
    'es': [
      'Grabación de un Anuncio',
      'Tu patrocinador quiere que grabes un spot. Pagan \\\$5.000 pero te comes dos días.',
      'Aceptar (\\\$5.000)',
      'Rechazar y entrenar',
    ],
    'en': [
      'Shooting a Commercial',
      'Your sponsor wants you in a spot. It pays \\\$5,000 but it eats two days.',
      'Accept (\\\$5,000)',
      'Turn it down and train',
    ],
    'pt': [
      'Gravação de um Comercial',
      'Seu patrocinador quer que você grave um comercial. Pagam \\\$5.000 mas custam dois dias.',
      'Aceitar (\\\$5.000)',
      'Recusar e treinar',
    ],
  },
  'clasesParticulares': {
    'es': [
      'Clases Particulares',
      'Un par de aficionados con dinero quieren clases privadas contigo los fines de semana.',
      'Dar las clases (\\\$1.200/mes)',
      'No — el finde es para recuperar',
    ],
    'en': [
      'Private Lessons',
      'A couple of well-off hobbyists want private sessions with you at weekends.',
      'Take them on (\\\$1,200/month)',
      'No — weekends are for recovering',
    ],
    'pt': [
      'Aulas Particulares',
      'Uns amadores com dinheiro querem aulas particulares com você nos fins de semana.',
      'Dar as aulas (\\\$1.200/mês)',
      'Não — o fim de semana é para recuperar',
    ],
  },
  'suenoRoto': {
    'es': [
      'No Puedes Dormir',
      'Llevas tres noches mirando el techo. La pelea se te ha metido en la cabeza y no sale.',
      'Ir al médico a por algo',
      'Aguantar — ya pasará',
    ],
    'en': [
      'You Cannot Sleep',
      'Three nights staring at the ceiling. The fight got into your head and it will not leave.',
      'See a doctor for something',
      'Ride it out — it will pass',
    ],
    'pt': [
      'Você Não Consegue Dormir',
      'Faz três noites olhando para o teto. A luta entrou na sua cabeça e não sai.',
      'Ir ao médico atrás de algo',
      'Aguentar — vai passar',
    ],
  },
  'marcaLocal': {
    'es': [
      'Oferta de Marca Local',
      'Una marca de ropa local te paga {cash} por salir en sus redes con su logo. Rápido y sin líos.',
      'Aceptar el trato',
      'Rechazar — no es mi estilo',
    ],
    'en': [
      'Local Brand Offer',
      'A local clothing brand pays you {cash} to wear their logo on their socials. Quick and clean.',
      'Take the deal',
      'Turn it down — not my style',
    ],
    'pt': [
      'Oferta de Marca Local',
      'Uma marca de roupa local te paga {cash} para aparecer nas redes deles com a logo. Rápido e sem complicação.',
      'Aceitar o acordo',
      'Recusar — não é meu estilo',
    ],
  },
  'clinicaMma': {
    'es': [
      'Oportunidad de Negocio',
      'Un inversor te propone montar una clínica de MMA. Él pone el local, tú la imagen y \\\$8.000.',
      'Invertir \\\$8.000',
      'Pasar — ahora no',
    ],
    'en': [
      'A Business Opportunity',
      'An investor wants to open an MMA clinic with you. He puts up the space, you put up the name and \\\$8,000.',
      'Invest \\\$8,000',
      'Pass — not right now',
    ],
    'pt': [
      'Oportunidade de Negócio',
      'Um investidor propõe montar uma clínica de MMA. Ele entra com o espaço, você com a imagem e \\\$8.000.',
      'Investir \\\$8.000',
      'Passar — agora não',
    ],
  },
  'cartaHacienda': {
    'es': [
      'Carta de Hacienda',
      'Te reclaman {deuda} de las bolsas del año pasado. No es negociable, solo es cuestión de cuándo.',
      'Pagar ahora y olvidarlo',
      'Aplazarlo y seguir a lo mío',
    ],
    'en': [
      'A Letter From the Taxman',
      'They want {deuda} from last year\'s purses. It is not negotiable, only a question of when.',
      'Pay now and forget it',
      'Put it off and get on with it',
    ],
    'pt': [
      'Carta da Receita',
      'Cobram {deuda} das bolsas do ano passado. Não é negociável, é só questão de quando.',
      'Pagar agora e esquecer',
      'Adiar e seguir na minha',
    ],
  },
  'companeroPideDinero': {
    'es': [
      'Un Compañero te Pide Dinero',
      'Un compañero del gym está sin blanca y no puede pagar la mensualidad. Te pide \\\$800.',
      'Prestárselos',
      'No puedo — lo siento',
    ],
    'en': [
      'A Teammate Asks for Money',
      'A guy from the gym is broke and cannot cover his monthly fee. He asks you for \\\$800.',
      'Lend it to him',
      'I cannot — sorry',
    ],
    'pt': [
      'Um Companheiro te Pede Dinheiro',
      'Um parceiro da academia está duro e não consegue pagar a mensalidade. Te pede \\\$800.',
      'Emprestar',
      'Não posso — sinto muito',
    ],
  },
  'robanCoche': {
    'es': [
      'Te Roban el Coche',
      'Te han reventado el coche en la puerta del gym. Dentro estaba todo tu material.',
      'Reponerlo todo (\\\$2.500)',
      'Apañarse con material prestado',
    ],
    'en': [
      'Your Car Gets Broken Into',
      'They smashed your car right outside the gym. All your gear was inside.',
      'Replace everything (\\\$2,500)',
      'Make do with borrowed gear',
    ],
    'pt': [
      'Arrombam seu Carro',
      'Arrombaram seu carro na porta da academia. Todo o seu material estava dentro.',
      'Repor tudo (\\\$2.500)',
      'Se virar com material emprestado',
    ],
  },
  'tentacionCoche': {
    'es': [
      'La Tentación del Coche',
      'Por primera vez tienes dinero de verdad en la cuenta. El concesionario te está esperando.',
      'Comprártelo (\\\$45.000)',
      'Guardarlo — esto no dura siempre',
    ],
    'en': [
      'The Car You Always Wanted',
      'For the first time there is real money in your account. The dealership is waiting.',
      'Buy it (\\\$45,000)',
      'Save it — this does not last forever',
    ],
    'pt': [
      'A Tentação do Carro',
      'Pela primeira vez você tem dinheiro de verdade na conta. A concessionária está esperando.',
      'Comprar (\\\$45.000)',
      'Guardar — isso não dura para sempre',
    ],
  },
  'prestamoTurbio': {
    'es': [
      'Un Préstamo con Mala Pinta',
      'Un tipo del barrio te ofrece \\\$6.000 sin papeles. "Ya me lo devolverás cuando cobres."',
      'Cogerlo — necesito el dinero',
      'Ni loco',
    ],
    'en': [
      'A Loan That Smells Wrong',
      'A guy from the neighbourhood offers you \\\$6,000, no paperwork. "Pay me back when you get paid."',
      'Take it — I need the money',
      'Not a chance',
    ],
    'pt': [
      'Um Empréstimo Suspeito',
      'Um cara do bairro te oferece \\\$6.000 sem papel nenhum. "Me devolve quando receber."',
      'Pegar — preciso do dinheiro',
      'Nem morto',
    ],
  },
  'seminarioLegendario': {
    'es': [
      'Seminario Legendario',
      'Un excampeón da un seminario cerrado en tu ciudad. La entrada cuesta \\\$3.000.',
      'Pagar y asistir',
      'Demasiado caro',
    ],
    'en': [
      'A Legend Runs a Seminar',
      'A former champion is running a closed seminar in your city. A seat costs \\\$3,000.',
      'Pay and go',
      'Too expensive',
    ],
    'pt': [
      'Seminário Lendário',
      'Um ex-campeão dá um seminário fechado na sua cidade. A entrada custa \\\$3.000.',
      'Pagar e ir',
      'Caro demais',
    ],
  },
  'entrenoExtremo': {
    'es': [
      'Entrenamiento Extremo',
      'Tu preparador te propone una sesión infernal tipo Navy SEAL. Vas a saber dónde está tu techo.',
      'Aceptar el castigo',
      'Rechazar — no compensa',
    ],
    'en': [
      'Extreme Session',
      'Your coach proposes a brutal Navy SEAL style session. You will find out where your ceiling is.',
      'Take the punishment',
      'Turn it down — not worth it',
    ],
    'pt': [
      'Treino Extremo',
      'Seu preparador propõe uma sessão infernal estilo Navy SEAL. Você vai descobrir onde está seu limite.',
      'Aceitar o castigo',
      'Recusar — não compensa',
    ],
  },
  'sustoSparring': {
    'es': [
      'Susto en el Sparring',
      'Tu compañero te conecta un golpe limpio que te hace ver las estrellas.',
      'Parar y recuperarse',
      'Seguir apretando',
    ],
    'en': [
      'A Scare in Sparring',
      'Your partner catches you clean and the lights flicker for a second.',
      'Stop and recover',
      'Keep pushing',
    ],
    'pt': [
      'Susto no Sparring',
      'Seu parceiro acerta um golpe limpo que te faz ver estrelas.',
      'Parar e se recuperar',
      'Continuar apertando',
    ],
  },
  'campAltura': {
    'es': [
      'Campamento en Altura',
      'Te ofrecen tres semanas de preparación en altitud. Es duro y caro (\\\$4.000), pero el motor cambia.',
      'Subir a la montaña',
      'Preparación normal',
    ],
    'en': [
      'Altitude Camp',
      'You are offered three weeks of altitude training. Hard and expensive (\\\$4,000), but it builds an engine.',
      'Head up the mountain',
      'Normal camp',
    ],
    'pt': [
      'Camp em Altitude',
      'Oferecem três semanas de preparação em altitude. É duro e caro (\\\$4.000), mas o motor muda.',
      'Subir a montanha',
      'Preparação normal',
    ],
  },
  'excampeonGuantes': {
    'es': [
      'Un Excampeón te Invita a Rodar Guantes',
      'Un veterano retirado con el cinturón en casa te invita a un par de asaltos. Sin cámaras.',
      'Aceptar — se aprende peleando',
      'Declinar — no tengo nada que demostrar',
    ],
    'en': [
      'A Former Champion Invites You to Roll',
      'A retired veteran with a belt at home invites you for a couple of rounds. No cameras.',
      'Accept — you learn by fighting',
      'Decline — I have nothing to prove',
    ],
    'pt': [
      'Um Ex-Campeão te Chama para Trocar',
      'Um veterano aposentado com cinturão em casa te convida para uns rounds. Sem câmeras.',
      'Aceitar — se aprende lutando',
      'Recusar — não tenho nada a provar',
    ],
  },
  'crossBoxeo': {
    'es': [
      'Cross-Training de Boxeo',
      'Un gimnasio de boxeo puro te abre las puertas un mes. Solo manos, nada de suelo.',
      'Meterme de lleno',
      'Prefiero no descuidar el resto',
    ],
    'en': [
      'Boxing Cross-Training',
      'A pure boxing gym opens its doors to you for a month. Hands only, no ground work.',
      'Dive in',
      'I would rather not neglect the rest',
    ],
    'pt': [
      'Cross-Training de Boxe',
      'Uma academia de boxe puro te abre as portas por um mês. Só mãos, nada de chão.',
      'Entrar de cabeça',
      'Prefiro não descuidar do resto',
    ],
  },
  'seleccionGrappling': {
    'es': [
      'Llamada de la Selección de Grappling',
      'Te convocan para el campeonato nacional de grappling. Sin golpes, solo lucha.',
      'Competir',
      'Centrarme en el MMA',
    ],
    'en': [
      'The Grappling Team Calls',
      'You are called up for the national grappling championship. No strikes, just wrestling.',
      'Compete',
      'Focus on MMA',
    ],
    'pt': [
      'Chamada da Seleção de Grappling',
      'Você é convocado para o campeonato nacional de grappling. Sem golpes, só luta.',
      'Competir',
      'Focar no MMA',
    ],
  },
  'especialistaTdd': {
    'es': [
      'Especialista en Defensa de Derribo',
      'Un entrenador de lucha libre pasa por tu ciudad y da clases sueltas a \\\$1.500.',
      'Contratar sus sesiones',
      'Ya me defiendo bien',
    ],
    'en': [
      'Takedown Defence Specialist',
      'A wrestling coach is passing through town and gives one-off sessions for \\\$1,500.',
      'Book the sessions',
      'I defend well enough already',
    ],
    'pt': [
      'Especialista em Defesa de Queda',
      'Um treinador de wrestling passa pela sua cidade e dá aulas avulsas por \\\$1.500.',
      'Contratar as sessões',
      'Já me defendo bem',
    ],
  },
  'fisioConfianza': {
    'es': [
      'Fisioterapeuta de Confianza',
      'Un fisio con buena fama te ofrece un ciclo de descarga por \\\$2.000.',
      'Contratarlo',
      'Aguantar así',
    ],
    'en': [
      'A Physio You Can Trust',
      'A well-regarded physio offers you a full recovery cycle for \\\$2,000.',
      'Hire him',
      'Push through as I am',
    ],
    'pt': [
      'Fisioterapeuta de Confiança',
      'Um fisio com boa fama te oferece um ciclo de recuperação por \\\$2.000.',
      'Contratar',
      'Aguentar assim',
    ],
  },
  'crioterapia': {
    'es': [
      'Crioterapia y Cámara Hiperbárica',
      'El centro de recuperación de moda ofrece un bono de \\\$1.200. Los que lo usan juran por él.',
      'Comprar el bono',
      'Hielo y dormir, como siempre',
    ],
    'en': [
      'Cryotherapy and Hyperbaric Chamber',
      'The recovery centre everyone talks about offers a \\\$1,200 package. The people who use it swear by it.',
      'Buy the package',
      'Ice and sleep, like always',
    ],
    'pt': [
      'Crioterapia e Câmara Hiperbárica',
      'O centro de recuperação da moda oferece um pacote de \\\$1.200. Quem usa jura por ele.',
      'Comprar o pacote',
      'Gelo e dormir, como sempre',
    ],
  },
  'campEnCiudad': {
    'es': [
      'Invitación a Entrenar en {ciudad}',
      'Un equipo de élite en {ciudad} te invita dos semanas. El viaje sale de tu bolsillo: \\\$3.000.',
      'Ir — la experiencia no tiene precio',
      'Quedarme con mi rutina',
    ],
    'en': [
      'Invited to Train in {ciudad}',
      'An elite team in {ciudad} invites you for two weeks. The trip comes out of your pocket: \\\$3,000.',
      'Go — you cannot buy that experience',
      'Stay with my routine',
    ],
    'pt': [
      'Convite para Treinar em {ciudad}',
      'Uma equipe de elite em {ciudad} te convida por duas semanas. A viagem sai do seu bolso: \\\$3.000.',
      'Ir — a experiência não tem preço',
      'Ficar na minha rotina',
    ],
  },
  'psicologo': {
    'es': [
      'Psicólogo Deportivo',
      'Un psicólogo especializado en deportes de contacto te ofrece trabajar la cabeza. \\\$1.500 el ciclo.',
      'Empezar las sesiones',
      'Eso no es para mí',
    ],
    'en': [
      'Sports Psychologist',
      'A psychologist who works with combat athletes offers to work on your head. \\\$1,500 for the block.',
      'Start the sessions',
      'That is not for me',
    ],
    'pt': [
      'Psicólogo Esportivo',
      'Um psicólogo especializado em esportes de combate oferece trabalhar sua cabeça. \\\$1.500 o ciclo.',
      'Começar as sessões',
      'Isso não é para mim',
    ],
  },
  'nutricionistaNuevo': {
    'es': [
      'Nutricionista Nuevo',
      'Te presentan a un nutricionista que trabaja con peleadores de élite. \\\$900 al mes.',
      'Contratarlo',
      'Sé lo que como',
    ],
    'en': [
      'A New Nutritionist',
      'You are introduced to a nutritionist who works with elite fighters. \\\$900 a month.',
      'Hire him',
      'I know what I eat',
    ],
    'pt': [
      'Nutricionista Novo',
      'Te apresentam um nutricionista que trabalha com lutadores de elite. \\\$900 por mês.',
      'Contratar',
      'Eu sei o que como',
    ],
  },
  'suplementosDudosos': {
    'es': [
      'Suplementos de Dudosa Procedencia',
      'Un comercial te regala un lote "que no da positivo, tranquilo". Todos en el gym lo miran de reojo.',
      'Probarlos',
      'Tirarlos a la basura',
    ],
    'en': [
      'Supplements From Nowhere',
      'A rep gives you a batch that "will not test positive, relax". Everyone at the gym eyes it sideways.',
      'Try them',
      'Throw them in the bin',
    ],
    'pt': [
      'Suplementos de Origem Duvidosa',
      'Um vendedor te dá um lote "que não dá positivo, relaxa". Todo mundo na academia olha de lado.',
      'Experimentar',
      'Jogar no lixo',
    ],
  },
  'gimnasioRoto': {
    'es': [
      'Se Rompe el Gimnasio',
      'Una tubería ha reventado y el tatami está inservible. El dueño pide \\\$1.000 a cada uno para arreglarlo ya.',
      'Poner el dinero',
      'Que lo arregle él',
    ],
    'en': [
      'The Gym Floods',
      'A pipe burst and the mats are ruined. The owner asks everyone for \\\$1,000 to fix it now.',
      'Put the money in',
      'Let him fix it himself',
    ],
    'pt': [
      'A Academia Quebra',
      'Um cano estourou e o tatame está inutilizável. O dono pede \\\$1.000 de cada um para consertar já.',
      'Entrar com o dinheiro',
      'Que ele conserte',
    ],
  },
  'tormentaGym': {
    'es': [
      'Tormenta: el Gym Cierra',
      'Temporal de aviso rojo. El gym echa el cierre y nadie sale de casa esta semana.',
      'Entrenar en casa como sea',
      'Aprovechar para descansar',
    ],
    'en': [
      'Storm: the Gym Shuts',
      'Red weather warning. The gym closes and nobody leaves the house this week.',
      'Train at home somehow',
      'Take the chance to rest',
    ],
    'pt': [
      'Tempestade: a Academia Fecha',
      'Alerta vermelho de temporal. A academia fecha e ninguém sai de casa esta semana.',
      'Treinar em casa de qualquer jeito',
      'Aproveitar para descansar',
    ],
  },
  'intoxicacion': {
    'es': [
      'Intoxicación Alimentaria',
      'Cenaste marisco en mal estado. Llevas dos días sin salir del baño.',
      'Ir al hospital (\\\$1.000)',
      'Aguantar en casa',
    ],
    'en': [
      'Food Poisoning',
      'Bad seafood for dinner. You have not left the bathroom in two days.',
      'Go to hospital (\\\$1,000)',
      'Ride it out at home',
    ],
    'pt': [
      'Intoxicação Alimentar',
      'Você jantou frutos do mar estragados. Faz dois dias que não sai do banheiro.',
      'Ir ao hospital (\\\$1.000)',
      'Aguentar em casa',
    ],
  },
  'accidenteCasa': {
    'es': [
      'Accidente Tonto en Casa',
      'Resbalón en la ducha. Nada roto, pero el hombro se ha quejado.',
      'Parar unos días y curarlo bien',
      'Seguir entrenando y ya se pasará',
    ],
    'en': [
      'A Stupid Accident at Home',
      'You slipped in the shower. Nothing broken, but the shoulder complained.',
      'Stop a few days and treat it properly',
      'Keep training, it will pass',
    ],
    'pt': [
      'Acidente Bobo em Casa',
      'Escorregão no chuveiro. Nada quebrado, mas o ombro reclamou.',
      'Parar uns dias e tratar direito',
      'Continuar treinando, vai passar',
    ],
  },
  'viejaLesion': {
    'es': [
      'Vieja Lesión que Molesta',
      'Esa lesión de siempre vuelve a dar señales justo antes del camp.',
      'Revisión médica (\\\$2.000)',
      'Aguantar y entrenar',
    ],
    'en': [
      'An Old Injury Wakes Up',
      'That same old injury starts talking again right before camp.',
      'Get it looked at (\\\$2,000)',
      'Grit your teeth and train',
    ],
    'pt': [
      'Lesão Antiga Incomodando',
      'Aquela lesão de sempre volta a dar sinais bem antes do camp.',
      'Fazer exame médico (\\\$2.000)',
      'Aguentar e treinar',
    ],
  },
  'corteInfernal': {
    'es': [
      'Corte de Peso Infernal',
      'Vas cuatro kilos por encima a dos semanas del pesaje. El nutricionista quiere meter mano ya.',
      'Corte agresivo y rápido',
      'Bajar poco a poco aunque llegue justo',
    ],
    'en': [
      'A Brutal Weight Cut',
      'You are four kilos over with two weeks to the weigh-in. The nutritionist wants to act now.',
      'Cut hard and fast',
      'Come down slowly even if it is tight',
    ],
    'pt': [
      'Corte de Peso Infernal',
      'Você está quatro quilos acima a duas semanas da pesagem. O nutricionista quer agir já.',
      'Corte agressivo e rápido',
      'Descer aos poucos mesmo chegando no limite',
    ],
  },
  'catchweight': {
    'es': [
      'La Promotora Pide un Catchweight',
      'Tu rival no ha dado el peso. Te proponen pelear en un peso pactado, con él más pesado.',
      'Aceptar el catchweight (+\\\$4.000)',
      'Exigir que dé el peso o no hay pelea',
    ],
    'en': [
      'The Promotion Asks for a Catchweight',
      'Your opponent missed weight. They offer a catchweight bout, with him heavier.',
      'Take the catchweight (+\\\$4,000)',
      'He makes weight or there is no fight',
    ],
    'pt': [
      'A Promoção Pede um Catchweight',
      'Seu rival não bateu o peso. Propõem lutar em peso casado, com ele mais pesado.',
      'Aceitar o catchweight (+\\\$4.000)',
      'Exigir que bata o peso ou não tem luta',
    ],
  },
  'antidopaje5am': {
    'es': [
      'Control Antidopaje a las 5 AM',
      'Aparecen agentes en tu puerta de madrugada para sacarte sangre. Estás limpio, pero adiós al sueño.',
      'Cooperar sin rechistar',
      'Quejarte públicamente',
    ],
    'en': [
      'Drug Test at 5 AM',
      'Testers show up at your door before dawn to draw blood. You are clean, but there goes the sleep.',
      'Cooperate without a word',
      'Complain publicly',
    ],
    'pt': [
      'Antidoping às 5 da Manhã',
      'Agentes aparecem na sua porta de madrugada para colher sangue. Você está limpo, mas adeus ao sono.',
      'Cooperar sem reclamar',
      'Reclamar publicamente',
    ],
  },
  'cenaFamiliar': {
    'es': [
      'Cena Familiar',
      'Tu familia lleva semanas sin verte. Te invitan a cenar esta noche.',
      'Ir a cenar',
      'Pasar — estoy en camp',
    ],
    'en': [
      'Family Dinner',
      'Your family has not seen you in weeks. They invite you over tonight.',
      'Go to dinner',
      'Skip it — I am in camp',
    ],
    'pt': [
      'Jantar em Família',
      'Sua família não te vê há semanas. Te chamam para jantar hoje.',
      'Ir jantar',
      'Passar — estou em camp',
    ],
  },
  'parejaPideTiempo': {
    'es': [
      'Tu Pareja Pide Tiempo',
      'Tu pareja quiere un par de días juntos. El gimnasio puede esperar. O no.',
      'Ceder y desconectar',
      'La carrera va primero',
    ],
    'en': [
      'Your Partner Wants Time',
      'Your partner wants a couple of days together. The gym can wait. Or can it.',
      'Give in and switch off',
      'The career comes first',
    ],
    'pt': [
      'Seu Par Pede Tempo',
      'Seu par quer uns dias juntos. A academia pode esperar. Ou não.',
      'Ceder e desligar',
      'A carreira vem primeiro',
    ],
  },
  'cumpleanos': {
    'es': [
      'Tu Cumpleaños',
      'Tus amigos han montado algo. Llevas ocho meses sin salir de casa que no sea para entrenar.',
      'Salir una noche',
      'Cena tranquila y a dormir',
    ],
    'en': [
      'Your Birthday',
      'Your friends put something together. You have not left the house in eight months except to train.',
      'Go out for one night',
      'Quiet dinner and bed',
    ],
    'pt': [
      'Seu Aniversário',
      'Seus amigos organizaram algo. Faz oito meses que você só sai de casa para treinar.',
      'Sair uma noite',
      'Jantar tranquilo e dormir',
    ],
  },
  'hermanoQuiereEntrenar': {
    'es': [
      'Tu Hermano Pequeño Quiere Entrenar',
      'Tiene 15 años y quiere ser como tú. Tu madre no lo ve claro.',
      'Meterlo en el gym y guiarlo yo',
      'Que espere a ser mayor',
    ],
    'en': [
      'Your Little Brother Wants to Train',
      'He is fifteen and wants to be you. Your mother is not convinced.',
      'Bring him in and guide him myself',
      'He can wait until he is older',
    ],
    'pt': [
      'Seu Irmão Mais Novo Quer Treinar',
      'Ele tem 15 anos e quer ser como você. Sua mãe não gosta da ideia.',
      'Levar para a academia e orientar eu mesmo',
      'Que espere ficar mais velho',
    ],
  },
  'cartaFan': {
    'es': [
      'Carta de un Fan',
      'Un chaval de 14 años te escribe: "Empecé por ti. Cuando pierdo pienso en que tú tampoco te rendiste."',
      'Responderle en público',
      'Guardárselo — es íntimo',
    ],
    'en': [
      'A Letter From a Fan',
      'A fourteen-year-old writes: "I started because of you. When I lose I remember you never quit either."',
      'Answer him publicly',
      'Keep it private — it is personal',
    ],
    'pt': [
      'Carta de um Fã',
      'Um garoto de 14 anos escreve: "Comecei por sua causa. Quando perco lembro que você também não desistiu."',
      'Responder em público',
      'Guardar para si — é íntimo',
    ],
  },
  'charlaColegio': {
    'es': [
      'Charla en un Colegio',
      'Un instituto de tu barrio te pide que hables con los chavales. No pagan nada.',
      'Ir a dar la charla',
      'No tengo tiempo',
    ],
    'en': [
      'A Talk at a School',
      'A school in your neighbourhood asks you to speak to the kids. There is no money in it.',
      'Go and give the talk',
      'I have no time',
    ],
    'pt': [
      'Palestra em uma Escola',
      'Uma escola do seu bairro pede que você fale com os alunos. Não pagam nada.',
      'Ir dar a palestra',
      'Não tenho tempo',
    ],
  },
  'hospitalInfantil': {
    'es': [
      'Visita a un Hospital Infantil',
      'Una fundación te invita a pasar la tarde con niños ingresados.',
      'Ir',
      'Otro día será',
    ],
    'en': [
      'Visiting a Children\'s Hospital',
      'A foundation invites you to spend the afternoon with kids on the ward.',
      'Go',
      'Another day',
    ],
    'pt': [
      'Visita a um Hospital Infantil',
      'Uma fundação te convida para passar a tarde com crianças internadas.',
      'Ir',
      'Fica para outro dia',
    ],
  },
  'peleaDeBar': {
    'es': [
      'Pelea de Bar',
      'Un borracho te empuja en un pub y no para. Todo el mundo mira.',
      'Controlarlo sin hacerle daño',
      'Irse de ahí',
    ],
    'en': [
      'Trouble in a Bar',
      'A drunk shoves you in a pub and will not stop. Everyone is watching.',
      'Hold him down without hurting him',
      'Walk out',
    ],
    'pt': [
      'Briga de Bar',
      'Um bêbado te empurra num bar e não para. Todo mundo olhando.',
      'Controlar sem machucar',
      'Ir embora dali',
    ],
  },
  'hollywood': {
    'es': [
      'Oportunidad de Hollywood',
      'Te ofrecen ser el villano de una película de acción. \\\$15.000 y tres semanas de rodaje.',
      'Aceptar (\\\$15.000)',
      'Rechazar — foco en el MMA',
    ],
    'en': [
      'A Shot at Hollywood',
      'They offer you the villain role in an action film. \\\$15,000 and three weeks of shooting.',
      'Accept (\\\$15,000)',
      'Turn it down — focus on MMA',
    ],
    'pt': [
      'Oportunidade em Hollywood',
      'Te oferecem o papel de vilão em um filme de ação. \\\$15.000 e três semanas de gravação.',
      'Aceitar (\\\$15.000)',
      'Recusar — foco no MMA',
    ],
  },
  'documentalCarrera': {
    'es': [
      'Documental sobre tu Carrera',
      'Una productora quiere seguirte un mes con cámaras. "Tu historia merece contarse."',
      'Aceptar',
      'Declinar',
    ],
    'en': [
      'A Documentary About You',
      'A production company wants to follow you for a month. "Your story deserves telling."',
      'Accept',
      'Decline',
    ],
    'pt': [
      'Documentário sobre sua Carreira',
      'Uma produtora quer te seguir por um mês com câmeras. "Sua história merece ser contada."',
      'Aceitar',
      'Recusar',
    ],
  },
  'realityShow': {
    'es': [
      'Un Reality Show te Quiere',
      'Un programa de convivencia te ofrece \\\$20.000 por seis semanas encerrado. Cero entrenamiento serio.',
      'Firmar (\\\$20.000)',
      'Ni hablar',
    ],
    'en': [
      'A Reality Show Wants You',
      'A housemate show offers \\\$20,000 for six weeks locked inside. No serious training at all.',
      'Sign (\\\$20,000)',
      'No chance',
    ],
    'pt': [
      'Um Reality Show te Quer',
      'Um programa de confinamento oferece \\\$20.000 por seis semanas trancado. Zero treino sério.',
      'Assinar (\\\$20.000)',
      'Nem pensar',
    ],
  },
  'videojuegoLicencia': {
    'es': [
      'Un Videojuego Quiere tu Licencia',
      'Un estudio quiere meterte en su juego de MMA. Pagan \\\$7.000 por los derechos de imagen.',
      'Firmar la cesión',
      'No cedo mi imagen',
    ],
    'en': [
      'A Video Game Wants Your Likeness',
      'A studio wants you in their MMA game. They pay \\\$7,000 for the image rights.',
      'Sign the release',
      'I do not sign away my image',
    ],
    'pt': [
      'Um Videogame Quer sua Licença',
      'Um estúdio quer te colocar no jogo de MMA deles. Pagam \\\$7.000 pelos direitos de imagem.',
      'Assinar a cessão',
      'Não cedo minha imagem',
    ],
  },
  'otroAgente': {
    'es': [
      'Otro Agente Toca a tu Puerta',
      'Un agente de élite te llama: "Tu representante no está sacando ni la mitad de lo que vales."',
      'Escuchar la oferta',
      'Lealtad — me quedo',
    ],
    'en': [
      'Another Agent Comes Knocking',
      'A top agent calls: "Your man is not getting you half of what you are worth."',
      'Hear the offer',
      'Loyalty — I am staying',
    ],
    'pt': [
      'Outro Empresário Bate na sua Porta',
      'Um empresário de elite liga: "Seu representante não tira nem metade do que você vale."',
      'Ouvir a proposta',
      'Lealdade — eu fico',
    ],
  },
  'coachSeMarcha': {
    'es': [
      'Tu Coach Principal se Marcha',
      'Tu entrenador de siempre se va a dirigir un equipo en el extranjero. Puedes seguirle o quedarte.',
      'Seguirle (\\\$5.000 de mudanza)',
      'Quedarme en mi gym de siempre',
    ],
    'en': [
      'Your Head Coach Leaves',
      'The coach you have always had is going abroad to run a team. You can follow him or stay.',
      'Follow him (\\\$5,000 to move)',
      'Stay at my gym',
    ],
    'pt': [
      'Seu Treinador Principal Vai Embora',
      'Seu treinador de sempre vai dirigir uma equipe no exterior. Você pode segui-lo ou ficar.',
      'Segui-lo (\\\$5.000 de mudança)',
      'Ficar na minha academia de sempre',
    ],
  },
  'beefVestuario': {
    'es': [
      'Beef en el Vestuario',
      'Un compañero de gym anda diciendo por ahí que te ganó en el sparring. La gente pregunta.',
      'Arreglarlo dentro del tatami',
      'Hablarlo en privado',
    ],
    'en': [
      'Bad Blood in the Locker Room',
      'A teammate is telling people he beat you in sparring. Others are asking about it.',
      'Settle it on the mats',
      'Talk to him in private',
    ],
    'pt': [
      'Treta no Vestiário',
      'Um parceiro de academia anda dizendo por aí que te venceu no sparring. O pessoal pergunta.',
      'Resolver no tatame',
      'Conversar em particular',
    ],
  },
  'promotorTurbio': {
    'es': [
      'Un Promotor Turbio',
      'Un tipo te ofrece \\\$25.000 por dejarte ganar en tu próxima pelea. "Nadie se va a enterar."',
      'Escuchar lo que ofrece',
      'Echarlo de ahí',
    ],
    'en': [
      'A Dirty Promoter',
      'A man offers you \\\$25,000 to lose your next fight. "Nobody will ever know."',
      'Hear him out',
      'Throw him out',
    ],
    'pt': [
      'Um Promotor Suspeito',
      'Um cara te oferece \\\$25.000 para perder sua próxima luta. "Ninguém vai ficar sabendo."',
      'Ouvir o que ele oferece',
      'Botar para fora',
    ],
  },
  'cazatalentos': {
    'es': [
      'Cazatalentos en tu Gym',
      'Alguien de una promotora grande ha aparecido a ver un entrenamiento. Nadie sabe a quién viene a ver.',
      'Darlo todo en la sesión',
      'Entrenar como cualquier día',
    ],
    'en': [
      'A Scout at Your Gym',
      'Someone from a major promotion turned up to watch a session. Nobody knows who he came to see.',
      'Leave everything on the mats',
      'Train like any other day',
    ],
    'pt': [
      'Olheiro na sua Academia',
      'Alguém de uma promoção grande apareceu para ver um treino. Ninguém sabe quem ele veio ver.',
      'Dar tudo na sessão',
      'Treinar como um dia qualquer',
    ],
  },
  'exhibicionBoxeo': {
    'es': [
      'Exhibición de Boxeo',
      'Te ofrecen una exhibición de boxeo contra un famoso. \\\$12.000 por tres asaltos de paripé.',
      'Aceptar (\\\$12.000)',
      'Rechazar — soy peleador de MMA',
    ],
    'en': [
      'A Boxing Exhibition',
      'You are offered a boxing exhibition against a celebrity. \\\$12,000 for three rounds of theatre.',
      'Accept (\\\$12,000)',
      'Turn it down — I am an MMA fighter',
    ],
    'pt': [
      'Exibição de Boxe',
      'Te oferecem uma exibição de boxe contra um famoso. \\\$12.000 por três rounds de teatro.',
      'Aceitar (\\\$12.000)',
      'Recusar — sou lutador de MMA',
    ],
  },
  'eventoBenefico': {
    'es': [
      'Evento Benéfico',
      'Una asociación organiza una velada solidaria y te pide pelear una exhibición gratis.',
      'Pelear gratis por la causa',
      'No puedo permitírmelo ahora',
    ],
    'en': [
      'A Charity Event',
      'A charity is putting on a fundraising night and asks you to fight an exhibition for free.',
      'Fight for free for the cause',
      'I cannot afford that right now',
    ],
    'pt': [
      'Evento Beneficente',
      'Uma associação organiza uma noite solidária e pede que você lute uma exibição de graça.',
      'Lutar de graça pela causa',
      'Não posso me dar a esse luxo agora',
    ],
  },
  'firmaAutografos': {
    'es': [
      'Firma de Autógrafos',
      'Una tienda de material deportivo te paga \\\$800 por dos horas firmando.',
      'Ir a firmar',
      'Paso',
    ],
    'en': [
      'Signing Session',
      'A sports shop pays you \\\$800 for two hours of signing.',
      'Go and sign',
      'Pass',
    ],
    'pt': [
      'Sessão de Autógrafos',
      'Uma loja de material esportivo te paga \\\$800 por duas horas assinando.',
      'Ir assinar',
      'Passo',
    ],
  },
  'sesionFotos': {
    'es': [
      'Sesión de Fotos de la Promotora',
      'La promotora quiere material nuevo para promocionar el cartel. Un día entero de estudio.',
      'Ir y darlo todo ante la cámara',
      'Mandar a alguien en mi lugar',
    ],
    'en': [
      'Promotional Photo Shoot',
      'The promotion wants new material to sell the card. A full day in the studio.',
      'Go and give the camera everything',
      'Send someone in my place',
    ],
    'pt': [
      'Sessão de Fotos da Promoção',
      'A promoção quer material novo para divulgar o card. Um dia inteiro de estúdio.',
      'Ir e dar tudo diante da câmera',
      'Mandar alguém no meu lugar',
    ],
  },
  'acusacionEspionaje': {
    'es': [
      'Acusación de Espionaje',
      'Un gimnasio rival dice que mandaste a alguien a grabar sus entrenamientos. Es mentira.',
      'Desmentirlo públicamente',
      'Pasar del tema',
    ],
    'en': [
      'Accused of Spying',
      'A rival gym says you sent someone to film their training. It is a lie.',
      'Deny it publicly',
      'Let it go',
    ],
    'pt': [
      'Acusação de Espionagem',
      'Uma academia rival diz que você mandou alguém filmar os treinos deles. É mentira.',
      'Desmentir publicamente',
      'Deixar para lá',
    ],
  },
  'cursoReglas': {
    'es': [
      'Curso de Reglas y Arbitraje',
      'Un curso oficial de reglamento durante un fin de semana. \\\$600. Entender el reglamento gana peleas.',
      'Apuntarme',
      'Ya me sé las reglas',
    ],
    'en': [
      'Rules and Refereeing Course',
      'An official rules course over a weekend. \\\$600. Understanding the rulebook wins fights.',
      'Sign up',
      'I know the rules already',
    ],
    'pt': [
      'Curso de Regras e Arbitragem',
      'Um curso oficial de regulamento durante um fim de semana. \\\$600. Entender o regulamento ganha lutas.',
      'Me inscrever',
      'Já sei as regras',
    ],
  },
  'esquinaCompanero': {
    'es': [
      'Ser Esquina de un Compañero',
      'Un compañero pelea el sábado y te pide estar en su esquina. Es su noche, no la tuya.',
      'Estar ahí con él',
      'No puedo, estoy en camp',
    ],
    'en': [
      'Cornering a Teammate',
      'A teammate fights Saturday and asks you to be in his corner. It is his night, not yours.',
      'Be there with him',
      'I cannot, I am in camp',
    ],
    'pt': [
      'Ser Corner de um Parceiro',
      'Um parceiro luta sábado e pede que você esteja no corner dele. É a noite dele, não a sua.',
      'Estar lá com ele',
      'Não posso, estou em camp',
    ],
  },
  'cancelanPelea': {
    'es': [
      'Cancelan tu Pelea',
      'Tu rival ha dado positivo y la comisión cancela el combate. Semanas de camp a la basura.',
      'Pedir un sustituto ya',
      'Aceptar el parón y recargar',
    ],
    'en': [
      'Your Fight Falls Through',
      'Your opponent tested positive and the commission scraps the bout. Weeks of camp in the bin.',
      'Ask for a replacement now',
      'Take the break and recharge',
    ],
    'pt': [
      'Sua Luta é Cancelada',
      'Seu rival deu positivo e a comissão cancela o combate. Semanas de camp no lixo.',
      'Pedir um substituto já',
      'Aceitar a pausa e recarregar',
    ],
  },
  'semanaNegra': {
    'es': [
      'Semana Negra en el Gym',
      'Todo sale mal: el sparring te castiga, duermes fatal y el coach está insoportable.',
      'Analizar qué está fallando',
      'Desconectar unos días',
    ],
    'en': [
      'A Black Week at the Gym',
      'Everything goes wrong: sparring punishes you, you sleep badly and the coach is unbearable.',
      'Work out what is failing',
      'Switch off for a few days',
    ],
    'pt': [
      'Semana Ruim na Academia',
      'Tudo dá errado: o sparring te castiga, você dorme mal e o treinador está insuportável.',
      'Analisar o que está falhando',
      'Desligar por uns dias',
    ],
  },
  'semanaGracia': {
    'es': [
      'Semana de Gracia',
      'Todo sale redondo esta semana. El cuerpo responde como no lo recordabas.',
      'Doblar la carga mientras dure',
      'Mantener el ritmo y no forzar',
    ],
    'en': [
      'Everything Clicks',
      'Everything lands right this week. The body responds like you had forgotten it could.',
      'Double the load while it lasts',
      'Hold the pace and do not force it',
    ],
    'pt': [
      'Semana Abençoada',
      'Tudo sai redondo esta semana. O corpo responde como você não lembrava.',
      'Dobrar a carga enquanto dura',
      'Manter o ritmo e não forçar',
    ],
  },
  'consejoVeterano': {
    'es': [
      'Un Veterano te Da un Consejo',
      'Un peleador con veinte años de oficio te para en el vestuario. "¿Te digo lo que a mí nadie me dijo?"',
      'Escucharle',
      'Ya sé lo que hago',
    ],
    'en': [
      'A Veteran Offers Advice',
      'A fighter with twenty years in the game stops you in the locker room. "Want to hear what nobody told me?"',
      'Listen to him',
      'I know what I am doing',
    ],
    'pt': [
      'Um Veterano te Dá um Conselho',
      'Um lutador com vinte anos de estrada te para no vestiário. "Quer ouvir o que ninguém me disse?"',
      'Ouvir ele',
      'Eu sei o que faço',
    ],
  },
  'crisisConfianza': {
    'es': [
      'Crisis de Confianza',
      'Has vuelto a ver tu última pelea. No te gusta nada lo que ves.',
      'Estudiarla asalto a asalto',
      'Borrarla y no volver a mirarla',
    ],
    'en': [
      'A Crisis of Confidence',
      'You watched your last fight again. You do not like what you see at all.',
      'Study it round by round',
      'Delete it and never look again',
    ],
    'pt': [
      'Crise de Confiança',
      'Você reviu sua última luta. Não gosta nada do que vê.',
      'Estudar round a round',
      'Apagar e não olhar mais',
    ],
  },
  'sparringLesionado': {
    'es': [
      'Se Lesiona tu Sparring Principal',
      'Tu compañero de referencia estará seis semanas fuera. Nadie más en el gym te aprieta igual.',
      'Buscar sparring fuera (\\\$1.800)',
      'Apañarme con lo que hay',
    ],
    'en': [
      'Your Main Sparring Partner Goes Down',
      'Your go-to partner is out for six weeks. Nobody else in the gym pushes you the same.',
      'Find sparring elsewhere (\\\$1,800)',
      'Make do with what is here',
    ],
    'pt': [
      'Seu Sparring Principal se Lesiona',
      'Seu parceiro de referência fica seis semanas fora. Ninguém mais na academia te aperta igual.',
      'Buscar sparring fora (\\\$1.800)',
      'Me virar com o que tem',
    ],
  },
  'convencionAm': {
    'es': [
      'Convención de Artes Marciales',
      'Un macroevento con maestros de todas las disciplinas. Entrada de \\\$700 y dos días de esponja.',
      'Ir a empaparme',
      'No aporta nada que no sepa',
    ],
    'en': [
      'Martial Arts Convention',
      'A huge event with masters from every discipline. \\\$700 in and two days soaking it up.',
      'Go and absorb everything',
      'Nothing there I do not know',
    ],
    'pt': [
      'Convenção de Artes Marciais',
      'Um megaevento com mestres de todas as disciplinas. Entrada de \\\$700 e dois dias absorvendo.',
      'Ir absorver tudo',
      'Não acrescenta nada que eu não saiba',
    ],
  },
  'patrocinadorCambio': {
    'es': [
      'Un Patrocinador Quiere Cambiarte',
      'Tu patrocinador principal sugiere que pelees "más espectacular". Insinúa que hay bonus si buscas el KO.',
      'Aceptar y buscar más el nocaut',
      'Peleo a mi manera',
    ],
    'en': [
      'A Sponsor Wants to Change You',
      'Your main sponsor suggests you fight "more spectacular". He hints at a bonus if you hunt the knockout.',
      'Agree and hunt the knockout',
      'I fight my way',
    ],
    'pt': [
      'Um Patrocinador Quer te Mudar',
      'Seu patrocinador principal sugere que você lute "mais espetacular". Insinua bônus se buscar o nocaute.',
      'Aceitar e caçar o nocaute',
      'Luto do meu jeito',
    ],
  },
  'fanAeropuerto': {
    'es': [
      'Un Fan te Reconoce en el Aeropuerto',
      'Un chaval te para para hacerse una foto justo cuando ibas con prisa y de mal humor.',
      'Parar y atenderle',
      'Seguir andando',
    ],
    'en': [
      'A Fan Spots You at the Airport',
      'A kid stops you for a photo right when you are in a hurry and in a foul mood.',
      'Stop and give him time',
      'Keep walking',
    ],
    'pt': [
      'Um Fã te Reconhece no Aeroporto',
      'Um garoto te para para tirar foto bem quando você estava com pressa e de mau humor.',
      'Parar e atender',
      'Seguir andando',
    ],
  },
  'meetAndGreet': {
    'es': [
      'Meet & Greet con Fans',
      'La promotora local organiza un encuentro con aficionados. Poco glamour, mucho corazón.',
      'Ir al evento',
      'Priorizar el entrenamiento',
    ],
    'en': [
      'Meet and Greet',
      'The local promotion sets up a fan meet. Not much glamour, plenty of heart.',
      'Go to the event',
      'Put training first',
    ],
    'pt': [
      'Meet and Greet com Fãs',
      'A promoção local organiza um encontro com torcedores. Pouco glamour, muito coração.',
      'Ir ao evento',
      'Priorizar o treino',
    ],
  },
  'diaTranquilo': {
    'es': [
      'Día Tranquilo',
      'No hay nada urgente hoy. Un hueco raro en mitad del camp.',
      'Meditar y estudiar vídeo',
      'Desconectar del todo',
    ],
    'en': [
      'A Quiet Day',
      'Nothing urgent today. A rare gap in the middle of camp.',
      'Meditate and study tape',
      'Switch off completely',
    ],
    'pt': [
      'Dia Tranquilo',
      'Nada urgente hoje. Uma brecha rara no meio do camp.',
      'Meditar e estudar vídeo',
      'Desligar completamente',
    ],
  },
  'desfileCiudad': {
    'es': [
      'Desfile en tu Ciudad',
      'Tu ciudad quiere hacerte un homenaje por el cinturón. Calle cortada, alcalde y todo.',
      'Aceptar el homenaje',
      'Declinar — no va conmigo',
    ],
    'en': [
      'A Parade in Your Home Town',
      'Your city wants to honour you for the belt. Closed street, mayor, the whole thing.',
      'Accept the tribute',
      'Decline — not my thing',
    ],
    'pt': [
      'Desfile na sua Cidade',
      'Sua cidade quer te homenagear pelo cinturão. Rua fechada, prefeito e tudo.',
      'Aceitar a homenagem',
      'Recusar — não combina comigo',
    ],
  },
  'dudaVestuario': {
    'es': [
      'Duda en el Vestuario',
      'Van {rachas} derrotas seguidas. Hasta la gente de tu esquina habla bajito cuando entras.',
      'Encerrarme a trabajar el doble',
      'Parar y replantearlo todo',
    ],
    'en': [
      'Doubt in the Locker Room',
      'That is {rachas} losses in a row. Even your own corner lowers their voice when you walk in.',
      'Lock myself in and work twice as hard',
      'Stop and rethink everything',
    ],
    'pt': [
      'Dúvida no Vestiário',
      'São {rachas} derrotas seguidas. Até o pessoal do seu corner fala baixo quando você entra.',
      'Me trancar e trabalhar o dobro',
      'Parar e repensar tudo',
    ],
  },
  'pesoInvicto': {
    'es': [
      'El Peso de Estar Invicto',
      'Nadie te ha ganado todavía y toda la prensa lo repite en cada entrevista. Empieza a pesar.',
      'Abrazarlo — soy el invicto y qué',
      'Quitarle importancia en público',
    ],
    'en': [
      'The Weight of Being Undefeated',
      'Nobody has beaten you yet and the press repeats it in every interview. It is starting to weigh.',
      'Own it — I am undefeated, so what',
      'Play it down in public',
    ],
    'pt': [
      'O Peso de Estar Invicto',
      'Ninguém te venceu ainda e a imprensa repete isso em toda entrevista. Começa a pesar.',
      'Abraçar — sou invicto e daí',
      'Tirar importância em público',
    ],
  },
  'charlaCoach': {
    'es': [
      'La Charla del Coach',
      'Tu entrenador te sienta: "A tu edad, cada camp que hagas mal se paga el doble."',
      'Recortar volumen y afinar calidad',
      'Seguir entrenando como siempre',
    ],
    'en': [
      'The Coach Sits You Down',
      'Your coach sits you down: "At your age, every camp you get wrong costs you double."',
      'Cut volume and sharpen quality',
      'Keep training the way I always have',
    ],
    'pt': [
      'A Conversa do Treinador',
      'Seu treinador te senta: "Na sua idade, cada camp mal feito se paga em dobro."',
      'Cortar volume e afinar a qualidade',
      'Seguir treinando como sempre',
    ],
  },
  'imagenGimnasio': {
    'es': [
      'Un Gimnasio te Ofrece Ser Imagen',
      'Una cadena de gimnasios quiere ponerte en sus carteles. \\\$2.500 al firmar.',
      'Firmar el acuerdo',
      'Rechazarlo',
    ],
    'en': [
      'A Gym Chain Wants Your Face',
      'A gym chain wants you on their posters. \\\$2,500 on signing.',
      'Sign the deal',
      'Turn it down',
    ],
    'pt': [
      'Uma Academia te Quer como Garoto-Propaganda',
      'Uma rede de academias quer você nos cartazes deles. \\\$2.500 na assinatura.',
      'Assinar o acordo',
      'Recusar',
    ],
  },
  'chavalReta': {
    'es': [
      'Un Chaval te Reta en la Calle',
      'Un crío de veinte años con dos copas de más te reta delante de sus amigos. Todos con el móvil en la mano.',
      'Reírte y darle la mano',
      'Ponerle en su sitio',
    ],
    'en': [
      'A Kid Challenges You in the Street',
      'A twenty-year-old with a few drinks in him challenges you in front of his mates. Every phone is out.',
      'Laugh and shake his hand',
      'Put him in his place',
    ],
    'pt': [
      'Um Moleque te Desafia na Rua',
      'Um garoto de vinte anos com umas doses a mais te desafia na frente dos amigos. Todos com o celular na mão.',
      'Rir e apertar a mão dele',
      'Colocar ele no lugar',
    ],
  },
  'roboMetro': {
    'es': [
      'Robo en el Metro',
      'Ves a dos tipos rodeando a una mujer para quitarle el bolso. Nadie se mueve.',
      'Intervenir',
      'Llamar a la policía y no meterse',
    ],
    'en': [
      'A Robbery on the Subway',
      'You see two men closing in on a woman to take her bag. Nobody moves.',
      'Step in',
      'Call the police and stay out of it',
    ],
    'pt': [
      'Assalto no Metrô',
      'Você vê dois caras cercando uma mulher para levar a bolsa. Ninguém se mexe.',
      'Intervir',
      'Chamar a polícia e não se meter',
    ],
  },
  'porteroProvoca': {
    'es': [
      'Un Portero te Provoca',
      'El portero de la discoteca te reconoce y empieza a picarte delante de la cola. "¿A que aquí no eres tan duro?"',
      'Entrar a otro sitio',
      'Contestarle',
    ],
    'en': [
      'A Bouncer Winds You Up',
      'The doorman recognises you and starts needling you in front of the queue. "Not so tough out here, are you?"',
      'Go somewhere else',
      'Answer him back',
    ],
    'pt': [
      'Um Segurança te Provoca',
      'O segurança da balada te reconhece e começa a te provocar na frente da fila. "Aqui você não é tão durão, né?"',
      'Ir para outro lugar',
      'Responder',
    ],
  },
  'accidenteTrafico': {
    'es': [
      'Accidente de Tráfico Delante de Ti',
      'Un coche se sale de la vía a cien metros. Llevas prisa para el pesaje.',
      'Parar y ayudar',
      'Seguir — llego tarde al pesaje',
    ],
    'en': [
      'A Crash Right in Front of You',
      'A car leaves the road a hundred metres ahead. You are rushing to the weigh-in.',
      'Stop and help',
      'Drive on — I am late for the weigh-in',
    ],
    'pt': [
      'Acidente de Trânsito na sua Frente',
      'Um carro sai da pista a cem metros. Você está com pressa para a pesagem.',
      'Parar e ajudar',
      'Seguir — estou atrasado para a pesagem',
    ],
  },
  'companeroSeDopa': {
    'es': [
      'Tu Compañero se Dopa',
      'Descubres que un compañero de gym se está metiendo de todo. Nadie más lo sabe.',
      'Hablarlo con el en privado',
      'No es asunto mio',
    ],
    'en': [
      'A Teammate Is Doping',
      'You find out a teammate is taking everything going. Nobody else knows.',
      'Talk to him in private',
      'None of my business',
    ],
    'pt': [
      'Seu Parceiro se Dopa',
      'Você descobre que um parceiro de academia está usando de tudo. Mais ninguém sabe.',
      'Conversar com ele em particular',
      'Não é da minha conta',
    ],
  },
  'puestoDeOtro': {
    'es': [
      'Te Ofrecen el Puesto de Otro',
      'La promotora quiere darte el hueco en el cartel de un compañero de gym lesionado. Él aún cree que peleará.',
      'Aceptar — es mi carrera',
      'Rechazar — no le hago eso',
    ],
    'en': [
      'Offered Someone Else\'s Slot',
      'The promotion wants to give you an injured teammate\'s spot on the card. He still thinks he is fighting.',
      'Take it — this is my career',
      'Refuse — I will not do that to him',
    ],
    'pt': [
      'Te Oferecem a Vaga de Outro',
      'A promoção quer te dar a vaga no card de um parceiro lesionado. Ele ainda acha que vai lutar.',
      'Aceitar — é a minha carreira',
      'Recusar — não faço isso com ele',
    ],
  },
  'novatoEnCamp': {
    'es': [
      'Un Novato te Pide Sitio en el Camp',
      'Un chaval sin equipo te pide entrenar contigo. No aporta nada al camp, solo ganas.',
      'Meterlo en el equipo',
      'Ahora no puedo cargar con nadie',
    ],
    'en': [
      'A Rookie Asks to Join Camp',
      'A kid with no team asks to train with you. He adds nothing to the camp except willingness.',
      'Bring him into the team',
      'I cannot carry anyone right now',
    ],
    'pt': [
      'Um Novato Pede Espaço no Camp',
      'Um garoto sem equipe pede para treinar com você. Não acrescenta nada ao camp, só vontade.',
      'Colocar ele na equipe',
      'Agora não posso carregar ninguém',
    ],
  },
  'coachSeEquivoca': {
    'es': [
      'El Coach se Equivoca en Público',
      'Tu entrenador da un dato falso sobre tu rival en rueda de prensa. Tú sabes que se confunde.',
      'Corregirle delante de todos',
      'Callar y hablarlo después',
    ],
    'en': [
      'The Coach Gets It Wrong in Public',
      'Your coach gives a false fact about your opponent at the press conference. You know he is wrong.',
      'Correct him in front of everyone',
      'Say nothing and talk to him later',
    ],
    'pt': [
      'O Treinador Erra em Público',
      'Seu treinador dá um dado falso sobre seu rival na coletiva. Você sabe que ele se confundiu.',
      'Corrigir na frente de todos',
      'Calar e conversar depois',
    ],
  },
  'repartoBolsa': {
    'es': [
      'Reparto de la Bolsa del Equipo',
      'El equipo discute como se reparte el porcentaje de tu bolsa. Alguien cree que se lleva poco.',
      'Subirle la parte de tu bolsillo',
      'Mantener lo pactado',
    ],
    'en': [
      'Splitting the Team\'s Cut',
      'The team is arguing over how your purse percentage gets split. Someone thinks he is short.',
      'Top up his share from your own pocket',
      'Stick to what was agreed',
    ],
    'pt': [
      'Divisão da Bolsa da Equipe',
      'A equipe discute como dividir o percentual da sua bolsa. Alguém acha que leva pouco.',
      'Aumentar a parte dele do seu bolso',
      'Manter o combinado',
    ],
  },
  'sparringPesado': {
    'es': [
      'Sparring Contra un Peso Pesado',
      'El pesado del gym necesita compañero. Te saca veinte kilos y todo el mundo lo mira.',
      'Subirse a rodar con el',
      'Ni de broma',
    ],
    'en': [
      'Sparring a Heavyweight',
      'The gym heavyweight needs a partner. He is twenty kilos bigger and everyone is watching.',
      'Get in there with him',
      'Not a chance',
    ],
    'pt': [
      'Sparring Contra um Peso Pesado',
      'O pesado da academia precisa de parceiro. Ele tem vinte quilos a mais e todo mundo olhando.',
      'Subir e trocar com ele',
      'Nem brincando',
    ],
  },
  'golpeMano': {
    'es': [
      'Golpe en la Mano',
      'Notas la mano rara desde el último sparring. Puede no ser nada. O puede ser un escafoides.',
      'Radiografía ya (\\\$800)',
      'Vendarla más fuerte y seguir',
    ],
    'en': [
      'Something Wrong With the Hand',
      'The hand has felt off since the last sparring. It could be nothing. Or it could be the scaphoid.',
      'X-ray now (\\\$800)',
      'Wrap it tighter and carry on',
    ],
    'pt': [
      'Pancada na Mão',
      'A mão está estranha desde o último sparring. Pode não ser nada. Ou pode ser o escafoide.',
      'Radiografia já (\\\$800)',
      'Enfaixar mais forte e seguir',
    ],
  },
  'infiltracion': {
    'es': [
      'Infiltración Antes de la Pelea',
      'El médico del equipo te ofrece infiltrarte la rodilla para llegar bien al sábado. No es ilegal, pero tampoco es gratis para el cuerpo.',
      'Infiltrarse y pelear al cien',
      'Pelear como este',
    ],
    'en': [
      'An Injection Before the Fight',
      'The team doctor offers to inject the knee so you make Saturday. It is not illegal, but the body pays for it.',
      'Take the injection and fight at full',
      'Fight as I am',
    ],
    'pt': [
      'Infiltração Antes da Luta',
      'O médico da equipe oferece infiltrar o joelho para você chegar bem no sábado. Não é ilegal, mas o corpo paga.',
      'Infiltrar e lutar a cem por cento',
      'Lutar como estou',
    ],
  },
  'mareoCorte': {
    'es': [
      'Mareo en el Corte de Peso',
      'Te desmayas medio segundo en la sauna. Nadie lo ha visto.',
      'Contarlo y parar el corte',
      'Callarlo y terminar',
    ],
    'en': [
      'Blacking Out in the Cut',
      'You black out for half a second in the sauna. Nobody saw it.',
      'Say something and stop the cut',
      'Keep quiet and finish',
    ],
    'pt': [
      'Desmaio no Corte de Peso',
      'Você apaga por meio segundo na sauna. Ninguém viu.',
      'Contar e parar o corte',
      'Ficar calado e terminar',
    ],
  },
  'apostarPorTi': {
    'es': [
      'Apostar por Ti Mismo',
      'Un conocido te propone apostar fuerte a tu victoria. Legal no es del todo, y si se sabe hay lío.',
      'Apostar \\\$3.000 a mi favor',
      'Ni tocarlo',
    ],
    'en': [
      'Betting on Yourself',
      'An acquaintance suggests betting big on your win. It is not entirely legal, and if it comes out there is trouble.',
      'Put \\\$3,000 on myself',
      'Do not touch it',
    ],
    'pt': [
      'Apostar em Si Mesmo',
      'Um conhecido propõe apostar alto na sua vitória. Não é totalmente legal, e se souberem dá problema.',
      'Apostar \\\$3.000 em mim',
      'Nem encostar',
    ],
  },
  'marcaVapeo': {
    'es': [
      'Marca de Tabaco de Vapeo',
      'Una marca de vapers te ofrece \\\$6.000 por promocionarla. Tu público son chavales de quince años.',
      'Coger el dinero',
      'Rechazarlo',
    ],
    'en': [
      'A Vaping Brand Comes Calling',
      'A vape brand offers you \\\$6,000 to promote them. Your audience is fifteen-year-olds.',
      'Take the money',
      'Turn it down',
    ],
    'pt': [
      'Marca de Vape',
      'Uma marca de vape te oferece \\\$6.000 para divulgar. Seu público são garotos de quinze anos.',
      'Pegar o dinheiro',
      'Recusar',
    ],
  },
  'relojCaro': {
    'es': [
      'Un Fan te Regala un Reloj Caro',
      'Un aficionado con mucho dinero te regala un reloj de \\\$9.000. "Solo quiero que lo lleves."',
      'Aceptarlo',
      'Devolverlo educadamente',
    ],
    'en': [
      'A Fan Gives You an Expensive Watch',
      'A wealthy fan hands you a \\\$9,000 watch. "I just want you to wear it."',
      'Accept it',
      'Give it back politely',
    ],
    'pt': [
      'Um Fã te Dá um Relógio Caro',
      'Um torcedor cheio da grana te dá um relógio de \\\$9.000. "Só quero que você use."',
      'Aceitar',
      'Devolver educadamente',
    ],
  },
  'dineroDeCasa': {
    'es': [
      'Te Piden Dinero de Casa',
      'Tu familia atraviesa un mal momento y necesitan \\\$4.000. Nadie te lo pide directamente, pero se nota.',
      'Darselo sin preguntar',
      'Explicar que ahora no puedes',
    ],
    'en': [
      'Family Needs Money',
      'Your family is going through a rough patch and needs \\\$4,000. Nobody asks outright, but you can tell.',
      'Give it without asking questions',
      'Explain that you cannot right now',
    ],
    'pt': [
      'Pedem Dinheiro em Casa',
      'Sua família passa por um momento ruim e precisa de \\\$4.000. Ninguém pede diretamente, mas dá para ver.',
      'Dar sem perguntar',
      'Explicar que agora não pode',
    ],
  },
  'trampaPeriodista': {
    'es': [
      'Un Periodista te Tiende una Trampa',
      'En mitad de la entrevista te preguntan por un tema político espinoso. Sea lo que digas, alguien se enfada.',
      'Mojarse y dar tu opinión',
      'Esquivar la pregunta',
    ],
    'en': [
      'A Journalist Sets a Trap',
      'Halfway through the interview they ask about a thorny political issue. Whatever you say, someone gets angry.',
      'Commit and give your opinion',
      'Sidestep the question',
    ],
    'pt': [
      'Um Jornalista te Arma uma Cilada',
      'No meio da entrevista perguntam sobre um tema político espinhoso. Diga o que disser, alguém se irrita.',
      'Se posicionar e dar sua opinião',
      'Desviar da pergunta',
    ],
  },
  'comparanLeyenda': {
    'es': [
      'Te Comparan con una Leyenda',
      'Un analista dice en directo que le recuerdas a un campeón histórico. La comparación pesa.',
      'Aceptar el halago publicamente',
      'Bajarle el tono',
    ],
    'en': [
      'Compared to a Legend',
      'An analyst says on air that you remind him of a historic champion. The comparison weighs.',
      'Take the compliment publicly',
      'Play it down',
    ],
    'pt': [
      'Te Comparam com uma Lenda',
      'Um analista diz ao vivo que você lembra um campeão histórico. A comparação pesa.',
      'Aceitar o elogio publicamente',
      'Baixar o tom',
    ],
  },
  'debateTv': {
    'es': [
      'Debate en Televisión',
      'Te invitan a un programa a debatir con un excampeón que te ha criticado. En directo y sin guion.',
      'Ir al plato',
      'Declinar la invitación',
    ],
    'en': [
      'A Televised Debate',
      'You are invited on a show to debate a former champion who has criticised you. Live and unscripted.',
      'Go on the show',
      'Decline the invitation',
    ],
    'pt': [
      'Debate na Televisão',
      'Te convidam para um programa para debater com um ex-campeão que te criticou. Ao vivo e sem roteiro.',
      'Ir ao estúdio',
      'Recusar o convite',
    ],
  },
  'youtuberJaula': {
    'es': [
      'Un Youtuber Quiere Rodar Contigo',
      'Un creador con millones de seguidores quiere subirse a la jaula contigo para un vídeo. Sabe pelear lo justo.',
      'Grabar el vídeo',
      'No me presto a eso',
    ],
    'en': [
      'A YouTuber Wants to Roll With You',
      'A creator with millions of followers wants to get in the cage with you for a video. He can barely fight.',
      'Shoot the video',
      'I will not be part of that',
    ],
    'pt': [
      'Um Youtuber Quer Gravar com Você',
      'Um criador com milhões de seguidores quer entrar no cage com você para um vídeo. Mal sabe lutar.',
      'Gravar o vídeo',
      'Não me presto a isso',
    ],
  },
  'fotosVestuario': {
    'es': [
      'Fotos Filtradas del Vestuario',
      'Alguien ha filtrado fotos de tu vestuario tras la última pelea. Sales llorando.',
      'Publicarlas tu mismo y contarlo',
      'Pedir que las retiren',
    ],
    'en': [
      'Locker Room Photos Leak',
      'Someone leaked photos from your locker room after the last fight. You are crying in them.',
      'Post them yourself and tell the story',
      'Ask for them to be taken down',
    ],
    'pt': [
      'Fotos Vazadas do Vestiário',
      'Alguém vazou fotos do seu vestiário depois da última luta. Você aparece chorando.',
      'Publicar você mesmo e contar',
      'Pedir que retirem',
    ],
  },
  'rivalSuperior': {
    'es': [
      'Rival de Mucho Más Nivel',
      'Te ofrecen pelear contra alguien claramente por encima de ti. Bolsa triple y todos los focos.',
      'Aceptar el salto',
      'Esperar a estar listo',
    ],
    'en': [
      'A Fight Way Above Your Level',
      'They offer you someone clearly better than you. Triple purse and every spotlight on it.',
      'Take the leap',
      'Wait until I am ready',
    ],
    'pt': [
      'Rival de Nível Muito Superior',
      'Te oferecem lutar contra alguém claramente acima de você. Bolsa tripla e todos os holofotes.',
      'Aceitar o salto',
      'Esperar estar pronto',
    ],
  },
  'cambiarGimnasio': {
    'es': [
      'Te Ofrecen Cambiar de Gimnasio',
      'Un equipo puntero te quiere. Mejor sparring, mejores coaches, y dejar atras a la gente que te formo.',
      'Cambiarme al equipo grande',
      'Quedarme donde me hicieron',
    ],
    'en': [
      'Offered a Move to Another Gym',
      'A top team wants you. Better sparring, better coaches, and leaving behind the people who made you.',
      'Move to the big team',
      'Stay where I was built',
    ],
    'pt': [
      'Te Oferecem Mudar de Academia',
      'Uma equipe de ponta te quer. Melhor sparring, melhores treinadores, e deixar para trás quem te formou.',
      'Mudar para a equipe grande',
      'Ficar onde me formaram',
    ],
  },
  'peleasExtranjero': {
    'es': [
      'Peleas en el Extranjero',
      'Te ofrecen pelear al otro lado del mundo. Bolsa buena, pero doce horas de vuelo y jet lag.',
      'Aceptar el viaje',
      'Solo peleo cerca de casa',
    ],
    'en': [
      'Fighting Abroad',
      'You are offered a fight on the other side of the world. Good purse, but twelve hours of flying and jet lag.',
      'Take the trip',
      'I only fight close to home',
    ],
    'pt': [
      'Lutar no Exterior',
      'Te oferecem lutar do outro lado do mundo. Bolsa boa, mas doze horas de voo e jet lag.',
      'Aceitar a viagem',
      'Só luto perto de casa',
    ],
  },
  'managerPromesa': {
    'es': [
      'Un Manager te Promete la UFA',
      'Un tipo con traje caro asegura que puede meterte en la UFA en seis meses. Quiere el 30%.',
      'Firmar con el',
      'Demasiado bonito para ser verdad',
    ],
    'en': [
      'A Manager Promises You the UFA',
      'A man in an expensive suit swears he can get you into the UFA in six months. He wants 30%.',
      'Sign with him',
      'Too good to be true',
    ],
    'pt': [
      'Um Empresário te Promete a UFA',
      'Um cara de terno caro garante que consegue te colocar na UFA em seis meses. Quer 30%.',
      'Assinar com ele',
      'Bonito demais para ser verdade',
    ],
  },
  'pagarPorBajarPeso': {
    'es': [
      'Ofrecen Pagarte por Perder Peso',
      'Una promotora te ofrece \\\$5.000 extra por bajar de división. Es un corte brutal.',
      'Bajar de division',
      'Me quedo en mi peso',
    ],
    'en': [
      'Paid to Drop a Division',
      'A promotion offers \\\$5,000 extra to move down a weight class. It is a brutal cut.',
      'Drop a division',
      'I stay at my weight',
    ],
    'pt': [
      'Oferecem te Pagar para Perder Peso',
      'Uma promoção oferece \\\$5.000 extras para descer de divisão. É um corte brutal.',
      'Descer de divisão',
      'Fico no meu peso',
    ],
  },
  'tituloInterino': {
    'es': [
      'Sale tu Nombre para un Título Interino',
      'Se rumorea que podrías pelear por un interino si dices que sí ya. Sin camp completo.',
      'Decir que si sin pensarlo',
      'Pedir camp completo',
    ],
    'en': [
      'Your Name Comes Up for an Interim Title',
      'Word is you could fight for an interim belt if you say yes now. Without a full camp.',
      'Say yes without thinking',
      'Ask for a full camp',
    ],
    'pt': [
      'Seu Nome Aparece para um Cinturão Interino',
      'Corre o boato de que você pode lutar por um interino se disser sim agora. Sem camp completo.',
      'Dizer sim sem pensar',
      'Pedir camp completo',
    ],
  },
  'miedoAntesPelea': {
    'es': [
      'Miedo Antes de la Pelea',
      'Es la primera vez que sientes miedo de verdad. Nadie del equipo lo sabe.',
      'Decirlo en voz alta',
      'Guardartelo',
    ],
    'en': [
      'Fear Before the Fight',
      'It is the first time you have felt real fear. Nobody on the team knows.',
      'Say it out loud',
      'Keep it to yourself',
    ],
    'pt': [
      'Medo Antes da Luta',
      'É a primeira vez que você sente medo de verdade. Ninguém da equipe sabe.',
      'Dizer em voz alta',
      'Guardar para si',
    ],
  },
  'terapiaGrupo': {
    'es': [
      'Te Ofrecen Terapia de Grupo',
      'Una asociación de deportistas retirados organiza charlas sobre salud mental. Es gratis y es incómodo.',
      'Ir a una sesión',
      'No lo necesito',
    ],
    'en': [
      'Offered Group Therapy',
      'An association of retired athletes runs talks on mental health. It is free and it is uncomfortable.',
      'Go to a session',
      'I do not need it',
    ],
    'pt': [
      'Te Oferecem Terapia em Grupo',
      'Uma associação de atletas aposentados organiza palestras sobre saúde mental. É de graça e é desconfortável.',
      'Ir a uma sessão',
      'Não preciso disso',
    ],
  },
  'viejoRivalVuelve': {
    'es': [
      'Vuelve a Aparecer un Viejo Rival',
      'El tipo que te gano hace años ha vuelto a competir. La revancha se vende sola.',
      'Pedirla publicamente',
      'Dejarlo estar',
    ],
    'en': [
      'An Old Rival Resurfaces',
      'The man who beat you years ago is competing again. The rematch sells itself.',
      'Call for it publicly',
      'Let it lie',
    ],
    'pt': [
      'Um Velho Rival Reaparece',
      'O cara que te venceu anos atrás voltou a competir. A revanche se vende sozinha.',
      'Pedir publicamente',
      'Deixar quieto',
    ],
  },
  'perroAbandonado': {
    'es': [
      'Un Perro Abandonado en el Gym',
      'Aparece un perro flaco en la puerta del gimnasio y no se va. Nadie lo reclama.',
      'Quedartelo',
      'Llamar a la protectora',
    ],
    'en': [
      'A Stray Dog at the Gym',
      'A skinny dog turns up at the gym door and will not leave. Nobody claims him.',
      'Keep him',
      'Call the shelter',
    ],
    'pt': [
      'Um Cachorro Abandonado na Academia',
      'Um cachorro magro aparece na porta da academia e não vai embora. Ninguém reclama por ele.',
      'Ficar com ele',
      'Ligar para a protetora',
    ],
  },
  'arbitrarInfantil': {
    'es': [
      'Te Invitan a un Combate de Exhibición Infantil',
      'Un club de barrio quiere que arbitres el torneo de los peques. Un sábado entero.',
      'Ir a arbitrar',
      'Ese sábado entreno',
    ],
    'en': [
      'Invited to a Kids\' Exhibition',
      'A local club wants you to referee the children\'s tournament. A full Saturday.',
      'Go and referee',
      'I train that Saturday',
    ],
    'pt': [
      'Te Convidam para uma Exibição Infantil',
      'Um clube de bairro quer que você arbitre o torneio das crianças. Um sábado inteiro.',
      'Ir arbitrar',
      'Nesse sábado eu treino',
    ],
  },
  'documentalRival': {
    'es': [
      'Documental sobre tu Rival',
      'Se estrena un documental sobre el tipo al que peleas en dos meses. Puedes verlo entero.',
      'Verlo y tomar notas',
      'No quiero conocerle',
    ],
    'en': [
      'A Documentary About Your Opponent',
      'A documentary drops about the man you fight in two months. You can watch the whole thing.',
      'Watch it and take notes',
      'I do not want to know him',
    ],
    'pt': [
      'Documentário sobre seu Rival',
      'Estreia um documentário sobre o cara que você enfrenta em dois meses. Você pode assistir inteiro.',
      'Assistir e anotar',
      'Não quero conhecê-lo',
    ],
  },
  'restauranteGratis': {
    'es': [
      'Un Restaurante te Ofrece Comer Gratis',
      'Un asador te ofrece comer gratis de por vida a cambio de una foto en la pared. Estás en corte de peso.',
      'Aceptar y darse un homenaje',
      'Aceptar pero comer después del pesaje',
    ],
    'en': [
      'A Restaurant Offers You Free Meals',
      'A steakhouse offers free food for life in exchange for a photo on the wall. You are cutting weight.',
      'Accept and treat yourself',
      'Accept but eat after the weigh-in',
    ],
    'pt': [
      'Um Restaurante te Oferece Comer de Graça',
      'Uma churrascaria oferece comida grátis para sempre em troca de uma foto na parede. Você está cortando peso.',
      'Aceitar e se acabar',
      'Aceitar mas comer depois da pesagem',
    ],
  },
  'carteCancelado': {
    'es': [
      'Se Cae el Cartel Entero',
      'La promotora cancela el evento por problemas de patrocinio. Llevabas ocho semanas de camp.',
      'Buscar pelea en otra promotora ya',
      'Aceptarlo y reponerse',
    ],
    'en': [
      'The Whole Card Collapses',
      'The promotion cancels the event over sponsorship problems. You were eight weeks into camp.',
      'Find a fight with another promotion now',
      'Accept it and recover',
    ],
    'pt': [
      'O Card Inteiro Cai',
      'A promoção cancela o evento por problemas de patrocínio. Você estava com oito semanas de camp.',
      'Buscar luta em outra promoção já',
      'Aceitar e se recompor',
    ],
  },
  'guanteNinoEnfermo': {
    'es': [
      'Firmar el Guante de un Niño Enfermo',
      'Una familia te escribe: su hijo está ingresado y es tu mayor fan. Piden un guante firmado.',
      'Llevarselo en persona',
      'Mandarlo por correo',
    ],
    'en': [
      'Signing a Glove for a Sick Child',
      'A family writes to you: their son is in hospital and he is your biggest fan. They ask for a signed glove.',
      'Take it to him in person',
      'Send it by post',
    ],
    'pt': [
      'Assinar a Luva de uma Criança Doente',
      'Uma família te escreve: o filho está internado e é seu maior fã. Pedem uma luva autografada.',
      'Levar pessoalmente',
      'Mandar pelo correio',
    ],
  },
  'companeroPideMentir': {
    'es': [
      'Un Compañero te Pide que Mientas',
      'Un compañero dio positivo y quiere que digas a la prensa que estabas con el ese día.',
      'Cubrirle',
      'No pienso mentir por nadie',
    ],
    'en': [
      'A Teammate Asks You to Lie',
      'A teammate tested positive and wants you to tell the press you were with him that day.',
      'Cover for him',
      'I will not lie for anyone',
    ],
    'pt': [
      'Um Parceiro te Pede para Mentir',
      'Um parceiro deu positivo e quer que você diga à imprensa que estava com ele naquele dia.',
      'Dar cobertura',
      'Não vou mentir por ninguém',
    ],
  },
  'entrenarFamosos': {
    'es': [
      'Oferta para Entrenar Famosos',
      'Una agencia quiere que des clases privadas a actores y futbolistas. \\\$3.000 al mes, muchas horas.',
      'Aceptar el trabajo',
      'Mi tiempo es para pelear',
    ],
    'en': [
      'Offered to Train Celebrities',
      'An agency wants you giving private sessions to actors and footballers. \\\$3,000 a month, a lot of hours.',
      'Take the job',
      'My time is for fighting',
    ],
    'pt': [
      'Oferta para Treinar Famosos',
      'Uma agência quer que você dê aulas particulares para atores e jogadores. \\\$3.000 por mês, muitas horas.',
      'Aceitar o trabalho',
      'Meu tempo é para lutar',
    ],
  },
  'portadaRevista': {
    'es': [
      'Te Piden Ser Portada de una Revista',
      'Una revista deportiva te quiere en portada. La sesión es en banador y con aceite. Todo el vestuario se va a reir.',
      'Hacerla',
      'Paso de eso',
    ],
    'en': [
      'Asked to Be on a Magazine Cover',
      'A sports magazine wants you on the cover. The shoot is in trunks and oil. The whole locker room will laugh.',
      'Do it',
      'Not doing that',
    ],
    'pt': [
      'Te Pedem para Ser Capa de Revista',
      'Uma revista esportiva te quer na capa. O ensaio é de sunga e com óleo. O vestiário inteiro vai rir.',
      'Fazer',
      'Passo dessa',
    ],
  },
  'consejoAOtros': {
    'es': [
      'Te Piden Consejo Otros Peleadores',
      'Dos chavales del circuito amateur te escriben pidiendo consejo. Contestarles lleva tiempo.',
      'Responder uno por uno',
      'No doy abasto',
    ],
    'en': [
      'Other Fighters Ask for Advice',
      'Two kids from the amateur circuit write asking for advice. Answering them takes time.',
      'Answer them one by one',
      'I cannot keep up',
    ],
    'pt': [
      'Outros Lutadores te Pedem Conselho',
      'Dois garotos do circuito amador te escrevem pedindo conselho. Responder leva tempo.',
      'Responder um por um',
      'Não dou conta',
    ],
  },
  'haterCruzaLinea': {
    'es': [
      'Un Hater Cruza la Línea',
      'Alguien lleva meses insultándote en redes y hoy ha mencionado a tu familia. Tienes su nombre y su ciudad.',
      'Denunciarlo formalmente',
      'Bloquear y olvidar',
    ],
    'en': [
      'A Hater Crosses the Line',
      'Someone has been abusing you online for months and today he brought up your family. You have his name and his city.',
      'Report him formally',
      'Block and forget',
    ],
    'pt': [
      'Um Hater Passa dos Limites',
      'Alguém te xinga nas redes há meses e hoje mencionou sua família. Você tem o nome e a cidade dele.',
      'Denunciar formalmente',
      'Bloquear e esquecer',
    ],
  },
  'montarGimnasio': {
    'es': [
      'Montar tu Propio Gimnasio',
      'Con lo que has ganado podrías abrir un local pequeño. \\\$18.000 y mucho lío.',
      'Abrirlo',
      'Todavia no',
    ],
    'en': [
      'Opening Your Own Gym',
      'With what you have earned you could open a small place. \\\$18,000 and a lot of hassle.',
      'Open it',
      'Not yet',
    ],
    'pt': [
      'Montar sua Própria Academia',
      'Com o que você ganhou daria para abrir um espaço pequeno. \\\$18.000 e muita dor de cabeça.',
      'Abrir',
      'Ainda não',
    ],
  },
  'escribirLibro': {
    'es': [
      'Escribir un Libro',
      'Una editorial pequeña te propone contar tu historia. Adelanto de \\\$2.500 y muchas tardes escribiendo.',
      'Escribirlo',
      'Aun es pronto para eso',
    ],
    'en': [
      'Writing a Book',
      'A small publisher suggests you tell your story. A \\\$2,500 advance and a lot of afternoons writing.',
      'Write it',
      'It is too early for that',
    ],
    'pt': [
      'Escrever um Livro',
      'Uma editora pequena propõe que você conte sua história. Adiantamento de \\\$2.500 e muitas tardes escrevendo.',
      'Escrever',
      'Ainda é cedo para isso',
    ],
  },
  'universidadOJaula': {
    'es': [
      'La Universidad o la Jaula',
      'Te han admitido en un grado que llevabas años queriendo hacer. Compaginarlo con el camp es imposible.',
      'Matricularme igual',
      'Todo al MMA',
    ],
    'en': [
      'University or the Cage',
      'You got into a degree you have wanted for years. Doing it alongside camp is impossible.',
      'Enrol anyway',
      'Everything into MMA',
    ],
    'pt': [
      'A Faculdade ou o Cage',
      'Você foi aceito num curso que queria fazer há anos. Conciliar com o camp é impossível.',
      'Me matricular mesmo assim',
      'Tudo no MMA',
    ],
  },
  'diaTranquilo2': {
    'es': [
      'Día Tranquilo',
      'Nada reseñable hoy.',
      'Meditar',
      'Descansar',
    ],
    'en': [
      'A Quiet Day',
      'Nothing worth noting today.',
      'Meditate',
      'Rest',
    ],
    'pt': [
      'Dia Tranquilo',
      'Nada digno de nota hoje.',
      'Meditar',
      'Descansar',
    ],
  },
  'rumoresDivisionSube': {
    'es': [
      'Rumores de Cambio de División',
      'Los medios especulan con que subas de categoría: "Tiene estructura para ello."',
      'Alentar los rumores',
      'Desmentirlo — me quedo donde estoy',
    ],
    'en': [
      'Talk of Changing Division',
      'The media speculate that you will move up: "He has the frame for it."',
      'Feed the rumours',
      'Deny it — I stay where I am',
    ],
    'pt': [
      'Rumores de Mudança de Divisão',
      'A mídia especula que você vai subir de categoria: "Tem estrutura para isso."',
      'Alimentar os rumores',
      'Desmentir — fico onde estou',
    ],
  },
  'rumoresDivisionBaja': {
    'es': [
      'Rumores de Cambio de División',
      'Los analistas dicen que bajando de peso serías más letal. Tu coach quiere opinar.',
      'Alentar los rumores',
      'Desmentirlo — me quedo donde estoy',
    ],
    'en': [
      'Talk of Changing Division',
      'Analysts say you would be deadlier a weight class down. Your coach wants a word.',
      'Feed the rumours',
      'Deny it — I stay where I am',
    ],
    'pt': [
      'Rumores de Mudança de Divisão',
      'Os analistas dizem que descendo de peso você seria mais letal. Seu treinador quer opinar.',
      'Alimentar os rumores',
      'Desmentir — fico onde estou',
    ],
  },
  'retiroRivalQueTeGano': {
    'es': [
      'Retiro de un Rival',
      'Uno de los que te ganó anuncia su retirada. Los medios quieren tu reacción.',
      'Darle un tributo sincero',
      'Sin comentarios — foco en mí',
    ],
    'en': [
      'A Rival Retires',
      'One of the men who beat you announces his retirement. The media want your reaction.',
      'Pay him a sincere tribute',
      'No comment — focus on me',
    ],
    'pt': [
      'A Aposentadoria de um Rival',
      'Um dos que te venceu anuncia a aposentadoria. A mídia quer sua reação.',
      'Prestar uma homenagem sincera',
      'Sem comentários — foco em mim',
    ],
  },
  'retiroVeteranoRespetado': {
    'es': [
      'Retiro de un Rival',
      'Un veterano al que respetabas cuelga los guantes. Los medios te buscan.',
      'Darle un tributo sincero',
      'Sin comentarios — foco en mí',
    ],
    'en': [
      'A Rival Retires',
      'A veteran you respected hangs up the gloves. The media come looking for you.',
      'Pay him a sincere tribute',
      'No comment — focus on me',
    ],
    'pt': [
      'A Aposentadoria de um Rival',
      'Um veterano que você respeitava pendura as luvas. A mídia te procura.',
      'Prestar uma homenagem sincera',
      'Sem comentários — foco em mim',
    ],
  },
};

// ═══════════════════════════════════════════════════════════════════════════
// NOTAS DE CONSECUENCIA
// ═══════════════════════════════════════════════════════════════════════════

const Map<String, Map<String, String>> _notas = {
  'polemicaRedes.b': {
    'es': 'El ruido pasa de largo.',
    'en': 'The noise goes right past you.',
    'pt': 'O barulho passa longe.',
  },
  'podcast.b': {
    'es': 'Tarde entera en el gym.',
    'en': 'A full afternoon in the gym.',
    'pt': 'Tarde inteira na academia.',
  },
  'apodoMeme.a': {
    'es': 'Vendes camisetas. Algunos veteranos te miran raro.',
    'en': 'You sell shirts. Some of the old guard look at you sideways.',
    'pt': 'Você vende camisetas. Alguns veteranos te olham torto.',
  },
  'apodoMeme.b': {
    'es': 'Se apaga solo.',
    'en': 'It dies down on its own.',
    'pt': 'Some sozinho.',
  },
  'planFiltrado.a': {
    'es': 'Reconstruyes la estrategia desde cero.',
    'en': 'You rebuild the game plan from scratch.',
    'pt': 'Você reconstrói a estratégia do zero.',
  },
  'planFiltrado.b': {
    'es': 'Vas con lo que tenías. El rival lo ha visto todo.',
    'en': 'You go with what you had. He has seen all of it.',
    'pt': 'Você vai com o que tinha. O rival viu tudo.',
  },
  'reportajeBarrio.a': {
    'es': 'Sale bonito, pero remover eso pasa factura.',
    'en': 'It comes out beautiful, but digging that up takes a toll.',
    'pt': 'Fica bonito, mas mexer nisso cobra seu preço.',
  },
  'videoAntiguo.b': {
    'es': 'El tema muere solo, pero deja poso.',
    'en': 'It dies down on its own, but it leaves a mark.',
    'pt': 'O assunto morre sozinho, mas deixa marca.',
  },
  'comentarEvento.a': {
    'es': 'Ver peleas desde la mesa enseña más de lo que parece.',
    'en': 'Watching fights from the desk teaches more than it looks.',
    'pt': 'Ver lutas da mesa ensina mais do que parece.',
  },
  'comentarEvento.b': {
    'es': 'Doble sesión en su lugar.',
    'en': 'A double session instead.',
    'pt': 'Sessão dupla no lugar.',
  },
  'clasesParticulares.a': {
    'es': 'Enseñar te obliga a entender lo que haces.',
    'en': 'Teaching forces you to understand what you do.',
    'pt': 'Ensinar te obriga a entender o que você faz.',
  },
  'clinicaMma.b': {
    'es': 'Guardas el dinero. Habrá otras oportunidades.',
    'en': 'You keep the money. There will be other chances.',
    'pt': 'Você guarda o dinheiro. Vão aparecer outras oportunidades.',
  },
  'cartaHacienda.a': {
    'es': 'Papeleo resuelto. Un problema menos en la cabeza.',
    'en': 'Paperwork done. One less thing in your head.',
    'pt': 'Papelada resolvida. Um problema a menos na cabeça.',
  },
  'cartaHacienda.b': {
    'es': 'El recargo te come vivo y encima has estado semanas con eso rondando.',
    'en': 'The surcharge eats you alive, and it was circling your head for weeks.',
    'pt': 'A multa te devora e ainda passou semanas com isso rondando.',
  },
  'companeroPideDinero.a': {
    'es': 'Se le saltan las lágrimas. Ese tío te va a devolver el favor en el sparring.',
    'en': 'His eyes fill up. That man will pay you back in sparring.',
    'pt': 'Os olhos dele enchem de lágrima. Esse cara vai retribuir no sparring.',
  },
  'companeroPideDinero.b': {
    'es': 'No te lo reprocha, pero el gym se entera.',
    'en': 'He does not hold it against you, but the gym finds out.',
    'pt': 'Ele não te cobra, mas a academia fica sabendo.',
  },
  'robanCoche.b': {
    'es': 'Entrenas con guantes que no son tuyos. Se nota.',
    'en': 'You train in gloves that are not yours. It shows.',
    'pt': 'Você treina com luvas que não são suas. Dá para notar.',
  },
  'tentacionCoche.a': {
    'es': 'Te lo has ganado. Aunque el coche no pega en la jaula.',
    'en': 'You earned it. Even if the car does not punch back in the cage.',
    'pt': 'Você mereceu. Embora o carro não bata no cage.',
  },
  'tentacionCoche.b': {
    'es': 'Los que duran son los que no se lo gastan.',
    'en': 'The ones who last are the ones who do not spend it.',
    'pt': 'Os que duram são os que não gastam.',
  },
  'prestamoTurbio.a': {
    'es': 'Tienes el dinero. Y ahora también tienes a ese tío en la puerta del gym.',
    'en': 'You have the money. And now you also have that man at the gym door.',
    'pt': 'Você tem o dinheiro. E agora também tem aquele cara na porta da academia.',
  },
  'prestamoTurbio.b': {
    'es': 'Sigues sin dinero, pero sin dueño.',
    'en': 'Still broke, but nobody owns you.',
    'pt': 'Continua sem dinheiro, mas sem dono.',
  },
  'seminarioLegendario.b': {
    'es': 'Te quedas con las ganas y con el dinero.',
    'en': 'You keep the money and the itch.',
    'pt': 'Você fica com a vontade e com o dinheiro.',
  },
  'entrenoExtremo.b': {
    'es': 'Se te cargó la espalda a mitad de sesión.',
    'en': 'Your back locked up halfway through the session.',
    'pt': 'Suas costas travaram no meio da sessão.',
  },
  'excampeonGuantes.a': {
    'es': 'Te da una lección técnica que vale más que un mes de gym.',
    'en': 'He gives you a technical lesson worth more than a month in the gym.',
    'pt': 'Ele te dá uma aula técnica que vale mais que um mês de academia.',
  },
  'excampeonGuantes.b': {
    'es': 'Te pasó por encima y te dejó tocado. También se aprende así.',
    'en': 'He ran you over and left you sore. You learn that way too.',
    'pt': 'Ele passou por cima e te deixou machucado. Também se aprende assim.',
  },
  'especialistaTdd.b': {
    'es': 'Confianza o soberbia, ya se verá.',
    'en': 'Confidence or arrogance, we will find out.',
    'pt': 'Confiança ou arrogância, a gente vai ver.',
  },
  'fisioConfianza.b': {
    'es': 'El cuerpo sigue cargado, pero el bolsillo intacto.',
    'en': 'The body is still heavy, but the wallet is untouched.',
    'pt': 'O corpo continua carregado, mas o bolso intacto.',
  },
  'psicologo.b': {
    'es': 'Los fantasmas siguen ahí.',
    'en': 'The ghosts are still there.',
    'pt': 'Os fantasmas continuam lá.',
  },
  'nutricionistaNuevo.b': {
    'es': 'Sigues comiendo a ojo. El cuerpo lo nota en las últimas rondas.',
    'en': 'You still eat by eye. The body feels it in the last rounds.',
    'pt': 'Você continua comendo no olho. O corpo sente nos últimos rounds.',
  },
  'gimnasioRoto.a': {
    'es': 'El gym abre el lunes.',
    'en': 'The gym opens on Monday.',
    'pt': 'A academia abre na segunda.',
  },
  'sinDinero': {
    'es': 'No tienes los {coste} que cuesta {que}. Te quedas fuera.',
    'en': 'You do not have the {coste} that {que} costs. You are out.',
    'pt': 'Você não tem os {coste} que {que} custa. Fica de fora.',
  },
  'gimnasioRoto.b': {
    'es': 'Dos semanas entrenando en un parque.',
    'en': 'Two weeks training in a park.',
    'pt': 'Duas semanas treinando num parque.',
  },
  'accidenteCasa.a': {
    'es': 'Una semana perdida, pero el hombro queda sano.',
    'en': 'A week lost, but the shoulder comes back clean.',
    'pt': 'Uma semana perdida, mas o ombro fica são.',
  },
  'accidenteCasa.b': {
    'es': 'Lo que era una molestia se ha convertido en una lesión de verdad.',
    'en': 'What was a niggle has turned into a real injury.',
    'pt': 'O que era um incômodo virou uma lesão de verdade.',
  },
  'accidenteCasa.c': {
    'es': 'Esta vez has tenido suerte.',
    'en': 'This time you got lucky.',
    'pt': 'Dessa vez você teve sorte.',
  },
  'viejaLesion.b': {
    'es': 'Aguanta. De momento.',
    'en': 'It holds. For now.',
    'pt': 'Aguenta. Por enquanto.',
  },
  'corteInfernal.a': {
    'es': 'Das el peso, pero llegas vacío.',
    'en': 'You make weight, but you arrive empty.',
    'pt': 'Você bate o peso, mas chega vazio.',
  },
  'corteInfernal.b': {
    'es': 'Llegas al límite justo y sin vaciarte.',
    'en': 'You come in right on the limit and with something left.',
    'pt': 'Você chega no limite exato e sem se esvaziar.',
  },
  'catchweight.a': {
    'es': 'Peleas contra alguien más grande. La promotora te lo apunta a favor.',
    'en': 'You fight a bigger man. The promotion marks it in your favour.',
    'pt': 'Você luta contra alguém maior. A promoção anota isso a seu favor.',
  },
  'catchweight.b': {
    'es': 'Te respetan la postura, pero en la oficina toman nota.',
    'en': 'They respect the stance, but the office takes note.',
    'pt': 'Respeitam sua posição, mas no escritório anotam.',
  },
  'hermanoQuiereEntrenar.a': {
    'es': 'Enseñarle te recuerda por qué empezaste.',
    'en': 'Teaching him reminds you why you started.',
    'pt': 'Ensinar ele te lembra por que você começou.',
  },
  'peleaDeBar.a': {
    'es': 'Se lió más de la cuenta y alguien lo grabó.',
    'en': 'It got further out of hand than it should have, and someone filmed it.',
    'pt': 'A coisa foi mais longe do que devia e alguém filmou.',
  },
  'hollywood.a': {
    'es': 'Tres semanas sin entrenar en serio.',
    'en': 'Three weeks without serious training.',
    'pt': 'Três semanas sem treinar de verdade.',
  },
  'videojuegoLicencia.b': {
    'es': 'Tu cara sigue siendo solo tuya.',
    'en': 'Your face still belongs to you alone.',
    'pt': 'Seu rosto continua sendo só seu.',
  },
  'coachSeMarcha.a': {
    'es': 'Empiezas de cero lejos de casa, pero con quien te conoce.',
    'en': 'You start over far from home, but with the man who knows you.',
    'pt': 'Você recomeça longe de casa, mas com quem te conhece.',
  },
  'coachSeMarcha.b': {
    'es': 'El gym ya no suena igual sin él.',
    'en': 'The gym does not sound the same without him.',
    'pt': 'A academia não soa igual sem ele.',
  },
  'beefVestuario.a': {
    'es': 'El sparring se fue de las manos y los dos salisteis tocados.',
    'en': 'The sparring got out of hand and you both came out hurt.',
    'pt': 'O sparring saiu do controle e os dois saíram machucados.',
  },
  'promotorTurbio.a': {
    'es': 'No aceptas, pero haber escuchado ya te deja mal cuerpo. Y él tiene tu número.',
    'en': 'You say no, but having listened already sits badly. And he has your number.',
    'pt': 'Você recusa, mas ter ouvido já deixa um gosto ruim. E ele tem seu número.',
  },
  'promotorTurbio.b': {
    'es': 'Lo echas del gym. Eso también corre por el vestuario.',
    'en': 'You throw him out of the gym. That goes round the locker room too.',
    'pt': 'Você bota ele para fora. Isso também corre no vestiário.',
  },
  'cazatalentos.a': {
    'es': 'Te forzaste, se te vio nervioso y no impresionaste a nadie.',
    'en': 'You forced it, you looked nervous and you impressed nobody.',
    'pt': 'Você forçou, pareceu nervoso e não impressionou ninguém.',
  },
  'cazatalentos.b': {
    'es': 'Ni te inmutas. A los ojeadores eso también les dice algo.',
    'en': 'You do not even blink. That tells the scouts something too.',
    'pt': 'Você nem se abala. Isso também diz algo aos olheiros.',
  },
  'exhibicionBoxeo.a': {
    'es': 'El dinero entra. El respeto del vestuario baja un poco.',
    'en': 'The money comes in. The locker room respect drops a little.',
    'pt': 'O dinheiro entra. O respeito do vestiário cai um pouco.',
  },
  'sesionFotos.b': {
    'es': 'A la promotora no le hace ninguna gracia.',
    'en': 'The promotion is not amused.',
    'pt': 'A promoção não acha graça nenhuma.',
  },
  'acusacionEspionaje.b': {
    'es': 'El rumor se queda flotando.',
    'en': 'The rumour hangs in the air.',
    'pt': 'O boato fica no ar.',
  },
  'cursoReglas.b': {
    'es': 'Un fin de semana libre. Del reglamento, lo que ya sabías.',
    'en': 'A free weekend. On the rules, what you already knew.',
    'pt': 'Um fim de semana livre. Do regulamento, o que você já sabia.',
  },
  'esquinaCompanero.a': {
    'es': 'Ver una pelea desde la esquina enseña cosas que no se ven desde dentro.',
    'en': 'Watching a fight from the corner shows you things you cannot see from inside.',
    'pt': 'Ver uma luta do corner ensina coisas que não se veem de dentro.',
  },
  'consejoVeterano.b': {
    'es': 'Se encoge de hombros y se va.',
    'en': 'He shrugs and walks away.',
    'pt': 'Ele dá de ombros e vai embora.',
  },
  'sparringLesionado.b': {
    'es': 'Entrenas por debajo de tu nivel y se nota.',
    'en': 'You train below your level and it shows.',
    'pt': 'Você treina abaixo do seu nível e dá para notar.',
  },
  'patrocinadorCambio.a': {
    'es': 'Peleas más abierto. Y más expuesto.',
    'en': 'You fight more open. And more exposed.',
    'pt': 'Você luta mais aberto. E mais exposto.',
  },
  'patrocinadorCambio.b': {
    'es': 'Recortan el patrocinio.',
    'en': 'They cut the sponsorship.',
    'pt': 'Cortam o patrocínio.',
  },
  'fanAeropuerto.b': {
    'es': 'Lo cuenta en redes y no sale bien parado.',
    'en': 'He tells the story online and you do not come out of it well.',
    'pt': 'Ele conta nas redes e você não sai bem na foto.',
  },
  'dudaVestuario.a': {
    'es': 'Trabajas hasta vaciarte. A veces funciona.',
    'en': 'You work until there is nothing left. Sometimes it works.',
    'pt': 'Você trabalha até se esvaziar. Às vezes funciona.',
  },
  'dudaVestuario.b': {
    'es': 'Paras, respiras y vuelves a saber por qué haces esto.',
    'en': 'You stop, breathe, and remember why you do this.',
    'pt': 'Você para, respira e volta a saber por que faz isso.',
  },
};
