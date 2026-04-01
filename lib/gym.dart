enum GymSpecialty { striking, grappling, balanced }

class Gym {
  String name;
  String description;
  GymSpecialty specialty;
  int monthlyCost;
  int qualityMultiplier; // De 1 a 3. Define cuánto suben las stats.

  Gym({
    required this.name,
    required this.description,
    required this.specialty,
    required this.monthlyCost,
    required this.qualityMultiplier,
  });
}

// Lista global de gimnasios disponibles en el juego
List<Gym> availableGyms = [
  Gym(
    name: "Tiger Muay Thai (Tailandia)",
    description: "Especialistas en striking brutal y poder de KO.",
    specialty: GymSpecialty.striking,
    monthlyCost: 1500,
    qualityMultiplier: 2,
  ),
  Gym(
    name: "Brazilian Masters (Río de Janeiro)",
    description: "La élite del Jiu-Jitsu y control en el suelo.",
    specialty: GymSpecialty.grappling,
    monthlyCost: 1500,
    qualityMultiplier: 2,
  ),
  Gym(
    name: "American Elite Team (Florida)",
    description: "Gimnasio híbrido de primer nivel. Muy caro, pero mejora todo.",
    specialty: GymSpecialty.balanced,
    monthlyCost: 3500,
    qualityMultiplier: 3,
  ),
  Gym(
    name: "Gimnasio Local (Tu Barrio)",
    description: "Barato, equilibrado, pero el progreso es lento.",
    specialty: GymSpecialty.balanced,
    monthlyCost: 300,
    qualityMultiplier: 1,
  ),
];