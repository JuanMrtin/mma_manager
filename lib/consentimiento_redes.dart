// Lo que el jugador ha contestado sobre su privacidad, para las redes de la
// mediación (AppLovin y Unity). Nunca un "sí" puesto a mano: se lee lo que el
// formulario de Google (UMP) deja escrito en el móvil, red por red.
//
// `canRequestAds` no sirve para esto: también es verdadero cuando se rechaza
// todo, porque entonces se pueden pedir anuncios limitados.
//
// Sin respuesta, o donde no se aplica la ley, no se dice nada y cada red usa lo
// suyo. Pangle no tiene esta función en Flutter: lee él mismo lo que dejó el
// formulario.
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:gma_mediation_applovin/gma_mediation_applovin.dart';
import 'package:gma_mediation_unity/gma_mediation_unity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

/// El número de cada red en la lista de proveedores de Google (Additional
/// Consent): storage.googleapis.com/tcfac/additional-consent-providers.csv
const int kAppLovinEnGoogle = 1301;
const int kUnityEnGoogle = 3234;

/// Y el de Unity en la lista europea (IAB TCF): vendor-list.consensu.org.
/// AppLovin no está en ella.
const int kUnityEnTcf = 1549;

/// Para qué hay que haber dicho que sí: guardar datos en el móvil (1), hacer un
/// perfil para anuncios (3) y elegirlos con él (4).
const List<int> kFinesNecesarios = [1, 3, 4];

/// Lo que deja escrito el formulario, tal cual.
class RespuestaDePrivacidad {
  /// 1 si se aplica la ley europea, 0 si no; null, sin saber.
  final int? gdpr;

  /// Los fines y las redes europeas aceptados: un "1" o un "0" por cada uno.
  final String? fines;
  final String? redes;

  /// Las redes de la lista de Google aceptadas: "2~1301.3234~dv.89".
  final String? adicionales;

  /// Estados Unidos (GPP): el texto y sus secciones, "7" o "2_7".
  final String? gpp;
  final String? seccionesGpp;

  const RespuestaDePrivacidad(
      {this.gdpr, this.fines, this.redes, this.adicionales, this.gpp, this.seccionesGpp});

  /// ¿Ha aceptado a esta red? null si la ley europea no se aplica o si no ha
  /// contestado. Ante la duda, no: hace falta el sí a los fines y a la red.
  bool? acepta({required int enGoogle, int? enTcf}) {
    if (gdpr != 1 || fines == null) return null;
    if (!kFinesNecesarios.every((f) => _marcado(fines, f))) return false;
    if (enTcf != null && _marcado(redes, enTcf)) return true;
    return _adicionalesAceptados(adicionales).contains(enGoogle);
  }

  /// ¿Ha pedido que no se vendan ni compartan sus datos (Estados Unidos)? null
  /// si no se le ha preguntado.
  bool? get noVender {
    final List<int> s = [
      for (final x in (seccionesGpp ?? '').split('_'))
        if (int.tryParse(x) != null) int.parse(x)
    ]..sort();
    final int i = s.indexOf(_kSeccionNacional);
    if (gpp == null || i < 0) return null;
    // La cabecera y, detrás, cada sección en el orden de su número.
    final List<String> partes = gpp!.split('~');
    if (partes.length <= i + 1) return null;
    final String? b = _bits(partes[i + 1].split('.').first);
    if (b == null || b.length < 24) return null;
    // Versión (6 bits), seis avisos (12) y las tres respuestas, de dos bits
    // cada una: vender, compartir y anuncios a medida. 1, no quiere; 2, le vale.
    final List<int> r = [for (int k = 18; k < 24; k += 2) int.parse(b.substring(k, k + 2), radix: 2)];
    if (r.contains(1)) return true;
    return r.contains(2) ? false : null;
  }
}

/// La sección "US National" del GPP.
const int _kSeccionNacional = 7;

/// El número [n] (desde 1) de una lista de unos y ceros.
bool _marcado(String? bits, int n) => bits != null && n <= bits.length && bits[n - 1] == '1';

/// "2~1.35.41~dv.9.21": los aceptados van entre la primera y la segunda "~".
Set<int> _adicionalesAceptados(String? ac) {
  final List<String> p = (ac ?? '').split('~');
  if (p.length < 2 || (p[0] != '1' && p[0] != '2')) return const {};
  return {
    for (final x in p[1].split('.'))
      if (int.tryParse(x) != null) int.parse(x)
  };
}

const String _kBase64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';

String? _bits(String base64) {
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < base64.length; i++) {
    final int v = _kBase64.indexOf(base64[i]);
    if (v < 0) return null;
    b.write(v.toRadixString(2).padLeft(6, '0'));
  }
  return b.toString();
}

/// Lee lo que ha dejado el formulario en el móvil.
Future<RespuestaDePrivacidad> leerRespuestaDePrivacidad() async {
  // En Android, Google lo escribe en las preferencias de siempre de la app, no
  // en el almacén nuevo ni con el prefijo de Flutter.
  final SharedPreferencesAsync p = Platform.isAndroid
      ? SharedPreferencesAsync(
          options: const SharedPreferencesAsyncAndroidOptions(
              backend: SharedPreferencesAndroidBackendLibrary.SharedPreferences,
              originalSharedPreferencesOptions: AndroidSharedPreferencesStoreOptions()))
      : SharedPreferencesAsync();
  return RespuestaDePrivacidad(
    gdpr: await _oNada(() => p.getInt('IABTCF_gdprApplies')),
    fines: await _oNada(() => p.getString('IABTCF_PurposeConsents')),
    redes: await _oNada(() => p.getString('IABTCF_VendorConsents')),
    adicionales: await _oNada(() => p.getString('IABTCF_AddtlConsent')),
    gpp: await _oNada(() => p.getString('IABGPP_HDR_GppString')),
    seccionesGpp: await _oNada(() => p.getString('IABGPP_GppSID')),
  );
}

Future<T?> _oNada<T>(Future<T?> Function() lee) async {
  try {
    return await lee();
  } catch (_) {
    return null;
  }
}

/// Se lo dice a AppLovin y a Unity. Antes de `MobileAds.instance.initialize()`,
/// y otra vez si el jugador cambia de idea en Ajustes.
Future<void> pasarConsentimientoALasRedes() async {
  try {
    final RespuestaDePrivacidad r = await leerRespuestaDePrivacidad();
    final bool? appLovin = r.acepta(enGoogle: kAppLovinEnGoogle);
    final bool? unity = r.acepta(enGoogle: kUnityEnGoogle, enTcf: kUnityEnTcf);
    final bool? noVender = r.noVender;
    if (appLovin != null) await GmaMediationApplovin().setHasUserConsent(appLovin);
    if (unity != null) await GmaMediationUnity().setGDPRConsent(unity);
    if (noVender != null) {
      await GmaMediationApplovin().setDoNotSell(noVender);
      // En Unity es al revés: verdadero es que le parece bien.
      await GmaMediationUnity().setCCPAConsent(!noVender);
    }
    debugPrint('mma_anuncios consentimiento por red: AppLovin $appLovin, Unity $unity, no vender $noVender');
  } catch (e) {
    debugPrint('mma_anuncios sin pasar el consentimiento: $e');
  }
}
