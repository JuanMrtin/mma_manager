// `Tx`: un `Text` que se traduce al pintarse (lib/traduccion/traducir.dart).
// Se usa en lugar de `Text` en toda la interfaz; acepta lo mismo y se puede
// construir como `const`, porque la traducción se hace en `build`.
import 'package:flutter/widgets.dart';

import '../traduccion/traducir.dart';

class Tx extends StatelessWidget {
  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  const Tx(
    String this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : textSpan = null;

  const Tx.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : data = null;

  @override
  Widget build(BuildContext context) {
    // Que se vuelva a pintar si cambia el idioma.
    context.dependOnInheritedWidgetOfExactType<IdiomaScope>();
    final InlineSpan? span = textSpan;
    if (span != null) {
      return Text.rich(
        traducirSpan(span),
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    }
    return Text(
      traducir(data!),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel == null ? null : traducir(semanticsLabel!),
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}

/// El idioma activo, para que los `Tx` de debajo se repinten al cambiarlo.
/// Lo pone la app encima de todas las pantallas.
class IdiomaScope extends InheritedWidget {
  final String idioma;

  const IdiomaScope({super.key, required this.idioma, required super.child});

  @override
  bool updateShouldNotify(IdiomaScope old) => old.idioma != idioma;
}

/// Un `TextSpan` con sus textos (y los de sus hijos) traducidos.
InlineSpan traducirSpan(InlineSpan s) {
  if (s is! TextSpan) return s;
  return TextSpan(
    text: s.text == null ? null : traducir(s.text!),
    style: s.style,
    recognizer: s.recognizer,
    semanticsLabel: s.semanticsLabel,
    children: s.children?.map(traducirSpan).toList(),
  );
}
