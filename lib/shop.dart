import 'fighter.dart';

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

class ShopItem {
  String name;
  String description;
  int price;
  Function(Fighter) applyEffect;

  ShopItem(this.name, this.description, this.price, this.applyEffect);
}

List<ShopItem> availableShopItems = [
  ShopItem(
    "Campamento en Altitud", 
    "Sube +5 de Cardio de forma permanente.", 
    3000, 
    (f) => f.cardio = (f.cardio + 5).clamp(1, f.maxCardio)
  ),
  ShopItem(
    "Campaña de Marketing", 
    "Aumenta tu Atractivo Comercial (+10 Carisma).", 
    5000, 
    (f) => f.charisma = (f.charisma + 10).clamp(1, 100)
  ),
  // --- NUEVO: CIRUGÍAS PARA RECUPERAR DAÑO PERMANENTE ---
  ShopItem(
    "Cirugía Maxilofacial Premium", 
    "Restaura tu Límite Máximo de Barbilla (+2 maxChin).", 
    15000, 
    (f) {
      f.maxChin = (f.maxChin + 2).clamp(1, 100);
      f.chin = (f.chin + 2).clamp(1, f.maxChin);
    }
  ),
  ShopItem(
    "Terapia de Células Madre", 
    "Restaura Límite de Cardio y Poder (+2 Máximos).", 
    20000, 
    (f) {
      f.maxCardio = (f.maxCardio + 2).clamp(1, 100);
      f.cardio = (f.cardio + 2).clamp(1, f.maxCardio);
      f.maxPower = (f.maxPower + 2).clamp(1, 100);
      f.power = (f.power + 2).clamp(1, f.maxPower);
    }
  ),
  ShopItem(
    "Psicólogo Deportivo", 
    "Sube tu Moral al 100%.", 
    2500, 
    (f) => f.morale = 100
  ),
];