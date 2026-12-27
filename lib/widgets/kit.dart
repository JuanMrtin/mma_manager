import 'dart:math' as math;
import 'dart:ui' show PointMode;
// Piezas de interfaz del juego. Todo lo que se repite vive aquí para que las
// pantallas solo digan QUÉ enseñan, nunca cómo se pinta.
import 'package:flutter/material.dart';

import '../app_lang.dart';
import '../fighter.dart';
import '../nacionalidad.dart';
import '../realismo.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../theme/promo_skin.dart';
import '../traduccion/traducir.dart';
import 'anim.dart';
import 'desplazar.dart';
import 'glow_bar.dart';
import 'foto_fundida.dart';
import 'imagenes_apps.dart';
import 'tx.dart';
// El nombre de cada peso vive en lib/peso.dart (lo usa también Manager).
export '../peso.dart' show nombrePeso;

/// `$184.5K`, `$1.2M`. Pensado para que quepa siempre.
String fmtDinero(int v) {
  final String signo = v < 0 ? '-' : '';
  final int a = v.abs();
  if (a >= 1000000) return '$signo\$${(a / 1000000).toStringAsFixed(a >= 10000000 ? 1 : 2)}M';
  if (a >= 10000) return '$signo\$${(a / 1000).toStringAsFixed(1)}K';
  return '$signo\$$a';
}


/// Tarjeta estándar: plana, de lados rectos y filo fino.
class OctaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final Color? border;
  final double cut;
  final VoidCallback? onTap;

  /// Una foto a la derecha, fundida con la tarjeta: la escena de lo que
  /// cuenta. [fotoRuta] pone una concreta (la cara de un peleador).
  final Escena? foto;
  final Object fotoClave;
  final String? fotoRuta;

  /// Cuánto ancho de la tarjeta ocupa la foto (0-1).
  final double fotoAncho;

  /// Un velo del color de la tarjeta sobre la foto (la elegida, la del rival).
  final Color? fotoVelo;

  const OctaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.margin = const EdgeInsets.only(bottom: AppSpace.md),
    this.color,
    this.border,
    this.cut = AppCut.card,
    this.onTap,
    this.foto,
    this.fotoClave = 0,
    this.fotoRuta,
    this.fotoAncho = 0.5,
    this.fotoVelo,
  });

  @override
  Widget build(BuildContext context) {
    final bool conFoto = foto != null || fotoRuta != null;
    final Widget caja = Container(
      padding: conFoto ? EdgeInsets.zero : padding,
      decoration: AppTheme.panel(color: color, border: border, cut: cut),
      child: conFoto
          ? FotoEnTarjeta(
              foto: foto,
              clave: fotoClave,
              ruta: fotoRuta,
              ancho: fotoAncho,
              velo: fotoVelo,
              cut: cut,
              child: Padding(padding: padding, child: child),
            )
          : child,
    );
    return Padding(
      padding: margin,
      child: onTap == null ? caja : Pressable(onTap: onTap, scale: 0.985, child: caja),
    );
  }
}

/// Lo de dentro de una tarjeta con la foto detrás, a la derecha: recortada a la
/// forma de la tarjeta (un punto hacia dentro, para que el filo siga encima) y
/// fundida hacia la izquierda.
class FotoEnTarjeta extends StatelessWidget {
  final Escena? foto;
  final Object clave;
  final String? ruta;
  final double ancho;
  final Color? velo;
  final double cut;
  final Widget child;
  const FotoEnTarjeta({
    super.key,
    this.foto,
    this.clave = 0,
    this.ruta,
    this.ancho = 0.5,
    this.velo,
    this.cut = AppCut.card,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    const List<Desvanecido> haciaElTexto = [(hacia: Alignment.centerLeft, lleno: 0.85)];
    final Widget imagen = ruta != null
        ? FotoFundida(ruta!, lados: haciaElTexto, alignment: const Alignment(0, -0.5))
        : FotoFundida(rutaDeEscena(foto ?? Escena.pabellon, clave), lados: haciaElTexto, velo: velo, alignment: const Alignment(0.3, -0.2));
    return Padding(
      padding: const EdgeInsets.all(1),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: CorteBorder(cut: cut)),
        child: Stack(children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: ancho,
                heightFactor: 1,
                child: imagen,
              ),
            ),
          ),
          child,
        ]),
      ),
    );
  }
}

/// Una banda de foto a lo ancho (dentro de un panel, bajo su cabecera) que se
/// funde hacia abajo con el panel.
class BandaDeFoto extends StatelessWidget {
  final Escena foto;
  final Object clave;
  final double alto;
  final Alignment encuadre;
  const BandaDeFoto(this.foto, {super.key, this.clave = 0, this.alto = 92, this.encuadre = const Alignment(0, -0.2)});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alto,
      child: FotoFundida(rutaDeEscena(foto, clave),
          lados: const [(hacia: Alignment.bottomCenter, lleno: 0.7)], alignment: encuadre),
    );
  }
}

/// La barra de una pantalla con la cabecera debajo de ella: transparente arriba y
/// del fondo al bajar, para que lo que se desliza no se monte con la hora ni con
/// la flecha de volver. Va con `extendBodyBehindAppBar`.
AppBar barraSobreCabecera() => AppBar(
      backgroundColor: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.scrolledUnder) ? AppColors.bg : Colors.transparent),
      elevation: 0,
      scrolledUnderElevation: 0,
    );

/// El título de una pantalla sobre su foto: la escena de lo que se hace ahí,
/// fundida con el fondo por abajo y por la izquierda, donde va el texto.
class CabeceraConFoto extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Escena foto;
  final Object clave;
  final List<Widget>? acciones;

  /// Baja: menos foto y título más pequeño, para que lo de debajo se vea sin
  /// deslizar (el gimnasio).
  final bool baja;
  const CabeceraConFoto(this.titulo,
      {super.key, this.subtitulo, required this.foto, this.clave = 0, this.acciones, this.baja = false});

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    return Padding(
      padding: EdgeInsets.only(bottom: baja ? AppSpace.md : AppSpace.lg),
      child: SizedBox(
        height: baja ? 72 : 118,
        child: Stack(fit: StackFit.expand, children: [
          ClipPath(
            clipper: const ShapeBorderClipper(shape: CorteBorder(cut: AppCut.hero)),
            child: FotoFundida(
              rutaDeEscena(foto, clave),
              lados: const [(hacia: Alignment.bottomCenter, lleno: 0.6), (hacia: Alignment.centerLeft, lleno: 0.75)],
              alignment: const Alignment(0.4, -0.3),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  if (subtitulo != null) ...[
                    Tx(subtitulo!,
                        style: AppTheme.body(size: 12, color: AppColors.silver),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    SizedBox(height: baja ? 2 : 4),
                  ],
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Tx(titulo.toUpperCase(), style: AppTheme.display(size: baja ? 22 : 30, spacing: 0.5), maxLines: 1),
                  ),
                  SizedBox(height: baja ? 5 : 8),
                  Row(children: [
                    SlashMark(color: skin.primary, width: 46, height: 4),
                    const SizedBox(width: 5),
                    SlashMark(color: skin.secondary.withValues(alpha: 0.85), width: 12, height: 4),
                  ]),
                ]),
              ),
              if (acciones != null) ...acciones!,
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Una opción grande que se elige: el icono en su octógono de oro, el título y
/// lo que supone. Es la de "¿Cómo empiezas?" y la de los caminos al retirarse.
/// Sin [alElegir] queda apagada y [nota] dice por qué.
class TarjetaDeOpcion extends StatelessWidget {
  final IconData icono;
  final String titulo, detalle;
  final String? nota;
  final bool elegida;
  final VoidCallback? alElegir;

  /// La que se recomienda: borde de oro aunque no esté elegida.
  final bool destacada;

  /// La flecha de que lleva a otra pantalla (no para elegir entre varias).
  final bool flecha;

  /// Una foto a la derecha que se funde con la tarjeta (la escena del camino
  /// que se elige); [fotoClave] dice cuál de las de esa escena.
  final Escena? foto;
  final Object fotoClave;

  const TarjetaDeOpcion({
    super.key,
    required this.icono,
    required this.titulo,
    required this.detalle,
    this.nota,
    this.elegida = false,
    this.destacada = false,
    this.flecha = false,
    this.foto,
    this.fotoClave = 0,
    required this.alElegir,
  });

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final bool activa = alElegir != null;
    final Color principal = elegida ? skin.onPrimary : (activa ? AppColors.text : AppColors.muted);
    final Color secundario = elegida ? skin.onPrimary.withValues(alpha: 0.85) : AppColors.silver;
    final Color oro = activa ? AppColors.gold : AppColors.muted;
    final Escena? escena = foto;
    final Color fondo = elegida ? skin.primary : AppColors.card;
    return Opacity(
      opacity: activa ? 1 : 0.6,
      child: OctaCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: escena == null ? const EdgeInsets.all(14) : const EdgeInsets.all(13),
        foto: escena,
        fotoClave: fotoClave,
        // La elegida, con el velo de su color: sigue siendo una.
        fotoVelo: elegida ? fondo : null,
        color: elegida ? skin.primary : null,
        border: elegida ? skin.primary : (destacada && activa ? AppColors.gold.withValues(alpha: 0.7) : null),
        onTap: !activa
            ? null
            : () {
                Haptics.seleccion();
                alElegir!();
              },
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: elegida ? Marca.tinta.withValues(alpha: 0.35) : Marca.tinta,
              shape: OctagonBorder(
                  cut: 12, side: BorderSide(color: elegida ? skin.onPrimary : oro.withValues(alpha: 0.8), width: 1.5)),
            ),
            child: Icon(icono, color: elegida ? skin.onPrimary : oro, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            // Con foto, el texto se queda en la parte lisa de la tarjeta.
            child: Padding(
              padding: EdgeInsets.only(right: escena == null ? 0 : 76),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo.toUpperCase(), style: AppTheme.display(size: 17, color: principal)),
              const SizedBox(height: 3),
              Tx(detalle, style: AppTheme.body(size: 12.5, color: secundario)),
              if (nota != null && nota!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Tx(nota!,
                    style: AppTheme.body(
                        size: 12,
                        color: elegida ? skin.onPrimary : (activa ? skin.ink : AppColors.warning),
                        weight: FontWeight.w500)),
              ],
            ]),
            ),
          ),
          const SizedBox(width: 8),
          if (elegida)
            Icon(Icons.check, color: skin.onPrimary, size: 20)
          else if (activa && flecha)
            Icon(Icons.chevron_right, color: AppColors.muted.withValues(alpha: 0.8), size: 20),
        ]),
      ),
    );
  }
}

/// Lo elegido de una lista corta (el gimnasio, el staff): la etiqueta, lo que
/// hay ahora y su precio. Al tocarlo, la hoja con todas las opciones. Sustituye
/// al desplegable de Material, que no era de la casa.
class SelectorDeOpcion<T> extends StatelessWidget {
  final String etiqueta;
  final IconData icono;
  final T valor;
  final List<T> opciones;
  final String Function(T) titulo;
  final String Function(T)? detalle;
  final String Function(T)? precio;
  final ValueChanged<T> alElegir;

  const SelectorDeOpcion({
    super.key,
    required this.etiqueta,
    required this.icono,
    required this.valor,
    required this.opciones,
    required this.titulo,
    required this.alElegir,
    this.detalle,
    this.precio,
  });

  Future<void> _abrir(BuildContext context) async {
    final T? r = await showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            children: [
              Row(children: [
                Icon(icono, color: AppColors.gold, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Tx(etiqueta.toUpperCase(), style: AppTheme.display(size: 20))),
              ]),
              const SizedBox(height: 12),
              for (final T o in opciones) _fila(ctx, o),
            ],
          ),
        ),
      ),
    );
    if (r != null && r != valor) alElegir(r);
  }

  Widget _fila(BuildContext ctx, T o) {
    final bool sel = o == valor;
    final String? d = detalle?.call(o);
    final String? p = precio?.call(o);
    return OctaCard(
      key: Key('opcion-${titulo(o)}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      color: sel ? Color.alphaBlend(AppColors.gold.withValues(alpha: 0.08), AppColors.card) : null,
      border: sel ? AppColors.gold.withValues(alpha: 0.75) : null,
      onTap: () {
        Haptics.seleccion();
        Navigator.of(ctx).pop(o);
      },
      child: Row(children: [
        _Marca(activa: sel),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(titulo(o),
                style: AppTheme.body(
                    size: 14, color: sel ? AppColors.text : AppColors.chalk, weight: FontWeight.w700)),
            if (d != null && d.isNotEmpty) ...[
              const SizedBox(height: 2),
              Tx(d, style: AppTheme.body(size: 12, color: AppColors.muted)),
            ],
          ]),
        ),
        if (p != null && p.isNotEmpty) ...[
          const SizedBox(width: 10),
          Tx(p, style: AppTheme.stat(size: 15, color: AppColors.gold)),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? d = detalle?.call(valor);
    final String? p = precio?.call(valor);
    return OctaCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      onTap: () => _abrir(context),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: Marca.tinta,
            shape: OctagonBorder(cut: 11, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.75), width: 1.5)),
          ),
          child: Icon(icono, color: AppColors.gold, size: 19),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(etiqueta.toUpperCase(), style: AppTheme.label(size: 9.5)),
            const SizedBox(height: 2),
            Tx(titulo(valor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
            if (d != null && d.isNotEmpty)
              Tx(d, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        if (p != null && p.isNotEmpty) ...[
          const SizedBox(width: 8),
          Tx(p, style: AppTheme.stat(size: 14, color: AppColors.gold)),
        ],
        const SizedBox(width: 4),
        const Icon(Icons.unfold_more, color: AppColors.muted, size: 20),
      ]),
    );
  }
}

/// La marca de elegir una entre varias: un octógono, relleno de oro si está
/// elegida. Es el botón de radio de la casa.
class MarcaDeEleccion extends StatelessWidget {
  final bool activa;
  final double lado;
  const MarcaDeEleccion({super.key, required this.activa, this.lado = 18});

  @override
  Widget build(BuildContext context) => _Marca(activa: activa, lado: lado);
}

/// Un paso arriba o abajo: un octógono con menos o más. Siempre 44 de dedo
/// aunque la pieza se vea más pequeña; sin [alPulsar], apagado.
class BotonDePaso extends StatelessWidget {
  final IconData icono;
  final VoidCallback? alPulsar;
  final String ayuda;
  final double lado;

  const BotonDePaso({super.key, required this.icono, required this.alPulsar, required this.ayuda, this.lado = 34});

  @override
  Widget build(BuildContext context) {
    final bool activo = alPulsar != null;
    return Semantics(
      button: true,
      enabled: activo,
      label: traducir(ayuda),
      child: Pressable(
        sonido: Sfx.select,
        onTap: alPulsar,
        child: SizedBox(
          width: lado < 44 ? 44 : lado,
          height: lado < 44 ? 44 : lado,
          child: Center(
            child: Container(
              width: lado,
              height: lado,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: activo ? AppColors.card : Colors.transparent,
                shape: OctagonBorder(
                    cut: lado * 0.29,
                    side: BorderSide(color: activo ? AppColors.gold.withValues(alpha: 0.6) : AppColors.border, width: 1.3)),
              ),
              child: Icon(icono, size: lado >= 40 ? 20 : 16, color: activo ? AppColors.gold : AppColors.faint),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subir o bajar una cantidad (bolsa, personal): la cifra en medio y a los
/// lados dos octógonos con menos y más, en lugar de los círculos de Material.
/// Sin `alMenos` o `alMas` (null), ese lado queda apagado.
class Contador extends StatelessWidget {
  final String valor;
  final VoidCallback? alMenos;
  final VoidCallback? alMas;
  final Key? claveMenos;
  final Key? claveMas;
  final double tamano;
  final Color? color;

  /// Ocupa todo el ancho, con la cifra centrada (la bolsa); si no, tan
  /// estrecho como puede (una fila de personal).
  final bool ancho;

  const Contador({
    super.key,
    required this.valor,
    required this.alMenos,
    required this.alMas,
    this.claveMenos,
    this.claveMas,
    this.tamano = 15,
    this.color,
    this.ancho = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget cifra = Text(valor, style: AppTheme.stat(size: tamano, color: color ?? AppColors.text));
    return Row(mainAxisSize: ancho ? MainAxisSize.max : MainAxisSize.min, children: [
      BotonDePaso(icono: Icons.remove, alPulsar: alMenos, key: claveMenos, ayuda: 'Menos', lado: ancho ? 44 : 34),
      if (ancho)
        Expanded(child: Center(child: cifra))
      else
        ConstrainedBox(constraints: const BoxConstraints(minWidth: 26), child: Center(child: cifra)),
      BotonDePaso(icono: Icons.add, alPulsar: alMas, key: claveMas, ayuda: 'Más', lado: ancho ? 44 : 34),
    ]);
  }
}

/// Los botones de un diálogo, en lugar de los `TextButton` de Material: el que
/// decide, lleno y arriba; el de no hacer nada, en fantasma debajo. Si lo que decide no tiene
/// vuelta atrás (borrar, rendirse), [peligro] lo pinta en rojo. Sin [no], un
/// solo botón a todo el ancho.
class BotonesDeDialogo extends StatelessWidget {
  final String? no;
  final VoidCallback? alNo;
  final String si;
  final VoidCallback? alSi;
  final bool peligro;
  final Key? claveNo;
  final Key? claveSi;

  const BotonesDeDialogo({
    super.key,
    this.no,
    this.alNo,
    required this.si,
    required this.alSi,
    this.peligro = false,
    this.claveNo,
    this.claveSi,
  });

  @override
  Widget build(BuildContext context) {
    final Widget decide = CtaButton(
      key: claveSi,
      label: si,
      height: 46,
      color: peligro ? AppColors.danger : null,
      onColor: peligro ? Colors.white : null,
      onPressed: alSi,
    );
    if (no == null) return SizedBox(width: double.infinity, child: decide);
    final Widget atras = GhostButton(key: claveNo, label: no!, height: 46, onPressed: alNo);
    // Siempre uno encima del otro, el que decide arriba: dentro de un diálogo
    // no se sabe el ancho de antemano (el diálogo se mide por dentro) y nunca
    // hay que encoger la letra de un botón para que quepa.
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      decide,
      const SizedBox(height: 8),
      atras,
    ]);
  }
}

/// El interruptor de la casa, en lugar del `Switch` de Material: una cinta
/// inclinada con una pieza de corte que se desliza. Encendido, del color de
/// tu promotora. Sin `alCambiar` (null) queda apagado y no responde.
class Interruptor extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const Interruptor({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final bool activo = onChanged != null;
    final Duration d = AppMotion.of(context, AppMotion.quick);
    final Color pista = value ? skin.primary : AppColors.surface;
    final Color borde = value ? skin.primary : (activo ? AppColors.borderStrong : AppColors.border);
    return Semantics(
      toggled: value,
      enabled: activo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: activo
            ? () {
                Haptics.seleccion();
                onChanged!(!value);
              }
            : null,
        // 48 de alto para el dedo; la pieza que se ve es más baja.
        child: SizedBox(
          width: 56,
          height: 48,
          child: Center(
            child: Opacity(
              opacity: activo ? 1 : 0.4,
              child: AnimatedContainer(
                duration: d,
                curve: AppMotion.enter,
                width: 50,
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: ShapeDecoration(
                  color: pista,
                  shape: CintaBorder(caida: 6, side: BorderSide(color: borde, width: 1.4)),
                ),
                child: AnimatedAlign(
                  duration: d,
                  curve: AppMotion.enter,
                  alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 18,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: value ? skin.onPrimary : AppColors.muted,
                      shape: const CorteBorder(cut: 4),
                    ),
                    child: value ? Icon(Icons.check, size: 12, color: skin.primary) : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La casilla de marcar varias (qué entrenar): la pieza con el corte de las
/// tarjetas, rellena del color de tu promotora al marcarla.
class CasillaDeMarca extends StatelessWidget {
  final bool marcada;
  final bool activa;
  final double lado;
  const CasillaDeMarca({super.key, required this.marcada, this.activa = true, this.lado = 18});

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    return Container(
      width: lado,
      height: lado,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: marcada ? skin.primary : Colors.transparent,
        shape: CorteBorder(
            cut: lado * 0.32,
            side: BorderSide(
                color: marcada ? skin.primary : (activa ? AppColors.muted : AppColors.border), width: 1.5)),
      ),
      child: marcada ? Icon(Icons.check, size: lado * 0.75, color: skin.onPrimary) : null,
    );
  }
}

class _Marca extends StatelessWidget {
  final bool activa;
  final double lado;
  const _Marca({required this.activa, this.lado = 18});

  @override
  Widget build(BuildContext context) => Container(
        width: lado,
        height: lado,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          gradient: activa ? Marca.metal : null,
          shape: OctagonBorder(
              cut: lado * 0.3,
              side: BorderSide(color: activa ? Marca.tinta : AppColors.muted, width: activa ? 1.2 : 1.5)),
        ),
        child: activa ? Icon(Icons.check, size: lado * 0.7, color: Marca.tinta) : null,
      );
}

/// Tarjeta con rótulo: barra inclinada, título y cuerpo debajo. Es el chasis de
/// las decisiones, las ofertas y los paneles.
class PanelCard extends StatelessWidget {
  final String etiqueta;
  final Color? acento;
  final IconData? icono;
  final String? extra;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  /// Una banda de foto bajo la cabecera: la escena de lo que cuenta el panel.
  final Escena? foto;
  final Object fotoClave;

  /// El alto de la banda de foto: más baja donde lo de debajo tiene que verse
  /// sin deslizar (el entrenamiento del Inicio).
  final double fotoAlto;

  const PanelCard({
    super.key,
    required this.etiqueta,
    required this.children,
    this.acento,
    this.icono,
    this.extra,
    this.trailing,
    this.margin = const EdgeInsets.only(bottom: AppSpace.md),
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 14),
    this.foto,
    this.fotoClave = 0,
    this.fotoAlto = 92,
  });

  @override
  Widget build(BuildContext context) {
    final Color c = acento ?? AppTheme.skin.ink;
    return Padding(
      padding: margin,
      child: Container(
        decoration: AppTheme.panel(border: Color.alphaBlend(c.withValues(alpha: 0.34), AppColors.border)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // La cabecera, en su banda: se lee de qué va sin buscarlo.
            CustomPaint(
              painter: _BandaDePanel(c),
              child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 9, 13, 9),
              child: Row(children: [
                SlashMark(color: c, width: 7, height: 15),
                const SizedBox(width: 3),
                SlashMark(color: c.withValues(alpha: 0.45), width: 3, height: 15),
                const SizedBox(width: 8),
                if (icono != null) ...[
                  Icon(icono, color: c, size: 16),
                  const SizedBox(width: 7),
                ],
                // Sin cifra a la derecha, el título usa todo el ancho; con ella,
                // hasta tres quintos (antes, solo la mitad: se cortaba).
                Flexible(
                  flex: extra != null ? 3 : 1,
                  fit: extra != null ? FlexFit.loose : FlexFit.tight,
                  child: Tx(etiqueta.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 13.5, color: Color.lerp(c, Colors.white, 0.25), spacing: 0.8)),
                ),
                if (extra != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Tx(extra!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppTheme.label(size: 10)),
                  ),
                ],
                // Lo de la derecha se queda con lo suyo y nunca empuja fuera.
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  ConstrainedBox(constraints: const BoxConstraints(maxWidth: 190), child: trailing!),
                ],
              ]),
              ),
            ),
            if (foto case final Escena e)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 1), child: BandaDeFoto(e, clave: fotoClave, alto: fotoAlto)),
            Padding(
              padding: padding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botón principal, el de Draft to Glory: bloque de lados rectos con la esquina
/// inferior derecha cortada, que se oscurece al pulsarlo. Relleno del color de la
/// promotora, salvo que se pida otro.
class CtaButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? onColor;
  final double height;
  final Sfx sonido;

  /// Lleva a la pantalla siguiente: flecha detrás del texto.
  final bool siguiente;

  const CtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.onColor,
    this.height = 58,
    this.sonido = Sfx.confirm,
    this.siguiente = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final Color fondo = onPressed == null ? AppColors.card : (color ?? skin.primary);
    final Color tinta = onPressed == null ? AppColors.muted : (onColor ?? skin.onPrimary);
    final OutlinedBorder forma = CintaBorder(
        caida: (height * 0.2).clamp(6, 12),
        side: BorderSide(color: onPressed == null ? AppColors.border : Marca.tinta, width: onPressed == null ? 1 : 1.5));
    // Se oscurece al apoyar el dedo (AlApoyar), no cuando el reconocedor de
    // toques se decide: en una lista eso eran 100 ms más 200 de fundido.
    return SizedBox(
      height: height,
      child: AlApoyar(
        activo: onPressed != null,
        builder: (context, abajo, _) => Material(
        type: MaterialType.transparency,
        child: CustomPaint(
          foregroundPainter: onPressed == null
              ? null
              : _CantosDeCinta((height * 0.2).clamp(6, 12), tinta.withValues(alpha: 0.55)),
          child: Ink(
          decoration: ShapeDecoration(
            color: onPressed == null ? fondo : null,
            gradient: onPressed == null
                ? null
                : AppTheme.relieve(
                    abajo ? Color.alphaBlend(Colors.black.withValues(alpha: 0.22), fondo) : fondo, height),
            shape: forma,
          ),
          child: InkWell(
          customBorder: forma,
          onTap: onPressed == null
              ? null
              : () {
                  sfx(sonido);
                  onPressed!();
                },
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 3),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, color: tinta, size: 19),
                    const SizedBox(width: 9),
                  ],
                  Tx(label.toUpperCase(),
                      maxLines: 1,
                      style: AppTheme.display(size: 18, color: tinta, spacing: 1.2)),
                  if (siguiente) ...[
                    const SizedBox(width: 9),
                    Icon(Icons.arrow_forward_rounded, color: tinta, size: 18),
                  ],
                ]),
              ),
            ),
          ),
        ),
        ),
        ),
        ),
      ),
    );
  }
}

/// Una opción de una decisión: una franja con su letra y la frase entera al
/// lado, a varias líneas y sin encoger la letra. Antes eran botones de una
/// línea en mayúsculas y las frases largas se quedaban diminutas.
class BotonDeOpcion extends StatelessWidget {
  final String texto;

  /// 0, 1, 2 → A, B, C. -1, sin letra.
  final int indice;
  final VoidCallback? onPressed;
  final Color? color;

  /// La que se ofrece primero cuando no dan lo mismo: rellena.
  final bool destacado;

  const BotonDeOpcion({
    super.key,
    required this.texto,
    required this.onPressed,
    this.indice = -1,
    this.color,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color acento = color ?? AppTheme.skin.ink;
    final Color claro = Color.lerp(acento, Colors.white, 0.18)!;
    final Color hondo = Color.lerp(acento, Colors.black, 0.18)!;
    final bool conLetra = indice >= 0;
    return AlApoyar(
      activo: onPressed != null,
      builder: (context, abajo, _) {
        // Pulsado se llena entero del color: se ve bajo el dedo cuál se ha tocado.
        final bool lleno = destacado || abajo;
        final Color tinta = lleno ? AppColors.bg : AppColors.text;
        final OutlinedBorder forma = CorteBorder(
            cut: AppCut.button, side: BorderSide(color: lleno ? claro : acento.withValues(alpha: 0.8), width: 1.5));
        return Transform.scale(
          scale: abajo ? 0.98 : 1,
          child: Material(
            type: MaterialType.transparency,
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: forma),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: lleno
                        ? [claro, acento]
                        : [Color.alphaBlend(acento.withValues(alpha: 0.16), AppColors.cardHigh), AppColors.cardHigh],
                  ),
                ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(shape: forma),
                  child: InkWell(
                    splashFactory: NoSplash.splashFactory,
                    highlightColor: Colors.transparent,
                    onTap: onPressed == null
                        ? null
                        : () {
                            sfx(Sfx.tap);
                            onPressed!();
                          },
                    child: Stack(children: [
                      if (conLetra)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: 50,
                          child: CustomPaint(
                            painter: _FranjaDeLetra(lleno ? [AppColors.bg, AppColors.bg] : [claro, hondo]),
                            child: Align(
                              alignment: const Alignment(-0.25, 0),
                              child: Text(String.fromCharCode(65 + indice),
                                  textScaler: TextScaler.noScaling,
                                  style: AppTheme.display(size: 26, color: lleno ? claro : AppColors.bg)),
                            ),
                          ),
                        ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 64),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(conLetra ? 60 : 16, 13, 10, 13),
                          child: Row(children: [
                            Expanded(
                              child: Tx(texto,
                                  style: AppTheme.body(size: 16, color: tinta, weight: FontWeight.w700, height: 1.32)),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.arrow_forward, size: 20, color: lleno ? AppColors.bg : acento),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// La franja de la letra, con el canto de la derecha inclinado como las cintas.
class _FranjaDeLetra extends CustomPainter {
  final List<Color> colores;
  const _FranjaDeLetra(this.colores);

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(s.width, 0)
        ..lineTo(s.width - 10, s.height)
        ..lineTo(0, s.height)
        ..close(),
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colores)
            .createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(_FranjaDeLetra o) => o.colores[0] != colores[0] || o.colores[1] != colores[1];
}

/// Botón secundario: superficie neutra y filo discreto.
class GhostButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;
  final Color? color;

  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 50,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color tinta = onPressed == null ? AppColors.faint : (color ?? AppColors.text);
    final OutlinedBorder forma = CintaBorder(
        caida: (height * 0.2).clamp(6, 11),
        side: BorderSide(
            color: onPressed == null ? AppColors.border : (color?.withValues(alpha: 0.6) ?? AppColors.borderStrong),
            width: 1.5));
    return SizedBox(
      height: height,
      child: AlApoyar(
        activo: onPressed != null,
        builder: (context, abajo, _) => Material(
        type: MaterialType.transparency,
        child: Ink(
          // Pulsado: más luz y el filo encendido con el color del texto, para
          // que se note bajo el dedo (antes apenas cambiaba un tono).
          decoration: ShapeDecoration(
              color: abajo ? AppColors.cardHigh : AppColors.surface.withValues(alpha: 0.92),
              shape: abajo ? forma.copyWith(side: BorderSide(color: tinta.withValues(alpha: 0.8), width: 1.5)) : forma),
          child: InkWell(
          customBorder: forma,
          onTap: onPressed == null
              ? null
              : () {
                  sfx(Sfx.tap);
                  onPressed!();
                },
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, color: tinta, size: 17),
                    const SizedBox(width: 8),
                  ],
                  Tx(label.toUpperCase(),
                      maxLines: 1,
                      style: AppTheme.display(size: 15, color: tinta, spacing: 1, weight: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        ),
        ),
        ),
      ),
    );
  }
}

/// Fila de menú con la línea de color en el lado, como en BeStar Football.
class FilaLinea extends StatelessWidget {
  final String titulo;
  final String? detalle;
  final IconData? icono;
  final Color? color;
  final Color? colorDetalle;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  /// Lo de la derecha, antes de la flecha: una cifra, un récord.
  final Widget? trailing;

  const FilaLinea({
    super.key,
    required this.titulo,
    required this.onTap,
    this.detalle,
    this.icono,
    this.color,
    this.colorDetalle,
    this.margin = const EdgeInsets.only(bottom: 8),
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? AppTheme.skin.ink;
    return Padding(
      padding: margin,
      child: AlApoyar(
        activo: onTap != null,
        builder: (context, abajo, _) => Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: ShapeDecoration(
              color: abajo ? AppColors.cardHigh : AppColors.card,
              shape: const CorteBorder(side: BorderSide(color: AppColors.border))),
          child: CustomPaint(
          painter: _LineaDeFila(c),
          child: InkWell(
          customBorder: const CorteBorder(),
          onTap: onTap == null
              ? null
              : () {
                  sfx(Sfx.tap);
                  onTap!();
                },
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(19, 12, 12, 12),
            child: Row(children: [
              if (icono != null) ...[
                Icon(icono, color: c, size: 22),
                const SizedBox(width: 13),
              ],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(titulo.toUpperCase(), style: AppTheme.display(size: 17)),
                  if (detalle != null) ...[
                    const SizedBox(height: 1),
                    Tx(detalle!, style: AppTheme.body(size: 12.5, color: colorDetalle ?? AppColors.muted)),
                  ],
                ]),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
              const SizedBox(width: 8),
              if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.muted, size: 22),
            ]),
          ),
        ),
        ),
        ),
        ),
      ),
    );
  }
}

/// Etiqueta pequeña de estado o dato.
class TagChip extends StatelessWidget {
  final String texto;
  final Color color;
  final IconData? icono;
  final bool relleno;

  const TagChip(this.texto, {super.key, this.color = AppColors.silver, this.icono, this.relleno = false});

  @override
  Widget build(BuildContext context) {
    final Color tinta = relleno ? AppColors.bg : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9.5, vertical: 3),
      decoration: ShapeDecoration(
        color: relleno ? color : color.withValues(alpha: 0.13),
        shape: CintaBorder(caida: 5, side: relleno ? BorderSide.none : BorderSide(color: color.withValues(alpha: 0.55))),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icono != null) ...[
          Icon(icono, color: tinta, size: 11),
          const SizedBox(width: 4),
        ],
        // Un texto largo ("Esquina: Tu Hermano (Amateur)") no puede salirse.
        Flexible(
          child: Tx(texto,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 10, color: tinta)),
        ),
      ]),
    );
  }
}

/// Puesto en el ranking. El campeón va en oro con el cinturón; es lo primero
/// que se busca con la vista.
class RankBadge extends StatelessWidget {
  final int rank;
  final double height;

  const RankBadge(this.rank, {super.key, this.height = 34});

  @override
  Widget build(BuildContext context) {
    final bool campeon = rank == 0;
    final bool sinRanking = rank > 15;
    final Color fondo = campeon
        ? AppColors.gold
        : (sinRanking ? AppColors.cardHigh : AppTheme.skin.primary);
    final Color tinta = campeon
        ? AppColors.bg
        : (sinRanking ? AppColors.silver : AppTheme.skin.onPrimary);
    return Transform(
      transform: Matrix4.skewX(-0.2),
      alignment: Alignment.center,
      child: Container(
        height: height,
        constraints: BoxConstraints(minWidth: height * 1.25),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        color: fondo,
        child: Transform(
          transform: Matrix4.skewX(0.2),
          alignment: Alignment.center,
          child: campeon
              ? Icon(Icons.emoji_events, color: tinta, size: height * 0.58)
              : Tx(sinRanking ? '–' : '#$rank',
                  style: AppTheme.stat(size: height * 0.5, color: tinta)),
        ),
      ),
    );
  }
}

/// Resultado de una pelea: V, D o E, con forma y color.
///
/// Aquí salían las letras en inglés: W, L y D. Esa D era "draw" (empate), pero
/// en un juego en español se lee "derrota", y un empate parecía una derrota en
/// el historial.
class ResultMark extends StatelessWidget {
  final String resultado; // 'W', 'L', 'D' o 'NC'
  final double size;

  const ResultMark(this.resultado, {super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final bool v = resultado == 'W';
    final bool d = resultado == 'L';
    final Color c = v ? AppColors.success : (d ? AppColors.danger : AppColors.muted);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: v ? c : c.withValues(alpha: 0.16),
        shape: CorteBorder(
            cut: size * 0.22,
            side: v ? BorderSide.none : BorderSide(color: c.withValues(alpha: 0.65))),
      ),
      // Las iniciales: victoria, derrota y empate; en inglés, W, L y D.
      child: Tx(resultado == 'NC' ? 'NC' : (appLang == 'en' ? (v ? 'W' : (d ? 'L' : 'D')) : (v ? 'V' : (d ? 'D' : 'E'))),
          style: AppTheme.stat(size: size * (resultado == 'NC' ? 0.4 : 0.56), color: v ? AppColors.bg : c)),
    );
  }
}

/// Las últimas peleas de un vistazo, de más antigua a más reciente.
class FormStrip extends StatelessWidget {
  final List<FightRecord> historial;
  final int cuantas;
  final double size;

  const FormStrip(this.historial, {super.key, this.cuantas = 5, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final recientes = historial.take(cuantas).toList().reversed.toList();
    if (recientes.isEmpty) return const SizedBox.shrink();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (int i = 0; i < recientes.length; i++) ...[
        if (i > 0) const SizedBox(width: 3),
        ResultMark(recientes[i].result, size: size),
      ],
    ]);
  }
}

/// Medidor con rótulo: fatiga, moral.
class MiniMeter extends StatelessWidget {
  final String label;
  final String valor;
  final double fraccion;
  final Color color;
  final IconData? icono;

  /// Explica qué es, al tocarlo.
  final VoidCallback? alTocar;

  const MiniMeter({
    super.key,
    required this.label,
    required this.valor,
    required this.fraccion,
    required this.color,
    this.icono,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final Widget medidor = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        if (icono != null) ...[
          Icon(icono, color: color, size: 13),
          const SizedBox(width: 5),
        ],
        Expanded(
          child: Tx(label.toUpperCase(),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 10)),
        ),
        Tx(valor, style: AppTheme.stat(size: 14, color: color)),
      ]),
      const SizedBox(height: 5),
      GlowBar(value: fraccion, color: color, height: 6),
    ]);
    return alTocar == null
        ? medidor
        : Semantics(button: true, child: MarcaAlApoyar(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: alTocar, child: medidor)));
  }
}

/// Fila de atributo: nombre, barra y número.
class StatLine extends StatelessWidget {
  final String label;
  final int valor;
  final int techo;
  final Color? color;

  const StatLine(this.label, this.valor, {super.key, this.techo = 100, this.color});

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? tierColor(valor);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        SizedBox(
          width: 108,
          child: Tx(label,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ),
        Expanded(child: GlowBar(value: valor / 100, color: c, height: 7, mark: techo < 100 ? techo / 100 : null)),
        const SizedBox(width: 10),
        SizedBox(
          width: 26,
          child: Tx('$valor', textAlign: TextAlign.right, style: AppTheme.stat(size: 15, color: c)),
        ),
      ]),
    );
  }
}

/// Color de un nivel de habilidad.
Color tierColor(int v) {
  if (v >= 86) return AppColors.gold;
  if (v >= 76) return AppColors.success;
  if (v >= 66) return AppColors.chalk;
  if (v >= 56) return AppColors.silver;
  return AppColors.muted;
}

/// Iniciales del peleador en un octógono, a falta de foto.
class FighterMark extends StatelessWidget {
  final String nombre;
  final Color color;
  final double size;

  /// La cara del peleador (las fotos de las apps) en vez de las iniciales.
  final bool foto;

  const FighterMark(this.nombre, {super.key, required this.color, this.size = 54, this.foto = false});

  String get _iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  /// Como el emblema del juego: marco de oro con su raya de tinta y, dentro,
  /// grafito con la luz del foco arriba y un toque del color de quien es.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: EdgeInsets.all(size * 0.08),
      decoration: ShapeDecoration(
        gradient: Marca.metal,
        shape: OctagonBorder(
            cut: size * 0.29, side: BorderSide(color: Marca.tinta, width: math.max(1.2, size * 0.03))),
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.7),
            radius: 1.1,
            colors: [Color.alphaBlend(color.withValues(alpha: 0.22), const Color(0xFF34343A)), const Color(0xFF0E0E10)],
          ),
          shape: OctagonBorder(
              cut: size * 0.25, side: BorderSide(color: Marca.tinta, width: math.max(1.0, size * 0.025))),
        ),
        child: foto ? _cara(context) : _letras(),
      ),
    );
  }

  /// Las iniciales como el nombre del logo: cursiva gruesa con su contorno,
  /// centradas por su tinta y no por su caja (la cursiva las echa a la derecha
  /// y la altura de línea de Oswald, arriba).
  Widget _letras() {
    final double fs = size * 0.38;
    final TextStyle estilo = AppTheme.display(size: fs, spacing: 0);
    final TextPainter tp = TextPainter(
      text: TextSpan(text: _iniciales, style: estilo),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final List<String> letras = _iniciales.characters.toList();
    double izq = double.infinity, der = -double.infinity, arriba = double.infinity, abajo = -double.infinity;
    int i = 0;
    for (final String l in letras) {
      final double x = tp.getOffsetForCaret(TextPosition(offset: i), Rect.zero).dx;
      final double siguiente = tp.getOffsetForCaret(TextPosition(offset: i + l.length), Rect.zero).dx;
      // Sin medir: como una letra recta de su ancho, con la cursiva.
      final (double, double, double, double) t =
          _tintaDeOswald[l] ?? (0.06, (siguiente - x) / fs + 0.14, 0.075, 0.885);
      izq = math.min(izq, x + t.$1 * fs);
      der = math.max(der, x + t.$2 * fs);
      arriba = math.min(arriba, t.$3 * fs);
      abajo = math.max(abajo, t.$4 * fs);
      i += l.length;
    }
    final Offset desvio = Offset(tp.width / 2 - (izq + der) / 2, tp.height / 2 - (arriba + abajo) / 2);
    tp.dispose();
    return MediaQuery.withNoTextScaling(
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: Transform.translate(
          offset: desvio,
          child: TituloMarca(_iniciales, size: fs, color: Colors.white, spacing: 0, maxLines: 1),
        ),
      ),
    );
  }

  /// La foto es de medio cuerpo: se acerca a la cara.
  Widget _cara(BuildContext context) {
    final double lado = size * 0.85;
    return ClipPath(
      clipper: ShapeBorderClipper(shape: OctagonBorder(cut: size * 0.25)),
      child: SizedBox.expand(
        child: Transform.scale(
          scale: 1.55,
          alignment: const Alignment(0, -0.78),
          child: imagenDeApp(context, rutaDeCaraDePeleador(nombre),
              ancho: lado * 1.55, alto: lado * 1.55, siFalta: Center(child: _letras())),
        ),
      ),
    );
  }
}

/// Mensaje de pantalla vacía o de estado: dice qué pasa y qué hacer.
class EmptyNote extends StatelessWidget {
  final IconData icono;
  final String texto;

  const EmptyNote({super.key, required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    // El hueco vacío también lleva la marca: el icono en el octógono del
    // emblema, apagado, y el texto a una medida que se lee de un vistazo.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: Marca.tinta,
            shape: OctagonBorder(cut: 14, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3), width: 1.5)),
          ),
          child: Icon(icono, color: AppColors.gold.withValues(alpha: 0.65), size: 22),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Tx(texto, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.muted, height: 1.4)),
        ),
      ]),
    );
  }
}

/// Lámina del cartel: dos bloques de color con su luz (claro arriba, hondo
/// abajo), un corte en diagonal, franjas finas paralelas a él y los rayos que
/// salen del centro.
class _CartelPainter extends CustomPainter {
  final Color izquierda;
  final Color derecha;

  const _CartelPainter(this.izquierda, this.derecha);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    const double caida = _kCaidaDelCartel;
    final double medio = w / 2;
    final Rect todo = Offset.zero & size;
    // Los rayos llegan lejos: que no pinten encima de la franja del título.
    canvas.clipRect(todo);
    Paint lado(Color c) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(c, Colors.white, 0.10)!, Color.lerp(c, Colors.black, 0.45)!],
      ).createShader(todo);
    final Path izq = Path()
      ..moveTo(0, 0)
      ..lineTo(medio + caida, 0)
      ..lineTo(medio - caida, h)
      ..lineTo(0, h)
      ..close();
    final Path der = Path()
      ..moveTo(medio + caida, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(medio - caida, h)
      ..close();
    canvas.drawPath(izq, lado(izquierda));
    canvas.drawPath(der, lado(derecha));
    // Las franjas de velocidad, paralelas al corte.
    final Paint franja = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1.2;
    final double dx = caida * 2;
    canvas.drawPoints(PointMode.lines, [
      for (double x = -dx; x < w + dx; x += 9) ...[Offset(x + dx / 2, 0), Offset(x - dx / 2, h)],
    ], franja);
    // Los rayos salen de donde se cruzan.
    Marca.rayos(canvas, Offset(medio, h * 0.5), w, Colors.white.withValues(alpha: 0.06), cuantos: 20);
    // Viñeta: los bordes, más hondos.
    canvas.drawRect(
      todo,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Colors.black.withValues(alpha: 0), Colors.black.withValues(alpha: 0.35)],
        ).createShader(todo),
    );
  }

  @override
  bool shouldRepaint(covariant _CartelPainter old) =>
      old.izquierda != izquierda || old.derecha != derecha;
}

/// La raya de oro que parte el cartel: encima de las caras.
class _RayaDelCartel extends CustomPainter {
  const _RayaDelCartel();

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height, medio = size.width / 2;
    const double caida = _kCaidaDelCartel;
    final Offset arriba = Offset(medio + caida, 0), abajo = Offset(medio - caida, h);
    canvas.drawLine(
      arriba,
      abajo,
      Paint()
        ..color = Marca.tinta
        ..strokeWidth = 9,
    );
    canvas.drawLine(
      arriba,
      abajo,
      Paint()
        ..shader = Marca.metal.createShader(Rect.fromLTWH(medio - caida, 0, caida * 2, h))
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _RayaDelCartel old) => false;
}

/// Cuánto se inclina la raya del cartel, en puntos a cada lado del centro.
const double _kCaidaDelCartel = 26;

/// Una esquina del cartel.
class _Esquina extends StatelessWidget {
  final Fighter f;
  final Color tinta;
  final bool derecha;
  final double grande;
  final String? chapa;

  const _Esquina({required this.f, required this.tinta, required this.derecha, required this.grande, this.chapa});

  @override
  Widget build(BuildContext context) {
    final partes = f.name.trim().split(RegExp(r'\s+'));
    final String apellido = partes.length > 1 ? partes.sublist(1).join(' ') : partes.first;
    final String nombre = partes.length > 1 ? partes.first : '';
    return Column(
      crossAxisAlignment: derecha ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (nombre.isNotEmpty)
          Tx(nombre.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.display(
                  size: grande * 0.55, color: tinta.withValues(alpha: 0.82), weight: FontWeight.w500)),
        // Un apellido de una sola palabra no se parte ("NURLANO / VICH"): se
        // encoge hasta caber. Uno compuesto va en dos líneas, cada una entera.
        for (final linea in _lineasDelApellido(apellido.trim()))
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: derecha ? Alignment.centerRight : Alignment.centerLeft,
            child: Tx(linea.toUpperCase(),
                maxLines: 1,
                softWrap: false,
                style: AppTheme.display(size: grande, color: tinta, spacing: 0.3).copyWith(height: 1.05)),
          ),
        const SizedBox(height: 6),
        // El país y el récord, en su cinta oscura: se leen sobre cualquier color.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: ShapeDecoration(color: Marca.tinta.withValues(alpha: 0.62), shape: const CintaBorder(caida: 6)),
          child: Tx(chapa ?? '${f.pais.isEmpty ? '' : '${codigoDePais(f.pais)}  '}${f.wins}-${f.losses}-${f.draws}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.stat(size: grande * 0.58, color: Colors.white)),
        ),
      ],
    );
  }
}

/// Un apellido en una línea, o en dos lo más parejas posible si es compuesto y
/// largo.
List<String> _lineasDelApellido(String apellido) {
  final List<String> p = apellido.split(RegExp(r'\s+'));
  if (p.length < 2 || apellido.length <= 9) return [apellido];
  int corte = 1, mejor = 1 << 20;
  for (int i = 1; i < p.length; i++) {
    final int a = p.take(i).join(' ').length, b = p.skip(i).join(' ').length;
    final int larga = a > b ? a : b;
    if (larga < mejor) {
      mejor = larga;
      corte = i;
    }
  }
  return [p.take(corte).join(' '), p.skip(corte).join(' ')];
}

/// EL momento del juego: el cartel de la pelea. Tú contra él, con la fecha.
class FightPoster extends StatelessWidget {
  final Fighter tu;
  final Fighter rival;
  final String cabecera;
  final String? pie;
  final Color? acento;
  final double grande;
  final Widget? trailing;

  /// En vez del récord del otro, cuando aún no hay otro (un sorteo).
  final String? chapaDelRival;

  const FightPoster({
    this.chapaDelRival,
    super.key,
    required this.tu,
    required this.rival,
    required this.cabecera,
    this.pie,
    this.acento,
    this.grande = 21,
    this.trailing,
  });

  static Color _fondo(Color c) => Color.alphaBlend(Colors.black.withValues(alpha: 0.30), c);

  static Color _tinta(Color c) => c.computeLuminance() > 0.45 ? AppColors.bg : Colors.white;

  @override
  Widget build(BuildContext context) {
    final Color izquierda = _fondo(acento ?? AppTheme.skin.primary);
    final Color derecha = _fondo(AppTheme.rival);
    final Widget franjaDeArriba = Container(
      padding: const EdgeInsets.fromLTRB(14, 7, 12, 7),
      decoration: BoxDecoration(
        color: Marca.tinta,
        border: Border(bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.7), width: 1.2)),
      ),
      child: Row(children: [
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(right: 8),
          decoration: const ShapeDecoration(color: AppColors.gold, shape: OctagonBorder(cut: 1.8)),
        ),
        Expanded(
          child: Tx(cabecera.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label(size: 10, color: AppColors.gold)),
        ),
        if (trailing != null) trailing!,
      ]),
    );
    return Container(
      foregroundDecoration: ShapeDecoration(
          shape: CorteBorder(cut: AppCut.hero, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.85), width: 1.5))),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: CorteBorder(cut: AppCut.hero)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          franjaDeArriba,
          CustomPaint(
            painter: _CartelPainter(izquierda, derecha),
            child: Stack(clipBehavior: Clip.hardEdge, children: [
              // Las iniciales de cada uno, enormes y apagadas, en su lado: el
              // cartel tiene cuerpo sin fotos que no son de ellos.
              Positioned.fill(child: _IniciasDeFondo(f: tu, derecha: false, grande: grande)),
              Positioned.fill(child: _IniciasDeFondo(f: rival, derecha: true, grande: grande)),
              const Positioned.fill(child: CustomPaint(painter: _RayaDelCartel())),
              Padding(
                padding: EdgeInsets.fromLTRB(14, grande * 0.6, 14, grande * 0.6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: _Esquina(f: tu, tinta: _tinta(izquierda), derecha: false, grande: grande)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _InsigniaVs(lado: (grande * 2.1).clamp(40, 60)),
                  ),
                  Expanded(child: _Esquina(f: rival, tinta: _tinta(derecha), derecha: true, grande: grande, chapa: chapaDelRival)),
                ]),
              ),
            ]),
          ),
          if (pie != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Marca.tinta,
                border: Border(top: BorderSide(color: AppColors.gold.withValues(alpha: 0.5))),
              ),
              child: Tx(pie!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTheme.body(size: 12, color: Colors.white, weight: FontWeight.w600)),
            ),
        ]),
      ),
    );
  }
}

/// El «VS» del cartel: en el octógono de oro del emblema.
class _InsigniaVs extends StatelessWidget {
  final double lado;
  const _InsigniaVs({required this.lado});

  @override
  Widget build(BuildContext context) => Container(
        width: lado,
        height: lado,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A1D1F), Marca.tinta],
          ),
          shape: OctagonBorder(cut: lado * 0.29, side: const BorderSide(color: AppColors.gold, width: 2)),
          shadows: const [BoxShadow(color: Color(0x99000000), offset: Offset(0, 3))],
        ),
        child: Tx('VS', style: AppTheme.display(size: lado * 0.38, spacing: 0.5, color: AppColors.gold)),
      );
}

/// Las iniciales de un peleador, enormes y apagadas, en el borde de su lado.
class _IniciasDeFondo extends StatelessWidget {
  final Fighter f;
  final bool derecha;
  final double grande;
  const _IniciasDeFondo({required this.f, required this.derecha, required this.grande});

  @override
  Widget build(BuildContext context) {
    final List<String> p = f.name.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    final String ini = p.isEmpty ? '' : (p.length == 1 ? p.first[0] : p.first[0] + p.last[0]).toUpperCase();
    return Align(
      alignment: derecha ? Alignment.bottomRight : Alignment.bottomLeft,
      child: FractionalTranslation(
        translation: Offset(derecha ? 0.12 : -0.12, 0.22),
        child: Text(ini,
            maxLines: 1,
            softWrap: false,
            style: AppTheme.display(size: grande * 4.2, color: Colors.white.withValues(alpha: 0.07), spacing: -2)
                .copyWith(height: 1)),
      ),
    );
  }
}

/// Una cifra de cada esquina, con la barra del que manda iluminada. `maximo` es
/// la escala: sin él, cada fila se mide contra su propia cifra mayor.
class DuelRow extends StatelessWidget {
  final String label;
  final int a;
  final int b;
  final int? maximo;

  const DuelRow(this.label, this.a, this.b, {super.key, this.maximo});

  @override
  Widget build(BuildContext context) {
    final bool ganaA = a > b;
    final bool ganaB = b > a;
    final int tope = maximo ?? (a > b ? a : b);
    double parte(int v) => v <= 0 || tope <= 0 ? 0.0 : (v / tope).clamp(0.03, 1.0);
    // Cada barra sobre su carril; la de quien gana, encendida; la otra, a medias.
    Widget barra(double p, Color color, bool gana, Alignment hacia) => Container(
          height: 6,
          color: Colors.white.withValues(alpha: 0.06),
          alignment: hacia,
          child: FractionallySizedBox(
            widthFactor: p,
            heightFactor: 1,
            child: ColoredBox(color: color.withValues(alpha: gana ? 1 : (a == b ? 0.7 : 0.38))),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: barra(parte(a), AppTheme.skin.ink, ganaA, Alignment.centerRight)),
        const SizedBox(width: 4),
        SizedBox(
          width: 28,
          child: Tx('$a',
              textAlign: TextAlign.right,
              style: AppTheme.stat(size: 14, color: ganaA ? AppColors.text : AppColors.muted)),
        ),
        SizedBox(
          width: 76,
          child: Tx(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label(size: 9.5)),
        ),
        SizedBox(
          width: 28,
          child: Tx('$b', style: AppTheme.stat(size: 14, color: ganaB ? AppColors.text : AppColors.muted)),
        ),
        const SizedBox(width: 4),
        Expanded(child: barra(parte(b), AppTheme.rival, ganaB, Alignment.centerLeft)),
      ]),
    );
  }
}

class TaleOfTheTape extends StatelessWidget {
  final Fighter tu;
  final Fighter rival;

  /// Solo lo esencial, para que una oferta no empuje la página.
  final bool compacta;

  /// Lo que pesa cada uno en la jaula, si ya ha habido pesaje.
  final double? pesoTu;
  final double? pesoRival;

  /// En un ring no cuentan ni la lucha ni las sumisiones.
  final bool dePie;

  const TaleOfTheTape({
    super.key,
    required this.tu,
    required this.rival,
    this.compacta = false,
    this.dePie = false,
    this.pesoTu,
    this.pesoRival,
  });

  @override
  Widget build(BuildContext context) {
    Widget fila(String label, int a, int b) => DuelRow(label, a, b, maximo: 100);
    String kilos(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')} kg';
    final double? a = pesoTu, b = pesoRival;
    // Una fila de texto: lo que es más (el peso, la envergadura) se ilumina.
    Widget texto(String label, String x, String y, {bool xMas = false, bool yMas = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(
              child: Tx(x,
                  textAlign: TextAlign.right,
                  style: AppTheme.stat(size: 14, color: xMas ? AppColors.text : AppColors.muted)),
            ),
            SizedBox(
              width: 76,
              child: Tx(label, textAlign: TextAlign.center, style: AppTheme.label(size: 9.5)),
            ),
            Expanded(
              child: Tx(y, style: AppTheme.stat(size: 14, color: yMas ? AppColors.text : AppColors.muted)),
            ),
          ]),
        );
    // Estatura, envergadura y guardia (lib/realismo.dart).
    final int altoA = estaturaDe(tu), altoB = estaturaDe(rival);
    final int alcA = envergaduraDe(tu), alcB = envergaduraDe(rival);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (a != null && b != null) texto('PESO', kilos(a), kilos(b), xMas: a > b, yMas: b > a),
      if (!compacta) texto('ALTURA', '$altoA cm', '$altoB cm', xMas: altoA > altoB, yMas: altoB > altoA),
      texto('ALCANCE', '$alcA cm', '$alcB cm', xMas: alcA > alcB, yMas: alcB > alcA),
      if (!compacta)
        texto('GUARDIA', guardiaDe(tu), guardiaDe(rival), xMas: esZurdo(tu), yMas: esZurdo(rival)),
      fila('GOLPEO', tu.striking, rival.striking),
      if (!dePie) fila('LUCHA', tu.grappling, rival.grappling),
      if (!compacta && !dePie) fila('SUMISIÓN', tu.submissions, rival.submissions),
      fila('POTENCIA', tu.power, rival.power),
      fila('CARDIO', tu.cardio, rival.cardio),
      if (!compacta) fila('BARBILLA', tu.chin, rival.chin),
      if (!compacta) fila('IQ', tu.fightIq, rival.fightIq),
    ]);
  }
}

/// Atajo para quien solo necesita la piel actual en un `const`-libre.
PromoSkin get skinActual => PromoSkin.current;

/// Un capítulo de una pantalla larga: cabecera con icono, título, una línea
/// que resume lo de dentro y una cifra destacada; se pliega y se despliega.
/// Aviso del jugador: "mejora la interfaz para que con tantas cosas se siga
/// viendo bien y que todo parezca importante". Plegado, se ve de un vistazo
/// cómo va; desplegado, todo lo de dentro. Se acuerda de cómo lo dejaste.
class SeccionPlegable extends StatefulWidget {
  /// Clave para recordar si estaba abierta (durante la partida).
  final String id;
  final String titulo;
  final IconData icono;

  /// Cómo va lo de dentro, en una línea.
  final String resumen;

  /// Una cifra a la derecha (plazas, avisos...), opcional.
  final String? cifra;

  /// Algo que pide tu atención dentro: la cabecera se marca en oro.
  final bool aviso;
  final bool abiertaAlEmpezar;
  final List<Widget> children;

  const SeccionPlegable({
    super.key,
    required this.id,
    required this.titulo,
    required this.icono,
    required this.resumen,
    required this.children,
    this.cifra,
    this.aviso = false,
    this.abiertaAlEmpezar = false,
  });

  /// Cuáles están abiertas ahora (por [id]).
  static final Map<String, bool> abiertas = {};

  @override
  State<SeccionPlegable> createState() => _SeccionPlegableState();
}

class _SeccionPlegableState extends State<SeccionPlegable> {
  late bool _abierta = SeccionPlegable.abiertas[widget.id] ?? widget.abiertaAlEmpezar;

  @override
  void initState() {
    super.initState();
    SeccionPlegable.abiertas[widget.id] = _abierta;
  }

  void _alternar() {
    Haptics.seleccion();
    setState(() {
      _abierta = !_abierta;
      SeccionPlegable.abiertas[widget.id] = _abierta;
    });
    // Al abrirla, lo de dentro a la vista.
    if (_abierta) {
      Future.delayed(AppMotion.of(context, AppMotion.quick) + const Duration(milliseconds: 20), () {
        if (mounted && _abierta) aLaVista(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color c = widget.aviso ? AppColors.gold : AppTheme.skin.ink;
    final Duration d = AppMotion.of(context, AppMotion.quick);
    final Widget dentro = _abierta
        ? Padding(
            padding: const EdgeInsets.only(top: AppSpace.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
          )
        : const SizedBox(width: double.infinity);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm, bottom: AppSpace.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          button: true,
          expanded: _abierta,
          child: MarcaAlApoyar(
            forma: const CorteBorder(cut: AppCut.card),
            child: GestureDetector(
            key: Key('seccion-${widget.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: _alternar,
            child: Container(
              decoration: AppTheme.panel(
                gradient: LinearGradient(colors: [
                  c.withValues(alpha: _abierta ? 0.20 : 0.12),
                  AppColors.card,
                ], stops: const [0, 0.65]),
                border: c.withValues(alpha: _abierta ? 0.55 : 0.30),
              ),
              padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
              child: Row(children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: ShapeDecoration(
                    color: c.withValues(alpha: 0.16),
                    shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: c.withValues(alpha: 0.5))),
                  ),
                  child: Icon(widget.icono, color: c, size: 19),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(widget.titulo.toUpperCase(),
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17)),
                    const SizedBox(height: 1),
                    Tx(widget.resumen,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.silver)),
                  ]),
                ),
                if (widget.cifra != null) ...[
                  const SizedBox(width: 8),
                  Tx(widget.cifra!, style: AppTheme.stat(size: 17, color: c)),
                ],
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: _abierta ? 0.5 : 0,
                  duration: d,
                  child: const Icon(Icons.expand_more, color: AppColors.muted),
                ),
              ]),
            ),
          ),
          ),
        ),
        // Con "reducir movimiento", sin AnimatedSize: no admite duración cero.
        if (d == Duration.zero) dentro else AnimatedSize(
          duration: d,
          curve: AppMotion.enter,
          alignment: Alignment.topCenter,
          child: dentro,
        ),
      ]),
    );
  }
}

/// Una pestaña de la barra de abajo: la activa, rellena y con su línea de oro.
class CeldaNav extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool activa;
  final VoidCallback onTap;

  /// Algo pendiente.
  final bool punto;

  const CeldaNav({
    super.key,
    required this.icono,
    required this.texto,
    required this.activa,
    required this.onTap,
    this.punto = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final Color tinta = activa ? skin.onPrimary : AppColors.muted;
    return Semantics(
      button: true,
      selected: activa,
      child: MarcaAlApoyar(
        child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.quick),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: activa
                  ? [skin.primary, Color.alphaBlend(Colors.black.withValues(alpha: 0.24), skin.primary)]
                  : [skin.primary.withValues(alpha: 0), skin.primary.withValues(alpha: 0)],
            ),
            border: Border(top: BorderSide(color: activa ? AppColors.gold : Colors.transparent, width: 3)),
          ),
          alignment: Alignment.center,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(icono, size: 20, color: tinta),
              if (punto && !activa)
                Positioned(
                  right: -3,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                  ),
                ),
            ]),
            const SizedBox(height: 4),
            Tx(texto.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: AppTheme.display(
                    size: 10.5, spacing: 0.6, weight: activa ? FontWeight.w700 : FontWeight.w500, color: tinta)),
          ]),
        ),
        ),
      ),
    );
  }
}

/// El rótulo inclinado de la barra superior: tu promotora o tu oficio.
class RotuloInclinado extends StatelessWidget {
  final Widget child;
  const RotuloInclinado({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Transform(
        transform: Matrix4.skewX(-0.2),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.fromLTRB(7, 4, 8, 4),
          decoration: BoxDecoration(
            gradient: AppTheme.relieve(AppTheme.skin.primary, 28, canto: 2),
            border: const Border(left: BorderSide(color: AppColors.gold, width: 3)),
          ),
          child: Transform(transform: Matrix4.skewX(0.2), alignment: Alignment.center, child: child),
        ),
      );
}

/// La banda de una tarjeta: el color, que se corta en diagonal y se apaga.
class _BandaDePanel extends CustomPainter {
  final Color color;
  const _BandaDePanel(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    // Dentro del filo de la tarjeta y con su esquina cortada.
    const double a = AppCut.card * 0.6;
    final double w = s.width - 1, corte = s.width * 0.62;
    canvas.drawPath(
      Path()
        ..moveTo(1 + a, 1)
        ..lineTo(w, 1)
        ..lineTo(w, s.height)
        ..lineTo(1, s.height)
        ..lineTo(1, 1 + a)
        ..close(),
      Paint()..color = color.withValues(alpha: 0.07),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1 + a, 1)
        ..lineTo(corte + 14, 1)
        ..lineTo(corte - 4, s.height)
        ..lineTo(1, s.height)
        ..lineTo(1, 1 + a)
        ..close(),
      Paint()
        ..shader = LinearGradient(colors: [color.withValues(alpha: 0.34), color.withValues(alpha: 0.10)])
            .createShader(Rect.fromLTWH(0, 0, corte, s.height)),
    );
    canvas.drawRect(Rect.fromLTWH(1, s.height - 1.5, s.width - 2, 1.5), Paint()..color = color.withValues(alpha: 0.40));
  }

  @override
  bool shouldRepaint(covariant _BandaDePanel o) => o.color != color;
}

/// Los cantos de la cinta, a los lados del botón.
class _CantosDeCinta extends CustomPainter {
  final double caida;
  final Color color;
  const _CantosDeCinta(this.caida, this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final Paint p = Paint()..color = color;
    const double g = 3.5, m = 5;
    final double k = caida / s.height, h = s.height - 4;
    for (final double x in [m, s.width - caida - m - g]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + caida, 0)
          ..lineTo(x + caida + g, 0)
          ..lineTo(x + caida + g - k * h, h)
          ..lineTo(x + caida - k * h, h)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CantosDeCinta o) => o.caida != caida || o.color != color;
}

/// La línea de color de una fila y lo que tiñe a su lado.
class _LineaDeFila extends CustomPainter {
  final Color color;
  const _LineaDeFila(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    const double a = AppCut.card * 0.6;
    Path borde(double ancho) => Path()
      ..moveTo(a, 0)
      ..lineTo(ancho < a ? a : ancho, 0)
      ..lineTo(ancho, ancho < a ? a - ancho : 0)
      ..lineTo(ancho, s.height)
      ..lineTo(0, s.height)
      ..lineTo(0, a)
      ..close();
    final double tinte = s.width * 0.55;
    canvas.drawPath(
      borde(tinte),
      Paint()
        ..shader = LinearGradient(colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0)])
            .createShader(Rect.fromLTWH(0, 0, tinte, s.height)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, a)
        ..lineTo(5, a - 5)
        ..lineTo(5, s.height)
        ..lineTo(0, s.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _LineaDeFila o) => o.color != color;
}

/// Una cinta que se elige: los pesos de tu promotora, un filtro. Elegida, en el
/// color de la piel con el canto de oro; si no, apagada. [cifra] va detrás,
/// pequeña (cuántos hay).
class ChipCinta extends StatelessWidget {
  final String texto;
  final bool elegida;
  final VoidCallback? onTap;
  final String? cifra;
  final IconData? icono;

  const ChipCinta(this.texto, {super.key, required this.elegida, required this.onTap, this.cifra, this.icono});

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final Color tinta = onTap == null ? AppColors.faint : (elegida ? skin.onPrimary : AppColors.silver);
    return Semantics(
      button: true,
      selected: elegida,
      child: Pressable(
        sonido: Sfx.select,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: ShapeDecoration(
            gradient: elegida ? AppTheme.relieve(skin.primary, 36, canto: 2) : null,
            color: elegida ? null : AppColors.card,
            shape: CintaBorder(caida: 8, side: BorderSide(color: elegida ? AppColors.gold : AppColors.border)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icono != null || elegida) ...[
              Icon(icono ?? Icons.check, size: 14, color: tinta),
              const SizedBox(width: 5),
            ],
            Flexible(
              // Si no cabe, un punto más pequeño antes que cortado.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Tx(texto, maxLines: 1, style: AppTheme.display(size: 13, color: tinta, spacing: 0.5)),
              ),
            ),
            if (cifra != null) ...[
              const SizedBox(width: 6),
              Text(cifra!, style: AppTheme.stat(size: 12, color: elegida ? skin.onPrimary : AppColors.gold)),
            ],
          ]),
        ),
      ),
    );
  }
}

/// Dónde cae la tinta de cada mayúscula de Oswald en cursiva, respecto a su
/// caja (izquierda, derecha, arriba, abajo), en fracción del tamaño de letra.
/// Medido pintándolas (la cursiva es sintética y cada letra tiene sus márgenes):
/// así las iniciales de [FighterMark] quedan centradas de verdad.
const Map<String, (double, double, double, double)> _tintaDeOswald = {
  'A': (0.020, 0.580, 0.075, 0.885), 'B': (0.060, 0.690, 0.075, 0.885), 'C': (0.095, 0.685, 0.060, 0.900), 'D': (0.060, 0.695, 0.075, 0.885),
  'E': (0.060, 0.630, 0.075, 0.885), 'F': (0.060, 0.615, 0.075, 0.885), 'G': (0.095, 0.690, 0.060, 0.900), 'H': (0.060, 0.750, 0.075, 0.885),
  'I': (0.060, 0.445, 0.075, 0.885), 'J': (0.005, 0.495, 0.075, 0.910), 'K': (0.060, 0.755, 0.075, 0.885), 'L': (0.060, 0.455, 0.075, 0.885),
  'M': (0.055, 0.835, 0.075, 0.885), 'N': (0.060, 0.705, 0.075, 0.885), 'O': (0.095, 0.695, 0.060, 0.900), 'P': (0.060, 0.705, 0.075, 0.885),
  'Q': (0.095, 0.695, 0.060, 1.045), 'R': (0.060, 0.715, 0.075, 0.885), 'S': (0.090, 0.630, 0.060, 0.900), 'T': (0.130, 0.640, 0.075, 0.885),
  'U': (0.100, 0.740, 0.075, 0.900), 'V': (0.165, 0.710, 0.075, 0.885), 'W': (0.125, 0.875, 0.075, 0.885), 'X': (0.005, 0.695, 0.075, 0.885),
  'Y': (0.160, 0.690, 0.075, 0.885), 'Z': (0.030, 0.605, 0.075, 0.885), 'Á': (0.020, 0.720, -0.190, 0.885), 'É': (0.060, 0.690, -0.190, 0.885),
  'Í': (0.060, 0.595, -0.190, 0.885), 'Ó': (0.095, 0.735, -0.190, 0.900), 'Ú': (0.100, 0.740, -0.190, 0.900), 'Ñ': (0.060, 0.705, -0.165, 0.885),
  'Ç': (0.095, 0.685, 0.060, 1.165), 'Ö': (0.095, 0.730, -0.160, 0.900), 'Ü': (0.100, 0.740, -0.160, 0.900), 'À': (0.020, 0.580, -0.190, 0.885),
  'È': (0.060, 0.630, -0.190, 0.885), 'Ò': (0.095, 0.695, -0.190, 0.900), 'Â': (0.020, 0.660, -0.190, 0.885), 'Ê': (0.060, 0.630, -0.190, 0.885),
  'Ô': (0.095, 0.695, -0.190, 0.900), 'Ã': (0.020, 0.695, -0.165, 0.885), 'Õ': (0.095, 0.710, -0.165, 0.900), 'Ł': (0.065, 0.490, 0.075, 0.885),
  'Š': (0.090, 0.690, -0.175, 0.900), 'Ž': (0.030, 0.650, -0.175, 0.885), 'Č': (0.095, 0.720, -0.175, 0.900),
};

/// Lo que te dice alguien de los tuyos ante una decisión: una voz, no la
/// respuesta buena.
class LineaDeConsejo extends StatelessWidget {
  final String texto;
  const LineaDeConsejo(this.texto) : super(key: const Key('consejo'));

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.forum_outlined, size: 16, color: AppColors.gold)),
        const SizedBox(width: 8),
        Expanded(child: Tx(texto, style: AppTheme.body(size: 12.5, color: AppColors.gold, height: 1.4))),
      ]);
}
