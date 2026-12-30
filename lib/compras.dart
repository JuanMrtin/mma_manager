// Las compras de la tienda (Google Play y App Store): qué hay, qué tienes y cómo
// se compra. Sin interfaz: la pantalla es lib/tienda_screen.dart y lo que hace
// cada cosa, la sección COMPRAS de `Manager`.
//
// - Las permanentes van con la cuenta de la tienda: se guardan aquí y se
//   restauran al reinstalar.
// - Las de usar van a un saldo del móvil y se gastan al usarlas: si la app se
//   cierra a mitad de una compra, no se pierde nada.
// - Los packs traen de las dos. Lo permanente se restaura; lo de usar de un pack
//   se da una sola vez, al comprarlo.
// - Nada de premios al azar, y el juego se acaba entero sin pagar.
//
// `PasarelaDeCompras` separa la tienda de verdad de las pruebas.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'crash_log.dart';

enum Articulo {
  vip('vip_sin_anuncios', permanente: true),
  partidas('tres_partidas', permanente: true),
  editor('editor_peleador', permanente: true),
  rejuvenecer('rejuvenecer'),
  segunda('segunda_oportunidad'),
  segunda3('segunda_oportunidad_3'),
  puesta('puesta_a_punto'),
  bolsa('bolsa_campeon'),
  packLeyenda('pack_leyenda', permanente: true),
  packCombate('pack_combate');

  /// El identificador en la tienda. No se cambia una vez creado allí.
  final String id;
  final bool permanente;
  const Articulo(this.id, {this.permanente = false});

  bool get esPack => this == Articulo.packLeyenda || this == Articulo.packCombate;

  /// Lo que se recibe al comprarlo.
  Map<Articulo, int> get contenido => switch (this) {
        Articulo.segunda3 => const {Articulo.segunda: 3},
        Articulo.packLeyenda => const {
            Articulo.vip: 1,
            Articulo.editor: 1,
            Articulo.partidas: 1,
            Articulo.rejuvenecer: 2,
            Articulo.segunda: 3,
            Articulo.puesta: 3,
            Articulo.bolsa: 2,
          },
        Articulo.packCombate => const {
            Articulo.rejuvenecer: 1,
            Articulo.segunda: 3,
            Articulo.puesta: 3,
            Articulo.bolsa: 1,
          },
        _ => {this: 1},
      };

  static Articulo? deId(String id) => values.where((a) => a.id == id).firstOrNull;
}

/// Cómo se llama y qué da.
String nombreDelArticulo(Articulo a) => switch (a) {
      Articulo.vip => 'Sin anuncios VIP',
      Articulo.partidas => 'Tres partidas a la vez',
      Articulo.editor => 'Editor de tu peleador',
      Articulo.rejuvenecer => 'Rejuvenecer',
      Articulo.segunda => 'Segunda oportunidad',
      Articulo.segunda3 => 'Tres segundas oportunidades',
      Articulo.puesta => 'Puesta a punto',
      Articulo.bolsa => 'Bolsa del campeón',
      Articulo.packLeyenda => 'Pack Leyenda',
      Articulo.packCombate => 'Pack de combate',
    };

String descripcionDelArticulo(Articulo a) => switch (a) {
      Articulo.vip => 'Ningún anuncio, y las recompensas al momento, en todas tus partidas.',
      Articulo.partidas => 'Lleva tres carreras a la vez: un peleador, un entrenador, un promotor… sin borrar nada.',
      Articulo.editor => 'Cambia su nombre, su apodo, su país, su estilo y sus atributos, hasta su techo.',
      Articulo.rejuvenecer => 'Vuelve a los 18 años con sus habilidades, su récord y sus cinturones, y el cuerpo nuevo.',
      Articulo.segunda => 'Vuelve a la noche de tu última derrota y pelea otra vez. Hay tres semanas.',
      Articulo.segunda3 => 'Tres segundas oportunidades, para cuando hagan falta.',
      Articulo.puesta => 'Fatiga, lesión y suspensión médica, a cero.',
      Articulo.bolsa => 'Dinero según tu nivel: unas seis bolsas de las tuyas.',
      Articulo.packLeyenda => 'Todo lo permanente y una buena reserva para usar cuando quieras.',
      Articulo.packCombate => 'Para las malas rachas: se guarda y lo usas cuando te haga falta.',
    };

class ProductoDeTienda {
  final String id;
  final String precio;

  /// El precio en número, para comparar los packs. Cero, si no se sabe.
  final double valor;
  final Object? detalle;
  const ProductoDeTienda(this.id, this.precio, {this.valor = 0, this.detalle});
}

enum EstadoDeCompra { pendiente, hecha, fallida, cancelada }

class CompraDeTienda {
  final String producto;

  /// El identificador de la compra, para no entregarla dos veces.
  final String? pedido;
  final EstadoDeCompra estado;
  final Object? detalle;

  /// Ya se entregó en su día (aquí o en otro móvil): solo se devuelve lo permanente.
  final bool restaurada;

  /// Cuántas de una vez (Google lo permite si se activa en el producto).
  final int cantidad;
  const CompraDeTienda(this.producto, this.estado,
      {this.pedido, this.detalle, this.restaurada = false, this.cantidad = 1});
}

abstract class PasarelaDeCompras {
  Stream<List<CompraDeTienda>> get compras;
  Future<bool> disponible();
  Future<List<ProductoDeTienda>> productos(Set<String> ids);
  /// false si la tienda no ha llegado a abrir el pago.
  Future<bool> comprar(ProductoDeTienda p, {required bool consumible});
  Future<void> completar(CompraDeTienda c, {required bool consumible});
  Future<void> restaurar();
}

/// La tienda de verdad.
class PasarelaReal implements PasarelaDeCompras {
  final InAppPurchase _iap = InAppPurchase.instance;

  @override
  Stream<List<CompraDeTienda>> get compras => _iap.purchaseStream.map((l) => [for (final d in l) aCompra(d)]);

  @visibleForTesting
  static CompraDeTienda aCompra(PurchaseDetails d) => CompraDeTienda(
        d.productID,
        // Al restaurar, la librería da por hecho también lo que está sin pagar.
        _sinPagar(d)
            ? EstadoDeCompra.pendiente
            : switch (d.status) {
                PurchaseStatus.pending => EstadoDeCompra.pendiente,
                PurchaseStatus.purchased || PurchaseStatus.restored => EstadoDeCompra.hecha,
                PurchaseStatus.canceled => EstadoDeCompra.cancelada,
                PurchaseStatus.error => EstadoDeCompra.fallida,
              },
        // Con un código promocional no hay número de pedido: vale su recibo.
        pedido: (d.purchaseID ?? '').isNotEmpty ? d.purchaseID : d.verificationData.serverVerificationData,
        detalle: d,
        cantidad: _cantidad(d),
        // En Android, sin confirmar es que nunca se llegó a entregar.
        restaurada: d.status == PurchaseStatus.restored && !(d is GooglePlayPurchaseDetails && d.pendingCompletePurchase),
      );

  static bool _sinPagar(PurchaseDetails d) =>
      d is GooglePlayPurchaseDetails &&
      d.status == PurchaseStatus.restored &&
      d.billingClientPurchase.purchaseState != PurchaseStateWrapper.purchased;

  static int _cantidad(PurchaseDetails d) {
    if (d is! GooglePlayPurchaseDetails) return 1;
    try {
      final Object? n = (jsonDecode(d.billingClientPurchase.originalJson) as Map)['quantity'];
      return n is int && n > 1 ? n : 1;
    } catch (_) {
      return 1;
    }
  }

  @override
  Future<bool> disponible() => _iap.isAvailable();

  @override
  Future<List<ProductoDeTienda>> productos(Set<String> ids) async {
    try {
      return await _pedir(ids);
    } catch (_) {
      // Uno mal configurado en la consola tumba la lista entera: de uno en uno.
      return [
        for (final id in ids) ...await _pedir({id}).catchError((Object e, StackTrace s) {
          CrashLog.record(e, s, source: 'compras:$id');
          return const <ProductoDeTienda>[];
        }),
      ];
    }
  }

  Future<List<ProductoDeTienda>> _pedir(Set<String> ids) async {
    final r = await _iap.queryProductDetails(ids);
    return [for (final d in r.productDetails) ProductoDeTienda(d.id, d.price, valor: d.rawPrice, detalle: d)];
  }

  @override
  Future<bool> comprar(ProductoDeTienda p, {required bool consumible}) {
    final param = PurchaseParam(productDetails: p.detalle! as ProductDetails);
    if (consumible) {
      // Se consume después de apuntarla en el saldo, no antes.
      return _iap.buyConsumable(purchaseParam: param, autoConsume: !Platform.isAndroid);
    }
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  @override
  Future<void> completar(CompraDeTienda c, {required bool consumible}) async {
    final d = c.detalle;
    if (d is! PurchaseDetails) return;
    if (consumible && c.estado == EstadoDeCompra.hecha && Platform.isAndroid) {
      // Consumir ya la da por confirmada.
      final r = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().consumePurchase(d);
      // Si no se consume, no se podría volver a comprar: se reintenta al restaurar.
      if (r.responseCode != BillingResponse.ok && r.responseCode != BillingResponse.itemNotOwned) {
        throw StateError(r.responseCode.name);
      }
      return;
    }
    if (d.pendingCompletePurchase) await _iap.completePurchase(d);
  }

  @override
  Future<void> restaurar() => _iap.restorePurchases();
}

class Compras extends ChangeNotifier {
  Compras._();

  static final Compras instancia = Compras._();

  static const _kPermanentes = 'mma_compras_permanentes';
  static const _kSaldo = 'mma_compras_saldo';
  static const _kHechas = 'mma_compras_hechas';

  PasarelaDeCompras? _pasarela;
  StreamSubscription<List<CompraDeTienda>>? _oyente;

  final Set<String> _permanentes = {};
  final Map<String, int> _saldo = {};
  final List<String> _hechas = [];
  final Map<String, ProductoDeTienda> _productos = {};

  bool _disponible = false;
  bool get disponible => _disponible;

  /// Lo que se está comprando ahora, para no pedirlo dos veces.
  Articulo? comprando;

  /// Lo último que ha pasado, para contarlo en la pantalla.
  String aviso = '';

  bool tiene(Articulo a) => _permanentes.contains(a.id);
  int cuantos(Articulo a) => _saldo[(a == Articulo.segunda3 ? Articulo.segunda : a).id] ?? 0;

  /// Lo que se ahorra con un pack frente a comprarlo suelto, en tanto por ciento.
  /// No cuenta lo permanente que ya se tiene. Cero, si no compensa o no se sabe.
  int ahorroDe(Articulo a) {
    final double pack = _productos[a.id]?.valor ?? 0;
    if (!a.esPack || pack <= 0) return 0;
    double suelto = 0;
    for (final e in a.contenido.entries) {
      if (e.key.permanente && tiene(e.key)) continue;
      // Tres segundas sueltas salen más baratas en su pack.
      final bool deTres = e.key == Articulo.segunda && e.value == 3;
      final double v = _productos[(deTres ? Articulo.segunda3 : e.key).id]?.valor ?? 0;
      if (v <= 0) return 0;
      suelto += v * (deTres ? 1 : e.value);
    }
    return suelto <= pack ? 0 : ((1 - pack / suelto) * 100).floor();
  }
  String? precioDe(Articulo a) => _productos[a.id]?.precio;

  static bool get vip => instancia.tiene(Articulo.vip);

  /// Lo que se tiene, sin tocar la red: antes de pintar nada.
  Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      _permanentes
        ..clear()
        ..addAll(p.getStringList(_kPermanentes) ?? const []);
      _hechas
        ..clear()
        ..addAll(p.getStringList(_kHechas) ?? const []);
      _saldo.clear();
      final Object? raw = jsonDecode(p.getString(_kSaldo) ?? '{}');
      if (raw is Map) {
        raw.forEach((k, v) {
          if (v is num && v > 0) _saldo['$k'] = v.toInt();
        });
      }
    } catch (_) {
      // Sin preferencias: lo permanente se recupera con "Restaurar compras".
    }
  }

  /// false si no se ha podido escribir.
  Future<bool> _guardar() async {
    try {
      final p = await SharedPreferences.getInstance();
      final List<bool> bien = [
        await p.setStringList(_kPermanentes, [..._permanentes]),
        await p.setString(_kSaldo, jsonEncode(_saldo)),
        await p.setStringList(_kHechas, _hechas),
      ];
      return !bien.contains(false);
    } catch (e, s) {
      CrashLog.record(e, s, source: 'compras');
      return false;
    }
  }

  /// Conecta con la tienda: tras arrancar, sin frenar nada.
  Future<void> conectar([PasarelaDeCompras? pasarela]) async {
    if (pasarela == null && (kIsWeb || !(Platform.isAndroid || Platform.isIOS))) return;
    try {
      final PasarelaDeCompras t = _pasarela = pasarela ?? PasarelaReal();
      await _oyente?.cancel();
      _oyente = t.compras.listen(_recibir, onError: (Object e, StackTrace s) => CrashLog.record(e, s, source: 'compras'));
      _disponible = await t.disponible();
      if (!_disponible) {
        notifyListeners();
        return;
      }
      for (final p in await t.productos({for (final a in Articulo.values) a.id})) {
        _productos[p.id] = p;
      }
      notifyListeners();
      // En Android se restaura en silencio; en iOS pediría la contraseña.
      if (t is PasarelaReal && Platform.isAndroid) await t.restaurar();
    } catch (e, s) {
      CrashLog.record(e, s, source: 'compras');
      _disponible = false;
      notifyListeners();
    }
  }

  /// Al abrir la tienda: reconecta si no se pudo al arrancar, y recoge lo que se
  /// haya pagado mientras tanto.
  Future<void> refrescar() async {
    comprando = null;
    final PasarelaDeCompras? t = _pasarela;
    if (t == null || !_disponible || _productos.length < Articulo.values.length) {
      await conectar(t is PasarelaReal ? null : t);
      return;
    }
    if (kIsWeb || (t is PasarelaReal && !Platform.isAndroid)) return;
    try {
      await t.restaurar();
    } catch (e, s) {
      CrashLog.record(e, s, source: 'compras');
    }
  }

  Future<void> comprar(Articulo a) async {
    final PasarelaDeCompras? t = _pasarela;
    final ProductoDeTienda? p = _productos[a.id];
    if (t == null || p == null || comprando != null || (a.permanente && tiene(a))) return;
    comprando = a;
    aviso = '';
    notifyListeners();
    try {
      if (!await t.comprar(p, consumible: !a.permanente)) {
        comprando = null;
        aviso = 'No se ha podido comprar. Prueba más tarde.';
        notifyListeners();
        // Lo más probable: ya es suya y aquí no consta, o quedó sin consumir.
        await t.restaurar();
      }
    } catch (e, s) {
      CrashLog.record(e, s, source: 'compras');
      comprando = null;
      aviso = 'No se ha podido comprar. Prueba más tarde.';
      notifyListeners();
    }
  }

  Future<void> restaurar() async {
    final PasarelaDeCompras? t = _pasarela;
    if (t == null) return;
    try {
      await t.restaurar();
      aviso = 'Compras restauradas.';
    } catch (e, s) {
      CrashLog.record(e, s, source: 'compras');
      aviso = 'No se han podido restaurar. Prueba más tarde.';
    }
    notifyListeners();
  }

  Future<void> _recibir(List<CompraDeTienda> lista) async {
    bool fallo = false;
    for (final c in lista) {
      final Articulo? a = Articulo.deId(c.producto);
      bool entregada = true;
      switch (c.estado) {
        case EstadoDeCompra.pendiente:
          aviso = 'El pago está pendiente: te lo daremos en cuanto se confirme.';
        case EstadoDeCompra.cancelada:
          aviso = '';
        case EstadoDeCompra.fallida:
          aviso = 'No se ha podido comprar. Prueba más tarde.';
          fallo = true;
        case EstadoDeCompra.hecha:
          if (a != null) {
            entregada = await _entregar(a, c.pedido, soloLoPermanente: c.restaurada, cantidad: c.cantidad);
          }
      }
      // Sin guardar no se da por cerrada: la tienda la vuelve a mandar.
      if (c.estado != EstadoDeCompra.pendiente && entregada) {
        try {
          await _pasarela?.completar(c, consumible: a != null && !a.permanente);
        } catch (e, s) {
          // Ya está entregada: la tienda la volverá a mandar y no se repite.
          CrashLog.record(e, s, source: 'compras');
        }
      }
      // Al cancelar, la tienda no siempre dice de qué.
      if (a == null || a == comprando) comprando = null;
    }
    notifyListeners();
    if (fallo) {
      // "Ya lo tienes" llega como un fallo: se mira qué hay comprado.
      try {
        await _pasarela?.restaurar();
      } catch (e, s) {
        CrashLog.record(e, s, source: 'compras');
      }
    }
  }

  /// false si no se ha podido guardar.
  Future<bool> _entregar(Articulo a, String? pedido, {bool soloLoPermanente = false, int cantidad = 1}) async {
    bool algo = a.permanente && _permanentes.add(a.id);
    for (final b in a.contenido.keys) {
      if (b.permanente && _permanentes.add(b.id)) algo = true;
    }
    final bool yaDado = pedido != null && pedido.isNotEmpty && _hechas.contains(pedido);
    // Un pack permanente restaurado no repite lo de usar; lo que es solo de usar
    // no se restaura: si llega, es que faltaba por entregar.
    if (!yaDado && !(soloLoPermanente && a.permanente)) {
      for (final e in a.contenido.entries) {
        if (e.key.permanente) continue;
        _saldo[e.key.id] = (_saldo[e.key.id] ?? 0) + e.value * (a.permanente ? 1 : cantidad);
        algo = true;
      }
      if (pedido != null && pedido.isNotEmpty) {
        _hechas.add(pedido);
        // Los de los amigos, diez como mucho, se quedan: si no, se cobrarían otra vez.
        if (_hechas.length > 200) _hechas.removeAt(max(0, _hechas.indexWhere((h) => !h.startsWith('amigo:'))));
      }
    }
    if (algo) aviso = 'Gracias. Ya lo tienes.';
    return _guardar();
  }

  /// Tres segundas oportunidades por el amigo que canjeó tu código (Mi perfil).
  /// Una vez por amigo, aunque os comparéis cien veces.
  Future<bool> regalarPorAmigo(String codigo) async {
    final String pedido = 'amigo:$codigo';
    if (_hechas.contains(pedido)) return false;
    final bool bien = await _entregar(Articulo.segunda3, pedido);
    aviso = '';
    notifyListeners();
    return bien;
  }

  /// Gasta uno. false si no quedaba.
  Future<bool> gastar(Articulo a) async {
    final int n = cuantos(a);
    if (n <= 0) return false;
    _saldo[(a == Articulo.segunda3 ? Articulo.segunda : a).id] = n - 1;
    await _guardar();
    notifyListeners();
    return true;
  }

  @visibleForTesting
  Future<void> reiniciar() async {
    await _oyente?.cancel();
    _oyente = null;
    _pasarela = null;
    _permanentes.clear();
    _saldo.clear();
    _hechas.clear();
    _productos.clear();
    _disponible = false;
    comprando = null;
    aviso = '';
  }
}
