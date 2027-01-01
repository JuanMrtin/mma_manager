// ═══════════════════════════════════════════════════════════════════════════
// SISTEMA DE IDIOMAS
// ═══════════════════════════════════════════════════════════════════════════
//
// Fuente ÚNICA de las traducciones. Antes había dos diccionarios —este y una
// copia dentro de `main.dart`— y ninguno de los dos se usaba de verdad: el
// juego tenía 3.752 cadenas visibles y solo 14 llamadas a `t()`. Elegir
// "English" en Ajustes no cambiaba prácticamente nada, y encima el idioma
// volvía a español en cada arranque porque no se guardaba en ningún sitio.
//
// Para añadir texto traducible:
//   1. añade la clave a `_tr` con los ocho idiomas,
//   2. usa `t('miClave')` donde antes ponías la cadena en español.
//
// Si falta un idioma para una clave, cae a español en vez de romper.
import 'package:flutter/widgets.dart' show ValueNotifier, WidgetsBinding;
import 'package:shared_preferences/shared_preferences.dart';

/// Idiomas que el juego OFRECE. En el diccionario hay además traducciones
/// a fr, de, ja, ko y ru de la parte de interfaz, pero la prosa —1.937
/// frases entre eventos, noticias y narración de combate— solo está en
/// estos tres. Ofrecer un idioma a medias es peor que no ofrecerlo: el
/// jugador se encuentra media pantalla en español.
///
/// Para reactivar uno, basta con volver a añadirlo aquí y a `_langs` en
/// Ajustes cuando su prosa esté terminada.
const List<String> kIdiomas = ['es', 'en', 'pt'];

const String _clavePrefs = 'mma_manager_lang_v1';

String _appLang = 'es';
String get appLang => _appLang;

/// Avisa cuando cambia el idioma: la app se repinta con él (ver `IdiomaScope`
/// en lib/widgets/tx.dart).
final ValueNotifier<String> cambiosDeIdioma = ValueNotifier<String>('es');

/// Carga el idioma guardado. Se llama una vez en `main()`. La primera vez,
/// sin nada guardado, sale del idioma del móvil.
Future<void> cargarIdioma() async {
  try {
    final p = await SharedPreferences.getInstance();
    final code = p.getString(_clavePrefs);
    _appLang = code != null && kIdiomas.contains(code) ? code : idiomaDelDispositivo();
  } catch (_) {
    _appLang = 'es';
  }
  cambiosDeIdioma.value = _appLang;
}

/// El idioma que toca según el del móvil: el mismo si el juego lo tiene,
/// español para las otras lenguas de España e inglés para el resto.
String idiomaDelDispositivo() {
  final String movil = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  if (kIdiomas.contains(movil)) return movil;
  if (const {'ca', 'gl', 'eu'}.contains(movil)) return 'es';
  return 'en';
}

/// Cambia el idioma y lo deja guardado para el próximo arranque.
Future<void> setLang(String code) async {
  if (!kIdiomas.contains(code)) return;
  _appLang = code;
  cambiosDeIdioma.value = code;
  try {
    final p = await SharedPreferences.getInstance();
    await p.setString(_clavePrefs, code);
  } catch (_) {
    // Si no se puede guardar, al menos vale para esta sesión.
  }
}

/// Texto traducido. Sin traducción para el idioma activo, cae a español; sin
/// clave, devuelve la propia clave para que el hueco se vea en pantalla en
/// vez de quedar en blanco.
String t(String key) {
  final s = _tr[key]?[_appLang] ?? _tr[key]?['es'] ?? key;
  return retocarTexto == null ? s : retocarTexto!(s);
}

/// Retoque de los textos que se enseñan: lo pone NameOverrides cuando hay
/// promotoras renombradas (paquetes de la comunidad o el editor), para que
/// "la UFA" salga con las siglas que se ven. Null: nada que retocar.
String Function(String)? retocarTexto;

/// Texto traducido **con huecos**.
///
/// La narración del combate está llena de frases como
/// `"$at mete un directo y $def retrocede"`. Al mover esas cadenas a un
/// diccionario la interpolación de Dart deja de funcionar: el `$at` se
/// resuelve donde está escrito el literal, no donde se lee. Por eso las
/// frases traducidas guardan huecos con llaves —`'{at} mete un directo y
/// {def} retrocede'`— y se rellenan aquí.
///
/// Un hueco que no se pase se deja tal cual, para que el fallo se vea en
/// pantalla en vez de quedar una frase a medias.
String tf(String key, Map<String, String> valores) {
  var s = t(key);
  valores.forEach((k, v) => s = s.replaceAll('{$k}', v));
  return s;
}

/// ¿Cuántas claves hay traducidas? Lo usa el test de cobertura.
int get clavesTraducidas => _tr.length;

/// Huecos que quedan sin rellenar en una frase ya montada. Lo usa el test
/// para cazar traducciones que se dejaron un `{at}` por el camino.
List<String> huecosSinRellenar(String frase) =>
    RegExp(r'\{([a-zA-Z]+)\}').allMatches(frase).map((m) => m.group(1)!).toList();

/// Claves a las que les falta algún idioma.
List<String> get clavesIncompletas => _tr.entries
    .where((e) => kIdiomas.any((l) => !e.value.containsKey(l)))
    .map((e) => e.key)
    .toList();

final Map<String, Map<String, String>> _tr = {
  'about': {'es':'SOBRE EL JUEGO','en':'ABOUT','fr':'À PROPOS','de':'ÜBER DAS SPIEL','pt':'SOBRE O JOGO','ja':'ゲームについて','ko':'게임 정보','ru':'ОБ ИГРЕ'},
  'advanceCamp': {'es':'AVANZAR 2 DÍAS — TRAINING CAMP','en':'ADVANCE 2 DAYS — TRAINING CAMP','fr':'2 JOURS — CAMP','de':'2 TAGE — CAMP','pt':'2 DIAS — CAMP','ja':'2日 — キャンプ','ko':'2일 — 트레이닝 캠프','ru':'2 ДНЯ — ЛАГЕРЬ'},
  'advanceDay': {'es':'AVANZAR 2 DÍAS','en':'ADVANCE 2 DAYS','fr':'AVANCER 2 JOURS','de':'2 TAGE VOR','pt':'AVANÇAR 2 DIAS','ja':'2日進む','ko':'2일 전진','ru':'2 ДНЯ ВПЕРЁД'},
  'animations': {'es':'Animaciones','en':'Animations','fr':'Animations','de':'Animationen','pt':'Animações','ja':'アニメーション','ko':'애니메이션','ru':'Анимации'},
  'animationsDesc': {'es':'Efectos visuales en resultados de pelea.','en':'Visual effects on fight results.','fr':'Effets visuels sur les résultats de combat.','de':'Visuelle Effekte bei Kampfergebnissen.','pt':'Efeitos visuais nos resultados de luta.','ja':'試合結果のビジュアルエフェクト。','ko':'전투 결과의 시각 효과.','ru':'Визуальные эффекты результатов боя.'},
  'autoSave': {'es':'Guardado automático','en':'Auto-save','fr':'Sauvegarde auto','de':'Auto-Speichern','pt':'Salvamento automático','ja':'オートセーブ','ko':'자동 저장','ru':'Автосохранение'},
  'autoSaveDesc': {'es':'Guarda la partida tras cada acción importante.','en':'Saves after each important action.','fr':'Sauvegarde après chaque action importante.','de':'Speichert nach jeder wichtigen Aktion.','pt':'Salva após cada ação importante.','ja':'重要なアクションごとに保存します。','ko':'중요한 행동마다 자동 저장합니다.','ru':'Сохраняет после каждого важного действия.'},
  'cancel': {'es':'CANCELAR','en':'CANCEL','fr':'ANNULER','de':'ABBRECHEN','pt':'CANCELAR','ja':'キャンセル','ko':'취소','ru':'ОТМЕНА'},
  'continueBtn': {'es':'CONTINUAR','en':'CONTINUE','fr':'CONTINUER','de':'WEITER','pt':'CONTINUAR','ja':'続ける','ko':'계속','ru':'ПРОДОЛЖИТЬ'},
  'continueGame': {'es':'CONTINUAR PARTIDA','en':'CONTINUE GAME','fr':'CONTINUER LA PARTIE','de':'SPIEL FORTSETZEN','pt':'CONTINUAR JOGO','ja':'ゲーム続行','ko':'게임 계속','ru':'ПРОДОЛЖИТЬ ИГРУ'},
  'createLegend': {'es':'CREA TU LEYENDA','en':'CREATE YOUR LEGEND','fr':'CRÉEZ VOTRE LÉGENDE','de':'ERSTELLE DEINE LEGENDE','pt':'CRIE SUA LENDA','ja':'伝説を作れ','ko':'전설을 만들어라','ru':'СОЗДАЙ ЛЕГЕНДУ'},
  'dangerZone': {'es':'ZONA DE PELIGRO','en':'DANGER ZONE','fr':'ZONE DE DANGER','de':'GEFAHRENZONE','pt':'ZONA DE PERIGO','ja':'危険ゾーン','ko':'위험 구역','ru':'ОПАСНАЯ ЗОНА'},
  'debutAge': {'es':'EDAD DE DEBUT','en':'DEBUT AGE','fr':'ÂGE DE DÉBUT','de':'DEBÜTALTER','pt':'IDADE DE ESTREIA','ja':'デビュー年齢','ko':'데뷔 나이','ru':'ВОЗРАСТ ДЕБЮТА'},
  'deleteConfirm': {'es':'BORRAR Y EMPEZAR','en':'DELETE AND START','fr':'EFFACER ET COMMENCER','de':'LÖSCHEN UND STARTEN','pt':'APAGAR E COMEÇAR','ja':'削除して開始','ko':'삭제 후 시작','ru':'УДАЛИТЬ И НАЧАТЬ'},
  'deleteGame': {'es':'¿Borrar partida guardada?','en':'Delete saved game?','fr':'Supprimer la partie?','de':'Spielstand löschen?','pt':'Apagar jogo salvo?','ja':'セーブデータを削除?','ko':'저장 게임 삭제?','ru':'Удалить сохранение?'},
  'deleteSave': {'es':'Borrar partida','en':'Delete save','fr':'Supprimer la partie','de':'Spielstand löschen','pt':'Apagar partida','ja':'セーブ削除','ko':'저장 삭제','ru':'Удалить сохранение'},
  'deleteSaveDesc': {'es':'Elimina todos los datos. Acción irreversible.','en':'Deletes all data. This cannot be undone.','fr':'Supprime toutes les données. Irréversible.','de':'Löscht alle Daten. Nicht rückgängig zu machen.','pt':'Elimina todos os dados. Ação irreversível.','ja':'すべてのデータを削除します。元に戻せません。','ko':'모든 데이터를 삭제합니다. 되돌릴 수 없습니다.','ru':'Удаляет все данные. Действие необратимо.'},
  'developer': {'es':'Desarrollador','en':'Developer','fr':'Développeur','de':'Entwickler','pt':'Desenvolvedor','ja':'開発者','ko':'개발자','ru':'Разработчик'},
  'diffDesc': {'es':'Afecta las estadísticas base de tu luchador al inicio.','en':'Affects your fighter base stats at the start.','fr':'Affecte les stats de base de votre combattant.','de':'Beeinflusst die Basis-Stats deines Kämpfers.','pt':'Afeta as stats base do seu lutador.','ja':'開始時のファイターの基本ステータスに影響します。','ko':'시작 시 파이터 기본 능력치에 영향을 줍니다.','ru':'Влияет на базовые характеристики бойца.'},
  'difficulty': {'es':'ELIGE DIFICULTAD','en':'CHOOSE DIFFICULTY','fr':'CHOISISSEZ LA DIFFICULTÉ','de':'WÄHLE SCHWIERIGKEIT','pt':'ESCOLHA A DIFICULDADE','ja':'難易度を選択','ko':'난이도 선택','ru':'ВЫБОР СЛОЖНОСТИ'},
  'easy': {'es':'FÁCIL','en':'EASY','fr':'FACILE','de':'EINFACH','pt':'FÁCIL','ja':'かんたん','ko':'쉬움','ru':'ЛЁГКИЙ'},
  'fight': {'es':'¡A PELEAR!','en':'FIGHT!','fr':'COMBATTRE!','de':'KÄMPFEN!','pt':'LUTAR!','ja':'試合!','ko':'싸워라!','ru':'БОЙ!'},
  'fightStyle': {'es':'ELIGE TU ESTILO DE LUCHA','en':'CHOOSE YOUR FIGHT STYLE','fr':'CHOISISSEZ VOTRE STYLE','de':'WÄHLE DEINEN KAMPFSTIL','pt':'ESCOLHA SEU ESTILO','ja':'ファイトスタイルを選択','ko':'파이트 스타일 선택','ru':'ВЫБЕРИ СТИЛЬ БОЯ'},
  'gameplay': {'es':'GAMEPLAY','en':'GAMEPLAY','fr':'GAMEPLAY','de':'GAMEPLAY','pt':'GAMEPLAY','ja':'ゲームプレイ','ko':'게임플레이','ru':'ГЕЙМПЛЕЙ'},
  'graphics': {'es':'GRÁFICOS Y SONIDO','en':'GRAPHICS & SOUND','fr':'GRAPHISMES ET SON','de':'GRAFIK UND TON','pt':'GRÁFICOS E SOM','ja':'グラフィックとサウンド','ko':'그래픽 및 사운드','ru':'ГРАФИКА И ЗВУК'},
  'hard': {'es':'DIFÍCIL','en':'HARD','fr':'DIFFICILE','de':'SCHWER','pt':'DIFÍCIL','ja':'むずかしい','ko':'어려움','ru':'СЛОЖНЫЙ'},
  'langNote': {'es':'El cambio de idioma se aplica de inmediato.','en':'Language change applies immediately.','fr':'Le changement de langue s\'applique immédiatement.','de':'Die Sprachänderung wird sofort übernommen.','pt':'A mudança de idioma é aplicada imediatamente.','ja':'言語変更はすぐに反映されます。','ko':'언어 변경 즉시 적용됩니다.','ru':'Изменение языка применяется немедленно.'},
  'language': {'es':'Idioma','en':'Language','fr':'Langue','de':'Sprache','pt':'Idioma','ja':'言語','ko':'언어','ru':'Язык'},
  'legal': {'es':'LEGAL','en':'LEGAL','fr':'LÉGAL','de':'RECHTLICHES','pt':'LEGAL','ja':'法的情報','ko':'법적 정보','ru':'ПРАВОВАЯ ИНФОРМАЦИЯ'},
  'licenses': {'es':'Licencias de código abierto','en':'Open source licenses','fr':'Licences open source','de':'Open-Source-Lizenzen','pt':'Licenças de código aberto','ja':'オープンソースライセンス','ko':'오픈소스 라이선스','ru':'Лицензии с открытым исходным кодом'},
  'loading': {'es':'Cargando...','en':'Loading...','fr':'Chargement...','de':'Laden...','pt':'Carregando...','ja':'読込中...','ko':'로딩 중...','ru':'Загрузка...'},
  'name': {'es':'NOMBRE COMPLETO','en':'FULL NAME','fr':'NOM COMPLET','de':'VOLLSTÄNDIGER NAME','pt':'NOME COMPLETO','ja':'フルネーム','ko':'전체 이름','ru':'ПОЛНОЕ ИМЯ'},
  'nameRequired': {'es':'Introduce el nombre del luchador.','en':'Enter the fighter name.','fr':'Entrez le nom du combattant.','de':'Gib den Kämpfernamen ein.','pt':'Insira o nome do lutador.','ja':'ファイター名を入力してください。','ko':'파이터 이름을 입력하세요.','ru':'Введите имя бойца.'},
  'nationality': {'es':'NACIONALIDAD','en':'NATIONALITY','fr':'NATIONALITÉ','de':'NATIONALITÄT','pt':'NACIONALIDADE','ja':'国籍','ko':'국적','ru':'НАЦИОНАЛЬНОСТЬ'},
  'newGame': {'es':'NUEVA PARTIDA','en':'NEW GAME','fr':'NOUVELLE PARTIE','de':'NEUES SPIEL','pt':'NOVO JOGO','ja':'新しいゲーム','ko':'새 게임','ru':'НОВАЯ ИГРА'},
  'next': {'es':'SIGUIENTE','en':'NEXT','fr':'SUIVANT','de':'WEITER','pt':'PRÓXIMO','ja':'次へ','ko':'다음','ru':'ДАЛЕЕ'},
  'nickname': {'es':'APODO','en':'NICKNAME','fr':'SURNOM','de':'SPITZNAME','pt':'APELIDO','ja':'ニックネーム','ko':'별명','ru':'ПРОЗВИЩЕ'},
  'normal': {'es':'NORMAL','en':'NORMAL','fr':'NORMAL','de':'NORMAL','pt':'NORMAL','ja':'ノーマル','ko':'보통','ru':'НОРМАЛЬНЫЙ'},
  'privacy': {'es':'Política de Privacidad','en':'Privacy Policy','fr':'Politique de Confidentialité','de':'Datenschutzrichtlinie','pt':'Política de Privacidade','ja':'プライバシーポリシー','ko':'개인정보 처리방침','ru':'Политика конфиденциальности'},
  'privacyTitle': {'es':'Política de Privacidad','en':'Privacy Policy','fr':'Politique de Confidentialité','de':'Datenschutzrichtlinie','pt':'Política de Privacidade','ja':'プライバシーポリシー','ko':'개인정보 처리방침','ru':'Политика конфиденциальности'},
  'rest': {'es':'DESCANSAR','en':'REST','fr':'SE REPOSER','de':'AUSRUHEN','pt':'DESCANSAR','ja':'休む','ko':'휴식','ru':'ОТДЫХАТЬ'},
  'restCamp': {'es':'DESCANSAR (CAMP)','en':'REST (CAMP)','fr':'REPOS (CAMP)','de':'AUSRUHEN (CAMP)','pt':'DESCANSAR (CAMP)','ja':'休む（キャンプ）','ko':'휴식 (캠프)','ru':'ОТДЫХ (ЛАГЕРЬ)'},
  'selectLang': {'es':'IDIOMA / LANGUAGE','en':'LANGUAGE','fr':'LANGUE','de':'SPRACHE','pt':'IDIOMA','ja':'言語','ko':'언어','ru':'ЯЗЫК'},
  'selectSkills': {'es':'SELECCIONA HABILIDADES','en':'SELECT SKILLS','fr':'CHOISIR COMPÉTENCES','de':'FÄHIGKEITEN WÄHLEN','pt':'SELECIONAR HABILIDADES','ja':'スキル選択','ko':'스킬 선택','ru':'ВЫБРАТЬ НАВЫКИ'},
  'settings': {'es':'AJUSTES','en':'SETTINGS','fr':'PARAMÈTRES','de':'EINSTELLUNGEN','pt':'CONFIGURAÇÕES','ja':'設定','ko':'설定','ru':'НАСТРОЙКИ'},
  'showTips': {'es':'Mostrar consejos','en':'Show tips','fr':'Afficher les conseils','de':'Tipps anzeigen','pt':'Mostrar dicas','ja':'ヒントを表示','ko':'팁 표시','ru':'Показывать подсказки'},
  'showTipsDesc': {'es':'Consejos al inicio de cada pelea.','en':'Tips at the start of each fight.','fr':'Conseils au début de chaque combat.','de':'Tipps am Anfang jedes Kampfes.','pt':'Dicas no início de cada luta.','ja':'各試合開始時のヒント。','ko':'각 전투 시작 시 팁.','ru':'Советы в начале каждого боя.'},
  'startCareer': {'es':'INICIAR MODO CARRERA','en':'START CAREER MODE','fr':'DÉMARRER LA CARRIÈRE','de':'KARRIERE STARTEN','pt':'INICIAR CARREIRA','ja':'キャリア開始','ko':'커리어 시작','ru':'НАЧАТЬ КАРЬЕРУ'},
  'statPoints': {'es':'PUNTOS DE ATRIBUTO','en':'ATTRIBUTE POINTS','fr':'POINTS D\'ATTRIBUT','de':'ATTRIBUTPUNKTE','pt':'PONTOS DE ATRIBUTO','ja':'能力ポイント','ko':'스탯 포인트','ru':'ОЧКИ АТРИБУТОВ'},
  'styleDesc': {'es':'Determina tus bonos de estadísticas iniciales.','en':'This determines your initial stat bonuses.','fr':'Cela détermine vos bonus de stats initiaux.','de':'Bestimmt deine anfänglichen Stat-Boni.','pt':'Determina seus bônus de stats iniciais.','ja':'初期ステータスボーナスを決定します。','ko':'초기 스탯 보너스를 결정합니다.','ru':'Определяет начальные бонусы характеристик.'},
  'tabBiz': {'es':'Negocios','en':'Business','fr':'Affaires','de':'Business','pt':'Negócios','ja':'ビジネス','ko':'비즈니스','ru':'Бизнес'},
  'tabGym': {'es':'Gym','en':'Gym','fr':'Salle','de':'Gym','pt':'Gym','ja':'ジム','ko':'체육관','ru':'Зал'},
  'tabHome': {'es':'Inicio','en':'Home','fr':'Accueil','de':'Start','pt':'Início','ja':'ホーム','ko':'홈','ru':'Главная'},
  'tabProfile': {'es':'Perfil','en':'Profile','fr':'Profil','de':'Profil','pt':'Perfil','ja':'プロフィール','ko':'프로필','ru':'Профиль'},
  'tabRanking': {'es':'Ranking','en':'Ranking','fr':'Classement','de':'Rangliste','pt':'Ranking','ja':'ランキング','ko':'랭킹','ru':'Рейтинг'},
  'tabSocial': {'es':'Social','en':'Social','fr':'Réseaux','de':'Sozial','pt':'Social','ja':'SNS','ko':'소셜','ru':'Соцсети'},
  'privacyBody': {'es':'Datos que se guardan: no hay cuenta ni registro. La partida se guarda solo en tu dispositivo y no se envía a ningún servidor nuestro.\n\nAnuncios: Google AdMob y las redes que anuncian a través de él (AppLovin, Unity Ads y Pangle) pueden usar el identificador de publicidad y datos técnicos (modelo, idioma, dirección IP, país aproximado). En la UE y Reino Unido se pide consentimiento al iniciar, y puede cambiarse en Ajustes.\n\nCompras: las cobra la tienda de tu móvil: los datos de pago no pasan por la app. Solo se guarda en el dispositivo qué has comprado.\n\nRegistro de errores: se queda en tu dispositivo y solo tú puedes verlo, en Ajustes.\n\nMenores: el juego no está dirigido a menores de 13 años.\n\nBorrar datos: Ajustes, Borrar partida, o desinstala la app. El identificador de publicidad se restablece en los ajustes del dispositivo.','en':'Data stored: there is no account or sign-up. Your game is stored only on your device and is not sent to any server of ours.\n\nAds: Google AdMob and the networks that advertise through it (AppLovin, Unity Ads and Pangle) may use the advertising ID and technical data (model, language, IP address, approximate country). In the EU and UK consent is requested at launch and can be changed in Settings.\n\nPurchases: they are charged by your phone\'s store: payment details never go through the app. Only what you have bought is stored on the device.\n\nError log: stays on your device and only you can see it, in Settings.\n\nChildren: the game is not directed at children under 13.\n\nDeleting data: Settings, Delete game, or uninstall the app. Reset the advertising ID in your device settings.','pt':'Dados guardados: não há conta nem registro. O jogo fica salvo apenas no seu dispositivo e não é enviado a nenhum servidor nosso.\n\nAnúncios: o Google AdMob e as redes que anunciam por meio dele (AppLovin, Unity Ads e Pangle) podem usar o identificador de publicidade e dados técnicos (modelo, idioma, endereço IP, país aproximado). Na UE e no Reino Unido o consentimento é pedido ao iniciar e pode ser alterado em Ajustes.\n\nCompras: são cobradas pela loja do seu celular: os dados de pagamento não passam pelo app. Só fica salvo no dispositivo o que você comprou.\n\nRegistro de erros: fica no seu dispositivo e só você pode vê-lo, em Ajustes.\n\nCrianças: o jogo não se destina a menores de 13 anos.\n\nApagar dados: Ajustes, Apagar jogo, ou desinstale o app. O identificador de publicidade é redefinido nas configurações do dispositivo.'},
  'termsBody': {'es':'BeStar MMA es un juego de simulación para entretenimiento. Los peleadores, promotoras y resultados son ficticios: cualquier parecido con la realidad es casual.\n\nEl juego se ofrece tal cual, sin garantías. Tu progreso se guarda en tu dispositivo: si desinstalas la app o borras sus datos, se pierde.\n\nEl juego incluye anuncios de terceros, sujetos a sus propias condiciones, y compras opcionales que cobra la tienda de tu móvil según las suyas. Lo permanente se recupera con "Restaurar compras"; lo de usar se guarda en el móvil y se pierde si borras los datos de la app.','en':'BeStar MMA is a simulation game for entertainment. Fighters, promotions and results are fictional: any resemblance to reality is coincidental.\n\nThe game is provided as is, without warranty. Your progress is stored on your device: if you uninstall the app or clear its data, it is lost.\n\nThe game includes third-party ads, subject to their own terms, and optional purchases charged by your phone store under its terms. Permanent purchases come back with "Restore purchases"; single-use items stay on the phone and are lost if you clear the app data.','pt':'BeStar MMA é um jogo de simulação para entretenimento. Lutadores, promotoras e resultados são fictícios: qualquer semelhança com a realidade é coincidência.\n\nO jogo é oferecido como está, sem garantias. Seu progresso fica salvo no seu dispositivo: se você desinstalar o app ou apagar os dados, ele se perde.\n\nO jogo inclui anúncios de terceiros, sujeitos às próprias condições, e compras opcionais cobradas pela loja do seu celular conforme os termos dela. O permanente volta com "Restaurar compras"; os itens de uso ficam no celular e se perdem se você apagar os dados do app.'},
  'terms': {'es':'Términos de Uso','en':'Terms of Use','fr':'Conditions d\'utilisation','de':'Nutzungsbedingungen','pt':'Termos de Uso','ja':'利用規約','ko':'이용약관','ru':'Условия использования'},
  'version': {'es':'Versión','en':'Version','fr':'Version','de':'Version','pt':'Versão','ja':'バージョン','ko':'버전','ru':'Версия'},
  'vibration': {'es':'Vibración','en':'Vibration','fr':'Vibration','de':'Vibration','pt':'Vibração','ja':'バイブレーション','ko':'진동','ru':'Вибрация'},
  'vibrationDesc': {'es':'Vibra al ganar peleas y eventos importantes.','en':'Vibrates on wins and important events.','fr':'Vibre lors des victoires et événements importants.','de':'Vibriert bei Siegen und wichtigen Ereignissen.','pt':'Vibra em vitórias e eventos importantes.','ja':'勝利や重要なイベント時に振動します。','ko':'승리 및 중요 이벤트 시 진동합니다.','ru':'Вибрирует при победах и важных событиях.'},
  'weighAggr': {'es':'CORTE AGRESIVO','en':'AGGRESSIVE CUT','fr':'COUPURE AGRESSIVE','de':'AGGRESSIV SCHNEIDEN','pt':'CORTE AGRESSIVO','ja':'激しいカット','ko':'강한 컷','ru':'АГРЕССИВНЫЙ СРЕЗ'},
  'weighCut': {'es':'CORTE NORMAL','en':'NORMAL CUT','fr':'COUPURE NORMALE','de':'NORMALES SCHNEIDEN','pt':'CORTE NORMAL','ja':'通常カット','ko':'일반 컷','ru':'ОБЫЧНЫЙ СРЕЗ'},
  'weighFail': {'es':'FALLAR PESO','en':'MISS WEIGHT','fr':'RATER LE POIDS','de':'GEWICHT VERFEHLEN','pt':'FALHAR PESO','ja':'計量失敗','ko':'체중 미달','ru':'НЕ СГОНЯТЬ ВЕС'},
  'weighIn': {'es':'IR AL PESAJE OFICIAL','en':'OFFICIAL WEIGH-IN','fr':'PESÉE OFFICIELLE','de':'OFFIZIELLES WIEGEN','pt':'PESAGEM OFICIAL','ja':'計量','ko':'공식 계체','ru':'ОФИЦИАЛЬНОЕ ВЗВЕШИВАНИЕ'},
  'weightClass': {'es':'CATEGORÍA DE PESO','en':'WEIGHT CLASS','fr':'CATÉGORIE DE POIDS','de':'GEWICHTSKLASSE','pt':'CATEGORIA DE PESO','ja':'体重区分','ko':'체급','ru':'ВЕСОВАЯ КАТЕГОРИЯ'},
  'commandCenter': {'es':'CENTRO DE MANDO','en':'COMMAND CENTER','fr':'CENTRE DE COMMANDE','de':'KOMMANDOZENTRALE','pt':'CENTRO DE COMANDO','ja':'コマンドセンター','ko':'커맨드 센터','ru':'ЦЕНТР УПРАВЛЕНИЯ'},
  'careerMode': {'es':'MODO CARRERA','en':'CAREER MODE','fr':'MODE CARRIÈRE','de':'KARRIEREMODUS','pt':'MODO CARREIRA','ja':'キャリアモード','ko':'커리어 모드','ru':'РЕЖИМ КАРЬЕРЫ'},
  'backToMenu': {'es':'VOLVER AL MENÚ','en':'BACK TO MENU','fr':'RETOUR AU MENU','de':'ZURÜCK ZUM MENÜ','pt':'VOLTAR AO MENU','ja':'メニューに戻る','ko':'메뉴로 돌아가기','ru':'В МЕНЮ'},
  'continueToGame': {'es':'CONTINUAR AL JUEGO','en':'CONTINUE TO GAME','fr':'CONTINUER','de':'WEITER ZUM SPIEL','pt':'CONTINUAR PARA O JOGO','ja':'ゲームへ進む','ko':'게임으로','ru':'ПРОДОЛЖИТЬ'},
  'savedGame': {'es':'PARTIDA GUARDADA','en':'SAVED GAME','fr':'PARTIE SAUVEGARDÉE','de':'SPIELSTAND','pt':'JOGO SALVO','ja':'セーブデータ','ko':'저장된 게임','ru':'СОХРАНЁННАЯ ИГРА'},
  'deleteSaveQ': {'es':'¿Borrar partida?','en':'Delete save?','fr':'Supprimer la partie ?','de':'Spielstand löschen?','pt':'Apagar jogo?','ja':'セーブを削除しますか？','ko':'저장 데이터를 삭제할까요?','ru':'Удалить сохранение?'},
  'deleteSaveWarn': {'es':'Se eliminarán todos los datos guardados. Esta acción no se puede deshacer.','en':'All saved data will be erased. This cannot be undone.','fr':'Toutes les données seront effacées. Action irréversible.','de':'Alle Daten werden gelöscht. Nicht rückgängig zu machen.','pt':'Todos os dados serão apagados. Não pode ser desfeito.','ja':'すべてのデータが消えます。取り消せません。','ko':'모든 저장 데이터가 지워집니다. 되돌릴 수 없습니다.','ru':'Все данные будут удалены. Отменить нельзя.'},
  'newCareer': {'es':'EMPEZAR UNA CARRERA NUEVA','en':'START A NEW CAREER','fr':'NOUVELLE CARRIÈRE','de':'NEUE KARRIERE STARTEN','pt':'COMEÇAR NOVA CARREIRA','ja':'新しいキャリアを始める','ko':'새 커리어 시작','ru':'НАЧАТЬ НОВУЮ КАРЬЕРУ'},
  'loadError': {'es':'Error al cargar la partida.','en':'Could not load the save.','fr':'Impossible de charger la partie.','de':'Spielstand konnte nicht geladen werden.','pt':'Não foi possível carregar o jogo.','ja':'セーブを読み込めませんでした。','ko':'저장 데이터를 불러오지 못했습니다.','ru':'Не удалось загрузить сохранение.'},
  'cancel2': {'es':'Cancelar','en':'Cancel','fr':'Annuler','de':'Abbrechen','pt':'Cancelar','ja':'キャンセル','ko':'취소','ru':'Отмена'},
  'save2': {'es':'Guardar','en':'Save','fr':'Enregistrer','de':'Speichern','pt':'Guardar','ja':'保存','ko':'저장','ru':'Сохранить'},
  'restore': {'es':'Restaurar','en':'Restore','fr':'Restaurer','de':'Wiederherstellen','pt':'Restaurar','ja':'元に戻す','ko':'복원','ru':'Восстановить'},
  'restoreAll': {'es':'Restaurar todo','en':'Restore all','fr':'Tout restaurer','de':'Alles zurücksetzen','pt':'Restaurar tudo','ja':'すべて元に戻す','ko':'전체 복원','ru':'Восстановить всё'},
  'notNow': {'es':'Ahora no','en':'Not now','fr':'Pas maintenant','de':'Jetzt nicht','pt':'Agora não','ja':'あとで','ko':'나중에','ru':'Не сейчас'},
  'hire': {'es':'Contratar','en':'Hire','fr':'Engager','de':'Anheuern','pt':'Contratar','ja':'雇う','ko':'고용','ru':'Нанять'},
  'sign': {'es':'Firmar','en':'Sign','fr':'Signer','de':'Unterschreiben','pt':'Assinar','ja':'契約','ko':'계약','ru':'Подписать'},
  'reject': {'es':'Rechazar','en':'Decline','fr':'Refuser','de':'Ablehnen','pt':'Recusar','ja':'断る','ko':'거절','ru':'Отклонить'},
  'renew': {'es':'Renovar','en':'Renew','fr':'Renouveler','de':'Verlängern','pt':'Renovar','ja':'更新','ko':'갱신','ru':'Продлить'},
  'terminate': {'es':'Rescindir','en':'Terminate','fr':'Résilier','de':'Kündigen','pt':'Rescindir','ja':'解除','ko':'해지','ru':'Расторгнуть'},
  'dontRenew': {'es':'NO RENOVAR','en':'DO NOT RENEW','fr':'NE PAS RENOUVELER','de':'NICHT VERLÄNGERN','pt':'NÃO RENOVAR','ja':'更新しない','ko':'갱신 안 함','ru':'НЕ ПРОДЛЕВАТЬ'},
  'install': {'es':'Instalar','en':'Install','fr':'Installer','de':'Installieren','pt':'Instalar','ja':'設置','ko':'설치','ru':'Установить'},
  'invest': {'es':'Invertir','en':'Invest','fr':'Investir','de':'Investieren','pt':'Investir','ja':'投資','ko':'투자','ru':'Инвестировать'},
  'settings2': {'es':'Ajustes','en':'Settings','fr':'Paramètres','de':'Einstellungen','pt':'Configurações','ja':'設定','ko':'설정','ru':'Настройки'},
  'gameGuide': {'es':'Guía del juego','en':'Game guide','fr':'Guide du jeu','de':'Spielanleitung','pt':'Guia do jogo','ja':'ゲームガイド','ko':'게임 가이드','ru':'Руководство'},
  'gameGuideUp': {'es':'GUÍA DEL JUEGO','en':'GAME GUIDE','fr':'GUIDE DU JEU','de':'SPIELANLEITUNG','pt':'GUIA DO JOGO','ja':'ゲームガイド','ko':'게임 가이드','ru':'РУКОВОДСТВО'},
  'tapContinue': {'es':'toca para continuar','en':'tap to continue','fr':'touchez pour continuer','de':'tippen zum Fortfahren','pt':'toque para continuar','ja':'タップして続行','ko':'탭하여 계속','ru':'нажмите, чтобы продолжить'},
  'prev': {'es':'← ANTERIOR','en':'← BACK','fr':'← PRÉCÉDENT','de':'← ZURÜCK','pt':'← ANTERIOR','ja':'← 戻る','ko':'← 이전','ru':'← НАЗАД'},
  'rest2Days': {'es':'DESCANSAR 2 DÍAS','en':'REST 2 DAYS','fr':'REPOS 2 JOURS','de':'2 TAGE AUSRUHEN','pt':'DESCANSAR 2 DIAS','ja':'2日休む','ko':'2일 휴식','ru':'ОТДЫХ 2 ДНЯ'},
  'rest2DaysFat': {'es':'Descansar 2 días — Fatiga recuperada','en':'Rest 2 days — fatigue recovered','fr':'Repos 2 jours — fatigue récupérée','de':'2 Tage ausruhen — Ermüdung weg','pt':'Descansar 2 dias — fadiga recuperada','ja':'2日休む — 疲労回復','ko':'2일 휴식 — 피로 회복','ru':'Отдых 2 дня — усталость снята'},
  'rest2DaysCamp': {'es':'Descansar 2 días (Camp) — Recuperarse','en':'Rest 2 days (camp) — recover','fr':'Repos 2 jours (camp) — récupérer','de':'2 Tage ausruhen (Camp) — erholen','pt':'Descansar 2 dias (camp) — recuperar','ja':'2日休む（キャンプ）— 回復','ko':'2일 휴식 (캠프) — 회복','ru':'Отдых 2 дня (лагерь) — восстановление'},
  'skipToFight': {'es':'Saltar al día de la pelea','en':'Skip to fight day','fr':'Aller au jour du combat','de':'Zum Kampftag springen','pt':'Pular para o dia da luta','ja':'試合当日まで進む','ko':'경기 당일까지 건너뛰기','ru':'Перейти ко дню боя'},
  'campActive': {'es':'TRAINING CAMP ACTIVO','en':'TRAINING CAMP ACTIVE','fr':'CAMP D\'ENTRAÎNEMENT ACTIF','de':'TRAININGSLAGER AKTIV','pt':'TRAINING CAMP ATIVO','ja':'トレーニングキャンプ中','ko':'트레이닝 캠프 진행 중','ru':'ЛАГЕРЬ АКТИВЕН'},
  'fightDay': {'es':'DÍA DE PELEA','en':'FIGHT DAY','fr':'JOUR DU COMBAT','de':'KAMPFTAG','pt':'DIA DA LUTA','ja':'試合当日','ko':'경기 당일','ru':'ДЕНЬ БОЯ'},
  'combatDay': {'es':'DÍA DE COMBATE','en':'FIGHT DAY','fr':'JOUR DU COMBAT','de':'KAMPFTAG','pt':'DIA DE COMBATE','ja':'試合当日','ko':'경기 당일','ru':'ДЕНЬ БОЯ'},
  'waitingCall': {'es':'Entrenando duro. Esperando la llamada de los promotores...','en':'Training hard. Waiting on the promoters\' call...','fr':'À l\'entraînement. En attente des promoteurs...','de':'Hartes Training. Warten auf die Promoter...','pt':'Treinando forte. Esperando a ligação dos promotores...','ja':'猛練習中。プロモーターからの連絡待ち…','ko':'열심히 훈련 중. 프로모터의 연락을 기다리는 중…','ru':'Тяжёлые тренировки. Ждём звонка промоутеров…'},
  'medicalLeave': {'es':'BAJA MÉDICA OBLIGATORIA','en':'MANDATORY MEDICAL LEAVE','fr':'ARRÊT MÉDICAL OBLIGATOIRE','de':'ÄRZTLICHE ZWANGSPAUSE','pt':'LICENÇA MÉDICA OBRIGATÓRIA','ja':'医療停止処分','ko':'의무 의료 정지','ru':'ОБЯЗАТЕЛЬНЫЙ МЕДОТВОД'},
  'mainAttributes': {'es':'ATRIBUTOS PRINCIPALES','en':'MAIN ATTRIBUTES','fr':'ATTRIBUTS PRINCIPAUX','de':'HAUPTATTRIBUTE','pt':'ATRIBUTOS PRINCIPAIS','ja':'主要能力','ko':'주요 능력치','ru':'ОСНОВНЫЕ ХАРАКТЕРИСТИКИ'},
  'combatSkills': {'es':'HABILIDADES DE COMBATE','en':'COMBAT SKILLS','fr':'COMPÉTENCES DE COMBAT','de':'KAMPFFÄHIGKEITEN','pt':'HABILIDADES DE COMBATE','ja':'戦闘スキル','ko':'전투 기술','ru':'БОЕВЫЕ НАВЫКИ'},
  'legacyRecord': {'es':'LEGADO & RÉCORD','en':'LEGACY & RECORD','fr':'HÉRITAGE & BILAN','de':'VERMÄCHTNIS & BILANZ','pt':'LEGADO & CARTEL','ja':'レガシー＆戦績','ko':'유산 & 전적','ru':'НАСЛЕДИЕ И РЕКОРД'},
  'proRecord': {'es':'RÉCORD PROFESIONAL','en':'PRO RECORD','fr':'BILAN PRO','de':'PROFI-BILANZ','pt':'CARTEL PROFISSIONAL','ja':'プロ戦績','ko':'프로 전적','ru':'ПРОФЕССИОНАЛЬНЫЙ РЕКОРД'},
  'trainingSelect': {'es':'SELECCION DE ENTRENAMIENTO','en':'TRAINING SELECTION','fr':'CHOIX D\'ENTRAÎNEMENT','de':'TRAININGSAUSWAHL','pt':'SELEÇÃO DE TREINO','ja':'トレーニング選択','ko':'훈련 선택','ru':'ВЫБОР ТРЕНИРОВКИ'},
  'cornerTeam': {'es':'EQUIPO DE ESQUINA','en':'CORNER TEAM','fr':'ÉQUIPE DE COIN','de':'ECKEN-TEAM','pt':'EQUIPE DE CANTO','ja':'セコンド陣','ko':'코너 팀','ru':'КОМАНДА В УГЛУ'},
  'lifestyle': {'es':'ESTILO DE VIDA','en':'LIFESTYLE','fr':'MODE DE VIE','de':'LEBENSSTIL','pt':'ESTILO DE VIDA','ja':'ライフスタイル','ko':'생활 방식','ru':'ОБРАЗ ЖИЗНИ'},
  'dietPlan': {'es':'PLAN DE DIETA','en':'DIET PLAN','fr':'PLAN ALIMENTAIRE','de':'ERNÄHRUNGSPLAN','pt':'PLANO DE DIETA','ja':'食事プラン','ko':'식단 계획','ru':'ПЛАН ПИТАНИЯ'},
  'promoterSat': {'es':'SATISFACCIÓN DE LA PROMOTORA','en':'PROMOTER SATISFACTION','fr':'SATISFACTION DU PROMOTEUR','de':'ZUFRIEDENHEIT DES PROMOTERS','pt':'SATISFAÇÃO DA PROMOTORA','ja':'プロモーターの満足度','ko':'프로모터 만족도','ru':'ДОВОЛЬСТВО ПРОМОУТЕРА'},
  'leagueContract': {'es':'CONTRATO CON PROMOTORA','en':'PROMOTION CONTRACT','fr':'CONTRAT AVEC LA LIGUE','de':'LIGA-VERTRAG','pt':'CONTRATO COM A PROMOTORA','ja':'団体との契約','ko':'단체 계약','ru':'КОНТРАКТ С ПРОМОУШЕНОМ'},
  'contractRenewal': {'es':'RENOVACIÓN DE CONTRATO','en':'CONTRACT RENEWAL','fr':'RENOUVELLEMENT DE CONTRAT','de':'VERTRAGSVERLÄNGERUNG','pt':'RENOVAÇÃO DE CONTRATO','ja':'契約更新','ko':'계약 갱신','ru':'ПРОДЛЕНИЕ КОНТРАКТА'},
  'renewalOffer': {'es':'OFERTA DE RENOVACION','en':'RENEWAL OFFER','fr':'OFFRE DE RENOUVELLEMENT','de':'VERLÄNGERUNGSANGEBOT','pt':'OFERTA DE RENOVAÇÃO','ja':'更新オファー','ko':'갱신 제안','ru':'ПРЕДЛОЖЕНИЕ О ПРОДЛЕНИИ'},
  'agentOffer': {'es':'OFERTA DE REPRESENTANTE','en':'MANAGER OFFER','fr':'OFFRE DE MANAGER','de':'MANAGER-ANGEBOT','pt':'OFERTA DE EMPRESÁRIO','ja':'マネージャーのオファー','ko':'매니저 제안','ru':'ПРЕДЛОЖЕНИЕ МЕНЕДЖЕРА'},
  'signProContract': {'es':'FIRMAR CONTRATO PROFESIONAL','en':'SIGN PRO CONTRACT','fr':'SIGNER LE CONTRAT PRO','de':'PROFIVERTRAG UNTERSCHREIBEN','pt':'ASSINAR CONTRATO PROFISSIONAL','ja':'プロ契約にサイン','ko':'프로 계약 체결','ru':'ПОДПИСАТЬ ПРОФКОНТРАКТ'},
  'extraIncome': {'es':'INGRESOS EXTRA','en':'EXTRA INCOME','fr':'REVENUS SUPPLÉMENTAIRES','de':'ZUSATZEINKOMMEN','pt':'RENDA EXTRA','ja':'追加収入','ko':'추가 수입','ru':'ДОПОЛНИТЕЛЬНЫЙ ДОХОД'},
  'investSurgery': {'es':'INVERSIONES Y CIRUGÍAS','en':'INVESTMENTS & SURGERY','fr':'INVESTISSEMENTS ET CHIRURGIE','de':'INVESTITIONEN & OPERATIONEN','pt':'INVESTIMENTOS E CIRURGIAS','ja':'投資と手術','ko':'투자 및 수술','ru':'ИНВЕСТИЦИИ И ОПЕРАЦИИ'},
  'personalBrand': {'es':'MARCA PERSONAL','en':'PERSONAL BRAND','fr':'MARQUE PERSONNELLE','de':'EIGENMARKE','pt':'MARCA PESSOAL','ja':'パーソナルブランド','ko':'퍼스널 브랜드','ru':'ЛИЧНЫЙ БРЕНД'},
  'mmaAcademy': {'es':'ACADEMIA MMA','en':'MMA ACADEMY','fr':'ACADÉMIE MMA','de':'MMA-AKADEMIE','pt':'ACADEMIA DE MMA','ja':'MMAアカデミー','ko':'MMA 아카데미','ru':'ММА-АКАДЕМИЯ'},
  'myOwnGym': {'es':'MI PROPIO GIMNASIO','en':'MY OWN GYM','fr':'MA PROPRE SALLE','de':'MEIN EIGENES GYM','pt':'MEU PRÓPRIO GINÁSIO','ja':'自分のジム','ko':'내 체육관','ru':'МОЙ СОБСТВЕННЫЙ ЗАЛ'},
  'buildGym': {'es':'CONSTRUIR GYM','en':'BUILD GYM','fr':'CONSTRUIRE LA SALLE','de':'GYM BAUEN','pt':'CONSTRUIR GINÁSIO','ja':'ジムを建てる','ko':'체육관 짓기','ru':'ПОСТРОИТЬ ЗАЛ'},
  'buildMyGym': {'es':'CONSTRUIR MI GYM','en':'BUILD MY GYM','fr':'CONSTRUIRE MA SALLE','de':'MEIN GYM BAUEN','pt':'CONSTRUIR MEU GINÁSIO','ja':'自分のジムを建てる','ko':'내 체육관 짓기','ru':'ПОСТРОИТЬ МОЙ ЗАЛ'},
  'hireCoach': {'es':'CONTRATAR ENTRENADOR','en':'HIRE COACH','fr':'ENGAGER UN COACH','de':'TRAINER ANHEUERN','pt':'CONTRATAR TREINADOR','ja':'コーチを雇う','ko':'코치 고용','ru':'НАНЯТЬ ТРЕНЕРА'},
  'installGear': {'es':'INSTALAR EQUIPAMIENTO','en':'INSTALL EQUIPMENT','fr':'INSTALLER DU MATÉRIEL','de':'AUSRÜSTUNG EINBAUEN','pt':'INSTALAR EQUIPAMENTO','ja':'設備を導入','ko':'장비 설치','ru':'УСТАНОВИТЬ ОБОРУДОВАНИЕ'},
  'gymNameLabel': {'es':'Nombre del gym','en':'Gym name','fr':'Nom de la salle','de':'Gym-Name','pt':'Nome do ginásio','ja':'ジム名','ko':'체육관 이름','ru':'Название зала'},
  'gymNameAsk': {'es':'Dale un nombre a tu gimnasio:','en':'Name your gym:','fr':'Donnez un nom à votre salle :','de':'Gib deinem Gym einen Namen:','pt':'Dê um nome ao seu ginásio:','ja':'ジムに名前をつけよう：','ko':'체육관 이름을 지어주세요:','ru':'Назовите свой зал:'},
  'newInvestment': {'es':'Nueva inversión:','en':'New investment:','fr':'Nouvel investissement :','de':'Neue Investition:','pt':'Novo investimento:','ja':'新しい投資：','ko':'새 투자:','ru':'Новая инвестиция:'},
  'inviteSparring': {'es':'Invitar sparring partner:','en':'Invite a sparring partner:','fr':'Inviter un partenaire :','de':'Sparringspartner einladen:','pt':'Convidar parceiro de treino:','ja':'スパーリング相手を招く：','ko':'스파링 파트너 초대:','ru':'Пригласить спарринг-партнёра:'},
  'mainEvent': {'es':'MAIN EVENT','en':'MAIN EVENT','fr':'COMBAT PRINCIPAL','de':'HAUPTKAMPF','pt':'LUTA PRINCIPAL','ja':'メインイベント','ko':'메인 이벤트','ru':'ГЛАВНЫЙ БОЙ'},
  'nextMainEvent': {'es':'PRÓXIMO COMBATE ESTELAR','en':'NEXT MAIN EVENT','fr':'PROCHAIN COMBAT VEDETTE','de':'NÄCHSTER HAUPTKAMPF','pt':'PRÓXIMA LUTA PRINCIPAL','ja':'次のメインイベント','ko':'다음 메인 이벤트','ru':'СЛЕДУЮЩИЙ ГЛАВНЫЙ БОЙ'},
  'officialResult': {'es':'RESULTADO OFICIAL','en':'OFFICIAL RESULT','fr':'RÉSULTAT OFFICIEL','de':'OFFIZIELLES ERGEBNIS','pt':'RESULTADO OFICIAL','ja':'公式結果','ko':'공식 결과','ru':'ОФИЦИАЛЬНЫЙ РЕЗУЛЬТАТ'},
  'judgeCards': {'es':'TARJETAS OFICIALES DE LOS JUECES','en':'OFFICIAL JUDGES\' SCORECARDS','fr':'CARTONS OFFICIELS DES JUGES','de':'OFFIZIELLE PUNKTZETTEL','pt':'SÚMULAS OFICIAIS DOS JURADOS','ja':'公式ジャッジスコア','ko':'공식 심판 채점표','ru':'ОФИЦИАЛЬНЫЕ ЗАПИСКИ СУДЕЙ'},
  'roundByRound': {'es':'Asalto a asalto','en':'ROUND BY ROUND','fr':'ROUND PAR ROUND','de':'RUNDE FÜR RUNDE','pt':'ROUND A ROUND','ja':'ラウンドごと','ko':'라운드별','ru':'ПО РАУНДАМ'},
  'viewCards': {'es':'VER TARJETAS  →','en':'VIEW SCORECARDS  →','fr':'VOIR LES CARTONS  →','de':'PUNKTZETTEL ANSEHEN  →','pt':'VER SÚMULAS  →','ja':'スコアを見る  →','ko':'채점표 보기  →','ru':'СМОТРЕТЬ ЗАПИСКИ  →'},
  'tactic': {'es':'TÁCTICA','en':'TACTIC','fr':'TACTIQUE','de':'TAKTIK','pt':'TÁTICA','ja':'戦術','ko':'전술','ru':'ТАКТИКА'},
  'strategyDetails': {'es':'ESTRATEGIA & DETALLES','en':'STRATEGY & DETAILS','fr':'STRATÉGIE ET DÉTAILS','de':'STRATEGIE & DETAILS','pt':'ESTRATÉGIA E DETALHES','ja':'戦略と詳細','ko':'전략 & 세부사항','ru':'СТРАТЕГИЯ И ДЕТАЛИ'},
  'subAttempt': {'es':'INTENTO DE SUMISIÓN','en':'SUBMISSION ATTEMPT','fr':'TENTATIVE DE SOUMISSION','de':'AUFGABEGRIFF-VERSUCH','pt':'TENTATIVA DE FINALIZAÇÃO','ja':'サブミッション狙い','ko':'서브미션 시도','ru':'ПОПЫТКА САБМИШНА'},
  'openCut': {'es':'CORTE ABIERTO','en':'OPEN CUT','fr':'COUPURE OUVERTE','de':'OFFENE PLATZWUNDE','pt':'CORTE ABERTO','ja':'出血','ko':'열상','ru':'РАССЕЧЕНИЕ'},
  'caidoEncima': {'es':'SE LE ECHA ENCIMA A REMATAR','en':'HE JUMPS ON HIM TO FINISH','pt':'ELE PARTE PARA CIMA PARA LIQUIDAR'},
  'caidoEnPie': {'es':'SE VUELVE A PONER EN PIE','en':'HE GETS BACK TO HIS FEET','pt':'ELE VOLTA A FICAR DE PÉ'},
  'caidoCampana': {'es':'LE SALVA LA CAMPANA','en':'SAVED BY THE BELL','pt':'SALVO PELO GONGO'},
  'refCounts': {'es':'EL ÁRBITRO INICIA EL CONTEO','en':'THE REF STARTS THE COUNT','fr':'L\'ARBITRE COMMENCE LE COMPTE','de':'DER RINGRICHTER ZÄHLT AN','pt':'O ÁRBITRO COMEÇA A CONTAGEM','ja':'レフェリーがカウントを開始','ko':'심판이 카운트를 시작한다','ru':'РЕФЕРИ НАЧИНАЕТ ОТСЧЁТ'},
  'clockRunning': {'es':'EL RELOJ CORRE','en':'THE CLOCK IS RUNNING','fr':'LE CHRONO TOURNE','de':'DIE UHR LÄUFT','pt':'O RELÓGIO CORRE','ja':'時計が進む','ko':'시간이 흐른다','ru':'ВРЕМЯ ИДЁТ'},
  'inDanger': {'es':'¡ EN PELIGRO !','en':'DANGER!','fr':'EN DANGER !','de':'IN GEFAHR!','pt':'EM PERIGO!','ja':'危険！','ko':'위험!','ru':'ОПАСНОСТЬ!'},
  'thatsYou': {'es':'¡ESO ERES TÚ!','en':'THAT\'S YOU!','fr':'C\'EST VOUS !','de':'DAS BIST DU!','pt':'ESSE É VOCÊ!','ja':'これがあなた！','ko':'당신입니다!','ru':'ЭТО ВЫ!'},
  'reigningChamp': {'es':'CAMPEÓN VIGENTE','en':'REIGNING CHAMPION','fr':'CHAMPION EN TITRE','de':'AMTIERENDER CHAMPION','pt':'CAMPEÃO ATUAL','ja':'現王者','ko':'현 챔피언','ru':'ДЕЙСТВУЮЩИЙ ЧЕМПИОН'},
  'latest': {'es':'ÚLTIMA','en':'LATEST','fr':'DERNIER','de':'LETZTER','pt':'ÚLTIMA','ja':'最新','ko':'최근','ru':'ПОСЛЕДНИЙ'},
  'viewRival': {'es':'VER FICHA DEL RIVAL','en':'VIEW OPPONENT','fr':'VOIR L\'ADVERSAIRE','de':'GEGNER ANSEHEN','pt':'VER ADVERSÁRIO','ja':'対戦相手を見る','ko':'상대 보기','ru':'СМОТРЕТЬ СОПЕРНИКА'},
  'viewRivalFull': {'es':'VER FICHA COMPLETA DEL RIVAL','en':'VIEW FULL OPPONENT PROFILE','fr':'FICHE COMPLÈTE DE L\'ADVERSAIRE','de':'VOLLES GEGNERPROFIL','pt':'PERFIL COMPLETO DO ADVERSÁRIO','ja':'対戦相手の詳細','ko':'상대 상세 정보','ru':'ПОЛНЫЙ ПРОФИЛЬ СОПЕРНИКА'},
  'kotsTournament': {'es':'K.O.T.S. — TORNEO UNDERGROUND','en':'K.O.T.S. — UNDERGROUND TOURNAMENT','fr':'K.O.T.S. — TOURNOI CLANDESTIN','de':'K.O.T.S. — UNTERGRUND-TURNIER','pt':'K.O.T.S. — TORNEIO CLANDESTINO','ja':'K.O.T.S. — 地下トーナメント','ko':'K.O.T.S. — 언더그라운드 토너먼트','ru':'K.O.T.S. — ПОДПОЛЬНЫЙ ТУРНИР'},
  'officialScale': {'es':'BÁSCULA OFICIAL — CORTE DE PESO','en':'OFFICIAL SCALE — WEIGHT CUT','fr':'PESÉE OFFICIELLE — PERTE DE POIDS','de':'OFFIZIELLE WAAGE — GEWICHTMACHEN','pt':'BALANÇA OFICIAL — CORTE DE PESO','ja':'公式計量 — 減量','ko':'공식 계체 — 감량','ru':'ОФИЦИАЛЬНЫЕ ВЕСЫ — СГОНКА'},
  'cutNormalDesc': {'es':'Llegas entero. Sin ventaja y sin coste','en':'You arrive intact. No edge, no cost','fr':'Vous arrivez entier. Ni avantage ni coût','de':'Du kommst heil an. Kein Vorteil, keine Kosten','pt':'Você chega inteiro. Sem vantagem nem custo','ja':'万全で臨む。有利も代償もなし','ko':'온전하게 도착. 이점도 대가도 없음','ru':'Приходишь целым. Ни плюсов, ни минусов'},
  'cutHardDesc': {'es':'+6 potencia y +5 golpeo, −18 cardio y −10 barbilla. Solo para este combate','en':'+6 power and +5 striking, −18 cardio and −10 chin. This fight only','fr':'+6 puissance et +5 frappe, −18 cardio et −10 menton. Ce combat seulement','de':'+6 Kraft und +5 Schlag, −18 Ausdauer und −10 Kinn. Nur dieser Kampf','pt':'+6 potência e +5 golpe, −18 cardio e −10 queixo. Só nesta luta','ja':'パワー+6・打撃+5、スタミナ−18・打たれ強さ−10。この試合のみ','ko':'파워 +6, 타격 +5, 체력 −18, 맷집 −10. 이 경기 한정','ru':'+6 к силе и +5 к ударам, −18 к выносливости и −10 к челюсти. Только на этот бой'},
  'noCutDesc': {'es':'+8 potencia y +6 golpeo, pero te quitan el 30% de la bolsa','en':'+8 power and +6 striking, but you lose 30% of the purse','fr':'+8 puissance et +6 frappe, mais −30% de la bourse','de':'+8 Kraft und +5 Schlag, aber 30% weniger Börse','pt':'+8 potência e +6 golpe, mas perde 30% da bolsa','ja':'パワー+8・打撃+6。ただしファイトマネー30%減','ko':'파워 +8, 타격 +6. 대신 파이트머니 30% 삭감','ru':'+8 к силе и +6 к ударам, но −30% гонорара'},
  'noCutFail': {'es':'NO CORTAR — FALLAR PESO','en':'SKIP THE CUT — MISS WEIGHT','fr':'NE PAS COUPER — RATER LE POIDS','de':'NICHT ABKOCHEN — GEWICHT VERFEHLEN','pt':'NÃO CORTAR — NÃO BATER O PESO','ja':'減量しない — 計量失敗','ko':'감량 안 함 — 계체 실패','ru':'НЕ СГОНЯТЬ — НЕ УЛОЖИТЬСЯ'},
  'weighInOk': {'es':'Pesaje superado. Listo para pelear.','en':'Weight made. Ready to fight.','fr':'Poids validé. Prêt à combattre.','de':'Gewicht geschafft. Kampfbereit.','pt':'Peso batido. Pronto para lutar.','ja':'計量パス。試合準備完了。','ko':'계체 통과. 경기 준비 완료.','ru':'Вес сделан. К бою готов.'},
  'strikingLbl': {'es':'Striking (Golpeo)','en':'Striking','fr':'Frappe','de':'Schlagkraft','pt':'Trocação','ja':'打撃','ko':'타격','ru':'Ударная техника'},
  'grapplingLbl': {'es':'Grappling (Lucha)','en':'Grappling','fr':'Lutte','de':'Bodenkampf','pt':'Luta agarrada','ja':'組み技','ko':'그래플링','ru':'Борьба'},
  'subsLbl': {'es':'Submisiones (BJJ)','en':'Submissions (BJJ)','fr':'Soumissions (BJJ)','de':'Aufgabegriffe (BJJ)','pt':'Finalizações (BJJ)','ja':'サブミッション（BJJ）','ko':'서브미션 (BJJ)','ru':'Сабмишны (BJJ)'},
  'tdDefLbl': {'es':'Defensa de Derribo','en':'Takedown Defense','fr':'Défense au sol','de':'Takedown-Verteidigung','pt':'Defesa de queda','ja':'テイクダウン防御','ko':'테이크다운 방어','ru':'Защита от тейкдаунов'},
  'staminaLbl': {'es':'Estamina','en':'Stamina','fr':'Endurance','de':'Ausdauer','pt':'Estamina','ja':'スタミナ','ko':'스태미나','ru':'Выносливость'},
  'headLbl': {'es':'Cabeza','en':'Head','fr':'Tête','de':'Kopf','pt':'Cabeça','ja':'頭部','ko':'머리','ru':'Голова'},
  'bodyLbl': {'es':'Cuerpo','en':'Body','fr':'Corps','de':'Körper','pt':'Corpo','ja':'ボディ','ko':'몸통','ru':'Корпус'},
  'pressRating': {'es':'Rating de Prensa','en':'Press Rating','fr':'Note de la presse','de':'Presse-Wertung','pt':'Avaliação da imprensa','ja':'メディア評価','ko':'언론 평가','ru':'Рейтинг прессы'},
  'theyTalk': {'es':'HABLAN DE TI','en':'THEY\'RE TALKING','fr':'ON PARLE DE VOUS','de':'MAN REDET ÜBER DICH','pt':'ESTÃO FALANDO DE VOCÊ','ja':'話題になっている','ko':'당신 이야기 중','ru':'О ВАС ГОВОРЯТ'},
  'pastCareers': {'es':'TUS CARRERAS ANTERIORES','en':'YOUR PAST CAREERS','fr':'VOS CARRIÈRES PASSÉES','de':'DEINE FRÜHEREN KARRIEREN','pt':'SUAS CARREIRAS ANTERIORES','ja':'過去のキャリア','ko':'지난 커리어','ru':'ВАШИ ПРОШЛЫЕ КАРЬЕРЫ'},
  'careerEnd': {'es':'FIN DE LA CARRERA','en':'END OF CAREER','fr':'FIN DE CARRIÈRE','de':'KARRIEREENDE','pt':'FIM DA CARREIRA','ja':'キャリア終了','ko':'커리어 종료','ru':'КОНЕЦ КАРЬЕРЫ'},
  'hangGloves': {'es':'COLGAR LOS GUANTES','en':'HANG UP THE GLOVES','fr':'RACCROCHER LES GANTS','de':'DIE HANDSCHUHE AN DEN NAGEL','pt':'PENDURAR AS LUVAS','ja':'グローブを置く','ko':'글러브를 벗다','ru':'ПОВЕСИТЬ ПЕРЧАТКИ'},
  'noFeed': {'es':'Nada nuevo en el feed por ahora.','en':'Nothing new in the feed right now.','fr':'Rien de neuf pour l\'instant.','de':'Momentan nichts Neues.','pt':'Nada novo no feed por enquanto.','ja':'今は新着なし。','ko':'지금은 새 소식이 없습니다.','ru':'Пока ничего нового.'},
  'noFights': {'es':'Sin peleas registradas en tu palmarés.','en':'No fights on your record yet.','fr':'Aucun combat à votre palmarès.','de':'Noch keine Kämpfe in der Bilanz.','pt':'Nenhuma luta no seu cartel.','ja':'戦績はまだありません。','ko':'전적이 아직 없습니다.','ru':'В рекорде пока нет боёв.'},
  'noContract': {'es':'Sin contrato activo. Eres agente libre.','en':'No active contract. You\'re a free agent.','fr':'Aucun contrat. Vous êtes agent libre.','de':'Kein Vertrag. Du bist Free Agent.','pt':'Sem contrato. Você é agente livre.','ja':'契約なし。フリーエージェント。','ko':'계약 없음. 자유계약 신분.','ru':'Контракта нет. Вы свободный агент.'},
  'noManager': {'es':'Sin representante — gestionas tu carrera tú solo.','en':'No manager — you run your own career.','fr':'Sans manager — vous gérez seul.','de':'Kein Manager — du machst alles selbst.','pt':'Sem empresário — você cuida da carreira.','ja':'マネージャーなし — 自分で管理。','ko':'매니저 없음 — 직접 관리.','ru':'Без менеджера — вы сами по себе.'},
  'noCamp': {'es':'Sin pelea agendada. Acepta un combate para activar el Training Camp.','en':'No fight booked. Accept one to start the training camp.','fr':'Aucun combat prévu. Acceptez-en un pour lancer le camp.','de':'Kein Kampf angesetzt. Nimm einen an, um das Camp zu starten.','pt':'Nenhuma luta marcada. Aceite uma para iniciar o camp.','ja':'試合未定。受諾するとキャンプが始まる。','ko':'예정된 경기 없음. 수락하면 캠프가 시작됩니다.','ru':'Бой не назначен. Примите бой, чтобы начать лагерь.'},
  'noCoaches': {'es':'Sin entrenadores. Contrata coaches para mejorar tu rendimiento.','en':'No coaches. Hire some to improve.','fr':'Aucun coach. Engagez-en pour progresser.','de':'Keine Trainer. Heure welche an.','pt':'Sem treinadores. Contrate para melhorar.','ja':'コーチなし。雇って強化しよう。','ko':'코치 없음. 고용해 실력을 올리세요.','ru':'Нет тренеров. Наймите, чтобы расти.'},
  'noCoachesLevel': {'es':'No hay coaches disponibles para tu nivel.','en':'No coaches available at your level.','fr':'Aucun coach à votre niveau.','de':'Keine Trainer für dein Level.','pt':'Nenhum treinador para o seu nível.','ja':'あなたのレベルに合うコーチがいません。','ko':'당신 수준에 맞는 코치가 없습니다.','ru':'Нет тренеров вашего уровня.'},
  'noGear': {'es':'Sin instalaciones. Invierte en equipamiento.','en':'No facilities. Invest in equipment.','fr':'Aucun équipement. Investissez.','de':'Keine Anlagen. Investiere in Ausrüstung.','pt':'Sem instalações. Invista em equipamento.','ja':'設備なし。投資しよう。','ko':'시설 없음. 장비에 투자하세요.','ru':'Нет оборудования. Вложитесь.'},
  'allInstalled': {'es':'Todo instalado en esta categoría.','en':'Everything installed in this category.','fr':'Tout est installé dans cette catégorie.','de':'In dieser Kategorie ist alles installiert.','pt':'Tudo instalado nesta categoria.','ja':'このカテゴリは設置済み。','ko':'이 카테고리는 모두 설치됨.','ru':'В этой категории всё установлено.'},
  'noInvest': {'es':'Sin inversiones activas. Pon tu dinero a trabajar.','en':'No active investments. Put your money to work.','fr':'Aucun investissement. Faites fructifier hors de la cage.','de':'Keine Investitionen. Lass dein Geld außerhalb des Käfigs wachsen.','pt':'Sem investimentos. Ponha o seu dinheiro para render.','ja':'投資なし。ケージの外でも稼ごう。','ko':'투자 없음. 케이지 밖에서도 돈을 굴리세요.','ru':'Нет инвестиций. Приумножайте деньги вне клетки.'},
  'noAcademy': {'es':'Sin academia. Abre una para generar ingresos pasivos enseñando MMA.','en':'No academy. Open one for passive income teaching MMA.','fr':'Pas d\'académie. Ouvrez-en une pour des revenus passifs.','de':'Keine Akademie. Eröffne eine für passives Einkommen.','pt':'Sem academia. Abra uma para renda passiva.','ja':'道場なし。開けば不労収入に。','ko':'아카데미 없음. 열면 수동 수입이 생깁니다.','ru':'Нет академии. Откройте — будет пассивный доход.'},
  'gymClosed': {'es':'El gimnasio está cerrado hoy. Ve al tab de Inicio y ve al pesaje.','en':'The gym is closed today. Go to Home and head to the weigh-in.','fr':'La salle est fermée. Allez à l\'Accueil pour la pesée.','de':'Das Gym ist heute zu. Geh auf Start und zum Wiegen.','pt':'O ginásio está fechado hoje. Vá ao Início e à pesagem.','ja':'今日はジム休み。ホームから計量へ。','ko':'오늘 체육관 휴무. 홈에서 계체로 가세요.','ru':'Зал сегодня закрыт. Идите на Главную и на взвешивание.'},
  'goHomeRest': {'es':'Ve al tab de Inicio para descansar y avanzar el tiempo.','en':'Go to the Home tab to rest and advance time.','fr':'Allez à l\'Accueil pour vous reposer.','de':'Geh auf Start, um zu ruhen und Zeit zu überspringen.','pt':'Vá ao Início para descansar e avançar o tempo.','ja':'ホームで休んで時間を進めよう。','ko':'홈 탭에서 휴식하고 시간을 넘기세요.','ru':'Перейдите на Главную, чтобы отдохнуть.'},
  'criticalDebt': {'es':'DEUDA CRÍTICA','en':'CRITICAL DEBT','fr':'DETTE CRITIQUE','de':'KRITISCHE SCHULDEN','pt':'DÍVIDA CRÍTICA','ja':'深刻な負債','ko':'심각한 부채','ru':'КРИТИЧЕСКИЙ ДОЛГ'},
  'notEnoughEvenDiscount': {'es':'Dinero insuficiente incluso con descuento.','en':'Not enough money even with the discount.','fr':'Fonds insuffisants même avec la remise.','de':'Auch mit Rabatt zu wenig Geld.','pt':'Dinheiro insuficiente mesmo com desconto.','ja':'割引しても資金が足りません。','ko':'할인해도 자금이 부족합니다.','ru':'Даже со скидкой не хватает денег.'},
  'nameEditor': {'es':'EDITOR DE NOMBRES','en':'NAME EDITOR','fr':'ÉDITEUR DE NOMS','de':'NAMENS-EDITOR','pt':'EDITOR DE NOMES','ja':'名前エディタ','ko':'이름 편집기','ru':'РЕДАКТОР ИМЁН'},
  'renameLeaguesFighters': {'es':'Renombrar promotoras y peleadores','en':'Rename promotions and fighters','fr':'Renommer ligues et combattants','de':'Ligen und Kämpfer umbenennen','pt':'Renomear promoções e lutadores','ja':'団体と選手の名前を変える','ko':'단체와 선수 이름 바꾸기','ru':'Переименовать промоушены и бойцов'},
  'newName': {'es':'Nombre nuevo','en':'New name','fr':'Nouveau nom','de':'Neuer Name','pt':'Novo nome','ja':'新しい名前','ko':'새 이름','ru':'Новое имя'},
  'emptyToRestore': {'es':'Déjalo vacío para volver al nombre original.','en':'Leave empty to restore the original name.','fr':'Laissez vide pour revenir au nom d\'origine.','de':'Leer lassen, um den Originalnamen zu behalten.','pt':'Deixe vazio para voltar ao nome original.','ja':'空欄で元の名前に戻ります。','ko':'비워두면 원래 이름으로 돌아갑니다.','ru':'Оставьте пустым, чтобы вернуть исходное имя.'},
  'restoreAllQ': {'es':'¿Restaurar todos los nombres?','en':'Restore all names?','fr':'Restaurer tous les noms ?','de':'Alle Namen zurücksetzen?','pt':'Restaurar todos os nomes?','ja':'すべての名前を戻しますか？','ko':'모든 이름을 복원할까요?','ru':'Восстановить все имена?'},
  'expressRecovery': {'es':'Recuperación Express','en':'Express Recovery','fr':'Récupération express','de':'Express-Erholung','pt':'Recuperação expressa','ja':'特急リカバリー','ko':'급속 회복','ru':'Экспресс-восстановление'},
  'fastRecovery': {'es':'Recuperación acelerada','en':'Accelerated recovery','fr':'Récupération accélérée','de':'Beschleunigte Erholung','pt':'Recuperação acelerada','ja':'回復促進','ko':'회복 가속','ru':'Ускоренное восстановление'},
  'extraCoins': {'es':'Monedas extra','en':'Extra coins','fr':'Pièces bonus','de':'Extra-Münzen','pt':'Moedas extras','ja':'追加コイン','ko':'추가 코인','ru':'Дополнительные монеты'},
  'financialRescue': {'es':'Rescate financiero','en':'Financial bailout','fr':'Sauvetage financier','de':'Finanzielle Rettung','pt':'Resgate financeiro','ja':'資金救済','ko':'재정 구제','ru':'Финансовая помощь'},
  'gymDiscount20': {'es':'20% de descuento en tu gym','en':'20% off your gym fees','fr':'20% de remise sur la salle','de':'20% Rabatt aufs Gym','pt':'20% de desconto no ginásio','ja':'ジム料金20%オフ','ko':'체육관 20% 할인','ru':'Скидка 20% на зал'},
  'watchAd20': {'es':'Ver anuncio — 20% descuento','en':'Watch an ad — 20% off','fr':'Voir une pub — 20% de remise','de':'Werbung ansehen — 20% Rabatt','pt':'Ver anúncio — 20% de desconto','ja':'広告を見る — 20%オフ','ko':'광고 보기 — 20% 할인','ru':'Реклама — скидка 20%'},
  'wait3s': {'es':'Espera 3 segundos...','en':'Wait 3 seconds...','fr':'Attendez 3 secondes...','de':'Warte 3 Sekunden...','pt':'Espere 3 segundos...','ja':'3秒お待ちください…','ko':'3초만 기다려 주세요…','ru':'Подождите 3 секунды…'},
  'adSpace': {'es':'[ ESPACIO PUBLICITARIO ]','en':'[ AD SPACE ]','fr':'[ ESPACE PUBLICITAIRE ]','de':'[ WERBEFLÄCHE ]','pt':'[ ESPAÇO PUBLICITÁRIO ]','ja':'[ 広告スペース ]','ko':'[ 광고 공간 ]','ru':'[ РЕКЛАМНОЕ МЕСТО ]'},
  'yourAdHere': {'es':'Tu anuncio aquí','en':'Your ad here','fr':'Votre pub ici','de':'Deine Werbung hier','pt':'Seu anúncio aqui','ja':'ここに広告','ko':'여기에 광고','ru':'Ваша реклама здесь'},
  'openSourceLic': {'es':'Licencias open source','en':'Open source licenses','fr':'Licences open source','de':'Open-Source-Lizenzen','pt':'Licenças de código aberto','ja':'オープンソースライセンス','ko':'오픈소스 라이선스','ru':'Лицензии с открытым кодом'},
  'version100': {'es':'Versión 1.0.0','en':'Version 1.0.0','fr':'Version 1.0.0','de':'Version 1.0.0','pt':'Versão 1.0.0','ja':'バージョン 1.0.0','ko':'버전 1.0.0','ru':'Версия 1.0.0'},
  'builtWithFlutter': {'es':'Este juego está construido con Flutter y utiliza paquetes ','en':'This game is built with Flutter and uses packages ','fr':'Ce jeu est développé avec Flutter et utilise des paquets ','de':'Dieses Spiel nutzt Flutter und Pakete ','pt':'Este jogo é feito com Flutter e usa pacotes ','ja':'このゲームは Flutter 製で、次のパッケージを使用 ','ko':'이 게임은 Flutter로 제작되었으며 다음 패키지를 사용 ','ru':'Игра сделана на Flutter и использует пакеты '},
  'firstProContract': {'es':'¡Tu primer contrato profesional! Debes aceptarlo para comenzar tu carrera.','en':'Your first pro contract! You must accept it to start your career.','fr':'Votre premier contrat pro ! Acceptez-le pour lancer votre carrière.','de':'Dein erster Profivertrag! Nimm ihn an, um die Karriere zu starten.','pt':'Seu primeiro contrato profissional! Aceite para começar a carreira.','ja':'初のプロ契約！受諾するとキャリアが始まる。','ko':'첫 프로 계약! 수락해야 커리어가 시작됩니다.','ru':'Ваш первый профконтракт! Примите его, чтобы начать карьеру.'},
  'oneFightDeal': {'es':'1 sola pelea. Si ganas, la UFA te ofrece contrato al día siguiente.','en':'One fight only. Win it and the UFA offers you a deal the next day.','fr':'Un seul combat. Gagnez et l\'UFA vous propose un contrat le lendemain.','de':'Nur ein Kampf. Gewinnst du, bietet dir die UFA am nächsten Tag einen Vertrag.','pt':'Uma única luta. Se vencer, a UFA oferece contrato no dia seguinte.','ja':'一試合のみ。勝てば翌日 UFA が契約を提示。','ko':'단 한 경기. 이기면 다음 날 UFA가 계약을 제안합니다.','ru':'Только один бой. Победа — и на следующий день UFA предложит контракт.'},
  'contractExpiring': {'es':'Contrato a punto de expirar','en':'Contract about to expire','fr':'Contrat sur le point d\'expirer','de':'Vertrag läuft bald aus','pt':'Contrato prestes a expirar','ja':'契約がまもなく満了','ko':'계약 만료 임박','ru':'Контракт скоро истекает'},
  'ufaForbids': {'es':'La UFA lo prohíbe: si te descubren, pueden cortarte.','en':'The UFA forbids it: get caught and they can cut you.','fr':'L\'UFA l\'interdit : si on vous découvre, vous pouvez être viré.','de':'Die UFA verbietet es: erwischt zu werden kann dich den Vertrag kosten.','pt':'A UFA proíbe: se descobrirem, podem te cortar.','ja':'UFA は禁止している。バレれば解雇もありうる。','ko':'UFA는 이를 금지한다. 걸리면 방출될 수 있다.','ru':'UFA это запрещает: попадётесь — могут разорвать контракт.'},
  'kotsNoRecord': {'es':'No cuentan en tu récord oficial, pero endurecen: ','en':'They don\'t count on your official record, but they toughen you up: ','fr':'Ils ne comptent pas au palmarès, mais ils endurcissent : ','de':'Zählen nicht für die Bilanz, härten dich aber ab: ','pt':'Não contam no cartel oficial, mas endurecem: ','ja':'公式戦績には残らないが、体は鍛えられる： ','ko':'공식 전적에는 안 남지만 몸은 단단해진다: ','ru':'В официальный рекорд не идут, но закаляют: '},
  'brandRegistered': {'es':'Marca registrada. Contratos de patrocinio mejorados.','en':'Brand registered. Better sponsorship deals.','fr':'Marque déposée. Meilleurs contrats de sponsoring.','de':'Marke eingetragen. Bessere Sponsorenverträge.','pt':'Marca registrada. Contratos de patrocínio melhores.','ja':'商標登録済み。スポンサー契約が向上。','ko':'상표 등록 완료. 스폰서 계약 개선.','ru':'Бренд зарегистрирован. Спонсорские контракты лучше.'},
  'registerBrand': {'es':'Registra tu marca personal. Aumenta carisma y atrae mejores patrocinadores.','en':'Register your personal brand. Raises charisma and attracts better sponsors.','fr':'Déposez votre marque. Plus de charisme, meilleurs sponsors.','de':'Registriere deine Marke. Mehr Charisma, bessere Sponsoren.','pt':'Registre sua marca. Aumenta carisma e atrai patrocinadores melhores.','ja':'個人ブランドを登録。カリスマが上がり良いスポンサーが付く。','ko':'퍼스널 브랜드 등록. 카리스마가 오르고 좋은 스폰서가 붙는다.','ru':'Зарегистрируйте бренд. Растёт харизма и приходят спонсоры получше.'},
  'cornerHeals': {'es':'Tu esquina curará vida y estamina entre rounds durante la pelea.','en':'Your corner will restore health and stamina between rounds.','fr':'Votre coin soignera santé et endurance entre les rounds.','de':'Deine Ecke stellt zwischen den Runden Leben und Ausdauer wieder her.','pt':'Seu canto recupera vida e estamina entre os rounds.','ja':'セコンドがラウンド間に体力とスタミナを回復させる。','ko':'코너팀이 라운드 사이에 체력과 스태미나를 회복시켜 준다.','ru':'Ваш угол восстановит здоровье и выносливость между раундами.'},
  'improveOrInvest': {'es':'Mejora con entrenamiento o invierte dinero (hasta nivel 80).','en':'Improve by training or by spending money (up to level 80).','fr':'Progressez par l\'entraînement ou l\'argent (jusqu\'au niveau 80).','de':'Verbessere dich durch Training oder Geld (bis Stufe 80).','pt':'Melhore treinando ou investindo dinheiro (até o nível 80).','ja':'練習か資金で強化（レベル80まで）。','ko':'훈련이나 자금으로 강화 (레벨 80까지).','ru':'Улучшайте тренировками или деньгами (до 80 уровня).'},
  'permanentDamage': {'es':'Poder, Cardio y Barbilla pueden reducirse permanentemente por KOs severos.','en':'Power, cardio and chin can drop permanently after bad knockouts.','fr':'Puissance, cardio et menton peuvent baisser à vie après de gros KO.','de':'Kraft, Ausdauer und Kinn können nach schweren KOs dauerhaft sinken.','pt':'Potência, cardio e queixo podem cair para sempre após KOs graves.','ja':'ひどいKOでパワー・スタミナ・打たれ強さが永久に下がることがある。','ko':'심한 KO는 파워·체력·맷집을 영구히 떨어뜨릴 수 있다.','ru':'Сила, выносливость и челюсть могут упасть навсегда после тяжёлых нокаутов.'},
  'styleFromCreation': {'es':'Estilo de pelea seleccionado en la creación del personaje.','en':'Fighting style chosen at character creation.','fr':'Style choisi à la création du personnage.','de':'Kampfstil bei der Charaktererstellung gewählt.','pt':'Estilo escolhido na criação do personagem.','ja':'キャラ作成時に選んだ戦闘スタイル。','ko':'캐릭터 생성 시 선택한 파이팅 스타일.','ru':'Стиль выбран при создании персонажа.'},
  'diffBonusAll': {'es':'El bonus de dificultad se aplica a TODAS las stats: ','en':'The difficulty bonus applies to ALL stats: ','fr':'Le bonus de difficulté s\'applique à TOUTES les stats : ','de':'Der Schwierigkeitsbonus gilt für ALLE Werte: ','pt':'O bônus de dificuldade vale para TODAS as stats: ','ja':'難易度ボーナスは全能力に適用： ','ko':'난이도 보너스는 모든 능력치에 적용: ','ru':'Бонус сложности действует на ВСЕ характеристики: '},
  'chronicCost': {'es':'Lo que arrastras te resta un ','en':'What you\'re carrying costs you ','fr':'Ce que vous traînez vous coûte ','de':'Was du mitschleppst kostet dich ','pt':'O que você carrega custa ','ja':'抱えている故障で ','ko':'안고 있는 부상 탓에 ','ru':'Из-за старых травм вы теряете '},
  'editorNote': {'es':'Cambia el nombre de cualquier promotora o peleador. Los ','en':'Rename any promotion or fighter. The ','fr':'Renommez n\'importe quelle ligue ou combattant. Les ','de':'Benenne Ligen und Kämpfer um. Die ','pt':'Renomeie qualquer promoção ou lutador. As ','ja':'団体や選手の名前を自由に変更できる。 ','ko':'원하는 단체나 선수의 이름을 바꿀 수 있습니다. ','ru':'Переименуйте любой промоушен или бойца. '},
  'perkUnlocked': {'es':'⭐ ¡Punto de habilidad desbloqueado! Ve a PERFIL → Habilidades Pasivas.','en':'⭐ Skill point unlocked! Go to PROFILE → Passive Skills.','fr':'⭐ Point de compétence débloqué ! PROFIL → Compétences passives.','de':'⭐ Fähigkeitspunkt frei! PROFIL → Passive Fähigkeiten.','pt':'⭐ Ponto de habilidade liberado! PERFIL → Habilidades passivas.','ja':'⭐ スキルポイント獲得！プロフィール → パッシブスキル。','ko':'⭐ 스킬 포인트 획득! 프로필 → 패시브 스킬.','ru':'⭐ Очко навыка получено! ПРОФИЛЬ → Пассивные навыки.'},
  'chronicCostTail': {'es':'% de rendimiento al entrenar, sube el riesgo de lesión y puede recaer en cualquier momento.','en':'% training performance, raises injury risk and can flare up at any time.','fr':'% de rendement à l\'entraînement, augmente le risque de blessure et peut se réveiller.','de':'% Trainingsleistung, erhöht das Verletzungsrisiko und kann jederzeit aufflammen.','pt':'% de rendimento no treino, aumenta o risco de lesão e pode voltar a qualquer momento.','ja':'% のトレーニング効率。故障のリスクも上がり、いつ再発してもおかしくない。','ko':'% 훈련 효율. 부상 위험이 오르고 언제든 재발할 수 있다.','ru':'% эффективности тренировок, повышает риск травм и может обостриться в любой момент.'},
  'kotsNoRecordTail': {'es':'+Poder, +Barbilla, +Cardio.','en':'+Power, +Chin, +Cardio.','fr':'+Puissance, +Menton, +Cardio.','de':'+Kraft, +Kinn, +Ausdauer.','pt':'+Potência, +Queixo, +Cardio.','ja':'+パワー、+打たれ強さ、+スタミナ。','ko':'+파워, +맷집, +체력.','ru':'+Сила, +Челюсть, +Выносливость.'},
  'diffBonusTail': {'es':'Striking, Grappling, Cardio, Poder, Barbilla y más.','en':'striking, grappling, cardio, power, chin and more.','fr':'frappe, lutte, cardio, puissance, menton et plus.','de':'Schlag, Bodenkampf, Ausdauer, Kraft, Kinn und mehr.','pt':'trocação, luta agarrada, cardio, potência, queixo e mais.','ja':'打撃、組み技、スタミナ、パワー、打たれ強さなど。','ko':'타격, 그래플링, 체력, 파워, 맷집 등.','ru':'ударка, борьба, выносливость, сила, челюсть и другое.'},
  'flutterTail': {'es':'de código abierto. Consulta las licencias en el repositorio.','en':'that are open source. See the licenses in the repository.','fr':'open source. Consultez les licences dans le dépôt.','de':'die quelloffen sind. Lizenzen siehe Repository.','pt':'de código aberto. Veja as licenças no repositório.','ja':'オープンソース。ライセンスはリポジトリを参照。','ko':'오픈소스입니다. 라이선스는 저장소를 참고하세요.','ru':'с открытым кодом. Лицензии — в репозитории.'},
  'editorNoteTail': {'es':'cambios se guardan solo en este móvil, no viajan con el juego, y sobreviven a empezar una carrera nueva.','en':'changes are saved on this phone only, never travel with the game, and survive starting a new career.','fr':'modifications restent sur ce téléphone, ne partent pas avec le jeu et survivent à une nouvelle carrière.','de':'Änderungen bleiben nur auf diesem Gerät, reisen nicht mit dem Spiel und überleben eine neue Karriere.','pt':'alterações ficam só neste celular, não viajam com o jogo e sobrevivem a uma nova carreira.','ja':'変更はこの端末にのみ保存され、ゲームには同梱されず、新しいキャリアを始めても残る。','ko':'변경 사항은 이 기기에만 저장되고 게임과 함께 배포되지 않으며 새 커리어를 시작해도 남습니다.','ru':'изменения хранятся только на этом телефоне, не распространяются с игрой и переживают новую карьеру.'},
};
