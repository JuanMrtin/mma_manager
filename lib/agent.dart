class Agent {
  String name;
  String description;
  int feePercentage; // Porcentaje que se quedan de la bolsa de pelea (0 a 30)
  int reputationBonus; // Bonus extra que suman a la reputación del peleador

  Agent({
    required this.name,
    required this.description,
    required this.feePercentage,
    required this.reputationBonus,
  });
}

List<Agent> availableAgents = [
  Agent(
    name: "Sin Agente (Tú mismo)",
    description: "Negocias tus propios contratos. No pagas comisiones, pero nadie te ayuda a subir tu caché.",
    feePercentage: 0,
    reputationBonus: 0,
  ),
  Agent(
    name: "Mánager Regional",
    description: "Conoce a promotores locales. Te ayuda a entrar en ligas de nivel medio más rápido.",
    feePercentage: 10,
    reputationBonus: 15,
  ),
  Agent(
    name: "Agencia Internacional",
    description: "Tienen contactos en Europa y Asia. Imprescindible para dar el salto al extranjero.",
    feePercentage: 15,
    reputationBonus: 35,
  ),
  Agent(
    name: "Súper Agente (Estilo Ali)",
    description: "El mejor del negocio. Si estás con él, las puertas de la UFA se abren solas. Es muy caro.",
    feePercentage: 25,
    reputationBonus: 60,
  ),
];