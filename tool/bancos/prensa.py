# Banco de la prensa: titulares, párrafos, declaraciones y reacciones. Cada
# frase en español, inglés y portugués; `generar.py` saca `lib/prensa_banco.dart`.
#
# Una noticia se arma con piezas de varios bancos (titular, apertura,
# desarrollo, declaraciones, ambiente, lo que viene) y el juego no repite las
# que ha usado hace poco: miles de crónicas distintas. Solo se cuenta lo que
# ha pasado en la partida; lo demás es tono.

B = {}


def b(clave, *frases):
    B[clave] = list(frases)


# ── CRÓNICA: TITULARES ─────────────────────────────────────────────────────
# {0}: tú; {1}: el rival; {2}: la promotora; {3}: cuándo ("en el 2º asalto (2:34)").
b('cronica.titular.ko',
  ('{0} noquea a {1} {3}', '{0} knocks out {1} {3}', '{0} nocauteia {1} {3}'),
  ('{0} apaga las luces de {1}', '{0} turns out the lights on {1}', '{0} apaga as luzes de {1}'),
  ('KO de {0}: {1} no aguanta {3}', 'KO for {0}: {1} can\'t survive {3}', 'Nocaute de {0}: {1} não aguenta {3}'),
  ('{0} fulmina a {1} en {2}', '{0} flattens {1} in {2}', '{0} fulmina {1} na {2}'),
  ('Golpe y fuera: {0} despacha a {1}', 'Hit and gone: {0} dispatches {1}', 'Golpe e fim: {0} despacha {1}'),
  ('{0} deja a {1} sin respuesta {3}', '{0} leaves {1} with no answer {3}', '{0} deixa {1} sem resposta {3}'),
  ('Exhibición de pegada de {0} ante {1}', 'A power display from {0} against {1}', 'Exibição de pegada de {0} diante de {1}'),
  ('{0} firma un KO que dará la vuelta a las redes', '{0} lands a KO that will go around social media', '{0} assina um nocaute que vai rodar as redes'),
  ('{1} cae a plomo ante {0}', '{1} drops like a stone against {0}', '{1} cai duro diante de {0}'),
  ('{0} no deja que la pelea llegue a los jueces', '{0} doesn\'t let the fight reach the judges', '{0} não deixa a luta chegar aos juízes'))
b('cronica.titular.sub',
  ('{0} somete a {1} {3}', '{0} submits {1} {3}', '{0} finaliza {1} {3}'),
  ('{1} golpea el tapiz: {0} gana por sumisión', '{1} taps the mat: {0} wins by submission', '{1} bate no tatame: {0} vence por finalização'),
  ('{0} cierra la llave y {1} se rinde', '{0} locks it in and {1} gives up', '{0} fecha a chave e {1} desiste'),
  ('Lección de suelo de {0} ante {1}', 'A ground lesson from {0} against {1}', 'Aula de chão de {0} diante de {1}'),
  ('{0} encuentra el cuello de {1}', '{0} finds {1}\'s neck', '{0} encontra o pescoço de {1}'),
  ('{0} lleva a {1} a su terreno y lo finaliza', '{0} takes {1} into deep water and finishes him', '{0} leva {1} para o seu terreno e finaliza'),
  ('Sin escapatoria: {0} somete a {1} en {2}', 'No escape: {0} submits {1} in {2}', 'Sem escapatória: {0} finaliza {1} na {2}'),
  ('{0} gana con una sumisión de manual', '{0} wins with a textbook submission', '{0} vence com uma finalização de manual'))
b('cronica.titular.dec',
  ('{0} se impone a los puntos a {1}', '{0} edges {1} on the scorecards', '{0} se impõe nos pontos a {1}'),
  ('Victoria por decisión de {0} ante {1}', 'Decision win for {0} over {1}', 'Vitória por decisão de {0} sobre {1}'),
  ('{0} gana a {1} en una pelea que se fue a las tarjetas', '{0} beats {1} in a fight that went to the cards', '{0} vence {1} numa luta que foi para as papeletas'),
  ('{0} domina a {1} durante todos los asaltos', '{0} dominates {1} across every round', '{0} domina {1} em todos os rounds'),
  ('Trabajo, distancia y paciencia: {0} supera a {1}', 'Work, range and patience: {0} gets past {1}', 'Trabalho, distância e paciência: {0} supera {1}'),
  ('{0} suma ante {1} sin pasar apuros', '{0} gets the win over {1} without trouble', '{0} soma diante de {1} sem sustos'),
  ('Los jueces dan la razón a {0} ante {1}', 'The judges side with {0} against {1}', 'Os juízes dão razão a {0} diante de {1}'),
  ('{0} gana el pulso a {1} en {2}', '{0} wins the battle with {1} in {2}', '{0} vence o duelo com {1} na {2}'))
b('cronica.titular.split',
  ('Decisión dividida para {0} ante {1}', 'Split decision for {0} over {1}', 'Decisão dividida para {0} sobre {1}'),
  ('{0} gana a {1} por la mínima', '{0} beats {1} by the narrowest of margins', '{0} vence {1} pela margem mínima'),
  ('Los jueces se parten y {0} se lleva la pelea', 'The judges split and {0} takes the fight', 'Os juízes se dividem e {0} leva a luta'),
  ('{0} y {1}, separados por una tarjeta', '{0} and {1}, separated by one scorecard', '{0} e {1}, separados por uma papeleta'))
b('cronica.titular.titulo',
  ('{0} conquista el cinturón de {2}', '{0} captures the {2} belt', '{0} conquista o cinturão da {2}'),
  ('{0}, nuevo campeón de {2} tras vencer a {1}', '{0}, new {2} champion after beating {1}', '{0}, novo campeão da {2} após vencer {1}'),
  ('{0} destrona a {1} y se queda el título de {2}', '{0} dethrones {1} and takes the {2} title', '{0} destrona {1} e fica com o título da {2}'),
  ('Hay nuevo rey en {2}: {0}', 'There\'s a new king in {2}: {0}', 'Há um novo rei na {2}: {0}'),
  ('{0} toca el cielo: campeón de {2}', '{0} reaches the top: {2} champion', '{0} toca o céu: campeão da {2}'),
  ('El cinturón de {2} cambia de manos: {0} vence a {1}', 'The {2} belt changes hands: {0} beats {1}', 'O cinturão da {2} troca de mãos: {0} vence {1}'))
b('cronica.titular.defensa',
  ('{0} retiene el cinturón ante {1}', '{0} retains the belt against {1}', '{0} mantém o cinturão diante de {1}'),
  ('{1} no puede con {0}: el título de {2} sigue en su casa', '{1} can\'t handle {0}: the {2} title stays home', '{1} não pode com {0}: o título da {2} continua em casa'),
  ('{0} defiende su reinado frente a {1}', '{0} defends the reign against {1}', '{0} defende seu reinado diante de {1}'),
  ('Otra defensa para {0}: {1} se queda a las puertas', 'Another defence for {0}: {1} falls short', 'Mais uma defesa para {0}: {1} fica na porta'),
  ('{0} sigue mandando en {2}', '{0} still rules {2}', '{0} continua mandando na {2}'))
b('cronica.titular.pierde_titulo',
  ('{0} pierde el cinturón de {2} ante {1}', '{0} loses the {2} belt to {1}', '{0} perde o cinturão da {2} para {1}'),
  ('{1} destrona a {0}', '{1} dethrones {0}', '{1} destrona {0}'),
  ('Fin de una era: {1} acaba con el reinado de {0}', 'End of an era: {1} ends {0}\'s reign', 'Fim de uma era: {1} acaba com o reinado de {0}'),
  ('{0} se queda sin título en {2}', '{0} is left without the title in {2}', '{0} fica sem título na {2}'))
b('cronica.titular.derrota',
  ('{1} frena a {0}', '{1} stops {0}', '{1} freia {0}'),
  ('Noche amarga para {0}: {1} gana {3}', 'Bitter night for {0}: {1} wins {3}', 'Noite amarga para {0}: {1} vence {3}'),
  ('{0} cae ante {1} en {2}', '{0} falls to {1} in {2}', '{0} cai diante de {1} na {2}'),
  ('Tropiezo de {0} contra {1}', 'Setback for {0} against {1}', 'Tropeço de {0} contra {1}'),
  ('{1} gana el duelo a {0}', '{1} wins the duel with {0}', '{1} vence o duelo com {0}'),
  ('{0} no encuentra el camino ante {1}', '{0} can\'t find a way past {1}', '{0} não encontra o caminho diante de {1}'),
  ('{1} amarga la noche a {0}', '{1} spoils {0}\'s night', '{1} estraga a noite de {0}'),
  ('Paso atrás de {0}: derrota ante {1}', 'A step back for {0}: defeat to {1}', 'Passo atrás de {0}: derrota para {1}'))
b('cronica.titular.empate',
  ('Tablas entre {0} y {1}', 'Stalemate between {0} and {1}', 'Empate entre {0} e {1}'),
  ('{0} y {1} no se sacan ventaja: empate en {2}', '{0} and {1} can\'t separate: draw in {2}', '{0} e {1} não abrem vantagem: empate na {2}'),
  ('Ni para uno ni para otro: {0} y {1} empatan', 'Neither one nor the other: {0} and {1} draw', 'Nem para um nem para outro: {0} e {1} empatam'),
  ('Empate que no convence a nadie entre {0} y {1}', 'A draw that convinces no one between {0} and {1}', 'Empate que não convence ninguém entre {0} e {1}'))
b('cronica.titular.sorpresa',
  ('Campanada de {0} ante {1}', 'Shock win for {0} over {1}', 'Zebra: {0} vence {1}'),
  ('{0} rompe los pronósticos y tumba a {1}', '{0} defies the predictions and topples {1}', '{0} quebra os prognósticos e derruba {1}'),
  ('Nadie lo esperaba: {0} vence a {1}', 'Nobody saw it coming: {0} beats {1}', 'Ninguém esperava: {0} vence {1}'),
  ('Los expertos se equivocaron: {0} gana a {1}', 'The experts got it wrong: {0} beats {1}', 'Os especialistas erraram: {0} vence {1}'))

# ── CRÓNICA: APERTURA ──────────────────────────────────────────────────────
# {0}: tú; {1}: el rival; {2}: la promotora; {3}: cuándo; {4}: el método ("KO", "decisión unánime").
b('cronica.abre.gana',
  ('{0} ganó a {1} por {4} {3} en {2}.', '{0} beat {1} by {4} {3} in {2}.', '{0} venceu {1} por {4} {3} na {2}.'),
  ('Victoria de {0} ante {1} por {4} {3}, en una noche de {2} que se recordará en su rincón.', 'Win for {0} over {1} by {4} {3}, on a {2} night his corner will remember.', 'Vitória de {0} sobre {1} por {4} {3}, numa noite da {2} que será lembrada no seu córner.'),
  ('{0} salió de la jaula con el brazo en alto: {4} ante {1} {3}.', '{0} left the cage with his hand raised: {4} against {1} {3}.', '{0} saiu do cage com o braço erguido: {4} diante de {1} {3}.'),
  ('La noche de {2} tuvo nombre propio: {0}, que se impuso a {1} por {4} {3}.', 'The {2} night had one name: {0}, who beat {1} by {4} {3}.', 'A noite da {2} teve nome próprio: {0}, que se impôs a {1} por {4} {3}.'),
  ('Había expectación y {0} no defraudó: {4} a {1} {3}.', 'There was anticipation and {0} delivered: {4} over {1} {3}.', 'Havia expectativa e {0} não decepcionou: {4} sobre {1} {3}.'),
  ('{0} sumó una victoria más, esta vez ante {1}, por {4} {3}.', '{0} added another win, this time over {1}, by {4} {3}.', '{0} somou mais uma vitória, desta vez sobre {1}, por {4} {3}.'))
b('cronica.abre.pierde',
  ('{1} ganó a {0} por {4} {3} en {2}.', '{1} beat {0} by {4} {3} in {2}.', '{1} venceu {0} por {4} {3} na {2}.'),
  ('{0} no encontró la manera y cayó ante {1} por {4} {3}.', '{0} couldn\'t find a way and fell to {1} by {4} {3}.', '{0} não encontrou o caminho e caiu diante de {1} por {4} {3}.'),
  ('Noche para olvidar de {0}: {1} se llevó la pelea por {4} {3}.', 'A night to forget for {0}: {1} took the fight by {4} {3}.', 'Noite para esquecer de {0}: {1} levou a luta por {4} {3}.'),
  ('{0} llegaba con ganas, pero {1} fue mejor y ganó por {4} {3}.', '{0} came in hungry, but {1} was better and won by {4} {3}.', '{0} chegava com vontade, mas {1} foi melhor e venceu por {4} {3}.'),
  ('La racha se corta: {1} derrotó a {0} por {4} {3} en {2}.', 'The run ends: {1} defeated {0} by {4} {3} in {2}.', 'A sequência acaba: {1} derrotou {0} por {4} {3} na {2}.'))

# ── CRÓNICA: DESARROLLO ────────────────────────────────────────────────────
# {0}: tú; {1}: el rival.
b('cronica.desarrollo.ko',
  ('Encontró el hueco y no perdonó: cuando el árbitro se metió, {1} ya no podía defenderse.', 'He found the opening and didn\'t forgive: when the referee stepped in, {1} could no longer defend himself.', 'Encontrou a brecha e não perdoou: quando o árbitro entrou, {1} já não conseguia se defender.'),
  ('La pelea cambió con un golpe. A partir de ahí, {0} olió la sangre y no soltó a su rival hasta el final.', 'The fight turned on one punch. From there, {0} smelled blood and didn\'t let go until the end.', 'A luta mudou com um golpe. A partir daí, {0} sentiu o sangue e não soltou o rival até o fim.'),
  ('Paciente en los primeros intercambios, {0} esperó su momento y lo aprovechó con una precisión quirúrgica.', 'Patient in the early exchanges, {0} waited for his moment and seized it with surgical precision.', 'Paciente nas primeiras trocas, {0} esperou o momento e aproveitou com precisão cirúrgica.'),
  ('{1} intentó cerrar distancias, pero cada entrada le costaba caro. La última le costó la pelea.', '{1} tried to close the distance, but every entry cost him. The last one cost him the fight.', '{1} tentou encurtar a distância, mas cada entrada custava caro. A última custou a luta.'),
  ('Un golpe limpio, a la mandíbula, y la jaula se quedó en silencio un segundo antes de estallar.', 'One clean shot to the jaw, and the cage fell silent for a second before erupting.', 'Um golpe limpo no queixo, e o cage ficou em silêncio um segundo antes de explodir.'),
  ('El rival aguantó lo que pudo contra la reja, pero la lluvia de golpes obligó al árbitro a parar la pelea.', 'The opponent held on as long as he could against the fence, but the barrage forced the referee to stop it.', 'O rival aguentou o que pôde contra a grade, mas a chuva de golpes obrigou o árbitro a parar a luta.'),
  ('{0} amagó arriba, entró abajo y remató con una combinación que dejó a {1} sin piernas.', '{0} feinted high, came in low and finished with a combination that took {1}\'s legs away.', '{0} fintou em cima, entrou embaixo e finalizou com uma combinação que deixou {1} sem pernas.'),
  ('No hubo tiempo para estudiarse demasiado: {0} salió fuerte y la pelea se decidió en un intercambio.', 'There was little time to study each other: {0} came out hard and the fight was decided in one exchange.', 'Não houve tempo para se estudar muito: {0} saiu forte e a luta se decidiu numa troca.'))
b('cronica.desarrollo.sub',
  ('En el suelo fue otra pelea: {0} controló, avanzó posición y cerró la llave sin dar opción.', 'On the ground it was a different fight: {0} controlled, advanced position and locked in the hold without giving a chance.', 'No chão foi outra luta: {0} controlou, avançou de posição e fechou a chave sem dar chance.'),
  ('{1} aguantó lo que pudo, pero la posición estaba perdida y acabó golpeando el tapiz.', '{1} held on as long as he could, but the position was lost and he ended up tapping.', '{1} aguentou o que pôde, mas a posição estava perdida e acabou batendo.'),
  ('El derribo llegó al primer intento y desde arriba {0} no tuvo prisa: paso a paso, hasta la espalda.', 'The takedown came on the first try and from top position {0} took his time: step by step, to the back.', 'A queda veio na primeira tentativa e por cima {0} não teve pressa: passo a passo, até as costas.'),
  ('Cuando {1} giró para levantarse, regaló el cuello. {0} no necesitó más.', 'When {1} turned to get up, he gave up his neck. {0} needed nothing more.', 'Quando {1} girou para levantar, entregou o pescoço. {0} não precisou de mais.'),
  ('Una transición limpia desde la guardia y la llave quedó encajada. No había forma de salir.', 'A clean transition from guard and the hold was locked in. There was no way out.', 'Uma transição limpa da guarda e a chave ficou encaixada. Não havia como sair.'),
  ('{1} prefería pelear de pie, pero {0} le llevó al tapiz una y otra vez hasta encontrar la sumisión.', '{1} preferred to stand, but {0} took him down again and again until he found the submission.', '{1} preferia lutar em pé, mas {0} o levou ao chão várias vezes até encontrar a finalização.'))
b('cronica.desarrollo.dec',
  ('Fue una pelea de desgaste, decidida por el control y la constancia más que por un golpe concreto.', 'It was a war of attrition, decided by control and consistency rather than any single blow.', 'Foi uma luta de desgaste, decidida pelo controle e pela constância mais do que por um golpe.'),
  ('Sin grandes sustos, {0} manejó la distancia y ganó la mayoría de los intercambios.', 'Without much trouble, {0} managed the distance and won most of the exchanges.', 'Sem grandes sustos, {0} controlou a distância e venceu a maioria das trocas.'),
  ('El jab marcó el ritmo de toda la pelea: {1} nunca encontró la forma de entrar sin pagar un peaje.', 'The jab set the pace all fight: {1} never found a way in without paying a toll.', 'O jab marcou o ritmo da luta toda: {1} nunca encontrou como entrar sem pagar pedágio.'),
  ('Los derribos en momentos clave inclinaron las tarjetas: {0} robó cada asalto en el último minuto.', 'Takedowns at key moments swung the cards: {0} stole each round in the final minute.', 'As quedas nos momentos-chave inclinaram as papeletas: {0} roubou cada round no último minuto.'),
  ('{1} tuvo sus momentos, sobre todo en el segundo asalto, pero {0} terminó más entero.', '{1} had his moments, especially in the second round, but {0} finished fresher.', '{1} teve seus momentos, sobretudo no segundo round, mas {0} terminou mais inteiro.'),
  ('Una pelea táctica, de mucho estudio, que se decidió por pequeños detalles y por el control contra la reja.', 'A tactical, cagey fight decided by small details and control against the fence.', 'Uma luta tática, de muito estudo, decidida por pequenos detalhes e pelo controle contra a grade.'),
  ('Las piernas de {1} acusaron los golpes al muslo y en el último asalto ya no pudo moverse igual.', '{1}\'s legs felt the kicks to the thigh and by the last round he couldn\'t move the same.', 'As pernas de {1} sentiram os chutes na coxa e no último round ele já não se mexia igual.'),
  ('Más volumen, más precisión y mejor cardio: {0} ganó los tres apartados que miran los jueces.', 'More volume, more accuracy and better cardio: {0} won all three things the judges look at.', 'Mais volume, mais precisão e melhor cardio: {0} venceu os três quesitos que os juízes olham.'))
b('cronica.desarrollo.derrota',
  ('El plan no funcionó: {1} se adelantó en los momentos clave y {0} nunca llegó a sentirse cómodo.', 'The plan didn\'t work: {1} got there first at the key moments and {0} never got comfortable.', 'O plano não funcionou: {1} se antecipou nos momentos-chave e {0} nunca se sentiu confortável.'),
  ('Hubo fases buenas, pero {1} fue más preciso cuando la pelea se decidía.', 'There were good spells, but {1} was more precise when the fight was on the line.', 'Houve fases boas, mas {1} foi mais preciso quando a luta se decidia.'),
  ('{0} empezó bien, pero el ritmo de {1} fue pesando asalto a asalto.', '{0} started well, but {1}\'s pace took its toll round after round.', '{0} começou bem, mas o ritmo de {1} foi pesando round a round.'),
  ('Cada vez que {0} intentaba imponer su juego, {1} tenía una respuesta preparada.', 'Every time {0} tried to impose his game, {1} had an answer ready.', 'Cada vez que {0} tentava impor seu jogo, {1} tinha uma resposta pronta.'),
  ('La esquina pedía cambios, pero el reloj y {1} no dieron tiempo.', 'The corner called for changes, but the clock and {1} didn\'t allow time.', 'O córner pedia mudanças, mas o relógio e {1} não deram tempo.'),
  ('Un error de guardia bastó. En este nivel, se paga caro.', 'One defensive lapse was enough. At this level, you pay dearly.', 'Um erro de guarda bastou. Neste nível, se paga caro.'))
b('cronica.desarrollo.empate',
  ('Ni los jueces se pusieron de acuerdo: {0} y {1} agotaron los asaltos y las tarjetas dejaron un empate que no gusta a ninguno de los dos rincones.', 'Not even the judges agreed: {0} and {1} went the distance and the cards left a draw neither corner likes.', 'Nem os juízes concordaram: {0} e {1} foram até o fim e as papeletas deixaram um empate que não agrada nenhum dos córneres.'),
  ('Asaltos repartidos, golpes repartidos y ninguna ventaja clara. Empate justo, aunque nadie lo celebre.', 'Shared rounds, shared shots and no clear edge. A fair draw, though nobody celebrates it.', 'Rounds divididos, golpes divididos e nenhuma vantagem clara. Empate justo, ainda que ninguém comemore.'))

# ── CRÓNICA: DECLARACIONES ─────────────────────────────────────────────────
# {0}: tú; {1}: el rival.
b('cronica.cita.gana',
  ('«Esto es para mi gente. Llevo meses soñando con esta noche», dijo {0} nada más bajar de la jaula.', '"This is for my people. I\'ve been dreaming of this night for months," said {0} right after leaving the cage.', '"Isso é para minha gente. Estou há meses sonhando com esta noite", disse {0} logo ao sair do cage.'),
  ('«El plan era ese. Mi equipo lo vio antes que nadie», explicó {0} ante los micrófonos.', '"That was the plan. My team saw it before anyone," {0} explained to the microphones.', '"O plano era esse. Minha equipe viu antes de todo mundo", explicou {0} aos microfones.'),
  ('«No vengo a hacer amigos. Vengo a por todo», avisó {0} en la rueda de prensa posterior.', '"I\'m not here to make friends. I\'m here for everything," {0} warned at the post-fight press conference.', '"Não vim fazer amigos. Vim atrás de tudo", avisou {0} na coletiva depois da luta.'),
  ('«Respeto total a {1}. Me ha obligado a sacar lo mejor de mí», reconoció {0}.', '"Total respect to {1}. He made me bring out my best," {0} acknowledged.', '"Respeito total a {1}. Ele me obrigou a tirar o melhor de mim", reconheceu {0}.'),
  ('«Que me pongan al que quieran. Estoy listo», lanzó {0} entre aplausos.', '"Put whoever they want in front of me. I\'m ready," {0} declared to applause.', '"Que coloquem quem quiserem. Estou pronto", lançou {0} entre aplausos.'),
  ('«Hoy no ha ganado solo {0}, ha ganado todo un gimnasio», dijo, señalando a su esquina.', '"Today it\'s not just {0} who won, it\'s a whole gym," he said, pointing at his corner.', '"Hoje não ganhou só {0}, ganhou uma academia inteira", disse, apontando para o córner.'),
  ('«Me dolía la mano desde el segundo asalto, pero eso no se dice hasta que acaba», confesó {0} entre risas.', '"My hand was hurting from the second round, but you don\'t say that until it\'s over," {0} confessed with a laugh.', '"Minha mão doía desde o segundo round, mas isso não se diz até acabar", confessou {0} rindo.'),
  ('«Mi madre no lo habrá visto, seguro. Mamá, ya puedes mirar», bromeó {0}.', '"My mum won\'t have watched, for sure. Mum, you can look now," {0} joked.', '"Minha mãe não deve ter visto, com certeza. Mãe, já pode olhar", brincou {0}.'),
  ('«Esto no es suerte. Es trabajo, mucho trabajo que no se ve», insistió {0}.', '"This isn\'t luck. It\'s work, a lot of work nobody sees," {0} insisted.', '"Isso não é sorte. É trabalho, muito trabalho que ninguém vê", insistiu {0}.'),
  ('«Me han dicho de todo estas semanas. Ahí tienen la respuesta», zanjó {0}.', '"They\'ve said all sorts these weeks. There\'s their answer," {0} said, closing the matter.', '"Me disseram de tudo nestas semanas. Aí está a resposta", encerrou {0}.'))
b('cronica.cita.pierde',
  ('«Hoy no ha salido. Volveré mejor, eso lo prometo», dijo {0} con la cara todavía marcada.', '"It didn\'t work out today. I\'ll come back better, I promise," said {0}, his face still marked.', '"Hoje não deu. Vou voltar melhor, isso eu prometo", disse {0} com o rosto ainda marcado.'),
  ('«{1} ha estado mejor. No hay excusas», reconoció {0}.', '"{1} was better. No excuses," {0} admitted.', '"{1} foi melhor. Não há desculpas", reconheceu {0}.'),
  ('«Me equivoqué en una cosa y lo pagué. Así es este deporte», explicó {0}.', '"I got one thing wrong and I paid for it. That\'s this sport," {0} explained.', '"Errei uma coisa e paguei. Assim é este esporte", explicou {0}.'),
  ('{0} se marchó sin hablar con la prensa. Su equipo pidió respeto y tiempo.', '{0} left without speaking to the press. His team asked for respect and time.', '{0} saiu sem falar com a imprensa. Sua equipe pediu respeito e tempo.'),
  ('«Necesito unos días con los míos. Luego hablaremos de lo que viene», dijo {0}.', '"I need a few days with my people. Then we\'ll talk about what\'s next," said {0}.', '"Preciso de uns dias com os meus. Depois falamos do que vem", disse {0}.'),
  ('«Las derrotas enseñan más que las victorias. Hoy he aprendido mucho», admitió {0}.', '"Losses teach more than wins. I learned a lot today," {0} admitted.', '"As derrotas ensinam mais que as vitórias. Hoje aprendi muito", admitiu {0}.'))
b('cronica.cita.rival',
  ('Por su parte, {1} fue escueto: «Hoy no era mi noche».', 'For his part, {1} was brief: "Tonight wasn\'t my night."', 'Por sua vez, {1} foi breve: "Hoje não era minha noite".'),
  ('{1} felicitó a su rival: «Ha sido mejor. Me llevo la lección».', '{1} congratulated his opponent: "He was better. I\'ll take the lesson."', '{1} parabenizou o rival: "Ele foi melhor. Levo a lição".'),
  ('{1}, todavía en la jaula, pidió la revancha delante de todos.', '{1}, still in the cage, called for a rematch in front of everyone.', '{1}, ainda no cage, pediu a revanche na frente de todos.'),
  ('{1} prefirió no hacer declaraciones y abandonó el recinto con su equipo.', '{1} chose not to comment and left the venue with his team.', '{1} preferiu não dar declarações e deixou o local com sua equipe.'))
b('cronica.cita.rival_gana',
  ('«Sabía que si aguantaba el arranque, la pelea sería mía», explicó {1}.', '"I knew if I survived the start, the fight would be mine," {1} explained.', '"Sabia que se aguentasse o começo, a luta seria minha", explicou {1}.'),
  ('{1}, eufórico: «Me daban por perdedor. Aquí estoy».', '{1}, euphoric: "They had me as the loser. Here I am."', '{1}, eufórico: "Me davam como perdedor. Aqui estou".'),
  ('{1} tuvo palabras para {0}: «Es duro de verdad. Me ha hecho sufrir».', '{1} had words for {0}: "He\'s really tough. He made me suffer."', '{1} teve palavras para {0}: "Ele é duro de verdade. Me fez sofrer".'),
  ('«Estudiamos cada pelea suya. Hoy ha salido todo», dijo {1}.', '"We studied every fight of his. Everything worked today," said {1}.', '"Estudamos cada luta dele. Hoje deu tudo certo", disse {1}.'))

# ── CRÓNICA: AMBIENTE Y LO QUE VIENE ───────────────────────────────────────
# {0}: tú; {1}: la promotora.
b('cronica.ambiente',
  ('Las gradas respondieron a cada intercambio y despidieron a los dos con una ovación.', 'The stands responded to every exchange and sent both off with an ovation.', 'A arquibancada reagiu a cada troca e despediu os dois com uma ovação.'),
  ('Fue la pelea más comentada de la noche en las redes de la promotora.', 'It was the most talked-about fight of the night on the promotion\'s socials.', 'Foi a luta mais comentada da noite nas redes da promotora.'),
  ('En la primera fila, su gimnasio entero con camisetas iguales no dejó de cantar.', 'In the front row, his whole gym in matching shirts never stopped chanting.', 'Na primeira fila, a academia inteira com camisetas iguais não parou de cantar.'),
  ('El árbitro tuvo una noche tranquila hasta el final, cuando la pelea se rompió.', 'The referee had a quiet night until the end, when the fight broke open.', 'O árbitro teve uma noite tranquila até o fim, quando a luta se abriu.'),
  ('La retransmisión repitió el momento clave una y otra vez durante el resto del evento.', 'The broadcast replayed the key moment again and again for the rest of the event.', 'A transmissão repetiu o momento-chave várias vezes durante o resto do evento.'),
  ('Ambos se abrazaron al acabar, como suele pasar cuando los dos lo han dado todo.', 'They embraced at the end, as tends to happen when both have given everything.', 'Os dois se abraçaram no fim, como costuma acontecer quando ambos deram tudo.'))
b('cronica.futuro.gana',
  ('El siguiente paso, según su entorno, es escalar en el ranking cuanto antes.', 'The next step, according to his camp, is to climb the rankings as soon as possible.', 'O próximo passo, segundo seu entorno, é subir no ranking o quanto antes.'),
  ('En {1} ya toman nota: nombres así llenan carteles.', 'At {1} they\'re already taking note: names like this fill cards.', 'Na {1} já tomam nota: nomes assim enchem eventos.'),
  ('Su equipo no quiere correr: primero descanso, después ya se verá.', 'His team doesn\'t want to rush: first rest, then we\'ll see.', 'Sua equipe não quer correr: primeiro descanso, depois se vê.'),
  ('Con esta actuación, {0} entra de lleno en la conversación de su peso.', 'With this performance, {0} enters the conversation in his division.', 'Com esta atuação, {0} entra de vez na conversa da categoria.'),
  ('La pregunta ya no es si {0} puede competir arriba, sino cuándo.', 'The question is no longer whether {0} can compete at the top, but when.', 'A pergunta já não é se {0} pode competir no topo, mas quando.'))
b('cronica.futuro.pierde',
  ('Toca volver al gimnasio, revisar lo que falló y elegir bien la próxima pelea.', 'Time to go back to the gym, review what went wrong and choose the next fight carefully.', 'Hora de voltar para a academia, revisar o que falhou e escolher bem a próxima luta.'),
  ('En su entorno hablan de descansar unas semanas antes de pensar en la vuelta.', 'His camp talks of resting a few weeks before thinking about a return.', 'No seu entorno falam em descansar umas semanas antes de pensar na volta.'),
  ('Una derrota no define una carrera, pero sí obliga a hacerse preguntas.', 'One loss doesn\'t define a career, but it does force some questions.', 'Uma derrota não define uma carreira, mas obriga a fazer perguntas.'),
  ('La reacción de {0} en su próxima pelea dirá mucho de su futuro en {1}.', '{0}\'s reaction in his next fight will say a lot about his future in {1}.', 'A reação de {0} na próxima luta dirá muito sobre seu futuro na {1}.'))

# ── REACCIONES DE OTROS MEDIOS ─────────────────────────────────────────────
# {0}: tú; {1}: tu récord.
b('reac.local.gana',
  ('Orgullo en casa: {0} sigue haciendo crecer su nombre.', 'Pride at home: {0} keeps growing his name.', 'Orgulho em casa: {0} continua fazendo crescer seu nome.'),
  ('El barrio entero salió a la calle. {0} es de los nuestros.', 'The whole neighbourhood took to the streets. {0} is one of ours.', 'O bairro inteiro saiu às ruas. {0} é dos nossos.'),
  ('Lo dijimos desde su primera pelea: {0} iba a llegar lejos.', 'We said it from his first fight: {0} was going places.', 'Dissemos desde a primeira luta: {0} iria longe.'),
  ('Otra noche grande para el deporte de la ciudad gracias a {0}.', 'Another big night for the city\'s sport thanks to {0}.', 'Mais uma grande noite para o esporte da cidade graças a {0}.'))
b('reac.critico.final',
  ('Gran final, pero el rival que tenía delante no era de los que miden de verdad.', 'Great finish, but the opponent in front of him wasn\'t a real measuring stick.', 'Grande finalização, mas o rival à frente não era dos que medem de verdade.'),
  ('Espectacular, sí. Ahora queremos verle contra alguien del top cinco.', 'Spectacular, sure. Now we want to see him against someone in the top five.', 'Espetacular, sim. Agora queremos vê-lo contra alguém do top cinco.'),
  ('Final brillante que tapa un primer asalto con demasiadas dudas.', 'A brilliant finish that covers up a first round with too many doubts.', 'Finalização brilhante que esconde um primeiro round com dúvidas demais.'))
b('reac.critico.dec',
  ('Gana, sí, pero sin brillo. Contra los de arriba eso no bastará.', 'He wins, yes, but without shine. Against the top guys that won\'t be enough.', 'Vence, sim, mas sem brilho. Contra os de cima isso não vai bastar.'),
  ('Victoria de oficio. Al público le dejó frío.', 'A workmanlike win. It left the crowd cold.', 'Vitória burocrática. Deixou o público frio.'),
  ('Las tarjetas le dieron la razón, pero la pelea pedía más riesgo.', 'The cards went his way, but the fight called for more risk.', 'As papeletas deram razão a ele, mas a luta pedia mais risco.'))
b('reac.critico.pierde',
  ('Se vio lo que algunos llevábamos tiempo diciendo: le falta un plan B.', 'We saw what some of us have been saying for a while: he lacks a plan B.', 'Ficou claro o que alguns dizíamos há tempo: falta um plano B.'),
  ('Lo subieron demasiado rápido. Hoy se ha notado.', 'They moved him up too fast. Today it showed.', 'O subiram rápido demais. Hoje ficou evidente.'),
  ('Derrota que obliga a replantear el campamento entero.', 'A loss that forces a rethink of the whole camp.', 'Derrota que obriga a repensar o camp inteiro.'))
b('reac.local.pierde',
  ('Un tropiezo no borra lo hecho. {0} volverá.', 'One stumble doesn\'t erase what he\'s done. {0} will be back.', 'Um tropeço não apaga o que foi feito. {0} vai voltar.'),
  ('Hoy toca estar a su lado más que nunca. Ánimo, {0}.', 'Today we stand with him more than ever. Chin up, {0}.', 'Hoje é dia de estar ao lado dele mais do que nunca. Força, {0}.'),
  ('Perder ante un rival así no es ninguna vergüenza.', 'Losing to an opponent like that is no shame.', 'Perder para um rival assim não é nenhuma vergonha.'))
b('reac.inter',
  ('Desde fuera ya miran a {0}: es uno de los nombres a seguir en su peso.', 'From abroad they\'re watching {0}: one of the names to follow in his division.', 'De fora já olham para {0}: é um dos nomes a seguir na categoria.'),
  ('{0} se ha ganado un sitio en nuestro radar internacional.', '{0} has earned a spot on our international radar.', '{0} ganhou um lugar no nosso radar internacional.'),
  ('Un nombre que empieza a sonar fuera de sus fronteras: {0}.', 'A name starting to make noise beyond its borders: {0}.', 'Um nome que começa a soar fora das fronteiras: {0}.'))
b('reac.empate',
  ('Un empate que no sirve a nadie. Hacía falta más riesgo por los dos lados.', 'A draw that helps nobody. Both sides needed to take more risks.', 'Um empate que não serve a ninguém. Faltou risco dos dois lados.'),
  ('Tarjetas discutibles para una pelea igualadísima.', 'Debatable scorecards for a razor-close fight.', 'Papeletas discutíveis para uma luta igualíssima.'))
b('reac.datos',
  ('Récord actual de {0}: {1}.', '{0}\'s current record: {1}.', 'Cartel atual de {0}: {1}.'),
  ('Con este resultado, {0} queda en {1}.', 'With this result, {0} stands at {1}.', 'Com este resultado, {0} fica em {1}.'))

# ── PREVIA ─────────────────────────────────────────────────────────────────
# {0}: tú; {1}: el rival; {2}: la promotora.
b('previa.titular',
  ('{0} contra {1}, oficial en {2}', '{0} vs {1}, official in {2}', '{0} contra {1}, oficial na {2}'),
  ('{0} ya tiene rival: {1}', '{0} has an opponent: {1}', '{0} já tem rival: {1}'),
  ('Así llega {0} a su pelea contra {1}', 'How {0} arrives at his fight with {1}', 'Assim chega {0} para a luta contra {1}'),
  ('{2} cierra el duelo entre {0} y {1}', '{2} confirms the clash between {0} and {1}', '{2} fecha o duelo entre {0} e {1}'),
  ('Cuenta atrás para {0} y {1}', 'Countdown for {0} and {1}', 'Contagem regressiva para {0} e {1}'),
  ('{0} y {1}, frente a frente', '{0} and {1}, face to face', '{0} e {1}, frente a frente'),
  ('Prueba de fuego para {0}: enfrente, {1}', 'Acid test for {0}: across the cage, {1}', 'Prova de fogo para {0}: do outro lado, {1}'),
  ('{1} se cruza en el camino de {0}', '{1} crosses {0}\'s path', '{1} cruza o caminho de {0}'))
b('previa.titular.titulo',
  ('{0} y {1}, cara a cara por el título de {2}', '{0} and {1}, face to face for the {2} title', '{0} e {1}, cara a cara pelo título da {2}'),
  ('Hay pelea por el cinturón: {0} contra {1}', 'There\'s a belt fight: {0} vs {1}', 'Tem luta pelo cinturão: {0} contra {1}'),
  ('El título de {2}, en juego entre {0} y {1}', 'The {2} title on the line between {0} and {1}', 'O título da {2} em jogo entre {0} e {1}'),
  ('{0} tendrá su oportunidad: {1} y el cinturón le esperan', '{0} gets his shot: {1} and the belt await', '{0} terá sua chance: {1} e o cinturão o esperam'))
b('previa.cita',
  ('«Llego en la mejor forma de mi vida», asegura {0}.', '"I\'m arriving in the best shape of my life," {0} says.', '"Chego na melhor forma da minha vida", garante {0}.'),
  ('«Respeto a {1}, pero esta pelea es mía», avisa {0}.', '"I respect {1}, but this fight is mine," {0} warns.', '"Respeito {1}, mas esta luta é minha", avisa {0}.'),
  ('«He visto todas sus peleas. Sé lo que viene», dice {0}.', '"I\'ve watched all his fights. I know what\'s coming," says {0}.', '"Vi todas as lutas dele. Sei o que vem", diz {0}.'),
  ('«No pienso en nada más que en esta noche», repite {0}.', '"I\'m not thinking about anything but this night," {0} repeats.', '"Não penso em nada além desta noite", repete {0}.'),
  ('«El campamento ha sido el más duro que he hecho», cuenta {0}.', '"This camp has been the toughest I\'ve done," {0} says.', '"O camp foi o mais duro que já fiz", conta {0}.'),
  ('«Que no parpadeen», es todo lo que dice {0}.', '"Don\'t blink," is all {0} will say.', '"Não pisquem", é tudo o que diz {0}.'),
  ('«Me han dado por perdedor otras veces. Me encanta», ríe {0}.', '"They\'ve written me off before. I love it," {0} laughs.', '"Já me deram como perdedor outras vezes. Adoro", ri {0}.'))
b('previa.cita.rival',
  ('Enfrente, {1} tampoco se esconde: «Vengo a ganar, no a participar».', 'Across the cage, {1} isn\'t hiding either: "I\'m coming to win, not to take part."', 'Do outro lado, {1} também não se esconde: "Venho para vencer, não para participar".'),
  ('{1}, más comedido: «Será una pelea dura para los dos».', '{1}, more measured: "It\'ll be a tough fight for both of us."', '{1}, mais contido: "Vai ser uma luta dura para os dois".'),
  ('{1} lanza el primer dardo: «Ya veremos cuánto le dura el discurso».', '{1} throws the first dart: "We\'ll see how long his talk lasts."', '{1} lança a primeira provocação: "Vamos ver quanto dura o discurso".'),
  ('{1} no quiere hablar demasiado: «Hablaré en la jaula».', '{1} doesn\'t want to say much: "I\'ll talk in the cage."', '{1} não quer falar muito: "Vou falar no cage".'))
b('previa.claves.veterano',
  ('La experiencia está del lado de {1}, con muchas más peleas como profesional.', 'Experience is on {1}\'s side, with many more professional fights.', 'A experiência está do lado de {1}, com muito mais lutas profissionais.'),
  ('{1} ha visto de todo en la jaula; {0} todavía está escribiendo su historia.', '{1} has seen it all in the cage; {0} is still writing his story.', '{1} já viu de tudo no cage; {0} ainda está escrevendo sua história.'))
b('previa.claves.novato',
  ('{0} llega con más rodaje: es su rival quien tendrá que demostrar que está a este nivel.', '{0} arrives with more mileage: it\'s his opponent who must prove he belongs at this level.', '{0} chega com mais rodagem: é o rival quem precisa provar que está neste nível.'),
  ('El recorrido de {0} es mayor, y eso en las grandes noches suele pesar.', '{0} has the longer résumé, and that tends to matter on big nights.', 'A trajetória de {0} é maior, e isso nas grandes noites costuma pesar.'))
b('previa.claves.igual',
  ('Sobre el papel, una pelea muy pareja: récords parecidos y estilos que chocan.', 'On paper, a very even fight: similar records and clashing styles.', 'No papel, uma luta muito equilibrada: cartéis parecidos e estilos que se chocam.'),
  ('Pocas diferencias en los números. Se decidirá en los detalles.', 'Few differences in the numbers. It\'ll come down to details.', 'Poucas diferenças nos números. Vai se decidir nos detalhes.'))
b('previa.cierre',
  ('Las entradas saldrán a la venta en los próximos días.', 'Tickets will go on sale in the coming days.', 'Os ingressos começam a ser vendidos nos próximos dias.'),
  ('Ya hay entradas a la venta y la promotora espera un buen ambiente.', 'Tickets are already on sale and the promotion expects a good atmosphere.', 'Já há ingressos à venda e a promotora espera um bom ambiente.'),
  ('Quedan semanas de campamento, pesaje y cara a cara por delante.', 'Weeks of camp, the weigh-in and the face-off still lie ahead.', 'Ainda faltam semanas de camp, pesagem e encarada.'),
  ('Una de las peleas a seguir del próximo evento.', 'One of the fights to watch on the next event.', 'Uma das lutas a acompanhar no próximo evento.'))

# ── FICHAJE ────────────────────────────────────────────────────────────────
# {0}: tú; {1}: la promotora.
b('fichaje.titular.ufa',
  ('{0} firma con la {1}: el sueño se cumple', '{0} signs with {1}: the dream comes true', '{0} assina com a {1}: o sonho se realiza'),
  ('{0}, nuevo peleador de la {1}', '{0}, the newest {1} fighter', '{0}, novo lutador da {1}'),
  ('Del barrio a la {1}: {0} llega a lo más alto', 'From the neighbourhood to {1}: {0} reaches the top', 'Do bairro para a {1}: {0} chega ao topo'),
  ('La {1} se fija en {0}', '{1} sets its sights on {0}', 'A {1} coloca os olhos em {0}'))
b('fichaje.titular',
  ('{0} firma por {1}', '{0} signs with {1}', '{0} assina com a {1}'),
  ('Oficial: {0}, nuevo fichaje de {1}', 'Official: {0}, {1}\'s new signing', 'Oficial: {0}, novo reforço da {1}'),
  ('{1} incorpora a {0}', '{1} adds {0}', '{1} contrata {0}'),
  ('{0} cambia de casa: ahora pelea en {1}', '{0} changes home: now fighting in {1}', '{0} muda de casa: agora luta na {1}'),
  ('Movimiento en el mercado: {0} se va a {1}', 'Market move: {0} goes to {1}', 'Movimento no mercado: {0} vai para a {1}'))
b('fichaje.cita',
  ('«Es el paso que estaba esperando», dijo {0} tras firmar.', '"It\'s the step I\'d been waiting for," said {0} after signing.', '"É o passo que eu estava esperando", disse {0} após assinar.'),
  ('«Vengo a ser campeón, no a hacer número», avisó {0}.', '"I\'m coming to be champion, not to make up the numbers," {0} warned.', '"Venho para ser campeão, não para fazer número", avisou {0}.'),
  ('«Gracias a todos los que me trajeron hasta aquí», escribió {0} en sus redes.', '"Thanks to everyone who got me here," {0} wrote on social media.', '"Obrigado a todos que me trouxeram até aqui", escreveu {0} nas redes.'),
  ('«Quiero pelear pronto. Estoy listo», insistió {0}.', '"I want to fight soon. I\'m ready," {0} insisted.', '"Quero lutar logo. Estou pronto", insistiu {0}.'))

# Vuelve a una promotora en la que ya estuvo.
b('fichaje.titular.vuelve',
  ('{0} vuelve a {1}', '{0} returns to {1}', '{0} volta para a {1}'),
  ('Oficial: {0} regresa a {1}', 'Official: {0} is back with {1}', 'Oficial: {0} está de volta à {1}'),
  ('{1} recupera a {0}', '{1} brings {0} back', '{1} traz {0} de volta'),
  ('{0} y {1}, segunda parte', '{0} and {1}, part two', '{0} e {1}, segunda parte'))
b('fichaje.titular.campeon',
  ('{0} vuelve a {1} a por el cinturón que dejó', '{0} returns to {1} for the belt he left behind', '{0} volta para a {1} atrás do cinturão que deixou'),
  ('El campeón que nadie destronó: {0} regresa a {1}', 'The champion nobody dethroned: {0} returns to {1}', 'O campeão que ninguém destronou: {0} volta para a {1}'),
  ('{1} tiene de vuelta a {0}, y el campeón lo sabe', '{1} has {0} back, and the champion knows it', '{1} tem {0} de volta, e o campeão sabe'))
b('fichaje.cita.vuelve',
  ('«Nunca me fui del todo», dijo {0} tras firmar.', '"I never really left," said {0} after signing.', '"Nunca fui embora de verdade", disse {0} após assinar.'),
  ('«Sé cómo se entra en este sitio y sé cómo se sale», avisó {0}.', '"I know how you get into this place and I know how you leave it," {0} warned.', '"Sei como se entra neste lugar e sei como se sai", avisou {0}.'),
  ('«Dejé algo a medias aquí», escribió {0} en sus redes.', '"I left something unfinished here," {0} wrote on social media.', '"Deixei algo pela metade aqui", escreveu {0} nas redes.'))
b('fichaje.cita.baja',
  ('«No vengo a descansar», dijo {0} tras firmar.', '"I\'m not here to rest," said {0} after signing.', '"Não venho para descansar", disse {0} após assinar.'),
  ('«Quiero pelear, y aquí se pelea», insistió {0}.', '"I want to fight, and here you fight," {0} insisted.', '"Quero lutar, e aqui se luta", insistiu {0}.'),
  ('«Que nadie crea que esto es un paseo», avisó {0}.', '"Nobody should think this is a stroll," {0} warned.', '"Que ninguém pense que isto é um passeio", avisou {0}.'))

# ── BREVES ─────────────────────────────────────────────────────────────────
# Las breves llegan como una frase del juego; se les pone antetítulo,
# entradilla y un párrafo según de qué hablan.
CATEGORIAS = ['lesion', 'retirada', 'fichaje', 'titulo', 'rivalidad', 'sancion', 'negocio', 'torneo',
              'peso', 'sorpresa', 'resultado', 'entrenador', 'general']
b('breve.ante.lesion', ('PARTE MÉDICO', 'MEDICAL UPDATE', 'BOLETIM MÉDICO'), ('LESIÓN', 'INJURY', 'LESÃO'), ('CONTRATIEMPO', 'SETBACK', 'CONTRATEMPO'))
b('breve.ante.retirada', ('ADIÓS', 'FAREWELL', 'ADEUS'), ('RETIRADA', 'RETIREMENT', 'APOSENTADORIA'), ('FIN DE UNA CARRERA', 'END OF A CAREER', 'FIM DE UMA CARREIRA'))
b('breve.ante.fichaje', ('OFICIAL', 'OFFICIAL', 'OFICIAL'), ('MERCADO', 'MARKET', 'MERCADO'), ('FICHAJE', 'SIGNING', 'CONTRATAÇÃO'))
b('breve.ante.titulo', ('TÍTULO', 'TITLE', 'TÍTULO'), ('CINTURÓN', 'BELT', 'CINTURÃO'), ('CAMPEONATO', 'CHAMPIONSHIP', 'CAMPEONATO'))
b('breve.ante.rivalidad', ('POLÉMICA', 'CONTROVERSY', 'POLÊMICA'), ('RIVALIDAD', 'RIVALRY', 'RIVALIDADE'), ('TENSIÓN', 'TENSION', 'TENSÃO'))
b('breve.ante.sancion', ('COMISIÓN', 'COMMISSION', 'COMISSÃO'), ('SANCIÓN', 'SANCTION', 'SANÇÃO'), ('EXPEDIENTE', 'CASE FILE', 'EXPEDIENTE'))
b('breve.ante.negocio', ('NEGOCIOS', 'BUSINESS', 'NEGÓCIOS'), ('EMPRESA', 'COMPANY', 'EMPRESA'), ('FUERA DE LA JAULA', 'OUTSIDE THE CAGE', 'FORA DO CAGE'))
b('breve.ante.torneo', ('TORNEO', 'TOURNAMENT', 'TORNEIO'), ('ELIMINATORIA', 'KNOCKOUT ROUND', 'ELIMINATÓRIA'))
b('breve.ante.peso', ('BÁSCULA', 'SCALES', 'BALANÇA'), ('CATEGORÍAS', 'DIVISIONS', 'CATEGORIAS'), ('PESAJE', 'WEIGH-IN', 'PESAGEM'))
b('breve.ante.sorpresa', ('SORPRESA', 'UPSET', 'ZEBRA'), ('CAMPANADA', 'SHOCK', 'SURPRESA'))
b('breve.ante.resultado', ('RESULTADOS', 'RESULTS', 'RESULTADOS'), ('LA NOCHE', 'FIGHT NIGHT', 'A NOITE'), ('EN LA JAULA', 'IN THE CAGE', 'NO CAGE'))
b('breve.ante.entrenador', ('GIMNASIOS', 'GYMS', 'ACADEMIAS'), ('ESQUINAS', 'CORNERS', 'CÓRNERES'))
b('breve.ante.general', ('ÚLTIMA HORA', 'BREAKING', 'ÚLTIMA HORA'), ('ACTUALIDAD', 'NEWS', 'ATUALIDADE'), ('EN BREVE', 'IN BRIEF', 'EM BREVE'), ('AL MINUTO', 'LIVE', 'AO MINUTO'))
b('breve.cuerpo.lesion',
  ('Los plazos de recuperación dependerán de la evolución en las próximas semanas.', 'Recovery times will depend on how things evolve over the coming weeks.', 'Os prazos de recuperação vão depender da evolução nas próximas semanas.'),
  ('En el entorno del peleador piden calma: lo primero es volver sano.', 'The fighter\'s camp is calling for calm: the priority is coming back healthy.', 'No entorno do lutador pedem calma: o primeiro é voltar saudável.'),
  ('Las lesiones en campamento son uno de los grandes enemigos de este deporte.', 'Camp injuries are one of this sport\'s great enemies.', 'As lesões no camp são um dos grandes inimigos deste esporte.'),
  ('Habrá que esperar a las pruebas para conocer el alcance real.', 'We\'ll have to wait for tests to know the real extent.', 'Será preciso esperar os exames para saber o alcance real.'))
b('breve.cuerpo.retirada',
  ('Se va una de esas carreras que dejan huella en el vestuario y en la grada.', 'One of those careers that leaves a mark in the locker room and the stands comes to an end.', 'Vai embora uma dessas carreiras que deixam marca no vestiário e na arquibancada.'),
  ('Compañeros y rivales le han despedido con mensajes de respeto.', 'Teammates and rivals have sent him off with messages of respect.', 'Companheiros e rivais o despediram com mensagens de respeito.'),
  ('Ahora toca descubrir qué hará fuera de la jaula.', 'Now we\'ll find out what he does outside the cage.', 'Agora é descobrir o que fará fora do cage.'))
b('breve.cuerpo.fichaje',
  ('El movimiento confirma el interés de las promotoras por reforzar sus carteles.', 'The move confirms the promotions\' interest in strengthening their cards.', 'O movimento confirma o interesse das promotoras em reforçar seus eventos.'),
  ('Ahora llega lo difícil: demostrar en la jaula que el fichaje tenía sentido.', 'Now comes the hard part: proving in the cage that the signing made sense.', 'Agora vem o difícil: provar na jaula que a contratação fazia sentido.'),
  ('Los detalles del contrato no han trascendido más allá del número de peleas.', 'Contract details haven\'t emerged beyond the number of fights.', 'Os detalhes do contrato não vieram a público além do número de lutas.'))
b('breve.cuerpo.titulo',
  ('Los cinturones marcan las carreras, y este reescribe la clasificación del peso.', 'Belts define careers, and this one rewrites the division\'s rankings.', 'Os cinturões marcam as carreiras, e este reescreve o ranking da categoria.'),
  ('Los aspirantes ya miran el calendario: el que tiene el título es el que todos quieren.', 'Contenders are already eyeing the calendar: the man with the title is the one everyone wants.', 'Os desafiantes já olham o calendário: quem tem o título é quem todos querem.'),
  ('Una noche que entra directa en el libro de récords de la promotora.', 'A night that goes straight into the promotion\'s record book.', 'Uma noite que entra direto no livro de recordes da promotora.'))
b('breve.cuerpo.rivalidad',
  ('La promotora no esconde que estas historias venden: la pelea se mira con lupa.', 'The promotion doesn\'t hide that these stories sell: the fight is under the microscope.', 'A promotora não esconde que essas histórias vendem: a luta é vista com lupa.'),
  ('Las redes llevan horas echando humo con las imágenes.', 'Social media has been on fire with the footage for hours.', 'As redes estão pegando fogo com as imagens há horas.'),
  ('La comisión vigilará de cerca lo que pase hasta el día de la pelea.', 'The commission will keep a close eye on things until fight day.', 'A comissão vai vigiar de perto o que acontecer até o dia da luta.'))
b('breve.cuerpo.sancion',
  ('La comisión atlética aplica sus normas sin excepciones.', 'The athletic commission applies its rules without exception.', 'A comissão atlética aplica suas normas sem exceções.'),
  ('El peleador podrá recurrir, aunque los precedentes no invitan al optimismo.', 'The fighter can appeal, although precedent doesn\'t invite optimism.', 'O lutador poderá recorrer, embora os precedentes não animem.'),
  ('La salud de los peleadores es lo primero, insisten desde el organismo.', 'Fighters\' health comes first, the body insists.', 'A saúde dos lutadores vem em primeiro lugar, insiste o órgão.'))
b('breve.cuerpo.negocio',
  ('Fuera de la jaula, los peleadores buscan cada vez más asegurar su futuro.', 'Outside the cage, fighters increasingly look to secure their future.', 'Fora do cage, os lutadores buscam cada vez mais garantir o futuro.'),
  ('Un movimiento que muestra la otra cara del deporte: la de los números.', 'A move that shows the other side of the sport: the numbers.', 'Um movimento que mostra o outro lado do esporte: o dos números.'),
  ('El tiempo dirá si el fichaje sale bien.', 'Time will tell if the signing works out.', 'O tempo dirá se a contratação dá certo.'))
b('breve.cuerpo.torneo',
  ('El formato no perdona: una derrota y a casa.', 'The format is unforgiving: one loss and you\'re out.', 'O formato não perdoa: uma derrota e para casa.'),
  ('El cuadro se va aclarando y el premio final está cada vez más cerca.', 'The bracket is taking shape and the final prize is getting closer.', 'A chave vai se definindo e o prêmio final está cada vez mais perto.'))
b('breve.cuerpo.peso',
  ('La báscula también pelea, y a veces gana.', 'The scale fights too, and sometimes it wins.', 'A balança também luta, e às vezes vence.'),
  ('Cambiar de categoría es empezar de cero en muchos sentidos.', 'Changing divisions means starting from scratch in many ways.', 'Mudar de categoria é começar do zero em muitos sentidos.'),
  ('Los nutricionistas ganan peso en los campamentos modernos por algo.', 'There\'s a reason nutritionists carry weight in modern camps.', 'Os nutricionistas ganham peso nos camps modernos por algum motivo.'))
b('breve.cuerpo.sorpresa',
  ('Los pronósticos lo daban por hecho. La jaula dijo otra cosa.', 'The predictions had it as a done deal. The cage said otherwise.', 'Os palpites davam como certo. A jaula disse outra coisa.'),
  ('Por eso se pelea: en este deporte no hay nada escrito.', 'That\'s why they fight: nothing is written in this sport.', 'Por isso se luta: neste esporte não há nada escrito.'))
b('breve.cuerpo.resultado',
  ('Un resultado que mueve el ranking de la categoría.', 'A result that shakes up the division\'s rankings.', 'Um resultado que mexe no ranking da categoria.'),
  ('La noche dejó varias actuaciones para el recuerdo.', 'The night produced several memorable performances.', 'A noite deixou várias atuações para a memória.'),
  ('Los jueces y el árbitro tuvieron trabajo hasta el último combate.', 'Judges and referee were busy right up to the last fight.', 'Juízes e árbitro tiveram trabalho até a última luta.'))
b('breve.cuerpo.entrenador',
  ('Detrás de cada peleador hay una esquina que también compite.', 'Behind every fighter there\'s a corner that competes too.', 'Por trás de cada lutador há um córner que também compete.'),
  ('Los gimnasios se juegan su nombre en cada cartel.', 'Gyms put their name on the line on every card.', 'As academias colocam seu nome em jogo em cada evento.'))
b('breve.cuerpo.general',
  ('Seguiremos informando.', 'We\'ll keep you updated.', 'Seguiremos informando.'),
  ('Una noticia que no ha pasado desapercibida en el mundillo.', 'News that hasn\'t gone unnoticed in the fight world.', 'Uma notícia que não passou despercebida no meio.'),
  ('El tema ya circula por los foros y las redes.', 'The story is already doing the rounds on forums and social media.', 'O assunto já circula pelos fóruns e pelas redes.'))

# Las breves de otro deporte (Variador.claveEn): nada de jaulas.
b('breve.ante.negocio@otro', ('NEGOCIOS', 'BUSINESS', 'NEGÓCIOS'), ('EMPRESA', 'COMPANY', 'EMPRESA'), ('PATROCINIOS', 'SPONSORSHIP', 'PATROCÍNIOS'))
b('breve.ante.resultado@otro', ('RESULTADOS', 'RESULTS', 'RESULTADOS'), ('LA NOCHE', 'FIGHT NIGHT', 'A NOITE'))
b('breve.ante.resultado@velada', ('RESULTADOS', 'RESULTS', 'RESULTADOS'), ('LA NOCHE', 'FIGHT NIGHT', 'A NOITE'), ('BAJO LOS FOCOS', 'UNDER THE LIGHTS', 'SOB OS HOLOFOTES'))
b('breve.ante.resultado@torneo', ('RESULTADOS', 'RESULTS', 'RESULTADOS'), ('EL CAMPEONATO', 'THE CHAMPIONSHIP', 'O CAMPEONATO'))
b('breve.ante.titulo@torneo', ('PODIO', 'PODIUM', 'PÓDIO'), ('CAMPEONATO', 'CHAMPIONSHIP', 'CAMPEONATO'))
b('breve.ante.torneo@torneo', ('CAMPEONATO', 'CHAMPIONSHIP', 'CAMPEONATO'), ('INSCRITOS', 'ENTRIES', 'INSCRITOS'))
b('breve.cuerpo.lesion@otro',
  ('Los plazos de recuperación dependerán de la evolución en las próximas semanas.', 'Recovery times will depend on how things evolve over the coming weeks.', 'Os prazos de recuperação vão depender da evolução nas próximas semanas.'),
  ('En su entorno piden calma: lo primero es volver sano.', 'His camp is calling for calm: the priority is coming back healthy.', 'No seu entorno pedem calma: o primeiro é voltar saudável.'),
  ('Habrá que esperar a las pruebas para conocer el alcance real.', 'We\'ll have to wait for tests to know the real extent.', 'Será preciso esperar os exames para saber o alcance real.'))
b('breve.cuerpo.retirada@otro',
  ('Se va una de esas carreras que dejan huella en el vestuario y en la grada.', 'One of those careers that leaves a mark in the locker room and the stands comes to an end.', 'Vai embora uma dessas carreiras que deixam marca no vestiário e na arquibancada.'),
  ('Compañeros y rivales le han despedido con mensajes de respeto.', 'Teammates and rivals have sent him off with messages of respect.', 'Companheiros e rivais o despediram com mensagens de respeito.'),
  ('Ahora toca descubrir qué hará cuando no haya que competir.', 'Now we\'ll find out what he does when there\'s nothing left to compete for.', 'Agora é descobrir o que fará quando não houver que competir.'))
b('breve.cuerpo.fichaje@otro',
  ('Ahora llega lo difícil: demostrar que el acuerdo tenía sentido.', 'Now comes the hard part: proving the deal made sense.', 'Agora vem o difícil: provar que o acordo fazia sentido.'),
  ('Las cifras del acuerdo no han trascendido.', 'The figures of the deal haven\'t emerged.', 'Os valores do acordo não vieram a público.'))
b('breve.cuerpo.titulo@torneo',
  ('Las medallas marcan las carreras, y esta se va a recordar.', 'Medals define careers, and this one will be remembered.', 'As medalhas marcam as carreiras, e esta vai ser lembrada.'),
  ('En su categoría ya saben a quién hay que ganar.', 'In his division they already know who they have to beat.', 'Na categoria já sabem de quem é preciso ganhar.'))
b('breve.cuerpo.sancion@otro',
  ('Las normas se aplican sin excepciones.', 'The rules are applied without exception.', 'As normas são aplicadas sem exceções.'),
  ('Podrá recurrir, aunque los precedentes no invitan al optimismo.', 'He can appeal, although precedent doesn\'t invite optimism.', 'Poderá recorrer, embora os precedentes não animem.'),
  ('La salud de quien compite es lo primero, insisten desde el organismo.', 'The health of competitors comes first, the body insists.', 'A saúde de quem compete vem em primeiro lugar, insiste o órgão.'))
b('breve.cuerpo.negocio@otro',
  ('De esto no se vive siempre, y cada vez más buscan asegurar el futuro.', 'You can\'t live off this forever, and more and more look to secure their future.', 'Disto não se vive para sempre, e cada vez mais buscam garantir o futuro.'),
  ('Un movimiento que muestra la otra cara del deporte: la de los números.', 'A move that shows the other side of the sport: the numbers.', 'Um movimento que mostra o outro lado do esporte: o dos números.'))
b('breve.cuerpo.torneo@torneo',
  ('Un campeonato es un día entero: hay que llegar, pesar y volver a empezar en cada ronda.', 'A championship is a whole day: turn up, weigh in and start again every round.', 'Um campeonato é um dia inteiro: chegar, pesar e recomeçar a cada rodada.'),
  ('El cuadro se conocerá en el sorteo.', 'The bracket will be known at the draw.', 'A chave será conhecida no sorteio.'))
b('breve.cuerpo.sorpresa@otro',
  ('Los pronósticos lo daban por hecho. Se equivocaban.', 'The predictions had it as a done deal. They were wrong.', 'Os palpites davam como certo. Estavam errados.'),
  ('Por eso se compite: en este deporte no hay nada escrito.', 'That\'s why they compete: nothing is written in this sport.', 'Por isso se compete: neste esporte não há nada escrito.'))
b('breve.cuerpo.resultado@torneo',
  ('Un resultado que mueve el ranking de la categoría.', 'A result that shakes up the division\'s rankings.', 'Um resultado que mexe no ranking da categoria.'),
  ('El pabellón se quedó hasta el último combate.', 'The arena stayed until the very last bout.', 'O ginásio ficou até o último combate.'))
b('breve.cuerpo.entrenador@otro',
  ('Detrás de cada uno hay un equipo que también compite.', 'Behind each of them there\'s a team that competes too.', 'Por trás de cada um há uma equipe que também compete.'))
b('breve.cuerpo.general@otro',
  ('Seguiremos informando.', 'We\'ll keep you updated.', 'Seguiremos informando.'),
  ('El tema ya circula por los foros y las redes.', 'The story is already doing the rounds on forums and social media.', 'O assunto já circula pelos fóruns e pelas redes.'))
b('breve.cuerpo.casa',
  ('Un buen día también es noticia.', 'A good day is news too.', 'Um bom dia também é notícia.'),
  ('Las felicitaciones llevan horas llegando.', 'The congratulations have been arriving for hours.', 'As felicitações chegam há horas.'))
b('breve.ante.casa', ('FUERA DE FOCO', 'OFF CAMERA', 'FORA DE FOCO'), ('EN CASA', 'AT HOME', 'EM CASA'))

# ── EXCLUSIVA (lo que dices al periodista) ─────────────────────────────────
# {0}: tú.
b('exclusiva.titulo',
  ('{0}, a Gonzalo Campos: «Voy a por el cinturón»', '{0} to Gonzalo Campos: "I\'m going for the belt"', '{0} a Gonzalo Campos: "Vou atrás do cinturão"'),
  ('{0} apunta al campeón en una exclusiva', '{0} targets the champion in an exclusive', '{0} mira o campeão numa exclusiva'))
b('exclusiva.calma',
  ('{0}, tras la pelea: «Primero, descansar»', '{0} after the fight: "First, rest"', '{0}, depois da luta: "Primeiro, descansar"'),
  ('{0} agradece el trabajo de su equipo en una exclusiva', '{0} thanks his team in an exclusive', '{0} agradece o trabalho da equipe numa exclusiva'))

# ── LO QUE QUEDAS POR EL MÓVIL Y SALE EN PRENSA ────────────────────────────
# {0}: tú.
b('cita.calma',
  ('{0}, sin prisas: «Cada pelea, a su tiempo»', '{0}, in no hurry: "Every fight in its own time"', '{0}, sem pressa: "Cada luta no seu tempo"'),
  ('{0} repasa su momento con calma en una entrevista', '{0} calmly goes over where he stands in an interview', '{0} fala com calma do seu momento numa entrevista'))
b('cita.fuerte',
  ('{0} no se calla nada: «No hay nadie en mi peso que me asuste»', '{0} holds nothing back: "Nobody at my weight scares me"', '{0} não se cala: "Ninguém no meu peso me assusta"'),
  ('Las declaraciones de {0} que ya están dando vueltas', 'The {0} quotes that are already going around', 'As declarações de {0} que já estão rodando'))
b('cita.personal',
  ('{0} cuenta lo que no se ve: madrugones, dudas y familia', '{0} shares what nobody sees: early mornings, doubts and family', '{0} conta o que não se vê: madrugadas, dúvidas e família'),
  ('El lado de {0} que pocos conocían', 'The side of {0} few people knew', 'O lado de {0} que poucos conheciam'))
b('cita.colegio',
  ('{0} llena un salón de actos para hablar de disciplina', '{0} packs a school hall to talk about discipline', '{0} lota um auditório para falar de disciplina'))
b('cita.bronca',
  ('{0} se encara con un aficionado a la puerta del gimnasio', '{0} squares up to a fan outside the gym', '{0} encara um torcedor na porta da academia'))

ROTULOS = [
    ('Llegan con {0} y {1} como profesionales.', 'They arrive at {0} and {1} as professionals.', 'Chegam com {0} e {1} como profissionais.'),
    ('{0} tiene {1} años menos que su rival: juventud contra oficio.', '{0} is {1} years younger than his opponent: youth against craft.', '{0} tem {1} anos a menos que o rival: juventude contra experiência.'),
    ('{0} es {1} años más joven: la experiencia tendrá que pesar.', '{0} is {1} years younger: experience will have to tell.', '{0} é {1} anos mais jovem: a experiência terá que pesar.'),
    ('Portada', 'Front page', 'Capa'),
    ('Viral', 'Trending', 'Viral'),
    ('decisión', 'decision', 'decisão'),
    ('KO técnico', 'TKO', 'nocaute técnico'),
    ('Hace {0} días', '{0} days ago', 'Há {0} dias'),
    ('Tu carrera', 'Your career', 'Sua carreira'),
    ('El mundo', 'The world', 'O mundo'),
    ('min de lectura', 'min read', 'min de leitura'),
    ('Más noticias', 'More news', 'Mais notícias'),
    ('Lo último', 'Latest', 'O mais recente'),
    ('Exclusiva', 'Exclusive', 'Exclusiva'),
    ('Crónica', 'Report', 'Crônica'),
    ('Previa', 'Preview', 'Prévia'),
    ('Fichaje', 'Signing', 'Contratação'),
    ('Breve', 'Brief', 'Nota'),
    ('Por', 'By', 'Por'),
    ('Sin noticias todavía', 'No news yet', 'Nenhuma notícia ainda'),
    ('Cuando pelees, firmes o pase algo en el mundo, saldrá aquí.', 'When you fight, sign or something happens in the world, it will show up here.', 'Quando você lutar, assinar ou algo acontecer no mundo, vai aparecer aqui.'),
    ('Tu reputación en prensa', 'Your press reputation', 'Sua reputação na imprensa'),
]
