// Las palabras con las que la prensa reconoce de qué habla una breve
// (prensa.dart, categoriaDeBreve). Son lógica, no se pintan: este archivo no
// pasa por las traducciones (tool/traduccion/extraer.py, EXCLUIR). También
// las palabras de los conceptos de las cuentas, para su icono en el banco.

/// «Fulano gana a Mengano en tal sitio por KO» y «Fulano, oro en tal sitio».
final RegExp kUnCombate = RegExp(r' gana a .+ en .+ por '), kUnaMedalla = RegExp(r', (oro|plata|bronce) en ');

/// Por orden: la primera categoría cuyas palabras aparezcan.
const List<(String, List<String>)> kClavesDeBreve = [
  // Lo de casa, lo primero: «gala para el hospital» no es una lesión.
  ('casa', ['cumpleaños', 'cumple años', 'es padre', 'se casa con', 'gala benéfica', 'inocente, inocente', '1 de abril']),
  ('negocio', ['cierra acuerdo con']),
  ('torneo', ['competirá en', 'no va a']),
  ('lesion', ['lesion', 'lesión', 'de baja', 'días de baja', 'se cae de la pelea', 'hospital', 'neurológic']),
  ('retirada', ['cuelga los guantes', 'se retira a los', 'retirada']),
  ('sancion', ['suspensión', 'sanción', 'multa', 'comisión']),
  ('sorpresa', ['sorpresa', 'batacazo', 'campanada']),
  ('titulo', ['campeón', 'cinturón', 'título']),
  ('fichaje', ['ficha', 'firma', 'contrato']),
  ('rivalidad', ['rivalidad', 'cara a cara', 'tangana', 'provoca', 'empujón', 'conferencia']),
  ('negocio', ['inversión', 'negocio', 'marca', 'academia', 'promotora', 'patrocin']),
  ('torneo', ['torneo', 'grand prix', 'cuartos', 'semifinal', 'final de']),
  ('peso', ['falla el peso', 'sube a', 'baja a', 'báscula', 'peso']),
  ('entrenador', ['entrenador', 'gimnasio', 'establo', 'esquina']),
  ('resultado', ['gana', 'noquea', 'somete', 'cae ante', 'vence', 'pierde']),
];

/// Los conceptos de las cuentas, por grupos (phone/apps_utiles.dart).
const List<(String, List<String>)> kClavesDeConcepto = [
  ('pelea', ['bolsa', 'pelea', 'bono', 'premio']),
  ('marcas', ['patrocin', 'marca', 'ropa']),
  ('gimnasio', ['gimnasio', 'entren', 'campamento', 'sparring', 'staff', 'equipo', 'dieta', 'nutri']),
  ('casa', ['vida', 'casa', 'personal', 'boda', 'familia']),
  ('multas', ['multa', 'sanción', 'comisión']),
  ('negocios', ['inversi', 'negocio', 'academia', 'clases']),
  ('salud', ['médic', 'clínica', 'cirug', 'lesión', 'psicól', 'pruebas']),
  ('viajes', ['viaje', 'vuelo', 'hotel']),
  ('eventos', ['anuncio', 'evento', 'aparición', 'encuentro']),
];
