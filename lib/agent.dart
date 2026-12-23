// agent.dart — Sistema de agentes con contratos y desbloqueo por reputación

class Agent {
  /// Con esto se guarda y se recuerda: no cambia aunque cambie el nombre.
  final String clave;
  final String name;
  final String description;
  final int feePercentage;
  final int reputationBonus;
  final int minReputation;
  final int contractMonths;
  final String tier;

  const Agent({
    required this.clave,
    required this.name,
    required this.description,
    required this.feePercentage,
    required this.reputationBonus,
    required this.minReputation,
    required this.contractMonths,
    required this.tier,
  });
}

class AgentContract {
  /// Con lo que se haya firmado: su comisión y lo que tira de ti
  /// (lib/representantes_de_la_partida.dart).
  Agent agent;
  int monthsRemaining;
  int monthsTotal;
  AgentContract({required this.agent, required this.monthsRemaining, required this.monthsTotal});
  bool get isExpiring => monthsRemaining <= 2;
}

class AgentOffer {
  final Agent agent;
  final int proposedMonths;
  final String pitch;
  AgentOffer({required this.agent, required this.proposedMonths, required this.pitch});
}

const List<Agent> availableAgents = [
  Agent(clave:'agente.ninguno', name:'Sin Representante', description:'Gestionas tu carrera tú solo. Sin comisiones, sin puertas abiertas.', feePercentage:0, reputationBonus:0, minReputation:0, contractMonths:0, tier:'libre'),
  Agent(clave:'agente.ruiz', name:'Paco "El Tío" Ruiz', description:'Conoce a todos los promotores locales de España. Cobra poco y sabe cuándo empujar.', feePercentage:8, reputationBonus:8, minReputation:5, contractMonths:6, tier:'local'),
  Agent(clave:'agente.vidal', name:'Sandra Vidal Management', description:'Agencia pequeña pero ambiciosa. Buenas relaciones con WOW FC y ligas europeas.', feePercentage:10, reputationBonus:12, minReputation:10, contractMonths:6, tier:'local'),
  Agent(clave:'agente.lopez', name:'Mánager Regional López', description:'Especialista en el mercado europeo. Oktagen, KSV y Cage Warlords están en su agenda.', feePercentage:12, reputationBonus:20, minReputation:25, contractMonths:12, tier:'regional'),
  Agent(clave:'agente.eurofight', name:'EuroFight Agency', description:'Agencia con sede en Berlín. Contratos sólidos y buen trato mediático en Europa central.', feePercentage:13, reputationBonus:25, minReputation:35, contractMonths:12, tier:'regional'),
  Agent(clave:'agente.global', name:'Global MMA Partners', description:'Representan a campeones de Rizen, ONI y PFC. Su agenda de contactos vale millones.', feePercentage:15, reputationBonus:38, minReputation:55, contractMonths:18, tier:'internacional'),
  Agent(clave:'agente.apex', name:'Apex Sports Group', description:'Top 5 de agencias del mundo. Negocian bonus, derechos de imagen y apariciones en medios.', feePercentage:17, reputationBonus:45, minReputation:75, contractMonths:18, tier:'internacional'),
  Agent(clave:'agente.hassan', name:'Amir "Golden Boy" Hassan', description:'El mejor del negocio. Habla con los dueños de la UFA, la PFC y la ONI el mismo día.', feePercentage:22, reputationBonus:60, minReputation:95, contractMonths:24, tier:'elite'),
];