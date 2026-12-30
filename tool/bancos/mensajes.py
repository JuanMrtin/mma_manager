# Banco de los mensajes del móvil: lo que escribe cada uno y lo que puedes
# contestar. Cada frase va en español, inglés y portugués; `generar.py` saca de
# aquí `lib/mensajes_banco.dart` y su bloque de traducciones.
#
# Huecos: {0}, {1}... se rellenan al escribir el mensaje (lo dice el comentario
# de cada banco). Las frases de un banco se combinan entre sí (saludo, cuerpo,
# cierre) y el juego no repite las últimas que ha usado: hay cientos de
# mensajes distintos para cada situación.
#
# Las opciones: (efecto, banco de la contestación, [frases]). El efecto son
# cambios de verdad en la partida: dudas, fatiga, tirón, reputación, prensa,
# dinero, seguidores (en %), tensión en casa, ánimo del pupilo. Un efecto que
# empieza por "!" es una acción: "!visto" no escribe nada, "!bloquear" bloquea.

B = {}
O = {}


def b(clave, *frases):
    B[clave] = list(frases)


def o(clave, *opciones):
    O[clave] = list(opciones)


# ── MAMÁ ──────────────────────────────────────────────────────────────────
# {0}: tu nombre de pila.
b('mama.saludo',
  ('¡Hijo!', 'Son!', 'Filho!'),
  ('Cariño.', 'Sweetheart.', 'Querido.'),
  ('Hijo mío.', 'My boy.', 'Meu filho.'),
  ('Mi niño.', 'My baby.', 'Meu menino.'),
  ('Ay, hijo.', 'Oh, son.', 'Ai, filho.'),
  ('{0}, cariño.', '{0}, honey.', '{0}, querido.'),
  ('Mi campeón.', 'My champ.', 'Meu campeão.'),
  ('Hola, hijo.', 'Hi, son.', 'Oi, filho.'))
b('mama.gana',
  ('Vi la pelea con el corazón en un puño. ¿Estás bien?', 'I watched the fight with my heart in my mouth. Are you okay?', 'Vi a luta com o coração na mão. Você está bem?'),
  ('He gritado tanto que me ha llamado la vecina para ver si pasaba algo.', 'I screamed so much the neighbour called to check if something was wrong.', 'Gritei tanto que a vizinha ligou para saber se tinha acontecido algo.'),
  ('Muy orgullosa. Cuando vengas te hago tu comida favorita.', 'So proud. When you come home I\'ll make your favourite dish.', 'Muito orgulhosa. Quando vier, faço sua comida favorita.'),
  ('No he podido mirar el primer asalto, pero el resto sí. ¡Qué bien lo has hecho!', 'I couldn\'t watch the first round, but I saw the rest. You did so well!', 'Não consegui ver o primeiro round, mas o resto sim. Que bem você fez!'),
  ('Tu abuela lo ha visto en el bar del pueblo. Dice que todo el mundo aplaudía.', 'Your grandma watched it at the village bar. She says everyone was clapping.', 'Sua avó viu no bar da cidade. Disse que todo mundo aplaudia.'),
  ('Ya sé que no te gusta que te lo diga, pero cada vez que te pegan me muero un poco.', 'I know you don\'t like me saying it, but every time they hit you I die a little.', 'Sei que você não gosta que eu diga, mas cada vez que te batem eu morro um pouco.'),
  ('Me han llamado tus tías, las tres. Estamos todas como locas.', 'Your aunts called me, all three of them. We\'re all going crazy.', 'Suas tias me ligaram, as três. Estamos todas loucas.'),
  ('Qué nervios he pasado. Pero qué orgullo, hijo.', 'I was so nervous. But so proud, son.', 'Que nervoso eu fiquei. Mas que orgulho, filho.'),
  ('Lo he visto con tu padre en el sofá, cogidos de la mano como dos tontos.', 'I watched it with your father on the sofa, holding hands like two fools.', 'Vi com seu pai no sofá, de mãos dadas feito dois bobos.'))
b('mama.titulo',
  ('¡CAMPEÓN! Estoy llorando. Tu padre no para de llamar a todo el pueblo.', 'CHAMPION! I\'m crying. Your father won\'t stop calling the whole village.', 'CAMPEÃO! Estou chorando. Seu pai não para de ligar para a cidade inteira.'),
  ('Lo sabía. Lo supe siempre, desde que eras pequeño y no parabas quieto.', 'I knew it. I always knew it, since you were little and couldn\'t sit still.', 'Eu sabia. Sempre soube, desde pequeno, que você não parava quieto.'),
  ('Ese cinturón lo vamos a poner en el salón, que lo vea todo el que entre.', 'That belt is going in the living room, for everyone who comes in to see.', 'Esse cinturão vai ficar na sala, para todo mundo que entrar ver.'),
  ('No me lo creo. Mi hijo, campeón. Repítemelo, que no me lo creo.', 'I can\'t believe it. My son, champion. Say it again, I can\'t believe it.', 'Não acredito. Meu filho, campeão. Repete, que eu não acredito.'),
  ('Tu abuelo estaría tan orgulloso. Esta noche ha estado contigo, lo sé.', 'Your grandpa would be so proud. He was with you tonight, I know it.', 'Seu avô estaria tão orgulhoso. Esta noite ele esteve com você, eu sei.'))
b('mama.pierde',
  ('Has peleado como un jabato. Para mí has ganado.', 'You fought like a lion. For me, you won.', 'Você lutou como um leão. Para mim, você ganhou.'),
  ('Ha estado cerca. Eres el mejor para mí, gane quien gane.', 'It was close. You\'re the best to me, whoever wins.', 'Foi por pouco. Você é o melhor para mim, ganhe quem ganhar.'),
  ('Los jueces no saben lo que es esto. Tú tranquilo.', 'Judges have no idea. Don\'t you worry.', 'Os juízes não entendem nada. Fica tranquilo.'),
  ('Descansa, hijo. Mañana será otro día.', 'Rest, son. Tomorrow is another day.', 'Descansa, filho. Amanhã é outro dia.'),
  ('Lo importante es que vuelvas a casa sano. Lo demás tiene arreglo.', 'What matters is that you come home healthy. Everything else can be fixed.', 'O importante é voltar para casa inteiro. O resto tem jeito.'),
  ('Ya verás como la próxima es tuya. Te conozco.', 'You\'ll see, the next one is yours. I know you.', 'Você vai ver, a próxima é sua. Eu te conheço.'))
b('mama.ko',
  ('¿Estás bien? Dime algo en cuanto puedas, por favor.', 'Are you okay? Tell me something as soon as you can, please.', 'Você está bem? Me diz algo assim que puder, por favor.'),
  ('Te vi caer y se me paró el corazón. Llámame, aunque sea un minuto.', 'I saw you fall and my heart stopped. Call me, even for a minute.', 'Te vi cair e meu coração parou. Me liga, nem que seja um minuto.'),
  ('No me contestas y estoy muy asustada. Un mensaje, solo uno.', 'You\'re not answering and I\'m really scared. One message, just one.', 'Você não responde e estou muito assustada. Uma mensagem, só uma.'),
  ('¿Te han llevado al hospital? Tu padre dice que es lo normal, pero dímelo tú.', 'Did they take you to hospital? Your father says it\'s normal, but tell me yourself.', 'Te levaram ao hospital? Seu pai diz que é normal, mas me diz você.'),
  ('Hijo, por favor. No sé nada de ti desde que te levantaron.', 'Son, please. I haven\'t heard a thing since they got you up.', 'Filho, por favor. Não sei nada de você desde que te levantaram.'))
b('mama.empate',
  ('Ni pa ti ni pa él. Yo te di ganador, que lo sepas.', 'Neither for you nor for him. I had you winning, just so you know.', 'Nem para você nem para ele. Eu te dei a vitória, que fique claro.'),
  ('Un empate. No sé si alegrarme o enfadarme con los jueces.', 'A draw. I don\'t know whether to be happy or angry at the judges.', 'Um empate. Não sei se fico feliz ou brava com os juízes.'),
  ('Lo importante es que estás entero. ¿Estás entero?', 'What matters is you\'re in one piece. Are you in one piece?', 'O importante é que você está inteiro. Está inteiro?'))
b('mama.cierre',
  ('Te quiero.', 'I love you.', 'Te amo.'),
  ('Llama cuando puedas.', 'Call when you can.', 'Liga quando puder.'),
  ('Abrígate al salir, que refresca.', 'Wrap up when you go out, it\'s chilly.', 'Se agasalha ao sair, que está frio.'),
  ('Come algo, que te conozco.', 'Eat something, I know you.', 'Come alguma coisa, que eu te conheço.'),
  ('Tu padre te manda un abrazo.', 'Your father sends you a hug.', 'Seu pai te manda um abraço.'),
  ('Besos, muchos.', 'Lots of kisses.', 'Beijos, muitos.'),
  ('Descansa.', 'Get some rest.', 'Descansa.'),
  ('La abuela pregunta por ti.', 'Grandma\'s asking about you.', 'A vovó está perguntando por você.'))
b('mama.resp.carino',
  ('Y yo a ti, mi vida. Descansa.', 'And I love you, my darling. Rest.', 'Eu também, minha vida. Descansa.'),
  ('Eso me gusta oírlo. Un beso enorme.', 'I love hearing that. A huge kiss.', 'Adoro ouvir isso. Um beijo enorme.'),
  ('Ay, que me haces llorar otra vez.', 'Oh, you\'re making me cry again.', 'Ai, você está me fazendo chorar de novo.'),
  ('Lo sé, cariño. Mañana te llamo yo.', 'I know, honey. I\'ll call you tomorrow.', 'Eu sei, querido. Amanhã eu te ligo.'))
b('mama.resp.orgullo',
  ('¡Claro que lo vi! Y lo he grabado, que tu padre lo quiere ver otra vez.', 'Of course I saw it! And I recorded it, your father wants to watch it again.', 'Claro que vi! E gravei, que seu pai quer ver de novo.'),
  ('Lo vi entero, con los ojos tapados la mitad del tiempo.', 'I watched it all, with my eyes covered half the time.', 'Vi inteiro, com os olhos tapados metade do tempo.'),
  ('Lo vi, lo vi. Y lo ha visto medio barrio.', 'I saw it, I saw it. And so did half the neighbourhood.', 'Vi, vi. E meio bairro também viu.'))
b('mama.resp.descansa',
  ('Vale, pero mañana sin falta.', 'Okay, but tomorrow without fail.', 'Tá, mas amanhã sem falta.'),
  ('Duerme, que te hace falta. Te quiero.', 'Sleep, you need it. Love you.', 'Dorme, que você precisa. Te amo.'),
  ('Sí, sí, a dormir. Y bebe agua.', 'Yes, yes, off to sleep. And drink some water.', 'Sim, sim, vai dormir. E bebe água.'))
b('mama.resp.alivio',
  ('Ay, menos mal. Ahora ya puedo respirar.', 'Oh, thank goodness. Now I can breathe.', 'Ai, ainda bem. Agora consigo respirar.'),
  ('Gracias por decírmelo. Llevaba una hora mirando el móvil.', 'Thanks for telling me. I\'d been staring at my phone for an hour.', 'Obrigada por avisar. Estava há uma hora olhando o celular.'),
  ('Vale. Pero mañana vienes a comer, que te quiero ver la cara.', 'Okay. But you\'re coming for lunch tomorrow, I want to see your face.', 'Tá. Mas amanhã você vem almoçar, quero ver sua cara.'))
b('mama.resp.consuelo',
  ('Los días malos también pasan. Aquí estamos para lo que haga falta.', 'Bad days pass too. We\'re here for whatever you need.', 'Os dias ruins também passam. Estamos aqui para o que precisar.'),
  ('Ven a casa unos días. Te sentará bien.', 'Come home for a few days. It\'ll do you good.', 'Vem para casa uns dias. Vai te fazer bem.'),
  ('Ya lo sé, hijo. Mañana lo verás de otra manera.', 'I know, son. Tomorrow you\'ll see it differently.', 'Eu sei, filho. Amanhã você vai ver de outro jeito.'))
b('mama.resp.espera',
  ('Vale. Solo quería saber que estás bien.', 'Okay. I just wanted to know you\'re fine.', 'Tá. Só queria saber se você está bem.'),
  ('Aquí estoy cuando quieras.', 'I\'m here whenever you want.', 'Estou aqui quando quiser.'))
o('mama.gana',
  ('dudas:-2', 'mama.resp.carino', [('Gracias, mamá. Te quiero mucho.', 'Thanks, Mum. Love you lots.', 'Obrigado, mãe. Te amo muito.'), ('Gracias por estar siempre ahí.', 'Thanks for always being there.', 'Obrigado por estar sempre aí.')]),
  ('dudas:-2', 'mama.resp.orgullo', [('¿Lo viste? ¡Lo viste!', 'Did you see it? Did you see it!', 'Você viu? Você viu!'), ('¿Viste el final? Dime que lo viste.', 'Did you see the finish? Tell me you saw it.', 'Você viu o final? Diz que viu.')]),
  ('fatiga:-3', 'mama.resp.descansa', [('Mañana te llamo, estoy reventado.', 'I\'ll call tomorrow, I\'m wrecked.', 'Amanhã te ligo, estou destruído.'), ('Estoy muerto. Mañana hablamos, ¿vale?', 'I\'m dead tired. Talk tomorrow, okay?', 'Estou morto. Amanhã a gente fala, tá?')]))
o('mama.pierde',
  ('dudas:-2', 'mama.resp.alivio', [('Estoy bien, de verdad. No te preocupes.', 'I\'m fine, really. Don\'t worry.', 'Estou bem, de verdade. Não se preocupa.'), ('Tranquila, estoy entero.', 'Relax, I\'m in one piece.', 'Calma, estou inteiro.')]),
  ('dudas:-4', 'mama.resp.consuelo', [('Ha sido un mal día, mamá.', 'It\'s been a bad day, Mum.', 'Foi um dia ruim, mãe.'), ('Me duele más la cabeza que la cara, ya me entiendes.', 'My head hurts more than my face, you know what I mean.', 'A cabeça dói mais que o rosto, você me entende.')]),
  ('', 'mama.resp.espera', [('Ahora no puedo hablar.', 'I can\'t talk right now.', 'Agora não posso falar.'), ('Luego te escribo.', 'I\'ll text you later.', 'Depois te escrevo.')]))

# ── PAPÁ ───────────────────────────────────────────────────────────────────
b('papa.gana',
  ('Muy bien.', 'Very good.', 'Muito bem.'),
  ('Bien hecho, campeón. Tu madre llorando, yo también un poco.', 'Well done, champ. Your mother\'s crying, me a bit too.', 'Muito bem, campeão. Sua mãe chorando, eu também um pouco.'),
  ('Esa derecha la has sacado de mí.', 'You got that right hand from me.', 'Essa direita você puxou de mim.'),
  ('Orgulloso. No digo más que se me pone la voz rara hasta por escrito.', 'Proud. I won\'t say more, my voice goes funny even in writing.', 'Orgulhoso. Não digo mais, que até por escrito a voz fica estranha.'),
  ('Lo he visto en el bar con los del dominó. Invitas tú a la próxima ronda.', 'Watched it at the bar with the domino lads. Next round\'s on you.', 'Vi no bar com o pessoal do dominó. A próxima rodada é por sua conta.'),
  ('Así se hace. Ni un paso atrás.', 'That\'s how it\'s done. Not one step back.', 'É assim que se faz. Nenhum passo atrás.'))
b('papa.pierde',
  ('Cabeza alta.', 'Head up.', 'Cabeça erguida.'),
  ('Se pierde y se aprende. Mañana a entrenar.', 'You lose and you learn. Training tomorrow.', 'Perde-se e aprende-se. Amanhã, treino.'),
  ('El otro era bueno. Tú también. Hoy le tocó a él.', 'The other guy was good. So are you. Today was his day.', 'O outro era bom. Você também. Hoje foi a vez dele.'),
  ('Tu madre está bien, no te preocupes por ella. Preocúpate de ti.', 'Your mother\'s fine, don\'t worry about her. Worry about yourself.', 'Sua mãe está bem, não se preocupe com ela. Cuide de você.'),
  ('Estoy aquí. Para lo que sea.', 'I\'m here. For whatever.', 'Estou aqui. Para o que for.'))

# ── LA FAMILIA (grupo) ──────────────────────────────────────────────────────
b('familia.gana',
  ('¡¡QUÉ MÁQUINA!!', 'WHAT A BEAST!!', 'QUE MÁQUINA!!'),
  ('Lo he puesto en el estado y ya tengo veinte mensajes.', 'I put it on my status and I\'ve already got twenty messages.', 'Coloquei no status e já tenho vinte mensagens.'),
  ('El primo famoso. Mañana lo cuento en el trabajo.', 'The famous cousin. I\'m telling everyone at work tomorrow.', 'O primo famoso. Amanhã conto no trabalho.'),
  ('Os juro que he saltado del sofá y me he dado con la lámpara.', 'I swear I jumped off the sofa and hit the lamp.', 'Juro que pulei do sofá e bati na luminária.'),
  ('Enhorabuena, cariño. Lo he visto con las gafas de cerca y todo.', 'Congratulations, love. I watched it with my reading glasses and everything.', 'Parabéns, querido. Vi até com os óculos de perto.'),
  ('¿Cuándo vienes al pueblo? Que te queremos hacer una comida.', 'When are you coming to the village? We want to throw you a lunch.', 'Quando você vem para a cidade? Queremos fazer um almoço.'),
  ('La abuela ha dicho "ese es mi nieto" tres veces seguidas.', 'Grandma said "that\'s my grandson" three times in a row.', 'A vovó disse "esse é meu neto" três vezes seguidas.'),
  ('Ya me ha preguntado la del súper si eres tú el de la tele.', 'The lady at the supermarket already asked if you\'re the one on TV.', 'A moça do mercado já perguntou se você é o da TV.'))
b('familia.pierde',
  ('Ánimo, primo. La próxima es tuya.', 'Chin up, cuz. The next one\'s yours.', 'Ânimo, primo. A próxima é sua.'),
  ('Estamos contigo. Siempre.', 'We\'re with you. Always.', 'Estamos com você. Sempre.'),
  ('Para mí ganaste. Y para la abuela también, que es la que manda.', 'You won for me. And for grandma too, and she\'s the boss.', 'Para mim você ganhou. E para a vovó também, que é quem manda.'),
  ('Cariño, descansa y no leas nada de internet esta noche.', 'Honey, rest and don\'t read anything online tonight.', 'Querido, descansa e não leia nada da internet hoje.'),
  ('Un mal día lo tiene cualquiera. Te queremos.', 'Anyone can have a bad day. We love you.', 'Qualquer um tem um dia ruim. Te amamos.'))
b('familia.miembros',
  ('Tía Carmen', 'Tía Carmen', 'Tía Carmen'),
  ('Primo Luis', 'Primo Luis', 'Primo Luis'),
  ('Abuela', 'Grandma', 'Vovó'),
  ('Prima Lucía', 'Prima Lucía', 'Prima Lucía'),
  ('Tío Paco', 'Tío Paco', 'Tío Paco'))
b('familia.resp',
  ('¡Te queremos!', 'We love you!', 'Te amamos!'),
  ('Eso, eso. Y a ver cuándo vienes.', 'That\'s it. And let\'s see when you come over.', 'Isso aí. E vê se aparece.'),
  ('Ya está bien de dar las gracias, que es tu familia.', 'Enough thanking us, we\'re your family.', 'Chega de agradecer, somos sua família.'))
b('familia.resp.comida',
  ('¡Hecho! Yo llevo la tortilla.', 'Deal! I\'ll bring the tortilla.', 'Fechado! Eu levo a tortilha.'),
  ('Apuntado. Y nada de pagar tú todo, eh.', 'Noted. And you\'re not paying for everything, okay.', 'Anotado. E nada de pagar tudo sozinho, hein.'),
  ('Este domingo, en casa de la abuela. Que no se te olvide.', 'This Sunday, at grandma\'s. Don\'t forget.', 'Este domingo, na casa da vovó. Não esquece.'))
o('familia',
  ('dudas:-1', 'familia.resp', [('¡Gracias, familia! Os quiero.', 'Thanks, family! Love you all.', 'Obrigado, família! Amo vocês.'), ('Gracias a todos. Esto también es vuestro.', 'Thanks everyone. This is yours too.', 'Obrigado a todos. Isso também é de vocês.')]),
  ('dinero:-150,dudas:-2', 'familia.resp.comida', [('Este domingo invito yo a comer.', 'Lunch is on me this Sunday.', 'Este domingo eu pago o almoço.'), ('Comida familiar el domingo. Pago yo.', 'Family lunch on Sunday. My treat.', 'Almoço em família no domingo. Eu pago.')]),
  ('!visto', '', [('Silenciar el grupo', 'Mute the group', 'Silenciar o grupo')]))

# ── TU ENTRENADOR ──────────────────────────────────────────────────────────
b('coach.excelente',
  ('Eso ha sido de libro. Disfrútalo hoy; el lunes, a trabajar.', 'That was textbook. Enjoy it today; Monday, back to work.', 'Isso foi de manual. Aproveita hoje; segunda, trabalho.'),
  ('Pocas veces he visto una pelea tan bien hecha. Enhorabuena.', 'I\'ve rarely seen a fight done so well. Congratulations.', 'Poucas vezes vi uma luta tão bem feita. Parabéns.'),
  ('Hiciste exactamente lo que trabajamos. Ni una cosa más, ni una menos.', 'You did exactly what we worked on. Not one thing more, not one less.', 'Você fez exatamente o que treinamos. Nem uma coisa a mais, nem a menos.'),
  ('Llevo veinte años en esto y hoy me has emocionado.', 'I\'ve been doing this twenty years and today you moved me.', 'Estou nisso há vinte anos e hoje você me emocionou.'),
  ('El trabajo de estas semanas se ha visto en cada asalto. Orgulloso.', 'These weeks of work showed in every round. Proud.', 'O trabalho destas semanas apareceu em cada round. Orgulhoso.'),
  ('Así se pelea. Ahora, a no creérselo.', 'That\'s how you fight. Now, don\'t let it go to your head.', 'É assim que se luta. Agora, não vai se achar.'))
b('coach.bien',
  ('Bien hecho. Hay cosas que pulir, pero el plan funcionó.', 'Well done. Some things to polish, but the plan worked.', 'Muito bem. Tem coisas para ajustar, mas o plano funcionou.'),
  ('Ganaste bien. El lunes vemos el vídeo con calma.', 'You won well. Monday we\'ll watch the tape calmly.', 'Você ganhou bem. Segunda vemos o vídeo com calma.'),
  ('Buen trabajo. En el segundo asalto bajaste la guardia; lo hablamos.', 'Good work. You dropped your guard in the second round; we\'ll talk.', 'Bom trabalho. No segundo round você baixou a guarda; a gente conversa.'),
  ('Victoria merecida. Ahora toca descansar de verdad, nada de gimnasio esta semana.', 'Deserved win. Now rest for real, no gym this week.', 'Vitória merecida. Agora descansa de verdade, nada de academia esta semana.'),
  ('Contento. No perfecto, pero contento.', 'Happy. Not perfect, but happy.', 'Contente. Não perfeito, mas contente.'),
  ('Lo que hiciste en la distancia corta fue muy bueno. Lo otro, a mejorar.', 'What you did up close was very good. The rest, to improve.', 'O que você fez na curta distância foi muito bom. O resto, a melhorar.'))
b('coach.gana_mal',
  ('Victoria, pero no me gustó. Tenemos mucho que corregir.', 'A win, but I didn\'t like it. We\'ve got a lot to fix.', 'Vitória, mas não gostei. Temos muito a corrigir.'),
  ('Ganar así cuenta igual, pero no te acostumbres.', 'Winning like that counts the same, but don\'t get used to it.', 'Ganhar assim conta igual, mas não se acostuma.'),
  ('Te salvó el corazón, no la cabeza. Hay que hablar.', 'Your heart saved you, not your head. We need to talk.', 'O coração te salvou, não a cabeça. Precisamos conversar.'),
  ('Contra uno de los de arriba, esa pelea la pierdes. Lunes, a las diez.', 'Against one of the top guys, you lose that fight. Monday, ten o\'clock.', 'Contra um dos de cima, essa luta você perde. Segunda, às dez.'))
b('coach.pierde_bien',
  ('Hiciste muchas cosas bien. A veces no basta. Levanta la cabeza.', 'You did a lot right. Sometimes it\'s not enough. Head up.', 'Você fez muita coisa certa. Às vezes não basta. Cabeça erguida.'),
  ('No te castigues: peleaste bien. Lo vemos el lunes.', 'Don\'t beat yourself up: you fought well. See you Monday.', 'Não se culpe: você lutou bem. A gente vê na segunda.'),
  ('Las tarjetas no me convencen, pero ya da igual. Seguimos.', 'I\'m not convinced by the scorecards, but it doesn\'t matter now. We go on.', 'As papeletas não me convencem, mas agora tanto faz. Seguimos.'),
  ('Perder así no es fracasar. Es aprender caro.', 'Losing like that isn\'t failing. It\'s learning the expensive way.', 'Perder assim não é fracassar. É aprender caro.'))
b('coach.pierde_mal',
  ('Hoy no era tu noche. Descansa y lo hablamos con calma.', 'It wasn\'t your night. Rest and we\'ll talk calmly.', 'Hoje não era sua noite. Descansa e conversamos com calma.'),
  ('Mal día. Pasa, a todos nos pasa. Lo importante es lo que hagas ahora.', 'Bad day. It happens to everyone. What matters is what you do now.', 'Dia ruim. Acontece com todo mundo. O importante é o que você faz agora.'),
  ('No seguiste el plan y lo pagamos. Esto también es culpa mía; lo arreglamos juntos.', 'You didn\'t follow the plan and we paid for it. It\'s on me too; we\'ll fix it together.', 'Você não seguiu o plano e pagamos por isso. A culpa também é minha; vamos consertar juntos.'),
  ('Dos semanas sin guantes. Luego, desde cero.', 'Two weeks without gloves. Then, from scratch.', 'Duas semanas sem luvas. Depois, do zero.'))
b('coach.empate',
  ('Un empate es una pelea que se te escapó. Lo vemos.', 'A draw is a fight that slipped away. We\'ll review it.', 'Um empate é uma luta que escapou. Vamos ver.'),
  ('Los dos últimos asaltos tenías que haber apretado más.', 'You should have pushed harder in the last two rounds.', 'Nos dois últimos rounds você devia ter apertado mais.'))
b('coach.firma',
  ('Ya tenemos fecha y rival: {0}. Mañana empezamos con el plan.', 'We\'ve got a date and an opponent: {0}. Tomorrow we start on the plan.', 'Já temos data e rival: {0}. Amanhã começamos com o plano.'),
  ('He visto tres peleas de {0}. Se puede ganar, pero hay que hacer las cosas muy bien.', 'I\'ve watched three of {0}\'s fights. It\'s winnable, but we have to do things very well.', 'Vi três lutas de {0}. Dá para ganhar, mas temos que fazer tudo muito bem.'),
  ('{0}. Buen rival para ver dónde estamos de verdad.', '{0}. A good opponent to see where we really are.', '{0}. Bom rival para ver onde estamos de verdade.'),
  ('A partir de mañana, campamento. Nada de cenas ni de salir, ya lo sabes.', 'From tomorrow, camp. No dinners, no going out, you know the drill.', 'A partir de amanhã, camp. Nada de jantares nem de sair, você já sabe.'),
  ('Me ha llamado la promotora. Contra {0}. Lo vamos a preparar a conciencia.', 'The promotion called me. Against {0}. We\'ll prepare thoroughly.', 'A promotora me ligou. Contra {0}. Vamos preparar a fundo.'))
b('coach.semana',
  ('Esta semana, poco y bueno. Lo difícil ya está hecho.', 'This week, little and good. The hard part is done.', 'Esta semana, pouco e bom. O difícil já foi feito.'),
  ('Pesaje en unos días. Controla la báscula y no hagas tonterías.', 'Weigh-in in a few days. Watch the scale and don\'t do anything stupid.', 'Pesagem em poucos dias. Controla a balança e não faz besteira.'),
  ('Duerme. Es lo que más te va a ayudar ahora mismo.', 'Sleep. That\'s what will help you most right now.', 'Dorme. É o que mais vai te ajudar agora.'),
  ('Nada de leer lo que dicen en las redes esta semana. Nada.', 'Don\'t read what they say on social media this week. Nothing.', 'Nada de ler o que dizem nas redes esta semana. Nada.'),
  ('Repasamos el plan una vez más el jueves y ya no se toca.', 'We go over the plan once more on Thursday and then it\'s set.', 'Repassamos o plano mais uma vez na quinta e não se mexe mais.'))
b('coach.resp.trabajo',
  ('Eso quiero oír. A las diez en el gimnasio.', 'That\'s what I want to hear. Ten o\'clock at the gym.', 'É isso que quero ouvir. Às dez na academia.'),
  ('Perfecto. Traigo el vídeo cortado.', 'Perfect. I\'ll bring the tape cut up.', 'Perfeito. Levo o vídeo cortado.'),
  ('Así me gusta. Pero primero, dormir.', 'That\'s how I like it. But first, sleep.', 'Assim que eu gosto. Mas primeiro, dormir.'))
b('coach.resp.descanso',
  ('Te los has ganado. Desconecta.', 'You\'ve earned it. Switch off.', 'Você mereceu. Desliga.'),
  ('De acuerdo. Una semana. Ni una más.', 'Agreed. One week. Not one more.', 'Combinado. Uma semana. Nem uma a mais.'),
  ('Bien pensado. La cabeza también entrena descansando.', 'Good thinking. The mind trains when resting too.', 'Bem pensado. A cabeça também treina descansando.'))
b('coach.resp.discute',
  ('Puede ser. El lunes lo vemos en el vídeo y me lo enseñas.', 'Could be. Monday we\'ll watch the tape and you show me.', 'Pode ser. Segunda vemos no vídeo e você me mostra.'),
  ('Desde dentro se ve distinto, sí. Pero el vídeo no miente.', 'It looks different from inside, sure. But the tape doesn\'t lie.', 'De dentro parece diferente, sim. Mas o vídeo não mente.'),
  ('Vale. Hablamos en frío, que en caliente no sale nada bueno.', 'Okay. We\'ll talk with a cool head, nothing good comes out hot.', 'Tá. Conversamos com a cabeça fria, de cabeça quente não sai nada bom.'))
b('coach.resp.calma',
  ('Si no lo fuera, no te lo habría traído. Confía.', 'If it weren\'t, I wouldn\'t have brought it to you. Trust me.', 'Se não fosse, eu não teria trazido. Confia.'),
  ('Las dudas, en el gimnasio. Allí se van.', 'Leave the doubts in the gym. That\'s where they go away.', 'As dúvidas, na academia. Lá elas vão embora.'))
b('coach.resp.listo',
  ('Eso es. Mañana a las nueve.', 'That\'s it. Tomorrow at nine.', 'Isso aí. Amanhã às nove.'),
  ('Esa es la actitud. Ahora, a trabajar.', 'That\'s the attitude. Now, to work.', 'Essa é a atitude. Agora, trabalho.'))
o('coach.tras',
  ('dudas:-2', 'coach.resp.trabajo', [('Tienes razón. El lunes, al vídeo.', 'You\'re right. Monday, tape study.', 'Você tem razão. Segunda, vídeo.'), ('Lo que digas, coach. ¿A qué hora?', 'Whatever you say, coach. What time?', 'O que você disser, coach. Que horas?')]),
  ('fatiga:-8', 'coach.resp.descanso', [('Necesito unos días fuera.', 'I need a few days away.', 'Preciso de uns dias fora.'), ('Me voy unos días a desconectar.', 'I\'m going away a few days to switch off.', 'Vou uns dias desconectar.')]),
  ('dudas:1', 'coach.resp.discute', [('Desde dentro vi cosas distintas.', 'From inside I saw things differently.', 'De dentro eu vi coisas diferentes.'), ('No estoy de acuerdo con la esquina.', 'I don\'t agree with the corner.', 'Não concordo com o córner.')]))
o('coach.firma',
  ('dudas:-2', 'coach.resp.listo', [('Estoy listo. A muerte.', 'I\'m ready. All in.', 'Estou pronto. Com tudo.'), ('Dime la hora y allí estoy.', 'Tell me the time and I\'ll be there.', 'Me diz a hora e estou lá.')]),
  ('dudas:2', 'coach.resp.calma', [('¿Seguro que es buena idea?', 'Are you sure it\'s a good idea?', 'Tem certeza de que é uma boa ideia?'), ('No sé si llego bien a esta.', 'Not sure I\'m in shape for this one.', 'Não sei se chego bem nessa.')]))
o('coach.semana',
  ('dudas:-1', 'coach.resp.listo', [('Entendido. Cabeza fría.', 'Understood. Cool head.', 'Entendido. Cabeça fria.'), ('Todo bajo control.', 'All under control.', 'Tudo sob controle.')]),
  ('!visto', '', [('Dejarlo en visto', 'Leave on read', 'Deixar no visto')]))

# ── EL RIVAL ───────────────────────────────────────────────────────────────
b('rival.gana_rival',
  ('Te lo dije. Pon la revancha cuando quieras, pero el resultado será el mismo.', 'Told you. Set up the rematch whenever, the result will be the same.', 'Eu te disse. Marca a revanche quando quiser, o resultado vai ser o mesmo.'),
  ('Mucho hablar. Al final, la jaula pone a cada uno en su sitio.', 'Lots of talk. In the end, the cage puts everyone in their place.', 'Muita conversa. No fim, o cage coloca cada um no seu lugar.'),
  ('Guárdate las excusas. Hoy fui mejor y lo sabes.', 'Save the excuses. I was better tonight and you know it.', 'Guarda as desculpas. Hoje fui melhor e você sabe.'),
  ('Se acabó el cuento. Ahora, a ver quién te pone otra vez delante de mí.', 'Story\'s over. Now let\'s see who puts you in front of me again.', 'Acabou a história. Agora vamos ver quem te coloca na minha frente de novo.'))
b('rival.gana',
  ('Buena pelea. Respeto.', 'Good fight. Respect.', 'Boa luta. Respeito.'),
  ('Pegas fuerte. Suerte en lo que venga.', 'You hit hard. Good luck with what\'s next.', 'Você bate forte. Boa sorte no que vier.'),
  ('Gracias por la pelea. Me hiciste trabajar de verdad.', 'Thanks for the fight. You made me work for real.', 'Obrigado pela luta. Você me fez trabalhar de verdade.'),
  ('Esta noche me tocó a mí. Volverás más fuerte, seguro.', 'Tonight was my night. You\'ll come back stronger, I\'m sure.', 'Hoje foi minha vez. Você vai voltar mais forte, com certeza.'),
  ('Cuídate esa ceja. Un placer compartir jaula.', 'Take care of that eyebrow. A pleasure sharing the cage.', 'Cuida dessa sobrancelha. Um prazer dividir o cage.'))
b('rival.pierde_rival',
  ('Hoy fue tu noche. Quiero la revancha.', 'Tonight was your night. I want the rematch.', 'Hoje foi sua noite. Quero a revanche.'),
  ('No ha terminado. Nos volveremos a ver.', 'It\'s not over. We\'ll meet again.', 'Não acabou. A gente vai se ver de novo.'),
  ('Disfrútalo mientras dure.', 'Enjoy it while it lasts.', 'Aproveita enquanto dura.'),
  ('Suerte, nada más. La próxima no te salva nadie.', 'Luck, nothing more. Next time nobody saves you.', 'Sorte, nada mais. Na próxima ninguém te salva.'))
b('rival.pierde',
  ('Enhorabuena. Fuiste mejor hoy.', 'Congratulations. You were better today.', 'Parabéns. Você foi melhor hoje.'),
  ('Me has ganado bien. Respeto total.', 'You beat me fair and square. Total respect.', 'Você me ganhou bem. Respeito total.'),
  ('Qué mano tienes. Todavía me pita el oído.', 'What a hand you have. My ear\'s still ringing.', 'Que mão você tem. Meu ouvido ainda está zunindo.'),
  ('Gracias por la oportunidad. Me llevo una lección.', 'Thanks for the opportunity. I\'m taking a lesson away.', 'Obrigado pela oportunidade. Levo uma lição.'),
  ('Suerte en lo que venga. Llegarás lejos.', 'Good luck with what\'s next. You\'ll go far.', 'Boa sorte no que vier. Você vai longe.'))
b('rival.firma',
  ('Nos vemos esa noche. Que gane el mejor.', 'See you on the night. May the best man win.', 'Nos vemos nessa noite. Que vença o melhor.'),
  ('He visto tus peleas. Va a ser una buena noche.', 'I\'ve watched your fights. It\'s going to be a good night.', 'Vi suas lutas. Vai ser uma boa noite.'),
  ('Respeto, pero voy a ir a por ti desde la campana.', 'Respect, but I\'m coming for you from the bell.', 'Respeito, mas vou para cima de você desde o gongo.'),
  ('Buena suerte en el campamento. La vas a necesitar.', 'Good luck in camp. You\'re going to need it.', 'Boa sorte no camp. Você vai precisar.'),
  ('Me han dicho que aceptaste rápido. Me gusta.', 'They told me you accepted quickly. I like that.', 'Me disseram que você aceitou rápido. Gostei.'))
b('rival.firma_rival',
  ('Esta vez no te vas a librar.', 'This time you won\'t get away.', 'Desta vez você não escapa.'),
  ('Llevo meses esperando esto. Prepárate.', 'I\'ve been waiting months for this. Get ready.', 'Estou há meses esperando isso. Se prepara.'),
  ('Ve preparando la excusa. Las vas a necesitar todas.', 'Start preparing your excuse. You\'ll need all of them.', 'Vai preparando a desculpa. Você vai precisar de todas.'),
  ('Cuenta los días. Yo ya los estoy contando.', 'Count the days. I\'m already counting them.', 'Conta os dias. Eu já estou contando.'))
b('rival.resp.respeto',
  ('Igualmente. Un abrazo.', 'Likewise. Take care.', 'Igualmente. Um abraço.'),
  ('Gracias. Así da gusto.', 'Thanks. That\'s how it should be.', 'Obrigado. Assim dá gosto.'),
  ('Respeto. Nos vemos por ahí.', 'Respect. See you around.', 'Respeito. A gente se vê por aí.'))
b('rival.resp.pique',
  ('Cuando quieras. Dile a tu promotora que me llame.', 'Whenever you want. Tell your promotion to call me.', 'Quando quiser. Fala para sua promotora me ligar.'),
  ('Habla en la jaula, no por aquí.', 'Talk in the cage, not here.', 'Fala no cage, não aqui.'),
  ('Ya veremos quién se ríe al final.', 'We\'ll see who\'s laughing at the end.', 'Vamos ver quem ri por último.'),
  ('Jajaja. Lo guardo para la rueda de prensa.', 'Hahaha. I\'m saving that for the press conference.', 'Kkkkk. Guardo isso para a coletiva.'))
o('rival',
  ('rep:1', 'rival.resp.respeto', [('Respeto. Buena pelea.', 'Respect. Good fight.', 'Respeito. Boa luta.'), ('Gracias. Fue un honor.', 'Thanks. It was an honour.', 'Obrigado. Foi uma honra.')]),
  ('tiron:2,rep:-1', 'rival.resp.pique', [('Cuando quieras, la revancha.', 'Whenever you want, the rematch.', 'Quando quiser, a revanche.'), ('Ve contando los días hasta la próxima.', 'Start counting the days till the next one.', 'Vai contando os dias até a próxima.')]),
  ('!visto', '', [('Dejarlo en visto', 'Leave on read', 'Deixar no visto')]))
o('rival.firma',
  ('rep:1', 'rival.resp.respeto', [('Que gane el mejor.', 'May the best man win.', 'Que vença o melhor.'), ('Nos vemos allí. Respeto.', 'See you there. Respect.', 'Nos vemos lá. Respeito.')]),
  ('tiron:3,rep:-1', 'rival.resp.pique', [('Te voy a dormir en el primero.', 'I\'m putting you to sleep in the first.', 'Vou te apagar no primeiro.'), ('Disfruta las semanas que te quedan de invicto.', 'Enjoy the weeks you have left unbeaten.', 'Aproveita as semanas que restam de invicto.')]),
  ('!visto', '', [('Dejarlo en visto', 'Leave on read', 'Deixar no visto')]))

# ── EL VESTUARIO (grupo del gimnasio) ───────────────────────────────────────
b('vestuario.miembros',
  ('Kike', 'Kike', 'Kike'), ('Toni', 'Toni', 'Toni'), ('Dani el Toro', 'Dani el Toro', 'Dani el Toro'),
  ('Marcos', 'Marcos', 'Marcos'), ('Lucas (sparring)', 'Lucas (sparring)', 'Lucas (sparring)'),
  ('Iván', 'Iván', 'Iván'), ('Sara', 'Sara', 'Sara'), ('El Chino', 'El Chino', 'El Chino'))
b('vestuario.gana',
  ('¡¡VAMOOOOS!!', 'LET\'S GOOOO!!', 'VAMOOOOS!!'),
  ('Lo sabía. Os lo dije en el sparring del martes.', 'I knew it. I told you all at Tuesday\'s sparring.', 'Eu sabia. Falei para vocês no sparring de terça.'),
  ('Qué manera de cerrar. Lo hemos visto diez veces ya.', 'What a way to finish. We\'ve watched it ten times already.', 'Que jeito de fechar. Já vimos umas dez vezes.'),
  ('El lunes te toca traer bollos, que es la tradición.', 'Monday you\'re bringing pastries, it\'s tradition.', 'Segunda é você que traz os doces, é tradição.'),
  ('Esa la he sufrido yo en los guantes toda la semana. Me alegro de que alguien más la pruebe.', 'I took that one on the pads all week. Glad someone else got to try it.', 'Essa eu levei na manopla a semana inteira. Que bom que outro provou.'),
  ('Qué orgullo de gimnasio, de verdad.', 'So proud of this gym, honestly.', 'Que orgulho desta academia, de verdade.'),
  ('El coach ha dicho que hoy no se entrena. Repito: el coach ha dicho eso.', 'Coach said no training today. I repeat: coach said that.', 'O coach disse que hoje não tem treino. Repito: o coach disse isso.'),
  ('Ya está en todas las páginas. Somos famosos, chicos.', 'It\'s on every page already. We\'re famous, guys.', 'Já está em todas as páginas. Somos famosos, galera.'),
  ('Me he quedado sin voz en el bar. Mañana no puedo ni hablar.', 'I lost my voice at the bar. Tomorrow I can\'t even talk.', 'Fiquei sem voz no bar. Amanhã não consigo nem falar.'),
  ('A ver quién es el valiente que se pone contigo en el sparring ahora.', 'Let\'s see who\'s brave enough to spar with you now.', 'Quero ver quem é o corajoso que faz sparring com você agora.'))
b('vestuario.pierde',
  ('Cabeza alta, hermano. Aquí estamos.', 'Head up, brother. We\'re here.', 'Cabeça erguida, irmão. Estamos aqui.'),
  ('Lo diste todo. El lunes, todos contigo.', 'You gave it everything. Monday, we\'re all with you.', 'Você deu tudo. Segunda, todos com você.'),
  ('Esos jueces necesitan gafas.', 'Those judges need glasses.', 'Esses juízes precisam de óculos.'),
  ('Descansa, campeón. Esto es una carrera larga.', 'Rest, champ. This is a long career.', 'Descansa, campeão. Essa é uma carreira longa.'),
  ('Esta noche no se habla de la pelea. Esta noche, pizza.', 'Tonight we don\'t talk about the fight. Tonight, pizza.', 'Hoje não se fala da luta. Hoje, pizza.'),
  ('Todos hemos perdido alguna. Lo que cuenta es volver.', 'We\'ve all lost one. What counts is coming back.', 'Todos já perdemos alguma. O que conta é voltar.'))
b('vestuario.titulo',
  ('CAMPEÓN DEL MUNDO. EN NUESTRO GIMNASIO. NO ME LO CREO.', 'WORLD CHAMPION. FROM OUR GYM. I CAN\'T BELIEVE IT.', 'CAMPEÃO DO MUNDO. NA NOSSA ACADEMIA. NÃO ACREDITO.'),
  ('Hay que hacer un hueco en la pared para ese cinturón.', 'We need to make room on the wall for that belt.', 'Tem que abrir espaço na parede para esse cinturão.'),
  ('Me acuerdo de tu primer día aquí. No sabías ni vendarte.', 'I remember your first day here. You couldn\'t even wrap your hands.', 'Lembro do seu primeiro dia aqui. Você nem sabia enfaixar.'),
  ('Esta noche no duerme nadie.', 'Nobody sleeps tonight.', 'Hoje ninguém dorme.'))
b('vestuario.semana',
  ('Última semana. Ya está todo hecho. A disfrutar.', 'Last week. Everything\'s done. Enjoy it.', 'Última semana. Já está tudo feito. Aproveita.'),
  ('Vamos todos a verte. Ya tenemos las entradas.', 'We\'re all going to watch you. We\'ve got the tickets.', 'Vamos todos te ver. Já temos os ingressos.'),
  ('El sábado, camisetas del gimnasio en primera fila.', 'Saturday, gym shirts in the front row.', 'Sábado, camisetas da academia na primeira fila.'),
  ('Come poco, duerme mucho y no mires el móvil. Bueno, este grupo sí.', 'Eat little, sleep a lot and don\'t look at your phone. Well, this group you can.', 'Come pouco, dorme muito e não olha o celular. Bom, este grupo pode.'),
  ('Esta semana te dejo ganar en el sparring. Solo esta.', 'This week I\'ll let you win in sparring. Just this week.', 'Esta semana te deixo ganhar no sparring. Só esta.'),
  ('Os aviso: he hecho una pancarta y es enorme.', 'Fair warning: I\'ve made a banner and it\'s huge.', 'Aviso: fiz uma faixa e ela é enorme.'))
b('vestuario.random',
  ('¿Alguien se apunta a correr el domingo a las ocho?', 'Anyone up for a run on Sunday at eight?', 'Alguém topa correr domingo às oito?'),
  ('El que se haya llevado mis vendas rojas, que las devuelva. Sé quién eres.', 'Whoever took my red hand wraps, give them back. I know who you are.', 'Quem levou minhas bandagens vermelhas, devolve. Sei quem é.'),
  ('Mañana el coach llega tarde. Calentamiento por nuestra cuenta.', 'Coach is late tomorrow. Warm-up on our own.', 'Amanhã o coach chega atrasado. Aquecimento por nossa conta.'),
  ('Se ha roto otra vez la ducha de la izquierda. Aviso.', 'The left shower\'s broken again. Just saying.', 'O chuveiro da esquerda quebrou de novo. Aviso.'),
  ('¿Quién viene el sábado a la velada del pabellón? Pelea el chaval de Iván.', 'Who\'s coming Saturday to the event at the arena? Iván\'s kid is fighting.', 'Quem vem sábado no evento do ginásio? O garoto do Iván luta.'),
  ('Hoy he aguantado los cinco asaltos con Dani y sigo vivo. Lo pongo por aquí para que conste.', 'Today I lasted five rounds with Dani and I\'m still alive. Putting it here for the record.', 'Hoje aguentei os cinco rounds com o Dani e continuo vivo. Deixo registrado aqui.'),
  ('Cena de equipo el viernes. Sin excusas, que luego nadie viene.', 'Team dinner Friday. No excuses, nobody ever shows up.', 'Jantar da equipe sexta. Sem desculpas, que depois ninguém vem.'),
  ('Nueva norma del coach: el que llegue tarde, cien burpees. No es broma.', 'Coach\'s new rule: whoever\'s late does a hundred burpees. Not joking.', 'Nova regra do coach: quem chegar atrasado, cem burpees. Não é brincadeira.'),
  ('¿Alguien tiene un protector bucal que le sobre? El mío ya no es de este mundo.', 'Anyone got a spare mouthguard? Mine\'s beyond saving.', 'Alguém tem um protetor bucal sobrando? O meu já era.'),
  ('Ha venido un chaval nuevo que pega como un camión. Mañana lo veis.', 'A new kid came in who hits like a truck. You\'ll see tomorrow.', 'Chegou um garoto novo que bate como um caminhão. Amanhã vocês veem.'),
  ('Mañana hay lucha a las siete. Traed rodilleras, que el tapiz está duro.', 'Wrestling at seven tomorrow. Bring knee pads, the mat\'s hard.', 'Amanhã tem luta às sete. Tragam joelheiras, o tatame está duro.'),
  ('Los guantes de catorce onzas huelen a crimen. Alguien que los lave, por favor.', 'The fourteen-ounce gloves smell like a crime scene. Someone wash them, please.', 'As luvas de catorze onças cheiram a crime. Alguém lava, por favor.'))
b('vestuario.resp',
  ('¡Eso es!', 'That\'s it!', 'Isso aí!'),
  ('Familia.', 'Family.', 'Família.'),
  ('Así se habla.', 'That\'s the spirit.', 'Assim que se fala.'),
  ('Contigo hasta el final.', 'With you till the end.', 'Com você até o fim.'))
b('vestuario.resp.cena',
  ('Yo llevo el apetito. Y el táper.', 'I\'ll bring the appetite. And a container.', 'Eu levo a fome. E a marmita.'),
  ('Esto lo dejo grabado por si luego te arrepientes.', 'I\'m screenshotting this in case you regret it later.', 'Vou guardar o print caso você se arrependa depois.'),
  ('Tú sí que eres un campeón.', 'Now you\'re a real champion.', 'Agora sim você é um campeão.'))
b('vestuario.resp.trabajo',
  ('Ahí estaremos. Qué remedio.', 'We\'ll be there. No choice.', 'Estaremos lá. Fazer o quê.'),
  ('Ni un día libre. Qué bestia.', 'Not even a day off. What a beast.', 'Nem um dia de folga. Que fera.'))
o('vestuario',
  ('dudas:-2', 'vestuario.resp', [('¡Esta es de todos, familia!', 'This one\'s for all of us, family!', 'Essa é de todos, família!'), ('Sin vosotros no estaría aquí.', 'I wouldn\'t be here without you guys.', 'Sem vocês eu não estaria aqui.')]),
  ('dinero:-300,dudas:-3', 'vestuario.resp.cena', [('El viernes invito yo a cenar.', 'Dinner\'s on me Friday.', 'Sexta eu pago o jantar.'), ('Cena de equipo a mi cuenta.', 'Team dinner on me.', 'Jantar da equipe por minha conta.')]),
  ('fatiga:2,dudas:-1', 'vestuario.resp.trabajo', [('Mañana a las diez, que hay que seguir.', 'Tomorrow at ten, we keep going.', 'Amanhã às dez, tem que continuar.'), ('Nada de fiestas: el lunes, al tapiz.', 'No partying: Monday, back on the mat.', 'Nada de festa: segunda, tatame.')]))
o('vestuario.random',
  ('fatiga:3,dudas:-1', 'vestuario.resp', [('Yo me apunto.', 'I\'m in.', 'Eu topo.'), ('Contad conmigo.', 'Count me in.', 'Contem comigo.')]),
  ('', 'vestuario.resp', [('Jajajaja', 'Hahahaha', 'Kkkkkkk'), ('Qué grupo este.', 'What a group this is.', 'Que grupo esse.')]),
  ('!visto', '', [('Silenciar el grupo', 'Mute the group', 'Silenciar o grupo')]))

# ── EL PERIODISTA ──────────────────────────────────────────────────────────
# {0}: tu nombre de pila.
b('periodista.tras',
  ('Hola, {0}. Soy Gonzalo Campos. ¿Me das dos líneas sobre la pelea para la exclusiva?', 'Hi, {0}. Gonzalo Campos here. Can you give me two lines on the fight for the exclusive?', 'Oi, {0}. Aqui é o Gonzalo Campos. Me dá duas linhas sobre a luta para a exclusiva?'),
  ('{0}, enhorabuena. Estoy cerrando la pieza de esta noche, ¿qué quieres decir?', '{0}, congratulations. I\'m closing tonight\'s piece, what do you want to say?', '{0}, parabéns. Estou fechando a matéria de hoje, o que você quer dizer?'),
  ('Gonzalo Campos, de nuevo. ¿Una frase sobre lo que viene ahora?', 'Gonzalo Campos again. One line about what\'s next?', 'Gonzalo Campos, de novo. Uma frase sobre o que vem agora?'),
  ('Perdona la hora. Me piden algo tuyo para la portada de mañana.', 'Sorry for the hour. They want something from you for tomorrow\'s front page.', 'Desculpa o horário. Pedem algo seu para a capa de amanhã.'))
b('periodista.random',
  ('Hola, {0}. ¿Tendrías un hueco esta semana para una entrevista larga?', 'Hi, {0}. Got a slot this week for a long interview?', 'Oi, {0}. Teria um horário esta semana para uma entrevista longa?'),
  ('Estoy preparando un reportaje sobre tu peso. ¿Te puedo hacer unas preguntas?', 'I\'m preparing a feature on your division. Can I ask you a few questions?', 'Estou preparando uma reportagem sobre sua categoria. Posso fazer umas perguntas?'),
  ('Me han dicho que hay movimiento con tu próxima pelea. ¿Algo que contar?', 'I hear there\'s movement on your next fight. Anything to share?', 'Me disseram que há movimento na sua próxima luta. Algo para contar?'))
b('periodista.podcast',
  ('El pódcast quiere tenerte de invitado. Una hora, charla tranquila.', 'The podcast wants you as a guest. One hour, relaxed chat.', 'O podcast quer você como convidado. Uma hora, conversa tranquila.'),
  ('{0}, grabamos pódcast esta semana y me falta un invitado con cosas que contar. ¿Te apuntas?', '{0}, we record the podcast this week and I need a guest with something to say. Are you in?', '{0}, gravamos o podcast esta semana e falta um convidado com o que contar. Topa?'),
  ('Tengo un hueco en el pódcast. Sin guion y sin prisas. ¿Quieres venir?', 'I have a slot on the podcast. No script, no rush. Want to come?', 'Tenho uma vaga no podcast. Sem roteiro e sem pressa. Quer vir?'))
b('periodista.resp',
  ('Perfecto, sale mañana a primera hora.', 'Perfect, it goes out first thing tomorrow.', 'Perfeito, sai amanhã cedo.'),
  ('Eso vende. Gracias, {0}.', 'That sells. Thanks, {0}.', 'Isso vende. Obrigado, {0}.'),
  ('Titular hecho. Te debo una.', 'Headline sorted. I owe you one.', 'Manchete pronta. Te devo uma.'))
b('periodista.resp.nada',
  ('Entendido. Cuando quieras hablar, aquí estoy.', 'Understood. When you want to talk, I\'m here.', 'Entendido. Quando quiser falar, estou aqui.'),
  ('Sin problema. Otra vez será.', 'No problem. Another time.', 'Sem problema. Fica para a próxima.'))
o('periodista.tras',
  ('tiron:3,prensa:2,!exclusiva:titulo', 'periodista.resp', [('Voy a por el cinturón. Que lo sepa todo el mundo.', 'I\'m going for the belt. Let everyone know.', 'Vou atrás do cinturão. Que o mundo inteiro saiba.'), ('Quiero al campeón. El siguiente es él.', 'I want the champion. He\'s next.', 'Quero o campeão. O próximo é ele.')]),
  ('prensa:1,!exclusiva:calma', 'periodista.resp', [('Primero, descansar. Luego hablamos de futuro.', 'First, rest. Then we talk about the future.', 'Primeiro, descansar. Depois falamos de futuro.'), ('Gracias a mi equipo. Lo demás, ya se verá.', 'Thanks to my team. The rest, we\'ll see.', 'Obrigado à minha equipe. O resto, vamos ver.')]),
  ('prensa:-1', 'periodista.resp.nada', [('Sin comentarios por ahora.', 'No comment for now.', 'Sem comentários por enquanto.'), ('Hoy no, Gonzalo.', 'Not today, Gonzalo.', 'Hoje não, Gonzalo.')]))
o('periodista.random',
  ('!cita:entrevista', 'periodista.resp', [('Sí, el jueves me viene bien.', 'Yes, Thursday works.', 'Sim, quinta está bom.'), ('Vale. Llámame mañana y lo cerramos.', 'Okay. Call me tomorrow and we\'ll set it up.', 'Tá. Me liga amanhã e fechamos.')]),
  ('prensa:-1', 'periodista.resp.nada', [('Ahora mismo, solo entrenar.', 'Right now, just training.', 'Agora, só treinar.'), ('Este mes no puedo, lo siento.', 'Can\'t this month, sorry.', 'Este mês não posso, desculpa.')]))

o('periodista.podcast',
  ('!cita:podcast', 'periodista.resp', [('Me apunto. Dime día y hora.', 'I\'m in. Give me day and time.', 'Topo. Me diz dia e hora.'), ('Venga, allí estaré.', 'Go on, I\'ll be there.', 'Bora, estarei lá.')]),
  ('prensa:-1', 'periodista.resp.nada', [('Ahora mismo, solo entrenar.', 'Right now, just training.', 'Agora, só treinar.'), ('Otro mes, con más calma.', 'Another month, when things are calmer.', 'Outro mês, com mais calma.')]))

# ── TU AGENTE ──────────────────────────────────────────────────────────────
# {0}: el rival; {1}: la promotora.
b('agente.oferta',
  ('Me ha llamado {1}: te quieren contra {0}. Tienes la oferta en Inicio.', '{1} called me: they want you against {0}. The offer\'s on your Home screen.', '{1} me ligou: querem você contra {0}. A oferta está no Início.'),
  ('Oferta nueva de {1}. Rival: {0}. Míratela con calma.', 'New offer from {1}. Opponent: {0}. Take your time with it.', 'Oferta nova da {1}. Rival: {0}. Olha com calma.'),
  ('{1} se ha movido. Contra {0}. Yo la miraría bien.', '{1} has made a move. Against {0}. I\'d look at it carefully.', 'A {1} se mexeu. Contra {0}. Eu olharia com cuidado.'),
  ('Tengo encima de la mesa una de {1}: {0}. Dime algo antes del viernes.', 'I\'ve got one from {1} on the table: {0}. Let me know before Friday.', 'Tenho na mesa uma da {1}: {0}. Me fala algo antes de sexta.'),
  ('Buenas noticias, creo. {1} ofrece pelea con {0}.', 'Good news, I think. {1} is offering a fight with {0}.', 'Boas notícias, acho. A {1} oferece luta com {0}.'),
  ('Acabo de colgar con el matchmaker de {1}. Quieren {0} contra ti. Te lo he dejado en Inicio.', 'Just hung up with the {1} matchmaker. They want {0} against you. I left it on Home.', 'Acabei de desligar com o matchmaker da {1}. Querem {0} contra você. Deixei no Início.'),
  ('¿Tienes un minuto? {1} propone {0}. No es mala pelea.', 'Got a minute? {1} is proposing {0}. Not a bad fight.', 'Tem um minuto? A {1} propõe {0}. Não é uma luta ruim.'),
  ('Ojo, que se mueve el mercado: {1} quiere ponerte con {0}.', 'Heads up, the market is moving: {1} wants to match you with {0}.', 'Atenção, o mercado está se mexendo: a {1} quer te colocar com {0}.'),
  ('Te paso lo de {1}: rival, {0}. Fecha y bolsa, en Inicio.', "Here's the {1} one: opponent, {0}. Date and purse on Home.", 'Te passo a da {1}: rival, {0}. Data e bolsa no Início.'),
  ('{0}. Eso es lo que ofrece {1}. Llámame cuando lo mires.', "{0}. That's what {1} is offering. Call me when you've looked.", '{0}. É isso que a {1} oferece. Me liga quando olhar.'))
b('agente.resp.numeros',
  ('Están en Inicio, con todo el detalle.', 'They\'re on Home, with every detail.', 'Estão no Início, com todos os detalhes.'),
  ('Bolsa, fecha y sede, todo en Inicio. Si quieres pelear algo, me dices.', 'Purse, date and venue, all on Home. If you want to fight any of it, tell me.', 'Bolsa, data e local, tudo no Início. Se quiser discutir algo, me fala.'))
b('agente.resp.rival',
  ('Duro, pero ganable. Es de esas que te ponen en el mapa.', 'Tough, but winnable. One of those that puts you on the map.', 'Duro, mas dá para ganhar. É daquelas que te colocam no mapa.'),
  ('Si la ganas, subes. Si la pierdes, no pasa nada. Me gusta.', 'Win it and you move up. Lose it and nothing happens. I like it.', 'Se ganhar, você sobe. Se perder, nada acontece. Gostei.'))
o('agente',
  ('', 'agente.resp.numeros', [('Pásame los números.', 'Send me the numbers.', 'Me passa os números.'), ('¿Cuánto pagan?', 'How much are they paying?', 'Quanto pagam?')]),
  ('dudas:-1', 'agente.resp.rival', [('¿Qué te parece el rival?', 'What do you think of the opponent?', 'O que você acha do rival?'), ('¿Es buena pelea para mí?', 'Is it a good fight for me?', 'É uma boa luta para mim?')]))

# ── AMIGO DE SIEMPRE ───────────────────────────────────────────────────────
b('amigo.nombres',
  ('Rafa', 'Rafa', 'Rafa'), ('Nacho', 'Nacho', 'Nacho'), ('Edu', 'Edu', 'Edu'),
  ('Álvaro', 'Álvaro', 'Álvaro'), ('Pablo', 'Pablo', 'Pablo'), ('Chema', 'Chema', 'Chema'))
b('amigo.plan',
  ('Esta noche cumple Nacho en el bar de siempre. ¿Te vienes?', 'It\'s Nacho\'s birthday tonight at the usual bar. You coming?', 'Hoje é aniversário do Nacho no bar de sempre. Vem?'),
  ('Partido del Madrid el sábado en mi casa. Hay sitio en el sofá.', 'Big match Saturday at my place. There\'s room on the sofa.', 'Jogão no sábado lá em casa. Tem lugar no sofá.'),
  ('Nos vamos de casa rural el finde. Dime que esta vez sí.', 'We\'re going to a cottage this weekend. Tell me you\'re in this time.', 'Vamos para uma casa de campo no fim de semana. Diz que desta vez você vai.'),
  ('Hay concierto el viernes y tengo una entrada de más. Para ti si la quieres.', 'There\'s a concert Friday and I\'ve got a spare ticket. Yours if you want it.', 'Tem show na sexta e tenho um ingresso sobrando. É seu se quiser.'),
  ('Boda de mi prima en dos semanas. Me han dicho que te invite, que quieren conocer al famoso.', 'My cousin\'s wedding in two weeks. They told me to invite you, they want to meet the famous one.', 'Casamento da minha prima em duas semanas. Pediram para te convidar, querem conhecer o famoso.'),
  ('¿Quedamos mañana? Hace mil que no te veo la cara.', 'Up for hanging out tomorrow? Haven\'t seen your face in ages.', 'Vamos nos ver amanhã? Faz mil anos que não te vejo.'),
  ('Barbacoa el domingo en el campo. Tú pones el hielo y nada más.', 'Barbecue Sunday in the country. You bring the ice and that\'s it.', 'Churrasco domingo no sítio. Você leva o gelo e só.'),
  ('Torneo de pádel de los del barrio. Nos falta uno. ¿Te animas?', 'Neighbourhood padel tournament. We\'re one short. You up for it?', 'Torneio de padel do bairro. Falta um. Topa?'),
  ('Cena de antiguos alumnos del instituto. Van todos. Hasta el de la moto.', 'High school reunion dinner. Everyone\'s going. Even the motorbike guy.', 'Jantar de ex-alunos do colégio. Vão todos. Até o da moto.'),
  ('Me han regalado dos entradas para el baloncesto. Pista. ¿Vienes?', 'Got given two basketball tickets. Courtside. Coming?', 'Ganhei dois ingressos para o basquete. Na quadra. Vem?'))
b('amigo.resp.si',
  ('¡Por fin! Te recojo a las nueve.', 'Finally! I\'ll pick you up at nine.', 'Finalmente! Te pego às nove.'),
  ('Así me gusta. Va a ser épico.', 'That\'s what I like. It\'ll be epic.', 'Assim que eu gosto. Vai ser épico.'),
  ('Ya era hora. Se lo digo a todos.', 'About time. I\'ll tell everyone.', 'Já era hora. Vou avisar todo mundo.'))
b('amigo.resp.rato',
  ('Con un rato me vale. Pero vienes, eh.', 'A while is fine. But you\'re coming, right.', 'Um pouco já está bom. Mas você vem, hein.'),
  ('Lo de siempre: te vas a las doce como Cenicienta.', 'Same as always: you\'ll leave at midnight like Cinderella.', 'O de sempre: você vai embora meia-noite feito Cinderela.'))
b('amigo.resp.no',
  ('Lo sabía. Algún día te secuestramos.', 'Knew it. One day we\'ll kidnap you.', 'Eu sabia. Um dia a gente te sequestra.'),
  ('Vale, campeón. Pero la próxima no te libras.', 'Okay, champ. But next time you won\'t get out of it.', 'Tá, campeão. Mas na próxima você não escapa.'),
  ('Entiendo. Gana la pelea y lo celebramos a lo grande.', 'I get it. Win the fight and we\'ll celebrate big.', 'Entendo. Ganha a luta e a gente comemora com tudo.'))
o('amigo.plan',
  ('fatiga:4,dudas:-2', 'amigo.resp.rato', [('Voy, pero un rato.', 'I\'ll come, but just for a bit.', 'Eu vou, mas só um pouco.'), ('Me paso un rato y me voy pronto.', 'I\'ll drop by and leave early.', 'Passo um pouco e saio cedo.')]),
  ('fatiga:10,dudas:-4', 'amigo.resp.si', [('Me apunto, que lo necesito.', 'I\'m in, I need it.', 'Eu topo, que estou precisando.'), ('¡Cuenta conmigo!', 'Count me in!', 'Conta comigo!')]),
  ('', 'amigo.resp.no', [('Estoy en campamento, otra vez será.', 'I\'m in camp, another time.', 'Estou em camp, fica para a próxima.'), ('Esta vez no puedo, de verdad.', 'Can\'t this time, honestly.', 'Desta vez não posso, sério.')]))

# ── EL PRIMO Y LAS ENTRADAS ────────────────────────────────────────────────
b('primo.entradas',
  ('Primo, ¿me puedes conseguir dos entradas para tu próxima pelea? Te las pago, eh.', 'Cuz, can you get me two tickets for your next fight? I\'ll pay, honest.', 'Primo, consegue dois ingressos para sua próxima luta? Eu pago, hein.'),
  ('Oye, mi jefe es superfan tuyo. ¿Habría forma de conseguirle una entrada?', 'Hey, my boss is a huge fan of yours. Any way to get him a ticket?', 'Ei, meu chefe é muito seu fã. Tem como conseguir um ingresso para ele?'),
  ('Que dice mi novia que si hay entradas para la pelea, que le hace ilusión.', 'My girlfriend says if there are tickets for the fight, she\'d love to go.', 'Minha namorada perguntou se tem ingresso para a luta, ela ficaria feliz.'),
  ('Vamos a ir media familia a verte. ¿Hay descuento para los tuyos o qué?', 'Half the family\'s going to see you. Is there a family discount or what?', 'Metade da família vai te ver. Tem desconto para os seus ou o quê?'))
b('primo.resp.gracias',
  ('¡Eres el mejor! Te debo una muy gorda.', 'You\'re the best! I owe you a big one.', 'Você é o melhor! Te devo uma enorme.'),
  ('¡Gracias, primo! Vamos a gritar como nunca.', 'Thanks, cuz! We\'ll scream like never before.', 'Valeu, primo! Vamos gritar como nunca.'))
b('primo.resp.vale',
  ('Claro, claro, faltaría más. Pásame el enlace.', 'Of course, of course. Send me the link.', 'Claro, claro, imagina. Me passa o link.'),
  ('Perfecto. Mientras sean buenas, pago lo que sea.', 'Perfect. As long as they\'re good seats, I\'ll pay whatever.', 'Perfeito. Sendo bons lugares, pago o que for.'))
b('primo.resp.no',
  ('Vaya. Bueno, la veré en el bar.', 'Shame. Well, I\'ll watch it at the bar.', 'Que pena. Bom, vejo no bar.'),
  ('Nada, primo, no pasa nada. Suerte.', 'No worries, cuz. Good luck.', 'Tranquilo, primo. Boa sorte.'))
o('primo.entradas',
  ('dinero:-200,dudas:-1', 'primo.resp.gracias', [('Te las regalo yo.', 'They\'re on me.', 'Eu te dou de presente.'), ('Invito yo, no te preocupes.', 'My treat, don\'t worry.', 'É por minha conta, relaxa.')]),
  ('', 'primo.resp.vale', [('Te las consigo, pero pagando.', 'I\'ll get them, but you pay.', 'Eu consigo, mas pagando.'), ('Te paso el enlace de la promotora.', 'I\'ll send you the promotion\'s link.', 'Te passo o link da promotora.')]),
  ('', 'primo.resp.no', [('Esta vez no puedo, están imposibles.', 'Can\'t this time, they\'re impossible to get.', 'Desta vez não dá, estão impossíveis.'), ('Están agotadas, lo siento.', 'They\'re sold out, sorry.', 'Esgotaram, desculpa.')]))

# ── UN AFICIONADO (número desconocido) ─────────────────────────────────────
b('fan.firma',
  ('Hola, perdona que te escriba. Mi hijo de nueve años es fan tuyo. ¿Le firmarías un guante?', 'Hi, sorry to message you. My nine-year-old son is your fan. Would you sign a glove for him?', 'Oi, desculpa escrever. Meu filho de nove anos é seu fã. Você autografaria uma luva para ele?'),
  ('Te sigo desde tu primera pelea amateur. Solo quería darte las gracias por motivarme a entrenar.', 'I\'ve followed you since your first amateur fight. Just wanted to thank you for motivating me to train.', 'Te sigo desde sua primeira luta amadora. Só queria agradecer por me motivar a treinar.'),
  ('Soy profe de educación física. ¿Vendrías a dar una charla al colegio? Los chavales flipan contigo.', 'I\'m a PE teacher. Would you come give a talk at the school? The kids are crazy about you.', 'Sou professor de educação física. Você viria dar uma palestra na escola? A garotada te adora.'),
  ('Me he tatuado tu frase de la última entrevista. Sé que es raro, pero quería que lo supieras.', 'I got your quote from the last interview tattooed. I know it\'s weird, but I wanted you to know.', 'Tatuei sua frase da última entrevista. Sei que é estranho, mas queria que você soubesse.'),
  ('Mi padre está en el hospital y lo único que le anima son tus peleas. ¿Le mandarías un audio?', 'My dad\'s in hospital and the only thing that cheers him up is your fights. Would you send him a voice note?', 'Meu pai está no hospital e a única coisa que o anima são suas lutas. Você mandaria um áudio para ele?'),
  ('Tengo un gimnasio pequeño en mi pueblo. ¿Podríamos usar tu foto en el cartel? Sin ánimo de lucro.', 'I run a small gym in my town. Could we use your photo on the poster? Non-profit.', 'Tenho uma academia pequena na minha cidade. Podemos usar sua foto no cartaz? Sem fins lucrativos.'))
b('fan.resp.si',
  ('¡No me lo puedo creer! Muchísimas gracias, de verdad.', 'I can\'t believe it! Thank you so much, honestly.', 'Não acredito! Muito obrigado, de verdade.'),
  ('Le va a hacer el hombre más feliz del mundo. Gracias.', 'You\'ll make him the happiest person in the world. Thank you.', 'Você vai fazer dele a pessoa mais feliz do mundo. Obrigado.'),
  ('Eres un crack dentro y fuera de la jaula.', 'You\'re a legend inside and outside the cage.', 'Você é craque dentro e fora do cage.'))
b('fan.resp.no',
  ('Lo entiendo perfectamente. Mucha suerte.', 'I completely understand. Best of luck.', 'Entendo perfeitamente. Muita sorte.'),
  ('Nada, gracias por contestar al menos.', 'No worries, thanks for answering at least.', 'Tudo bem, obrigado por pelo menos responder.'))
o('fan',
  ('seguidores:0.5,rep:1', 'fan.resp.si', [('Claro. Pasaos por el gimnasio.', 'Of course. Come by the gym.', 'Claro. Passem na academia.'), ('Cuenta con ello.', 'Count on it.', 'Pode contar.')]),
  ('', 'fan.resp.no', [('Ahora no puedo, lo siento.', 'I can\'t right now, sorry.', 'Agora não posso, desculpa.'), ('Lo miro cuando acabe el campamento.', 'I\'ll look at it after camp.', 'Vejo isso quando acabar o camp.')]),
  ('!visto', '', [('Dejarlo en visto', 'Leave on read', 'Deixar no visto')]))

# ── EL QUE ESCRIBE PARA MOLESTAR ───────────────────────────────────────────
b('hater',
  ('Eres un paquete. El próximo te duerme.', 'You\'re a bum. The next guy puts you to sleep.', 'Você é um lixo. O próximo te apaga.'),
  ('Te han regalado todas las peleas. Todo el mundo lo sabe.', 'Every fight\'s been gifted to you. Everyone knows it.', 'Te deram todas as lutas de presente. Todo mundo sabe.'),
  ('Siempre digo que vas a perder. Algún día acierto.', 'I always say you will lose. One day I will be right.', 'Sempre digo que você vai perder. Um dia eu acerto.'),
  ('Retírate ya, que da pena verte.', 'Retire already, it\'s painful to watch you.', 'Se aposenta logo, que dá pena te ver.'),
  ('Cuánto postureo y qué poca pelea.', 'So much posing and so little fighting.', 'Quanta pose e quanta pouca luta.'))
b('hater.resp',
  ('Jajaja, valiente por aquí.', 'Hahaha, brave over text.', 'Kkkkk, corajoso por aqui.'),
  ('Ya veremos.', 'We\'ll see.', 'Veremos.'))
o('hater',
  ('!bloquear', '', [('Bloquear', 'Block', 'Bloquear')]),
  ('tiron:1,rep:-1,!cita:hater', 'hater.resp', [('Ya nos veremos, valiente.', 'We will see each other, tough guy.', 'A gente se vê, valentão.'), ('Ven al gimnasio y me lo dices a la cara.', 'Come to the gym and say it to my face.', 'Vem na academia e fala na minha cara.')]),
  ('!visto', '', [('Ignorarlo', 'Ignore it', 'Ignorar')]))

# ── QUIEN VIVE DE OTRO DEPORTE ─────────────────────────────────────────────
# `clave@golpeo` y `clave@tapiz` (cómo se compite), `@torneo` y `@velada` (si es
# un torneo o una noche contra uno) y `@otro` (cualquiera de los 21). Las elige
# `Variador.claveEn`; sin versión propia, vale la de siempre.
b('vestuario.random@golpeo',
  ('¿Alguien se apunta a correr el domingo a las ocho?', 'Anyone up for a run on Sunday at eight?', 'Alguém topa correr domingo às oito?'),
  ('El que se haya llevado mis vendas rojas, que las devuelva. Sé quién eres.', 'Whoever took my red hand wraps, give them back. I know who you are.', 'Quem levou minhas bandagens vermelhas, devolve. Sei quem é.'),
  ('Mañana el coach llega tarde. Calentamiento por nuestra cuenta.', 'Coach is late tomorrow. Warm-up on our own.', 'Amanhã o coach chega atrasado. Aquecimento por nossa conta.'),
  ('Se ha roto otra vez la ducha de la izquierda. Aviso.', 'The left shower\'s broken again. Just saying.', 'O chuveiro da esquerda quebrou de novo. Aviso.'),
  ('¿Quién viene el sábado a la velada del pabellón? Pelea el chaval de Iván.', 'Who\'s coming Saturday to the event at the arena? Iván\'s kid is fighting.', 'Quem vem sábado no evento do ginásio? O garoto do Iván luta.'),
  ('Cena de equipo el viernes. Sin excusas, que luego nadie viene.', 'Team dinner Friday. No excuses, nobody ever shows up.', 'Jantar da equipe sexta. Sem desculpas, que depois ninguém vem.'),
  ('Nueva norma del coach: el que llegue tarde, cien burpees. No es broma.', 'Coach\'s new rule: whoever\'s late does a hundred burpees. Not joking.', 'Nova regra do coach: quem chegar atrasado, cem burpees. Não é brincadeira.'),
  ('¿Alguien tiene un protector bucal que le sobre? El mío ya no es de este mundo.', 'Anyone got a spare mouthguard? Mine\'s beyond saving.', 'Alguém tem um protetor bucal sobrando? O meu já era.'),
  ('Ha venido un chaval nuevo que pega como un camión. Mañana lo veis.', 'A new kid came in who hits like a truck. You\'ll see tomorrow.', 'Chegou um garoto novo que bate como um caminhão. Amanhã vocês veem.'),
  ('El saco grande se ha descolgado. Yo no he sido. Bueno, un poco.', 'The big bag has come off its hook. It wasn\'t me. Well, a bit.', 'O saco grande caiu do gancho. Não fui eu. Bom, um pouco.'),
  ('Alguien ha dejado el cronómetro puesto en asaltos de cinco minutos. Quiero nombres.', 'Someone left the timer on five-minute rounds. I want names.', 'Alguém deixou o cronômetro em rounds de cinco minutos. Quero nomes.'))
b('vestuario.random@tapiz',
  ('¿Alguien se apunta a correr el domingo a las ocho?', 'Anyone up for a run on Sunday at eight?', 'Alguém topa correr domingo às oito?'),
  ('Mañana el coach llega tarde. Calentamiento por nuestra cuenta.', 'Coach is late tomorrow. Warm-up on our own.', 'Amanhã o coach chega atrasado. Aquecimento por nossa conta.'),
  ('Se ha roto otra vez la ducha de la izquierda. Aviso.', 'The left shower\'s broken again. Just saying.', 'O chuveiro da esquerda quebrou de novo. Aviso.'),
  ('El que se haya llevado mi esparadrapo, que lo devuelva. Tengo diez dedos y los necesito.', 'Whoever took my finger tape, give it back. I\'ve got ten fingers and I need them.', 'Quem levou meu esparadrapo, devolve. Tenho dez dedos e preciso deles.'),
  ('¿Quién viene el sábado al campeonato del pabellón? Compite el chaval de Iván.', 'Who\'s coming Saturday to the championship at the arena? Iván\'s kid is competing.', 'Quem vem sábado ao campeonato no ginásio? O garoto do Iván compete.'),
  ('Cena de equipo el viernes. Sin excusas, que luego nadie viene.', 'Team dinner Friday. No excuses, nobody ever shows up.', 'Jantar da equipe sexta. Sem desculpas, que depois ninguém vem.'),
  ('Nueva norma del coach: el que llegue tarde, cien burpees. No es broma.', 'Coach\'s new rule: whoever\'s late does a hundred burpees. Not joking.', 'Nova regra do coach: quem chegar atrasado, cem burpees. Não é brincadeira.'),
  ('Hay que fregar la sala antes de entrenar. Le toca al que lea esto primero.', 'The room needs mopping before training. Whoever reads this first is on duty.', 'Tem que limpar a sala antes do treino. É a vez de quem ler isto primeiro.'),
  ('Ha venido un chaval nuevo que no se cansa nunca. Mañana lo veis.', 'A new kid came in who never gets tired. You\'ll see tomorrow.', 'Chegou um garoto novo que nunca se cansa. Amanhã vocês veem.'),
  ('La furgoneta sale el sábado a las cinco de la mañana. Repito: de la mañana.', 'The van leaves Saturday at five in the morning. I repeat: in the morning.', 'A van sai sábado às cinco da manhã. Repito: da manhã.'),
  ('Hoy he entrenado hora y media con Dani y sigo vivo. Lo pongo por aquí para que conste.', 'Today I trained an hour and a half with Dani and I\'m still alive. Putting it here for the record.', 'Hoje treinei uma hora e meia com o Dani e continuo vivo. Deixo registrado aqui.'))
b('cumple.grupo@golpeo',
  ('¡Felicidades, máquina!', 'Happy birthday, beast!', 'Parabéns, máquina!'),
  ('Un año más viejo y todavía pegas como un crío. Felicidades.', 'One year older and you still hit like a kid. Happy birthday.', 'Um ano mais velho e ainda bate como um moleque. Parabéns.'),
  ('Hoy no hay sparring para el cumpleañero. Mañana, doble.', 'No sparring for the birthday boy today. Tomorrow, double.', 'Hoje não tem sparring para o aniversariante. Amanhã, dobrado.'),
  ('Felicidades, crack. Los bollos, el lunes.', 'Happy birthday, legend. Pastries on Monday.', 'Parabéns, craque. Os doces, na segunda.'))
b('cumple.grupo@tapiz',
  ('¡Felicidades, máquina!', 'Happy birthday, beast!', 'Parabéns, máquina!'),
  ('Un año más viejo y todavía no hay quien te siga el ritmo. Felicidades.', 'One year older and still nobody can keep up with you. Happy birthday.', 'Um ano mais velho e ainda ninguém acompanha seu ritmo. Parabéns.'),
  ('Hoy no entrena el cumpleañero. Mañana, doble.', 'The birthday boy doesn\'t train today. Tomorrow, double.', 'Hoje o aniversariante não treina. Amanhã, dobrado.'),
  ('¡Felicidades! Que este año caiga una medalla de las buenas.', 'Happy birthday! May a good medal come this year.', 'Parabéns! Que este ano venha uma medalha das boas.'),
  ('Felicidades, crack. Los bollos, el lunes.', 'Happy birthday, legend. Pastries on Monday.', 'Parabéns, craque. Os doces, na segunda.'))
b('sparring.pide@tapiz',
  ('Oye, compito en un mes y me vendría genial entrenar contigo. ¿Puedes?', 'Hey, I\'m competing in a month and training with you would be great. Can you?', 'Ei, compito em um mês e seria ótimo treinar com você. Pode?'),
  ('El favorito de mi cuadro se mueve igual que tú. ¿Me echarías una mano el jueves?', 'The favourite in my bracket moves just like you. Could you help me out Thursday?', 'O favorito da minha chave se move igual a você. Me dá uma mão na quinta?'),
  ('Sé que estás liado, pero un par de sesiones contigo me salvarían el campeonato.', 'I know you\'re busy, but a couple of sessions with you would save my championship.', 'Sei que você está ocupado, mas umas sessões com você salvariam meu campeonato.'))
b('primo.entradas@torneo',
  ('Primo, ¿a qué hora compites? Que quiero ir a verte y luego me lío.', 'Cuz, what time do you compete? I want to come and watch and I always mix it up.', 'Primo, que horas você compete? Quero ir te ver e sempre me confundo.'),
  ('Oye, mi jefe es superfan tuyo. ¿Se le podría colar en la grada de los equipos?', 'Hey, my boss is a huge fan of yours. Could we sneak him into the team stands?', 'Ei, meu chefe é muito seu fã. Dá para colocar ele na arquibancada das equipes?'),
  ('Que dice mi novia que si puede ir a verte al próximo campeonato, que le hace ilusión.', 'My girlfriend asks if she can come and see you at the next championship, she\'d love to.', 'Minha namorada perguntou se pode ir te ver no próximo campeonato, ela ficaria feliz.'),
  ('Vamos a ir media familia a verte. ¿Hay que pagar o se entra sin más?', 'Half the family\'s going to see you. Do we pay or just walk in?', 'Metade da família vai te ver. Tem que pagar ou é só entrar?'))
b('primo.resp.vale@torneo',
  ('Claro, claro, faltaría más. Allí nos vemos.', 'Of course, of course. See you there.', 'Claro, claro, imagina. Nos vemos lá.'),
  ('Perfecto. Llevamos bocadillos para todo el día.', 'Perfect. We\'re bringing sandwiches for the whole day.', 'Perfeito. Levamos sanduíches para o dia inteiro.'))
b('primo.resp.no@torneo',
  ('Vaya. Bueno, luego me cuentas.', 'Shame. Well, tell me about it later.', 'Que pena. Bom, depois você me conta.'),
  ('Nada, primo, no pasa nada. Suerte.', 'No worries, cuz. Good luck.', 'Tranquilo, primo. Boa sorte.'))
o('primo.entradas@torneo',
  ('dinero:-200,dudas:-1', 'primo.resp.gracias', [('Os pago yo el viaje y la comida.', 'I\'ll pay for your trip and lunch.', 'Eu pago a viagem e o almoço de vocês.'), ('Venid. Invito yo, no te preocupes.', 'Come along. My treat, don\'t worry.', 'Venham. É por minha conta, relaxa.')]),
  ('', 'primo.resp.vale', [('Venid pronto y coged sitio.', 'Come early and grab a seat.', 'Venham cedo e peguem lugar.'), ('Hay que estar allí a las ocho. Tú verás.', 'You have to be there at eight. Your call.', 'Tem que estar lá às oito. Você decide.')]),
  ('', 'primo.resp.no', [('Esta vez prefiero ir solo, lo siento.', 'I\'d rather go alone this time, sorry.', 'Desta vez prefiro ir sozinho, desculpa.'), ('Es muy lejos, no os compensa.', 'It\'s too far, not worth it for you.', 'É muito longe, não compensa para vocês.')]))
b('fan.firma@otro',
  ('Hola, perdona que te escriba. Mi hijo de nueve años es fan tuyo. ¿Le firmarías una camiseta?', 'Hi, sorry to message you. My nine-year-old son is your fan. Would you sign a T-shirt for him?', 'Oi, desculpa escrever. Meu filho de nove anos é seu fã. Você autografaria uma camiseta para ele?'),
  ('Te sigo desde que empezaste. Solo quería darte las gracias por motivarme a entrenar.', 'I\'ve followed you since you started. Just wanted to thank you for motivating me to train.', 'Te sigo desde que você começou. Só queria agradecer por me motivar a treinar.'),
  ('Soy profe de educación física. ¿Vendrías a dar una charla al colegio? Los chavales flipan contigo.', 'I\'m a PE teacher. Would you come give a talk at the school? The kids are crazy about you.', 'Sou professor de educação física. Você viria dar uma palestra na escola? A garotada te adora.'),
  ('Me he tatuado tu frase de la última entrevista. Sé que es raro, pero quería que lo supieras.', 'I got your quote from the last interview tattooed. I know it\'s weird, but I wanted you to know.', 'Tatuei sua frase da última entrevista. Sei que é estranho, mas queria que você soubesse.'),
  ('Mi padre está en el hospital y lo único que le anima es verte competir. ¿Le mandarías un audio?', 'My dad\'s in hospital and the only thing that cheers him up is watching you compete. Would you send him a voice note?', 'Meu pai está no hospital e a única coisa que o anima é te ver competir. Você mandaria um áudio para ele?'),
  ('Tengo un gimnasio pequeño en mi pueblo. ¿Podríamos usar tu foto en el cartel? Sin ánimo de lucro.', 'I run a small gym in my town. Could we use your photo on the poster? Non-profit.', 'Tenho uma academia pequena na minha cidade. Podemos usar sua foto no cartaz? Sem fins lucrativos.'))
b('fan.resp.si@otro',
  ('¡No me lo puedo creer! Muchísimas gracias, de verdad.', 'I can\'t believe it! Thank you so much, honestly.', 'Não acredito! Muito obrigado, de verdade.'),
  ('Le va a hacer el hombre más feliz del mundo. Gracias.', 'You\'ll make him the happiest person in the world. Thank you.', 'Você vai fazer dele a pessoa mais feliz do mundo. Obrigado.'),
  ('Eres un crack, compitas o no.', 'You\'re a legend, competing or not.', 'Você é craque, competindo ou não.'))
b('hater@tapiz',
  ('Eres un paquete. El próximo te pasa por encima.', 'You\'re a bum. The next guy walks all over you.', 'Você é um lixo. O próximo passa por cima de você.'),
  ('Los árbitros te lo han regalado todo. Todo el mundo lo sabe.', 'The referees have gifted you everything. Everyone knows it.', 'Os árbitros te deram tudo de presente. Todo mundo sabe.'),
  ('Siempre digo que vas a perder. Algún día acierto.', 'I always say you will lose. One day I will be right.', 'Sempre digo que você vai perder. Um dia eu acerto.'),
  ('Retírate ya, que da pena verte.', 'Retire already, it\'s painful to watch you.', 'Se aposenta logo, que dá pena te ver.'),
  ('Cuánto postureo y qué poco competir.', 'So much posing and so little competing.', 'Quanta pose e quão pouco competir.'))
o('hater@otro',
  ('!bloquear', '', [('Bloquear', 'Block', 'Bloquear')]),
  ('tiron:1,rep:-1,!cita:hater', 'hater.resp', [('Cuando quieras, valiente.', 'Whenever you like, tough guy.', 'Quando quiser, valentão.'), ('Ven al gimnasio y me lo dices a la cara.', 'Come to the gym and say it to my face.', 'Vem na academia e fala na minha cara.')]),
  ('!visto', '', [('Ignorarlo', 'Ignore it', 'Ignorar')]))

b('fan.colegio',
  ('Soy profe de educación física. ¿Vendrías a dar una charla al colegio? Los chavales flipan contigo.', 'I\'m a PE teacher. Would you come give a talk at the school? The kids are crazy about you.', 'Sou professor de educação física. Você viria dar uma palestra na escola? A garotada te adora.'),
  ('Organizamos una charla en el instituto sobre deporte y disciplina. ¿Te animas a venir?', 'We\'re running a talk at the high school about sport and discipline. Would you like to come?', 'Vamos fazer uma conversa no colégio sobre esporte e disciplina. Anima vir?'))
b('fan.colegio.resp',
  ('¡Qué alegría! Te paso la hora.', 'That\'s wonderful! I\'ll send you the time.', 'Que alegria! Te mando o horário.'),
  ('Los chavales no se lo van a creer.', 'The kids won\'t believe it.', 'A garotada não vai acreditar.'))
o('fan.colegio',
  ('!cita:colegio', 'fan.colegio.resp', [('Allí estaré.', 'I\'ll be there.', 'Estarei lá.'), ('Claro, cuenta conmigo.', 'Sure, count me in.', 'Claro, conta comigo.')]),
  ('', 'periodista.resp.nada', [('Ahora no puedo, lo siento.', 'I can\'t right now, sorry.', 'Agora não posso, desculpa.')]))

# ── LA PAREJA ──────────────────────────────────────────────────────────────
b('pareja.plan',
  ('¿Cenamos fuera esta noche? Te echo de menos.', 'Dinner out tonight? I miss you.', 'Jantamos fora hoje? Estou com saudade.'),
  ('Hace semanas que no hacemos nada juntos. ¿Este finde?', 'We haven\'t done anything together in weeks. This weekend?', 'Faz semanas que não fazemos nada juntos. Este fim de semana?'),
  ('Mis padres preguntan cuándo vienes a comer. Les he dicho que tú me dirías.', 'My parents are asking when you\'re coming for lunch. I said you\'d tell me.', 'Meus pais perguntam quando você vem almoçar. Disse que você me falaria.'),
  ('Hoy ha sido un día horrible en el trabajo. ¿Vienes pronto?', 'Today was a horrible day at work. Coming home early?', 'Hoje foi um dia horrível no trabalho. Vem cedo?'),
  ('¿Te acuerdas de que mañana es la cena con mis amigas? Dime que sí.', 'Remember tomorrow\'s dinner with my friends? Tell me you do.', 'Lembra que amanhã é o jantar com minhas amigas? Diz que sim.'),
  ('Estoy viendo la serie sin ti. Lo siento, no he podido aguantar.', 'I\'m watching the show without you. Sorry, couldn\'t wait.', 'Estou vendo a série sem você. Desculpa, não aguentei.'))
b('pareja.escapada',
  ('He visto una casita en la sierra para dos noches. ¿Nos escapamos después de la pelea?', 'I found a little cabin in the mountains for two nights. Shall we escape after the fight?', 'Vi uma casinha na serra por duas noites. Fugimos depois da luta?'),
  ('Cuando pelees, nos vamos tres días donde no haya cobertura. ¿Trato?', 'After your fight, we go three days somewhere with no signal. Deal?', 'Depois da luta, vamos três dias para um lugar sem sinal. Fechado?'))
o('pareja.escapada',
  ('!cita:escapada', 'pareja.resp.si', [('Trato hecho.', 'Deal.', 'Fechado.'), ('Reserva. Me lo merezco.', 'Book it. I\'ve earned it.', 'Reserva. Eu mereço.')]),
  ('tension:3', 'pareja.resp.no', [('No prometo nada, ya veremos.', 'No promises, we\'ll see.', 'Não prometo nada, vamos ver.')]))
b('pareja.resp.si',
  ('Te quiero. Reserva tú, que eliges mejor.', 'Love you. You book, you choose better.', 'Te amo. Você reserva, que escolhe melhor.'),
  ('Así me gusta. Me pongo guapa.', 'That\'s what I like. I\'ll get dressed up.', 'Assim que eu gosto. Vou me arrumar.'),
  ('Por fin un plan. Te echaba de menos de verdad.', 'Finally a plan. I really missed you.', 'Finalmente um plano. Eu estava com saudade de verdade.'))
b('pareja.resp.no',
  ('Siempre mañana. Vale.', 'Always tomorrow. Fine.', 'Sempre amanhã. Tá.'),
  ('Lo entiendo, pero me apetecía mucho.', 'I get it, but I really wanted to.', 'Entendo, mas eu queria muito.'),
  ('Vale. Descansa.', 'Okay. Rest.', 'Tá. Descansa.'))
b('pareja.resp.casa',
  ('Hecho. Yo pongo las palomitas.', 'Deal. I\'ll do the popcorn.', 'Fechado. Eu faço a pipoca.'),
  ('Sofá, manta y tú. Perfecto.', 'Sofa, blanket and you. Perfect.', 'Sofá, coberta e você. Perfeito.'))
o('pareja.plan',
  ('tension:-6,dinero:-80,fatiga:2', 'pareja.resp.si', [('Claro. Reservo yo.', 'Of course. I\'ll book.', 'Claro. Eu reservo.'), ('Me encanta la idea.', 'I love the idea.', 'Adoro a ideia.')]),
  ('tension:-4', 'pareja.resp.casa', [('Mejor peli y sofá en casa.', 'Better a film and the sofa at home.', 'Melhor filme e sofá em casa.'), ('Esta noche, tú y yo en casa.', 'Tonight, you and me at home.', 'Hoje, você e eu em casa.')]),
  ('tension:4', 'pareja.resp.no', [('Estoy muerto, ¿mañana?', 'I\'m dead tired, tomorrow?', 'Estou morto, amanhã?'), ('Esta semana no puedo, el campamento me mata.', 'Can\'t this week, camp is killing me.', 'Esta semana não posso, o camp está me matando.')]))

# ── PAPÁ, ENTRE SEMANA ─────────────────────────────────────────────────────
b('papa.random',
  ('Ayer vi a tu antiguo profe de judo. Dice que sigue todas tus peleas.', 'Saw your old judo teacher yesterday. He says he follows all your fights.', 'Ontem vi seu antigo professor de judô. Disse que acompanha todas as suas lutas.'),
  ('Han sacado tu foto en el periódico del pueblo. La he comprado tres veces.', 'Your photo\'s in the village paper. I bought it three times.', 'Saiu sua foto no jornal da cidade. Comprei três vezes.'),
  ('El coche hace un ruido raro. Ya sé que no sabes de coches, pero te lo cuento.', 'The car\'s making a weird noise. I know you don\'t know about cars, but I\'m telling you anyway.', 'O carro está fazendo um barulho estranho. Sei que você não entende de carros, mas estou contando.'),
  ('Tu madre dice que comes mal. Yo no digo nada. Pero come bien.', 'Your mother says you eat badly. I\'m not saying anything. But eat well.', 'Sua mãe diz que você come mal. Eu não digo nada. Mas come bem.'),
  ('Me he apuntado al gimnasio. Para mayores, tranquilo. Pero ya me duele todo.', 'I joined a gym. For seniors, don\'t worry. But everything hurts already.', 'Me matriculei na academia. Para a terceira idade, calma. Mas já dói tudo.'),
  ('¿Me explicas otra vez cómo se ven las peleas en el móvil? Tu madre no se acuerda.', 'Can you explain again how to watch the fights on the phone? Your mother doesn\'t remember.', 'Me explica de novo como ver as lutas no celular? Sua mãe não lembra.'))
b('papa.resp',
  ('Eso.', 'Right.', 'Isso.'),
  ('Un abrazo, hijo.', 'A hug, son.', 'Um abraço, filho.'),
  ('Vale, vale.', 'Okay, okay.', 'Tá, tá.'))
o('papa.random',
  ('dudas:-1', 'papa.resp', [('Dale recuerdos de mi parte.', 'Send him my regards.', 'Manda lembranças minhas.'), ('Jajaja, qué grande eres, papá.', 'Hahaha, you\'re the best, Dad.', 'Kkkk, você é demais, pai.')]),
  ('', 'papa.resp', [('Este finde voy y lo vemos.', 'I\'ll come this weekend and we\'ll look at it.', 'Este fim de semana eu vou e a gente vê.'), ('Luego te llamo.', 'I\'ll call you later.', 'Depois te ligo.')]))

# ── MAMÁ, ENTRE SEMANA ─────────────────────────────────────────────────────
b('mama.random',
  ('¿Has comido?', 'Have you eaten?', 'Você comeu?'),
  ('Te he dejado un táper de lentejas en la nevera. No digas que no.', 'I left you a container of lentils in the fridge. Don\'t say no.', 'Deixei uma marmita de lentilhas na geladeira. Não diz que não.'),
  ('He visto en la tele que hace frío donde entrenas. ¿Llevas chaqueta?', 'I saw on TV it\'s cold where you train. Have you got a jacket?', 'Vi na TV que está frio onde você treina. Está de casaco?'),
  ('El domingo es el santo de la abuela. Que no se te olvide llamarla.', 'Sunday is grandma\'s saint\'s day. Don\'t forget to call her.', 'Domingo é o dia da vovó. Não esquece de ligar para ela.'),
  ('¿Duermes bien? Te noto cansado en las fotos.', 'Are you sleeping well? You look tired in the photos.', 'Está dormindo bem? Te acho cansado nas fotos.'),
  ('Me ha preguntado la vecina si le puedes firmar una foto para su nieto.', 'The neighbour asked if you can sign a photo for her grandson.', 'A vizinha perguntou se você pode autografar uma foto para o neto dela.'))
b('mama.resp.random',
  ('Así me gusta.', 'That\'s what I like.', 'Assim que eu gosto.'),
  ('Ay, este hijo mío.', 'Oh, this son of mine.', 'Ai, esse meu filho.'),
  ('Te quiero, mi niño.', 'Love you, my baby.', 'Te amo, meu menino.'))
o('mama.random',
  ('dudas:-1', 'mama.resp.random', [('Sí, mamá. Gracias.', 'Yes, Mum. Thanks.', 'Sim, mãe. Obrigado.'), ('Que sí, que estoy bien.', 'Yes, yes, I\'m fine.', 'Sim, sim, estou bem.')]),
  ('', 'mama.resp.random', [('Te llamo esta noche.', 'I\'ll call you tonight.', 'Te ligo hoje à noite.'), ('Luego te cuento.', 'I\'ll tell you later.', 'Depois te conto.')]))

# ── CUMPLEAÑOS ─────────────────────────────────────────────────────────────
# {0}: los años que cumples.
b('cumple.mama',
  ('¡Felicidades, hijo! {0} años. Cuídate mucho, que te conozco.', 'Happy birthday, son! {0} years old. Take good care of yourself, I know you.', 'Parabéns, filho! {0} anos. Se cuida, que eu te conheço.'),
  ('{0} ya. Parece que fue ayer cuando te apuntaste al gimnasio del barrio. Felicidades.', '{0} already. Seems like yesterday you joined the neighbourhood gym. Happy birthday.', '{0} já. Parece que foi ontem que você entrou na academia do bairro. Parabéns.'),
  ('Hace {0} años que me cambiaste la vida. Felicidades, mi niño.', '{0} years ago you changed my life. Happy birthday, my boy.', 'Há {0} anos você mudou minha vida. Parabéns, meu menino.'),
  ('¡{0}! Esta noche, tarta. Aunque estés a dieta. Un trozo pequeño.', '{0}! Tonight, cake. Even if you\'re dieting. A small slice.', '{0}! Hoje, bolo. Mesmo de dieta. Um pedaço pequeno.'))
b('cumple.grupo',
  ('¡Felicidades, máquina!', 'Happy birthday, beast!', 'Parabéns, máquina!'),
  ('Un año más viejo y todavía pegas como un crío. Felicidades.', 'One year older and you still hit like a kid. Happy birthday.', 'Um ano mais velho e ainda bate como um moleque. Parabéns.'),
  ('Hoy no hay sparring para el cumpleañero. Mañana, doble.', 'No sparring for the birthday boy today. Tomorrow, double.', 'Hoje não tem sparring para o aniversariante. Amanhã, dobrado.'),
  ('¡Felicidades! Que este año caiga el cinturón.', 'Happy birthday! May the belt come this year.', 'Parabéns! Que este ano venha o cinturão.'),
  ('Felicidades, crack. Los bollos, el lunes.', 'Happy birthday, legend. Pastries on Monday.', 'Parabéns, craque. Os doces, na segunda.'))
b('cumple.resp',
  ('¡Que lo disfrutes!', 'Enjoy it!', 'Aproveita!'),
  ('Esta noche, a celebrarlo.', 'Tonight, we celebrate.', 'Hoje, comemorar.'))
o('cumple',
  ('dudas:-1', 'cumple.resp', [('¡Gracias a todos!', 'Thanks everyone!', 'Obrigado a todos!'), ('Gracias, de verdad. Sois lo mejor.', 'Thanks, really. You\'re the best.', 'Obrigado, de verdade. Vocês são os melhores.')]))

# ── EL SPARRING QUE PIDE AYUDA ─────────────────────────────────────────────
b('sparring.pide',
  ('Oye, tengo pelea en un mes y me vendría genial hacer unos asaltos contigo. ¿Puedes?', 'Hey, I\'ve got a fight in a month and some rounds with you would be great. Can you?', 'Ei, tenho luta em um mês e seria ótimo fazer uns rounds com você. Pode?'),
  ('El que me ha tocado se mueve igual que tú. ¿Me echarías una mano el jueves?', 'The guy I\'ve drawn moves just like you. Could you help me out Thursday?', 'O que me tocou se move igual a você. Me dá uma mão na quinta?'),
  ('Sé que estás liado, pero un par de sesiones contigo me salvarían el campamento.', 'I know you\'re busy, but a couple of sessions with you would save my camp.', 'Sei que você está ocupado, mas umas sessões com você salvariam meu camp.'))
b('sparring.resp.si',
  ('¡Gracias! Te debo una.', 'Thanks! I owe you one.', 'Valeu! Te devo uma.'),
  ('Eres un tío legal. Allí estaré.', 'You\'re a good guy. I\'ll be there.', 'Você é gente boa. Estarei lá.'))
b('sparring.resp.no',
  ('Lo entiendo. Suerte en lo tuyo.', 'I understand. Good luck with yours.', 'Entendo. Boa sorte no seu.'),
  ('Nada, otra vez será.', 'No worries, another time.', 'Tranquilo, fica para a próxima.'))
o('sparring',
  ('!cita:sparring,rep:1', 'sparring.resp.si', [('Claro. El jueves a las seis.', 'Sure. Thursday at six.', 'Claro. Quinta às seis.'), ('Cuenta conmigo.', 'Count on me.', 'Conta comigo.')]),
  ('', 'sparring.resp.no', [('Esta vez no puedo, estoy hasta arriba.', 'Can\'t this time, I\'m swamped.', 'Desta vez não posso, estou atolado.'), ('Ahora no, lo siento.', 'Not now, sorry.', 'Agora não, desculpa.')]))

# ── EL COMPAÑERO QUE TE PIDE QUE VAYAS CON ÉL ─────────────────────────────
b('viaje.pide',
  ('Peleo fuera la semana que viene y me falta alguien de confianza en la esquina. ¿Te vienes?', 'I fight away next week and I need someone I trust in my corner. Will you come?', 'Luto fora semana que vem e preciso de alguém de confiança no córner. Vem comigo?'),
  ('Oye, ¿me acompañas a la pelea? El viaje lo pago yo. Me vendría muy bien tenerte allí.', 'Hey, will you come to my fight? I\'ll pay the trip. It would really help to have you there.', 'Ei, vem comigo na luta? Eu pago a viagem. Ia me ajudar muito ter você lá.'),
  ('Es la pelea más importante de mi vida y quiero a alguien que me conozca. ¿Puedes viajar conmigo?', 'It\'s the biggest fight of my life and I want someone who knows me. Can you travel with me?', 'É a luta mais importante da minha vida e quero alguém que me conheça. Pode viajar comigo?'))
b('viaje.resp.si',
  ('Sabía que podía contar contigo. Gracias.', 'I knew I could count on you. Thank you.', 'Sabia que podia contar com você. Obrigado.'),
  ('Te debo una muy grande. Salimos el jueves.', 'I owe you a big one. We leave on Thursday.', 'Te devo uma muito grande. Saímos quinta.'))
b('viaje.resp.no',
  ('Lo entiendo. Cada uno tiene lo suyo.', 'I get it. Everyone has their own thing.', 'Entendo. Cada um tem suas coisas.'),
  ('Vale. Mira la pelea si puedes.', 'Okay. Watch the fight if you can.', 'Tá. Vê a luta se puder.'))
o('viaje',
  ('!cita:viaje', 'viaje.resp.si', [('Cuenta conmigo. Hacemos la maleta.', 'Count on me. Let\'s pack.', 'Conta comigo. Vamos fazer as malas.'), ('Voy. No te dejo solo.', 'I\'m coming. I won\'t leave you alone.', 'Vou. Não vou te deixar sozinho.')]),
  ('', 'viaje.resp.no', [('No puedo parar de entrenar ahora.', 'I can\'t stop training now.', 'Não posso parar de treinar agora.'), ('Esta vez no llego, lo siento.', 'Can\'t make it this time, sorry.', 'Desta vez não dá, desculpa.')]))

# ── TU PUPILO Y EL ESTABLO (modo entrenador) ───────────────────────────────
b('pupilo.gana',
  ('¡Coach! Lo que trabajamos salió tal cual. Gracias por todo.', 'Coach! What we worked on came out exactly. Thanks for everything.', 'Coach! O que treinamos saiu do jeito certo. Obrigado por tudo.'),
  ('Te lo debo a ti. ¿Mañana a la misma hora?', 'I owe it to you. Same time tomorrow?', 'Devo isso a você. Amanhã no mesmo horário?'),
  ('Ganamos. Sé que no fue perfecto, lo vemos mañana.', 'We won. I know it wasn\'t perfect, we\'ll review tomorrow.', 'Ganhamos. Sei que não foi perfeito, vemos amanhã.'),
  ('Gracias por estar en la esquina, coach. Tu voz se oía por encima de todo.', 'Thanks for being in the corner, coach. Your voice cut through everything.', 'Obrigado por estar no córner, coach. Sua voz se ouvia acima de tudo.'),
  ('Lo de cambiar de guardia en el segundo fue clave. ¿Cómo lo viste venir?', 'Switching stance in the second was the key. How did you see it coming?', 'Trocar a base no segundo foi chave. Como você previu?'))
b('pupilo.pierde',
  ('Lo siento, coach. No te escuché cuando debía.', 'Sorry, coach. I didn\'t listen when I should have.', 'Desculpa, coach. Não te escutei quando devia.'),
  ('Mañana vuelvo al gimnasio. Esto no se queda así.', 'Back at the gym tomorrow. This isn\'t over.', 'Amanhã volto para a academia. Isso não fica assim.'),
  ('Te he fallado. Me tenía que haber movido más.', 'I let you down. I should have moved more.', 'Te decepcionei. Eu devia ter me movimentado mais.'),
  ('No sé qué me ha pasado ahí dentro. Necesito hablar contigo.', 'I don\'t know what happened to me in there. I need to talk to you.', 'Não sei o que aconteceu comigo lá dentro. Preciso falar com você.'))
b('pupilo.molestia',
  ('Coach, me noto el hombro cargado desde el martes. ¿Paro o sigo?', 'Coach, my shoulder\'s felt tight since Tuesday. Stop or keep going?', 'Coach, sinto o ombro pesado desde terça. Paro ou continuo?'),
  ('Tengo la rodilla un poco hinchada. Seguro que no es nada, pero te aviso.', 'My knee\'s a bit swollen. Probably nothing, but I\'m letting you know.', 'Meu joelho está um pouco inchado. Com certeza não é nada, mas estou avisando.'),
  ('Esta semana estoy fundido. No sé si es cansancio o algo más.', 'I\'m wiped out this week. Not sure if it\'s fatigue or something else.', 'Esta semana estou destruído. Não sei se é cansaço ou algo mais.'),
  ('Me duele la mano derecha al golpear el saco. ¿Lo miramos?', 'My right hand hurts hitting the bag. Shall we look at it?', 'A mão direita dói quando bato no saco. Vamos ver?'))
b('pupilo.dudas',
  ('¿Crees que estoy para pelear ya por algo grande?', 'Do you think I\'m ready to fight for something big?', 'Você acha que já estou pronto para lutar por algo grande?'),
  ('He visto que {0} pide pelea. ¿Me ves preparado?', 'I saw {0} is calling for a fight. Do you think I\'m ready?', 'Vi que {0} pede luta. Você me acha preparado?'),
  ('A veces pienso que me he estancado. ¿Tú qué ves?', 'Sometimes I think I\'ve plateaued. What do you see?', 'Às vezes acho que estagnei. O que você vê?'))
b('pupilo.extra',
  ('¿Me abres el gimnasio el domingo para hacer extra?', 'Can you open the gym on Sunday so I can do extra?', 'Você abre a academia no domingo para eu fazer extra?'),
  ('Quiero quedarme una hora más cada día esta semana. ¿Te parece?', 'I want to stay an extra hour every day this week. Okay with you?', 'Quero ficar uma hora a mais todo dia esta semana. Pode ser?'),
  ('He encontrado un sparring bueno para el sábado. ¿Voy?', 'I found a good sparring partner for Saturday. Should I go?', 'Encontrei um bom sparring para sábado. Eu vou?'))
b('pupilo.resp.bien',
  ('Gracias, coach. Me hacía falta oírlo.', 'Thanks, coach. I needed to hear that.', 'Obrigado, coach. Eu precisava ouvir isso.'),
  ('Vale. Confío en ti.', 'Okay. I trust you.', 'Tá. Confio em você.'),
  ('Entendido. A muerte.', 'Understood. All in.', 'Entendido. Com tudo.'))
b('pupilo.resp.mal',
  ('Vale... si tú lo dices.', 'Okay... if you say so.', 'Tá... se você diz.'),
  ('No me esperaba eso, la verdad.', 'Didn\'t expect that, honestly.', 'Não esperava isso, sinceramente.'))
o('pupilo.tras',
  ('animo:8', 'pupilo.resp.bien', [('Orgulloso de ti.', 'Proud of you.', 'Orgulhoso de você.'), ('Lo has hecho genial. Disfrútalo.', 'You did great. Enjoy it.', 'Você foi ótimo. Aproveita.')]),
  ('animo:2', 'pupilo.resp.bien', [('El lunes, al vídeo.', 'Monday, tape study.', 'Segunda, vídeo.'), ('Descansa y mañana lo hablamos.', 'Rest and we\'ll talk tomorrow.', 'Descansa e amanhã conversamos.')]),
  ('animo:-4', 'pupilo.resp.mal', [('Hay que hablar de lo que pasó ahí dentro.', 'We need to talk about what happened in there.', 'Precisamos falar do que aconteceu lá dentro.'), ('No me gustó nada la actitud.', 'I didn\'t like the attitude at all.', 'Não gostei nada da atitude.')]))
o('pupilo.molestia',
  ('fatiga:-15,animo:2', 'pupilo.resp.bien', [('Hoy descansas. Ni se te ocurra venir.', 'You rest today. Don\'t even think of coming.', 'Hoje você descansa. Nem pense em vir.'), ('Al fisio y dos días fuera.', 'To the physio and two days off.', 'Fisioterapeuta e dois dias fora.')]),
  ('animo:-3', 'pupilo.resp.mal', [('Hielo y a seguir.', 'Ice it and carry on.', 'Gelo e segue.'), ('Aprieta los dientes, que queda poco.', 'Grit your teeth, not long to go.', 'Aperta os dentes, que falta pouco.')]))
o('pupilo.dudas',
  ('animo:5', 'pupilo.resp.bien', [('Estás listo. Yo lo veo cada día.', 'You\'re ready. I see it every day.', 'Você está pronto. Eu vejo todo dia.'), ('Más de lo que crees.', 'More than you think.', 'Mais do que você imagina.')]),
  ('animo:-2', 'pupilo.resp.mal', [('Aún no. Paciencia.', 'Not yet. Patience.', 'Ainda não. Paciência.'), ('Primero, dos peleas más.', 'First, two more fights.', 'Primeiro, mais duas lutas.')]))
o('pupilo.extra',
  ('animo:4,fatiga:6', 'pupilo.resp.bien', [('Allí estaré.', 'I\'ll be there.', 'Estarei lá.'), ('Me gusta esa hambre. Vale.', 'I like that hunger. Okay.', 'Gosto dessa fome. Tá.')]),
  ('fatiga:-5,animo:-1', 'pupilo.resp.mal', [('El domingo se descansa.', 'Sunday is for rest.', 'Domingo é para descansar.'), ('Más no es mejor. Descansa.', 'More isn\'t better. Rest.', 'Mais não é melhor. Descansa.')]))
b('establo.random',
  ('Mañana, sparring general a las once. Que nadie falte.', 'Tomorrow, group sparring at eleven. Nobody misses it.', 'Amanhã, sparring geral às onze. Ninguém falta.'),
  ('¿Quién ha dejado los guantes mojados en la taquilla? Huelen hasta en la calle.', 'Who left wet gloves in the locker? You can smell them from the street.', 'Quem deixou as luvas molhadas no armário? Dá para sentir da rua.'),
  ('El nuevo pega fuerte. Que alguien le explique que el sparring no es pelea.', 'The new guy hits hard. Someone explain to him that sparring isn\'t a fight.', 'O novato bate forte. Alguém explica para ele que sparring não é luta.'),
  ('Coach, ¿podemos poner música mejor? Llevamos tres meses con la misma lista.', 'Coach, can we get better music? Same playlist for three months.', 'Coach, dá para colocar música melhor? Três meses com a mesma playlist.'),
  ('Esta semana toca pesarse todos el viernes. Ya sabéis.', 'Everyone weighs in this Friday. You know the drill.', 'Esta semana todo mundo se pesa na sexta. Vocês já sabem.'))
o('establo.random',
  ('', 'vestuario.resp', [('Allí estaremos.', 'We\'ll be there.', 'Estaremos lá.'), ('Apuntado.', 'Noted.', 'Anotado.')]),
  ('!visto', '', [('Silenciar el grupo', 'Mute the group', 'Silenciar o grupo')]))

# ── RÓTULOS DE LA APP ──────────────────────────────────────────────────────
ROTULOS = [
    ('Chats', 'Chats', 'Conversas'),
    ('Gastos personales', 'Personal expenses', 'Gastos pessoais'),
    ('Otros ingresos', 'Other income', 'Outras receitas'),
    ('Mamá', 'Mum', 'Mãe'),
    ('Papá', 'Dad', 'Pai'),
    ('Tu entrenador', 'Your coach', 'Seu treinador'),
    ('Gonzalo Campos', 'Gonzalo Campos', 'Gonzalo Campos'),
    ('Grupo', 'Group', 'Grupo'),
    ('en línea', 'online', 'online'),
    ('escribiendo…', 'typing…', 'digitando…'),
    ('Elige qué contestar', 'Choose a reply', 'Escolha uma resposta'),
    ('Hoy', 'Today', 'Hoje'),
    ('Tú', 'You', 'Você'),
    ('Has bloqueado este número.', 'You blocked this number.', 'Você bloqueou este número.'),
    ('Los mensajes están cifrados. Nadie fuera de este chat puede leerlos.', 'Messages are encrypted. Nobody outside this chat can read them.', 'As mensagens são criptografadas. Ninguém fora desta conversa pode lê-las.'),
    ('Número desconocido', 'Unknown number', 'Número desconhecido'),
    ('Familia', 'Family', 'Família'),
    ('El vestuario', 'The locker room', 'O vestiário'),
    ('El establo', 'The stable', 'A equipe'),
    ('Buscar', 'Search', 'Buscar'),
    ('Sin chats todavía', 'No chats yet', 'Nenhuma conversa ainda'),
    ('Aquí te escribirán tu familia, tu equipo, tus rivales y la prensa.', 'Your family, team, rivals and the press will message you here.', 'Aqui vão te escrever sua família, sua equipe, seus rivais e a imprensa.'),
    ('Entrenador', 'Coach', 'Treinador'),
    ('Periodista', 'Journalist', 'Jornalista'),
    ('Rival', 'Opponent', 'Rival'),
    ('Pupilo', 'Fighter', 'Pupilo'),
    ('Agente', 'Agent', 'Agente'),
    ('Pareja', 'Partner', 'Parceira'),
    ('Amigo', 'Friend', 'Amigo'),
    ('miembros', 'members', 'membros'),
    ('Dejaste el mensaje en visto.', 'You left the message on read.', 'Você deixou a mensagem no visto.'),
    ('Grupo silenciado.', 'Group muted.', 'Grupo silenciado.'),
    ('Respondido', 'Replied', 'Respondido'),
    ('ayer', 'yesterday', 'ontem'),
    ('Sin leer', 'Unread', 'Não lidas'),
    ('Todos', 'All', 'Todas'),
    ('Grupos', 'Groups', 'Grupos'),
    ('Nada que contestar ahora', 'Nothing to reply to right now', 'Nada para responder agora'),
]
