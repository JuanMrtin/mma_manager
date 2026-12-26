// Las piezas de las apps del móvil que imitan a las de verdad: la tarjeta y
// los movimientos de una app de banco, el calendario de una agenda y los
// logros como los de una consola. Aviso del jugador: "sigue mejorando el
// diseño visual de las apps".
import 'dart:math';

import 'package:flutter/material.dart';

import '../prensa_claves.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../traduccion/traducir.dart';
import '../widgets/kit.dart' show fmtDinero;
import '../widgets/anim.dart';
import '../widgets/tx.dart';

TextStyle _t(double size, {Color color = AppColors.text, FontWeight weight = FontWeight.w400, double? height}) =>
    AppTheme.body(size: size, color: color, weight: weight, height: height).copyWith(fontStyle: FontStyle.normal);

const List<String> _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
const List<String> _mesesLargos = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];

// ── BANCO ──────────────────────────────────────────────────────────────────

/// La tarjeta de la cuenta: degradado, chip, número tapado, titular y saldo.
class TarjetaDelBanco extends StatelessWidget {
  final String titular;
  final int saldo;
  final int ingresosMes;
  final int gastosMes;
  const TarjetaDelBanco({super.key, required this.titular, required this.saldo, required this.ingresosMes, required this.gastosMes});

  @override
  Widget build(BuildContext context) {
    final String ultimos = (titular.hashCode.abs() % 9000 + 1000).toString();
    final int balance = ingresosMes - gastosMes;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        key: const Key('tarjetaDelBanco'),
        height: 178,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2B3A67), Color(0xFF14182B), Color(0xFF0B0D16)],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Stack(children: [
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.04)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Tx('Cuenta Pro', style: _t(13, color: Colors.white.withValues(alpha: 0.85), weight: FontWeight.w700)),
                const Spacer(),
                Container(
                  width: 34,
                  height: 24,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    gradient: const LinearGradient(colors: [Color(0xFFE9C46A), Color(0xFFB8892B)]),
                  ),
                ),
              ]),
              const Spacer(),
              Tx('Saldo disponible', style: _t(11.5, color: Colors.white.withValues(alpha: 0.65))),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(fmtDinero(saldo), style: AppTheme.stat(size: 34, color: saldo >= 0 ? Colors.white : AppColors.danger)),
              ),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: Text(titular.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(11.5, color: Colors.white.withValues(alpha: 0.75), weight: FontWeight.w600)),
                ),
                Text('•••• $ultimos', style: _t(12, color: Colors.white.withValues(alpha: 0.75), weight: FontWeight.w600)),
              ]),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _Pastilla('Entra', ingresosMes, AppColors.success, Icons.south_west)),
        const SizedBox(width: 8),
        Expanded(child: _Pastilla('Sale', -gastosMes, AppColors.danger, Icons.north_east)),
        const SizedBox(width: 8),
        Expanded(child: _Pastilla('Balance', balance, balance >= 0 ? AppColors.success : AppColors.danger, Icons.balance)),
      ]),
    ]);
  }
}

class _Pastilla extends StatelessWidget {
  final String texto;
  final int valor;
  final Color color;
  final IconData icono;
  const _Pastilla(this.texto, this.valor, this.color, this.icono);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icono, size: 13, color: color),
            const SizedBox(width: 4),
            Flexible(child: Tx(texto, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(10.5, color: AppColors.muted))),
          ]),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('${valor > 0 ? '+' : ''}${fmtDinero(valor)}', style: AppTheme.stat(size: 15, color: color)),
          ),
        ]),
      );
}

/// El icono de un concepto de las cuentas (las palabras, en
/// lib/prensa_claves.dart).
IconData iconoDeConcepto(String c) {
  final String l = c.toLowerCase();
  for (final (clave, palabras) in kClavesDeConcepto) {
    if (palabras.any(l.contains)) {
      return switch (clave) {
        'pelea' => Icons.sports_mma,
        'marcas' => Icons.workspace_premium,
        'gimnasio' => Icons.fitness_center,
        'casa' => Icons.home,
        'multas' => Icons.gavel,
        'negocios' => Icons.trending_up,
        'salud' => Icons.local_hospital,
        'viajes' => Icons.flight,
        _ => Icons.campaign,
      };
    }
  }
  return Icons.receipt_long;
}

/// Los movimientos del año, como en la app del banco: lo que entra y lo que
/// sale, con su icono, y una barra con el reparto.
class MovimientosDelAno extends StatelessWidget {
  final String titulo;
  final Map<String, int> cuentas;
  const MovimientosDelAno({super.key, required this.titulo, required this.cuentas});

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, int>> l = cuentas.entries.where((e) => e.value != 0).toList()
      ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    final int entra = cuentas.values.where((v) => v > 0).fold(0, (a, b) => a + b);
    final int sale = -cuentas.values.where((v) => v < 0).fold(0, (a, b) => a + b);
    final int total = entra - sale;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Tx(titulo, style: _t(15, weight: FontWeight.w800))),
          Text('${total >= 0 ? '+' : ''}${fmtDinero(total)}',
              style: AppTheme.stat(size: 16, color: total >= 0 ? AppColors.success : AppColors.danger)),
        ]),
        const SizedBox(height: 8),
        if (entra + sale > 0)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(children: [
                Expanded(flex: max(1, entra), child: Container(color: AppColors.success)),
                Expanded(flex: max(1, sale), child: Container(color: AppColors.danger)),
              ]),
            ),
          ),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(child: Text('${traducir('Entra')} ${fmtDinero(entra)}', style: _t(11, color: AppColors.success))),
          Text('${traducir('Sale')} ${fmtDinero(sale)}', style: _t(11, color: AppColors.danger)),
        ]),
        const SizedBox(height: 6),
        for (final e in l)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (e.value >= 0 ? AppColors.success : AppColors.danger).withValues(alpha: 0.13),
                ),
                child: Icon(iconoDeConcepto(e.key), size: 17, color: e.value >= 0 ? AppColors.success : AppColors.chalk),
              ),
              const SizedBox(width: 10),
              Expanded(child: Tx(e.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13.5, weight: FontWeight.w600))),
              Text('${e.value > 0 ? '+' : ''}${fmtDinero(e.value)}',
                  style: _t(13.5, color: e.value >= 0 ? AppColors.success : AppColors.text, weight: FontWeight.w700)),
            ]),
          ),
      ]),
    );
  }
}

// ── AGENDA ─────────────────────────────────────────────────────────────────

/// Algo en el calendario.
class EventoDeAgenda {
  final int ano, mes, dia;
  final String titulo;
  final String detalle;
  final Color color;
  final IconData icono;
  const EventoDeAgenda(this.ano, this.mes, this.dia, this.titulo, this.detalle, this.color, this.icono);

  int get momento => (ano * 12 + mes) * 31 + dia;
}

/// El calendario del mes, como el de una agenda: hoy en un círculo, cada
/// día con sus puntos de color, flechas para ver otros meses y, debajo, lo que
/// viene. Los meses del juego tienen 30 días; los días de la semana son los
/// del calendario de verdad de ese año.
class CalendarioDeAgenda extends StatefulWidget {
  final int ano, mes, hoy;
  final List<EventoDeAgenda> eventos;
  const CalendarioDeAgenda({super.key, required this.ano, required this.mes, required this.hoy, required this.eventos});

  @override
  State<CalendarioDeAgenda> createState() => _CalendarioDeAgendaState();
}

class _CalendarioDeAgendaState extends State<CalendarioDeAgenda> {
  int _desplazamiento = 0;
  int? _elegido;

  @override
  Widget build(BuildContext context) {
    final int abs = widget.ano * 12 + (widget.mes - 1) + _desplazamiento;
    final int ano = abs ~/ 12, mes = abs % 12 + 1;
    final bool esteMes = _desplazamiento == 0;
    final int primero = DateTime(ano, mes, 1).weekday; // 1 = lunes
    final List<EventoDeAgenda> delMes = [for (final e in widget.eventos) if (e.ano == ano && e.mes == mes) e];
    final int dia = _elegido ?? (esteMes ? widget.hoy : -1);
    final List<EventoDeAgenda> delDia = [for (final e in delMes) if (e.dia == dia) e];
    final int hoyAbs = (widget.ano * 12 + widget.mes) * 31 + widget.hoy;
    final List<EventoDeAgenda> proximos = [for (final e in widget.eventos) if (e.momento >= hoyAbs) e]
      ..sort((a, b) => a.momento.compareTo(b.momento));

    Widget celda(int d) {
      final bool hoy = esteMes && d == widget.hoy;
      final bool elegido = d == _elegido;
      final List<Color> puntos = [for (final e in delMes) if (e.dia == d) e.color];
      return MarcaAlApoyar(child: GestureDetector(
        key: Key('dia-$d'),
        onTap: () => setState(() => _elegido = d),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: elegido ? AppTheme.skin.ink.withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: hoy ? BoxDecoration(color: AppTheme.skin.primary, shape: BoxShape.circle) : null,
              child: Text('$d', style: _t(12.5, color: hoy ? Colors.white : AppColors.text, weight: hoy ? FontWeight.w800 : FontWeight.w500)),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 5,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final c in puntos.take(3))
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  ),
              ]),
            ),
          ]),
        ),
      ));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        key: const Key('calendarioAgenda'),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Row(children: [
            IconButton(
              key: const Key('mesAnterior'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_left, color: AppColors.chalk),
              onPressed: () => setState(() {
                _desplazamiento--;
                _elegido = null;
              }),
            ),
            Expanded(
              child: Center(
                child: Text('${traducir(_mesesLargos[mes - 1])} $ano', style: _t(16, weight: FontWeight.w800)),
              ),
            ),
            IconButton(
              key: const Key('mesSiguiente'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_right, color: AppColors.chalk),
              onPressed: () => setState(() {
                _desplazamiento++;
                _elegido = null;
              }),
            ),
          ]),
          Row(children: [
            // Las iniciales de los días, en una sola palabra para que se
            // traduzca entera ("LMXJVSD" → "MTWTFSS").
            for (final d in traducir('LMXJVSD').split(''))
              Expanded(child: Center(child: Text(d, style: _t(11, color: AppColors.muted, weight: FontWeight.w700)))),
          ]),
          const SizedBox(height: 4),
          for (int fila = 0; fila < 6; fila++)
            if (fila * 7 - (primero - 1) + 1 <= 30)
              Row(children: [
                for (int col = 0; col < 7; col++)
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: Builder(builder: (_) {
                        final int d = fila * 7 + col - (primero - 1) + 1;
                        return d >= 1 && d <= 30 ? celda(d) : const SizedBox.shrink();
                      }),
                    ),
                  ),
              ]),
        ]),
      ),
      if (dia > 0) ...[
        const SizedBox(height: 10),
        Text('${traducir('Día')} $dia ${traducir(_meses[mes - 1])}', style: _t(13, color: AppColors.muted, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        if (delDia.isEmpty)
          Tx('Nada este día.', style: _t(13, color: AppColors.muted))
        else
          for (final e in delDia) _FilaDeEvento(e),
      ],
      if (proximos.isNotEmpty) ...[
        const SizedBox(height: 14),
        Tx('Lo que viene', style: _t(15, weight: FontWeight.w800)),
        const SizedBox(height: 4),
        for (final e in proximos.take(6)) _FilaDeEvento(e, conFecha: true),
      ],
    ]);
  }
}

class _FilaDeEvento extends StatelessWidget {
  final EventoDeAgenda e;
  final bool conFecha;
  const _FilaDeEvento(this.e, {this.conFecha = false});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: e.color, width: 4)),
        ),
        child: Row(children: [
          if (conFecha) ...[
            SizedBox(
              width: 38,
              child: Column(children: [
                Text('${e.dia}', style: AppTheme.stat(size: 18, color: e.color)),
                Text(traducir(_meses[(e.mes - 1).clamp(0, 11)]).toUpperCase(), style: _t(9.5, color: AppColors.muted, weight: FontWeight.w700)),
              ]),
            ),
            const SizedBox(width: 8),
          ] else ...[
            Icon(e.icono, size: 18, color: e.color),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(e.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(13.5, weight: FontWeight.w700)),
              if (e.detalle.isNotEmpty) Tx(e.detalle, style: _t(11.5, color: AppColors.muted)),
            ]),
          ),
        ]),
      );
}

// ── LOGROS ─────────────────────────────────────────────────────────────────

/// El anillo de progreso de los logros, como en una consola.
class AnilloDeLogros extends StatelessWidget {
  final int hechos, total, secretos, totalSecretos;
  const AnilloDeLogros({super.key, required this.hechos, required this.total, required this.secretos, required this.totalSecretos});

  @override
  Widget build(BuildContext context) {
    final double p = total == 0 ? 0 : hechos / total;
    // La vitrina: el fuego de la marca detrás y el anillo de oro.
    return Container(
      key: const Key('anilloDeLogros'),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panel(
        cut: AppCut.hero,
        border: AppColors.gold.withValues(alpha: 0.45),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Marca.sangre.withValues(alpha: 0.5), AppColors.surface],
        ),
      ),
      child: Row(children: [
        SizedBox(
          width: 84,
          height: 84,
          child: CustomPaint(
            painter: _Anillo(p),
            child: Center(child: Text('${(p * 100).round()}%', style: AppTheme.stat(size: 22, color: AppColors.gold))),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('Tus logros'.toUpperCase(), style: AppTheme.display(size: 20)),
            const SizedBox(height: 4),
            Text('$hechos / $total ${traducir('desbloqueados')}', style: _t(13, color: AppColors.chalk)),
            Text('$secretos / $totalSecretos ${traducir('secretos')}', style: _t(12, color: AppColors.gold)),
          ]),
        ),
      ]),
    );
  }
}

class _Anillo extends CustomPainter {
  final double p;
  const _Anillo(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final Paint fondo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = Colors.white.withValues(alpha: 0.12);
    final Paint arco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(colors: [Marca.oroHondo, Marca.oro, Marca.oroClaro, Marca.oroHondo]).createShader(r);
    canvas.drawArc(r.deflate(4), 0, 2 * pi, false, fondo);
    if (p > 0) canvas.drawArc(r.deflate(4), -pi / 2, 2 * pi * p, false, arco);
  }

  @override
  bool shouldRepaint(covariant _Anillo old) => old.p != p;
}

/// El icono de un logro, por lo que pide.
IconData iconoDeLogro(String id) {
  // Los de cada deporte (logros_de_deporte.dart): 'dep.<deporte>.<cuál>'.
  if (id.startsWith('dep.')) {
    return switch (id.split('.').last) {
      'primera' => Icons.military_tech,
      'fin' || 'fin10' => Icons.flash_on,
      'racha5' || 'racha10' => Icons.local_fire_department,
      'veinte' => Icons.workspace_premium,
      _ => Icons.emoji_events,
    };
  }
  bool hay(List<String> p) => p.any(id.contains);
  if (hay(['ko'])) return Icons.flash_on;
  if (hay(['sub'])) return Icons.all_inclusive;
  if (hay(['streak', 'racha'])) return Icons.local_fire_department;
  if (hay(['title', 'belt', 'champ', 'defen', 'cintur'])) return Icons.emoji_events;
  if (hay(['money', 'rich', 'million', 'dinero'])) return Icons.payments;
  if (hay(['fan', 'follow', 'social', 'seguid'])) return Icons.groups;
  if (hay(['ufc', 'ufa', 'league', 'liga', 'sign'])) return Icons.verified;
  if (hay(['legend', 'hall', 'leyenda'])) return Icons.workspace_premium;
  if (hay(['first'])) return Icons.sports_mma;
  return Icons.military_tech;
}

/// Una insignia: de color si la tienes, gris y con candado si no; las
/// secretas no dicen nada hasta conseguirlas.
class InsigniaDeLogro extends StatelessWidget {
  final String id, nombre, descripcion;
  final bool hecho, secreto;
  const InsigniaDeLogro(
      {super.key, required this.id, required this.nombre, required this.descripcion, required this.hecho, this.secreto = false});

  @override
  Widget build(BuildContext context) {
    final bool oculto = secreto && !hecho;
    // Las medallas son el octógono del emblema: de oro las normales y de
    // fuego las secretas.
    final Color c = hecho ? (secreto ? Marca.brasa : AppColors.gold) : AppColors.faint;
    final Gradient medalla = secreto
        ? const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Marca.oro, Marca.brasa, Marca.fuego])
        : Marca.metal;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: AppTheme.panel(
        color: hecho ? Color.alphaBlend(c.withValues(alpha: 0.10), AppColors.card) : AppColors.surface,
        border: hecho ? c.withValues(alpha: 0.5) : AppColors.border,
      ),
      child: Column(children: [
        Container(
          width: 48,
          height: 48,
          decoration: ShapeDecoration(
            gradient: hecho ? medalla : null,
            color: hecho ? null : AppColors.bg,
            shape: OctagonBorder(
                cut: 14,
                side: BorderSide(color: hecho ? Marca.tinta : AppColors.border, width: hecho ? 2 : 1)),
          ),
          child: Icon(hecho ? iconoDeLogro(id) : (oculto ? Icons.help_outline : Icons.lock_outline),
              color: hecho ? Marca.tinta : AppColors.muted, size: 22),
        ),
        const SizedBox(height: 8),
        Tx(oculto ? '???' : nombre,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: _t(12, color: hecho ? AppColors.text : AppColors.muted, weight: FontWeight.w800, height: 1.15)),
        const SizedBox(height: 3),
        Tx(oculto ? 'Logro secreto' : descripcion,
            maxLines: 3,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: _t(10.5, color: AppColors.muted, height: 1.2)),
      ]),
    );
  }
}

/// Las insignias de dos en dos. Cada fila, suelta en la lista de la página: así
/// solo se construyen las que se ven.
List<Widget> filasDeLogros(List<InsigniaDeLogro> insignias) => [
        for (int i = 0; i < insignias.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: insignias[i]),
                const SizedBox(width: 8),
                Expanded(child: i + 1 < insignias.length ? insignias[i + 1] : const SizedBox.shrink()),
              ]),
            ),
          ),
    ];
