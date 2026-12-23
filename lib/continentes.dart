// Qué país es de qué continente: solo claves, no se traduce ni se enseña.
const Map<String, String> _continentes = {
  'América': 'Argentina,Bolivia,Brasil,Canadá,Chile,Colombia,Costa Rica,Cuba,Ecuador,EE.UU.,El Salvador,Guatemala,Guyana,Haití,Honduras,Jamaica,México,Nicaragua,Panamá,Paraguay,Perú,Puerto Rico,República Dominicana,Surinam,Trinidad y Tobago,Uruguay,Venezuela',
  'África': 'Angola,Argelia,Burkina Faso,Cabo Verde,Camerún,Congo,Costa de Marfil,Egipto,Etiopía,Gabón,Ghana,Guinea,Kenia,Madagascar,Mali,Marruecos,Mauricio,Mozambique,Nigeria,RD Congo,República Democrática del Congo,Ruanda,Senegal,Sudáfrica,Tanzania,Túnez,Uganda,Zambia,Zimbabue',
  'Asia': 'Afganistán,Arabia Saudí,Australia,Bahréin,Baréin,Birmania,Camboya,Catar,China,Corea del Norte,Corea del Sur,Emiratos,Emiratos Árabes,Filipinas,Guam,Hong Kong,India,Indonesia,Irak,Irán,Japón,Jordania,Kazajistán,Kirguistán,Kuwait,Laos,Líbano,Malasia,Mongolia,Nepal,Nueva Zelanda,Pakistán,Palestina,Samoa,Singapur,Siria,Tailandia,Taiwán,Tayikistán,Tonga,Turkmenistán,Uzbekistán,Vietnam',
};
final Map<String, String> _continente = {for (final e in _continentes.entries) for (final p in e.value.split(',')) p: e.key};

/// Con quién se juega lo continental un país (Oceanía va con Asia, como en judo).
String continenteDe(String pais) => _continente[pais] ?? 'Europa';
