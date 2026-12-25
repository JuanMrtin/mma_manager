// La puerta del motor en el servidor: se compila a JavaScript (construir.sh) y
// la función de Supabase llama a globalThis.beStarPelea(json) → json.
import 'dart:convert';
import 'dart:js_interop';

import 'package:mma_manager/online/relato.dart';

@JS('beStarPelea')
external set _beStarPelea(JSFunction f);

void main() {
  _beStarPelea = ((JSString pedido) =>
      jsonEncode(calcularPelea(jsonDecode(pedido.toDart) as Map<String, dynamic>)).toJS).toJS;
}
