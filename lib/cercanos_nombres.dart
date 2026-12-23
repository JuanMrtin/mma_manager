// Los nombres de los tuyos, según de dónde seas. Solo nombres: no se traducen
// (tool/traduccion/extraer.py los salta). Los usa lib/cercanos.dart.
typedef NombresDeCasa = ({List<String> ellas, List<String> ellos});

const Map<String, NombresDeCasa> _porZona = {
  'es': (
    ellas: ['Carmen', 'Pilar', 'Rosa', 'Mercedes', 'Teresa', 'Amparo', 'Lola', 'Manuela', 'Antonia', 'Julia', 'Remedios', 'Aurora'],
    ellos: ['Manuel', 'Antonio', 'Vicente', 'Rafael', 'Emilio', 'Ángel', 'Felipe', 'Domingo', 'Santiago', 'Nacho', 'Quique', 'Óscar', 'Toni', 'Chema'],
  ),
  'la': (
    ellas: ['Rosalía', 'Graciela', 'Marta', 'Norma', 'Estela', 'Yolanda', 'Gloria', 'Silvina', 'Adela', 'Fabiola', 'Marisol', 'Luciana'],
    ellos: ['Héctor', 'Ernesto', 'Raúl', 'Alberto', 'Fabián', 'Mauricio', 'Óscar', 'Gerardo', 'Rodrigo', 'Memo', 'Beto', 'Nicolás', 'Efraín'],
  ),
  'br': (
    ellas: ['Dalva', 'Neusa', 'Ivone', 'Sônia', 'Cleusa', 'Aparecida', 'Tereza', 'Vanessa', 'Luciana', 'Márcia'],
    ellos: ['Valdir', 'Jorge', 'Sebastião', 'Cláudio', 'Wagner', 'Edson', 'Rogério', 'Tiago', 'Cauê', 'Dudu', 'Zeca'],
  ),
  'en': (
    ellas: ['Deborah', 'Linda', 'Maxine', 'Paula', 'Harriet', 'Donna', 'Sheila', 'Maureen', 'Shirley', 'Tina', 'Brenda', 'Martha'],
    ellos: ['Frank', 'Gary', 'Douglas', 'Kenneth', 'Russell', 'Stan', 'Eddie', 'Kyle', 'Travis', 'Craig', 'Neil', 'Howard'],
  ),
  'as': (
    ellas: ['Keiko', 'Harumi', 'Meilin', 'Yuna', 'Anong', 'Akemi', 'Lihua', 'Malee', 'Siriporn', 'Hana'],
    ellos: ['Kenji', 'Takeshi', 'Hiroshi', 'Jun', 'Wei', 'Chen', 'Somsak', 'Daiki', 'Ryo', 'Minho', 'Arthit'],
  ),
  'eu': (
    ellas: ['Irina', 'Helena', 'Natasha', 'Ivana', 'Marta', 'Olga', 'Katarina', 'Milena', 'Ewa', 'Greta'],
    ellos: ['Viktor', 'Milan', 'Andrei', 'Marek', 'Stefan', 'Pavel', 'Luca', 'Goran', 'Henrik', 'Piotr', 'Bruno'],
  ),
};

String zonaDe(String pais) => switch (pais.toLowerCase()) {
      'españa' || 'spain' || 'es' => 'es',
      'brasil' || 'brazil' || 'portugal' => 'br',
      'méxico' || 'argentina' || 'chile' || 'colombia' || 'perú' || 'venezuela' || 'ecuador' || 'uruguay' || 'cuba' ||
      'paraguay' || 'bolivia' || 'panamá' || 'costa rica' || 'guatemala' || 'puerto rico' || 'república dominicana' ||
      'el salvador' || 'honduras' || 'nicaragua' =>
        'la',
      'estados unidos' || 'ee.uu.' || 'canadá' || 'inglaterra' || 'reino unido' || 'irlanda' || 'australia' ||
      'nueva zelanda' || 'escocia' || 'gales' || 'jamaica' || 'sudáfrica' || 'nigeria' || 'camerún' =>
        'en',
      'japón' || 'china' || 'tailandia' || 'corea del sur' || 'corea' || 'filipinas' || 'indonesia' || 'vietnam' ||
      'mongolia' || 'singapur' =>
        'as',
      _ => 'eu',
    };

NombresDeCasa nombresDeCasa(String pais) => _porZona[zonaDe(pais)]!;

/// Quienes mandan en las promotoras, según su zona (lib/promotoras_de_la_partida.dart).
const Map<String, List<String>> apellidosDePromotor = {
  'Europa': ['Brandauer', 'Szalai', 'Novotny', 'Achterberg', 'Lindqvist', 'Bramante', 'Kaczor', 'Vestergaard', 'Ferrand', 'Tarrega'],
  'Rusia': ['Zhilin', 'Karaev', 'Dovlatov', 'Mirzoyan', 'Bekturov', 'Lazarenko', 'Tsvetkov', 'Sadykov', 'Orlenko'],
  'Asia': ['Hayasaka', 'Minamoto', 'Kurogane', 'Fujimori', 'Baek', 'Tanaphon', 'Shirogane', 'Okabe', 'Liang'],
  'América': ['Halloran', 'Whitcomb', 'Beaumont', 'Stokes', 'Mancuso', 'Prescott', 'Villalobos', 'Radcliffe', 'Dunleavy'],
  'Golfo': ['Al Suwaidi', 'Al Harthy', 'Haddad', 'Nasser', 'Al Marri', 'Khoury'],
  'África': ['Okonkwo', 'Diallo', 'Okoro', 'Adeyemi', 'Traoré', 'Mensah'],
};
