// Los prospectos que señaló el jugador (diciembre de 2026): "los grandes
// prospectos quiero que lleguen a la UFC casi siempre; como mínimo nivel de top
// 15, y luego dependerá de sus victorias. Los buenos, buenos pero no tanto".
// 2 = gran prospecto, 1 = buen prospecto. Nombres de la base (retocados): si
// se peina con `retocar.py reales`, cambiarlos aquí también.
// Lo usan `proyectarBase` y `evolucionar` (lib/world_sim.dart).
const Map<String, int> kProspectosFijos = {
  'David Hervás': 2,
  'Pepe Torrejón': 2,
  'Manuel del Vallejo': 2,
  'Miguel Navarros': 2,
  'Diego Esteban': 2,
  'Daniel Richardet': 2,
  'Antonio Fofirco': 1,
  'Theo Bashfield': 1,
};

/// Los españoles que SPANISH MMA sigue fuera de las ligas de España (AFL y
/// WOW, donde vale su nacionalidad): los treinta que mandó el jugador en
/// diciembre de 2026 y los de la UFA. El país que se deduce del nombre no
/// basta fuera de casa: un «Mauricio» de la UFA salía español.
const Set<String> kEspanolesConocidos = {
  'David Hervás', 'Pepe Torrejón', 'Manuel del Vallejo', 'Oriol Arezki', 'Miguel Navarros',
  'Luis Felipe Pico Garros', 'Antonio Fofirco', 'Diego Esteban', 'Jonathan Garcés', 'Theo Bashfield',
  'Gino van Steijn', 'Zebenzui Ruizo', 'Kevin Perdoso', 'Ignacio Campillo', 'Diego G. Levantino',
  'Ahmed El Idrissy', 'Kevin Corderas', 'Ignacio Capellán', 'Pablo Colgan', 'Ruben Diao',
  'Javier Cabrero', 'Daniel Richardet', 'Enrique Expositos', 'Josep Flores', 'Borja Garcés',
  'David Moraes', 'Diego Visanzaya', 'Dario Monroe', 'Oscar Marques', 'Gabriel Gomar',
  // En la UFA.
  'Ilia Topurava', 'Aleksandre Topurava', 'Joel Alvarado', 'Fabia Sintas', 'Hecher Sosua',
  'Abner Lloveros', 'Daniel Barao',
};
