// Los colores de las apps del móvil que imitan a las de verdad: la de
// mensajes (modo oscuro de una app de mensajería) y la de noticias (una app de
// prensa deportiva). Aviso del jugador: "mejora el diseño de las apps para
// que se parezcan a las que imitan". Fuera del móvil manda `AppColors`.
import 'package:flutter/material.dart';

/// La app de mensajes.
abstract final class ChatColors {
  static const fondo = Color(0xFF0B141A);
  static const barra = Color(0xFF1F2C34);
  static const burbuja = Color(0xFF202C33);
  static const burbujaMia = Color(0xFF005C4B);
  static const acento = Color(0xFF00A884);
  static const visto = Color(0xFF53BDEB);
  static const texto = Color(0xFFE9EDEF);
  static const secundario = Color(0xFF8696A0);
  static const chip = Color(0xFF182229);
  static const aviso = Color(0xFFFFD279);
  static const chipActivo = Color(0xFF0A332C);
  static const divisor = Color(0xFF222D34);

  /// Colores de los nombres en los grupos y de los avatares.
  static const List<Color> nombres = [
    Color(0xFFFF8FA3),
    Color(0xFF53BDEB),
    Color(0xFFFFB86C),
    Color(0xFF7AE582),
    Color(0xFFC792EA),
    Color(0xFFFFD166),
    Color(0xFF4FD1C5),
    Color(0xFFFF7A59),
  ];

  static Color deNombre(String nombre) => nombres[nombre.hashCode.abs() % nombres.length];
}

/// La app de noticias.
abstract final class NewsColors {
  static const fondo = Color(0xFF0E0F12);
  static const tarjeta = Color(0xFF17191E);
  static const texto = Color(0xFFF2F3F5);
  static const secundario = Color(0xFF9BA1AB);
  static const divisor = Color(0xFF262A31);
  static const exclusiva = Color(0xFFFFC23D);
  static const directo = Color(0xFFFF3B47);

  /// Cada medio, con su color de marca (inventados como los medios).
  static Color deMedio(String id) => switch (id) {
        'ultimahora' => const Color(0xFFFF3B47),
        'lajaula' => const Color(0xFFE5484D),
        'octagono' => const Color(0xFF8E6CF0),
        'cuerpo' => const Color(0xFF2EA8FF),
        'golpebajo' => const Color(0xFFFF8A00),
        'datos' => const Color(0xFF2BD47D),
        'cagereport' => const Color(0xFF3D7BFF),
        'arena' => const Color(0xFFFFC23D),
        'local' => const Color(0xFF26C6B0),
        'mmarc' => const Color(0xFFE10600),
        _ => const Color(0xFF9BA1AB),
      };
}

/// La app de redes.
abstract final class SocialColors {
  static const fondo = Color(0xFF000000);
  static const texto = Color(0xFFE7E9EA);
  static const secundario = Color(0xFF71767B);
  static const divisor = Color(0xFF2F3336);
  static const azul = Color(0xFF1D9BF0);
  static const rosa = Color(0xFFF91880);
  static const verde = Color(0xFF00BA7C);
  static const tarjeta = Color(0xFF16181C);
}

/// La app de vídeos (Tubo): el modo oscuro de una app de vídeos. El acento es
/// el suyo, un rojo anaranjado; nada del logo de ninguna otra.
abstract final class VideoColors {
  static const fondo = Color(0xFF0F0F0F);
  static const superficie = Color(0xFF212121);
  static const chip = Color(0xFF272727);
  static const chipActivo = Color(0xFFF1F1F1);
  static const texto = Color(0xFFF1F1F1);
  static const secundario = Color(0xFFAAAAAA);
  static const divisor = Color(0xFF303030);
  static const marca = Color(0xFFFF3B1F);
  static const marcaOscuro = Color(0xFFC4120C);
  static const enlace = Color(0xFF3EA6FF);
}
