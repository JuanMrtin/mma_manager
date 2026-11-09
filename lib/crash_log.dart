// Registro mínimo de errores no capturados, de Draft to Glory. Sin esto, un
// cuelgue en el móvil de un jugador no deja ningún rastro: guarda los últimos
// errores para poder verlos luego desde Ajustes, sin conectar nada a un PC.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CrashLogEntry {
  final DateTime time;
  final String source; // 'flutter' | 'platform'
  final String message;
  final String stack;
  const CrashLogEntry(
      {required this.time, required this.source, required this.message, required this.stack});

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'source': source,
        'message': message,
        'stack': stack,
      };

  factory CrashLogEntry.fromJson(Map<String, dynamic> j) => CrashLogEntry(
        time: DateTime.tryParse(j['time'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        source: j['source'] as String? ?? '?',
        message: j['message'] as String? ?? '',
        stack: j['stack'] as String? ?? '',
      );
}

class CrashLog {
  static const _key = 'mma_manager_crash_log_v1';
  static const _maxEntries = 8;
  static const _maxStackChars = 4000;

  /// Registra un error. Nunca lanza: un fallo del propio guardado no debe
  /// generar un segundo error encima del primero.
  static Future<void> record(Object error, StackTrace? stack, {required String source}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = _read(prefs);
      final stackStr = (stack ?? StackTrace.empty).toString();
      final entry = CrashLogEntry(
        time: DateTime.now(),
        source: source,
        message: error.toString(),
        stack: stackStr.length > _maxStackChars ? stackStr.substring(0, _maxStackChars) : stackStr,
      );
      final updated = [...existing, entry];
      final trimmed =
          updated.length > _maxEntries ? updated.sublist(updated.length - _maxEntries) : updated;
      await prefs.setString(_key, jsonEncode(trimmed.map((e) => e.toJson()).toList()));
    } catch (_) {
      // Ver arriba: nunca propagar un fallo del registro.
    }
  }

  static Future<List<CrashLogEntry>> readAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return _read(prefs);
    } catch (_) {
      return [];
    }
  }

  static List<CrashLogEntry> _read(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => CrashLogEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
