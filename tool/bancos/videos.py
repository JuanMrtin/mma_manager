# Banco de la app Tubo (los vídeos del móvil): títulos, textos de miniatura,
# descripciones, comentarios, lo que publica MMARC en las redes y sus columnas
# en la prensa. Cada frase en español, inglés y portugués; `generar.py` saca
# `lib/videos_banco.dart`.
#
# Aviso del jugador (diciembre de 2026): "una app como YouTube, con creadores
# que suben vídeos con títulos típicos, como «X ya es el GOAT»; también
# análisis, previas, polémicas, rankings y reacciones a peleas del mundo".
# Solo se cuenta lo que ha pasado en la partida: los huecos son nombres,
# promotoras y pesos de verdad del mundo del juego.
#
# MMARC es un youtuber real que ha dado permiso para salir con su nombre (el
# único nombre real del juego). Sus títulos imitan su estilo (listas con
# mayúsculas, historia de la promotora grande), no copian los suyos.

B = {}


def b(clave, *frases):
    B[clave] = list(frases)


# ── SOBRE TI ────────────────────────────────────────────────────────────────
# {0}: tú; {1}: el rival; {2}: la promotora (siglas).
b('v.tuyo.ko',
  ('{0} DURMIÓ a {1} | Reacción', '{0} PUT {1} TO SLEEP | Reaction', '{0} APAGOU {1} | Reação'),
  ('El KO de {0} a {1} explicado golpe a golpe', '{0}\'s KO of {1} explained punch by punch', 'O nocaute de {0} em {1} explicado golpe a golpe'),
  ('{1} no vio venir esto... {0} es otra cosa', '{1} didn\'t see this coming... {0} is something else', '{1} não viu isso chegando... {0} é outra coisa'),
  ('Así noqueó {0} a {1} (análisis completo)', 'How {0} knocked out {1} (full breakdown)', 'Assim {0} nocauteou {1} (análise completa)'),
  ('¿El KO del año? {0} contra {1}', 'KO of the year? {0} vs {1}', 'O nocaute do ano? {0} contra {1}'),
  ('{0} acaba de mandar un mensaje a toda la {2}', '{0} just sent a message to the whole {2}', '{0} acaba de mandar um recado para toda a {2}'),
  ('REACCIONANDO al KO de {0}', 'REACTING to {0}\'s KO', 'REAGINDO ao nocaute de {0}'),
  ('Lo que nadie vio del KO de {0}', 'What nobody saw in {0}\'s KO', 'O que ninguém viu no nocaute de {0}'),
  ('{0} apaga a {1} y la {2} ya toma nota', '{0} switches off {1} and the {2} takes note', '{0} apaga {1} e a {2} já anota'),
  ('Ese golpe de {0} no es normal', 'That shot from {0} is not normal', 'Esse golpe de {0} não é normal'))
b('v.tuyo.sub',
  ('{0} sometió a {1} y nadie habla de ello', '{0} submitted {1} and nobody\'s talking about it', '{0} finalizou {1} e ninguém fala disso'),
  ('La llave de {0} a {1}, a cámara lenta', '{0}\'s submission of {1}, in slow motion', 'A finalização de {0} em {1}, em câmera lenta'),
  ('¿Es {0} el grappler más peligroso de la {2}?', 'Is {0} the most dangerous grappler in the {2}?', '{0} é o grappler mais perigoso da {2}?'),
  ('{1} tuvo que rendirse: así lo cazó {0}', '{1} had to tap: this is how {0} caught him', '{1} teve que desistir: assim {0} o pegou'),
  ('Lección de jiu-jitsu de {0} contra {1}', 'A jiu-jitsu lesson from {0} against {1}', 'Aula de jiu-jitsu de {0} contra {1}'),
  ('REACCIÓN: {0} finaliza a {1}', 'REACTION: {0} finishes {1}', 'REAÇÃO: {0} finaliza {1}'),
  ('{0} encuentra el cuello de {1} | Análisis', '{0} finds {1}\'s neck | Breakdown', '{0} encontra o pescoço de {1} | Análise'),
  ('Del derribo a la llave: el plan perfecto de {0}', 'From takedown to tap: {0}\'s perfect game plan', 'Da queda à finalização: o plano perfeito de {0}'))
b('v.tuyo.dec',
  ('{0} gana a {1} a los puntos: ¿fue justo?', '{0} beats {1} on points: was it fair?', '{0} vence {1} nos pontos: foi justo?'),
  ('Así ganó {0} a {1} asalto a asalto', 'How {0} beat {1} round by round', 'Assim {0} venceu {1} round a round'),
  ('{0} vs {1}: análisis tras la decisión', '{0} vs {1}: breakdown after the decision', '{0} x {1}: análise depois da decisão'),
  ('¿Aburrido o inteligente? La victoria de {0}', 'Boring or smart? {0}\'s win', 'Chato ou inteligente? A vitória de {0}'),
  ('{0} supera a {1} sin brillar: lo que tiene que mejorar', '{0} gets past {1} without shining: what needs fixing', '{0} supera {1} sem brilhar: o que precisa melhorar'),
  ('Mis tarjetas de {0} contra {1}', 'My scorecards for {0} vs {1}', 'Minhas papeletas de {0} contra {1}'),
  ('{0} controla a {1} de principio a fin', '{0} controls {1} from start to finish', '{0} controla {1} do início ao fim'))
b('v.tuyo.polemica',
  ('¿ROBO? {0} gana a {1} y la gente explota', 'ROBBERY? {0} beats {1} and people explode', 'ROUBO? {0} vence {1} e o povo explode'),
  ('Los jueces la vuelven a liar: {0} contra {1}', 'The judges mess it up again: {0} vs {1}', 'Os juízes erram de novo: {0} contra {1}'),
  ('Puntué {0} contra {1} asalto a asalto y esto salió', 'I scored {0} vs {1} round by round and this is what I got', 'Pontuei {0} contra {1} round a round e deu isso'),
  ('¿Merecía ganar {1}? Lo analizamos', 'Did {1} deserve the win? We break it down', '{1} merecia vencer? Analisamos'),
  ('La decisión de {0} contra {1} es una vergüenza', 'The {0} vs {1} decision is a disgrace', 'A decisão de {0} contra {1} é uma vergonha'),
  ('Revancha YA: {0} contra {1} 2', 'Rematch NOW: {0} vs {1} 2', 'Revanche JÁ: {0} contra {1} 2'))
b('v.tuyo.pierde',
  ('¿Se acabó el hype de {0}?', 'Is the {0} hype over?', 'Acabou o hype de {0}?'),
  ('Lo que le pasó a {0} contra {1}', 'What happened to {0} against {1}', 'O que aconteceu com {0} contra {1}'),
  ('{1} desnudó a {0}: el análisis', '{1} exposed {0}: the breakdown', '{1} expôs {0}: a análise'),
  ('{0} tiene un problema y {1} lo encontró', '{0} has a problem and {1} found it', '{0} tem um problema e {1} o encontrou'),
  ('¿Y ahora qué para {0}?', 'What now for {0}?', 'E agora, {0}?'),
  ('{0} cae ante {1} | Reacción', '{0} falls to {1} | Reaction', '{0} cai diante de {1} | Reação'),
  ('El error que le costó la pelea a {0}', 'The mistake that cost {0} the fight', 'O erro que custou a luta a {0}'),
  ('{1} sorprende a {0} en la {2}', '{1} shocks {0} in the {2}', '{1} surpreende {0} na {2}'))
b('v.tuyo.titulo',
  ('{0} ES CAMPEÓN de la {2} | Reacción', '{0} IS THE {2} CHAMPION | Reaction', '{0} É CAMPEÃO da {2} | Reação'),
  ('NUEVO REY: {0} destrona a {1}', 'NEW KING: {0} dethrones {1}', 'NOVO REI: {0} destrona {1}'),
  ('Cómo {0} le quitó el cinturón a {1}', 'How {0} took the belt from {1}', 'Como {0} tirou o cinturão de {1}'),
  ('{0}, campeón: la historia que nadie te ha contado', '{0}, champion: the story nobody told you', '{0}, campeão: a história que ninguém te contou'),
  ('{0} acaba de cambiar la {2} para siempre', '{0} just changed the {2} forever', '{0} acaba de mudar a {2} para sempre'),
  ('De nadie a campeón: el camino de {0}', 'From nobody to champion: {0}\'s road', 'De ninguém a campeão: o caminho de {0}'),
  ('Lloré con el título de {0} (reacción)', 'I cried at {0}\'s title win (reaction)', 'Chorei com o título de {0} (reação)'))
b('v.tuyo.defensa',
  ('{0} lo vuelve a hacer: defensa ante {1}', '{0} does it again: title defense against {1}', '{0} faz de novo: defesa contra {1}'),
  ('¿Hay alguien en la {2} capaz de ganar a {0}?', 'Is there anyone in the {2} who can beat {0}?', 'Existe alguém na {2} capaz de vencer {0}?'),
  ('{0} sigue siendo el rey | Reacción', '{0} is still the king | Reaction', '{0} continua sendo o rei | Reação'),
  ('{1} lo intentó, pero {0} juega en otra liga', '{1} tried, but {0} is in another league', '{1} tentou, mas {0} joga em outro nível'),
  ('Quién puede quitarle el cinturón a {0}', 'Who can take the belt from {0}', 'Quem pode tirar o cinturão de {0}'),
  ('{0} defiende y ya piensa en el siguiente', '{0} defends and is already thinking about the next one', '{0} defende e já pensa no próximo'))
b('v.tuyo.pierde_titulo',
  ('{0} PIERDE EL CINTURÓN | Reacción', '{0} LOSES THE BELT | Reaction', '{0} PERDE O CINTURÃO | Reação'),
  ('El final del reinado de {0}', 'The end of {0}\'s reign', 'O fim do reinado de {0}'),
  ('{1} destrona a {0}: lo que pasó de verdad', '{1} dethrones {0}: what really happened', '{1} destrona {0}: o que aconteceu de verdade'),
  ('¿Revancha inmediata? {0} contra {1} 2', 'Immediate rematch? {0} vs {1} 2', 'Revanche imediata? {0} contra {1} 2'),
  ('{0} ya no es campeón y esto es lo que viene', '{0} is no longer champion and this is what\'s next', '{0} não é mais campeão e isso é o que vem'))
# {0}: tú; {1}: tu promotora (siglas).
b('v.tuyo.goat',
  ('{0} ya es el GOAT', '{0} is already the GOAT', '{0} já é o GOAT'),
  ('¿Es {0} el mejor de la historia de la {1}?', 'Is {0} the best in {1} history?', '{0} é o melhor da história da {1}?'),
  ('Nadie habla de lo que está haciendo {0}', 'Nobody is talking about what {0} is doing', 'Ninguém fala do que {0} está fazendo'),
  ('{0} está en otro nivel y te lo demuestro', '{0} is on another level and I\'ll prove it', '{0} está em outro nível e eu provo'),
  ('Por qué {0} es el mejor libra por libra', 'Why {0} is the best pound for pound', 'Por que {0} é o melhor peso por peso'),
  ('{0}: el debate del GOAT se ha terminado', '{0}: the GOAT debate is over', '{0}: o debate do GOAT acabou'),
  ('Comparando a {0} con las leyendas', 'Comparing {0} with the legends', 'Comparando {0} com as lendas'),
  ('Los números de {0} no son normales', '{0}\'s numbers are not normal', 'Os números de {0} não são normais'),
  ('{0} está escribiendo la historia de la {1}', '{0} is writing {1} history', '{0} está escrevendo a história da {1}'))
b('v.tuyo.estrella',
  ('{0} va a ser campeón de la {1}', '{0} is going to be {1} champion', '{0} vai ser campeão da {1}'),
  ('El próximo gran nombre de la {1}: {0}', 'The next big name in the {1}: {0}', 'O próximo grande nome da {1}: {0}'),
  ('Por qué {0} es el aspirante más peligroso', 'Why {0} is the most dangerous contender', 'Por que {0} é o desafiante mais perigoso'),
  ('Todo lo que tienes que saber de {0}', 'Everything you need to know about {0}', 'Tudo o que você precisa saber sobre {0}'),
  ('{0} no para de ganar: ¿hasta dónde llega?', '{0} keeps winning: how far can he go?', '{0} não para de ganhar: até onde vai?'),
  ('Ojo con {0}: el campeón de la {1} debería preocuparse', 'Watch out for {0}: the {1} champion should be worried', 'Cuidado com {0}: o campeão da {1} deveria se preocupar'))
# {0}: tú; {1}: tu promotora; {2}: la promotora grande.
b('v.tuyo.prospecto',
  ('El prospecto que nadie conoce: {0}', 'The prospect nobody knows: {0}', 'O prospecto que ninguém conhece: {0}'),
  ('¿Llegará {0} a la {2}? Lo analizo', 'Will {0} make it to the {2}? I break it down', '{0} vai chegar à {2}? Eu analiso'),
  ('Ojo con este chaval de la {1}: {0}', 'Keep an eye on this kid from the {1}: {0}', 'Fique de olho nesse garoto da {1}: {0}'),
  ('{0}: así pelea la nueva promesa', '{0}: this is how the new hope fights', '{0}: assim luta a nova promessa'),
  ('He encontrado al próximo campeón en la {1}', 'I found the next champion in the {1}', 'Encontrei o próximo campeão na {1}'),
  ('Antes de que sea famoso: {0}', 'Before he gets famous: {0}', 'Antes de ficar famoso: {0}'))
b('v.tuyo.crisis',
  ('¿Se acabó {0}?', 'Is {0} finished?', 'Acabou para {0}?'),
  ('{0} necesita cambiar algo YA', '{0} needs to change something NOW', '{0} precisa mudar algo JÁ'),
  ('Lo que le está pasando a {0}', 'What is happening to {0}', 'O que está acontecendo com {0}'),
  ('{0} ya no es el mismo: los números lo dicen', '{0} is not the same anymore: the numbers say so', '{0} já não é o mesmo: os números dizem'),
  ('¿Debería {0} cambiar de gimnasio?', 'Should {0} change gyms?', '{0} deveria trocar de academia?'))
# {0}: tú; {1}: la promotora que te ficha.
b('v.tuyo.fichaje',
  ('{0} FIRMA con la {1} | Reacción', '{0} SIGNS with the {1} | Reaction', '{0} ASSINA com a {1} | Reação'),
  ('¿Está {0} preparado para la {1}?', 'Is {0} ready for the {1}?', '{0} está pronto para a {1}?'),
  ('{0} llega a la {1}: quién debería ser su primer rival', '{0} joins the {1}: who should be his first opponent', '{0} chega à {1}: quem deveria ser o primeiro rival'),
  ('Bienvenido a la {1}, {0}', 'Welcome to the {1}, {0}', 'Bem-vindo à {1}, {0}'),
  ('El fichaje de {0} por la {1}, analizado', '{0}\'s signing with the {1}, analysed', 'A contratação de {0} pela {1}, analisada'))
# Vuelve a una promotora en la que ya estuvo.
b('v.tuyo.vuelta',
  ('{0} VUELVE a la {1} | Reacción', '{0} RETURNS to the {1} | Reaction', '{0} VOLTA para a {1} | Reação'),
  ('El regreso de {0} a la {1}: ¿qué ha cambiado?', '{0}\'s return to the {1}: what has changed?', 'A volta de {0} à {1}: o que mudou?'),
  ('{0} está de vuelta en la {1}: con quién le pondría yo', '{0} is back in the {1}: who I would match him with', '{0} está de volta à {1}: com quem eu o colocaria'),
  ('¿Es {0} el mismo que se fue de la {1}?', 'Is {0} the same man who left the {1}?', '{0} é o mesmo que saiu da {1}?'))
b('m.vuelta', ('VUELVE', 'HE\'S BACK', 'VOLTOU'), ('DE VUELTA', 'BACK AGAIN', 'DE VOLTA'))
b('d.vuelta',
  ('{0} vuelve a la {1}. Repasamos cómo se fue, qué ha hecho desde entonces y qué se va a encontrar.',
   '{0} returns to the {1}. We go over how he left, what he has done since and what he will find.',
   '{0} volta para a {1}. Repassamos como saiu, o que fez desde então e o que vai encontrar.'))
# {0}: tú; {1}: tu rival; {2}: la promotora.
b('v.tuyo.previa',
  ('{0} contra {1}: PREDICCIÓN', '{0} vs {1}: PREDICTION', '{0} contra {1}: PALPITE'),
  ('Por qué {1} puede ganar a {0}', 'Why {1} can beat {0}', 'Por que {1} pode vencer {0}'),
  ('{0} contra {1} | Previa y pronóstico', '{0} vs {1} | Preview and prediction', '{0} contra {1} | Prévia e palpite'),
  ('La clave de {0} contra {1}', 'The key for {0} against {1}', 'A chave de {0} contra {1}'),
  ('¿Trampa para {0}? {1} es más peligroso de lo que parece', 'A trap for {0}? {1} is more dangerous than he looks', 'Armadilha para {0}? {1} é mais perigoso do que parece'),
  ('{0} contra {1}: así lo veo yo', '{0} vs {1}: how I see it', '{0} contra {1}: assim eu vejo'))

# ── EL MUNDO ────────────────────────────────────────────────────────────────
# {0}: el nuevo campeón; {1}: el que lo era; {2}: la promotora.
b('v.mundo.titulo_nuevo',
  ('{0} NUEVO CAMPEÓN de la {2} | Reacción', '{0} NEW {2} CHAMPION | Reaction', '{0} NOVO CAMPEÃO da {2} | Reação'),
  ('{1} PIERDE el cinturón ante {0}', '{1} LOSES the belt to {0}', '{1} PERDE o cinturão para {0}'),
  ('Nadie lo vio venir: {0} destrona a {1}', 'Nobody saw it coming: {0} dethrones {1}', 'Ninguém viu chegar: {0} destrona {1}'),
  ('Cómo ganó {0} a {1} (análisis)', 'How {0} beat {1} (breakdown)', 'Como {0} venceu {1} (análise)'),
  ('Se acabó la era de {1}', 'The {1} era is over', 'Acabou a era de {1}'),
  ('{0} contra {1}: la pelea explicada', '{0} vs {1}: the fight explained', '{0} contra {1}: a luta explicada'),
  ('La {2} tiene nuevo rey: {0}', 'The {2} has a new king: {0}', 'A {2} tem novo rei: {0}'))
# {0}: el campeón; {1}: el aspirante; {2}: la promotora.
b('v.mundo.titulo_defensa',
  ('{0} retiene ante {1}: análisis', '{0} retains against {1}: breakdown', '{0} mantém contra {1}: análise'),
  ('{0} sigue siendo campeón | Reacción', '{0} is still champion | Reaction', '{0} continua campeão | Reação'),
  ('{1} lo intentó todo contra {0}', '{1} tried everything against {0}', '{1} tentou de tudo contra {0}'),
  ('¿Quién para a {0}? Los aspirantes de la {2}', 'Who stops {0}? The {2} contenders', 'Quem para {0}? Os desafiantes da {2}'),
  ('{0} contra {1}: lo que no viste', '{0} vs {1}: what you didn\'t see', '{0} contra {1}: o que você não viu'),
  ('Otra defensa de {0}: ¿el mejor campeón de la {2}?', 'Another {0} defense: the best {2} champion?', 'Mais uma defesa de {0}: o melhor campeão da {2}?'))
# {0}: el ganador; {1}: el perdedor; {2}: la promotora.
b('v.mundo.ko',
  ('{0} NOQUEA a {1} | Reacción', '{0} KNOCKS OUT {1} | Reaction', '{0} NOCAUTEIA {1} | Reação'),
  ('El KO de {0} que está rompiendo internet', 'The {0} KO that is breaking the internet', 'O nocaute de {0} que está quebrando a internet'),
  ('{1} no se levantó: {0} es una bestia', '{1} didn\'t get up: {0} is a beast', '{1} não levantou: {0} é uma fera'),
  ('Analizando el KO de {0} a {1}', 'Breaking down {0}\'s KO of {1}', 'Analisando o nocaute de {0} em {1}'),
  ('{0} apaga a {1} en la {2}', '{0} switches off {1} in the {2}', '{0} apaga {1} na {2}'))
b('v.mundo.sub',
  ('{0} somete a {1}: la llave explicada', '{0} submits {1}: the submission explained', '{0} finaliza {1}: a finalização explicada'),
  ('Jiu-jitsu de élite: {0} contra {1}', 'Elite jiu-jitsu: {0} vs {1}', 'Jiu-jitsu de elite: {0} contra {1}'),
  ('{1} se rinde ante {0} | Reacción', '{1} taps to {0} | Reaction', '{1} desiste diante de {0} | Reação'),
  ('{0} caza a {1} en el suelo', '{0} hunts {1} down on the mat', '{0} caça {1} no chão'))
b('v.mundo.dec',
  ('{0} contra {1}: ¿quién ganó de verdad?', '{0} vs {1}: who really won?', '{0} contra {1}: quem venceu de verdade?'),
  ('Mis tarjetas: {0} contra {1}', 'My scorecards: {0} vs {1}', 'Minhas papeletas: {0} contra {1}'),
  ('{0} gana a {1}, pero no convence', '{0} beats {1}, but doesn\'t convince', '{0} vence {1}, mas não convence'),
  ('{0} contra {1}: guerra de quince minutos', '{0} vs {1}: a fifteen-minute war', '{0} contra {1}: guerra de quinze minutos'))
b('v.mundo.sorpresa',
  ('LA SORPRESA DEL AÑO: {0} gana a {1}', 'THE UPSET OF THE YEAR: {0} beats {1}', 'A ZEBRA DO ANO: {0} vence {1}'),
  ('{1} perdió contra {0} y nadie lo entiende', '{1} lost to {0} and nobody gets it', '{1} perdeu para {0} e ninguém entende'),
  ('{0} rompe todos los pronósticos ante {1}', '{0} defies every prediction against {1}', '{0} quebra todos os palpites contra {1}'),
  ('Por qué perdió {1} contra {0}', 'Why {1} lost to {0}', 'Por que {1} perdeu para {0}'),
  ('¿QUÉ HA PASADO? {0} contra {1}', 'WHAT JUST HAPPENED? {0} vs {1}', 'O QUE ACONTECEU? {0} contra {1}'))
# {0}: el campeón; {1}: el aspirante; {2}: la promotora.
b('v.mundo.previa',
  ('{0} contra {1}: ¿la próxima gran pelea de la {2}?', '{0} vs {1}: the next big fight in the {2}?', '{0} contra {1}: a próxima grande luta da {2}?'),
  ('¿Puede {1} destronar a {0}?', 'Can {1} dethrone {0}?', '{1} pode destronar {0}?'),
  ('¿Merece {1} pelear por el título?', 'Does {1} deserve a title shot?', '{1} merece lutar pelo título?'),
  ('Así le ganaría {1} a {0}', 'This is how {1} would beat {0}', 'Assim {1} venceria {0}'),
  ('{0} contra {1}: mi predicción', '{0} vs {1}: my prediction', '{0} contra {1}: meu palpite'))
# {0}: el campeón; {1}: la promotora.
b('v.mundo.campeon',
  ('Por qué nadie le gana a {0}', 'Why nobody can beat {0}', 'Por que ninguém vence {0}'),
  ('{0}: el campeón más infravalorado de la {1}', '{0}: the most underrated champion in the {1}', '{0}: o campeão mais subestimado da {1}'),
  ('¿Es {0} el mejor campeón de la historia de la {1}?', 'Is {0} the best champion in {1} history?', '{0} é o melhor campeão da história da {1}?'),
  ('El estilo de {0}, explicado', '{0}\'s style, explained', 'O estilo de {0}, explicado'),
  ('Cómo ganarle a {0} (si es que se puede)', 'How to beat {0} (if it can be done)', 'Como vencer {0} (se é que dá)'))
# ── LOS DE SIEMPRE ──────────────────────────────────────────────────────────
# Todos con los mismos huecos, para que salgan títulos distintos cada mes:
# {0}: la promotora; {1}: un número (5, 7, 10...); {2} y {3}: dos nombres del
# mundo de este mes; {4}: el mes ("marzo"); {5}: el peso ("peso ligero").
b('v.ranking',
  ('Ranking de la {0} en {4}: ¿quién sube?', '{0} rankings in {4}: who\'s rising?', 'Ranking da {0} em {4}: quem sobe?'),
  ('Mi TOP {1} del {5} de la {0}', 'My TOP {1} at {5} in the {0}', 'Meu TOP {1} do {5} da {0}'),
  ('El ranking de la {0} está MAL (y lo arreglo)', 'The {0} rankings are WRONG (and I fix them)', 'O ranking da {0} está ERRADO (e eu arrumo)'),
  ('Los {1} mejores del {5} ahora mismo', 'The top {1} at {5} right now', 'Os {1} melhores do {5} agora'),
  ('Quién sube y quién baja en la {0} este {4}', 'Who\'s up and who\'s down in the {0} this {4}', 'Quem sobe e quem desce na {0} neste {4}'),
  ('Libra por libra en {4}: mi top {1} actualizado', 'Pound for pound in {4}: my updated top {1}', 'Peso por peso em {4}: meu top {1} atualizado'),
  ('¿Es {2} el número uno del {5}? El ranking a debate', 'Is {2} number one at {5}? The rankings debate', '{2} é o número um do {5}? O ranking em debate'),
  ('{2} por encima de {3}: mi ranking de la {0}', '{2} above {3}: my {0} rankings', '{2} acima de {3}: meu ranking da {0}'),
  ('Ranking del {5} tras lo de {2}', '{5} rankings after the {2} fight', 'Ranking do {5} depois do que {2} fez'))
b('v.lista',
  ('Los {1} KOs más brutales de la {0}', 'The {1} most brutal KOs in the {0}', 'Os {1} nocautes mais brutais da {0}'),
  ('Las {1} peleas más locas del año', 'The {1} craziest fights of the year', 'As {1} lutas mais loucas do ano'),
  ('{1} campeones que ya nadie recuerda', '{1} champions nobody remembers anymore', '{1} campeões que ninguém lembra mais'),
  ('Las {1} sumisiones más raras de la {0}', 'The {1} weirdest submissions in the {0}', 'As {1} finalizações mais raras da {0}'),
  ('Los {1} peores cortes de peso de la historia', 'The {1} worst weight cuts in history', 'Os {1} piores cortes de peso da história'),
  ('{1} peleadores que se retiraron demasiado tarde', '{1} fighters who retired too late', '{1} lutadores que se aposentaram tarde demais'),
  ('Las {1} mayores sorpresas de la {0}', 'The {1} biggest upsets in the {0}', 'As {1} maiores zebras da {0}'),
  ('Los {1} mejores pegadores de la {0} ahora mismo', 'The {1} best strikers in the {0} right now', 'Os {1} melhores trocadores da {0} agora'),
  ('{1} rivalidades que acabaron en amistad', '{1} rivalries that ended in friendship', '{1} rivalidades que viraram amizade'),
  ('Las {1} entradas al octógono más épicas', 'The {1} most epic octagon walkouts', 'As {1} entradas no octógono mais épicas'),
  ('Los {1} mejores momentos de {2}', 'The {1} best moments of {2}', 'Os {1} melhores momentos de {2}'),
  ('{1} cosas que no sabías de {2}', '{1} things you didn\'t know about {2}', '{1} coisas que você não sabia sobre {2}'),
  ('Todos los rivales de {2}, del peor al mejor', 'Every {2} opponent, worst to best', 'Todos os rivais de {2}, do pior ao melhor'),
  ('Las {1} peleas que tienen que pasar en {4}', 'The {1} fights that have to happen in {4}', 'As {1} lutas que precisam acontecer em {4}'),
  ('{1} prospectos del {5} que van a reventar', '{1} {5} prospects about to blow up', '{1} prospectos do {5} que vão explodir'))
b('v.historia',
  ('La historia de la {0}: de la nada a la élite', 'The story of the {0}: from nothing to the elite', 'A história da {0}: do nada à elite'),
  ('El campeón olvidado de la {0}', 'The forgotten champion of the {0}', 'O campeão esquecido da {0}'),
  ('Cómo era la {0} hace {1} años', 'What the {0} was like {1} years ago', 'Como era a {0} há {1} anos'),
  ('La pelea que cambió las MMA para siempre', 'The fight that changed MMA forever', 'A luta que mudou o MMA para sempre'),
  ('El día que un desconocido conquistó la {0}', 'The day an unknown conquered the {0}', 'O dia em que um desconhecido conquistou a {0}'),
  ('Documental: la vida después del octógono', 'Documentary: life after the octagon', 'Documentário: a vida depois do octógono'),
  ('{2}: la historia completa', '{2}: the complete story', '{2}: a história completa'),
  ('De la calle al cinturón: el camino de {2}', 'From the streets to the belt: {2}\'s road', 'Da rua ao cinturão: o caminho de {2}'),
  ('Documental: {2} contra {3}, la rivalidad', 'Documentary: {2} vs {3}, the rivalry', 'Documentário: {2} contra {3}, a rivalidade'))
b('v.tecnica',
  ('Cómo defender el derribo: {1} claves', 'How to defend the takedown: {1} keys', 'Como defender a queda: {1} chaves'),
  ('El jab que usan todos los campeones', 'The jab every champion uses', 'O jab que todos os campeões usam'),
  ('La guardia que está cambiando las MMA', 'The stance that is changing MMA', 'A guarda que está mudando o MMA'),
  ('Por qué el wrestling sigue mandando', 'Why wrestling still rules', 'Por que o wrestling ainda manda'),
  ('El arte de cortar la jaula', 'The art of cutting off the cage', 'A arte de cortar o octógono'),
  ('Patadas a la pierna: el arma silenciosa', 'Leg kicks: the silent weapon', 'Chutes na perna: a arma silenciosa'),
  ('Contragolpear como un campeón', 'Counter-striking like a champion', 'Contragolpear como um campeão'),
  ('Así se mueve {2}: la técnica explicada', 'How {2} moves: the technique explained', 'Assim se move {2}: a técnica explicada'),
  ('El truco de {2} que nadie copia', 'The {2} trick nobody copies', 'O truque de {2} que ninguém copia'),
  ('{1} errores que cometes en el sparring', '{1} mistakes you make in sparring', '{1} erros que você comete no sparring'))
b('v.noticias',
  ('Noticias de la {0}: todo lo que ha pasado esta semana', '{0} news: everything that happened this week', 'Notícias da {0}: tudo o que aconteceu nesta semana'),
  ('Resumen semanal de las MMA: {2}, {3} y más', 'MMA weekly roundup: {2}, {3} and more', 'Resumo semanal do MMA: {2}, {3} e mais'),
  ('Lo que viene en la {0} en {4}', 'What\'s coming in the {0} in {4}', 'O que vem na {0} em {4}'),
  ('Noticias MMA: peleas cerradas, lesiones y rumores', 'MMA news: fights booked, injuries and rumours', 'Notícias MMA: lutas fechadas, lesões e rumores'),
  ('La {0} ESTÁ LOCA: las noticias de la semana', 'The {0} IS CRAZY: news of the week', 'A {0} ESTÁ LOUCA: as notícias da semana'),
  ('{2} y {3}: las noticias de la {0}', '{2} and {3}: the {0} news', '{2} e {3}: as notícias da {0}'),
  ('ÚLTIMA HORA: lo de {2} y todo lo demás', 'BREAKING: the {2} story and everything else', 'URGENTE: o caso de {2} e todo o resto'),
  ('Lo que se dice de {2} esta semana', 'What people are saying about {2} this week', 'O que se diz de {2} nesta semana'),
  ('Noticias de {4}: {2} lo cambia todo', '{4} news: {2} changes everything', 'Notícias de {4}: {2} muda tudo'),
  ('Rumores de la {0}: ¿{2} contra {3}?', '{0} rumours: {2} vs {3}?', 'Rumores da {0}: {2} contra {3}?'))
b('v.directo',
  ('Reacción EN DIRECTO: noche de la {0}', 'LIVE reaction: {0} fight night', 'Reação AO VIVO: noite da {0}'),
  ('DIRECTO: comentamos la velada de la {0}', 'LIVE: we watch the {0} card together', 'AO VIVO: comentamos o evento da {0}'),
  ('Directo | La cartelera de la {0} con vosotros', 'Live | The {0} card with you', 'Ao vivo | O card da {0} com vocês'),
  ('EN DIRECTO: {2} contra {3}', 'LIVE: {2} vs {3}', 'AO VIVO: {2} contra {3}'),
  ('{2} contra {3} | Reacción en directo', '{2} vs {3} | Live reaction', '{2} contra {3} | Reação ao vivo'),
  ('Velada de {4} en directo: {2}, {3} y toda la cartelera', '{4} fight night live: {2}, {3} and the whole card', 'Evento de {4} ao vivo: {2}, {3} e o card inteiro'))

# ── MMARC ───────────────────────────────────────────────────────────────────
# Los mismos huecos que los de siempre.
b('v.mmarc.lista',
  ('Las {1} Peores Decisiones de los Jueces en la {0}', 'The {1} Worst Judging Decisions in the {0}', 'As {1} Piores Decisões dos Juízes na {0}'),
  ('{1} Peleadores que Desaparecieron del Mapa', '{1} Fighters Who Vanished Off the Map', '{1} Lutadores que Sumiram do Mapa'),
  ('Los {1} Campeones Más Dominantes de la {0}', 'The {1} Most Dominant Champions in the {0}', 'Os {1} Campeões Mais Dominantes da {0}'),
  ('Las {1} Mejores Remontadas en la Historia de la {0}', 'The {1} Best Comebacks in {0} History', 'As {1} Melhores Viradas da História da {0}'),
  ('{1} Veces que el Trash Talk Salió MAL', '{1} Times Trash Talk Went WRONG', '{1} Vezes que o Trash Talk Deu ERRADO'),
  ('Los {1} Pesajes Más Polémicos de la {0}', 'The {1} Most Controversial Weigh-ins in the {0}', 'As {1} Pesagens Mais Polêmicas da {0}'),
  ('Las {1} Rivalidades Más Calientes de la {0}', 'The {1} Hottest Rivalries in the {0}', 'As {1} Rivalidades Mais Quentes da {0}'),
  ('{1} Celebraciones que Salieron FATAL', '{1} Celebrations That Went TERRIBLY', '{1} Comemorações que Deram MUITO Errado'),
  ('Los {1} KOs Más Rápidos de la Historia de la {0}', 'The {1} Fastest KOs in {0} History', 'Os {1} Nocautes Mais Rápidos da História da {0}'),
  ('Las {1} Mayores Sorpresas en la Historia de la {0}', 'The {1} Biggest Upsets in {0} History', 'As {1} Maiores Zebras da História da {0}'),
  ('{1} Errores de Novato en la Élite', '{1} Rookie Mistakes at the Elite Level', '{1} Erros de Novato na Elite'),
  ('Los {1} Peleadores Más Infravalorados de la {0}', 'The {1} Most Underrated Fighters in the {0}', 'Os {1} Lutadores Mais Subestimados da {0}'),
  ('Las {1} Peores Entradas al Octógono', 'The {1} Worst Octagon Walkouts', 'As {1} Piores Entradas no Octógono'),
  ('Clasificando a TODOS los Campeones de la {0}', 'Ranking EVERY {0} Champion', 'Classificando TODOS os Campeões da {0}'),
  ('Los {1} Combates Más Injustos que He Visto', 'The {1} Most Unfair Fights I\'ve Ever Seen', 'As {1} Lutas Mais Injustas que Já Vi'),
  ('{1} Peleas que la {0} Nunca Debió Hacer', '{1} Fights the {0} Should Never Have Made', '{1} Lutas que a {0} Nunca Deveria Ter Feito'),
  ('Los {1} Momentos Más Locos de {2}', 'The {1} Craziest Moments of {2}', 'Os {1} Momentos Mais Loucos de {2}'),
  ('¿Por Qué Nadie Puede Ganar a {2}?', 'Why Can\'t Anyone Beat {2}?', 'Por Que Ninguém Consegue Vencer {2}?'),
  ('Lo Que {2} No Quiere que Sepas', 'What {2} Doesn\'t Want You to Know', 'O Que {2} Não Quer que Você Saiba'),
  ('{2} contra {3}: la Pelea que la {0} Nos Debe', '{2} vs {3}: the Fight the {0} Owes Us', '{2} contra {3}: a Luta que a {0} Nos Deve'),
  ('Clasificando las {1} Peleas de {4} en la {0}', 'Ranking the {1} Fights of {4} in the {0}', 'Classificando as {1} Lutas de {4} na {0}'),
  ('Los {1} Mejores KOs de {4}', 'The {1} Best KOs of {4}', 'Os {1} Melhores Nocautes de {4}'))
# {0}: el ganador; {1}: el perdedor; {2}: la promotora.
b('v.mmarc.pelea',
  ('¿QUÉ ESTABA PENSANDO {1}?', 'WHAT WAS {1} THINKING?', 'O QUE {1} ESTAVA PENSANDO?'),
  ('{0} contra {1}: Lo que Nadie te Ha Contado', '{0} vs {1}: What Nobody Told You', '{0} contra {1}: O que Ninguém te Contou'),
  ('{0} lo HIZO: análisis de su pelea con {1}', '{0} DID IT: breakdown of his fight with {1}', '{0} CONSEGUIU: análise da luta com {1}'),
  ('La Pelea que Cambia la {2}: {0} contra {1}', 'The Fight That Changes the {2}: {0} vs {1}', 'A Luta que Muda a {2}: {0} contra {1}'),
  ('Por qué {1} PERDIÓ contra {0}', 'Why {1} LOST to {0}', 'Por que {1} PERDEU para {0}'),
  ('{0} contra {1} | Mi Análisis Completo', '{0} vs {1} | My Full Breakdown', '{0} contra {1} | Minha Análise Completa'))
# {0}: tú; {1}: tu promotora.
b('v.mmarc.tuyo',
  ('{0}: la Historia del Peleador que Nadie Esperaba', '{0}: the Story of the Fighter Nobody Expected', '{0}: a História do Lutador que Ninguém Esperava'),
  ('Por qué {0} Va a Dominar la {1}', 'Why {0} Is Going to Dominate the {1}', 'Por que {0} Vai Dominar a {1}'),
  ('{0} es DIFERENTE (y te lo demuestro)', '{0} is DIFFERENT (and I\'ll prove it)', '{0} é DIFERENTE (e eu provo)'),
  ('Todo lo que Hay que Saber de {0}', 'Everything You Need to Know About {0}', 'Tudo o que Você Precisa Saber Sobre {0}'),
  ('¿Es {0} el Futuro de la {1}?', 'Is {0} the Future of the {1}?', '{0} é o Futuro da {1}?'),
  ('¿{0} ya es el GOAT de la {1}?', 'Is {0} already the {1} GOAT?', '{0} já é o GOAT da {1}?'))

# ── LOS CREADORES REALES ────────────────────────────────────────────────────
# Cristian (MMA Sin Límites), Diego Ortiz, Cesar Alonso, Luis Rodríguez y
# El_doberdan han dado su permiso para salir con su nombre (lib/creadores.dart).
# Sus títulos imitan cómo titulan ellos (mayúsculas en lo que importa, «MI
# OPINIÓN», «PREVIA», «ENTREVISTA», «ÚLTIMA HORA»...), sin copiar los suyos, y
# solo con nombres del mundo del juego. Nada de apuestas, política ni religión.
# Los huecos, los mismos que la clave general a la que sustituyen:
#   .pelea   {0}: el ganador; {1}: el perdedor; {2}: la promotora.
#   .previa  {0} y {1}: los dos; {2}: la promotora.
#   .fichaje {0}: quien ficha; {1}: la promotora.
#   .perfil  {0}: el peleador; {1}: su promotora; {2}: la promotora grande.
#   los de siempre (lista, ranking, historia, noticias, tecnica, directo):
#            {0}: promotora; {1}: un número; {2} y {3}: dos nombres; {4}: el mes; {5}: el peso.

# MMA Sin Límites: historias, tops, análisis y opinión; hilos en X.
b('v.sinlimites.pelea',
  ('¿Por qué PERDIÓ {1} contra {0}? | MI OPINIÓN', 'Why did {1} LOSE to {0}? | MY OPINION', 'Por que {1} PERDEU para {0}? | MINHA OPINIÃO'),
  ('¿QUÉ SIGUE PARA {0}? ¿Y {1}?', 'WHAT\'S NEXT FOR {0}? AND {1}?', 'O QUE VEM PARA {0}? E {1}?'),
  ('{0} NO ES PARA TANTO... ¿o sí? Análisis y Opinión', '{0} IS NOT THAT GOOD... or is he? Breakdown and Opinion', '{0} NÃO É TUDO ISSO... ou é? Análise e Opinião'),
  ('{0} vs {1}: Análisis y Opinión #{2}', '{0} vs {1}: Breakdown and Opinion #{2}', '{0} vs {1}: Análise e Opinião #{2}'),
  ('¿Victoria Agridulce de {0}?', 'A Bittersweet Win for {0}?', 'Vitória Agridoce de {0}?'),
  ('{1} lo tenía y lo dejó escapar | MI OPINIÓN', '{1} had it and let it slip | MY OPINION', '{1} tinha nas mãos e deixou escapar | MINHA OPINIÃO'))
b('v.sinlimites.previa',
  ('PREVIA Y PREDICCIÓN {0} vs {1}', 'PREVIEW AND PREDICTION {0} vs {1}', 'PRÉVIA E PALPITE {0} vs {1}'),
  ('{0} vs {1}: ¿quién gana? | PREVIA #{2}', '{0} vs {1}: who wins? | PREVIEW #{2}', '{0} vs {1}: quem vence? | PRÉVIA #{2}'),
  ('Todo lo que tienes que saber de {0} vs {1}', 'Everything you need to know about {0} vs {1}', 'Tudo o que você precisa saber sobre {0} vs {1}'))
b('v.sinlimites.fichaje',
  ('{0} FIRMA con la {1}: ¿estará a la altura?', '{0} SIGNS with the {1}: will he be up to it?', '{0} ASSINA com a {1}: vai estar à altura?'),
  ('¿Quién es {0}? El nuevo de la {1}', 'Who is {0}? The {1}\'s new signing', 'Quem é {0}? O novo da {1}'))
b('v.sinlimites.lista',
  ('{1} rivales de {2} antes y después de la pelea', '{1} of {2}\'s opponents before and after the fight', '{1} rivais de {2} antes e depois da luta'),
  ('Los {1} peleadores que TIENES que ver en la {0}', 'The {1} fighters you HAVE to watch in the {0}', 'Os {1} lutadores que você PRECISA ver na {0}'),
  ('TOP {1} KOs de {4} en la {0}', 'TOP {1} KOs of {4} in the {0}', 'TOP {1} nocautes de {4} na {0}'),
  ('TOP {1} peleas más esperadas del {5}', 'TOP {1} most anticipated fights at {5}', 'TOP {1} lutas mais esperadas do {5}'))
b('v.sinlimites.ranking',
  ('Mi RANKING del {5} en la {0} | ¿Estás de acuerdo?', 'My {5} RANKING in the {0} | Do you agree?', 'Meu RANKING do {5} na {0} | Concorda?'),
  ('¡GUÍA PARA ENTENDER LA {0}! (reglas, ránkings, pesos, campeones)', 'A GUIDE TO UNDERSTANDING THE {0}! (rules, rankings, weights, champions)', 'GUIA PARA ENTENDER A {0}! (regras, rankings, pesos, campeões)'))
b('v.sinlimites.historia',
  ('{2} - LA MENTALIDAD DEL ÉXITO (Su historia)', '{2} - THE WINNING MINDSET (His story)', '{2} - A MENTALIDADE DO SUCESSO (Sua história)'),
  ('La HISTORIA de {2}: de la nada a la {0}', 'The STORY of {2}: from nothing to the {0}', 'A HISTÓRIA de {2}: do nada à {0}'),
  ('¿Qué pasó con {2}? (Su historia)', 'What happened to {2}? (His story)', 'O que aconteceu com {2}? (Sua história)'))
b('v.sinlimites.directo',
  ('VELADA DE LA {0} EN DIRECTO | {2} vs {3}', '{0} FIGHT NIGHT LIVE | {2} vs {3}', 'EVENTO DA {0} AO VIVO | {2} vs {3}'),
  ('EN DIRECTO: {2} vs {3} | Comentamos toda la cartelera', 'LIVE: {2} vs {3} | We call the whole card', 'AO VIVO: {2} vs {3} | Comentamos o card inteiro'))

# Diego Ortiz, «El Matador»: previas, análisis, entrevistas, el regreso de
# alguien; «Hermanito» en X; la emoción de vivir las MMA.
b('v.diegoortiz.pelea',
  ('{0} vs {1}: ¿SORPRESA en la {2}?', '{0} vs {1}: an UPSET in the {2}?', '{0} vs {1}: ZEBRA na {2}?'),
  ('{0} KO {1}!!', '{0} KO {1}!!', '{0} KO {1}!!'),
  ('{0} tras su victoria ante {1}', '{0} after his win over {1}', '{0} depois da vitória sobre {1}'),
  ('ANÁLISIS {0} Vs {1}', 'BREAKDOWN {0} Vs {1}', 'ANÁLISE {0} Vs {1}'),
  ('{1} reflexionó sobre la derrota', '{1} reflected on the defeat', '{1} refletiu sobre a derrota'),
  ('{0} Vs {1} 2, ¿será el principio del fin...?', '{0} Vs {1} 2, the beginning of the end...?', '{0} Vs {1} 2, será o começo do fim...?'))
b('v.diegoortiz.previa',
  ('{0} Vs {1} PREDICCIÓN', '{0} Vs {1} PREDICTION', '{0} Vs {1} PALPITE'),
  ('{0} Vs {1}: El Combate por el TRONO de la {2}', '{0} Vs {1}: The Fight for the {2} THRONE', '{0} Vs {1}: A Luta pelo TRONO da {2}'),
  ('{0} Vs {1} cara a cara ¡a punto de LLEGAR a las MANOS!', '{0} Vs {1} face to face, about to COME to BLOWS!', '{0} Vs {1} cara a cara, quase PARTINDO para a BRIGA!'))
b('v.diegoortiz.fichaje',
  ('{0} llega a la {1}: ¿por qué ahora?', '{0} arrives in the {1}: why now?', '{0} chega à {1}: por que agora?'),
  ('Entrevista a {0} tras firmar con la {1}, por Diego Ortiz El Matador', 'Interview with {0} after signing with the {1}, by Diego Ortiz El Matador', 'Entrevista com {0} depois de assinar com a {1}, por Diego Ortiz El Matador'))
b('v.diegoortiz.perfil',
  ('El REGRESO de {0} ¿por qué lo hace?', 'The RETURN of {0}: why is he doing it?', 'A VOLTA de {0}: por que ele faz isso?'),
  ('{0}: así se vive la {1} desde dentro', '{0}: what the {1} is like from the inside', '{0}: assim se vive a {1} por dentro'),
  ('Entrevista a {0}, por Diego Ortiz El Matador', 'Interview with {0}, by Diego Ortiz El Matador', 'Entrevista com {0}, por Diego Ortiz El Matador'))
b('v.diegoortiz.historia',
  ('Cómo es mi VIDA con las MMA, cómo me hacen SENTIR, VIBRAR', 'What my LIFE with MMA is like, how it makes me FEEL, VIBRATE', 'Como é minha VIDA com o MMA, como me faz SENTIR, VIBRAR'),
  ('¿Lesión de {2}? Lo que sabemos', 'Is {2} injured? What we know', 'Lesão de {2}? O que sabemos'),
  ('¿Es peligroso que {2} acelere su REGRESO?', 'Is it dangerous for {2} to rush his RETURN?', 'É perigoso {2} acelerar sua VOLTA?'))

# Cesar Alonso: técnica, entrenar y pelear con peleadores, entrevistas y
# comentar peleas.
b('v.cesaralonso.pelea',
  ('COMENTANDO {0} vs {1}', 'COMMENTING {0} vs {1}', 'COMENTANDO {0} vs {1}'),
  ('Así GANÓ {0}: la TÉCNICA que nadie vio', 'How {0} WON: the TECHNIQUE nobody saw', 'Assim {0} VENCEU: a TÉCNICA que ninguém viu'),
  ('POLÉMICA en la {2}: {0} vs {1}', 'CONTROVERSY in the {2}: {0} vs {1}', 'POLÊMICA na {2}: {0} vs {1}'),
  ('Los ERRORES de {1} contra {0} (explicados en el tatami)', '{1}\'s MISTAKES against {0} (explained on the mats)', 'Os ERROS de {1} contra {0} (explicados no tatame)'))
b('v.cesaralonso.tecnica',
  ('{1} TRIÁNGULOS para FINALIZAR todas TUS PELEAS', '{1} TRIANGLES to FINISH all YOUR FIGHTS', '{1} TRIÂNGULOS para FINALIZAR todas as SUAS LUTAS'),
  ('Con estas LLAVES DE BRAZO podrás GANAR cualquier COMBATE', 'With these ARMLOCKS you can WIN any FIGHT', 'Com essas CHAVES DE BRAÇO você pode VENCER qualquer LUTA'),
  ('ENTRENAMIENTO y ENTREVISTA con {2}', 'TRAINING and INTERVIEW with {2}', 'TREINO e ENTREVISTA com {2}'),
  ('PELEO y ENTRENO con {2} (tutorial, entrevista...)', 'I FIGHT and TRAIN with {2} (tutorial, interview...)', 'LUTO e TREINO com {2} (tutorial, entrevista...)'),
  ('SPARRING (con accidente) y ENTREVISTA a {2}', 'SPARRING (with an accident) and INTERVIEW with {2}', 'SPARRING (com acidente) e ENTREVISTA com {2}'),
  ('LESIONES producidas por PALANCAS en BJJ/MMA', 'INJURIES caused by JOINT LOCKS in BJJ/MMA', 'LESÕES causadas por CHAVES no BJJ/MMA'),
  ('¿CÓMO ENTRENA un CAMPEÓN de la {0}?', 'HOW does a {0} CHAMPION TRAIN?', 'COMO TREINA um CAMPEÃO da {0}?'))
b('v.cesaralonso.lista',
  ('{1} DERRIBOS que FUNCIONAN en MMA', '{1} TAKEDOWNS that WORK in MMA', '{1} QUEDAS que FUNCIONAM no MMA'),
  ('{1} ERRORES que te hacen PERDER en el SUELO', '{1} MISTAKES that make you LOSE on the GROUND', '{1} ERROS que te fazem PERDER no CHÃO'),
  ('Las {1} mejores FINALIZACIONES de {4} en la {0}', 'The {1} best SUBMISSIONS of {4} in the {0}', 'As {1} melhores FINALIZAÇÕES de {4} na {0}'))

# Luis Rodríguez: periodista; entrevistas, la carrera de cada uno y el
# deporte nacional.
b('v.luisrodriguez.previa',
  ('ENTREVISTO a {0} ANTES DE pelear con {1} | Su FUTURO en la {2}', 'I INTERVIEW {0} BEFORE fighting {1} | His FUTURE in the {2}', 'ENTREVISTO {0} ANTES de lutar com {1} | Seu FUTURO na {2}'),
  ('{0} vs {1}: las CLAVES de la pelea #{2} #MMA', '{0} vs {1}: the KEYS to the fight #{2} #MMA', '{0} vs {1}: as CHAVES da luta #{2} #MMA'))
b('v.luisrodriguez.fichaje',
  ('{0}, RUMBO A LA ÉLITE | Su FICHAJE por la {1}', '{0}, HEADED FOR THE ELITE | His SIGNING with the {1}', '{0}, RUMO À ELITE | Sua CONTRATAÇÃO pela {1}'),
  ('ENTREVISTA a {0} | Su llegada a la {1} y los REAJUSTES CLAVE en su CARRERA', 'INTERVIEW with {0} | His arrival in the {1} and KEY ADJUSTMENTS in his CAREER', 'ENTREVISTA com {0} | Sua chegada à {1} e os AJUSTES CHAVE na CARREIRA'))
b('v.luisrodriguez.perfil',
  ('{0}, el que QUIERE CONQUISTAR la {1} | Entrevista #MMA', '{0}, the one who WANTS TO CONQUER the {1} | Interview #MMA', '{0}, quem QUER CONQUISTAR a {1} | Entrevista #MMA'),
  ('La GRAN HISTORIA de {0}: de los carteles pequeños a la {1}', 'The GREAT STORY of {0}: from small cards to the {1}', 'A GRANDE HISTÓRIA de {0}: dos eventos pequenos à {1}'),
  ('ENTREVISTA a {0} | Su presente en la {1}, su FUTURO y lo que viene', 'INTERVIEW with {0} | His present in the {1}, his FUTURE and what\'s next', 'ENTREVISTA com {0} | Seu presente na {1}, seu FUTURO e o que vem'))
b('v.luisrodriguez.historia',
  ('La GRAN HISTORIA de {2}: del gimnasio de barrio a la {0}', 'The GREAT STORY of {2}: from the local gym to the {0}', 'A GRANDE HISTÓRIA de {2}: da academia do bairro à {0}'),
  ('{2}, el que QUIERE CONQUISTAR el {5} | Entrevista #MMA', '{2}, the one who WANTS TO CONQUER {5} | Interview #MMA', '{2}, quem QUER CONQUISTAR o {5} | Entrevista #MMA'))
b('v.luisrodriguez.noticias',
  ('Lo que dejó {4} en las MMA | Toda la actualidad #MMA', 'What {4} left us in MMA | All the news #MMA', 'O que {4} deixou no MMA | Toda a atualidade #MMA'),
  ('{2} y {3}: la ACTUALIDAD de la {0} esta semana', '{2} and {3}: the {0} NEWS this week', '{2} e {3}: a ATUALIDADE da {0} nesta semana'))

# El_doberdan: el lado humano del MMA; última hora, entrevistas cercanas,
# claves de cada pelea.
b('v.doberdan.pelea',
  ('RESUMEN de la {2} | Lo próximo para {0}', '{2} RECAP | What\'s next for {0}', 'RESUMO da {2} | O próximo passo de {0}'),
  ('{0} podría lograr lo que no logró {1} | ANÁLISIS', '{0} could achieve what {1} couldn\'t | BREAKDOWN', '{0} pode conseguir o que {1} não conseguiu | ANÁLISE'),
  ('¡BOMBA! {0} se impone a {1} en la {2}', 'BOMBSHELL! {0} beats {1} in the {2}', 'BOMBA! {0} se impõe a {1} na {2}'),
  ('{1} tras perder con {0}: el lado más humano', '{1} after losing to {0}: the most human side', '{1} depois de perder para {0}: o lado mais humano'))
b('v.doberdan.previa',
  ('Claves de la pelea de {0} VS {1} | PREVIA en español', 'Keys to the {0} VS {1} fight | PREVIEW in Spanish', 'Chaves da luta {0} VS {1} | PRÉVIA em espanhol'),
  ('ÚLTIMA HORA: {0} VS {1}', 'BREAKING: {0} VS {1}', 'ÚLTIMA HORA: {0} VS {1}'),
  ('Entrevista con {0} previa a pelear con {1} | {2}', 'Interview with {0} ahead of fighting {1} | {2}', 'Entrevista com {0} antes de lutar com {1} | {2}'))
b('v.doberdan.fichaje',
  ('¡BOMBA! {0} FIRMA con la {1}', 'BOMBSHELL! {0} SIGNS with the {1}', 'BOMBA! {0} ASSINA com a {1}'),
  ('{0}, sin filtros antes de su debut en la {1} | Entrevista exclusiva', '{0}, unfiltered before his {1} debut | Exclusive interview', '{0}, sem filtros antes da estreia na {1} | Entrevista exclusiva'))
b('v.doberdan.perfil',
  ('ENTREVISTA A {0}: su lado más humano', 'INTERVIEW WITH {0}: his most human side', 'ENTREVISTA COM {0}: seu lado mais humano'),
  ('CHARLANDO EN EL BARRIO CON {0}', 'CHATTING IN THE NEIGHBOURHOOD WITH {0}', 'BATENDO PAPO NO BAIRRO COM {0}'),
  ('¿Será esta la llave a la {2}? ENTREVISTA con {0}', 'Is this the key to the {2}? INTERVIEW with {0}', 'Será essa a chave para a {2}? ENTREVISTA com {0}'))
b('v.doberdan.noticias',
  ('ÚLTIMA HORA: {2} VS {3}', 'BREAKING: {2} VS {3}', 'ÚLTIMA HORA: {2} VS {3}'),
  ('¿LA {0} MIENTE? Toda la verdad sobre {2}', 'IS THE {0} LYING? The whole truth about {2}', 'A {0} MENTE? Toda a verdade sobre {2}'),
  ('¡BOMBA! {2} VS {3} en la {0}', 'BOMBSHELL! {2} VS {3} in the {0}', 'BOMBA! {2} VS {3} na {0}'))

# Comentarios que les hablan a ellos. {0}: el protagonista del vídeo.
b('c.sinlimites',
  ('Cristian, haz uno de la historia de {0}', 'Cristian, do one on {0}\'s story', 'Cristian, faz um sobre a história de {0}'),
  ('Los análisis de Cristian siempre al grano', 'Cristian\'s breakdowns always get to the point', 'As análises do Cristian sempre direto ao ponto'),
  ('Vengo del hilo de X, buenísimo como siempre', 'Came from the X thread, great as always', 'Vim do fio no X, ótimo como sempre'),
  ('No estoy de acuerdo con lo de {0}, pero gran vídeo', 'I don\'t agree about {0}, but great video', 'Não concordo sobre {0}, mas ótimo vídeo'))
b('c.diegoortiz',
  ('Matador, cómo se nota que lo vives', 'Matador, you can tell how much you live it', 'Matador, dá para ver como você vive isso'),
  ('Diego, la narración de diez, como siempre', 'Diego, top-notch narration, as always', 'Diego, narração nota dez, como sempre'),
  ('Grande Diego, a ver si entrevistas a {0}', 'Great stuff Diego, hope you interview {0}', 'Grande Diego, tomara que entreviste {0}'),
  ('Hermanito, qué buen análisis', 'Brother, what a great breakdown', 'Irmão, que análise boa'))
b('c.cesaralonso',
  ('Cesar, lo probé ayer en el gimnasio y funciona', 'Cesar, I tried it at the gym yesterday and it works', 'Cesar, testei ontem na academia e funciona'),
  ('Qué bien explicado, así da gusto aprender', 'So well explained, learning is a pleasure like this', 'Muito bem explicado, assim dá gosto aprender'),
  ('Cesar, ¿para cuándo un entreno con {0}?', 'Cesar, when are you training with {0}?', 'Cesar, quando sai um treino com {0}?'),
  ('El mejor canal de técnica en español', 'The best technique channel in Spanish', 'O melhor canal de técnica em espanhol'))
b('c.luisrodriguez',
  ('Luis, qué buenas preguntas le has hecho', 'Luis, what great questions you asked him', 'Luis, que perguntas boas você fez'),
  ('Por más entrevistas así, apoyando el deporte nacional', 'More interviews like this, backing the national scene', 'Mais entrevistas assim, apoiando o esporte nacional'),
  ('Creer crea realidades. Vamos {0}', 'Believing creates reality. Let\'s go {0}', 'Acreditar cria realidades. Vamos {0}'))
b('c.doberdan',
  ('Doberdan, el lado humano del MMA, nadie lo cuenta así', 'Doberdan, the human side of MMA, nobody tells it like this', 'Doberdan, o lado humano do MMA, ninguém conta assim'),
  ('Qué entrevista, se nota la confianza', 'What an interview, you can feel the trust', 'Que entrevista, dá para sentir a confiança'),
  ('Doberdan siempre el primero con la última hora', 'Doberdan always first with the breaking news', 'Doberdan sempre o primeiro com a última hora'),
  ('Ojalá entrevistes a {0} pronto', 'Hope you interview {0} soon', 'Tomara que você entreviste {0} logo'))
# Alexandre Zurawski, aficionado (cinturón morado de jiu-jitsu y futbolero).
b('c.zurawski',
  ('Salta la sorpresa', 'And there\'s the upset', 'E vem a surpresa'),
  ('Como morado de BJJ te digo que esa llave estaba muy bien montada', 'As a BJJ purple belt I can tell you that submission was set up beautifully', 'Como faixa roxa de BJJ digo que essa finalização foi muito bem montada'),
  ('{0} me recuerda a los que marcan en el último minuto: nunca lo des por muerto', '{0} reminds me of the guys who score in the last minute: never count him out', '{0} me lembra quem marca no último minuto: nunca o dê como morto'),
  ('Qué bueno lo de {0}, lo veo en el top antes de un año', 'Great stuff from {0}, I see him in the top within a year', 'Muito bom o {0}, vejo ele no top em menos de um ano'),
  ('Mañana lo comentamos en el tatami, que esto da para mucho', 'We\'ll talk it over on the mats tomorrow, there\'s a lot here', 'Amanhã a gente comenta no tatame, isso dá muito assunto'))


# ── TEXTO DE LAS MINIATURAS ─────────────────────────────────────────────────
b('m.ko', ('KO BRUTAL', 'BRUTAL KO', 'NOCAUTE BRUTAL'), ('DORMIDO', 'ASLEEP', 'APAGADO'), ('UN SOLO GOLPE', 'ONE PUNCH', 'UM SÓ GOLPE'), ('SE APAGÓ', 'LIGHTS OUT', 'APAGOU'))
b('m.sub', ('SE RINDE', 'TAPS OUT', 'DESISTE'), ('LA LLAVE', 'THE CHOKE', 'A FINALIZAÇÃO'), ('SIN SALIDA', 'NO ESCAPE', 'SEM SAÍDA'))
b('m.dec', ('¿JUSTO?', 'FAIR?', 'JUSTO?'), ('A LOS PUNTOS', 'ON POINTS', 'NOS PONTOS'), ('30-27', '30-27', '30-27'))
b('m.polemica', ('¿ROBO?', 'ROBBERY?', 'ROUBO?'), ('ESCÁNDALO', 'SCANDAL', 'ESCÂNDALO'), ('POLÉMICA', 'CONTROVERSY', 'POLÊMICA'))
b('m.pierde', ('SE ACABÓ', 'IT\'S OVER', 'ACABOU'), ('EXPUESTO', 'EXPOSED', 'EXPOSTO'), ('¿Y AHORA?', 'WHAT NOW?', 'E AGORA?'))
b('m.titulo', ('¡NUEVO REY!', 'NEW KING!', 'NOVO REI!'), ('CAMPEÓN', 'CHAMPION', 'CAMPEÃO'), ('HISTÓRICO', 'HISTORIC', 'HISTÓRICO'))
b('m.defensa', ('IMPARABLE', 'UNSTOPPABLE', 'IMPARÁVEL'), ('SIGUE REINANDO', 'STILL KING', 'SEGUE REINANDO'), ('NADIE PUEDE', 'NOBODY CAN', 'NINGUÉM PODE'))
b('m.goat', ('GOAT', '=', '='), ('EL MEJOR', 'THE BEST', 'O MELHOR'), ('LEYENDA', 'LEGEND', 'LENDA'))
b('m.estrella', ('EL ELEGIDO', 'THE CHOSEN ONE', 'O ESCOLHIDO'), ('PRÓXIMO CAMPEÓN', 'NEXT CHAMP', 'PRÓXIMO CAMPEÃO'), ('OJO', 'WATCH OUT', 'CUIDADO'))
b('m.prospecto', ('PROMESA', 'PROSPECT', 'PROMESSA'), ('DESCONOCIDO', 'UNKNOWN', 'DESCONHECIDO'), ('UNA JOYA', 'A GEM', 'UMA JOIA'))
b('m.previa', ('PREDICCIÓN', 'PREDICTION', 'PALPITE'), ('¿QUIÉN GANA?', 'WHO WINS?', 'QUEM VENCE?'), ('VS', '=', '='))
b('m.ranking', ('TOP 10', '=', '='), ('RANKING', 'RANKINGS', 'RANKING'), ('¿QUIÉN SUBE?', 'WHO\'S UP?', 'QUEM SOBE?'))
b('m.lista', ('BRUTAL', '=', '='), ('LA LISTA', 'THE LIST', 'A LISTA'), ('LOS PEORES', 'THE WORST', 'OS PIORES'), ('LOCURA', 'MADNESS', 'LOUCURA'))
b('m.historia', ('HISTORIA', 'HISTORY', 'HISTÓRIA'), ('OLVIDADO', 'FORGOTTEN', 'ESQUECIDO'), ('LA VERDAD', 'THE TRUTH', 'A VERDADE'))
b('m.tecnica', ('TÉCNICA', 'TECHNIQUE', 'TÉCNICA'), ('EL SECRETO', 'THE SECRET', 'O SEGREDO'), ('APRENDE', 'LEARN', 'APRENDA'))
b('m.noticias', ('NOTICIAS', 'NEWS', 'NOTÍCIAS'), ('ÚLTIMA HORA', 'BREAKING', 'URGENTE'), ('RUMORES', 'RUMOURS', 'RUMORES'))
b('m.directo', ('EN DIRECTO', 'LIVE', 'AO VIVO'), ('VELADA', 'FIGHT NIGHT', 'EVENTO'))
b('m.fichaje', ('FIRMA', 'SIGNS', 'ASSINA'), ('OFICIAL', 'OFFICIAL', 'OFICIAL'))
b('m.sorpresa', ('SORPRESA', 'UPSET', 'ZEBRA'), ('NADIE LO VIO', 'NOBODY SAW IT', 'NINGUÉM VIU'), ('IMPOSIBLE', 'IMPOSSIBLE', 'IMPOSSÍVEL'))
b('m.crisis', ('¿SE ACABÓ?', 'IS IT OVER?', 'ACABOU?'), ('EN CRISIS', 'IN CRISIS', 'EM CRISE'))
b('m.mmarc', ('¿QUÉ ESTABA PENSANDO?', 'WHAT WAS HE THINKING?', 'O QUE ELE ESTAVA PENSANDO?'), ('LOS PEORES', 'THE WORST', 'OS PIORES'), ('HISTÓRICO', 'HISTORIC', 'HISTÓRICO'), ('LOCURA', 'MADNESS', 'LOUCURA'), ('NADIE LO SABE', 'NOBODY KNOWS', 'NINGUÉM SABE'))

# ── DESCRIPCIONES ───────────────────────────────────────────────────────────
# {0}: el protagonista; {1}: el otro (o la promotora).
b('d.analisis',
  ('En el vídeo de hoy analizamos lo que pasó entre {0} y {1}: qué funcionó, qué falló y qué viene ahora.',
   'In today\'s video we break down what happened between {0} and {1}: what worked, what failed and what\'s next.',
   'No vídeo de hoje analisamos o que aconteceu entre {0} e {1}: o que funcionou, o que falhou e o que vem agora.'),
  ('Repasamos la pelea de {0} contra {1} con las repeticiones y los números en la mano.',
   'We go over {0} vs {1} with the replays and the numbers in hand.',
   'Revisamos a luta de {0} contra {1} com os replays e os números na mão.'),
  ('{0} y {1}, a cámara lenta. Hay detalles que en directo se pasan por alto.',
   '{0} and {1}, in slow motion. Some details get missed live.',
   '{0} e {1}, em câmera lenta. Tem detalhes que ao vivo passam batido.'))
b('d.reaccion',
  ('Mi reacción en caliente a {0} contra {1}. Sin cortes y sin filtro.',
   'My instant reaction to {0} vs {1}. No cuts, no filter.',
   'Minha reação na hora a {0} contra {1}. Sem cortes e sem filtro.'),
  ('Lo vimos juntos y esto es lo que pasó. {0} contra {1}, comentado en directo.',
   'We watched it together and this is what happened. {0} vs {1}, commented live.',
   'Assistimos juntos e foi isso que aconteceu. {0} contra {1}, comentado ao vivo.'),
  ('No me lo podía creer. Os dejo mi reacción a lo de {0}.',
   'I couldn\'t believe it. Here\'s my reaction to the {0} fight.',
   'Eu não acreditava. Fica aqui minha reação ao que {0} fez.'))
b('d.polemica',
  ('La decisión de {0} contra {1} ha dividido a todo el mundo. Os dejo mis tarjetas y os leo en comentarios.',
   'The {0} vs {1} decision has split everyone. Here are my scorecards, see you in the comments.',
   'A decisão de {0} contra {1} dividiu todo mundo. Deixo minhas papeletas e leio vocês nos comentários.'),
  ('Hablemos claro de lo que ha pasado con {0}. Hay cosas que no se pueden defender.',
   'Let\'s talk straight about what happened with {0}. Some things can\'t be defended.',
   'Vamos falar claro sobre o que aconteceu com {0}. Tem coisas que não dá para defender.'))
b('d.previa',
  ('{0} contra {1}: estilos, números, campamento y mi pronóstico final.',
   '{0} vs {1}: styles, numbers, camp and my final prediction.',
   '{0} contra {1}: estilos, números, camp e meu palpite final.'),
  ('Todo lo que tienes que saber antes de {0} contra {1}. ¿Quién gana? Te leo en comentarios.',
   'Everything you need to know before {0} vs {1}. Who wins? Tell me in the comments.',
   'Tudo o que você precisa saber antes de {0} contra {1}. Quem vence? Te leio nos comentários.'))
b('d.perfil',
  ('Quién es {0}, de dónde viene y hasta dónde puede llegar en la {1}.',
   'Who {0} is, where he comes from and how far he can go in the {1}.',
   'Quem é {0}, de onde vem e até onde pode chegar na {1}.'),
  ('Repasamos la carrera de {0} pelea a pelea. Lo que está haciendo en la {1} no es normal.',
   'We go through {0}\'s career fight by fight. What he\'s doing in the {1} is not normal.',
   'Revisamos a carreira de {0} luta a luta. O que ele está fazendo na {1} não é normal.'))
b('d.ranking',
  ('Así queda el ranking de la {0} después de lo que ha pasado este mes. ¿Estás de acuerdo?',
   'This is how the {0} rankings look after this month. Do you agree?',
   'Assim fica o ranking da {0} depois do que aconteceu neste mês. Você concorda?'),
  ('Mi lista, con mis criterios. Discutámosla en comentarios.',
   'My list, my criteria. Let\'s argue about it in the comments.',
   'Minha lista, meus critérios. Vamos discutir nos comentários.'))
b('d.lista',
  ('Una lista que llevabais tiempo pidiendo. Si me he dejado alguno, decídmelo en comentarios.',
   'A list you\'ve been asking for. If I missed one, tell me in the comments.',
   'Uma lista que vocês pediam há tempo. Se esqueci algum, me digam nos comentários.'),
  ('De menos a más. El número uno os va a sorprender.',
   'From least to most. Number one will surprise you.',
   'Do menor ao maior. O número um vai te surpreender.'),
  ('Hoy toca repasar la historia de la {0}. Ponte cómodo, que este es largo.',
   'Today we go through {0} history. Get comfortable, this one\'s long.',
   'Hoje vamos revisar a história da {0}. Fica à vontade, que esse é longo.'))
b('d.tecnica',
  ('Una técnica, tres errores comunes y cómo corregirlos. Para practicar en el gimnasio.',
   'One technique, three common mistakes and how to fix them. To practise at the gym.',
   'Uma técnica, três erros comuns e como corrigir. Para treinar na academia.'),
  ('Lo que hacen los campeones y casi nadie ve. Explicado paso a paso.',
   'What champions do that almost nobody sees. Explained step by step.',
   'O que os campeões fazem e quase ninguém vê. Explicado passo a passo.'))
b('d.noticias',
  ('Las noticias de la semana en las MMA, en un solo vídeo: resultados, peleas nuevas y rumores.',
   'The week\'s MMA news in one video: results, new fights and rumours.',
   'As notícias da semana no MMA em um só vídeo: resultados, lutas novas e rumores.'),)
b('d.directo',
  ('Directo con vosotros para ver la velada de la {0} entera. Gracias a todos los que estuvisteis en el chat.',
   'Live with you to watch the whole {0} card. Thanks to everyone who was in the chat.',
   'Ao vivo com vocês para ver o evento inteiro da {0}. Obrigado a todos que estiveram no chat.'),
  ('La noche de la {0}, comentada pelea a pelea. Lo mejor, en los capítulos.',
   'The {0} fight night, commented fight by fight. The best bits are in the chapters.',
   'A noite da {0}, comentada luta a luta. O melhor está nos capítulos.'))
b('d.cierre',
  ('Si te ha gustado, suscríbete y activa la campana.', 'If you liked it, subscribe and hit the bell.', 'Se gostou, se inscreva e ative o sininho.'),
  ('Déjame en comentarios qué vídeo quieres para la semana que viene.', 'Tell me in the comments which video you want next week.', 'Me diga nos comentários qual vídeo você quer na semana que vem.'),
  ('Gracias a los miembros del canal por hacer esto posible.', 'Thanks to the channel members for making this possible.', 'Obrigado aos membros do canal por tornarem isso possível.'),
  ('Nuevo vídeo cada semana. Nos vemos en el próximo.', 'New video every week. See you in the next one.', 'Vídeo novo toda semana. Até o próximo.'))

# ── COMENTARIOS ─────────────────────────────────────────────────────────────
# {0}: el protagonista del vídeo.
b('c.general',
  ('El minuto 4 es oro puro', 'Minute 4 is pure gold', 'O minuto 4 é ouro puro'),
  ('Este canal no falla nunca', 'This channel never misses', 'Esse canal nunca erra'),
  ('Lo vi en directo y todavía no me lo creo', 'I watched it live and I still can\'t believe it', 'Vi ao vivo e ainda não acredito'),
  ('Qué buen análisis, se nota el trabajo', 'Great breakdown, you can tell the work behind it', 'Que análise boa, dá para ver o trabalho'),
  ('Primera vez que comento: gran vídeo', 'First time commenting: great video', 'Primeira vez que comento: ótimo vídeo'),
  ('Pon más vídeos así, por favor', 'More videos like this, please', 'Mais vídeos assim, por favor'),
  ('Lo de {0} no es normal', 'What {0} does is not normal', 'O que {0} faz não é normal'),
  ('Yo dije que {0} ganaba y nadie me creyó', 'I said {0} would win and nobody believed me', 'Eu disse que {0} ganhava e ninguém acreditou'),
  ('Le estáis dando demasiado bombo a {0}', 'You\'re hyping {0} way too much', 'Vocês estão dando hype demais para {0}'),
  ('Vengo de las redes, qué locura', 'Came here from social media, what madness', 'Vim das redes, que loucura'),
  ('Sin desmerecer a {0}, el otro no estaba bien', 'No disrespect to {0}, but the other guy wasn\'t right', 'Sem desmerecer {0}, o outro não estava bem'),
  ('Esto en la tele no lo explican así', 'They don\'t explain it like this on TV', 'Na TV não explicam assim'),
  ('Me tragué el vídeo entero sin parpadear', 'Watched the whole thing without blinking', 'Vi o vídeo inteiro sem piscar'),
  ('Ojalá {0} lea esto: estamos contigo', 'Hope {0} reads this: we\'re with you', 'Tomara que {0} leia isso: estamos contigo'))
b('c.tuyo',
  ('Sigo a {0} desde sus primeras peleas, se veía venir', 'I\'ve followed {0} since his first fights, you could see it coming', 'Sigo {0} desde as primeiras lutas, dava para ver'),
  ('{0} campeón, acordaos de este comentario', '{0} champion, remember this comment', '{0} campeão, lembrem deste comentário'),
  ('Soy del gimnasio de {0} y es así de bueno entrenando', 'I train at {0}\'s gym and he\'s that good in practice too', 'Treino na academia de {0} e ele é bom assim no treino também'),
  ('{0} tiene que mejorar la defensa de derribos, se ve clarísimo', '{0} has to improve his takedown defense, it\'s obvious', '{0} precisa melhorar a defesa de queda, está claríssimo'),
  ('Qué ganas de ver a {0} contra los mejores', 'Can\'t wait to see {0} against the best', 'Que vontade de ver {0} contra os melhores'))
b('c.mmarc',
  ('Marc, haz uno de los peores pesajes de la historia', 'Marc, do one on the worst weigh-ins ever', 'Marc, faz um sobre as piores pesagens da história'),
  ('Los vídeos de Marc son mi momento de la semana', 'Marc\'s videos are my moment of the week', 'Os vídeos do Marc são meu momento da semana'),
  ('Cómo se nota que Marc se lo curra', 'You can tell Marc puts the work in', 'Dá para ver que o Marc ralou muito'),
  ('El mejor canal de MMA en español, sin discusión', 'The best Spanish-language MMA channel, no question', 'O melhor canal de MMA em espanhol, sem discussão'),
  ('Marc, ¿para cuándo un vídeo de {0}?', 'Marc, when are you doing a video on {0}?', 'Marc, quando sai um vídeo sobre {0}?'),
  ('Ese montaje del principio, Marc, de diez', 'That opening edit, Marc, perfect ten', 'Essa edição do começo, Marc, nota dez'))

# ── MMARC EN LAS REDES ──────────────────────────────────────────────────────
# {0}: el título del vídeo.
b('x.mmarc.video',
  ('Nuevo vídeo en el canal: {0}', 'New video on the channel: {0}', 'Vídeo novo no canal: {0}'),
  ('Ya está fuera: {0}', 'It\'s out now: {0}', 'Já está no ar: {0}'),
  ('Vídeo nuevo, y este me ha costado: {0}', 'New video, and this one took some work: {0}', 'Vídeo novo, e esse deu trabalho: {0}'),
  ('Hoy toca: {0}. Os leo en comentarios', 'Today\'s one: {0}. See you in the comments', 'Hoje tem: {0}. Leio vocês nos comentários'))
# {0}: el ganador; {1}: el perdedor.
b('x.mmarc.pelea',
  ('Lo de {0} anoche no es normal', 'What {0} did last night is not normal', 'O que {0} fez ontem não é normal'),
  ('{1} tiene que replantearse muchas cosas después de esto', '{1} has to rethink a lot of things after this', '{1} precisa repensar muita coisa depois disso'),
  ('{0}. No digo más.', '{0}. That\'s all I\'ll say.', '{0}. Não digo mais nada.'),
  ('Mañana vídeo de {0} contra {1}, que hay mucho que contar', 'Video on {0} vs {1} tomorrow, there\'s a lot to talk about', 'Amanhã tem vídeo de {0} contra {1}, tem muito para contar'))
# {0}: tú.
b('x.mmarc.tuyo',
  ('Ojo a {0}, que esto va en serio', 'Watch out for {0}, this is serious', 'Fiquem de olho em {0}, isso é sério'),
  ('Lo de {0} da para un vídeo entero. Y lo voy a hacer', 'The {0} story deserves a full video. And I\'m going to make it', 'A história de {0} dá um vídeo inteiro. E eu vou fazer'),
  ('{0} es de lo mejor que he visto en años', '{0} is some of the best I\'ve seen in years', '{0} é das melhores coisas que vi em anos'))

# ── LOS OTROS CREADORES EN LAS REDES ────────────────────────────────────────
# Su último vídeo, como lo anuncian ellos en X. {0}: el título del vídeo.
b('x.sinlimites.video',
  ('Mi opinión, ya en el canal. ¿Estáis de acuerdo? Os leo: {0}', 'My opinion, now on the channel. Do you agree? I\'ll read you: {0}', 'Minha opinião, já no canal. Concordam? Leio vocês: {0}'),
  ('Ya disponible: {0}', 'Out now: {0}', 'Já disponível: {0}'),
  ('Os dejo mi opinión en el último vídeo: {0}', 'My opinion in the latest video: {0}', 'Deixo minha opinião no último vídeo: {0}'))
b('x.diegoortiz.video',
  ('Hermanitos, nuevo vídeo: {0}', 'Brothers, new video: {0}', 'Irmãos, vídeo novo: {0}'),
  ('Cómo se vive esto!! Ya en el canal: {0}', 'What a feeling!! Now on the channel: {0}', 'Como se vive isso!! Já no canal: {0}'),
  ('Vídeo nuevo en MMA con Diego Ortiz: {0}', 'New video on MMA con Diego Ortiz: {0}', 'Vídeo novo no MMA con Diego Ortiz: {0}'))
b('x.cesaralonso.video',
  ('Nuevo vídeo en el canal: {0}', 'New video on the channel: {0}', 'Vídeo novo no canal: {0}'),
  ('Probadlo en el gimnasio y me contáis. Vídeo nuevo: {0}', 'Try it at the gym and let me know. New video: {0}', 'Testem na academia e me contem. Vídeo novo: {0}'))
b('x.luisrodriguez.video',
  ('Nueva entrega en el canal: {0} #MMA', 'New episode on the channel: {0} #MMA', 'Novo episódio no canal: {0} #MMA'),
  ('Creer crea realidades. Ya en el canal: {0}', 'Believing creates reality. Now on the channel: {0}', 'Acreditar cria realidades. Já no canal: {0}'))
b('x.doberdan.video',
  ('El lado humano del MMA. Nuevo vídeo: {0}', 'The human side of MMA. New video: {0}', 'O lado humano do MMA. Vídeo novo: {0}'),
  ('Ya está fuera: {0}', 'It\'s out now: {0}', 'Já está no ar: {0}'),
  ('Dios mío lo que ha salido en este vídeo: {0}', 'My goodness what came out in this video: {0}', 'Meu Deus o que saiu neste vídeo: {0}'))

# ── LOS CREADORES EN LAS REDES: LO DE CADA DÍA ──────────────────────────────
# Tuits normales, no solo sus vídeos (el jugador, diciembre de 2026: "que
# también pongan tweets normales"). Cada uno como escribe en su cuenta.
#   .normal   {0}: un campeón; {1}: su aspirante; {2}: la promotora.
#   .dia      sin nombres: su día, su oficio, lo que piensa del deporte.
#   .reaccion {0}: quien gana; {1}: quien pierde; {2}: la promotora.
b('x.mmarc.normal',
  ('Estoy preparando algo sobre {0} que os va a volar la cabeza', 'I\'m preparing something on {0} that will blow your mind', 'Estou preparando algo sobre {0} que vai explodir a cabeça de vocês'),
  ('{0} contra {1}. La {2} nos la debe', '{0} vs {1}. The {2} owes us this one', '{0} contra {1}. A {2} está nos devendo essa'),
  ('Cada vez que veo pelear a {0} entiendo menos cómo nadie le encuentra la vuelta', 'Every time I watch {0} fight I understand less how nobody figures him out', 'Toda vez que vejo {0} lutar entendo menos como ninguém acha a saída'))
b('x.mmarc.dia',
  ('Semana de montar vídeo. Si no contesto, es por eso', 'Editing week. If I don\'t reply, that\'s why', 'Semana de editar vídeo. Se eu não responder, é por isso'),
  ('Me habéis pedido muchas listas en los comentarios. Las estoy apuntando todas', 'You\'ve asked for lots of lists in the comments. I\'m writing them all down', 'Vocês pediram muitas listas nos comentários. Estou anotando todas'))
b('x.mmarc.reaccion',
  ('{0}. No digo más.', '{0}. That\'s all I\'ll say.', '{0}. Não digo mais nada.'),
  ('{1} tiene que replantearse muchas cosas', '{1} has to rethink a lot of things', '{1} precisa repensar muita coisa'))

b('x.sinlimites.normal',
  ('Hilo: por qué {1} tiene más opciones contra {0} de lo que pensáis. 1/6', 'Thread: why {1} has a better shot against {0} than you think. 1/6', 'Fio: por que {1} tem mais chances contra {0} do que vocês pensam. 1/6'),
  ('¿Quién gana, {0} o {1}? Os leo', 'Who wins, {0} or {1}? I\'m reading you', 'Quem vence, {0} ou {1}? Leio vocês'),
  ('Opinión impopular: {0} no es tan bueno como dice la {2}', 'Unpopular opinion: {0} isn\'t as good as the {2} says', 'Opinião impopular: {0} não é tão bom quanto diz a {2}'),
  ('Nuevo hilo: la historia de {0}, de cero a campeón de la {2}. 1/8', 'New thread: the story of {0}, from zero to {2} champion. 1/8', 'Novo fio: a história de {0}, do zero a campeão da {2}. 1/8'))
b('x.sinlimites.dia',
  ('Os reto: decidme una pelea de la {0} que no hayáis visto y la analizo', 'A challenge: name a {0} fight you haven\'t seen and I\'ll break it down', 'Desafio: me digam uma luta da {0} que vocês não viram e eu analiso'),
  ('Los mejores hilos de las MMA, aquí. Actualidad, vídeos y opinión', 'The best MMA threads, right here. News, videos and opinion', 'Os melhores fios do MMA, aqui. Atualidade, vídeos e opinião'),
  ('Pregunta seria: ¿cuál es el mejor KO que habéis visto en directo?', 'Serious question: what\'s the best KO you\'ve seen live?', 'Pergunta séria: qual o melhor nocaute que vocês viram ao vivo?'))
b('x.sinlimites.reaccion',
  ('{0} acaba de callar muchas bocas. Incluida la mía', '{0} just silenced a lot of people. Me included', '{0} acaba de calar muita gente. Eu incluído'),
  ('Lo de {1} hoy me ha dolido. Mañana os cuento mi opinión', 'What happened to {1} today hurt. I\'ll give you my opinion tomorrow', 'O que aconteceu com {1} hoje doeu. Amanhã conto minha opinião'),
  ('{0} gana a {1}. ¿Sorpresa o se veía venir?', '{0} beats {1}. Upset or did we see it coming?', '{0} vence {1}. Zebra ou dava para ver?'))

b('x.diegoortiz.normal',
  ('{0} vs {1}. Si se da, que me pongan a narrarla, hermanitos!!', '{0} vs {1}. If it happens, let me call it, brothers!!', '{0} vs {1}. Se acontecer, me coloquem para narrar, irmãos!!'),
  ('Hermanito {0}, qué carrera estás haciendo en la {2}!!', 'Brother {0}, what a career you\'re having in the {2}!!', 'Irmão {0}, que carreira você está fazendo na {2}!!'),
  ('{1} se lo ha ganado. Que le den ya la oportunidad contra {0}', '{1} has earned it. Give him his shot at {0} now', '{1} mereceu. Deem logo a chance dele contra {0}'))
b('x.diegoortiz.dia',
  ('Cómo me hacen sentir las MMA. Esto no se explica, se vive!!', 'How MMA makes me feel. You can\'t explain it, you live it!!', 'Como o MMA me faz sentir. Isso não se explica, se vive!!'),
  ('Escribiendo la previa del sábado. Qué ganas, hermanitos', 'Writing Saturday\'s preview. Can\'t wait, brothers', 'Escrevendo a prévia de sábado. Que vontade, irmãos'),
  ('Gracias a todos los que seguís el canal. Somos una familia', 'Thanks to everyone who follows the channel. We\'re a family', 'Obrigado a todos que seguem o canal. Somos uma família'))
b('x.diegoortiz.reaccion',
  ('{0} KO {1}!! Qué noche, hermanitos!!', '{0} KO {1}!! What a night, brothers!!', '{0} KO {1}!! Que noite, irmãos!!'),
  ('Hermanito {0}, enorme!! Lo de hoy no se olvida', 'Brother {0}, huge!! Today won\'t be forgotten', 'Irmão {0}, enorme!! Hoje não se esquece'),
  ('Mucho ánimo a {1}. Volverá más fuerte', 'Hang in there, {1}. He\'ll come back stronger', 'Muita força para {1}. Vai voltar mais forte'))

b('x.cesaralonso.normal',
  ('Esa forma de pasar la guardia de {0} hay que estudiarla en el tatami', 'The way {0} passes guard has to be studied on the mats', 'Esse jeito de {0} passar a guarda precisa ser estudado no tatame'),
  ('{0} contra {1}: el que gane el suelo, gana la pelea', '{0} vs {1}: whoever wins on the ground wins the fight', '{0} contra {1}: quem vencer no chão, vence a luta'),
  ('Me encantaría entrenar con {0} y grabarlo para el canal', 'I\'d love to train with {0} and film it for the channel', 'Adoraria treinar com {0} e gravar para o canal'))
b('x.cesaralonso.dia',
  ('Hoy entreno de grappling con los chicos. A darle', 'Grappling session with the guys today. Let\'s go', 'Hoje treino de grappling com a galera. Bora'),
  ('Sparring duro esta mañana. El cuerpo lo nota, la cabeza lo agradece', 'Hard sparring this morning. The body feels it, the mind thanks it', 'Sparring duro hoje de manhã. O corpo sente, a cabeça agradece'),
  ('Si tenéis una técnica que queráis ver explicada, dejadla aquí', 'If there\'s a technique you want explained, leave it here', 'Se tiverem uma técnica que querem ver explicada, deixem aqui'))
b('x.cesaralonso.reaccion',
  ('Qué ajuste el de {0}. Eso se entrena, no sale solo', 'What an adjustment from {0}. That\'s trained, it doesn\'t just happen', 'Que ajuste de {0}. Isso se treina, não sai sozinho'),
  ('{1} cometió un error de base y {0} no perdonó', '{1} made a basic mistake and {0} showed no mercy', '{1} cometeu um erro básico e {0} não perdoou'))

b('x.luisrodriguez.normal',
  ('Pues sí, {0} es un tipazo. Y encima pelea como pocos #MMA', 'Yep, {0} is a great guy. And he fights like few others #MMA', 'Pois é, {0} é um cara incrível. E ainda luta como poucos #MMA'),
  ('Me consta que en la {2} ya hablan de {0} contra {1}', 'I\'m told the {2} is already talking about {0} vs {1}', 'Sei que na {2} já se fala de {0} contra {1}'),
  ('{1} lleva tiempo pidiendo su oportunidad. Ojalá llegue', '{1} has been asking for his shot for a while. Hope it comes', '{1} pede sua chance há tempo. Tomara que chegue'))
b('x.luisrodriguez.dia',
  ('Creer crea realidades.', 'Believing creates reality.', 'Acreditar cria realidades.'),
  ('Ojo al deporte nacional: hay más nivel del que se cuenta #MMA', 'Keep an eye on the national scene: there\'s more talent than people say #MMA', 'Atenção ao esporte nacional: tem mais nível do que se conta #MMA'),
  ('Preparando la próxima entrevista. Viene con sorpresa', 'Preparing the next interview. There\'s a surprise coming', 'Preparando a próxima entrevista. Vem com surpresa'))
b('x.luisrodriguez.reaccion',
  ('Enorme {0}. Se lo ha currado como nadie #MMA', 'Huge from {0}. He worked for it like nobody else #MMA', 'Enorme {0}. Ralou como ninguém #MMA'),
  ('{0} gana a {1} en la {2}. Toda la información, en el canal', '{0} beats {1} in the {2}. All the info, on the channel', '{0} vence {1} na {2}. Toda a informação, no canal'))

b('x.doberdan.normal',
  ('ÚLTIMA HORA: en la {2} se habla de {0} contra {1}', 'BREAKING: the {2} is talking about {0} vs {1}', 'ÚLTIMA HORA: na {2} se fala de {0} contra {1}'),
  ('Detrás de {0} hay una historia que poca gente conoce', 'Behind {0} there\'s a story few people know', 'Por trás de {0} tem uma história que pouca gente conhece'),
  ('Dios mío lo que ha dicho {1} de {0}', 'My goodness what {1} said about {0}', 'Meu Deus o que {1} disse de {0}'))
b('x.doberdan.dia',
  ('El lado humano del MMA. Detrás de cada pelea hay una persona', 'The human side of MMA. Behind every fight there\'s a person', 'O lado humano do MMA. Por trás de cada luta tem uma pessoa'),
  ('Hoy charlando en el barrio con un peleador que me ha emocionado. Pronto en el canal', 'Chatting in the neighbourhood today with a fighter who moved me. Soon on the channel', 'Hoje batendo papo no bairro com um lutador que me emocionou. Em breve no canal'),
  ('Gracias por tanto cariño en cada entrevista. Seguimos', 'Thanks for so much love on every interview. We keep going', 'Obrigado por tanto carinho em cada entrevista. Seguimos'))
b('x.doberdan.reaccion',
  ('Dios mío lo de {0}', 'My goodness, {0}', 'Meu Deus, {0}'),
  ('Mucho respeto a {1}. Perder también es parte de esto', 'Lots of respect to {1}. Losing is part of this too', 'Muito respeito a {1}. Perder também faz parte'),
  ('ÚLTIMA HORA: {0} se impone a {1}', 'BREAKING: {0} beats {1}', 'ÚLTIMA HORA: {0} se impõe a {1}'))

# Alexandre Zurawski: aficionado, cinturón morado de jiu-jitsu y futbolero.
b('x.zurawski.normal',
  ('{0} es como un nueve de los de antes: no perdona', '{0} is like an old-school striker: he never misses', '{0} é como um centroavante das antigas: não perdoa'),
  ('{0} contra {1} sería una final de las que se recuerdan', '{0} vs {1} would be one of those finals people remember', '{0} contra {1} seria uma final daquelas que ficam'),
  ('Como morado de BJJ: si {1} lleva a {0} al suelo, cuidado', 'As a BJJ purple belt: if {1} takes {0} down, watch out', 'Como faixa roxa de BJJ: se {1} levar {0} para o chão, cuidado'))
b('x.zurawski.dia',
  ('Hoy rodando en el tatami. El morado pesa, pero se disfruta', 'Rolling on the mats today. The purple belt weighs, but it\'s fun', 'Hoje rolando no tatame. A roxa pesa, mas é bom'),
  ('Domingo de fútbol y por la noche velada. Plan perfecto', 'Football on Sunday and a fight night later. Perfect plan', 'Domingo de futebol e à noite evento. Plano perfeito'),
  ('Ni el fútbol me tiene tan enganchado como las MMA últimamente', 'Not even football has me as hooked as MMA lately', 'Nem o futebol me prende tanto quanto o MMA ultimamente'))
b('x.zurawski.reaccion',
  ('Salta la sorpresa', 'And there\'s the upset', 'E vem a surpresa'),
  ('Lo de {0} ha sido un golazo en el último minuto', 'What {0} did was a last-minute screamer', 'O que {0} fez foi um golaço no último minuto'),
  ('{1} lo tenía y se le escapó. Como un penalti fallado', '{1} had it and let it slip. Like a missed penalty', '{1} tinha nas mãos e deixou escapar. Como um pênalti perdido'))

# ── LA COLUMNA DE MMARC EN LA PRENSA ────────────────────────────────────────
# {0}: el protagonista; {1}: el otro; {2}: la promotora.
b('col.titular.mundo',
  ('{0} contra {1}: lo que de verdad nos dejó la pelea', '{0} vs {1}: what the fight really left us', '{0} contra {1}: o que a luta realmente deixou'),
  ('La lección de {0} que la {2} no debería olvidar', 'The {0} lesson the {2} should not forget', 'A lição de {0} que a {2} não deveria esquecer'),
  ('Por qué la pelea de {0} importa más de lo que parece', 'Why the {0} fight matters more than it seems', 'Por que a luta de {0} importa mais do que parece'))
b('col.titular.tuyo',
  ('{0} y la pregunta que todos nos hacemos', '{0} and the question we\'re all asking', '{0} e a pergunta que todos fazemos'),
  ('Lo que he visto en {0} y casi nadie cuenta', 'What I\'ve seen in {0} that almost nobody talks about', 'O que eu vi em {0} e quase ninguém conta'),
  ('{0} no es una moda', '{0} is not a fad', '{0} não é uma moda'))
b('col.abre',
  ('Llevo años haciendo vídeos de MMA y pocas veces me he quedado tan pegado a la pantalla como con {0}.',
   'I\'ve been making MMA videos for years and rarely have I been glued to the screen like I was with {0}.',
   'Faço vídeos de MMA há anos e poucas vezes fiquei tão grudado na tela quanto com {0}.'),
  ('Lo dije en el canal y lo repito aquí: lo de {0} hay que verlo con calma.',
   'I said it on the channel and I\'ll repeat it here: the {0} story needs to be watched calmly.',
   'Eu disse no canal e repito aqui: o caso de {0} precisa ser visto com calma.'),
  ('Hay peleas que se olvidan al día siguiente y peleas que te obligan a escribir. La de {0} es de las segundas.',
   'Some fights are forgotten the next day and some force you to write. {0}\'s is the second kind.',
   'Tem lutas que se esquecem no dia seguinte e lutas que te obrigam a escrever. A de {0} é do segundo tipo.'))
b('col.medio',
  ('Lo fácil es quedarse con el resultado. Lo interesante es cómo se llegó hasta él: los ajustes entre asaltos, la gestión del cardio y la cabeza fría cuando la pelea se puso fea.',
   'The easy thing is to stick to the result. The interesting part is how it got there: the adjustments between rounds, the cardio management and the cool head when things got ugly.',
   'O fácil é ficar com o resultado. O interessante é como se chegou até ele: os ajustes entre os rounds, a gestão do cardio e a cabeça fria quando a luta ficou feia.'),
  ('{1} llegó con un plan claro y durante un rato funcionó. Pero en este deporte el plan dura hasta que te tocan, y ahí {0} fue mejor.',
   '{1} came in with a clear plan and for a while it worked. But in this sport the plan lasts until you get hit, and that\'s where {0} was better.',
   '{1} chegou com um plano claro e por um tempo funcionou. Mas neste esporte o plano dura até você ser atingido, e aí {0} foi melhor.'),
  ('La {2} lleva tiempo buscando caras nuevas, y esta noche ha encontrado una historia que se cuenta sola.',
   'The {2} has been looking for new faces for a while, and tonight it found a story that tells itself.',
   'A {2} procura rostos novos há tempo, e esta noite encontrou uma história que se conta sozinha.'))
b('col.cierre',
  ('En el canal tenéis el análisis completo. Aquí me quedo con una idea: esto no ha hecho más que empezar.',
   'The full breakdown is on the channel. Here I\'ll leave you with one idea: this is only getting started.',
   'No canal tem a análise completa. Aqui fico com uma ideia: isso está só começando.'),
  ('Dentro de un año volveremos a esta pelea y entenderemos muchas cosas. Apuntadlo.',
   'A year from now we\'ll come back to this fight and understand a lot. Write it down.',
   'Daqui a um ano voltaremos a esta luta e entenderemos muita coisa. Anotem.'),
  ('Os leo, como siempre, en los comentarios del vídeo.', 'I\'ll read you, as always, in the video comments.', 'Leio vocês, como sempre, nos comentários do vídeo.'))

# ── RÓTULOS DE LA APP ───────────────────────────────────────────────────────

# ── MÁS TÍTULOS ─────────────────────────────────────────────────────────────
# Un mismo campeón puede defender cinco veces en un año y cada pelea trae
# varios vídeos: estos bancos tienen que ser largos para no repetirse. Los
# huecos son los mismos que en el banco de arriba con la misma clave.
def mas(clave, *frases):
    B[clave].extend(frases)


mas('v.mundo.titulo_defensa',
  ('{0} DOMINA a {1} y sigue con el cinturón', '{0} DOMINATES {1} and keeps the belt', '{0} DOMINA {1} e segue com o cinturão'),
  ('El plan de {0} contra {1}, explicado', '{0}\'s game plan against {1}, explained', 'O plano de {0} contra {1}, explicado'),
  ('{1} no estaba preparado para {0}', '{1} wasn\'t ready for {0}', '{1} não estava pronto para {0}'),
  ('¿Está {0} vaciando la división?', 'Is {0} cleaning out the division?', '{0} está limpando a divisão?'),
  ('Defensa con nota de {0}: mis tarjetas', 'A top-marks defense from {0}: my scorecards', 'Defesa nota dez de {0}: minhas papeletas'),
  ('Qué hizo {1} mal contra {0}', 'What {1} did wrong against {0}', 'O que {1} fez de errado contra {0}'),
  ('{0} contra {1} | Reacción en el momento', '{0} vs {1} | Reaction in the moment', '{0} contra {1} | Reação na hora'),
  ('El reinado de {0} en la {2} no tiene final', '{0}\'s reign in the {2} has no end in sight', 'O reinado de {0} na {2} não tem fim'),
  ('{0} ya está entre los grandes campeones de la {2}', '{0} is already among the great {2} champions', '{0} já está entre os grandes campeões da {2}'),
  ('Lo que {0} dijo después de ganar a {1}', 'What {0} said after beating {1}', 'O que {0} disse depois de vencer {1}'),
  ('¿Y ahora quién? El siguiente rival de {0}', 'Who\'s next? {0}\'s next opponent', 'E agora, quem? O próximo rival de {0}'),
  ('{1} tuvo su oportunidad y {0} no perdonó', '{1} had his chance and {0} showed no mercy', '{1} teve sua chance e {0} não perdoou'))
mas('v.mundo.titulo_nuevo',
  ('{0} conquista la {2}: análisis completo', '{0} conquers the {2}: full breakdown', '{0} conquista a {2}: análise completa'),
  ('Las claves del cambio de campeón: {0} y {1}', 'The keys to the title change: {0} and {1}', 'As chaves da troca de campeão: {0} e {1}'),
  ('¿Qué le pasó a {1}? Así perdió el cinturón', 'What happened to {1}? How he lost the belt', 'O que aconteceu com {1}? Assim perdeu o cinturão'),
  ('{0} es el campeón que la {2} necesitaba', '{0} is the champion the {2} needed', '{0} é o campeão de que a {2} precisava'),
  ('Revancha {1} contra {0}: ¿tiene sentido?', 'A {1} vs {0} rematch: does it make sense?', 'Revanche {1} contra {0}: faz sentido?'),
  ('Del ranking al trono: el camino de {0}', 'From the rankings to the throne: {0}\'s road', 'Do ranking ao trono: o caminho de {0}'),
  ('{0} DESTRONA a {1} | Mi reacción', '{0} DETHRONES {1} | My reaction', '{0} DESTRONA {1} | Minha reação'),
  ('Cambio de era en la {2}', 'A new era in the {2}', 'Mudança de era na {2}'))
mas('v.mundo.ko',
  ('{1} lo pagó caro: el KO de {0} a cámara lenta', '{1} paid for it: {0}\'s KO in slow motion', '{1} pagou caro: o nocaute de {0} em câmera lenta'),
  ('Ese KO de {0} va a dar que hablar', 'That {0} KO is going to get people talking', 'Esse nocaute de {0} vai dar o que falar'),
  ('Una mano y se acabó: {0} contra {1}', 'One shot and it\'s over: {0} vs {1}', 'Uma mão e acabou: {0} contra {1}'),
  ('¿Paró tarde el árbitro? {0} contra {1}', 'Was the stoppage late? {0} vs {1}', 'O árbitro parou tarde? {0} contra {1}'),
  ('{0} tiene la pegada más peligrosa de la {2}', '{0} has the most dangerous power in the {2}', '{0} tem a mão mais perigosa da {2}'),
  ('Cómo preparó {0} el KO a {1}', 'How {0} set up the KO on {1}', 'Como {0} preparou o nocaute em {1}'),
  ('{0} contra {1}: el KO frame a frame', '{0} vs {1}: the KO frame by frame', '{0} contra {1}: o nocaute quadro a quadro'))
mas('v.mundo.sub',
  ('{0} encontró la espalda de {1} y se acabó', '{0} found {1}\'s back and it was over', '{0} pegou as costas de {1} e acabou'),
  ('La transición de {0} que nadie vio', 'The {0} transition nobody saw', 'A transição de {0} que ninguém viu'),
  ('{1} aguantó lo que pudo: {0} y su llave', '{1} held on as long as he could: {0} and his submission', '{1} aguentou o que pôde: {0} e sua finalização'),
  ('¿Es {0} el mejor del suelo en la {2}?', 'Is {0} the best on the mat in the {2}?', '{0} é o melhor no chão da {2}?'),
  ('{0} contra {1}: ajedrez en la lona', '{0} vs {1}: chess on the canvas', '{0} contra {1}: xadrez na lona'),
  ('Finalización de {0} | Reacción y análisis', '{0}\'s submission | Reaction and breakdown', 'Finalização de {0} | Reação e análise'))
mas('v.mundo.dec',
  ('Puntué {0} contra {1} y no me sale lo mismo que a los jueces', 'I scored {0} vs {1} and didn\'t get what the judges got', 'Pontuei {0} contra {1} e não deu o mesmo que os juízes'),
  ('{0} contra {1}: quince minutos de guerra táctica', '{0} vs {1}: fifteen minutes of tactical war', '{0} contra {1}: quinze minutos de guerra tática'),
  ('Lo que decidió {0} contra {1}', 'What decided {0} vs {1}', 'O que decidiu {0} contra {1}'),
  ('{0} gana a los puntos: ¿le sirve para el título?', '{0} wins on points: does it earn him a title shot?', '{0} vence nos pontos: serve para o título?'),
  ('El asalto que le dio la pelea a {0}', 'The round that won {0} the fight', 'O round que deu a luta a {0}'),
  ('{1} perdió a los puntos, pero ganó algo', '{1} lost on points, but gained something', '{1} perdeu nos pontos, mas ganhou algo'),
  ('{0} contra {1} | Análisis tras la decisión', '{0} vs {1} | Breakdown after the decision', '{0} contra {1} | Análise depois da decisão'))
mas('v.mundo.sorpresa',
  ('Nadie daba un duro por {0}... y ganó a {1}', 'Nobody gave {0} a chance... and he beat {1}', 'Ninguém dava nada por {0}... e ele venceu {1}'),
  ('{1} subestimó a {0} y lo pagó', '{1} underestimated {0} and paid for it', '{1} subestimou {0} e pagou'),
  ('El batacazo de {0} | Reacción', '{0}\'s shock win | Reaction', 'A zebra de {0} | Reação'),
  ('{0} contra {1}: la sorpresa explicada', '{0} vs {1}: the upset explained', '{0} contra {1}: a zebra explicada'),
  ('¿Fue suerte? Lo que hizo {0} contra {1}', 'Was it luck? What {0} did against {1}', 'Foi sorte? O que {0} fez contra {1}'),
  ('{1} cae y la {2} se pone patas arriba', '{1} falls and the {2} turns upside down', '{1} cai e a {2} vira de cabeça para baixo'))
mas('v.mundo.previa',
  ('{0} contra {1}: las claves de la pelea', '{0} vs {1}: the keys to the fight', '{0} contra {1}: as chaves da luta'),
  ('Lo que tiene que hacer {1} para ganar a {0}', 'What {1} has to do to beat {0}', 'O que {1} precisa fazer para vencer {0}'),
  ('{0} contra {1}: estilos que chocan', '{0} vs {1}: styles that clash', '{0} contra {1}: estilos que se chocam'),
  ('¿Es {1} el peor rival posible para {0}?', 'Is {1} the worst possible matchup for {0}?', '{1} é o pior rival possível para {0}?'),
  ('{0} contra {1}: la cuenta atrás', '{0} vs {1}: the countdown', '{0} contra {1}: a contagem regressiva'),
  ('La pelea que todos queremos: {0} contra {1}', 'The fight we all want: {0} vs {1}', 'A luta que todos queremos: {0} contra {1}'),
  ('{1} viene a por el cinturón de {0}', '{1} is coming for {0}\'s belt', '{1} vem atrás do cinturão de {0}'))
mas('v.mundo.campeon',
  ('{0}: así se construye un campeón', '{0}: how a champion is built', '{0}: assim se constrói um campeão'),
  ('El punto débil de {0}', '{0}\'s weak spot', 'O ponto fraco de {0}'),
  ('{0} y su reinado en la {1}, en números', '{0} and his reign in the {1}, in numbers', '{0} e seu reinado na {1}, em números'),
  ('Todos los rivales que ha dejado atrás {0}', 'Every opponent {0} has left behind', 'Todos os rivais que {0} deixou para trás'),
  ('¿Cuánto le queda a {0} en lo más alto?', 'How long does {0} have left at the top?', 'Quanto tempo {0} ainda tem no topo?'))
mas('v.tuyo.dec',
  ('{0} gana a {1}: el asalto que lo cambió todo', '{0} beats {1}: the round that changed everything', '{0} vence {1}: o round que mudou tudo'),
  ('{0} contra {1}: tres asaltos analizados', '{0} vs {1}: three rounds analysed', '{0} contra {1}: três rounds analisados'),
  ('Victoria de oficio de {0} ante {1}', 'A professional win for {0} over {1}', 'Vitória de experiência de {0} sobre {1}'),
  ('¿Le vale a {0} esta victoria para subir en la {2}?', 'Is this win enough for {0} to climb in the {2}?', 'Essa vitória basta para {0} subir na {2}?'))
mas('v.tuyo.polemica',
  ('{0} contra {1}: la decisión que divide a la {2}', '{0} vs {1}: the decision splitting the {2}', '{0} contra {1}: a decisão que divide a {2}'),
  ('Revisé {0} contra {1} tres veces. Esta es mi tarjeta', 'I rewatched {0} vs {1} three times. Here\'s my card', 'Revi {0} contra {1} três vezes. Esta é minha papeleta'),
  ('¿Tiene la culpa {0} de lo que decidieron los jueces?', 'Is {0} to blame for what the judges decided?', '{0} tem culpa do que os juízes decidiram?'))
mas('v.tuyo.titulo',
  ('{0} campeón de la {2}: análisis de la pelea', '{0} {2} champion: fight breakdown', '{0} campeão da {2}: análise da luta'),
  ('¿Cuánto va a durar {0} con el cinturón?', 'How long will {0} keep the belt?', 'Quanto tempo {0} vai ficar com o cinturão?'),
  ('{1} lo sabía: {0} venía a por todas', '{1} knew it: {0} came for everything', '{1} sabia: {0} vinha com tudo'),
  ('El día que {0} se hizo campeón', 'The day {0} became champion', 'O dia em que {0} virou campeão'))
mas('v.tuyo.defensa',
  ('{0} RETIENE el cinturón ante {1} | Reacción', '{0} RETAINS the belt against {1} | Reaction', '{0} MANTÉM o cinturão contra {1} | Reação'),
  ('Cómo defendió {0} el título ante {1}', 'How {0} defended the title against {1}', 'Como {0} defendeu o título contra {1}'),
  ('¿Está {0} vaciando la división de la {2}?', 'Is {0} cleaning out the {2} division?', '{0} está limpando a divisão da {2}?'),
  ('{0} contra {1}: la defensa, asalto a asalto', '{0} vs {1}: the defense, round by round', '{0} contra {1}: a defesa, round a round'),
  ('El reinado de {0} va en serio', '{0}\'s reign is for real', 'O reinado de {0} é coisa séria'),
  ('{1} no pudo: {0} sigue mandando en la {2}', '{1} couldn\'t do it: {0} still rules the {2}', '{1} não conseguiu: {0} segue mandando na {2}'))
mas('v.tuyo.pierde_titulo',
  ('Qué falló en el plan de {0} contra {1}', 'What went wrong with {0}\'s plan against {1}', 'O que falhou no plano de {0} contra {1}'),
  ('{1} nuevo campeón de la {2}: ¿se lo vio venir {0}?', '{1} new {2} champion: did {0} see it coming?', '{1} novo campeão da {2}: {0} viu isso chegando?'),
  ('Cómo puede recuperar {0} el cinturón', 'How {0} can win the belt back', 'Como {0} pode recuperar o cinturão'))
mas('v.tuyo.crisis',
  ('Dos derrotas seguidas: el plan para salvar a {0}', 'Two losses in a row: the plan to save {0}', 'Duas derrotas seguidas: o plano para salvar {0}'),
  ('{0} tiene que volver a lo básico', '{0} needs to go back to basics', '{0} precisa voltar ao básico'),
  ('No os olvidéis de {0}: todavía puede volver', 'Don\'t forget about {0}: he can still come back', 'Não esqueçam de {0}: ele ainda pode voltar'))
mas('v.tuyo.fichaje',
  ('{0} en la {1}: los cinco rivales que más me gustan', '{0} in the {1}: my five favourite matchups', '{0} na {1}: os cinco rivais de que mais gosto'),
  ('¿Ha firmado {0} demasiado pronto con la {1}?', 'Did {0} sign with the {1} too soon?', '{0} assinou cedo demais com a {1}?'))
mas('v.tuyo.previa',
  ('{1} tiene la receta para ganar a {0}', '{1} has the recipe to beat {0}', '{1} tem a receita para vencer {0}'),
  ('Si {0} hace esto, gana a {1}', 'If {0} does this, he beats {1}', 'Se {0} fizer isso, vence {1}'),
  ('{0} contra {1}: estudio a fondo', '{0} vs {1}: an in-depth study', '{0} contra {1}: estudo a fundo'))
mas('v.mmarc.pelea',
  ('{0} contra {1}: Así se Gana una Pelea Imposible', '{0} vs {1}: How to Win an Impossible Fight', '{0} contra {1}: Assim se Vence uma Luta Impossível'),
  ('Lo de {0} con {1} NO es Normal', 'What {0} Did to {1} is NOT Normal', 'O que {0} Fez com {1} NÃO é Normal'),
  ('{1} Cometió el Error que Nadie Debe Cometer', '{1} Made the Mistake Nobody Should Make', '{1} Cometeu o Erro que Ninguém Deve Cometer'),
  ('Analizando a {0}: Cómo Ganó a {1}', 'Breaking Down {0}: How He Beat {1}', 'Analisando {0}: Como Venceu {1}'),
  ('La {2} Nunca Volverá a Ser la Misma tras {0} contra {1}', 'The {2} Will Never Be the Same After {0} vs {1}', 'A {2} Nunca Mais Será a Mesma Depois de {0} contra {1}'))
mas('v.mmarc.tuyo',
  ('La Historia de {0}: de Nadie a la {1}', 'The Story of {0}: From Nobody to the {1}', 'A História de {0}: de Ninguém à {1}'),
  ('Lo que {0} Está Haciendo NO Tiene Sentido', 'What {0} Is Doing Makes NO Sense', 'O que {0} Está Fazendo NÃO Faz Sentido'),
  ('Por qué Todo el Mundo Habla de {0}', 'Why Everyone Is Talking About {0}', 'Por que Todo Mundo Fala de {0}'))


ROTULOS = [
    ('Tubo', '=', '='),
    ('Buscar', 'Search', 'Pesquisar'),
    ('el aspirante', 'the contender', 'o desafiante'),
    ('TOP {0}', '=', '='),
    ('Todo', 'All', 'Tudo'),
    ('Sobre ti', 'About you', 'Sobre você'),
    ('Tendencias', 'Trending', 'Em alta'),
    ('Suscripciones', 'Subscriptions', 'Inscrições'),
    ('Análisis', 'Breakdowns', 'Análises'),
    ('Polémicas', 'Controversies', 'Polêmicas'),
    ('Rankings', '=', '='),
    ('Reacciones', 'Reactions', 'Reações'),
    ('Previas', 'Previews', 'Prévias'),
    ('Historia', 'History', 'História'),
    ('Técnica', 'Technique', 'Técnica'),
    ('Noticias', 'News', 'Notícias'),
    ('Listas', 'Lists', 'Listas'),
    ('Suscribirse', 'Subscribe', 'Inscrever-se'),
    ('Suscrito', 'Subscribed', 'Inscrito'),
    ('{0} suscriptores', '{0} subscribers', '{0} inscritos'),
    ('{0} vídeos', '{0} videos', '{0} vídeos'),
    ('{0} visualizaciones', '{0} views', '{0} visualizações'),
    ('{0} comentarios', '{0} comments', '{0} comentários'),
    ('Comentarios', 'Comments', 'Comentários'),
    ('A continuación', 'Up next', 'A seguir'),
    ('Más información', 'More about this channel', 'Mais informações'),
    ('Enlaces', 'Links', 'Links'),
    ('Se unió el {0}', 'Joined {0}', 'Entrou em {0}'),
    ('Se unió el {0} {1} {2}', 'Joined {1} {0}, {2}', 'Entrou em {0} de {1} de {2}'),
    ('{0} suscriptores · {1} vídeos', '{0} subscribers · {1} videos', '{0} inscritos · {1} vídeos'),
    ('Inicio', 'Home', 'Início'),
    ('Vídeos', 'Videos', 'Vídeos'),
    ('...más', '...more', '...mais'),
    ('Mostrar menos', 'Show less', 'Mostrar menos'),
    ('Compartir', 'Share', 'Compartilhar'),
    ('Guardar', 'Save', 'Salvar'),
    ('hace un momento', 'just now', 'agora mesmo'),
    ('hace 1 día', '1 day ago', 'há 1 dia'),
    ('hace {0} días', '{0} days ago', 'há {0} dias'),
    ('hace 1 semana', '1 week ago', 'há 1 semana'),
    ('hace {0} semanas', '{0} weeks ago', 'há {0} semanas'),
    ('hace 1 mes', '1 month ago', 'há 1 mês'),
    ('hace {0} meses', '{0} months ago', 'há {0} meses'),
    ('hace 1 año', '1 year ago', 'há 1 ano'),
    ('hace {0} años', '{0} years ago', 'há {0} anos'),
    ('Capítulos', 'Chapters', 'Capítulos'),
    ('Introducción', 'Intro', 'Introdução'),
    ('El contexto', 'The context', 'O contexto'),
    ('Las claves', 'The keys', 'As chaves'),
    ('El momento decisivo', 'The decisive moment', 'O momento decisivo'),
    ('Mi pronóstico', 'My prediction', 'Meu palpite'),
    ('Lo que viene ahora', 'What\'s next', 'O que vem agora'),
    ('Conclusión', 'Conclusion', 'Conclusão'),
    ('El número uno', 'Number one', 'O número um'),
    ('Menciones de honor', 'Honourable mentions', 'Menções honrosas'),
    ('Los números', 'The numbers', 'Os números'),
    ('Asalto por asalto', 'Round by round', 'Round a round'),
    ('Fijado por {0}', 'Pinned by {0}', 'Fixado por {0}'),
    ('EN DIRECTO', 'LIVE', 'AO VIVO'),
    ('NUEVO', 'NEW', 'NOVO'),
    ('Sin vídeos todavía', 'No videos yet', 'Nenhum vídeo ainda'),
    ('Cuando pase algo en el mundo de las MMA, los creadores subirán sus vídeos aquí.',
     'When something happens in the MMA world, creators will upload their videos here.',
     'Quando algo acontecer no mundo do MMA, os criadores vão postar seus vídeos aqui.'),
    ('Aún no te has suscrito a ningún canal.', 'You haven\'t subscribed to any channel yet.', 'Você ainda não se inscreveu em nenhum canal.'),
    ('Nadie ha subido vídeos sobre ti todavía.', 'Nobody has uploaded videos about you yet.', 'Ninguém postou vídeos sobre você ainda.'),
    ('España', 'Spain', 'Espanha'),
    ('Estados Unidos', 'United States', 'Estados Unidos'),
    ('México', '=', '='),
    ('Argentina', '=', '='),
    ('Chile', '=', '='),
    ('Colombia', '=', 'Colômbia'),
    ('OPINIÓN', 'OPINION', 'OPINIÃO'),
    # Las descripciones de los canales.
    ('Análisis, listas e historia de las MMA en español. Vídeo nuevo cada semana.',
     'MMA breakdowns, lists and history in Spanish. New video every week.',
     'Análises, listas e história do MMA em espanhol. Vídeo novo toda semana.'),
    ('Análisis técnico de cada pelea importante, con repeticiones y datos.',
     'Technical breakdown of every big fight, with replays and data.',
     'Análise técnica de cada luta importante, com replays e dados.'),
    ('Las noticias de las MMA todos los días: resultados, fichajes y rumores.',
     'MMA news every day: results, signings and rumours.',
     'As notícias do MMA todos os dias: resultados, contratações e rumores.'),
    ('Reacciones en directo a cada velada. Aquí se grita.',
     'Live reactions to every fight night. We shout here.',
     'Reações ao vivo a cada evento. Aqui se grita.'),
    ('Opinión sin filtro. Si algo huele mal, aquí se cuenta.',
     'Unfiltered opinion. If something smells off, we say it here.',
     'Opinião sem filtro. Se algo cheira mal, aqui se conta.'),
    ('Rankings, estadísticas y récords. Los números no mienten.',
     'Rankings, stats and records. Numbers don\'t lie.',
     'Rankings, estatísticas e recordes. Os números não mentem.'),
    ('Cada pelea importante, resumida en diez minutos.',
     'Every big fight, summed up in ten minutes.',
     'Cada luta importante, resumida em dez minutos.'),
    ('Fight breakdowns for the international audience. Subtitulado al español.',
     'Fight breakdowns for the international audience. Spanish subtitles.',
     'Fight breakdowns for the international audience. Legendado em espanhol.'),
    ('Reacciono a todo lo que pasa en las MMA. Directos casi cada noche.',
     'I react to everything that happens in MMA. Streams almost every night.',
     'Reajo a tudo o que acontece no MMA. Lives quase toda noite.'),
    ('Documentales e historias de las MMA que merecen ser contadas.',
     'MMA documentaries and stories that deserve to be told.',
     'Documentários e histórias do MMA que merecem ser contadas.'),
    ('Técnica de golpeo y de suelo explicada por entrenadores.',
     'Striking and grappling technique explained by coaches.',
     'Técnica de trocação e de chão explicada por treinadores.'),
]


# ── PLÁTANO ─────────────────────────────────────────────────────────────────
# Plátano (cuenta parodia de X, el muñeco de plátano con gafas y cinturón):
# lo pidió el jugador el 11 de diciembre de 2026, como los demás creadores, con
# canal, cuenta y firma. En X no tiene marca en el nombre (lo retocó el jugador).
# Cómo escribe: mete una M de más donde suena a MMA («Mmañana», «confirMMA»,
# «mmás», «mmeses»), dice «ememea», estira las letras («yuoooos», «yuosss»,
# «impredecibless», «bossseo»), «Sislocura ehhh», «No coja», «hermano no vea»,
# «le comen la tostada», «a calzón quitao», «4 perras», y la numeración del
# evento en almohadilla. Nada de nombres ni marcas de verdad.
b('v.platano.pelea',
  ('{0} le come la tostada a {1} y yo con estos pelos #{2}', '{0} eats {1}\'s toast and look at the state of me #{2}', '{0} come a torrada de {1} e eu nesse estado #{2}'),
  ('Sislocura ehhh: {0} vs {1} REACCIÓN yuoooos', 'Thisiscrazy ehhh: {0} vs {1} REACTION osssss', 'Issoéloucura ehhh: {0} vs {1} REAÇÃO osssss'),
  ('{1} cogió y pasó lo que pasó. NO COJA ({0} vs {1})', '{1} grabbed and you saw what happened. DON\'T GRAB ({0} vs {1})', '{1} agarrou e deu no que deu. NÃO AGARRE ({0} vs {1})'),
  ('Lo dije hace mmeses y nadie me creyó: {0} gana a {1}', 'I said it mmonths ago and nobody believed me: {0} beats {1}', 'Eu disse há mmeses e ninguém acreditou: {0} vence {1}'),
  ('Así son las ememea de impredecibless: {0} vs {1}', 'That\'s how unpredictablee the emmay is: {0} vs {1}', 'Assim é o emeemeá de imprevisível: {0} vs {1}'),
  ('{0} vs {1} pero lo cuenta un plátano', '{0} vs {1} but a banana tells it', '{0} vs {1} mas quem conta é uma banana'))
b('v.platano.previa',
  ('Si esto se confirMMA no quiero que pierda ninguno: {0} vs {1}', 'If this gets confirMMed I don\'t want either of them to lose: {0} vs {1}', 'Se isso se confirMMAr não quero que nenhum perca: {0} vs {1}'),
  ('{0} vs {1}: mis predicciones, que van a fallar todas #{2}', '{0} vs {1}: my predictions, all of which will be wrong #{2}', '{0} vs {1}: meus palpites, que vão errar todos #{2}'),
  ('Mmañana {0} vs {1} y yo sin uñas yuosss', 'Tomorrmmow {0} vs {1} and I have no nails left osss', 'Amanhmmã {0} vs {1} e eu sem unhas osss'),
  ('{0} vs {1}: hermano no vea cómo viene esto', '{0} vs {1}: brother you have no idea what\'s coming', '{0} vs {1}: irmão nem imagina o que vem aí'))
b('v.platano.fichaje',
  ('{0} a la {1}: Sislocura ehhh', '{0} to the {1}: Thisiscrazy ehhh', '{0} na {1}: Issoéloucura ehhh'),
  ('{0} ficha por la {1} y yo me entero por el grupo del gimnasio', '{0} signs with the {1} and I find out from the gym group chat', '{0} assina com a {1} e eu fico sabendo pelo grupo da academia'))
b('v.platano.lista',
  ('{1} peleas de la {0} que vi con un plátano en la mano', '{1} {0} fights I watched with a banana in my hand', '{1} lutas da {0} que vi com uma banana na mão'),
  ('TOP {1} momentos de {4} en las ememea (el último me dolió)', 'TOP {1} emmay moments of {4} (the last one hurt)', 'TOP {1} momentos de {4} no emeemeá (o último doeu)'),
  ('{1} veces que alguien cogió y no tenía que coger', '{1} times someone grabbed when they shouldn\'t have', '{1} vezes que alguém agarrou quando não devia'),
  ('Los {1} del {5} que mmás se lo curran por 4 perras', 'The {1} at {5} who work the hardest for peanuts', 'Os {1} do {5} que mmais ralam por quatro trocados'))
b('v.platano.noticias',
  ('Resumen de la semana de la {0} pero contado por un plátano', 'The {0} week in review, but told by a banana', 'Resumo da semana da {0}, mas contado por uma banana'),
  ('¿{2} vs {3} en la {0}? Con la que está cayendo, hermano', '{2} vs {3} in the {0}? With everything going on, brother', '{2} vs {3} na {0}? Com tudo isso acontecendo, irmão'),
  ('Vivo con el miedo de entrar mmañana y que no haya nadie | {2} y {3}', 'I live in fear of logging on tomorrmmow and nobody being there | {2} and {3}', 'Vivo com medo de entrar amanhmmã e não ter ninguém | {2} e {3}'))
b('v.platano.directo',
  ('VELADA DE LA {0} EN DIRECTO con el plátano | {2} vs {3}', '{0} FIGHT NIGHT LIVE with the banana | {2} vs {3}', 'EVENTO DA {0} AO VIVO com a banana | {2} vs {3}'),
  ('EN DIRECTO: {2} vs {3}, yo con la tostada y vosotros en el chat yuoooos', 'LIVE: {2} vs {3}, me with my toast and you in the chat osssss', 'AO VIVO: {2} vs {3}, eu com a torrada e vocês no chat osssss'))
b('c.platano',
  ('No coja', 'Don\'t grab', 'Não agarre'),
  ('Yuoooos', 'Osssss', 'Osssss'),
  ('Cada vez que el plátano dice mmañana me muero', 'Every time the banana says tomorrmmow I die', 'Toda vez que a banana fala amanhmmã eu morro'),
  ('Plátano, haz uno de {0}, que se lo merece', 'Banana, do one on {0}, he deserves it', 'Banana, faz um sobre {0}, ele merece'),
  ('Sislocura ehhh', 'Thisiscrazy ehhh', 'Issoéloucura ehhh'),
  ('El mejor analista de las ememea es un plátano y no hay más que hablar', 'The best emmay analyst is a banana and that\'s that', 'O melhor analista de emeemeá é uma banana e ponto'))
b('x.platano.video',
  ('Vídeo nuevo y mmás largo que nunca: {0} yuoooos', 'New video, lommnger than ever: {0} osssss', 'Vídeo novo e mmais longo do que nunca: {0} osssss'),
  ('Ya está en el canal, no coja: {0}', 'It\'s on the channel, don\'t grab: {0}', 'Já está no canal, não agarre: {0}'),
  ('Mmañana no, ya: {0}', 'Not tomorrmmow, now: {0}', 'Amanhmmã não, já: {0}'))
b('x.platano.normal',
  ('Si esto se confirMMA, no quiero que pierda ninguno. {0} vs {1} #{2}', 'If this gets confirMMed, I don\'t want either to lose. {0} vs {1} #{2}', 'Se isso se confirMMAr, não quero que nenhum perca. {0} vs {1} #{2}'),
  ('Ya lo dije hace mmeses: {1} le va a comer la tostada a {0}', 'I said it mmonths ago: {1} is going to eat {0}\'s toast', 'Eu disse há mmeses: {1} vai comer a torrada de {0}'),
  ('Hermano {0}, no vea cómo la pones también', 'Brother {0}, you have no idea how you put it away too', 'Irmão {0}, nem imagina como você também acerta'),
  ('{0} campeón de la {2} y yo aquí con estos pelos. No coja', '{0} is {2} champion and here I am looking like this. Don\'t grab', '{0} campeão da {2} e eu aqui nesse estado. Não agarre'),
  ('{1} contra {0} y yo ya me estoy preparando la tostada yuosss', '{1} vs {0} and I\'m already making my toast osss', '{1} contra {0} e eu já estou preparando a torrada osss'))
b('x.platano.dia',
  ('Vivo con el miedo de entrar Mmañana a este nuestro sitio de sabiduría de las ememea y que no haya nadie', 'I live in fear of logging on Tomorrmmow to this temple of emmay wisdom and finding nobody here', 'Vivo com medo de entrar Amanhmmã neste nosso templo da sabedoria do emeemeá e não ter ninguém'),
  ('Peleadores de ememea ganando 4 perras. Los de alrededor ganando 10 veces mmás gracias a ellos. Sislocura ehhh', 'Emmay fighters earning peanuts. Everyone around them earning 10 times mmore thanks to them. Thisiscrazy ehhh', 'Lutadores de emeemeá ganhando quatro trocados. Os outros ganhando 10 vezes mmais graças a eles. Issoéloucura ehhh'),
  ('Mmañana hay velada de la {0} y yo con la tostada preparada yuosss', 'Tomorrmmow there\'s a {0} fight night and my toast is ready osss', 'Amanhmmã tem evento da {0} e eu com a torrada pronta osss'),
  ('A calzón quitao, tengo al gato hablando en canarito y de esta guisa yuosss', 'No holding back, I\'ve got the cat talking like a canary and looking like this osss', 'Sem rodeios, tenho o gato falando como um canário e desse jeito osss'),
  ('Un saludo a los que dijeron que esto de las ememea no iba a durar', 'Shout out to everyone who said this emmay thing wouldn\'t last', 'Um salve para quem disse que esse negócio de emeemeá não ia durar'))
b('x.platano.reaccion',
  ('Ya lo dije hace mmeses, pero así son las ememea de impredecibless #{2}', 'I said it mmonths ago, but that\'s how unpredictablee the emmay is #{2}', 'Eu disse há mmeses, mas assim é o emeemeá de imprevisível #{2}'),
  ('{0} le ha comido la tostada a {1}. Yuoooos', '{0} just ate {1}\'s toast. Osssss', '{0} comeu a torrada de {1}. Osssss'),
  ('No coja, {1}. No coja', 'Don\'t grab, {1}. Don\'t grab', 'Não agarre, {1}. Não agarre'),
  ('Sislocura ehhh lo de {0}', 'Thisiscrazy ehhh what {0} did', 'Issoéloucura ehhh o que {0} fez'))


# ── SPANISH MMA ─────────────────────────────────────────────────────────────
# SPANISH MMA (@spanish_mma, la calavera en llamas): cuenta de información del
# MMA español. La pidió el jugador el 15 de diciembre de 2026, como los demás
# creadores, con canal, cuenta y firma. Cómo escribe: «🚨 Breaking!», el
# récord entre paréntesis, «regresa a la jaula para enfrentar a», «en la
# categoría welterweight» (el peso en inglés) y las etiquetas al final entre
# corchetes: «[ #AFL | #MMASPAIN ]». Sobre todo, los españoles.
# Los de los españoles: {0} el español, {1} su récord, {2} el otro, {3} la
# liga, {4} el peso en inglés (sin traducir, como lo escribe él).
b('x.spanishmma.gana',
  ('🚨 Breaking! El español {0} ({1}) se impone a {2} en la {3} y suma una victoria más en la categoría {4}. [ #{3} | #MMASPAIN ]', '🚨 Breaking! Spain\'s {0} ({1}) beats {2} in the {3} and adds another win at {4}. [ #{3} | #MMASPAIN ]', '🚨 Breaking! O espanhol {0} ({1}) vence {2} na {3} e soma mais uma vitória na categoria {4}. [ #{3} | #MMASPAIN ]'),
  ('🚨 Victoria española en la {3}: {0} ({1}) derrota a {2} en la categoría {4}. [ #{3} | #MMASPAIN ]', '🚨 Spanish win in the {3}: {0} ({1}) defeats {2} at {4}. [ #{3} | #MMASPAIN ]', '🚨 Vitória espanhola na {3}: {0} ({1}) derrota {2} na categoria {4}. [ #{3} | #MMASPAIN ]'),
  ('{0} ({1}) no falla: gana a {2} en la {3}. Orgullo nacional en la categoría {4}. [ #{3} | #MMASPAIN ]', '{0} ({1}) delivers: beats {2} in the {3}. National pride at {4}. [ #{3} | #MMASPAIN ]', '{0} ({1}) não falha: vence {2} na {3}. Orgulho nacional na categoria {4}. [ #{3} | #MMASPAIN ]'))
b('x.spanishmma.pierde',
  ('El español {0} ({1}) cae ante {2} en la {3}, en la categoría {4}. Toca levantarse. [ #{3} | #MMASPAIN ]', 'Spain\'s {0} ({1}) falls to {2} in the {3}, at {4}. Time to get back up. [ #{3} | #MMASPAIN ]', 'O espanhol {0} ({1}) cai diante de {2} na {3}, na categoria {4}. Hora de levantar. [ #{3} | #MMASPAIN ]'),
  ('🚨 Derrota de {0} ({1}) frente a {2} en la {3}. Seguiremos informando. [ #{3} | #MMASPAIN ]', '🚨 Loss for {0} ({1}) against {2} in the {3}. More to follow. [ #{3} | #MMASPAIN ]', '🚨 Derrota de {0} ({1}) diante de {2} na {3}. Seguiremos informando. [ #{3} | #MMASPAIN ]'))
# {0} el español, {1} su récord, {2} su puesto, {3} la liga, {4} el peso en inglés.
b('x.spanishmma.ficha',
  ('El español {0} ({1}) es el número {2} de la categoría {4} en la {3}. Ojo a él. [ #{3} | #MMASPAIN ]', 'Spain\'s {0} ({1}) is number {2} at {4} in the {3}. Keep an eye on him. [ #{3} | #MMASPAIN ]', 'O espanhol {0} ({1}) é o número {2} da categoria {4} na {3}. Fiquem de olho. [ #{3} | #MMASPAIN ]'),
  ('🚨 Así está el ranking: {0} ({1}), #{2} del peso {4} en la {3}, sigue apretando arriba. [ #{3} | #MMASPAIN ]', '🚨 Rankings check: {0} ({1}), #{2} at {4} in the {3}, keeps pushing up. [ #{3} | #MMASPAIN ]', '🚨 Assim está o ranking: {0} ({1}), #{2} do peso {4} na {3}, segue apertando lá em cima. [ #{3} | #MMASPAIN ]'),
  ('Nombre a seguir: {0} ({1}), #{2} de la {3} en la categoría {4}. El MMA español viene fuerte. [ #{3} | #MMASPAIN ]', 'Name to watch: {0} ({1}), #{2} in the {3} at {4}. Spanish MMA is coming strong. [ #{3} | #MMASPAIN ]', 'Nome para acompanhar: {0} ({1}), #{2} da {3} na categoria {4}. O MMA espanhol vem forte. [ #{3} | #MMASPAIN ]'))
b('x.spanishmma.normal',
  ('🚨 Breaking! {1} va a por el cinturón de {0} en la {2}. Seguiremos informando. [ #{2} ]', '🚨 Breaking! {1} is going after {0}\'s belt in the {2}. More to follow. [ #{2} ]', '🚨 Breaking! {1} vai atrás do cinturão de {0} na {2}. Seguiremos informando. [ #{2} ]'),
  ('{0} defiende el título de la {2} ante {1}. Os lo contamos todo. [ #{2} | #MMASPAIN ]', '{0} defends the {2} title against {1}. We\'ll tell you everything. [ #{2} | #MMASPAIN ]', '{0} defende o título da {2} diante de {1}. Contamos tudo. [ #{2} | #MMASPAIN ]'))
b('x.spanishmma.dia',
  ('Semana de velada en la {0}. Toda la información del MMA español, aquí. [ #{0} | #MMASPAIN ]', 'Fight week in the {0}. All the Spanish MMA news, right here. [ #{0} | #MMASPAIN ]', 'Semana de evento na {0}. Toda a informação do MMA espanhol, aqui. [ #{0} | #MMASPAIN ]'),
  ('Cartel, resultados y última hora del MMA nacional: en esta cuenta. #MMASPAIN', 'Cards, results and breaking news from Spanish MMA: on this account. #MMASPAIN', 'Card, resultados e última hora do MMA nacional: nesta conta. #MMASPAIN'),
  ('Seguimos de cerca a todos los españoles de la {0}. [ #{0} | #MMASPAIN ]', 'We\'re following every Spaniard in the {0} closely. [ #{0} | #MMASPAIN ]', 'Acompanhamos de perto todos os espanhóis da {0}. [ #{0} | #MMASPAIN ]'))
b('x.spanishmma.reaccion',
  ('🚨 Breaking! {0} se impone a {1} en la {2}. [ #{2} ]', '🚨 Breaking! {0} beats {1} in the {2}. [ #{2} ]', '🚨 Breaking! {0} vence {1} na {2}. [ #{2} ]'),
  ('Resultado: {0} gana a {1} en la {2}. Seguiremos informando. #MMASPAIN', 'Result: {0} beats {1} in the {2}. More to follow. #MMASPAIN', 'Resultado: {0} vence {1} na {2}. Seguiremos informando. #MMASPAIN'))
b('x.spanishmma.broma',
  ('Fin de semana con tres veladas a la vez. Que alguien nos preste otro par de ojos #MMASPAIN', 'Weekend with three fight nights at once. Someone lend us another pair of eyes #MMASPAIN', 'Fim de semana com três eventos ao mesmo tempo. Alguém empresta outro par de olhos #MMASPAIN'),
  ('Hoy tocaba descanso. Mentira, estamos poniendo al día los récords de todos los españoles', 'Today was a rest day. Just kidding, we\'re updating every Spaniard\'s record', 'Hoje era dia de descanso. Mentira, estamos atualizando os cartéis de todos os espanhóis'),
  ('Si hay un español peleando, lo contamos. Aunque sea a las cuatro de la mañana', 'If a Spaniard is fighting, we cover it. Even at four in the morning', 'Se tem um espanhol lutando, a gente conta. Mesmo às quatro da manhã'))
b('x.spanishmma.video',
  ('Nuevo vídeo en el canal: {0} #MMASPAIN', 'New video on the channel: {0} #MMASPAIN', 'Vídeo novo no canal: {0} #MMASPAIN'),
  ('🚨 Ya disponible en el canal: {0}', '🚨 Now up on the channel: {0}', '🚨 Já disponível no canal: {0}'))
b('v.spanishmma.pelea',
  ('BREAKING: {0} gana a {1} en la {2} | MMA español', 'BREAKING: {0} beats {1} in the {2} | Spanish MMA', 'BREAKING: {0} vence {1} na {2} | MMA espanhol'),
  ('RESULTADO: {0} vs {1} en la {2} #MMASPAIN', 'RESULT: {0} vs {1} in the {2} #MMASPAIN', 'RESULTADO: {0} vs {1} na {2} #MMASPAIN'))
b('v.spanishmma.previa',
  ('{0} regresa a la jaula para enfrentar a {1} en la {2}', '{0} returns to the cage to face {1} in the {2}', '{0} volta ao cage para enfrentar {1} na {2}'),
  ('PREVIA: {0} vs {1} | {2} #MMASPAIN', 'PREVIEW: {0} vs {1} | {2} #MMASPAIN', 'PRÉVIA: {0} vs {1} | {2} #MMASPAIN'))
b('v.spanishmma.fichaje',
  ('BREAKING: {0} firma con la {1}', 'BREAKING: {0} signs with the {1}', 'BREAKING: {0} assina com a {1}'),
  ('{0} da el salto a la {1} | MMA español', '{0} makes the jump to the {1} | Spanish MMA', '{0} dá o salto para a {1} | MMA espanhol'))
b('v.spanishmma.noticias',
  ('Toda la actualidad del MMA español: {2}, {3} y la {0}', 'All the Spanish MMA news: {2}, {3} and the {0}', 'Toda a atualidade do MMA espanhol: {2}, {3} e a {0}'),
  ('ÚLTIMA HORA de la {0}: {2} y {3} #MMASPAIN', 'BREAKING from the {0}: {2} and {3} #MMASPAIN', 'ÚLTIMA HORA da {0}: {2} e {3} #MMASPAIN'))
b('v.spanishmma.perfil',
  ('Conoce a {0}: el que pelea en la {2}', 'Meet {0}: the one fighting in the {2}', 'Conheça {0}: quem luta na {2}'),
  ('{0}, de los carteles pequeños a la {2} | MMA español', '{0}, from small cards to the {2} | Spanish MMA', '{0}, dos eventos pequenos à {2} | MMA espanhol'))
b('c.spanishmma',
  ('La mejor cuenta de MMA español, sin duda', 'The best Spanish MMA account, no doubt', 'A melhor conta de MMA espanhol, sem dúvida'),
  ('Gracias por apoyar siempre a los nuestros', 'Thanks for always backing our guys', 'Obrigado por sempre apoiar os nossos'),
  ('Vamos {0}, a por todas', 'Let\'s go {0}, all the way', 'Vamos {0}, com tudo'),
  ('Siempre los primeros con la información', 'Always first with the news', 'Sempre os primeiros com a informação'))

# ── TUITS DE BROMA Y DEL DÍA A DÍA ──────────────────────────────────────────
# El jugador (diciembre de 2026): que los creadores también pongan tuits
# normales y chistes, no solo de peleas. Sin huecos.
b('x.mmarc.broma',
  ('Llevo tres horas eligiendo la miniatura. El vídeo lo hice en una', 'Three hours choosing the thumbnail. The video took one', 'Três horas escolhendo a miniatura. O vídeo levou uma'),
  ('Mi novia dice que hablo de MMA hasta dormido. Mentira, solo de rankings', 'My girlfriend says I talk MMA in my sleep. Not true, only rankings', 'Minha namorada diz que falo de MMA dormindo. Mentira, só de rankings'),
  ('Abro el editor para un vídeo de diez minutos. Salen cuarenta. Como siempre', 'I open the editor for a ten-minute video. It ends up forty. As always', 'Abro o editor para um vídeo de dez minutos. Saem quarenta. Como sempre'),
  ('Lo que más me cuesta del canal no es editar: es no hacer spoiler en los títulos', 'The hardest part of the channel isn\'t editing: it\'s not spoiling it in the titles', 'O mais difícil do canal não é editar: é não dar spoiler nos títulos'),
  ('Hoy no hay vídeo. Hoy hay siesta. Mañana volvemos', 'No video today. Today is nap day. Back tomorrow', 'Hoje não tem vídeo. Hoje tem soneca. Amanhã voltamos'))
b('x.sinlimites.broma',
  ('Encuesta: ¿qué es peor, un combate nulo o que se te corte la emisión en el tercero?', 'Poll: what\'s worse, a draw or your stream cutting out in the third?', 'Enquete: o que é pior, um empate ou a transmissão cair no terceiro?'),
  ('Mi gato ha visto más peleas que muchos analistas. Y opina menos', 'My cat has watched more fights than many analysts. And says less', 'Meu gato viu mais lutas que muitos analistas. E opina menos'),
  ('Si os digo cuántas pestañas de estadísticas tengo abiertas ahora mismo, no me creéis', 'If I told you how many stats tabs I have open right now, you wouldn\'t believe me', 'Se eu disser quantas abas de estatísticas tenho abertas agora, vocês não acreditam'),
  ('Dato que nadie pidió: hoy he dormido cinco horas por culpa de una velada', 'Fact nobody asked for: I slept five hours today because of a fight night', 'Dado que ninguém pediu: dormi cinco horas hoje por causa de um evento'),
  ('Responded con un emoji cómo llegáis al lunes', 'Reply with an emoji: how are you getting to Monday', 'Respondam com um emoji como vocês chegam na segunda'))
b('x.diegoortiz.broma',
  ('Hermanitos, he intentado hacer un mataleón a mi almohada. Ha ganado ella', 'Brothers, I tried a rear-naked choke on my pillow. The pillow won', 'Irmãos, tentei um mata-leão no meu travesseiro. Ele ganhou'),
  ('Café, libreta y una velada por delante. Esto es felicidad', 'Coffee, notebook and a fight night ahead. That\'s happiness', 'Café, caderno e um evento pela frente. Isso é felicidade'),
  ('Mi madre me pregunta cuándo voy a pelear yo. Mamá, yo hablo, ellos pelean', 'My mum asks when I\'m going to fight. Mum, I talk, they fight', 'Minha mãe pergunta quando eu vou lutar. Mãe, eu falo, eles lutam'),
  ('Hoy toca descanso. Mentira, estoy viendo peleas antiguas', 'Rest day today. Just kidding, I\'m watching old fights', 'Hoje é descanso. Mentira, estou vendo lutas antigas'),
  ('Gracias por los mensajes, familia. Leo todos, aunque tarde', 'Thanks for the messages, family. I read them all, even if late', 'Obrigado pelas mensagens, família. Leio todas, mesmo que demore'))
b('x.cesaralonso.broma',
  ('Pierna día. Mañana bajar escaleras va a ser un deporte de riesgo', 'Leg day. Tomorrow going downstairs will be an extreme sport', 'Dia de perna. Amanhã descer escada vai ser esporte radical'),
  ('Explicar una técnica en vídeo: 3 minutos. Grabarla bien: 3 horas', 'Explaining a technique on video: 3 minutes. Filming it right: 3 hours', 'Explicar uma técnica em vídeo: 3 minutos. Gravar direito: 3 horas'),
  ('Hoy un chaval de 16 me ha barrido en el tatami. El futuro viene fuerte', 'A 16-year-old swept me on the mats today. The future is coming strong', 'Hoje um moleque de 16 me raspou no tatame. O futuro vem forte'),
  ('Consejo gratis: el estiramiento que no haces hoy lo pagas a los 40', 'Free advice: the stretch you skip today you pay for at 40', 'Conselho grátis: o alongamento que você não faz hoje você paga aos 40'),
  ('El kimono huele a victoria. Bueno, a victoria no exactamente', 'The gi smells like victory. Well, not exactly victory', 'O kimono cheira a vitória. Bom, não exatamente vitória'))
b('x.luisrodriguez.broma',
  ('Tengo una exclusiva... de que hoy no tengo exclusiva', 'I\'ve got an exclusive... that I have no exclusive today', 'Tenho uma exclusiva... de que hoje não tenho exclusiva'),
  ('El teléfono echa humo esta semana. Paciencia, que todo llega', 'My phone is on fire this week. Patience, everything comes', 'O telefone está pegando fogo esta semana. Paciência, tudo chega'),
  ('Madrugón para una entrevista. El café va por el tercero', 'Early start for an interview. On my third coffee', 'Acordei cedo para uma entrevista. Já estou no terceiro café'),
  ('Lo bonito de este trabajo: hoy un peleador me ha dado las gracias por contar su historia', 'The beauty of this job: a fighter thanked me today for telling his story', 'O bonito deste trabalho: hoje um lutador me agradeceu por contar a história dele'),
  ('Fin de semana de velada y de no ver la luz del sol. Como debe ser', 'Fight weekend and no sunlight. As it should be', 'Fim de semana de evento e sem ver a luz do sol. Como deve ser'))
b('x.doberdan.broma',
  ('Hoy me han reconocido en el súper. Me han preguntado por una pelea. Me he dejado la compra', 'Got recognised at the supermarket today. They asked about a fight. I forgot my shopping', 'Hoje me reconheceram no mercado. Perguntaram de uma luta. Esqueci as compras'),
  ('Entrevista de una hora. Me quedo con los diez minutos de después, sin cámara', 'One-hour interview. The best part was the ten minutes after, off camera', 'Entrevista de uma hora. Fico com os dez minutos depois, sem câmera'),
  ('Doberdan sin velada el sábado es como un perro sin parque', 'Doberdan without a Saturday fight night is like a dog without a park', 'Doberdan sem evento no sábado é como cachorro sem parque'),
  ('Lo de grabar con el micro apagado ya me ha pasado dos veces. No habrá tercera', 'Recording with the mic off has happened to me twice. There won\'t be a third', 'Gravar com o microfone desligado já aconteceu duas vezes. Não vai ter terceira'),
  ('Un abrazo a los que me escribís a las tantas. Os leo', 'A hug to everyone who writes to me in the middle of the night. I read you', 'Um abraço para quem me escreve de madrugada. Eu leio'))
b('x.platano.broma',
  ('Me he comprado una báscula y me dice que estoy en el peso de la tostada. No coja', 'Bought a scale and it says I\'m in toast-weight. Don\'t grab', 'Comprei uma balança e ela diz que estou no peso torrada. Não agarre'),
  ('Mmañana empiezo el campamento. El de la siesta yuosss', 'Tomorrmmow I start camp. Nap camp osss', 'Amanhmmã começo o camp. O da soneca osss'),
  ('Si me veis amarillo es que es mi color natural. Sislocura ehhh', 'If you see me yellow, that\'s my natural colour. Thisiscrazy ehhh', 'Se me virem amarelo é minha cor natural. Issoéloucura ehhh'),
  ('Las ememea me han dado todo. Bueno, todo menos dormir', 'Emmay has given me everything. Well, everything but sleep', 'O emeemeá me deu tudo. Bom, tudo menos dormir'),
  ('Hoy me han pelado. Literal. Yuoooos', 'Got peeled today. Literally. Osssss', 'Hoje me descascaram. Literal. Osssss'))
b('x.zurawski.broma',
  ('Rodé con un azul que pesaba 100 kilos. Sigo vivo, más o menos', 'Rolled with a 100-kilo blue belt. Still alive, more or less', 'Rolei com um faixa azul de 100 quilos. Sigo vivo, mais ou menos'),
  ('En el partido de fútbol del domingo intenté un derribo. Tarjeta amarilla', 'Tried a takedown in Sunday\'s football match. Yellow card', 'Tentei uma queda no futebol de domingo. Cartão amarelo'),
  ('Mi profe de BJJ dice que respire. Lo intento, pero tengo a uno encima', 'My BJJ coach says breathe. I\'m trying, but there\'s a guy on top of me', 'Meu professor de BJJ diz para respirar. Estou tentando, mas tem um cara em cima'),
  ('Velada el sábado y partido el domingo. Que nadie me llame este finde', 'Fight night Saturday and a match Sunday. Nobody call me this weekend', 'Evento no sábado e jogo no domingo. Ninguém me liga neste fim de semana'),
  ('Lo mejor del tatami: llegas con un mal día y sales con una sonrisa (y un moratón)', 'Best thing about the mats: you arrive with a bad day and leave with a smile (and a bruise)', 'O melhor do tatame: você chega com um dia ruim e sai com um sorriso (e um roxo)'))

# ── MÁS DE CADA CREADOR ─────────────────────────────────────────────────────
# De sus canales y sus publicaciones (11 de diciembre de 2026): cómo titulan y
# cómo escriben, sin copiar los suyos y con nombres del mundo del juego. Lo
# que no va en el juego (política, religión, apuestas, sustancias), fuera.

# MMARC: listas con mayúsculas en cada palabra, el evento como documental,
# «Amigos», «gente», «HISTORIA», las acreditaciones y el directo con el chat.
mas('v.mmarc.lista',
  ('Las {1} Peores Estrategias en la Historia de la {0}', 'The {1} Worst Game Plans in {0} History', 'As {1} Piores Estratégias da História da {0}'),
  ('{1} Momentos de la {0} que se Convirtieron en MEMES', '{1} {0} Moments That Became MEMES', '{1} Momentos da {0} que Viraram MEMES'),
  ('{1} Peleadores Que Pasaron de Odiados a Amados ({0})', '{1} Fighters Who Went From Hated to Loved ({0})', '{1} Lutadores Que Passaram de Odiados a Amados ({0})'),
  ('{1} Invictos Que Perdieron El "0" Brutalmente ({0})', '{1} Unbeaten Fighters Who Lost Their "0" Brutally ({0})', '{1} Invictos Que Perderam o "0" Brutalmente ({0})'),
  ('Los {1} Mejores Debuts en la Historia de la {0}', 'The {1} Best Debuts in {0} History', 'As {1} Melhores Estreias da História da {0}'),
  ('{1} Peleadores que Ganaron con el Estilo del Rival ({0})', '{1} Fighters Who Won With Their Opponent\'s Style ({0})', '{1} Lutadores que Venceram com o Estilo do Rival ({0})'),
  ('Las {1} Mejores Trilogías en la Historia de la {0}', 'The {1} Best Trilogies in {0} History', 'As {1} Melhores Trilogias da História da {0}'),
  ('{1} Momentos Que Rompieron el Corazón de los Fans ({0})', '{1} Moments That Broke the Fans\' Hearts ({0})', '{1} Momentos Que Partiram o Coração dos Fãs ({0})'))
mas('v.mmarc.pelea',
  ('{0} DESTRUYE a {1} | RESUMEN {2}', '{0} DESTROYS {1} | {2} RECAP', '{0} DESTRÓI {1} | RESUMO {2}'),
  ('{0} vs {1} | Un Evento Histórico (Documental)', '{0} vs {1} | A Historic Event (Documentary)', '{0} vs {1} | Um Evento Histórico (Documentário)'),
  ('PELEAS POR HACER TRAS {0} vs {1}', 'FIGHTS TO MAKE AFTER {0} vs {1}', 'LUTAS PARA FAZER DEPOIS DE {0} vs {1}'))
mas('x.mmarc.normal',
  ('{1}, VAMOS A POR TI. {0}, TUS DÍAS ESTÁN CONTADOS AMIGO', '{1}, WE\'RE COMING FOR YOU. {0}, YOUR DAYS ARE NUMBERED MY FRIEND', '{1}, VAMOS COM TUDO. {0}, SEUS DIAS ESTÃO CONTADOS AMIGO'),
  ('Horarios confirmados: el careo de {0} y {1} esta semana. Lo vemos en mi canal con todos los panas del chat', 'Times confirmed: {0} and {1} face off this week. We\'ll watch it on my channel with everyone in the chat', 'Horários confirmados: a encarada de {0} e {1} nesta semana. A gente assiste no meu canal com a galera do chat'))
mas('x.mmarc.dia',
  ('DECIDME VUESTRAS OPINIONES IMPOPULARES PARA QUE ENTREN EN MI PRÓXIMO VÍDEO!', 'TELL ME YOUR UNPOPULAR OPINIONS SO THEY MAKE IT INTO MY NEXT VIDEO!', 'ME DIGAM SUAS OPINIÕES IMPOPULARES PARA ENTRAREM NO MEU PRÓXIMO VÍDEO!'),
  ('Amigos, tengo algo que contaros... ¡La {0} me ha ACREDITADO para la próxima gran velada! Sueño cumplido', 'Friends, I have something to tell you... The {0} has given me a PRESS PASS for the next big night! Dream come true', 'Amigos, tenho algo para contar... A {0} me CREDENCIOU para o próximo grande evento! Sonho realizado'),
  ('Ya os voy avisando gente...', 'Just giving you a heads-up, folks...', 'Já vou avisando, galera...'))
mas('x.mmarc.reaccion',
  ('{0} AND STILL! Mi peleador favorito hasta el final de los tiempos', '{0} AND STILL! My favourite fighter until the end of time', '{0} AND STILL! Meu lutador favorito até o fim dos tempos'),
  ('HISTORIA, AMIGOS. {0}', 'HISTORY, FRIENDS. {0}', 'HISTÓRIA, AMIGOS. {0}'))

# MMA Sin Límites: historias de peleadores en vídeos cortos, retos («el vídeo
# se acaba cuando...»), resúmenes de la semana y sus premios del año; en sus
# publicaciones, preguntas a la gente y la cuenta atrás del evento.
mas('v.sinlimites.historia',
  ('{2}: Una Vida de Desgracias', '{2}: A Life of Misfortune', '{2}: Uma Vida de Desgraças'),
  ('De la nada a la {0}: La Salvaje historia de {2}', 'From nothing to the {0}: The Wild story of {2}', 'Do nada à {0}: A história Selvagem de {2}'),
  ('Él es {2}, el peleador MÁS MEDIÁTICO de la {0}', 'This is {2}, the {0}\'s MOST FAMOUS fighter', 'Este é {2}, o lutador MAIS MIDIÁTICO da {0}'))
mas('v.sinlimites.lista',
  ('EL VÍDEO SE ACABA CUANDO SALGA ALGUIEN MEJOR QUE {2}', 'THE VIDEO ENDS WHEN SOMEONE BETTER THAN {2} SHOWS UP', 'O VÍDEO ACABA QUANDO APARECER ALGUÉM MELHOR QUE {2}'),
  ('¿Quién Tiene Mejor Carrera Que {2}?', 'Who Has a Better Career Than {2}?', 'Quem Tem Carreira Melhor Que {2}?'),
  ('RESPONDO a los HATERS de {2}!', 'I ANSWER {2}\'s HATERS!', 'RESPONDO aos HATERS de {2}!'),
  ('LLEGAN LOS MMA SIN LÍMITES AWARDS! Lo mejor de la {0}', 'THE MMA SIN LÍMITES AWARDS ARE HERE! The best of the {0}', 'CHEGAM OS MMA SIN LÍMITES AWARDS! O melhor da {0}'))
mas('x.sinlimites.normal',
  ('Contando los días para esta salvajada de evento. {0} vs {1} #{2}', 'Counting the days to this wild event. {0} vs {1} #{2}', 'Contando os dias para esse evento selvagem. {0} vs {1} #{2}'),
  ('Casi un año sin pisar la jaula {1}, y nada programado a día de hoy. ¿Qué pasa con él?', '{1} almost a year out of the cage, and nothing booked as of today. What\'s going on with him?', '{1} quase um ano sem pisar na jaula, e nada marcado até hoje. O que está acontecendo com ele?'),
  ('Mis predicciones para la próxima de la {2}. {0} o {1}, ¿vosotros qué decís?', 'My predictions for the next {2} card. {0} or {1}, what do you say?', 'Meus palpites para o próximo da {2}. {0} ou {1}, o que vocês dizem?'))
mas('x.sinlimites.reaccion',
  ('{0} ha demostrado que sigue siendo élite. Ahora bien: me sirve como pelea de leyendas, no como pelea por el título', '{0} proved he\'s still elite. That said: it works for me as a legends fight, not as a title fight', '{0} mostrou que segue sendo elite. Agora: serve como luta de lendas, não como luta pelo título'),
  ('{1} suma otra derrota. Hace unos años lo raro era que perdiera; hoy nos preguntamos cómo ganaba. ¿Qué sigue para él?', '{1} adds another loss. A few years ago a loss was the anomaly; today we wonder how he used to win. What\'s next for him?', '{1} soma outra derrota. Há alguns anos o estranho era ele perder; hoje a gente se pergunta como ganhava. O que vem para ele?'),
  ('¿Cómo os sentís tras la caída de {1}?', 'How are you feeling after {1}\'s fall?', 'Como vocês estão depois da queda de {1}?'))

# Diego Ortiz: narra las veladas en directo en su canal («¿QUIÉN GANA?»,
# «te espero en la narración»), predicciones y entrevistas tras las peleas;
# en X, exclamaciones dobles y «hermanitos».
b('v.diegoortiz.directo',
  ('NARRACIÓN EN DIRECTO: {2} vs {3} | Velada de la {0}', 'LIVE COMMENTARY: {2} vs {3} | {0} fight night', 'NARRAÇÃO AO VIVO: {2} vs {3} | Evento da {0}'),
  ('¿QUIÉN GANA? Narramos {2} vs {3} en directo!!', 'WHO WINS? We call {2} vs {3} live!!', 'QUEM VENCE? Narramos {2} vs {3} ao vivo!!'),
  ('LA {0} EN DIRECTO con Diego Ortiz El Matador | {2} vs {3}', 'THE {0} LIVE with Diego Ortiz El Matador | {2} vs {3}', 'A {0} AO VIVO com Diego Ortiz El Matador | {2} vs {3}'))
mas('v.diegoortiz.previa',
  ('Por qué {0} VA A PERDER ante {1}: Previa y Pronósticos', 'Why {0} IS GOING TO LOSE to {1}: Preview and Predictions', 'Por que {0} VAI PERDER para {1}: Prévia e Palpites'),
  ('{0} Vs {1}: Nadie esperaba esta PREDICCIÓN', '{0} Vs {1}: Nobody expected this PREDICTION', '{0} Vs {1}: Ninguém esperava este PALPITE'))
mas('x.diegoortiz.normal',
  ('¿QUIÉN GANA? Este sábado no te pierdas la narración de {0} vs {1} en el canal!!', 'WHO WINS? Don\'t miss the commentary of {0} vs {1} on the channel this Saturday!!', 'QUEM VENCE? Neste sábado não perca a narração de {0} vs {1} no canal!!'),
  ('¿CUENTO CONTIGO? NARRAREMOS DE NUEVO a {0} y TIENES que ESTAR como siempre!!', 'CAN I COUNT ON YOU? WE\'RE CALLING {0} AGAIN and YOU HAVE to BE THERE as always!!', 'POSSO CONTAR CONTIGO? VAMOS NARRAR {0} DE NOVO e VOCÊ PRECISA ESTAR como sempre!!'))
mas('x.diegoortiz.dia',
  ('En horas te espero en la narración, hermanito!!', 'See you in a few hours for the commentary, brother!!', 'Em algumas horas te espero na narração, irmão!!'),
  ('Amenazo con perder la garganta este sábado. Balonazos cordiales!!', 'I threaten to lose my voice this Saturday. Warm regards!!', 'Ameaço perder a voz neste sábado. Abraços cordiais!!'))

# Cesar Alonso: pelea y entrena con quien entrevista, retos de combate,
# defensa personal, pódcast con peleadores y sus clases fuera.
mas('v.cesaralonso.tecnica',
  ('COMBATE con {2} Por Segunda Vez', 'FIGHT with {2} For the Second Time', 'LUTA com {2} Pela Segunda Vez'),
  ('La REALIDAD de cómo DEFENDERTE en la CALLE', 'The REALITY of how to DEFEND YOURSELF on the STREET', 'A REALIDADE de como SE DEFENDER na RUA'),
  ('STREET COMBAT CHALLENGE #{1}', 'STREET COMBAT CHALLENGE #{1}', 'STREET COMBAT CHALLENGE #{1}'),
  ('PODCAST con {2} | "MI SUEÑO ES GANAR CINTURONES"', 'PODCAST with {2} | "MY DREAM IS TO WIN BELTS"', 'PODCAST com {2} | "MEU SONHO É GANHAR CINTURÕES"'),
  ('Me ENTRENA un TOP 10 de la {0} | {2} me ENSEÑA su TÉCNICA SECRETA', 'A {0} TOP 10 TRAINS ME | {2} TEACHES ME his SECRET TECHNIQUE', 'Um TOP 10 da {0} me TREINA | {2} me ENSINA sua TÉCNICA SECRETA'),
  ('PELEO contra {2} (TOP 15 de la {0}) + VLOG', 'I FIGHT {2} ({0} TOP 15) + VLOG', 'LUTO contra {2} (TOP 15 da {0}) + VLOG'))
mas('x.cesaralonso.dia',
  ('Hoy dando una clase fuera. Qué buen ambiente', 'Teaching a class away from home today. Great atmosphere', 'Hoje dando uma aula fora. Que clima bom'),
  ('Nos adentramos en la defensa personal! Vídeo pronto', 'We\'re diving into self-defense! Video soon', 'Vamos entrar na defesa pessoal! Vídeo em breve'))

# Luis Rodríguez: entrevistas con la frase del peleador entre comillas y en
# mayúsculas, el siguiente paso de su carrera y sus hashtags.
mas('v.luisrodriguez.previa',
  ('ENTREVISTA a {0}: "Si GANO a {1}, mi SIGUIENTE PELEA ES POR EL TÍTULO" | #{2}', 'INTERVIEW with {0}: "If I BEAT {1}, my NEXT FIGHT IS FOR THE TITLE" | #{2}', 'ENTREVISTA com {0}: "Se eu VENCER {1}, minha PRÓXIMA LUTA É PELO TÍTULO" | #{2}'),
  ('"MI PELEA con {1} NO VA A PASAR DEL PRIMER ASALTO" | ENTREVISTA a {0}', '"MY FIGHT with {1} WON\'T GO PAST THE FIRST ROUND" | INTERVIEW with {0}', '"MINHA LUTA com {1} NÃO VAI PASSAR DO PRIMEIRO ROUND" | ENTREVISTA com {0}'),
  ('ENTREVISTO a {0} ANTES de la {2}: "TIENEN MIEDO a COMPETIR con un PELEADOR COMO YO"', 'I INTERVIEW {0} BEFORE the {2}: "THEY\'RE AFRAID to COMPETE with a FIGHTER LIKE ME"', 'ENTREVISTO {0} ANTES da {2}: "TÊM MEDO de COMPETIR com um LUTADOR COMO EU"'))
mas('v.luisrodriguez.fichaje',
  ('{0}: "NO VENGO A EXIGIR, VENGO A GANARME LO QUE ES MÍO" | Su FICHAJE por la {1}', '{0}: "I\'M NOT HERE TO DEMAND, I\'M HERE TO EARN WHAT\'S MINE" | His SIGNING with the {1}', '{0}: "NÃO VENHO EXIGIR, VENHO CONQUISTAR O QUE É MEU" | Sua CONTRATAÇÃO pela {1}'),)
mas('v.luisrodriguez.perfil',
  ('VLOG | Nuestro VIAJE con {0} y UN DÍA CONMIGO #MMA', 'VLOG | Our TRIP with {0} and A DAY WITH ME #MMA', 'VLOG | Nossa VIAGEM com {0} e UM DIA COMIGO #MMA'),
  ('{0}: "CADA PASO QUE DOY tiene un DESTINO y es la {2}"', '{0}: "EVERY STEP I TAKE has a DESTINATION and it\'s the {2}"', '{0}: "CADA PASSO QUE DOU tem um DESTINO e é a {2}"'))
mas('x.luisrodriguez.dia',
  ('Acabo de apoyar a un creador pequeño de MMA. Hay que cuidarnos entre nosotros', 'Just backed a small MMA creator. We have to look out for each other', 'Acabei de apoiar um criador pequeno de MMA. Temos que cuidar uns dos outros'),)

# El_doberdan: entrevistas exclusivas «sin filtros», la última hora en
# mayúsculas y, en sus publicaciones, emojis, la pregunta a la gente y una
# ristra de almohadillas.
mas('v.doberdan.noticias',
  ('NUEVA INFORMACIÓN DE {2} VS {3}', 'NEW INFORMATION ON {2} VS {3}', 'NOVA INFORMAÇÃO SOBRE {2} VS {3}'),
  ('¿QUÉ PASA CON {2}? Hablemos claro', 'WHAT\'S GOING ON WITH {2}? Let\'s be clear', 'O QUE ESTÁ ACONTECENDO COM {2}? Vamos falar claro'),
  ('CUÁNDO Y DÓNDE SERÁ EL REGRESO DE {2}', 'WHEN AND WHERE {2} WILL RETURN', 'QUANDO E ONDE SERÁ A VOLTA DE {2}'))
mas('v.doberdan.perfil',
  ('De la nada a la {2}: la historia real de {0} | Entrevista exclusiva', 'From nothing to the {2}: the real story of {0} | Exclusive interview', 'Do nada à {2}: a história real de {0} | Entrevista exclusiva'),
  ('¿La {1} protege a {0}? Su entrenador responde SIN FILTROS', 'Is the {1} protecting {0}? His coach answers UNFILTERED', 'A {1} protege {0}? O treinador responde SEM FILTROS'))
mas('x.doberdan.normal',
  ('{0} levanta la voz: asegura que tiene más armas que {1}. ¿Quién crees que se lo llevaría? Déjame tu predicción en los comentarios #MMA #{2}', '{0} speaks up: he says he has more weapons than {1}. Who do you think would take it? Leave your prediction in the comments #MMA #{2}', '{0} levanta a voz: garante que tem mais armas que {1}. Quem você acha que levaria? Deixe seu palpite nos comentários #MMA #{2}'),
  ('¿{0} TIENE MIEDO de {1}? Se lo pregunté sin filtros. Entrevista completa en el canal #MMA #Entrevista #SinFiltros', 'IS {0} AFRAID of {1}? I asked him, no filter. Full interview on the channel #MMA #Interview #NoFilter', '{0} TEM MEDO de {1}? Perguntei sem filtros. Entrevista completa no canal #MMA #Entrevista #SemFiltros'))
mas('x.doberdan.reaccion',
  ('"Sudor, sangre y voluntad". {0} gana a {1} #MMA #{2}', '"Sweat, blood and will". {0} beats {1} #MMA #{2}', '"Suor, sangue e vontade". {0} vence {1} #MMA #{2}'),
  ('¿{0} se ganará su sitio o solo habla de más? #MMA #Motivación', 'Will {0} earn his place or is he all talk? #MMA #Motivation', '{0} vai conquistar seu lugar ou só fala demais? #MMA #Motivação'))


# ── LOS CREADORES, MÁS PARECIDOS A COMO SON (17 de diciembre de 2026) ───────
# El jugador: "investiga como suele publicar y como habla cada uno para que sea
# igual que en la vida real y añade más variedad de títulos, publicaciones y
# miniaturas, muchas más". De sus canales y de sus cuentas de X ese día: se
# imita cómo titulan y escriben, no se copia nada suyo, y solo salen nombres
# del mundo del juego. Fuera lo que no va en el juego (política, religión,
# apuestas, sustancias, marcas). Los huecos, los de arriba con la misma clave.
# Las claves `m.<canal>` son las palabras de miniatura de cada uno: las usa a
# veces en lugar de las de todos (`Tubo._nuevo`).
def anade(clave, *frases):
    B.setdefault(clave, []).extend(frases)


# MMARC: Mayúsculas en Cada Palabra, el evento como documental, «BOOM!»,
# «SE VIENE!», «LO HIZO:», «Se acaba de liar:», «Esto no me lo esperaba...»,
# sus formatos fijos (Opiniones Impopulares, MMARC AWARDS, Decisiones
# Imposibles, Q&A de miembros) y en X «AND STILL!», «HISTORIA, AMIGOS», los
# panas del chat y «Ya os voy avisando gente…».
anade('v.mmarc.lista',
  ('Vuestras Opiniones Impopulares Sobre la {0}', 'Your Unpopular Opinions About the {0}', 'Suas Opiniões Impopulares Sobre a {0}'),
  ('MMARC AWARDS🏆 Lo Mejor y lo Peor de {4}', 'MMARC AWARDS🏆 The Best and Worst of {4}', 'MMARC AWARDS🏆 O Melhor e o Pior de {4}'),
  ('DECISIONES IMPOSIBLES DE LA {0} #{1}', 'IMPOSSIBLE {0} DECISIONS #{1}', 'DECISÕES IMPOSSÍVEIS DA {0} #{1}'),
  ('{1} Récords de la {0} Que NUNCA Se Romperán', '{1} {0} Records That Will NEVER Be Broken', '{1} Recordes da {0} Que NUNCA Serão Quebrados'),
  ('Lo MEJOR y lo PEOR del {5}', 'The BEST and WORST of {5}', 'O MELHOR e o PIOR do {5}'),
  ('Peleadores ANTES y DESPUÉS de Enfrentarse a {2}', 'Fighters BEFORE and AFTER Facing {2}', 'Lutadores ANTES e DEPOIS de Enfrentar {2}'),
  ('{1} Momentos de {2} que se Convirtieron en MEMES', '{1} {2} Moments That Became MEMES', '{1} Momentos de {2} que Viraram MEMES'),
  ('PELEAS POR HACER TRAS LA ÚLTIMA VELADA DE LA {0}!', 'FIGHTS TO MAKE AFTER THE LATEST {0} CARD!', 'LUTAS A FAZER DEPOIS DO ÚLTIMO EVENTO DA {0}!'),
  ('Todos Los Campeones del {5} de la {0}', 'Every {0} {5} Champion', 'Todos os Campeões do {5} da {0}'),
  ('ESTE EVENTO NO TIENE NINGÚN SENTIDO: {2} vs {3}', 'THIS EVENT MAKES NO SENSE: {2} vs {3}', 'ESTE EVENTO NÃO FAZ NENHUM SENTIDO: {2} vs {3}'),
  ('La Mejor Pelea de Cada Mes en la {0}', 'The Best Fight of Every Month in the {0}', 'A Melhor Luta de Cada Mês na {0}'),
  ('Q&A MIEMBROS: {2}, {3} y Vuestras Preguntas', 'MEMBERS Q&A: {2}, {3} and Your Questions', 'Q&A MEMBROS: {2}, {3} e Suas Perguntas'),
  ('Las {1} Peores Decisiones de la Historia de la {0}', 'The {1} Worst Decisions in {0} History', 'As {1} Piores Decisões da História da {0}'),
  ('Peleadores Que Se Retiraron DEMASIADO Pronto', 'Fighters Who Retired WAY Too Soon', 'Lutadores Que Se Aposentaram CEDO DEMAIS'))
anade('v.mmarc.pelea',
  ('BOOM! {0} lo HIZO contra {1}', 'BOOM! {0} DID IT against {1}', 'BOOM! {0} CONSEGUIU contra {1}'),
  ('Esto no me lo esperaba... {0} vs {1}', 'I did not see this coming... {0} vs {1}', 'Eu não esperava isso... {0} vs {1}'),
  ('PELEAS POR HACER TRAS {0} vs {1}!', 'FIGHTS TO MAKE AFTER {0} vs {1}!', 'LUTAS A FAZER DEPOIS DE {0} vs {1}!'),
  ('{2}: {0} vs {1} | Una Noche Histórica (Documental)', '{2}: {0} vs {1} | A Historic Night (Documentary)', '{2}: {0} vs {1} | Uma Noite Histórica (Documentário)'),
  ('Se acaba de liar: {0} y {1} en la {2}', 'It just kicked off: {0} and {1} in the {2}', 'Acabou de pegar fogo: {0} e {1} na {2}'),
  ('Hasta aquí hemos llegado, {1}...', 'This is where it ends, {1}...', 'Chegamos até aqui, {1}...'),
  ('{0} vs {1} | RESUMEN de la Pelea Que Nadie Vio Venir', '{0} vs {1} | RECAP of the Fight Nobody Saw Coming', '{0} vs {1} | RESUMO da Luta Que Ninguém Viu Chegar'))
anade('v.mmarc.tuyo',
  ('LO HIZO: {0} y la {1} ya No Pueden Ignorarlo', 'HE DID IT: {0}, and the {1} Can No Longer Ignore It', 'ELE CONSEGUIU: {0}, e a {1} Já Não Pode Ignorar'),
  ('SE VIENE! El Momento de {0} en la {1}', "IT'S COMING! {0}'s Moment in the {1}", 'VEM AÍ! O Momento de {0} na {1}'))
anade('x.mmarc.video',
  ('🟣Vídeo nuevo! {0}', '🟣New video! {0}', '🟣Vídeo novo! {0}'),
  ('SE VIENE! {0}', "IT'S COMING! {0}", 'VEM AÍ! {0}'),
  ('Ya os voy avisando gente… mañana sale esto: {0}', "Heads up everyone… this drops tomorrow: {0}", 'Já vou avisando, galera… amanhã sai isso: {0}'))
anade('x.mmarc.normal',
  ('👀¿Qué os parece {0} contra {1}? ¿Tenéis hype? Yo admito que no lloré de alegría… pero será MUY entretenida', "👀What do you think of {0} vs {1}? Are you hyped? I admit I didn't cry with joy… but it'll be VERY entertaining", '👀O que acham de {0} contra {1}? Estão animados? Admito que não chorei de alegria… mas vai ser MUITO divertida'),
  ('VAMOS A POR TI, {0}. TUS DÍAS ESTÁN CONTADOS AMIGO (firmado: {1})', 'COMING FOR YOU, {0}. YOUR DAYS ARE NUMBERED MY FRIEND (signed: {1})', 'VAMOS ATRÁS DE VOCÊ, {0}. SEUS DIAS ESTÃO CONTADOS AMIGO (assinado: {1})'),
  ('Se me olvidó preguntaros: ¿quién gana, {0} o {1}?', 'I forgot to ask you: who wins, {0} or {1}?', 'Esqueci de perguntar: quem vence, {0} ou {1}?'))
anade('x.mmarc.dia',
  ('⏰Horarios de la {0} confirmados! Ya os voy avisando gente…', '⏰{0} start times confirmed! Heads up everyone…', '⏰Horários da {0} confirmados! Já vou avisando, galera…'),
  ('Amigos, tengo algo que contaros…', 'Friends, I have something to tell you…', 'Amigos, tenho algo para contar…'),
  ('Esta noche velada de la {0} con todos los panas del chat', 'Tonight, {0} fight night with all the homies in the chat', 'Hoje à noite, evento da {0} com toda a galera do chat'))
anade('x.mmarc.reaccion',
  ('AND STILL! {0}', 'AND STILL! {0}', 'AND STILL! {0}'),
  ('HISTORIA, AMIGOS. {0} gana a {1}', 'HISTORY, FRIENDS. {0} beats {1}', 'HISTÓRIA, AMIGOS. {0} vence {1}'),
  ('LO HIZO. {0}. Mañana vídeo', 'HE DID IT. {0}. Video tomorrow', 'ELE CONSEGUIU. {0}. Amanhã tem vídeo'))
anade('x.mmarc.broma',
  ('Un peleador de dos metros salvaje apareció! (Por eso yo parezco bajito)', "A wild two-metre fighter appeared! (That's why I look short)", 'Um lutador de dois metros selvagem apareceu! (Por isso eu pareço baixinho)'),
  ('Me llena de orgullo ver cuánto ha crecido el MMA en español. GRACIAS', 'It fills me with pride to see how much MMA in Spanish has grown. THANK YOU', 'Me enche de orgulho ver o quanto o MMA em espanhol cresceu. OBRIGADO'))
anade('c.mmarc',
  ('Marc, saca ya Decisiones Imposibles #2 por favor', 'Marc, put out Impossible Decisions #2 already please', 'Marc, solta logo Decisões Impossíveis #2 por favor'),
  ('Vengo del directo con los panas del chat, qué noche', 'Came from the stream with the homies in the chat, what a night', 'Vim da live com a galera do chat, que noite'),
  ('Que {0} salga en los MMARC AWARDS sí o sí', '{0} has to be in the MMARC AWARDS, no question', '{0} tem que estar no MMARC AWARDS sim ou sim'))
# Las palabras de miniatura de cada uno tienen que valer para cualquier vídeo
# suyo (una lista, una previa, una historia): nada de «CANCELADA» ni «AND STILL».
anade('m.mmarc',
  ('BOOM!', '=', '='), ('NO TIENE SENTIDO', 'MAKES NO SENSE', 'NÃO FAZ SENTIDO'), ('INCREÍBLE', 'INCREDIBLE', 'INCRÍVEL'))

# MMA Sin Límites (Cristian): «¿Qué sigue para…?», «NO ES PARA TANTO»,
# historias de shorts («Una Vida de Desgracias #storytelling», «¿Quién es…? El
# villano de…», «De … a …: La Salvaje historia de…»), retos («EL VÍDEO SE
# ACABA CUANDO…», «Elige A Tu Peleador Favorito»), resúmenes semanales; en X,
# hilos con 🧵👇, «‼️TREMENDOOOO‼️», «✖️ … 😟 Qué sigue para…?», «Contando los
# días… ⏳» y «… ha demostrado que sigue siendo élite 👏🏻 Ahora bien…».
anade('v.sinlimites.pelea',
  ('{1} suma otra derrota 😟 ¿Qué sigue para {1}?', "{1} adds another loss 😟 What's next for {1}?", '{1} soma outra derrota 😟 O que vem para {1}?'),
  ('{0} ha demostrado que sigue siendo ÉLITE 👏🏻 Ahora bien…', "{0} has shown he's still ELITE 👏🏻 That said…", '{0} mostrou que continua sendo ELITE 👏🏻 Agora, porém…'),
  ('Me faltan palabras para lo de {0} en la {2}', "I'm lost for words about {0} in the {2}", 'Faltam palavras para o que {0} fez na {2}'),
  ('RESPONDO a los HATERS de {0}!', "I ANSWER {0}'s HATERS!", 'RESPONDO aos HATERS de {0}!'),
  ('{0} ESTÁ LOCO 🤓 Lo que hizo contra {1} | Resumen', '{0} IS CRAZY 🤓 What he did against {1} | Recap', '{0} É LOUCO 🤓 O que fez contra {1} | Resumo'))
anade('v.sinlimites.perfil',
  ('¿Quién es {0}? El villano de la {1}', 'Who is {0}? The villain of the {1}', 'Quem é {0}? O vilão da {1}'),
  ('{0}: Una Vida de Desgracias #storytelling', '{0}: A Life of Misfortune #storytelling', '{0}: Uma Vida de Desgraças #storytelling'),
  ('De la {1} a la {2}: La SALVAJE historia de {0}', 'From the {1} to the {2}: The WILD story of {0}', 'Da {1} à {2}: A história SELVAGEM de {0}'),
  ('¿{0} está SOBREVALORADO?', 'Is {0} OVERRATED?', '{0} está SUPERVALORIZADO?'),
  ('¿Quién Tiene Mejor Carrera Que {0}?', 'Who Has a Better Career Than {0}?', 'Quem Tem Carreira Melhor Que {0}?'),
  ('ESTE ES {0}, el peleador del que todos hablan en la {1}', 'THIS IS {0}, the fighter everyone in the {1} is talking about', 'ESTE É {0}, o lutador de quem todos falam na {1}'),
  ('CÓMO PELEA {0}? ¿Llegará a la {2}?', 'HOW DOES {0} FIGHT? Will he make the {2}?', 'COMO LUTA {0}? Vai chegar à {2}?'))
anade('v.sinlimites.noticias',
  ('Resumen Semanal de la {0} | Peleas oficiales, rumores y {2}', '{0} Weekly Recap | Official fights, rumours and {2}', 'Resumo Semanal da {0} | Lutas oficiais, rumores e {2}'),
  ('🔥 CARTELERA COMPLETA de la {0}: {2} vs {3} y mucho más', '🔥 FULL {0} CARD: {2} vs {3} and much more', '🔥 CARD COMPLETO da {0}: {2} vs {3} e muito mais'),
  ('Toda La Información Que Necesitas de {2} vs {3}!', 'All The Info You Need on {2} vs {3}!', 'Toda a Informação Que Você Precisa de {2} vs {3}!'),
  ('¿A Qué Hora Pelea {2}? Horarios de la {0}', 'What Time Does {2} Fight? {0} Start Times', 'Que Horas {2} Luta? Horários da {0}'))
anade('v.sinlimites.lista',
  ('EL VÍDEO SE ACABA CUANDO aparezca {2}', 'THE VIDEO ENDS WHEN {2} shows up', 'O VÍDEO ACABA QUANDO {2} aparecer'),
  ('Elige A Tu Peleador Favorito del {5}', 'Pick Your Favourite {5} Fighter', 'Escolha Seu Lutador Favorito do {5}'),
  ('EL INCREÍBLE RÉCORD DE {2} Y {3} 🔥', 'THE INCREDIBLE RECORD OF {2} AND {3} 🔥', 'O INCRÍVEL CARTEL DE {2} E {3} 🔥'),
  ('Los Canales de MMA en Español que TIENES que Ver', 'The Spanish-Language MMA Channels You HAVE to Watch', 'Os Canais de MMA em Espanhol que Você PRECISA Ver'))
anade('v.sinlimites.ranking',
  ('{2} ENTRA EN EL TOP! Así queda el {5} de la {0}', "{2} BREAKS INTO THE TOP! Here's the {0} {5} now", '{2} ENTRA NO TOP! Assim fica o {5} da {0}'))
anade('x.sinlimites.normal',
  ('🗣️ En la {2} se habló anoche de {0} contra {1}. Hago un resumido hilo por si te lo perdiste 🧵👇', "🗣️ The {2} talked about {0} vs {1} last night. Here's a short thread in case you missed it 🧵👇", '🗣️ Na {2} se falou ontem de {0} contra {1}. Faço um fio resumido caso você tenha perdido 🧵👇'),
  ('{1} acaba de llegar y ya está a las puertas de una oportunidad por el cinturón de {0}', "{1} just got here and he's already knocking on the door of a title shot against {0}", '{1} acabou de chegar e já está às portas de uma chance pelo cinturão de {0}'),
  ('Contando los días para {0} vs {1} 🤩 ⏳', 'Counting the days to {0} vs {1} 🤩 ⏳', 'Contando os dias para {0} vs {1} 🤩 ⏳'))
anade('x.sinlimites.dia',
  ('Estoy de vuelta por el canal! Vídeo nuevo esta semana', "I'm back on the channel! New video this week", 'Estou de volta no canal! Vídeo novo esta semana'),
  ('✈️ Siguiente parada: la {0} 🔥 Cartelera con varios invictos', '✈️ Next stop: the {0} 🔥 A card with several unbeaten fighters', '✈️ Próxima parada: a {0} 🔥 Card com vários invictos'),
  ('¿Cómo os sentís después de la velada de la {0}?', 'How are you feeling after the {0} fight night?', 'Como vocês estão depois do evento da {0}?'))
anade('x.sinlimites.reaccion',
  ('‼️TREMENDOOOO‼️ {0}', '‼️HUUUUGE‼️ {0}', '‼️TREMENDOOOO‼️ {0}'),
  ('✖️ {1} cae ante {0} 😟 ¿Qué sigue para {1}?', "✖️ {1} falls to {0} 😟 What's next for {1}?", '✖️ {1} cai diante de {0} 😟 O que vem para {1}?'),
  ('Llevo horas callado porque lo de {1} necesitaba reposo, no ruido. Mañana os cuento', "I've kept quiet for hours because {1}'s loss needed rest, not noise. I'll tell you tomorrow", 'Fiquei calado por horas porque a derrota de {1} pedia descanso, não barulho. Amanhã conto'))
anade('x.sinlimites.video',
  ('Nuevo vídeo 🧵👇 {0}', 'New video 🧵👇 {0}', 'Vídeo novo 🧵👇 {0}'))
anade('c.sinlimites',
  ('Cristian, el hilo de {0} de diez 🧵', 'Cristian, the {0} thread was top-notch 🧵', 'Cristian, o fio do {0} nota dez 🧵'),
  ('Lo de los haters de {0} había que decirlo', 'Someone had to say it about {0} haters', 'Alguém tinha que falar dos haters do {0}'))
anade('m.sinlimites',
  ('MI OPINIÓN', 'MY OPINION', 'MINHA OPINIÃO'), ('¿QUÉ SIGUE?', "WHAT'S NEXT?", 'O QUE VEM?'),
  ('SOBREVALORADO', 'OVERRATED', 'SUPERVALORIZADO'), ('SU HISTORIA', 'HIS STORY', 'SUA HISTÓRIA'),
  ('TREMENDO', 'HUGE', 'TREMENDO'),
  ('NO ES PARA TANTO', 'NOT THAT GOOD', 'NÃO É TUDO ISSO'))

# Diego Ortiz, «El Matador»: «¿QUIÉN GANA Y CÓMO?», «Por Qué X VA A PERDER
# ante Y», «Nadie esperaba esta PREDICCIÓN», «CARA A CARA: … en ESPAÑOL»,
# «😱 TERRIBLE!!», «MOMENTO ÉPICO», «… CANCELADA!!», «EN VIVO HOY…!!!», «¿CUENTO
# CONTIGO?»; en X, «… es oficial!! … pero aún quedan muchos datos por saber!!!»,
# «Tiene buena pinta sin duda, pero MUUUCHO…», «GRANDES.» y «Balonazos
# cordiales!!!».
anade('v.diegoortiz.previa',
  ('Por Qué {0} VA A PERDER ante {1}: Previa y Pronósticos', 'Why {0} WILL LOSE to {1}: Preview and Predictions', 'Por Que {0} VAI PERDER para {1}: Prévia e Palpites'),
  ('Nadie esperaba esta PREDICCIÓN: {0} Vs {1}', 'Nobody expected this PREDICTION: {0} Vs {1}', 'Ninguém esperava este PALPITE: {0} Vs {1}'),
  ('CARA A CARA: {0} Vs {1} en ESPAÑOL', 'FACE-OFF: {0} Vs {1} in SPANISH', 'CARA A CARA: {0} Vs {1} em ESPANHOL'),
  ('¿QUIÉN GANA Y CÓMO? {0} Vs {1} #{2}', 'WHO WINS AND HOW? {0} Vs {1} #{2}', 'QUEM VENCE E COMO? {0} Vs {1} #{2}'))
anade('v.diegoortiz.pelea',
  ('😱 TERRIBLE!! {0} Vs {1}', '😱 TERRIBLE!! {0} Vs {1}', '😱 TERRÍVEL!! {0} Vs {1}'),
  ('MOMENTO ÉPICO: {0} ante {1}', 'EPIC MOMENT: {0} against {1}', 'MOMENTO ÉPICO: {0} diante de {1}'),
  ('Opinión de {0} tras ganar a {1}', 'What {0} said after beating {1}', 'A opinião de {0} depois de vencer {1}'))
anade('v.diegoortiz.fichaje',
  ('🔵 {0} tras conseguir el CONTRATO con la {1}', '🔵 {0} after landing the {1} CONTRACT', '🔵 {0} depois de conseguir o CONTRATO com a {1}'))
anade('v.diegoortiz.noticias',
  ('{2} Vs {3} es OFICIAL para la {0}!!', '{2} Vs {3} is OFFICIAL for the {0}!!', '{2} Vs {3} é OFICIAL para a {0}!!'),
  ('{2} Vs {3} CANCELADA!!', '{2} Vs {3} CANCELLED!!', '{2} Vs {3} CANCELADA!!'),
  ('PREVIA {0}: {2} Vs {3} y todo el cartel de {4}', '{0} PREVIEW: {2} Vs {3} and the whole {4} card', 'PRÉVIA {0}: {2} Vs {3} e todo o card de {4}'))
anade('v.diegoortiz.directo',
  ('EN VIVO HOY EN MMA ESPAÑOL!!! {2} Vs {3}', 'LIVE TODAY IN SPANISH MMA!!! {2} Vs {3}', 'AO VIVO HOJE NO MMA EM ESPANHOL!!! {2} Vs {3}'),
  ('¿CUENTO CONTIGO? NARRAMOS la {0}: {2} Vs {3}', 'CAN I COUNT ON YOU? We CALL the {0}: {2} Vs {3}', 'POSSO CONTAR CONTIGO? NARRAMOS a {0}: {2} Vs {3}'))
anade('x.diegoortiz.normal',
  ('¿QUIÉN GANA? {0} Vs {1}. Este sábado no te pierdas la narración, hermanitos!!', "WHO WINS? {0} Vs {1}. Don't miss the commentary this Saturday, brothers!!", 'QUEM VENCE? {0} Vs {1}. Não perca a narração neste sábado, irmãos!!'),
  ('{0} Vs {1}. Tiene buena pinta sin duda, pero MUUUCHO va a tener que ofrecernos la {2}', '{0} Vs {1}. Looks good no doubt, but the {2} is going to have to give us A LOOOT', '{0} Vs {1}. Parece boa sem dúvida, mas a {2} vai ter que nos oferecer MUUUITO'),
  ('{0} Vs {1} es oficial!! Ya sabéis la estelar, pero aún quedan muchos datos por saber!!!', "{0} Vs {1} is official!! Now you know the main event, but there's still a lot to find out!!!", '{0} Vs {1} é oficial!! Já sabem a principal, mas ainda faltam muitos detalhes!!!'))
anade('x.diegoortiz.dia',
  ('EN HORAS TE ESPERO EN LA NARRACIÓN de la {0}!!', "IN A FEW HOURS I'LL SEE YOU AT THE {0} COMMENTARY!!", 'EM POUCAS HORAS TE ESPERO NA NARRAÇÃO da {0}!!'),
  ('Las MMA no son prensa rosa. Hablemos de peleas, hermanitos', "MMA isn't gossip press. Let's talk fights, brothers", 'MMA não é imprensa de fofoca. Vamos falar de lutas, irmãos'))
anade('x.diegoortiz.reaccion',
  ('{0}. GRANDES.', '{0}. CLASS.', '{0}. GRANDES.'),
  ('Amenazo con perder la garganta con lo de {0}!! Balonazos cordiales!!!', 'I nearly lost my voice over {0}!! Warmest wallops!!!', 'Quase perdi a garganta com o {0}!! Boladas cordiais!!!'))
anade('c.diegoortiz',
  ('Matador, qué narración la del sábado, se me puso la piel de gallina', 'Matador, what a call on Saturday, I got goosebumps', 'Matador, que narração a de sábado, fiquei arrepiado'),
  ('¿Quién gana y cómo? Yo digo {0} por KO', 'Who wins and how? I say {0} by KO', 'Quem vence e como? Eu digo {0} por nocaute'))
anade('m.diegoortiz',
  ('MOMENTO ÉPICO', 'EPIC MOMENT', 'MOMENTO ÉPICO'), ('EN ESPAÑOL', 'IN SPANISH', 'EM ESPANHOL'),
  ('GRANDES', 'CLASS', 'GRANDES'), ('HERMANITOS', 'BROTHERS', 'IRMÃOS'), ('CÓMO SE VIVE', 'WHAT A FEELING', 'COMO SE VIVE'))

# Cesar Alonso: técnica en shorts («Defiende como X», «Pasa a la espalda como
# X», «Derriba como X», «Finaliza como X», «El truco de X», «¿Tú cuál
# prefieres?», «¿A vosotros también os pasa?»), pelear y entrenar con
# peleadores («PELEO contra X (Top 15) + VLOG», «ENTRENO con X 💎», «PODCAST
# con X», «Todo lo que hay DETRÁS de…», «STREET COMBAT CHALLENGE #N») y en X,
# «Vídeo dando una clase…😉💪🏼», «Nos adentramos en la defensa personal!».
anade('v.cesaralonso.tecnica',
  ('Defiende como {2}', 'Defend like {2}', 'Defenda como {2}'),
  ('Pasa a la espalda como {2}', 'Take the back like {2}', 'Pegue as costas como {2}'),
  ('Derriba como {2}', 'Take them down like {2}', 'Derrube como {2}'),
  ('Finaliza como {2}', 'Finish like {2}', 'Finalize como {2}'),
  ('El truco de {2} que nadie te enseña', 'The {2} trick nobody teaches you', 'O truque de {2} que ninguém te ensina'),
  ('{1} opciones desde la guardia cerrada ¿Tú cuál prefieres?', '{1} options from closed guard. Which do you prefer?', '{1} opções da guarda fechada. Qual você prefere?'),
  ('Escapando de la montada: {1} salidas que funcionan', 'Escaping the mount: {1} exits that work', 'Escapando da montada: {1} saídas que funcionam'),
  ('PELEO contra {2} (Top 15 de la {0}) + VLOG', 'I FIGHT {2} ({0} Top 15) + VLOG', 'LUTO contra {2} (Top 15 da {0}) + VLOG'),
  ('PODCAST con {2}: inicios, entrenamientos y cabeza', 'PODCAST with {2}: early days, training and mindset', 'PODCAST com {2}: começo, treinos e cabeça'),
  ('Todo lo que hay DETRÁS de una velada de la {0}', 'Everything BEHIND a {0} fight night', 'Tudo o que há POR TRÁS de um evento da {0}'),
  ('STREET COMBAT CHALLENGE #{1}: el reto con {2}', 'STREET COMBAT CHALLENGE #{1}: the challenge with {2}', 'STREET COMBAT CHALLENGE #{1}: o desafio com {2}'),
  ('La REALIDAD de la DEFENSA PERSONAL: lo que funciona y lo que no', 'The TRUTH about SELF-DEFENCE: what works and what doesn\'t', 'A REALIDADE da DEFESA PESSOAL: o que funciona e o que não'))
anade('v.cesaralonso.pelea',
  ('Defiende como {0}: lo que hizo contra {1}', 'Defend like {0}: what he did against {1}', 'Defenda como {0}: o que fez contra {1}'),
  ('Finaliza como {0} | La llave a {1}, explicada en el tatami', 'Finish like {0} | The submission on {1}, explained on the mats', 'Finalize como {0} | A finalização em {1}, explicada no tatame'))
anade('v.cesaralonso.perfil',
  ('ENTRENO con {0} 💎 de la {1}', 'I TRAIN with {0} 💎 of the {1}', 'TREINO com {0} 💎 da {1}'),
  ('PELEO con {0} | Sparrings y Entrevista', 'I FIGHT {0} | Sparring and Interview', 'LUTO com {0} | Sparrings e Entrevista'),
  ('{0} nos habla de sus ENTRENAMIENTOS para llegar a la {2}', '{0} tells us about his TRAINING to reach the {2}', '{0} fala dos seus TREINOS para chegar à {2}'))
anade('x.cesaralonso.normal',
  ('Lo de pasar la guardia de {0} lo explico en el canal. ¿Os interesa?', "I'll explain {0}'s guard passing on the channel. Interested?", 'Vou explicar a passagem de guarda de {0} no canal. Interessa?'),
  ('{1} tiene que cuidar la espalda contra {0} o lo va a pasar mal', '{1} has to protect his back against {0} or he\'s in trouble', '{1} precisa cuidar das costas contra {0} ou vai sofrer'))
anade('x.cesaralonso.dia',
  ('Vídeo dando una clase. Gracias a todos los que vinisteis 😉💪🏼', 'Video teaching a class. Thanks everyone who came 😉💪🏼', 'Vídeo dando uma aula. Obrigado a todos que vieram 😉💪🏼'),
  ('Nos adentramos en la defensa personal! Pronto en el canal', 'We\'re diving into self-defence! Soon on the channel', 'Vamos entrar na defesa pessoal! Em breve no canal'),
  ('¿A vosotros también os pasa que el lunes no podéis ni levantar el brazo?', 'Does it happen to you too that on Monday you can\'t even lift your arm?', 'Vocês também ficam sem conseguir levantar o braço na segunda?'))
anade('x.cesaralonso.reaccion',
  ('¿Dónde estaba la defensa de {1}? {0} no perdona #{2}', "Where was {1}'s defence? {0} doesn't forgive #{2}", 'Cadê a defesa de {1}? {0} não perdoa #{2}'))
anade('c.cesaralonso',
  ('Defiende como {0} es lo mejor que has subido', 'Defend like {0} is the best thing you\'ve uploaded', 'Defenda como {0} é o melhor que você postou'),
  ('Cesar, ¿para cuándo el STREET COMBAT CHALLENGE siguiente?', 'Cesar, when is the next STREET COMBAT CHALLENGE?', 'Cesar, quando sai o próximo STREET COMBAT CHALLENGE?'))
anade('m.cesaralonso',
  ('DEFIENDE ASÍ', 'DEFEND LIKE THIS', 'DEFENDA ASSIM'), ('EL TRUCO', 'THE TRICK', 'O TRUQUE'),
  ('¿CUÁL PREFIERES?', 'WHICH ONE?', 'QUAL VOCÊ PREFERE?'), ('NO FALLA', 'NEVER FAILS', 'NÃO FALHA'),
  ('EXPLICADO', 'EXPLAINED', 'EXPLICADO'))

# Luis Rodríguez, periodista: shorts con un emoji delante y almohadillas
# («🙌 ASÍ FUE…», «🤔 ¿Qué le falta a X para recibir la llamada…?», «📝 TEST de
# PREGUNTAS RÁPIDAS», «🗣️ Las PALABRAS de X antes de…», «✨ Mi PREDICCIÓN…»,
# «📝 Las 3 MEJORES NOTICIAS de la semana», «🏟 ASÍ se VIVIÓ… desde PIE DE
# JAULA»); en X, «Pues sí…», «De puro random:», «💥 Directo BOMBA… 🕢 A LAS
# 21:00», «Ya dijo en alguna ocasión que era su objetivo… ¡Ganas de ver…!» y
# «Es triste para nosotros por el resultado, pero sin banderas…».
anade('v.luisrodriguez.pelea',
  ('🏟 ASÍ se VIVIÓ {0} vs {1} desde PIE DE JAULA | #{2} #MMA', '🏟 HOW {0} vs {1} FELT from CAGESIDE | #{2} #MMA', '🏟 ASSIM foi VIVIDO {0} vs {1} da BEIRA DO CAGE | #{2} #MMA'),
  ('🙌 ASÍ FUE la NOCHE de {0} en la #{2} | #MMA', '🙌 THIS WAS {0}\'s NIGHT in the #{2} | #MMA', '🙌 ASSIM FOI a NOITE de {0} na #{2} | #MMA'),
  ('Sin banderas: {0} vs {1} fue una pelea SALVAJE | #MMA', 'No flags: {0} vs {1} was a WILD fight | #MMA', 'Sem bandeiras: {0} vs {1} foi uma luta SELVAGEM | #MMA'),
  ('🗣️ Las PALABRAS de {0} tras ganar a {1} | #{2}', '🗣️ {0}\'s WORDS after beating {1} | #{2}', '🗣️ As PALAVRAS de {0} depois de vencer {1} | #{2}'))
anade('v.luisrodriguez.perfil',
  ('🤔 ¿Qué le falta a {0} para recibir la llamada de la #{2}?', '🤔 What does {0} need to get the #{2} call?', '🤔 O que falta para {0} receber a ligação da #{2}?'),
  ('📝 TEST de PREGUNTAS RÁPIDAS con {0}', '📝 QUICK-FIRE QUESTIONS with {0}', '📝 TESTE de PERGUNTAS RÁPIDAS com {0}'),
  ('✨ ¿QUÉ SIGNIFICA pelear en la {1} para {0}?', '✨ WHAT DOES fighting in the {1} MEAN to {0}?', '✨ O QUE SIGNIFICA lutar na {1} para {0}?'),
  ('🔥 {0} da su VISIÓN de la {2}', '🔥 {0} gives his VIEW on the {2}', '🔥 {0} dá sua VISÃO da {2}'))
anade('v.luisrodriguez.previa',
  ('🗣️ Las PALABRAS de {0} antes de pelear con {1} | #{2}', '🗣️ {0}\'s WORDS before fighting {1} | #{2}', '🗣️ As PALAVRAS de {0} antes de lutar com {1} | #{2}'),
  ('✨ Mi PREDICCIÓN de {0} vs {1} | #{2} #MMA', '✨ My PREDICTION for {0} vs {1} | #{2} #MMA', '✨ Meu PALPITE para {0} vs {1} | #{2} #MMA'))
anade('v.luisrodriguez.noticias',
  ('📝 Las {1} MEJORES NOTICIAS de la semana en las #MMA', '📝 The {1} BEST #MMA news stories of the week', '📝 As {1} MELHORES NOTÍCIAS da semana no #MMA'),
  ('👀 ¡LAS {1} POSIBLES FECHAS del regreso de {2}!', '👀 THE {1} POSSIBLE DATES for {2}\'s return!', '👀 AS {1} POSSÍVEIS DATAS da volta de {2}!'),
  ('💥 Directo BOMBA esta noche: {2}, {3} y toda la {0}', '💥 BOMBSHELL live show tonight: {2}, {3} and the whole {0}', '💥 Live BOMBA hoje à noite: {2}, {3} e toda a {0}'))
anade('x.luisrodriguez.normal',
  ('{1} contra {0} en la {2}. Ya dijo en alguna ocasión que era su objetivo. ¡Ganas de verlo! #MMA', '{1} vs {0} in the {2}. He said more than once it was his goal. Can\'t wait to see it! #MMA', '{1} contra {0} na {2}. Ele já disse algumas vezes que era seu objetivo. Que vontade de ver! #MMA'),
  ('De puro random: viendo peleas antiguas de {0} y qué barbaridad #MMA', 'Totally random: watching old {0} fights and wow #MMA', 'Do nada: vendo lutas antigas de {0} e que absurdo #MMA'))
anade('x.luisrodriguez.dia',
  ('💥 Directo BOMBA el de esta noche 🕢 A LAS 21:00, en nuestro canal', '💥 BOMBSHELL live show tonight 🕢 AT 9 PM, on our channel', '💥 Live BOMBA hoje à noite 🕢 ÀS 21:00, no nosso canal'),
  ('Coincidir con toda la gente del MMA nacional es siempre un placer. Sólo hay grandes personas', 'Running into everyone from the national MMA scene is always a pleasure. Nothing but great people', 'Encontrar todo o pessoal do MMA nacional é sempre um prazer. Só tem gente boa'),
  ('Maratón de peleas de la {0} este finde. Díganme sus favoritas #MMA', '{0} fight marathon this weekend. Tell me your favourites #MMA', 'Maratona de lutas da {0} neste fim de semana. Me digam as favoritas #MMA'))
anade('x.luisrodriguez.reaccion',
  ('Triste para {1} por el resultado, pero sin banderas: qué pelea. Un deleite de ida y vuelta #MMA #{2}', 'Sad for {1} with the result, but no flags: what a fight. A back-and-forth delight #MMA #{2}', 'Triste para {1} pelo resultado, mas sem bandeiras: que luta. Um deleite de ida e volta #MMA #{2}'))
anade('c.luisrodriguez',
  ('Luis, el test de preguntas rápidas con {0} buenísimo', 'Luis, the quick-fire questions with {0} were brilliant', 'Luis, o teste de perguntas rápidas com {0} ficou ótimo'),
  ('Ese walkout desde pie de jaula, qué ambiente', 'That walkout from cageside, what an atmosphere', 'Esse walkout da beira do cage, que clima'))
anade('m.luisrodriguez',
  ('ENTREVISTA', 'INTERVIEW', 'ENTREVISTA'), ('RUMBO A LA ÉLITE', 'TO THE ELITE', 'RUMO À ELITE'),
  ('PIE DE JAULA', 'CAGESIDE', 'BEIRA DO CAGE'), ('SU FUTURO', 'HIS FUTURE', 'SEU FUTURO'),
  ('LA LLAMADA', 'THE CALL', 'A LIGAÇÃO'))

# El_doberdan: «ULTIMA HORA:», «¡BOMBA!», «¿QUÉ PASA CON X? Hablemos claro»,
# «CUÁNDO Y DÓNDE SERÁ EL REGRESO DE X», «La historia real de X… | Entrevista
# exclusiva», «Vuelve X: "…"», «El lado más humano de X»; en X, «como ya
# adelanté en exclusiva», «… teníamos razón… la realidad es la que es», «Más
# claro agua», «Dios mío…» y las almohadillas de ánimo.
anade('v.doberdan.pelea',
  ('ULTIMA HORA: declaraciones BRUTALES de {0} tras ganar a {1}', 'BREAKING: {0}\'s BRUTAL words after beating {1}', 'ÚLTIMA HORA: declarações BRUTAIS de {0} depois de vencer {1}'),
  ('¿QUÉ PASA CON {1}? Hablemos claro', 'WHAT\'S GOING ON WITH {1}? Let\'s be clear', 'O QUE ACONTECE COM {1}? Vamos falar claro'),
  ('{0} VS {1}: teníamos razón | ANÁLISIS', '{0} VS {1}: we were right | BREAKDOWN', '{0} VS {1}: tínhamos razão | ANÁLISE'))
anade('v.doberdan.perfil',
  ('De la nada a la {1} 😱 La historia real de {0} | Entrevista exclusiva', 'From nothing to the {1} 😱 The real story of {0} | Exclusive interview', 'Do nada à {1} 😱 A história real de {0} | Entrevista exclusiva'),
  ('Vuelve {0}: "Espero pelear en los próximos meses"', '{0} is back: "I hope to fight in the coming months"', 'Volta {0}: "Espero lutar nos próximos meses"'),
  ('El lado más humano de {0}', 'The most human side of {0}', 'O lado mais humano de {0}'),
  ('¿La {2} protege a {0}? Su entrenador responde SIN FILTROS', 'Does the {2} protect {0}? His coach answers WITH NO FILTER', 'A {2} protege {0}? Seu treinador responde SEM FILTROS'))
anade('v.doberdan.noticias',
  ('CUÁNDO Y DÓNDE SERÁ EL REGRESO DE {2}', 'WHEN AND WHERE {2} WILL RETURN', 'QUANDO E ONDE SERÁ A VOLTA DE {2}'),
  ('NUEVA INFORMACIÓN sobre {2} VS {3}', 'NEW INFORMATION on {2} VS {3}', 'NOVA INFORMAÇÃO sobre {2} VS {3}'))
anade('x.doberdan.normal',
  ('La {2} pretende {0} contra {1}. Todavía no hay fecha, pero la idea está, como ya adelanté en exclusiva #MMA', 'The {2} wants {0} vs {1}. No date yet, but the idea is there, as I revealed in an exclusive #MMA', 'A {2} quer {0} contra {1}. Ainda não tem data, mas a ideia existe, como adiantei em exclusiva #MMA'),
  ('Más claro agua: {1} se ha ganado la pelea con {0}', 'Crystal clear: {1} has earned the fight with {0}', 'Mais claro impossível: {1} mereceu a luta com {0}'),
  ('Crees que {1} se ganará su sitio contra {0} o solo habla de más? 👊', 'Do you think {1} will earn his place against {0} or is he all talk? 👊', 'Você acha que {1} vai conquistar seu lugar contra {0} ou só fala demais? 👊'))
anade('x.doberdan.dia',
  ('🔥 La {0} abre el mes con un bombazo 🔥 Comenta cuál de las peleas te emociona más', '🔥 The {0} opens the month with a bombshell 🔥 Comment which fight excites you most', '🔥 A {0} abre o mês com uma bomba 🔥 Comente qual luta te empolga mais'),
  ('¿Quién ganará este sábado en la {0}? #Perseverancia #MentalidadDeCampeón', 'Who will win this Saturday in the {0}? #Perseverance #ChampionMindset', 'Quem vai vencer neste sábado na {0}? #Perseverança #MentalidadeDeCampeão'))
anade('x.doberdan.reaccion',
  ('Dios mío lo que ha hecho {0} en la {2}', 'My goodness what {0} did in the {2}', 'Meu Deus o que {0} fez na {2}'),
  ('Teníamos razón. Por más que se quiera disfrazar, la realidad es la que es: {0} #{2}', 'We were right. However you dress it up, reality is what it is: {0} #{2}', 'Tínhamos razão. Por mais que se tente disfarçar, a realidade é o que é: {0} #{2}'))
anade('c.doberdan',
  ('Hablemos claro: nadie hace entrevistas así', "Let's be clear: nobody does interviews like this", 'Vamos falar claro: ninguém faz entrevistas assim'),
  ('Lo adelantaste en exclusiva y se ha cumplido, crack', 'You called it as an exclusive and it came true, legend', 'Você adiantou em exclusiva e aconteceu, craque'))
anade('m.doberdan',
  ('¡BOMBA!', 'BOMBSHELL!', 'BOMBA!'), ('ÚLTIMA HORA', 'BREAKING', 'ÚLTIMA HORA'),
  ('SIN FILTROS', 'NO FILTER', 'SEM FILTROS'), ('HABLEMOS CLARO', "LET'S BE CLEAR", 'VAMOS FALAR CLARO'),
  ('LADO HUMANO', 'HUMAN SIDE', 'LADO HUMANO'), ('EXCLUSIVA', 'EXCLUSIVE', 'EXCLUSIVA'))

# Plátano, SPANISH MMA y Zurawski: alguna más, a su manera.
anade('v.platano.pelea',
  ('{0} a calzón quitao contra {1}. Sislocura ehhh #{2}', '{0} going all out against {1}. Thisiscrazy ehhh #{2}', '{0} sem dó contra {1}. Issoéloucura ehhh #{2}'),
  ('Hermano no vea lo de {0}. {1} todavía buscando la tostada', 'Bro, you won\'t believe {0}. {1} still looking for his toast', 'Mano, nem te conto o {0}. {1} ainda procurando a torrada'))
anade('x.platano.normal',
  ('{0} contra {1} en la {2}. ConfirMMAdo por mí, que no sé nada. No coja', '{0} vs {1} in the {2}. ConfirMMed by me, who knows nothing. Don\'t grab', '{0} contra {1} na {2}. ConfirMMado por mim, que não sei nada. Não agarre'))
anade('m.platano',
  ('NO COJA', "DON'T GRAB", 'NÃO AGARRE'), ('SISLOCURA', 'THISISCRAZY', 'ISSOÉLOUCURA'),
  ('LA TOSTADA', 'THE TOAST', 'A TORRADA'), ('YUOOOS', 'OSSSS', 'OSSSS'), ('EMEMEA', 'EMMAY', 'EMEEMEÁ'))
anade('x.spanishmma.dia',
  ('🚨BREAKING! ¡Exclusiva! Bombazo en el cartel de la {0}. Seguiremos informando. [ #{0} | #MMASPAIN ]', '🚨BREAKING! Exclusive! Bombshell on the {0} card. More to follow. [ #{0} | #MMASPAIN ]', '🚨BREAKING! Exclusiva! Bomba no card da {0}. Seguiremos informando. [ #{0} | #MMASPAIN ]'))
anade('v.spanishmma.noticias',
  ('🚨 BREAKING: Bombazo en la {0} con {2} y {3}', '🚨 BREAKING: Bombshell in the {0} with {2} and {3}', '🚨 BREAKING: Bomba na {0} com {2} e {3}'))
anade('m.spanishmma',
  ('BREAKING', '=', '='), ('#MMASPAIN', '=', '='), ('ORGULLO', 'PRIDE', 'ORGULHO'), ('EXCLUSIVA', 'EXCLUSIVE', 'EXCLUSIVA'))
anade('x.zurawski.reaccion',
  ('Hundido', 'Gutted', 'Arrasado'),
  ('💔 {1}', '💔 {1}', '💔 {1}'))
anade('x.zurawski.dia',
  ('Los espectáculos del speaker en la {0} dan bastante vergüenza ajena', "The announcer's antics at the {0} are pretty cringe", 'Os shows do locutor na {0} dão bastante vergonha alheia'))
anade('c.zurawski',
  ('Hundido con lo de {0}', 'Gutted about {0}', 'Arrasado com o {0}'))

# ── UFACOMBIS ───────────────────────────────────────────────────────────────
# UFACombis (en X, @UFCombis; la serpiente roja): lo pidió el jugador el 17 de
# diciembre de 2026, para Redes y Tubo, y "que hable de opinión, no apuestas".
# En X escribe en MAYÚSCULAS, con ✅, «EVENTAZO #LIGA», «UNA PENA ESE KO QUE NO
# PUDO CONSEGUIR…», «PERO INCREÍBLE DÍA IGUAL 😄», «NOS VEMOS EN EL SIGUIENTE A
# POR MÁS Y GRACIAS POR EL APOYO 🫶», «X 🤯 #LIGA», «… EN UNA PELEA EN LA QUE EL
# BOXEO BRILLÓ POR SU AUSENCIA» y alguna frase en inglés («… NEEDS…»). Aquí
# solo su opinión de cada pelea y cada velada: ni picks, ni cuotas, ni
# aciertos, ni nada que suene a apostar.
b('v.ufacombis.pelea',
  ('EVENTAZO #{2}: {0} VS {1} | NUESTRA OPINIÓN', 'WHAT AN EVENT #{2}: {0} VS {1} | OUR TAKE', 'EVENTAÇO #{2}: {0} VS {1} | NOSSA OPINIÃO'),
  ('{0} 🤯 LO QUE HIZO CONTRA {1}', '{0} 🤯 WHAT HE DID AGAINST {1}', '{0} 🤯 O QUE ELE FEZ CONTRA {1}'),
  ('UNA PENA LO DE {1}... PERO QUÉ NOCHE DE {0} 😄', 'A SHAME ABOUT {1}... BUT WHAT A NIGHT FOR {0} 😄', 'UMA PENA O {1}... MAS QUE NOITE DE {0} 😄'),
  ('✅ {0} GANA A {1}: ANÁLISIS Y OPINIÓN #{2}', '✅ {0} BEATS {1}: BREAKDOWN AND OPINION #{2}', '✅ {0} VENCE {1}: ANÁLISE E OPINIÃO #{2}'),
  ('{0} VS {1}: ¿LA MEJOR PELEA DEL AÑO EN LA {2}?', '{0} VS {1}: THE {2} FIGHT OF THE YEAR?', '{0} VS {1}: A MELHOR LUTA DO ANO NA {2}?'),
  ('REPASAMOS LA {2} PELEA A PELEA: {0}, {1} Y MÁS ✅', 'THE {2} FIGHT BY FIGHT: {0}, {1} AND MORE ✅', 'REVISAMOS A {2} LUTA A LUTA: {0}, {1} E MAIS ✅'))
b('v.ufacombis.previa',
  ('{0} VS {1} 👀 NUESTRA OPINIÓN PELEA A PELEA #{2}', '{0} VS {1} 👀 OUR TAKE FIGHT BY FIGHT #{2}', '{0} VS {1} 👀 NOSSA OPINIÃO LUTA A LUTA #{2}'),
  ('¿QUIÉN GANA? {0} VS {1} | PREVIA #{2} 🥋', 'WHO WINS? {0} VS {1} | PREVIEW #{2} 🥋', 'QUEM VENCE? {0} VS {1} | PRÉVIA #{2} 🥋'),
  ('SEMANA DE #{2} 🔥 {0} VS {1} Y TODA LA CARTELERA', '#{2} WEEK 🔥 {0} VS {1} AND THE WHOLE CARD', 'SEMANA DE #{2} 🔥 {0} VS {1} E TODO O CARD'))
b('v.ufacombis.directo',
  ('EN DIRECTO 🔴 #{0}: {2} VS {3} | LA VIVIMOS CON VOSOTROS', 'LIVE 🔴 #{0}: {2} VS {3} | WATCHING IT WITH YOU', 'AO VIVO 🔴 #{0}: {2} VS {3} | VIVENDO COM VOCÊS'),
  ('EVENTAZO EN DIRECTO ✅ #{0} {2} VS {3}', 'LIVE EVENT ✅ #{0} {2} VS {3}', 'EVENTAÇO AO VIVO ✅ #{0} {2} VS {3}'))
b('x.ufacombis.video',
  ('NUEVO VÍDEO 👀 {0}', 'NEW VIDEO 👀 {0}', 'VÍDEO NOVO 👀 {0}'),
  ('YA EN EL CANAL ✅ {0}', 'NOW ON THE CHANNEL ✅ {0}', 'JÁ NO CANAL ✅ {0}'))
b('x.ufacombis.normal',
  ('{0} VS {1} EN LA {2} 👀 PELEÓN ASEGURADO', '{0} VS {1} IN THE {2} 👀 A WAR GUARANTEED', '{0} VS {1} NA {2} 👀 LUTAÇA GARANTIDA'),
  ('PARA NOSOTROS {0} SIGUE SIENDO EL REY, PERO OJO CON {1} 🥋', 'FOR US {0} IS STILL THE KING, BUT WATCH OUT FOR {1} 🥋', 'PARA NÓS {0} CONTINUA SENDO O REI, MAS CUIDADO COM {1} 🥋'),
  ('{1} SE HA GANADO LA OPORTUNIDAD. QUE LA {2} LE DÉ YA A {0} ✅', '{1} HAS EARNED THE SHOT. THE {2} SHOULD GIVE HIM {0} NOW ✅', '{1} MERECEU A CHANCE. QUE A {2} DÊ LOGO {0} PARA ELE ✅'),
  ('OPINIÓN: {0} NECESITA UN RIVAL COMO {1} PARA DEMOSTRAR QUE ES EL MEJOR', 'OPINION: {0} NEEDS A RIVAL LIKE {1} TO PROVE HE IS THE BEST', 'OPINIÃO: {0} PRECISA DE UM RIVAL COMO {1} PARA PROVAR QUE É O MELHOR'))
b('x.ufacombis.dia',
  ('EVENTAZO #{0} 🔥 NOS VEMOS EN EL SIGUIENTE A POR MÁS Y GRACIAS POR EL APOYO 🫶', 'WHAT AN EVENT #{0} 🔥 SEE YOU AT THE NEXT ONE FOR MORE AND THANKS FOR THE SUPPORT 🫶', 'EVENTAÇO #{0} 🔥 NOS VEMOS NO PRÓXIMO EM BUSCA DE MAIS E OBRIGADO PELO APOIO 🫶'),
  ('SEMANA DE #{0} 👀🥋 ¿QUÉ PELEA OS TIENE MÁS HYPEADOS?', '#{0} WEEK 👀🥋 WHICH FIGHT HAS YOU MOST HYPED?', 'SEMANA DE #{0} 👀🥋 QUAL LUTA DEIXA VOCÊS MAIS ANIMADOS?'),
  ('LISTOS PARA LA #{0} ✅ LA CARTELERA, PELEA A PELEA, EN EL CANAL', 'READY FOR #{0} ✅ THE CARD, FIGHT BY FIGHT, ON THE CHANNEL', 'PRONTOS PARA A #{0} ✅ O CARD, LUTA A LUTA, NO CANAL'),
  ('INCREÍBLE DÍA DE MMA AYER. LA #{0} NO FALLA 😄', 'INCREDIBLE MMA DAY YESTERDAY. THE #{0} NEVER FAILS 😄', 'DIA INCRÍVEL DE MMA ONTEM. A #{0} NÃO FALHA 😄'))
b('x.ufacombis.reaccion',
  ('{0} 🤯 #{2}', '{0} 🤯 #{2}', '{0} 🤯 #{2}'),
  ('✅ {0} GANA A {1}. EVENTAZO #{2}', '✅ {0} BEATS {1}. WHAT AN EVENT #{2}', '✅ {0} VENCE {1}. EVENTAÇO #{2}'),
  ('UNA PENA LO DE {1}, PERO {0} HA ESTADO A OTRO NIVEL 😄 #{2}', 'A SHAME FOR {1}, BUT {0} WAS ON ANOTHER LEVEL 😄 #{2}', 'UMA PENA O {1}, MAS {0} ESTEVE EM OUTRO NÍVEL 😄 #{2}'),
  ('{0} GANA A {1} EN UNA PELEA EN LA QUE EL GOLPEO BRILLÓ POR SU AUSENCIA #{2}', '{0} BEATS {1} IN A FIGHT WHERE THE STRIKING WAS NOWHERE TO BE SEEN #{2}', '{0} VENCE {1} NUMA LUTA EM QUE A TROCAÇÃO BRILHOU PELA AUSÊNCIA #{2}'),
  ('{1} NEEDS A BREAK 🫶 RESPETO TOTAL #{2}', '{1} NEEDS A BREAK 🫶 TOTAL RESPECT #{2}', '{1} NEEDS A BREAK 🫶 RESPEITO TOTAL #{2}'))
b('x.ufacombis.broma',
  ('NOS HEMOS QUEDADO SIN VOZ CON LA ÚLTIMA VELADA. LITERAL 😄', 'WE LOST OUR VOICES AT THE LAST FIGHT NIGHT. LITERALLY 😄', 'FICAMOS SEM VOZ NO ÚLTIMO EVENTO. LITERALMENTE 😄'),
  ('DESPERTADOR A LAS 4 PARA VER LA ESTELAR. MERECE LA PENA SIEMPRE 🥋', 'ALARM AT 4 AM FOR THE MAIN EVENT. ALWAYS WORTH IT 🥋', 'DESPERTADOR ÀS 4 PARA VER A PRINCIPAL. SEMPRE VALE A PENA 🥋'),
  ('SI NOS VEIS ESCRIBIENDO EN MAYÚSCULAS ES PORQUE LAS MMA SE VIVEN ASÍ ✅', 'IF YOU SEE US WRITING IN CAPS, IT\'S BECAUSE MMA IS LIVED THAT WAY ✅', 'SE VIREM A GENTE ESCREVENDO EM MAIÚSCULAS É PORQUE O MMA SE VIVE ASSIM ✅'),
  ('OTRO FINDE SIN SALIR DE CASA POR LAS MMA. NO NOS ARREPENTIMOS 🫶', 'ANOTHER WEEKEND STUCK AT HOME FOR MMA. NO REGRETS 🫶', 'MAIS UM FIM DE SEMANA SEM SAIR DE CASA POR CAUSA DO MMA. SEM ARREPENDIMENTOS 🫶'))
b('c.ufacombis',
  ('EVENTAZO, como siempre 🫶', 'WHAT AN EVENT, as always 🫶', 'EVENTAÇO, como sempre 🫶'),
  ('Vuestra opinión de {0} es la mía, tal cual', 'Your take on {0} is exactly mine', 'A opinião de vocês sobre {0} é igualzinha à minha'),
  ('Lo de las mayúsculas ya es marca de la casa jajaja', 'The all-caps thing is your trademark by now haha', 'As maiúsculas já são marca registrada da casa kkkk'),
  ('Os sigo desde los primeros vídeos, seguid así', 'Been following you since the first videos, keep it up', 'Sigo vocês desde os primeiros vídeos, continuem assim'))
b('m.ufacombis',
  ('EVENTAZO', 'WHAT AN EVENT', 'EVENTAÇO'), ('INCREÍBLE', 'INCREDIBLE', 'INCRÍVEL'), ('UNA PENA', 'A SHAME', 'UMA PENA'),
  ('A POR MÁS', 'FOR MORE', 'EM BUSCA DE MAIS'), ('NUESTRA OPINIÓN', 'OUR TAKE', 'NOSSA OPINIÃO'), ('PELEÓN', 'A WAR', 'LUTAÇA'))

# ── GONZALO CAMPOS ──────────────────────────────────────────────────────────
# Gonzalo Campos (@campos_gon), periodista, comentarista y presentador: lo
# pidió el jugador el 17 de diciembre de 2026, en Prensa, Redes y Tubo. Titula
# como su canal y el programa que presenta: mayúsculas en lo que importa,
# «¡…!» y «¿…?», el guion que une dos temas («PREVIA A vs B - …»), «REVIEW»,
# «EXPLICADO», «EL GRAN SECRETO DE X ¿Por qué es tan bueno?», «Previa Completa
# / Express en español», «ASÍ SON los RIVALES de X - CONOCE la DIVISIÓN»,
# «HISTORIA de …», «DEBATE:», «¡BOMBAZO!». En X: «No sé por qué…», «Si
# preguntas a expertos…», «Cuando peor estaba… ¡…!», «Tiempo de X! #LIGA»,
# algo de fútbol, «Lol» y «I can and I will». El programa y las marcas donde
# trabaja no se nombran.
b('v.gonzalocampos.pelea',
  ('¡{0} VUELVE A LA CIMA! - REVIEW {2}: {0}, {1}…', '{0} BACK ON TOP! - {2} REVIEW: {0}, {1}…', '{0} VOLTA AO TOPO! - REVIEW {2}: {0}, {1}…'),
  ('¡DECEPCIONANTE DERROTA de {1}! - {0} SÚPER ESTRELLA', 'DISAPPOINTING LOSS for {1}! - {0} SUPERSTAR', 'DERROTA DECEPCIONANTE de {1}! - {0} SUPERESTRELA'),
  ('ANÁLISIS {2} - {0} CALLA a sus CRÍTICOS ante {1}', '{2} BREAKDOWN - {0} SILENCES his CRITICS against {1}', 'ANÁLISE {2} - {0} CALA seus CRÍTICOS diante de {1}'),
  ('LAS CLAVES de la DERROTA de {1} - ¿VOLVERÁ a SER el MISMO?', 'THE KEYS to {1}\'s DEFEAT - WILL HE EVER BE THE SAME?', 'AS CHAVES da DERROTA de {1} - VAI VOLTAR a SER o MESMO?'),
  ('¡Qué noche de {0} ante {1}! ¡Vídeo reacción en directo!', 'What a night for {0} against {1}! Live reaction video!', 'Que noite de {0} diante de {1}! Vídeo reação ao vivo!'),
  ('Cuando peor estaba… ¡{0} dio la vuelta a la pelea con {1}!', 'When things looked worst… {0} turned the fight around against {1}!', 'Quando pior estava… {0} virou a luta contra {1}!'),
  ('{0} ¡IM-PA-RA-BLE! - El PRÓXIMO RIVAL tras ganar a {1}', '{0} UN-STOP-PA-BLE! - The NEXT OPPONENT after beating {1}', '{0} IM-PA-RÁ-VEL! - O PRÓXIMO RIVAL depois de vencer {1}'),
  ('DEBATE: ¿{1} PIERDE la PELEA POR CULPA DEL ÁRBITRO? - {0} vs {1}', 'DEBATE: did {1} LOSE the FIGHT because of the REFEREE? - {0} vs {1}', 'DEBATE: {1} PERDEU a LUTA POR CULPA DO ÁRBITRO? - {0} vs {1}'))
b('v.gonzalocampos.previa',
  ('PREVIA {0} vs {1} {2} en español - ANÁLISIS y CLAVES', '{0} vs {1} {2} PREVIEW in Spanish - BREAKDOWN and KEYS', 'PRÉVIA {0} vs {1} {2} em espanhol - ANÁLISE e CHAVES'),
  ('{0} vs {1} | Previa Completa en español', '{0} vs {1} | Full Preview in Spanish', '{0} vs {1} | Prévia Completa em espanhol'),
  ('{0} vs {1} | Previa Express en español', '{0} vs {1} | Express Preview in Spanish', '{0} vs {1} | Prévia Express em espanhol'),
  ('{0} vs {1} ¡Menudas Bestias! | La Previa', '{0} vs {1} What Beasts! | The Preview', '{0} vs {1} Que Feras! | A Prévia'),
  ('¡BOMBAZO! {0} vs {1} en la {2} - PRONÓSTICOS y FAVORITOS', 'BOMBSHELL! {0} vs {1} in the {2} - PREDICTIONS and FAVOURITES', 'BOMBA! {0} vs {1} na {2} - PALPITES e FAVORITOS'))
b('v.gonzalocampos.fichaje',
  ('¡BOMBAZO! - ¡{0} llega a la {1}!', 'BOMBSHELL! - {0} joins the {1}!', 'BOMBA! - {0} chega à {1}!'),
  ('{0} CONTINÚA su SUEÑO en la {1}', '{0} CONTINUES his DREAM in the {1}', '{0} CONTINUA seu SONHO na {1}'))
b('v.gonzalocampos.perfil',
  ('EL GRAN SECRETO DE {0} ¿Por qué es tan bueno?', 'THE GREAT SECRET OF {0}: Why is he so good?', 'O GRANDE SEGREDO DE {0}: Por que ele é tão bom?'),
  ('¡TODOS LOS SECRETOS DE {0}! ¿Por qué es tan bueno?', "ALL OF {0}'s SECRETS! Why is he so good?", 'TODOS OS SEGREDOS DE {0}! Por que ele é tão bom?'),
  ('El futuro de {0}', 'The future of {0}', 'O futuro de {0}'),
  ('{0} ¿SUERTE o REALIDAD?', '{0}: LUCK or THE REAL DEAL?', '{0}: SORTE ou REALIDADE?'),
  ('¿Qué ha hecho {0} para LLEGAR a la CIMA de la {1}?', 'What has {0} done to REACH the TOP of the {1}?', 'O que {0} fez para CHEGAR ao TOPO da {1}?'),
  ('Los CAMBIOS que HA HECHO {0} desde su PRIMERA PELEA', 'The CHANGES {0} HAS MADE since his FIRST FIGHT', 'As MUDANÇAS que {0} FEZ desde sua PRIMEIRA LUTA'),
  ('¿QUÉ HA PASADO CON {0} en la {1}?', 'WHAT HAPPENED TO {0} in the {1}?', 'O QUE ACONTECEU COM {0} na {1}?'),
  ('LAS MAYORES LOCURAS DE {0}', 'THE CRAZIEST MOMENTS OF {0}', 'AS MAIORES LOUCURAS DE {0}'))
b('v.gonzalocampos.lista',
  ('Las PELEAS que NO te puedes PERDER de la {0} - ¿Quién es el GOAT del {5}?', "The FIGHTS you CAN'T MISS in the {0} - Who's the {5} GOAT?", 'As LUTAS que você NÃO pode PERDER na {0} - Quem é o GOAT do {5}?'),
  ('TOP {1} PELEADORES MÁS FAMOSOS de la {0}', 'TOP {1} MOST FAMOUS FIGHTERS in the {0}', 'TOP {1} LUTADORES MAIS FAMOSOS da {0}'),
  ('{2} y {3}: DOS FORMAS DE AFRONTAR LA DERROTA', '{2} and {3}: TWO WAYS OF HANDLING DEFEAT', '{2} e {3}: DUAS FORMAS DE ENCARAR A DERROTA'),
  ('PARECIDOS RAZONABLES de la {0}: {2}, {3}…', '{0} LOOKALIKES: {2}, {3}…', 'SÓSIAS da {0}: {2}, {3}…'),
  ('LA PELEA que NADIE QUIERE VER: {2} vs {3}', 'THE FIGHT NOBODY WANTS TO SEE: {2} vs {3}', 'A LUTA que NINGUÉM QUER VER: {2} vs {3}'))
b('v.gonzalocampos.ranking',
  ('ASÍ SON los RIVALES de {2} - CONOCE la DIVISIÓN del {5} de la {0}', "THESE ARE {2}'s RIVALS - MEET the {0} {5} DIVISION", 'ASSIM SÃO os RIVAIS de {2} - CONHEÇA a DIVISÃO do {5} da {0}'),
  ('¿ES {2} MÁS GRANDE QUE {3}? - El {5} de la {0} a debate', 'IS {2} GREATER THAN {3}? - The {0} {5} up for debate', '{2} É MAIOR QUE {3}? - O {5} da {0} em debate'),
  ('El Top 3 de Gonzalo Campos: el {5} de la {0}', "Gonzalo Campos's Top 3: the {0} {5}", 'O Top 3 de Gonzalo Campos: o {5} da {0}'))
b('v.gonzalocampos.historia',
  ('El {5} - HISTORIA de la {0}: {2}, {3}...', 'The {5} - {0} HISTORY: {2}, {3}...', 'O {5} - HISTÓRIA da {0}: {2}, {3}...'),
  ('TODO lo que TIENES que SABER de la {0} en 30 MINUTOS', 'EVERYTHING you NEED to KNOW about the {0} in 30 MINUTES', 'TUDO o que você PRECISA SABER da {0} em 30 MINUTOS'),
  ('La DOLOROSA HISTORIA de {2}, el MEJOR NOQUEADOR del {5}', 'The PAINFUL STORY of {2}, the BEST KNOCKOUT ARTIST at {5}', 'A HISTÓRIA DOLOROSA de {2}, o MELHOR NOCAUTEADOR do {5}'),
  ('Padres criadores de campeones: la historia de {2}', 'Parents who raise champions: the story of {2}', 'Pais criadores de campeões: a história de {2}'),
  ('Cómo se construyen los apodos y las historias de los luchadores: {2} y {3}', "How fighters' nicknames and stories are built: {2} and {3}", 'Como se constroem os apelidos e as histórias dos lutadores: {2} e {3}'))
b('v.gonzalocampos.noticias',
  ('¡VUELVE {2}! ANUNCIO {2} vs {3} - PRÓXIMOS RIVALES en la {0}', '{2} IS BACK! {2} vs {3} ANNOUNCED - NEXT OPPONENTS in the {0}', 'VOLTA {2}! ANÚNCIO {2} vs {3} - PRÓXIMOS RIVAIS na {0}'),
  ('¡LA NUEVA LOCURA DE LA {0}! - {2} TIENE QUE SER EL RIVAL DE {3}', "THE {0}'s LATEST MADNESS! - {2} HAS TO BE {3}'s OPPONENT", 'A NOVA LOUCURA DA {0}! - {2} TEM QUE SER O RIVAL DE {3}'),
  ('{2} QUIERE PELEAR con {3} - DEBATE: ¿PELEAR ENTRE COMPAÑEROS?', '{2} WANTS TO FIGHT {3} - DEBATE: TEAMMATES FIGHTING EACH OTHER?', '{2} QUER LUTAR com {3} - DEBATE: LUTAR ENTRE COMPANHEIROS?'),
  ('¡REVELADO lo que GANAN los ÁRBITROS de la {0}!', 'REVEALED: what {0} REFEREES EARN!', 'REVELADO quanto GANHAM os ÁRBITROS da {0}!'),
  ('EXPLICADO el MES de {4} en la {0}: {2}, {3}…', '{4} in the {0} EXPLAINED: {2}, {3}…', 'EXPLICADO o MÊS de {4} na {0}: {2}, {3}…'),
  ('La TEORÍA de POR QUÉ {2} NO VA a PELEAR', "The THEORY of WHY {2} WON'T FIGHT", 'A TEORIA de POR QUE {2} NÃO VAI LUTAR'),
  ('{2} se ENFADA con la {0}', '{2} gets ANGRY with the {0}', '{2} se IRRITA com a {0}'))
b('v.gonzalocampos.tecnica',
  ('La habilidad gana a la condición física: {2} y {3}, analizados', 'Skill beats conditioning: {2} and {3}, analysed', 'A habilidade vence o condicionamento: {2} e {3}, analisados'),
  ('La evolución de la defensa de derribo en el {5}', 'The evolution of takedown defence at {5}', 'A evolução da defesa de queda no {5}'),
  ('El STRIKING de {2} - ¿Por qué es tan bueno?', "{2}'s STRIKING - Why is it so good?", 'A TROCAÇÃO de {2} - Por que é tão boa?'),
  ('La CIENCIA de los cortes de peso: el caso del {5}', 'The SCIENCE of weight cuts: the {5} case', 'A CIÊNCIA dos cortes de peso: o caso do {5}'),
  ('Las reglas de la {0} bajo la lupa: golpes prohibidos y puntuación', 'The {0} rules under the microscope: illegal strikes and scoring', 'As regras da {0} na lupa: golpes proibidos e pontuação'))
b('x.gonzalocampos.video',
  ('¡NUEVO VÍDEO! {0}', 'NEW VIDEO! {0}', 'VÍDEO NOVO! {0}'),
  ('Ya tenéis colgado el nuevo vídeo: {0}', 'The new video is up: {0}', 'O vídeo novo já está no ar: {0}'),
  ('¿Qué os parece el nuevo vídeo? {0}', 'What do you think of the new video? {0}', 'O que acham do vídeo novo? {0}'))
b('x.gonzalocampos.normal',
  ('No sé por qué se hace eco de ciertos rankings. Si preguntas a expertos, {1} no está por delante de {0}', "I don't know why certain rankings get so much coverage. Ask the experts: {1} is not ahead of {0}", 'Não sei por que certos rankings repercutem tanto. Pergunte aos especialistas: {1} não está à frente de {0}'),
  ('¡NUEVO VÍDEO! ¿Puede ganar {1} a {0}?', 'NEW VIDEO! Can {1} beat {0}?', 'VÍDEO NOVO! {1} pode vencer {0}?'),
  ('¿Creéis que {1} llegará a pelear por el cinturón de la {2} alguna vez?', 'Do you think {1} will ever fight for the {2} belt?', 'Vocês acham que {1} vai lutar pelo cinturão da {2} algum dia?'),
  ('{0} contra {1} me parece la pelea más lógica de la {2} ahora mismo', '{0} vs {1} looks like the most logical fight in the {2} right now', '{0} contra {1} me parece a luta mais lógica da {2} agora'))
b('x.gonzalocampos.dia',
  ('¡Tiempo de MMA! #{0}', 'MMA time! #{0}', 'Hora do MMA! #{0}'),
  ('Hoy me toca comentar la #{0}. I can and I will.', 'Calling the #{0} today. I can and I will.', 'Hoje comento a #{0}. I can and I will.'),
  ('¿De qué peleadores os gustaría que hiciésemos un especial?', 'Which fighters would you like us to do a special on?', 'De quais lutadores vocês gostariam que fizéssemos um especial?'),
  ('¿Qué contenido os gusta más del canal? Os leo', 'What content do you like most on the channel? I\'m reading you', 'Qual conteúdo vocês mais gostam no canal? Leio vocês'))
b('x.gonzalocampos.reaccion',
  ('Cuando peor estaba… ¡{0} le ha dado la vuelta! #{2}', 'When it looked worst… {0} turned it around! #{2}', 'Quando pior estava… {0} virou! #{2}'),
  ('Tiempo de {0}! #{2}', 'Time for {0}! #{2}', 'Hora de {0}! #{2}'),
  ('Decepcionante lo de {1}. Toca analizar con calma qué ha pasado', "Disappointing from {1}. Time to calmly analyse what happened", 'Decepcionante o {1}. Hora de analisar com calma o que aconteceu'))
b('x.gonzalocampos.broma',
  ('Lol', '=', '='),
  ('Tremendo lo que está pasando en el fútbol esta temporada. Y luego dicen que las MMA son imprevisibles', "Crazy what's going on in football this season. And they say MMA is unpredictable", 'Impressionante o que está acontecendo no futebol nesta temporada. E depois dizem que o MMA é imprevisível'),
  ('Lo que no se ve de los comentaristas: tres horas sin levantarse y el café ya frío', "What you don't see of commentators: three hours without getting up and the coffee gone cold", 'O que não se vê dos comentaristas: três horas sem levantar e o café já frio'),
  ('Me preguntan si prefiero comentar o presentar. Las dos. I can and I will.', 'People ask if I prefer commentating or presenting. Both. I can and I will.', 'Me perguntam se prefiro comentar ou apresentar. Os dois. I can and I will.'))
b('c.gonzalocampos',
  ('Gonzalo, el mejor comentarista en español, sin discusión', 'Gonzalo, the best Spanish-language commentator, no question', 'Gonzalo, o melhor comentarista em espanhol, sem discussão'),
  ('Gonzalo, haz un especial de {0} por favor', 'Gonzalo, do a special on {0} please', 'Gonzalo, faz um especial do {0} por favor'),
  ('Qué gusto escucharte en las previas, Gonzalo', 'Such a pleasure listening to you in the previews, Gonzalo', 'Que prazer te ouvir nas prévias, Gonzalo'),
  ('I can and I will. Grande Gonzalo', 'I can and I will. Great stuff Gonzalo', 'I can and I will. Grande Gonzalo'))
b('m.gonzalocampos',
  ('EXPLICADO', 'EXPLAINED', 'EXPLICADO'), ('EL GRAN SECRETO', 'THE BIG SECRET', 'O GRANDE SEGREDO'), ('REVIEW', '=', '='),
  ('¡BOMBAZO!', 'BOMBSHELL!', 'BOMBA!'), ('¿POR QUÉ ES TAN BUENO?', 'WHY SO GOOD?', 'POR QUE É TÃO BOM?'),
  ('DEBATE', '=', '='), ('A LA CIMA', 'TO THE TOP', 'AO TOPO'))

# Plátano, diciembre de 2026: el jugador mandó más capturas y pidió «más
# comentarios como estos». Lo que se imita (nada copiado): la doble M en todo
# («hermmano», «mmando»), «esemese», «le uefea», «cinturonsito», «ni ná»,
# «Afloje», «yuossss», «Ahora ssssé», «no soy adivino», el SOLD OUT para todo y
# los rankings hechos a ojo.
anade('x.platano.broma',
  ('Le he mmandado un esemese al panadero y me ha contestado SOLD OUT. Afloje hermmano, que solo quería una barra', 'I sent the baker a tesst mmessage and he replied SOLD OUT. Easy brommther, I only wanted a loaf', 'Mmandei um esse-emme-esse pro padeiro e ele respondeu SOLD OUT. Calma irmmão, eu só queria um pão'),
  ('Yo haciendo los rankings de ememea: el uno pa mí, el dos pa mi primo y el tres pa quien traiga la tostada', 'Me doing the emmay rankings: number one for me, two for my cousin and three for whoever brings the toast', 'Eu fazendo os rankings de emeemeá: o um pra mim, o dois pro meu primo e o três pra quem trouxer a torrada'),
  ('He puesto en la nevera un imán del cinturonsito. Ya soy campeón de la cocina y no defiendo contra nadie', 'I put a little belt magnet on the fridge. I\'m kitchen champion now and I\'m not defending against anybody', 'Coloquei um ímã do cinturãozinho na geladeira. Já sou campeão da cozinha e não defendo contra ninguém'),
  ('Me han dicho que baje de peso. Yo soy un plátano, hermmano, a mí se me pela', 'They told me to cut weight. I\'m a banana, brommther, I just get peeled', 'Me disseram pra cortar peso. Eu sou uma banana, irmmão, é só me descascar'),
  ('Se viene algo gordo y no soy adivino. Será la compra, que hoy tocan patatas', 'Something big is coming and I\'m no fortune teller. Probably the shopping, it\'s potato day', 'Vem coisa grande aí e não sou adivinho. Deve ser a compra, que hoje é dia de batata'),
  ('Hoy he llegado tarde al gimnasio y me han dicho que la siesta estaba SOLD OUT 😭', 'Got to the gym late today and they told me nap time was SOLD OUT 😭', 'Cheguei atrasado na academia e me disseram que a soneca estava SOLD OUT 😭'),
  ('Mi abuela me ha hecho un careo por el último croquetón. He perdido a los puntos', 'My grandma had a face-off with me over the last croquette. I lost on points', 'Minha avó fez uma encarada comigo pelo último croquete. Perdi nos pontos'),
  ('Ahora ssssé por qué no me fichan: en el apartado de experiencia he puesto «macedonia»', 'Now I know whyyy nobody signs me: under experience I wrote «fruit salad»', 'Agora eu sssei por que não me contratam: em experiência eu coloquei «salada de frutas»'),
  ('Lunes de ememea: agujetas sin haber entrenao. Eso es técnica yuossss', 'Emmay Monday: sore without even training. That\'s technique ossss', 'Segunda de emeemeá: dor muscular sem ter treinado. Isso é técnica ossss'),
  ('El vecino ha aporreao la pared a las 4 de la mmañana. Le he puntuao el asalto 10-9', 'The neighbour banged on the wall at 4 in the mmorning. I scored him the round 10-9', 'O vizinho socou a parede às 4 da mmanhã. Dei o round pra ele, 10-9'),
  ('Me he hecho un tatuaje de un plátano. O sea, un selfi', 'I got a tattoo of a banana. So, a selfie', 'Fiz uma tatuagem de uma banana. Ou seja, uma selfie'),
  ('Mi plan de pelea: salir, saludar, no coger y pa casa, que se enfría la sopa', 'My game plan: walk out, wave, don\'t grab and go home, the soup\'s getting cold', 'Meu plano de luta: entrar, acenar, não agarrar e ir pra casa, que a sopa esfria'))
anade('x.platano.dia',
  ('Mmañana no me llamen que hay {0}. Pasado tampoco, que estaré explicando la {0}', 'Don\'t call me tomorrmmow, there\'s {0}. Not the day after either, I\'ll be explaining {0}', 'Amanhmmã não me liguem que tem {0}. Depois também não, vou estar explicando a {0}'),
  ('La {0} pone SOLD OUT y yo con dos entradas pa ver la tele en mi salón. Quedan sitios, afloje', '{0} says SOLD OUT and here I am with two tickets to watch TV in my living room. Seats available, easy', 'A {0} anuncia SOLD OUT e eu com dois ingressos pra ver TV na minha sala. Tem lugar, calma'),
  ('Le he pedido a la {0} un cinturonsito de recuerdo pa la nevera y me han dejao en visto 😭🤣', 'I asked {0} for a little souvenir belt for the fridge and they left me on read 😭🤣', 'Pedi pra {0} um cinturãozinho de lembrança pra geladeira e me deixaram no vácuo 😭🤣'),
  ('Han sacao los rankings de la {0} y los ha hecho mi sobrino con ceras. Sislocura ehhhh', 'The {0} rankings are out and my nephew did them with crayons. Thisiscrazy ehhhh', 'Saíram os rankings da {0} e quem fez foi meu sobrinho com giz de cera. Issoéloucura ehhhh'),
  ('Noche de {0}: tostada hecha, gafas puestas y la vieja avisada de que no hable en los asaltos', '{0} night: toast made, shades on and my old lady warned not to talk during rounds', 'Noite de {0}: torrada pronta, óculos no rosto e a velha avisada pra não falar nos rounds'),
  ('Cartelón de la {0}. Bueno, cartel. Bueno, un papel pegao en la puerta, pero yo lo veo entero yuossss', 'What a {0} card. Well, a card. Well, a note stuck on a door, but I\'m watching all of it ossss', 'Cardzão da {0}. Bom, card. Bom, um papel colado na porta, mas eu vejo inteiro ossss'),
  ('En la {0} todos dicen que son los siguientes. En la carnicería igual y ahí por lo menos hay númmero', 'In {0} everybody says they\'re next. Same at the butcher\'s, and at least there you take a nummber', 'Na {0} todo mundo diz que é o próximo. No açougue também, e lá pelo menos tem senha'))
anade('x.platano.normal',
  ('{1} pide a {0}. {0} pide a otro. El otro pide la cuenta. Así está la {2}, hermmano', '{1} calls out {0}. {0} calls out someone else. Someone else calls for the bill. That\'s {2} for you, brommther', '{1} pede {0}. {0} pede outro. O outro pede a conta. Assim está a {2}, irmmão'),
  ('Afloje {0}, que {1} solo quiere mirar el cinturonsito de cerca', 'Easy {0}, {1} just wants a closer look at the little belt', 'Calma {0}, que {1} só quer ver o cinturãozinho de perto'),
  ('No soy adivino, pero si ponen {0} contra {1} yo ese día no friego ni ná', 'I\'m no fortune teller, but if they book {0} vs {1} I\'m not washing a single dish that day', 'Não sou adivinho, mas se marcarem {0} contra {1} nesse dia eu não lavo nem um prato'),
  ('{0} con el cinturón de la {2} y {1} con la nevera vacía de souvenires. Aquí huele a pelea', '{0} with the {2} belt and {1} with no souvenirs on his fridge. I smell a fight', '{0} com o cinturão da {2} e {1} com a geladeira sem lembrancinhas. Aqui tem cheiro de luta'),
  ('He soñao con {0} contra {1} y ganaba el árbitro. Voy a cenar mmenos', 'I dreamt about {0} vs {1} and the referee won. I need to eat less at dinnmmer', 'Sonhei com {0} contra {1} e quem ganhava era o árbitro. Vou jantar mmenos'),
  ('¿{1} campeón de la {2}? Ahora ssssé que me lo han preguntao: sí, no, quizá y mmañana lo borro', '{1} as {2} champion? Since you askeddd: yes, no, maybe, and I\'ll delete this tomorrmmow', '{1} campeão da {2}? Já que perguntaramm: sim, não, talvez e amanhmmã eu apago'),
  ('{0} vs {1} pa cuándo. La vieja ya ha comprao las pipas y no aguantan', '{0} vs {1} when. My old lady already bought the snacks and they won\'t last', '{0} vs {1} pra quando. A velha já comprou a pipoca e não vai durar'),
  ('Dicen que {1} no está preparao pa {0}. Yo tampoco estoy preparao pa los lunes y ahí me ves', 'They say {1} isn\'t ready for {0}. I\'m not ready for Mondays either and here I am', 'Dizem que {1} não está pronto pro {0}. Eu também não estou pronto pra segunda-feira e olha eu aqui'))
anade('x.platano.reaccion',
  ('{0} ha puesto SOLD OUT en la cara de {1} 😭🤣', '{0} put a SOLD OUT sign on {1}\'s face 😭🤣', '{0} colocou SOLD OUT na cara do {1} 😭🤣'),
  ('Afloje {0}, que {1} tiene que ir mmañana a por el pan', 'Easy {0}, {1} has to go buy bread tomorrmmow', 'Calma {0}, que {1} tem que ir comprar pão amanhmmã'),
  ('Lo de {0} lo sabía yo, mi prima y el del quiosco. No somos adivinos, es que se veía', 'I knew about {0}, my cousin knew and so did the newsagent. We\'re no fortune tellers, it was obvious', 'O do {0} eu já sabia, minha prima e o da banca também. Não somos adivinhos, é que dava pra ver'),
  ('{1}, hermmano, ponte hielo y no mires el mmóvil hasta el jueves', '{1}, brommther, put some ice on it and don\'t look at your phone until Thursday', '{1}, irmmão, põe gelo e não olha o celular até quinta'),
  ('Ahora ssssé: {0} es muy bueno. Lo he escrito con la persiana bajada del susto yuossss', 'Now I knowww: {0} is very good. I\'m typing this hiding behind the blinds ossss', 'Agora eu sssei: {0} é muito bom. Escrevi com a persiana fechada de susto ossss'),
  ('Tremenda la {2} de hoy. He gritao tanto que ha venido el vecino con su propia tostada', 'Great {2} night. I screamed so much the neighbour came over with his own toast', 'Que noite da {2}. Gritei tanto que o vizinho veio com a própria torrada'),
  ('{0} gana, {1} se levanta y se dan un abrazo. Y yo llorando encima de la mmantequilla 😭', '{0} wins, {1} gets up and they hug. And me crying over the buttmmer 😭', '{0} vence, {1} se levanta e os dois se abraçam. E eu chorando em cima da mmanteiga 😭'),
  ('Suben a {0} en el ranking o lo subo yo con un boli', 'Move {0} up the rankings or I\'ll do it myself with a pen', 'Subam o {0} no ranking ou eu mesmo subo de caneta'))
anade('x.platano.video',
  ('He subido un vídeo. Bueno, se ha subido él solo, yo estaba pelándome: {0}', 'I uploaded a video. Well, it uploaded itself, I was busy getting peeled: {0}', 'Subi um vídeo. Bom, subiu sozinho, eu estava me descascando: {0}'),
  ('Vídeo nuevo. Butacas libres, que esto no es SOLD OUT ni ná: {0}', 'New video. Seats available, this one\'s not SOLD OUT at all: {0}', 'Vídeo novo. Tem lugar, isso aqui não está SOLD OUT nem nada: {0}'))
anade('c.platano',
  ('Afloje plátano, que me ahogo de la risa 😭🤣', 'Easy banana, I\'m choking with laughter 😭🤣', 'Calma banana, que eu morro de rir 😭🤣'),
  ('Lo de los rankings con ceras es verdad y lo sabéis', 'The crayon rankings thing is true and you know it', 'O dos rankings com giz de cera é verdade e vocês sabem'),
  ('SOLD OUT mi paciencia pa el siguiente vídeo', 'My patience for the next video is SOLD OUT', 'SOLD OUT a minha paciência pro próximo vídeo'),
  ('No soy adivino pero {0} va a comentar aquí algún día', 'I\'m no fortune teller but {0} will comment here one day', 'Não sou adivinho, mas {0} vai comentar aqui um dia'),
  ('Un plátano explicando a {0} mejor que la tele 😭', 'A banana explaining {0} better than TV does 😭', 'Uma banana explicando {0} melhor que a TV 😭'))
anade('v.platano.pelea',
  ('{0} pone el SOLD OUT con {1} dentro #{2}', '{0} hangs the SOLD OUT sign with {1} inside #{2}', '{0} coloca o SOLD OUT com {1} dentro #{2}'),
  ('Afloje {0} que era {1}, hermmano 😭', 'Easy {0}, that was {1}, brommther 😭', 'Calma {0}, que era o {1}, irmmão 😭'))
anade('v.platano.previa',
  ('No soy adivino, pero {0} vs {1}... Ahora ssssé', 'I\'m no fortune teller, but {0} vs {1}... Now I knowww', 'Não sou adivinho, mas {0} vs {1}... Agora eu sssei'),
  ('{0} vs {1}: el cinturonsito, la nevera y yo #{2}', '{0} vs {1}: the little belt, the fridge and me #{2}', '{0} vs {1}: o cinturãozinho, a geladeira e eu #{2}'))
anade('v.platano.lista',
  ('Mis rankings de la {0}, hechos con ceras y con cariño', 'My {0} rankings, made with crayons and love', 'Meus rankings da {0}, feitos com giz de cera e carinho'))
anade('m.platano',
  ('AFLOJE', 'EASY', 'CALMA'), ('SOLD OUT', '=', '='), ('NI NÁ', 'NOT AT ALL', 'NEM NADA'), ('NO SOY ADIVINO', 'NO FORTUNE TELLER', 'NÃO SOU ADIVINHO'))

# ── DESDE LA JAULA MMA (Alberto, @desdelajaulamma) ─────────────────────────
# Lo pidió el jugador el 23 de diciembre de 2026, con sus capturas: «casual
# hardcore», ni periodista ni peleador. Empieza con 🥊 o ⚠️, da el dato, lo
# matiza («no es oficial todavía»), remata con su opinión y pregunta («👇»). En
# las miniaturas, «EL EXAMEN». Se imita la manera, nada copiado.
b('v.desdelajaula.pelea',
  ('EL EXAMEN lo aprueba {0} | Lo que enseña su victoria ante {1}', '{0} PASSES THE TEST | What his win over {1} shows', 'O TESTE quem passa é {0} | O que mostra a vitória sobre {1}'),
  ('🥊 {0} vs {1}: el dato que casi nadie ha comentado', '🥊 {0} vs {1}: the stat almost nobody mentioned', '🥊 {0} vs {1}: o dado que quase ninguém comentou'),
  ('{0} gana a {1}. ¿Se acaba el debate en la {2}?', '{0} beats {1}. Is the {2} debate over?', '{0} vence {1}. Acabou o debate na {2}?'),
  ('Lo de {1} no es para enterrarle | Opinión tras la {2}', 'Don\'t bury {1} just yet | Opinion after {2}', 'Não é pra enterrar o {1} | Opinião depois da {2}'),
  ('Vi {0} vs {1} dos veces y cambié de opinión 🥊', 'I watched {0} vs {1} twice and changed my mind 🥊', 'Vi {0} vs {1} duas vezes e mudei de opinião 🥊'))
b('v.desdelajaula.previa',
  ('EL EXAMEN ES PARA {0} | Previa contra {1}', 'THE TEST IS FOR {0} | Preview against {1}', 'O TESTE É PARA {0} | Prévia contra {1}'),
  ('🥊 {0} vs {1}: datos, matices y mi opinión', '🥊 {0} vs {1}: facts, nuances and my opinion', '🥊 {0} vs {1}: dados, nuances e minha opinião'),
  ('¿Qué se juega de verdad {1} ante {0}? #{2}', 'What is really at stake for {1} against {0}? #{2}', 'O que {1} realmente arrisca contra {0}? #{2}'))
b('v.desdelajaula.noticias',
  ('⚠️ {2} vs {3}: qué es oficial y qué no en la {0}', '⚠️ {2} vs {3}: what\'s official and what isn\'t in the {0}', '⚠️ {2} vs {3}: o que é oficial e o que não é na {0}'),
  ('Repaso de la semana en la {0}, sin humo | {2} y {3}', 'The week in {0}, no smoke | {2} and {3}', 'Resumo da semana na {0}, sem enrolação | {2} e {3}'),
  ('🥊 El lío del {5} en la {0}, explicado para casuales', '🥊 The {0} {5} mess, explained for casuals', '🥊 A confusão do {5} na {0}, explicada para casuais'))
b('v.desdelajaula.ranking',
  ('¿Quién merece la oportunidad en el {5}? Nombres y datos', 'Who deserves the shot at {5}? Names and numbers', 'Quem merece a chance no {5}? Nomes e dados'),
  ('El {5} de la {0}, puesto a puesto: {2}, {3} y el resto', 'The {0} {5} spot by spot: {2}, {3} and the rest', 'O {5} da {0}, posição por posição: {2}, {3} e o resto'))
b('x.desdelajaula.video',
  ('🥊 Nuevo vídeo: {0}. Os leo abajo 👇', '🥊 New video: {0}. Tell me below 👇', '🥊 Vídeo novo: {0}. Leio vocês aqui embaixo 👇'),
  ('Ya podéis verlo: {0}. Con datos y con opinión, cada cosa en su sitio', 'You can watch it now: {0}. Facts and opinion, each in its place', 'Já podem ver: {0}. Com dados e com opinião, cada coisa no seu lugar'))
b('x.desdelajaula.normal',
  ('🥊 {1} ha pedido la oportunidad contra {0}. No hay nada firmado todavía. ¿Se la ha ganado? 👇', '🥊 {1} has asked for a shot at {0}. Nothing is signed yet. Has he earned it? 👇', '🥊 {1} pediu a chance contra {0}. Nada assinado ainda. Ele merece? 👇'),
  ('⚠️ Ojo con dar por hecha la pelea {0} vs {1}: en la {2} no la han anunciado', '⚠️ Careful taking {0} vs {1} for granted: {2} hasn\'t announced it', '⚠️ Cuidado ao dar como certa a luta {0} vs {1}: a {2} não anunciou'),
  ('Mi opinión: a {0} le favorece que {1} tenga que salir a buscarle. Al revés, la pelea cambia entera', 'My opinion: it suits {0} if {1} has to come looking for him. The other way round, it\'s a different fight', 'Minha opinião: favorece {0} que {1} tenha que ir atrás dele. Ao contrário, a luta muda inteira'),
  ('🥊 {0} manda en la {2}. Pero el examen de verdad se llama {1}', '🥊 {0} rules {2}. But the real test is called {1}', '🥊 {0} manda na {2}. Mas o teste de verdade se chama {1}'),
  ('Se puede reconocer lo que hace {0} y pensar a la vez que {1} le pone en problemas. Las dos cosas caben', 'You can respect what {0} does and still think {1} gives him trouble. Both things fit', 'Dá pra reconhecer o que {0} faz e achar ao mesmo tempo que {1} complica pra ele. As duas coisas cabem'))
b('x.desdelajaula.dia',
  ('🥊 Semana de {0}. ¿Qué pelea del cartel no os perdéis por nada? 👇', '🥊 {0} week. Which fight on the card are you not missing for anything? 👇', '🥊 Semana de {0}. Que luta do card vocês não perdem por nada? 👇'),
  ('⚠️ Horario de la {0}: revisadlo bien, que luego nos plantamos en la estelar sin haber cenado', '⚠️ {0} start time: check it properly, or we\'ll reach the main event without dinner', '⚠️ Horário da {0}: confiram direito, que depois chegamos na principal sem jantar'),
  ('La {0} no está floja: está en obras. Hay tres o cuatro nombres que en un año mandan', '{0} isn\'t weak: it\'s under construction. There are three or four names who\'ll run it in a year', 'A {0} não está fraca: está em obras. Tem três ou quatro nomes que mandam daqui a um ano'),
  ('Dato y opinión no son lo mismo. De la {0} hoy tengo dos datos y catorce opiniones', 'Fact and opinion aren\'t the same. On {0} today I have two facts and fourteen opinions', 'Dado e opinião não são a mesma coisa. Da {0} hoje tenho dois dados e catorze opiniões'))
b('x.desdelajaula.reaccion',
  ('🥊 {0} gana a {1} en la {2}. No hay debate con el resultado. Con lo que viene ahora, sí 👇', '🥊 {0} beats {1} in the {2}. No debating the result. What comes next, though… 👇', '🥊 {0} vence {1} na {2}. O resultado não se discute. O que vem agora, sim 👇'),
  ('Victoria seria de {0}. Y una cosa: {1} llega a esta pelea con otra dureza en un año', 'Serious win for {0}. And one thing: in a year, {1} shows up to this fight a different man', 'Vitória séria de {0}. E uma coisa: daqui a um ano {1} chega nessa luta com outra dureza'),
  ('⚠️ Antes de pedir el cinturón para {0}: que repita esto contra uno de los de arriba', '⚠️ Before you ask for a title shot for {0}: let him do this against someone at the top', '⚠️ Antes de pedir o cinturão para {0}: que repita isso contra um dos de cima'),
  ('Examen aprobado para {0}. {1}, a septiembre #{2}', '{0} passes the exam. {1} has to resit #{2}', 'Teste aprovado para {0}. {1} fica de recuperação #{2}'))
b('x.desdelajaula.broma',
  ('Casual hardcore: no entreno, pero he perdido un sábado entero discutiendo un 29-28', 'Hardcore casual: I don\'t train, but I lost an entire Saturday arguing over a 29-28', 'Casual hardcore: não treino, mas perdi um sábado inteiro discutindo um 29-28'),
  ('🥊 Prometí no trasnochar por las MMA en 2020, en 2021, en 2022…', '🥊 I promised not to stay up late for MMA in 2020, in 2021, in 2022…', '🥊 Prometi não virar a noite por causa do MMA em 2020, em 2021, em 2022…'),
  ('No soy periodista ni peleador. Soy el que manda audios de cuatro minutos después de cada velada', 'I\'m neither a journalist nor a fighter. I\'m the one who sends four-minute voice notes after every event', 'Não sou jornalista nem lutador. Sou o que manda áudios de quatro minutos depois de cada evento'),
  ('¿Os pasa que veis el pesaje y os entra hambre? Pregunto en serio 👇', 'Do you watch the weigh-in and get hungry? Serious question 👇', 'Vocês também veem a pesagem e ficam com fome? Pergunta séria 👇'))
b('c.desdelajaula',
  ('Por fin alguien que separa el dato de la opinión', 'Finally someone who separates fact from opinion', 'Finalmente alguém que separa dado de opinião'),
  ('Alberto, no estoy de acuerdo con lo de {0}, pero bien explicado 🥊', 'Alberto, I disagree about {0}, but well explained 🥊', 'Alberto, não concordo com o do {0}, mas bem explicado 🥊'),
  ('Los casuales hardcore también existimos, gracias', 'Hardcore casuals exist too, thank you', 'Os casuais hardcore também existem, obrigado'),
  ('El examen de {0} lo quiero ver yo en primera fila', 'I want a front row seat for {0}\'s test', 'O teste do {0} eu quero ver da primeira fila'))
b('m.desdelajaula',
  ('EL EXAMEN', 'THE TEST', 'O TESTE'), ('¿SE LO COME?', 'TOO MUCH FOR HIM?', 'VAI SER DEMAIS?'), ('NO ES OFICIAL', 'NOT OFFICIAL', 'NÃO É OFICIAL'),
  ('SIN DEBATE', 'NO DEBATE', 'SEM DEBATE'), ('MI OPINIÓN', 'MY OPINION', 'MINHA OPINIÃO'))

# ── EL ROOKIE DE LAS MMA (@RageCageBossMMA) ────────────────────────────────
# También del 23 de diciembre de 2026. Cuenta nueva y pequeña: humor seco,
# frases cortas, listas en tres pasos, comparaciones absurdas con «<» y alguna
# frase poética. Solo en Redes, sin canal. Aquí se ríe de sí mismo y del aficionado: nunca insulta ni se
# mete con nadie de verdad. La foto y la cabecera son dibujos hechos para el
# juego (el jugador pidió otra foto).
b('x.elrookie.normal',
  ('Lo mejor que le puede pasar a la {2}, en tres pasos: 1) firman {0} contra {1}, 2) nadie se lesiona, 3) nos callamos todos veinticinco minutos.', 'The best thing that can happen to {2}, in three steps: 1) they book {0} vs {1}, 2) nobody gets hurt, 3) we all shut up for twenty-five minutes.', 'O melhor que pode acontecer com a {2}, em três passos: 1) assinam {0} contra {1}, 2) ninguém se machuca, 3) todo mundo cala a boca por vinte e cinco minutos.'),
  ('{0} contra {1}. Dime la hora y apago el móvil', '{0} vs {1}. Tell me the time and my phone goes off', '{0} contra {1}. Me diz a hora e eu desligo o celular'),
  ('Discutir si {1} merece a {0} < ver a {1} contra {0}', 'Arguing whether {1} deserves {0} < watching {1} vs {0}', 'Discutir se {1} merece {0} < ver {1} contra {0}'),
  ('Todo el mundo tiene un plan para {0}. {1} al menos ha comprado el billete', 'Everybody has a plan for {0}. {1} at least bought the ticket', 'Todo mundo tem um plano para {0}. {1} pelo menos comprou a passagem'))
b('x.elrookie.dia',
  ('Hay {0} este fin de semana. Mi vida social pide el cambio', 'There\'s {0} this weekend. My social life is asking to be subbed off', 'Tem {0} neste fim de semana. Minha vida social pede pra sair'),
  ('Ver la {0} entera < decir que has visto la {0} entera', 'Watching all of {0} < saying you watched all of {0}', 'Ver a {0} inteira < dizer que viu a {0} inteira'),
  ('En la {0} hay quien pelea por la gloria y quien pelea por el alquiler. Yo voy siempre con los segundos', 'In {0} some fight for glory and some fight for rent. I always root for the second lot', 'Na {0} tem quem lute pela glória e quem lute pelo aluguel. Eu torço sempre pelos segundos'),
  ('Ven a hablar de la {0}, que aún queda sitio. Mucho sitio', 'Come talk about {0}, there\'s still room. Lots of room', 'Vem falar da {0}, que ainda tem lugar. Muito lugar'))
b('x.elrookie.reaccion',
  ('{0} gana. {1} aprende. Yo ceno', '{0} wins. {1} learns. I have dinner', '{0} vence. {1} aprende. Eu janto'),
  ('Hay derrotas que pesan menos que la báscula del viernes. Arriba, {1}', 'Some losses weigh less than Friday\'s scale. Chin up, {1}', 'Tem derrota que pesa menos que a balança de sexta. Levanta, {1}'),
  ('Lo de {0} ha sido tan claro que hoy no voy a poder discutir con nadie. Un desastre #{2}', '{0} was so clear I can\'t argue with anyone today. A disaster #{2}', 'O do {0} foi tão claro que hoje não vou poder discutir com ninguém. Um desastre #{2}'),
  ('{0} con la mano levantada y {1} con la cabeza alta. Hoy no hay chiste', '{0} with his hand raised and {1} with his head high. No joke today', '{0} com a mão levantada e {1} de cabeça erguida. Hoje não tem piada'))
b('x.elrookie.broma',
  ('Entrenar a las siete de la mañana < contar que entrenas a las siete de la mañana', 'Training at seven in the morning < telling people you train at seven in the morning', 'Treinar às sete da manhã < contar que treina às sete da manhã'),
  ('Tengo 39 seguidores y ninguna duda', 'I have 39 followers and zero doubts', 'Tenho 39 seguidores e nenhuma dúvida'),
  ('El silencio después de un pesaje también es una entrevista', 'The silence after a weigh-in is an interview too', 'O silêncio depois de uma pesagem também é uma entrevista'),
  ('Soy el novato de esto. Llevo toda la vida', 'I\'m the rookie around here. Have been all my life', 'Sou o novato disso aqui. Faz a vida inteira'),
  ('Mi carrera en tres pasos: abrir la cuenta, opinar, cenar solo', 'My career in three steps: open the account, have opinions, dine alone', 'Minha carreira em três passos: abrir a conta, opinar, jantar sozinho'))

# UFACombis (solo en Redes y Tubo) y Gonzalo, alguna más.
anade('x.ufacombis.normal',
  ('NUESTRA OPINIÓN DE LA SEMANA: {0} MANDA Y {1} APRIETA ✅ #{2}', 'OUR TAKE OF THE WEEK: {0} RULES AND {1} IS COMING ✅ #{2}', 'NOSSA OPINIÃO DA SEMANA: {0} MANDA E {1} APERTA ✅ #{2}'),
  ('SI {1} GANA LA SIGUIENTE, EN LA {2} NO PUEDEN DECIRLE QUE NO 👀', 'IF {1} WINS HIS NEXT ONE, {2} CAN\'T TELL HIM NO 👀', 'SE {1} VENCER A PRÓXIMA, NA {2} NÃO PODEM DIZER NÃO 👀'))
anade('x.gonzalocampos.normal',
  ('He preguntado en la {2} por {0} contra {1}. Me han sonreído. Y hasta ahí puedo leer', 'I asked {2} about {0} vs {1}. They smiled at me. That\'s all I can say', 'Perguntei na {2} sobre {0} contra {1}. Sorriram pra mim. E até aí posso contar'))

# ── A SOBRE LIMPIO (David, @asobrelimpio) ──────────────────────────────────
# Abre sobres de cartas de MMA, enseña su colección, cambia repetidas y opina
# de las actuaciones: «BRUTAL …🙌🙌», «lo siento por …, pero voy con …», «da
# gusto verle pelear», 😍🔥🤠. Nada de marcas de cartas ni de la promotora de
# verdad, y nada de lo que vale una carta: colección, no dinero.
b('v.asobrelimpio.pelea',
  ('ABRO SOBRES tras la victoria de {0}: ¿saldrá su carta? 😍', 'OPENING PACKS after {0}\'s win: will his card show up? 😍', 'ABRO PACOTES depois da vitória de {0}: será que sai o card dele? 😍'),
  ('BRUTAL {0} 🙌 Abro un sobre de la {2} para celebrarlo', 'BRUTAL {0} 🙌 Opening a {2} pack to celebrate', 'BRUTAL {0} 🙌 Abro um pacote da {2} para comemorar'),
  ('Lo siento por {1}, pero qué actuación de {0}. Mi opinión + opening', 'Sorry for {1}, but what a performance from {0}. My take + pack opening', 'Pena do {1}, mas que atuação de {0}. Minha opinião + abertura de pacotes'),
  ('La actuación de {0} ante {1}, comentada carta a carta', '{0}\'s performance against {1}, card by card', 'A atuação de {0} contra {1}, comentada card a card'),
  ('¿Qué carta merece {0} después de esto? Opening de la {2} 🔥', 'What card does {0} deserve after this? {2} pack opening 🔥', 'Que card {0} merece depois disso? Abertura da {2} 🔥'),
  ('{0} gana a {1} y su carta pasa a la primera página del álbum 😍', '{0} beats {1} and his card moves to the first page of the binder 😍', '{0} vence {1} e o card dele vai para a primeira página do álbum 😍'))
b('v.asobrelimpio.previa',
  ('{0} vs {1}: abro sobres buscando a los dos antes de la pelea', '{0} vs {1}: opening packs looking for both before the fight', '{0} vs {1}: abro pacotes procurando os dois antes da luta'),
  ('Esta madrugada voy con {0}. Opening especial de la {2}', 'Tonight I\'m with {0}. Special {2} pack opening', 'Esta madrugada eu vou com {0}. Abertura especial da {2}'),
  ('¿Saldrá {0} o {1}? Opening de la semana de pelea #{2}', 'Will it be {0} or {1}? Fight week pack opening #{2}', 'Vai sair {0} ou {1}? Abertura da semana de luta #{2}'))
b('v.asobrelimpio.perfil',
  ('Mi colección de {0}: todas sus cartas desde la {1}', 'My {0} collection: all his cards since {1}', 'Minha coleção de {0}: todos os cards dele desde a {1}'),
  ('Por fin tengo la carta FIRMADA de {0} 😍😍', 'I finally got the SIGNED card of {0} 😍😍', 'Finalmente tenho o card AUTOGRAFADO de {0} 😍😍'),
  ('¿Llegará {0} a la {2}? Le busco en sobres de la {1}', 'Will {0} make it to the {2}? Hunting for him in {1} packs', 'Será que {0} chega à {2}? Procuro ele nos pacotes da {1}'),
  ('Por qué {0} es uno de mis peleadores favoritos (y sus cartas)', 'Why {0} is one of my favourite fighters (and his cards)', 'Por que {0} é um dos meus lutadores favoritos (e os cards dele)'))
b('v.asobrelimpio.lista',
  ('Las {1} cartas más bonitas de mi colección de la {0}', 'The {1} most beautiful {0} cards in my collection', 'Os {1} cards mais bonitos da minha coleção da {0}'),
  ('TOP {1} cartas del {5}: {2}, {3}...', 'TOP {1} cards of the {5}: {2}, {3}...', 'TOP {1} cards do {5}: {2}, {3}...'),
  ('Mis {1} cartas favoritas de {4}', 'My {1} favourite cards of {4}', 'Meus {1} cards favoritos de {4}'),
  ('{1} cartas que me faltan para completar la {0}', '{1} cards I\'m missing to complete the {0} set', '{1} cards que me faltam para completar a {0}'))
b('v.asobrelimpio.historia',
  ('Las cartas más buscadas de la historia de la {0}', 'The most wanted cards in {0} history', 'Os cards mais procurados da história da {0}'),
  ('De la primera carta de {2} a la última: su carrera en cromos', 'From {2}\'s first card to the latest: his career in cards', 'Do primeiro card de {2} ao último: a carreira dele em figurinhas'))
b('v.asobrelimpio.directo',
  ('EN DIRECTO 🔴 Abriendo sobres mientras vemos la {0}: {2} vs {3}', 'LIVE 🔴 Opening packs while we watch the {0}: {2} vs {3}', 'AO VIVO 🔴 Abrindo pacotes enquanto vemos a {0}: {2} vs {3}'),
  ('Opening en directo + la velada de la {0} 🔥', 'Live pack opening + the {0} card 🔥', 'Abertura ao vivo + o evento da {0} 🔥'))
b('x.asobrelimpio.video',
  ('Nuevo vídeo en el canal 📦 {0}', 'New video on the channel 📦 {0}', 'Vídeo novo no canal 📦 {0}'),
  ('{0} 😍 Ya en el canal. ¿Qué os ha salido a vosotros?', '{0} 😍 Out now on the channel. What did you pull?', '{0} 😍 Já no canal. O que saiu para vocês?'))
b('x.asobrelimpio.normal',
  ('Lo siento por {0}, que también me encanta, pero voy con {1}. Siempre es un gustazo verle pelear, sea cual sea el resultado 🔥',
   'Sorry for {0}, who I also love, but I\'m with {1}. Always a treat to watch him fight, whatever the result 🔥',
   'Pena do {0}, que eu também adoro, mas eu vou com {1}. Sempre é um prazer ver ele lutar, seja qual for o resultado 🔥'),
  ('Tengo las cartas de {0} y {1} en la misma página del álbum. Que se vean ya en la {2} 😍',
   'I\'ve got {0} and {1}\'s cards on the same binder page. Make it happen, {2} 😍',
   'Tenho os cards de {0} e {1} na mesma página do álbum. Que se enfrentem logo na {2} 😍'),
  ('¿Alguien tiene la carta de {1} para cambiar? Me falta para completar la página de la {2}',
   'Anyone got {1}\'s card to trade? It\'s the last one for my {2} page',
   'Alguém tem o card do {1} para trocar? Falta para completar a página da {2}'),
  ('{0} es campeón y {1} se lo ha ganado. Yo ya tengo las dos cartas preparadas 🤠',
   '{0} is champ and {1} has earned it. I\'ve already got both cards ready 🤠',
   '{0} é campeão e {1} mereceu. Eu já tenho os dois cards prontos 🤠'))
b('x.asobrelimpio.dia',
  ('Hoy toca opening de sobres antes de la #{0} 📦🔥', 'Pack opening before #{0} today 📦🔥', 'Hoje tem abertura de pacotes antes da #{0} 📦🔥'),
  ('Semana de #{0}: álbum preparado y sobres por abrir. ¿Con quién vais?', '#{0} week: binder ready and packs to open. Who are you going with?', 'Semana de #{0}: álbum pronto e pacotes para abrir. Vocês vão com quem?'),
  ('¿Quieres cambiar cromos de MMA? ¡Escríbeme! Esta semana de #{0} cambio repetidas', 'Want to trade MMA cards? Message me! Trading my doubles this #{0} week', 'Quer trocar figurinhas de MMA? Me escreve! Nesta semana de #{0} troco as repetidas'),
  ('Madrugada de #{0} con las cartas de la estelar en la mesa 🤠', '#{0} late night with the main event cards on the table 🤠', 'Madrugada de #{0} com os cards da luta principal na mesa 🤠'))
b('x.asobrelimpio.reaccion',
  ('BRUTAL {0} 🙌🙌🙌🙌', 'BRUTAL {0} 🙌🙌🙌🙌', 'BRUTAL {0} 🙌🙌🙌🙌'),
  ('Aquí bancamos a {0} desde el primer día 😍 Qué gusto verle pelear #{2}', 'We\'ve backed {0} since day one 😍 Such a joy to watch him fight #{2}', 'Aqui a gente apoia {0} desde o primeiro dia 😍 Que prazer ver ele lutar #{2}'),
  ('Lo siento por {1}, pero qué actuación de {0}. Su carta va directa a la vitrina 🔥 #{2}', 'Sorry for {1}, but what a performance from {0}. His card goes straight into the display case 🔥 #{2}', 'Pena do {1}, mas que atuação de {0}. O card dele vai direto para a vitrine 🔥 #{2}'),
  ('No esperábamos que {0} lo hiciera así ante {1}. Fenómeno 😍😍 #{2}', 'Didn\'t expect {0} to do it like that against {1}. A phenomenon 😍😍 #{2}', 'Não esperávamos que {0} fizesse assim contra {1}. Fenômeno 😍😍 #{2}'))
b('x.asobrelimpio.broma',
  ('Me prometí no abrir más sobres este mes. Llevo tres 🙃', 'I promised myself no more packs this month. I\'m on three 🙃', 'Prometi não abrir mais pacotes este mês. Já vou em três 🙃'),
  ('Fundas, protectores rígidos y paciencia. El coleccionismo también es un deporte de contacto 🥊', 'Sleeves, top loaders and patience. Collecting is a contact sport too 🥊', 'Sleeves, protetores rígidos e paciência. Colecionar também é esporte de contato 🥊'),
  ('Me ha salido repetida por quinta vez la misma carta. Si alguien la quiere, ¡escribidme!', 'Pulled the same card for the fifth time. If anyone wants it, message me!', 'Saiu repetido pela quinta vez o mesmo card. Se alguém quiser, me escreve!'),
  ('En casa preguntan por qué hay un álbum de cartas en la mesa del salón. Es por el MMA 😂', 'They\'re asking at home why there\'s a card binder on the living room table. It\'s for MMA 😂', 'Em casa perguntam por que tem um álbum de cards na mesa da sala. É pelo MMA 😂'))
b('c.asobrelimpio',
  ('¿Qué te salió al final, David?', 'What did you pull in the end, David?', 'O que saiu no fim, David?'),
  ('Te cambio la de {0} por dos repetidas', 'I\'ll trade you the {0} one for two doubles', 'Te troco o do {0} por dois repetidos'),
  ('Esa carta firmada es una pasada 😍', 'That signed card is amazing 😍', 'Esse card autografado é demais 😍'),
  ('Abre más sobres en directo, porfa', 'Open more packs live, please', 'Abre mais pacotes ao vivo, por favor'),
  ('Lo de {0} anoche fue brutal, igual que tu opening', 'What {0} did last night was brutal, just like your opening', 'O que {0} fez ontem foi brutal, igual à sua abertura'))
b('m.asobrelimpio',
  ('BRUTAL', '=', '='), ('OPENING', 'PACK OPENING', 'ABERTURA'), ('¿SALDRÁ?', 'WILL IT HIT?', 'VAI SAIR?'),
  ('MI COLECCIÓN', 'MY COLLECTION', 'MINHA COLEÇÃO'), ('¡LA TENGO!', 'GOT IT!', 'CONSEGUI!'), ('ABRO SOBRES', 'OPENING PACKS', 'ABRO PACOTES'))

b('v.asobrelimpio.fichaje',
  ('{0} ficha por la {1}: ¿cuándo saldrá su primera carta? 📦', '{0} signs with {1}: when will his first card drop? 📦', '{0} assina com a {1}: quando sai o primeiro card dele? 📦'),
  ('Busco a {0} en sobres de la {1} tras su fichaje', 'Hunting for {0} in {1} packs after his signing', 'Procuro {0} nos pacotes da {1} depois da contratação'),
  ('{0} llega a la {1} y yo ya le hago sitio en el álbum 😍', '{0} joins {1} and I\'m already making room in the binder 😍', '{0} chega à {1} e eu já abro espaço no álbum 😍'))
b('d.asobrelimpio',
  ('Abro sobres, enseño lo que me sale y comento a los peleadores. Si quieres cambiar repetidas, ¡escríbeme!', 'I open packs, show what I pull and talk about the fighters. Want to trade doubles? Message me!', 'Abro pacotes, mostro o que sai e comento os lutadores. Quer trocar repetidas? Me escreve!'),
  ('Opening de sobres y mi opinión de la velada. Dime en los comentarios qué carta te falta.', 'Pack opening and my take on the card. Tell me in the comments which card you\'re missing.', 'Abertura de pacotes e minha opinião sobre o evento. Me diz nos comentários que card falta para você.'),
  ('Cartas, colección y MMA. Todo lo que sale en el vídeo es de mi colección.', 'Cards, collecting and MMA. Everything in the video is from my collection.', 'Cards, coleção e MMA. Tudo o que aparece no vídeo é da minha coleção.'))
anade('m.asobrelimpio',
  ('FIRMADA', 'SIGNED', 'AUTOGRAFADO'), ('REPETIDA', 'DOUBLE', 'REPETIDO'), ('NUMERADA', 'NUMBERED', 'NUMERADO'),
  ('¡QUÉ CARTA!', 'WHAT A CARD!', 'QUE CARD!'), ('SOBRE A SOBRE', 'PACK BY PACK', 'PACOTE A PACOTE'))
anade('x.asobrelimpio.normal',
  ('Para mí {1} merece ya la oportunidad ante {0}. Peleón asegurado en la {2} 🔥', 'For me {1} has earned the shot at {0}. A guaranteed war in the {2} 🔥', 'Para mim {1} já merece a chance contra {0}. Pegação garantida na {2} 🔥'),
  ('{0} sigue siendo de mis favoritos, pero ojo con {1}. Tiene algo especial', '{0} is still one of my favourites, but watch out for {1}. There\'s something special there', '{0} continua entre os meus favoritos, mas cuidado com {1}. Ele tem algo especial'))
anade('x.asobrelimpio.reaccion',
  ('Qué gustazo ver pelear a {0}, sea cual sea el rival. {1} lo intentó hasta el final #{2}', 'Such a joy watching {0} fight, whoever the opponent. {1} kept trying until the end #{2}', 'Que prazer ver {0} lutar, seja quem for o rival. {1} tentou até o fim #{2}'),
  ('Ánimo a {1}, que volverá. Pero lo de {0} hoy ha sido otro nivel 🙌 #{2}', 'Hang in there {1}, he\'ll be back. But {0} was on another level today 🙌 #{2}', 'Força, {1}, ele vai voltar. Mas {0} hoje esteve em outro nível 🙌 #{2}'))

# ── MÁS TEXTO DE MINIATURA PARA TODOS ───────────────────────────────────────
anade('m.ko',
  ('KO DEL AÑO', 'KO OF THE YEAR', 'NOCAUTE DO ANO'), ('NI LO VIO', 'NEVER SAW IT', 'NEM VIU'),
  ('A DORMIR', 'NIGHT NIGHT', 'BOA NOITE'))
anade('m.sub',
  ('LE DURMIÓ', 'PUT HIM TO SLEEP', 'FEZ DORMIR'), ('TAP TAP', '=', '='))
anade('m.dec',
  ('25 MINUTOS DE GUERRA', '25 MINUTES OF WAR', '25 MINUTOS DE GUERRA'), ('DIVIDIDA', 'SPLIT', 'DIVIDIDA'))
anade('m.polemica',
  ('NO ES NORMAL', 'NOT NORMAL', 'NÃO É NORMAL'), ('VERGÜENZA', 'SHAMEFUL', 'VERGONHA'))
anade('m.pierde',
  ('HUNDIDO', 'GUTTED', 'ARRASADO'), ('¿FIN DE ERA?', 'END OF AN ERA?', 'FIM DE UMA ERA?'))
anade('m.titulo',
  ('NUEVO CAMPEÓN', 'NEW CHAMP', 'NOVO CAMPEÃO'), ('LO LOGRÓ', 'HE DID IT', 'CONSEGUIU'))
anade('m.previa',
  ('CARA A CARA', 'FACE-OFF', 'CARA A CARA'), ('LAS CLAVES', 'THE KEYS', 'AS CHAVES'))
anade('m.noticias',
  ('BOMBAZO', 'BOMBSHELL', 'BOMBA'), ('OFICIAL', 'OFFICIAL', 'OFICIAL'))
anade('m.historia',
  ('SU HISTORIA', 'HIS STORY', 'SUA HISTÓRIA'), ('DOCUMENTAL', 'DOCUMENTARY', 'DOCUMENTÁRIO'))
anade('m.tecnica',
  ('ASÍ SE HACE', "HOW IT'S DONE", 'ASSIM SE FAZ'), ('PASO A PASO', 'STEP BY STEP', 'PASSO A PASSO'))
