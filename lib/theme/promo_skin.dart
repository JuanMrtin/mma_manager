// Piel de promotora: el color de acento de la interfaz sale de la liga en la
// que peleas y cambia al firmar por otra. Es la misma idea que el `ClubSkin` de
// Draft to Glory: subir de promotora se ve en toda la app, no solo en un texto.
//
// `AppColors.*` son constantes neutras (se usan en contextos `const`); lo que
// tiñe la app es esto.
import 'package:flutter/material.dart';

import 'app_theme.dart';

class PromoSkin {
  /// Color de relleno (botón principal, bloques, pestaña activa).
  final Color primary;

  /// Segundo color, para franjas y cortes.
  final Color secondary;

  /// Texto o icono que va ENCIMA de [primary].
  final Color onPrimary;

  /// Versión de [primary] legible como texto o línea fina sobre el fondo.
  final Color ink;

  const PromoSkin._(this.primary, this.secondary, this.onPrimary, this.ink);

  /// Sin carrera activa (menú, creación de personaje): el amarillo del logo.
  static const brand = PromoSkin._(
      AppColors.oroLogo, AppColors.gold, Color(0xFF14060A), AppColors.oroLogo);

  static final ValueNotifier<PromoSkin> notifier = ValueNotifier(brand);

  static PromoSkin get current => notifier.value;

  static String? _liga;

  static void setLeague(String? acronimo) {
    if (acronimo == _liga) return;
    _liga = acronimo;
    notifier.value = acronimo == null ? brand : of(acronimo);
  }

  /// Colores propios de cada promotora. No son los de ninguna marca real: lo
  /// que importa es que cada escalón de la carrera se distinga del anterior.
  static const Map<String, List<Color>> _colores = {
    'IMAF': [Color(0xFF2B6CFF), Color(0xFFFFFFFF)],
    'AFL': [Color(0xFFFF6A1F), Color(0xFFFFFFFF)],
    'WOW': [Color(0xFFD62246), Color(0xFFF6C744)],
    'AKL': [Color(0xFF2BA84A), Color(0xFFF6C744)],
    'CBC': [Color(0xFF1FA2FF), Color(0xFFFFFFFF)],
    'SLV': [Color(0xFF1B8A5A), Color(0xFFF6C744)],
    'JSK': [Color(0xFFB3261E), Color(0xFFF6C744)],
    'BKC': [Color(0xFF8A8F98), Color(0xFF0A0B0D)],
    'FUR': [Color(0xFFE8590C), Color(0xFF0A0B0D)],
    'HXM': [Color(0xFF3A5BD9), Color(0xFFFFFFFF)],
    'FNT': [Color(0xFF9C36B5), Color(0xFFFFFFFF)],
    'LGA': [Color(0xFFC92A2A), Color(0xFFFFFFFF)],
    'GWR': [Color(0xFFC9A227), Color(0xFF0A0B0D)],
    'SHO': [Color(0xFFE64980), Color(0xFFFFFFFF)],
    'DPT': [Color(0xFF7D5BFF), Color(0xFFFFFFFF)],
    'RFC': [Color(0xFF00B8A9), Color(0xFFFFFFFF)],
    'OKT': [Color(0xFFFFD400), Color(0xFF0A0B0D)],
    'M2': [Color(0xFF2F6FED), Color(0xFFE03131)],
    'AMK': [Color(0xFFC21F3A), Color(0xFFFFFFFF)],
    'CWL': [Color(0xFF00A3E0), Color(0xFFFFFFFF)],
    'KSV': [Color(0xFFD9A441), Color(0xFF0A0B0D)],
    'ACL': [Color(0xFF12B886), Color(0xFFFFFFFF)],
    'RIZ': [Color(0xFFFF2D6D), Color(0xFFFFFFFF)],
    'ONI': [Color(0xFFF5B700), Color(0xFF0A0B0D)],
    'PFC': [Color(0xFF3D7BFF), Color(0xFFF6C744)],
    'DWC': [Color(0xFFA5ADBA), Color(0xFFE5182F)],
    'UFA': [Color(0xFFE01E26), Color(0xFFF6C744)],
    // Las de noviembre de 2026.
    'MPL': [Color(0xFF1C7ED6), Color(0xFFE03131)],
    'ALP': [Color(0xFF0CA678), Color(0xFFF6C744)],
    'NZF': [Color(0xFF4DABF7), Color(0xFF0A0B0D)],
    'SHB': [Color(0xFF2F9E44), Color(0xFFFFD43B)],
    'OCG': [Color(0xFF7048E8), Color(0xFFF6C744)],
    'OPF': [Color(0xFFE8590C), Color(0xFFFFFFFF)],
    'CFF': [Color(0xFF495057), Color(0xFFE03131)],
    'PNK': [Color(0xFFD6336C), Color(0xFF0A0B0D)],
    'ARS': [Color(0xFF364FC7), Color(0xFFFFD43B)],
    'RCH': [Color(0xFFC92A2A), Color(0xFF0A0B0D)],
    'BCF': [Color(0xFFF08C00), Color(0xFFFFFFFF)],
  };

  static PromoSkin of(String acronimo) {
    final c = _colores[acronimo];
    if (c == null) return brand;
    final fill = _alContraste(c[0], 2.8);
    final on =
        _contraste(Colors.white, fill) >= _contraste(_tinta, fill) ? Colors.white : _tinta;
    return PromoSkin._(fill, c[1], on, _legible(fill));
  }

  static const _tinta = Color(0xFF14060A);

  static Color _alContraste(Color c, double minimo) {
    var out = c;
    var h = HSLColor.fromColor(c);
    for (var i = 0; i < 24 && _contraste(out, AppColors.bg) < minimo; i++) {
      h = h.withLightness((h.lightness + 0.02).clamp(0.0, 0.7));
      out = h.toColor();
    }
    return out;
  }

  /// Aclara el color hasta que se lea como texto sobre el fondo.
  static Color _legible(Color c) {
    var out = c;
    var h = HSLColor.fromColor(c);
    for (var i = 0; i < 12 && _contraste(out, AppColors.bg) < 5.5; i++) {
      h = h.withLightness((h.lightness + 0.06).clamp(0.0, 0.92));
      out = h.toColor();
    }
    return out;
  }

  static double _contraste(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }
}
