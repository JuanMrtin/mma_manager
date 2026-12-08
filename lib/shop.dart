
class Sponsor {
  String name;
  String description;
  int monthlyIncome;
  int minReputation;

  Sponsor(this.name, this.description, this.monthlyIncome, this.minReputation);
}

List<Sponsor> availableSponsors = [
  Sponsor("Sin Patrocinador", "No tienes apoyo externo.", 0, 0),
  Sponsor("Gimnasio Local", "Te pagan por llevar su logo.", 250, 10),
  Sponsor("Marca de Suplementos", "Descuentos y un fijo mensual.", 1200, 30),
  Sponsor("Bebida Energética X", "Contrato regional.", 3500, 60),
  Sponsor("Ropa Deportiva Global", "Contrato de estrella mundial.", 10000, 100),
];

// --- NUEVO: ENTRENADORES DE ESQUINA (CORNERS) ---
class Cornerman {
  String name;
  String description;
  int costPerFight;
  int healBonus; // Cuánta salud curan entre rounds
  int staminaBonus; // Cuánta estamina recuperan entre rounds

  Cornerman(this.name, this.description, this.costPerFight, this.healBonus, this.staminaBonus);
}

List<Cornerman> availableCorners = [
  Cornerman("Tu Hermano (Amateur)", "Grita mucho, ayuda poco. Gratis.", 0, 0, 0),
  Cornerman("Cutman Local", "Sabe cerrar cortes y poner hielo.", 1000, 10, 5),
  Cornerman("Coach de Élite", "Lectura táctica perfecta y masajes recuperadores.", 4000, 15, 20),
  Cornerman("Esquina Legendaria", "El mejor equipo del mundo. Te curan como por arte de magia.", 12000, 25, 35),
];

// La vieja lista de la clínica (+2 de barbilla por 15.000, +5 de cardio por
// 3.000, sin límite) se quitó en diciembre de 2026: ahora es lib/cuerpo.dart.
