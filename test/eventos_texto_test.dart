// Los eventos son cuatro cadenas que se ven JUNTAS en la misma tarjeta:
// título, descripción y las dos opciones. Traducir cada trozo por separado
// lleva al error típico —título en inglés, descripción en español— así que
// se guardan por bloques de cuatro y el test exige que el bloque esté
// completo o no esté.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/eventos_texto.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setLang('es');
  });

  test('ningún texto enseña una barra invertida al jugador', () {
    // Salía "\\\$1.500 el ciclo": el dólar estaba escapado dos veces.
    final malos = todosLosTextosDeEventos.where((t) => t.contains(r'\')).toList();
    expect(malos, isEmpty, reason: '${malos.length} textos: ${malos.take(3)}');
  });

  test('ningún evento se queda a medio traducir', () {
    expect(eventosIncompletos, isEmpty,
        reason: 'estos eventos no traen las cuatro cadenas en algún idioma, '
            'así que la tarjeta saldría mezclada: $eventosIncompletos');
  });

  test('ninguna nota de consecuencia se queda coja', () {
    expect(notasIncompletas, isEmpty,
        reason: 'sin la nota, el jugador elige y no se le dice qué ha '
            'pasado: $notasIncompletas');
  });

  test('todas las tarjetas del catálogo están traducidas', () {
    // El catálogo rehecho en noviembre de 2026 tiene 34 tarjetas. Este test
    // las cuenta para que no se pueda dar la traducción por terminada
    // dejándose la mitad: si alguien añade un evento con el texto escrito a
    // pelo en `random_events.dart`, la cuenta baja y el test cae.
    expect(eventosTraducidos, greaterThanOrEqualTo(34),
        reason: 'faltan tarjetas por traducir: hay $eventosTraducidos');
  });

  test('cada evento trae exactamente cuatro cadenas', () async {
    for (final idioma in kIdiomas) {
      await setLang(idioma);
      for (final id in ['bodaAmigo', 'podcast']) {
        final e = evento(id);
        expect(e.length, 4, reason: '$id en $idioma');
        for (final s in e) {
          expect(s.trim(), isNotEmpty, reason: 'cadena vacía en $id/$idioma');
        }
      }
    }
  });

  test('cambiar de idioma cambia el evento entero', () async {
    await setLang('es');
    final es = evento('bodaAmigo');
    await setLang('en');
    final en = evento('bodaAmigo');
    await setLang('pt');
    final pt = evento('bodaAmigo');

    // Las cuatro cadenas cambian, no solo el título: eso es lo que evita la
    // tarjeta mezclada.
    for (int i = 0; i < 4; i++) {
      expect(en[i], isNot(es[i]), reason: 'la cadena $i no cambia al inglés');
      expect(pt[i], isNot(es[i]), reason: 'la cadena $i no cambia al portugués');
    }
  });

  test('un evento que no existe devuelve cuatro cadenas vacías, no revienta',
      () {
    final e = evento('esteEventoNoExiste');
    expect(e.length, 4);
    expect(e.every((s) => s.isEmpty), isTrue);
  });

  test('una nota que no existe devuelve cadena vacía', () {
    expect(notaEv('estaNotaNoExiste'), '');
  });
}
