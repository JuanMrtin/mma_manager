// Lo que tiene fecha y no es una pelea: cuotas, contratos que acaban, respuestas
// que esperas, préstamos que vuelven, bajas. Sin interfaz: la app Agenda
// (lib/home/movil.dart) lo pinta junto a lo demás. (test/agenda_test.dart)
import 'carrera_deportes.dart';
import 'gimnasios_de_la_partida.dart';
import 'disciplinas.dart';
import 'fuera_de_casa.dart';
import 'historia_de_la_partida.dart';
import 'manager.dart';
import 'rehabilitacion.dart';
import 'casas.dart';
import 'deportes_de_la_partida.dart';
import 'tu_casa.dart';
import 'memoria.dart';
import 'separacion.dart';
import 'titulos.dart';
import 'tu_gente.dart';

/// De qué va, para el color y el icono.
enum DeQueEs { dinero, contrato, respuesta, vuelta, cuerpo, permiso, combate }

class CosaDeLaAgenda {
  /// Meses absolutos (años × 12 + mes − 1) y día del mes.
  final int cuando, dia;
  final String titulo, detalle;
  final DeQueEs es;
  const CosaDeLaAgenda(this.cuando, this.dia, this.titulo, this.detalle, this.es);

  int get ano => cuando ~/ 12;
  int get mes => cuando % 12 + 1;
}

extension AgendaDeLaPartida on Manager {
  /// El día en que cae [avance] (un avance son dos días).
  (int, int) _fechaDelAvance(int avance) {
    final int dias = mesDeHoy * 30 + week * 2 - 1 + (avance - currentAbsWeek) * 2;
    return (dias ~/ 30, dias % 30 + 1);
  }

  /// Lo que viene, en orden.
  List<CosaDeLaAgenda> get loQueTieneFecha {
    final List<CosaDeLaAgenda> l = [];
    final int hoy = mesDeHoy;
    void mes(int cuando, String titulo, String detalle, DeQueEs es, {int dia = 30}) {
      if (cuando >= hoy && cuando < hoy + 240) l.add(CosaDeLaAgenda(cuando, dia, titulo, detalle, es));
    }

    void avance(int cual, String titulo, String detalle, DeQueEs es) {
      if (cual <= currentAbsWeek) return;
      final (c, d) = _fechaDelAvance(cual);
      mes(c, titulo, detalle, es, dia: d);
    }

    // Los cinturones con fecha: el que conservas en otro peso, la vuelta del
    // campeón lesionado y la pelea por el título que te ganaste.
    for (final e in caducaRangoEnOtroPeso.entries) {
      final int? r = rangosEnOtrosPesos[e.key];
      if (r == null) continue;
      final String peso = Manager.weightClassesEs[e.key] ?? e.key;
      mes(e.value - 1, r == 0 ? 'Si no lo defiendes, pierdes tu cinturón del $peso' : 'Pierdes tu puesto en el $peso', '',
          DeQueEs.combate);
    }
    if (interinoDeTuDivision case final i? when i.campeon != currentFighter.name) {
      mes(i.vuelve, 'Vuelve el campeón', i.campeon, DeQueEs.vuelta);
    }
    if (tiroPorElTitulo case final t? when tienesElTiroPrometido) {
      mes(t.$2 + kMesesDeLaPromesa, 'Caduca tu pelea por el título', 'La ganaste en la eliminatoria', DeQueEs.combate);
    }
    if (recurso case final r? when r.resuelve > 0) {
      mes(r.resuelve, 'La comisión contesta tu recurso', r.rival, DeQueEs.respuesta);
    }
    if (segundaFecha case final s?) {
      avance(currentAbsWeek + faltanPara(s), s.boxeo ? orgDeDeporte(s.orgDeporte)?.nombre ?? 'Otro deporte' : 'Pelea vs ${s.opponent.name}', 'Tu segunda fecha', DeQueEs.combate);
    }
    if (loQueTeGuardan case final p?) mes(p.desde + kMesesEnPausa, 'Dejan de guardarte el sitio en la jaula', '', DeQueEs.contrato);
    for (final f in deportesTocados) {
      if (f.contrato case final c? when c.tipo != TipoDeContrato.serie) mes(c.hasta, 'Acaba tu contrato de ${disciplina(f.deporte).nombre.toLowerCase()}', orgDeDeporte(c.org)?.nombre ?? '', DeQueEs.contrato);
    }
    for (final d in bolsillo.deudas) {
      mes(hoy, 'Cuota: ${d.con.nombre}', d.impagos > 0 ? 'La anterior no se pagó' : 'Se paga sola si hay dinero', DeQueEs.dinero);
      final int faltan = (d.queda / d.cuota).ceil();
      if (faltan > 1) mes(hoy + faltan - 1, 'Última cuota: ${d.con.nombre}', '', DeQueEs.dinero);
    }
    if (bolsillo.aval > 0) mes(bolsillo.avalHasta, 'Vence el aval que firmaste', bolsillo.avalDe, DeQueEs.dinero);
    for (final p in consecuencias.pagos) {
      mes(hoy + p.meses - 1, p.alMes < 0 ? 'Último pago' : 'Último cobro', p.concepto, DeQueEs.dinero);
    }
    for (final i in hijosFueraDeCasa) {
      mes((vida.nacimientos[i] + 18) * 12, 'Cumple dieciocho', '${casa.porClave('hijo.$i')?.nombre ?? 'Tu hijo'}: dejas de pagar su manutención', DeQueEs.dinero);
    }
    if (agentContract case final a?) mes(hoy + a.monthsRemaining, 'Acaba el contrato con ${a.agent.name}', 'Tu representante', DeQueEs.contrato);
    if (consecuencias.unicaMarca case (final String marca, final int hasta)) mes(hasta, 'Acaba la exclusiva con $marca', '', DeQueEs.contrato);
    for (final s in losDeportes.solicitudes) {
      if (s.estado == EstadoDeSolicitud.enviada) {
        avance(s.responde, 'Contesta ${orgDeDeporte(s.org)?.nombre ?? s.org}', 'A tu solicitud', DeQueEs.respuesta);
      }
    }
    for (final p in vitrina.todas) {
      if (p.de == tuId && !p.enCasa && p.hasta > 0) mes(p.hasta, 'Vuelve a tu pared', p.nombre, DeQueEs.vuelta);
    }
    for (final e in consecuencias.vetado.entries) {
      mes(e.value, 'Te vuelven a dejar entrar', gimnasiosDelMundo.casas[e.key]?.nombre ?? '', DeQueEs.permiso);
    }
    if (fuera case final x?) avance(x.hasta, 'Vuelves a casa', 'Se acaba el medio año en las montañas', DeQueEs.vuelta);
    if (consecuencias.pausa case final p?) avance(p.hasta, 'Vuelves a entrenar', '', DeQueEs.vuelta);
    if (injuredWeeks > 0) avance(currentAbsWeek + injuredWeeks, 'Fin de la baja', 'Si no lo fuerzas', DeQueEs.cuerpo);
    final Rehabilitacion? r = rehab;
    if (r != null && injuredWeeks > 0) {
      final int k = r.fase(injuredWeeks);
      final int faltan = injuredWeeks - r.total * (2 - k) ~/ 3;
      if (k < 2 && faltan > 0) {
        avance(currentAbsWeek + faltan, 'Rehabilitación', 'Empieza otra fase', DeQueEs.cuerpo);
      }
    }
    if (consecuencias.prometida case (final int id, final int hasta)) mes(hasta, 'La pelea que está hablada', 'Con ${nombreDeId(id)}, antes de esta fecha', DeQueEs.respuesta);
    return l..sort((a, b) => a.cuando != b.cuando ? a.cuando.compareTo(b.cuando) : a.dia.compareTo(b.dia));
  }
}
