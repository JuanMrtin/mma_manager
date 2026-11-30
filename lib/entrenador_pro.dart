// El oficio de entrenador a fondo. Aviso del jugador: "el agente y el
// entrenador tienen que ser diferentes porque hacen cosas diferentes; cada
// modo con sus pantallas y características; investiga las competencias de cada
// rol y haz que sean correctas y realistas".
//
// Lo que hace un entrenador jefe de verdad, y no un agente: monta su cuerpo
// técnico (especialistas de golpeo, lucha y BJJ, preparador físico, fisio y
// nutricionista), pone las normas del gimnasio, cuida el vestuario, organiza el
// sparring de equipo, prepara a cada uno para su rival (vídeo y plan), vigila
// el corte de peso, decide el campamento y los sparrings invitados, gradúa en
// BJJ, aconseja cuándo no aceptar una pelea y cuándo colgar los guantes.
//
// Sin interfaz (test/entrenador_pro_test.dart).
import 'dart:math';

import 'fighter.dart';

// ── EL CUERPO TÉCNICO ──────────────────────────────────────────────────────

/// Los especialistas que puede contratar un entrenador jefe.
enum Especialista { golpeo, lucha, bjj, preparadorFisico, fisio, nutricionista }

String nombreDelEspecialista(Especialista e) => switch (e) {
      Especialista.golpeo => 'Entrenador de golpeo',
      Especialista.lucha => 'Entrenador de lucha',
      Especialista.bjj => 'Profesor de BJJ',
      Especialista.preparadorFisico => 'Preparador físico',
      Especialista.fisio => 'Fisioterapeuta',
      Especialista.nutricionista => 'Nutricionista',
    };

String descripcionDelEspecialista(Especialista e) => switch (e) {
      Especialista.golpeo => 'El golpeo de todos rinde un 25% más.',
      Especialista.lucha => 'La lucha y la defensa de derribo rinden un 25% más.',
      Especialista.bjj => 'Las sumisiones rinden un 25% más y las graduaciones llegan antes.',
      Especialista.preparadorFisico => 'Entrenar cansa un 25% menos.',
      Especialista.fisio => 'La mitad de lesiones entrenando y las bajas duran menos.',
      Especialista.nutricionista => 'Casi nadie falla el peso y la fatiga se recupera antes.',
    };

/// Sueldo al mes de cada especialista.
int sueldoDelEspecialista(Especialista e) => switch (e) {
      Especialista.golpeo => 2500,
      Especialista.lucha => 2500,
      Especialista.bjj => 2200,
      Especialista.preparadorFisico => 2000,
      Especialista.fisio => 1800,
      Especialista.nutricionista => 1500,
    };

/// Lo que multiplica tu cuerpo técnico el entreno de una disciplina
/// (`kSubSkillsByCategory`).
double factorDeEspecialistas(Set<Especialista> s, String categoria) => switch (categoria) {
      'striking' => s.contains(Especialista.golpeo) ? 1.25 : 1.0,
      'grappling' => s.contains(Especialista.lucha) ? 1.25 : 1.0,
      'submissions' => s.contains(Especialista.bjj) ? 1.25 : 1.0,
      'defense' => s.contains(Especialista.lucha) ? 1.25 : 1.0,
      _ => 1.0,
    };

/// Lo que cansa entrenar con o sin preparador físico.
double factorDeFatiga(Set<Especialista> s) => s.contains(Especialista.preparadorFisico) ? 0.75 : 1.0;

/// Lo que se multiplica el riesgo de lesión entrenando.
double factorDeLesion(Set<Especialista> s) => s.contains(Especialista.fisio) ? 0.5 : 1.0;

/// Lo que dura una baja (en avances) con o sin fisio.
int bajaConFisio(int baja, Set<Especialista> s) => s.contains(Especialista.fisio) ? max(1, (baja * 0.7).round()) : baja;

// ── LAS NORMAS DEL GIMNASIO ────────────────────────────────────────────────

enum NormasDelGimnasio { familiar, equilibrado, estricto }

String nombreDeLasNormas(NormasDelGimnasio n) => switch (n) {
      NormasDelGimnasio.familiar => 'Familiar',
      NormasDelGimnasio.equilibrado => 'Equilibrado',
      NormasDelGimnasio.estricto => 'Estricto',
    };

String descripcionDeLasNormas(NormasDelGimnasio n) => switch (n) {
      NormasDelGimnasio.familiar => 'Buen rollo: el ánimo sube cada mes, pero se entrena algo menos.',
      NormasDelGimnasio.equilibrado => 'Ni mano dura ni manga ancha.',
      NormasDelGimnasio.estricto =>
        'Horarios y disciplina: se entrena un 10% más, pero rebeldes y showmen lo llevan mal.',
    };

/// Lo que multiplican las normas el entreno.
double factorDeLasNormas(NormasDelGimnasio n) => switch (n) {
      NormasDelGimnasio.familiar => 0.95,
      NormasDelGimnasio.equilibrado => 1.0,
      NormasDelGimnasio.estricto => 1.10,
    };

/// Lo que mueven las normas el ánimo de alguien de [caracter] cada mes.
int animoPorNormas(NormasDelGimnasio n, String caracter) => switch (n) {
      NormasDelGimnasio.familiar => 2,
      NormasDelGimnasio.equilibrado => 0,
      NormasDelGimnasio.estricto => caracter == 'Rebelde' || caracter == 'Showman' ? -3 : (caracter == 'Disciplinado' ? 1 : 0),
    };

// ── EL VESTUARIO ───────────────────────────────────────────────────────────

/// La química del vestuario (0-100) con la que empieza un gimnasio.
const int kQuimicaInicial = 60;

String estadoDeLaQuimica(int q) {
  if (q >= 80) return 'Una piña';
  if (q >= 60) return 'Buen ambiente';
  if (q >= 40) return 'Tensión';
  return 'Vestuario roto';
}

/// Un vestuario unido entrena mejor: de ×0,90 (roto) a ×1,10 (una piña).
double factorDeQuimica(int q) => 0.90 + q.clamp(0, 100) / 500;

/// El sparring de equipo dura dos semanas (siete avances).
const int kAvancesDeSparringDeEquipo = 7;

/// Lo que cuesta traer a un sparring invitado para el campamento de alguien.
const int kCosteSparringInvitado = 3000;

// ── EL PLAN PARA CADA RIVAL ────────────────────────────────────────────────

/// El plan que se prepara con vídeo para la próxima pelea de alguien del
/// establo.
enum PlanDeEstablo { presion, contragolpe, derribos, aLosPuntos }

String nombreDelPlanDeEstablo(PlanDeEstablo p) => switch (p) {
      PlanDeEstablo.presion => 'Presión',
      PlanDeEstablo.contragolpe => 'Contragolpe',
      PlanDeEstablo.derribos => 'Derribos',
      PlanDeEstablo.aLosPuntos => 'A los puntos',
    };

/// Lo que da el plan en la pelea, en puntos de lectura de pelea (de -4 a +6):
/// bien elegido para lo suyo frente a lo del rival, ayuda; mal, estorba.
int encajeDelPlan(PlanDeEstablo p, Fighter suyo, Fighter rival) {
  final num d = switch (p) {
    PlanDeEstablo.presion => (suyo.cardio + suyo.power) - (rival.cardio + rival.chin),
    PlanDeEstablo.contragolpe => (suyo.striking + suyo.fightIq) - (rival.striking + rival.power),
    PlanDeEstablo.derribos => (suyo.grappling - rival.takedownDefense) * 2.0,
    PlanDeEstablo.aLosPuntos => (suyo.cardio + suyo.fightIq) - (rival.power + rival.submissions),
  };
  return (d / 4).round().clamp(-4, 6);
}

/// El plan que mejor encaja.
PlanDeEstablo mejorPlan(Fighter suyo, Fighter rival) =>
    (PlanDeEstablo.values.toList()..sort((a, b) => encajeDelPlan(b, suyo, rival).compareTo(encajeDelPlan(a, suyo, rival))))
        .first;

// ── EL PESO ────────────────────────────────────────────────────────────────

/// Probabilidad de no dar el peso en el pesaje: más cansado, más difícil; con
/// nutricionista, mucho menos.
double probDeNoDarElPeso({required double fatiga, required bool nutricionista}) =>
    ((0.04 + max(0.0, fatiga - 50) / 400) * (nutricionista ? 0.4 : 1.0)).clamp(0.0, 0.5);

/// Lo que se le quita de la bolsa a quien no da el peso (para el rival).
const double kMultaPorPeso = 0.20;

// ── LAS GRADUACIONES DE BJJ ────────────────────────────────────────────────

/// El cinturón de BJJ que le corresponde por su juego de sumisión. Con
/// profesor de BJJ, se gradúa tres puntos antes.
String? cinturonDeBjj(int sumisiones, {bool profesor = false}) {
  final int s = sumisiones + (profesor ? 3 : 0);
  if (s >= 86) return 'negro';
  if (s >= 79) return 'marrón';
  if (s >= 72) return 'morado';
  if (s >= 65) return 'azul';
  return null;
}

const List<String> kCinturonesDeBjj = ['azul', 'morado', 'marrón', 'negro'];

// ── LA RETIRADA ────────────────────────────────────────────────────────────

/// Edad a partir de la que puedes aconsejar a alguien que lo deje.
const int kEdadParaAconsejarRetirada = 33;

// ── CINCO MÁS: LA SALA DE VÍDEO Y EL NEGOCIO DEL GIMNASIO ──────────────────
//
// Aviso del jugador: "cinco nuevas para cada modo". El entrenador estudia en
// vídeo a cada rival, hace pruebas de acceso para captar promesas de su zona,
// da clases a socios (lo que paga las facturas de casi cualquier gimnasio), se
// forma con cursos y abre entrenamientos al público antes de una pelea.

/// Lo que cuesta estudiar a un rival con un analista de vídeo.
const int kCosteDelEstudio = 800;

/// La lectura de pelea que da el estudio del rival; con el curso de análisis
/// de vídeo, un punto más.
int bonusDelEstudio({required bool curso}) => curso ? 3 : 2;

/// Pruebas de acceso: lo que cuestan y cada cuánto se pueden hacer.
const int kCosteDeLasPruebas = 1500;
const int kMesesEntrePruebas = 2;

/// Socios que apuntan a tus clases según tu nombre.
int sociosDelGimnasio({required int nivel, required int campeones, required int peleadores}) =>
    20 + nivel * 10 + campeones * 25 + peleadores * 4;

/// Cuota al mes de cada socio.
const int kCuotaDeSocio = 45;

/// Dar clases quita tiempo: el establo entrena algo menos.
const double kEntrenoConClases = 0.95;

/// Los cursos del entrenador.
enum CursoDeEntrenador { cutman, preparacionFisica, nutricion, analisisDeVideo }

String nombreDelCurso(CursoDeEntrenador c) => switch (c) {
      CursoDeEntrenador.cutman => 'Licencia de cutman',
      CursoDeEntrenador.preparacionFisica => 'Preparación física',
      CursoDeEntrenador.nutricion => 'Nutrición deportiva',
      CursoDeEntrenador.analisisDeVideo => 'Análisis de vídeo',
    };

String descripcionDelCurso(CursoDeEntrenador c) => switch (c) {
      CursoDeEntrenador.cutman => 'En la esquina cierras cortes y curas más entre asaltos.',
      CursoDeEntrenador.preparacionFisica => 'Entrenar cansa un 10% menos a todos.',
      CursoDeEntrenador.nutricion => 'Un 30% menos de fallos en el peso.',
      CursoDeEntrenador.analisisDeVideo => 'Estudiar a un rival da un punto más de lectura de pelea.',
    };

int costeDelCurso(CursoDeEntrenador c) => switch (c) {
      CursoDeEntrenador.cutman => 4000,
      CursoDeEntrenador.preparacionFisica => 6000,
      CursoDeEntrenador.nutricion => 5000,
      CursoDeEntrenador.analisisDeVideo => 7000,
    };

/// Seguidores que trae un entrenamiento abierto, según el carácter.
int seguidoresDelAbierto(String caracter) => caracter == 'Showman' ? 6000 : 2500;
