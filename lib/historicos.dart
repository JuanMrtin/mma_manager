// GENERADO por tool/nombres/historicos.py. No editar a mano.
//
// Los mejores de la historia de cada deporte (null, la jaula) y los salones de la
// fama que existen de verdad. Con los nombres retocados: los reales van en el
// paquete de la comunidad.
import 'disciplinas.dart';

/// Alguien que está en la historia de un deporte.
class Leyenda {
  final String nombre, pais, nota;

  /// Oros olímpicos y títulos mundiales; 0, no se cuenta.
  final int oros, mundiales;
  const Leyenda(this.nombre, this.pais, {this.oros = 0, this.mundiales = 0, this.nota = ''});
}

/// Un salón de la fama que existe.
class SalonReal {
  final String nombre;
  final List<String> miembros;
  const SalonReal(this.nombre, this.miembros);
}

const Map<Deporte?, List<Leyenda>> kMejoresDeSiempre = {
  null: [
    Leyenda('Jon Jong', 'EE.UU.', nota: 'Campeón del semipesado y del pesado.'),
    Leyenda('Georges St-Pierce', 'Canadá', nota: 'Campeón del wélter y del medio.'),
    Leyenda('Anderson Silvano', 'Brasil', nota: 'Dieciséis victorias seguidas en la grande.'),
    Leyenda('Fedor Emelianeko', 'Rusia', nota: 'Rey de los pesados en Japón: casi diez años sin perder.'),
    Leyenda('Khabib Nurmagometov', 'Rusia', nota: 'Se retiró con 29-0.'),
    Leyenda('Demetrious Johnsson', 'EE.UU.', nota: 'Once defensas seguidas en el mosca.'),
    Leyenda('Islam Makhanov', 'Rusia', nota: 'Campeón del ligero y del wélter.'),
    Leyenda('Alexander Vulkanoski', 'Australia', nota: 'Campeón del pluma en dos etapas.'),
    Leyenda('Jose Alda', 'Brasil', nota: 'Rey del pluma durante años.'),
    Leyenda('Amanda Nunez', 'Brasil', nota: 'Campeona en dos divisiones.'),
  ],
  Deporte.boxeo: [
    Leyenda('Muhammad Aliev', 'EE.UU.', nota: 'Tres veces campeón del mundo del peso pesado.'),
    Leyenda('Sugar Ray Robinet', 'EE.UU.', nota: 'Campeón del wélter y cinco veces del medio.'),
    Leyenda('Joe Loud', 'EE.UU.', nota: 'Veinticinco defensas del peso pesado.'),
    Leyenda('Manny Pacquizo', 'Filipinas', nota: 'Campeón en ocho divisiones.'),
    Leyenda('Henry Armstring', 'EE.UU.', nota: 'Tres cinturones a la vez en tres pesos.'),
    Leyenda('Roberto Durban', 'Panamá', nota: 'Campeón en cuatro divisiones.'),
    Leyenda('Willie Peper', 'EE.UU.', nota: 'El pluma al que casi no se podía tocar.'),
    Leyenda('Floyd Mayweatner', 'EE.UU.', nota: 'Se retiró con 50-0.'),
    Leyenda('Sugar Ray Leong', 'EE.UU.', nota: 'Campeón en cinco divisiones.'),
    Leyenda('Rocky Marcos', 'EE.UU.', nota: 'Se retiró con 49-0.'),
    Leyenda('Julio Cesar Chavana', 'México', nota: 'Campeón en tres divisiones.'),
    Leyenda('Mike Tysono', 'EE.UU.', nota: 'El campeón del peso pesado más joven de la historia.'),
  ],
  Deporte.sinGuantes: [
    Leyenda('Tom Crebb', 'Reino Unido', nota: 'Campeón de Inglaterra a puño limpio.'),
    Leyenda('Jem Macena', 'Reino Unido', nota: 'Campeón sin guantes y padre del boxeo con ellos.'),
    Leyenda('John L. Sullian', 'EE.UU.', nota: 'El último gran campeón a puño limpio.'),
    Leyenda('Daniel Mendes', 'Reino Unido', nota: 'El primero que peleó con técnica.'),
    Leyenda('Tom Sayik', 'Reino Unido', nota: 'Su pelea contra un americano paralizó el país.'),
  ],
  Deporte.kickboxing: [
    Leyenda('Ernesto Hoon', 'Países Bajos', nota: 'Cuatro Grand Prix mundiales.'),
    Leyenda('Semmy Schisani', 'Países Bajos', nota: 'Cuatro Grand Prix mundiales.'),
    Leyenda('Peter Aeras', 'Países Bajos', nota: 'Tres Grand Prix mundiales.'),
    Leyenda('Rico Verhoevan', 'Países Bajos', nota: 'Reinó muchos años entre los pesados.'),
    Leyenda('Remy Bonjasbay', 'Países Bajos', nota: 'Tres Grand Prix mundiales.'),
    Leyenda('Giorgio Petroski', 'Italia', nota: 'El más fino de los pesos medios.'),
    Leyenda('Buakaw Banchanbek', 'Tailandia', nota: 'Dos veces campeón del torneo de 70 kilos.'),
    Leyenda('Masato Kobayani', 'Japón', nota: 'Dos veces campeón del torneo de 70 kilos.'),
    Leyenda('Andy Hughes', 'Suiza', nota: 'Ganó el Grand Prix mundial de 1996.'),
  ],
  Deporte.muayThai: [
    Leyenda('Samart Payakaron', 'Tailandia', nota: 'Campeón del gran estadio en cuatro pesos y del mundo de boxeo.'),
    Leyenda('Dieselnoi Chor Thanasukyan', 'Tailandia', nota: 'El rey de la rodilla.'),
    Leyenda('Saenchaikul', 'Tailandia', nota: 'Campeón del gran estadio en cuatro pesos.'),
    Leyenda('Apidej Sit-Hirao', 'Tailandia', nota: 'La leyenda de los años sesenta.'),
    Leyenda('Namsaknoi Yudthagarngaman', 'Tailandia', nota: 'Campeón del gran estadio durante años.'),
    Leyenda('Nong-O Gaiyanghao', 'Tailandia', nota: 'Campeón del estadio y de la grande de Asia.'),
    Leyenda('Karuhat Sor Supawson', 'Tailandia', nota: 'De los más técnicos de los noventa.'),
    Leyenda('Ramon Dekkerse', 'Países Bajos', nota: 'El europeo que conquistó Tailandia.'),
    Leyenda('Somrak Khamsut', 'Tailandia', nota: 'Oro olímpico de boxeo y figura del muay thai.'),
  ],
  Deporte.sanda: [
    Leyenda('Liu Hailai', 'China', nota: 'El primer rey de reyes del sanda.'),
    Leyenda('Muslim Salimov', 'Rusia', nota: 'Varios Mundiales y rey del sanda.'),
  ],
  Deporte.jiujitsu: [
    Leyenda('Roger Graves', 'Brasil', mundiales: 10),
    Leyenda('Marcus Almelik', 'Brasil', mundiales: 13),
    Leyenda('Marcelo Garros', 'Brasil', mundiales: 5),
    Leyenda('Lucas Lepecki', 'Brasil', mundiales: 7),
    Leyenda('Beatriz Mesquea', 'Brasil', nota: 'Campeona del mundo una y otra vez.'),
    Leyenda('Leandro La', 'Brasil', nota: 'Campeón del mundo en varios pesos.'),
    Leyenda('Rafael Mendez', 'Brasil', nota: 'El que cambió el juego de los ligeros.'),
    Leyenda('Rubens Charleson', 'Brasil', nota: 'Leyenda del peso pluma.'),
    Leyenda('Alexandre Ribeiko', 'Brasil', nota: 'Campeón del peso y del absoluto.'),
  ],
  Deporte.sinGi: [
    Leyenda('Gordon Ryano', 'EE.UU.', nota: 'El más dominante del grappling actual.'),
    Leyenda('Andre Galvan', 'Brasil', nota: 'Campeón de peso y de superpelea durante años.'),
    Leyenda('Marcelo Garros', 'Brasil', nota: 'Cuatro oros en el gran torneo.'),
    Leyenda('Roger Graves', 'Brasil', nota: 'Ganó su peso y el absoluto, todo por sumisión.'),
    Leyenda('Royler Graves', 'Brasil', nota: 'Tres oros seguidos en el gran torneo.'),
    Leyenda('Ricardo Aronov', 'Brasil', nota: 'Campeón de su peso y de superpelea.'),
    Leyenda('Dean Listera', 'EE.UU.', nota: 'El que enseñó a atacar las piernas.'),
  ],
  Deporte.libre: [
    Leyenda('Buvaisar Saito', 'Rusia', oros: 3, mundiales: 6),
    Leyenda('Alexander Medvedev', 'Bielorrusia', oros: 3, mundiales: 7),
    Leyenda('Kaori Ichijo', 'Japón', oros: 4, mundiales: 10),
    Leyenda('Saori Yoshinoda', 'Japón', oros: 3, mundiales: 13),
    Leyenda('Sergei Beloglanov', 'Rusia', oros: 2, mundiales: 6),
    Leyenda('Arsen Fadzaliev', 'Rusia', oros: 2, mundiales: 6),
    Leyenda('John Smish', 'EE.UU.', oros: 2, mundiales: 4),
    Leyenda('Jordan Burrouglas', 'EE.UU.', oros: 1, mundiales: 6),
    Leyenda('Dan Gabner', 'EE.UU.', oros: 1, mundiales: 1),
  ],
  Deporte.greco: [
    Leyenda('Aleksandr Kareem', 'Rusia', oros: 3, mundiales: 9),
    Leyenda('Mijain Lopes', 'Cuba', oros: 5, mundiales: 5),
    Leyenda('Carl Westergen', 'Suecia', oros: 3),
    Leyenda('Valery Rezantsov', 'Rusia', oros: 2, mundiales: 5),
    Leyenda('Hamza Yerlikasa', 'Turquía', oros: 2),
    Leyenda('Armen Nazarnia', 'Bulgaria', oros: 2),
    Leyenda('Roman Vladev', 'Rusia', oros: 2),
  ],
  Deporte.judo: [
    Leyenda('Teddy Ring', 'Francia', oros: 3, mundiales: 11),
    Leyenda('Yasuhiro Yamashima', 'Japón', oros: 1, mundiales: 4),
    Leyenda('Tadahiro Nomurodov', 'Japón', oros: 3, mundiales: 1),
    Leyenda('Ryoko Tang', 'Japón', oros: 2, mundiales: 7),
    Leyenda('Anton Geesick', 'Países Bajos', oros: 1, mundiales: 2),
    Leyenda('Shohei Onorez', 'Japón', oros: 2, mundiales: 3),
    Leyenda('David Douilet', 'Francia', oros: 2, mundiales: 4),
    Leyenda('Kosei Inouye', 'Japón', oros: 1, mundiales: 3),
    Leyenda('Jeon Ki-youne', 'Corea del Sur', oros: 1, mundiales: 3),
    Leyenda('Ingrid Berghmanas', 'Bélgica', mundiales: 6),
    Leyenda('Masahiko Kim', 'Japón', nota: 'La llave que lleva su nombre la sigue haciendo todo el mundo.'),
  ],
  Deporte.sambo: [
    Leyenda('Murat Hasanbek', 'Rusia', mundiales: 11),
    Leyenda('Svetlana Galymuly', 'Rusia', mundiales: 7),
    Leyenda('Rais Rahmatulan', 'Rusia', mundiales: 7),
    Leyenda('Marina Mokhnatkita', 'Rusia', mundiales: 7),
    Leyenda('Sergey Lopovak', 'Rusia', mundiales: 6),
    Leyenda('Jeykhun Mammadzada', 'Azerbaiyán', mundiales: 6),
    Leyenda('Viktor Savio', 'Ucrania', mundiales: 6),
  ],
  Deporte.combatSambo: [
    Leyenda('Fedor Emelianeko', 'Rusia', mundiales: 4),
    Leyenda('Khabib Nurmagometov', 'Rusia', mundiales: 2),
    Leyenda('Vitaly Minami', 'Rusia', nota: 'Varios Mundiales y pesado invicto en la jaula.'),
    Leyenda('Yaroslav Amelin', 'Ucrania', mundiales: 4),
  ],
  Deporte.karate: [
    Leyenda('Rafael Aghajani', 'Azerbaiyán', nota: 'Varios Mundiales y plata olímpica.'),
    Leyenda('Sandra Sanches', 'España', oros: 1, nota: 'Oro olímpico en kata.'),
    Leyenda('Ryo Kiyuka', 'Japón', oros: 1, nota: 'Oro olímpico en kata.'),
    Leyenda('Luigi Bush', 'Italia', oros: 1),
    Leyenda('Steven Da Cosme', 'Francia', oros: 1),
    Leyenda('Feryal Abdelhamed', 'Egipto', oros: 1),
    Leyenda('Antonio Diao', 'Venezuela', mundiales: 2),
    Leyenda('Damian Quinteiro', 'España', nota: 'Plata olímpica en kata.'),
  ],
  Deporte.taekwondo: [
    Leyenda('Hadi Saenz', 'Irán', oros: 2),
    Leyenda('Chen Zhou', 'China', oros: 2),
    Leyenda('Jung Kook-hyuk', 'Corea del Sur', mundiales: 4),
    Leyenda('Hwang Kyung-seok', 'Corea del Sur', oros: 2),
    Leyenda('Jade Jonas', 'Reino Unido', oros: 2),
    Leyenda('Wu Jin', 'China', oros: 2),
    Leyenda('Cha Dong-minev', 'Corea del Sur', oros: 1),
    Leyenda('Joel Gonzales', 'España', oros: 1),
    Leyenda('Servet Tazeguly', 'Turquía', oros: 1),
  ],
  Deporte.boxeoAmateur: [
    Leyenda('Teofilo Steveson', 'Cuba', oros: 3, mundiales: 3),
    Leyenda('Felix Savio', 'Cuba', oros: 3, mundiales: 6),
    Leyenda('Laszlo Pape', 'Hungría', oros: 3),
    Leyenda('Vasyl Lomachento', 'Ucrania', oros: 2, mundiales: 2),
    Leyenda('Julio Cesar La Crute', 'Cuba', oros: 2),
    Leyenda('Zou Shimizu', 'China', oros: 2),
    Leyenda('Mario Kinderman', 'Cuba', oros: 2),
    Leyenda('Hector Vines', 'Cuba', oros: 2),
    Leyenda('Robeisy Ramires', 'Cuba', oros: 2),
  ],
  Deporte.fullContact: [
    Leyenda('Bill Wallate', 'EE.UU.', nota: 'Se retiró como campeón sin haber perdido.'),
    Leyenda('Benny Urquhart', 'EE.UU.', nota: 'El pionero que todos imitaron.'),
    Leyenda('Joe Lewin', 'EE.UU.', nota: 'Uno de los padres del full contact.'),
    Leyenda('Don Wilzon', 'EE.UU.', nota: 'Campeón en muchas organizaciones.'),
    Leyenda('Dominique Valerio', 'Francia', nota: 'El pionero en Europa.'),
  ],
  Deporte.lethwei: [
    Leyenda('Dave Ledic', 'Canadá', nota: 'Campeón del peso abierto en Birmania.'),
    Leyenda('Tun Tun Minus', 'Birmania', nota: 'Figura de los pesos grandes.'),
    Leyenda('Too Toi', 'Birmania', nota: 'Ídolo en su país.'),
  ],
  Deporte.universitaria: [
    Leyenda('Cael Sanderon', 'EE.UU.', nota: 'Invicto en la universidad: 159-0.'),
    Leyenda('Dan Gabner', 'EE.UU.', nota: 'Una sola derrota en la universidad.'),
    Leyenda('Pat Smish', 'EE.UU.', nota: 'El primero con cuatro títulos.'),
    Leyenda('Kyle Dakenov', 'EE.UU.', nota: 'Cuatro títulos en cuatro pesos distintos.'),
    Leyenda('Yianni Diakomihales', 'EE.UU.', nota: 'Cuatro títulos nacionales.'),
    Leyenda('John Smish', 'EE.UU.', nota: 'Dos títulos nacionales.'),
    Leyenda('David Taylon', 'EE.UU.', nota: 'Dos títulos nacionales.'),
    Leyenda('Spencer Leo', 'EE.UU.', nota: 'Tres títulos nacionales.'),
  ],
  Deporte.soloSumision: [
    Leyenda('Gordon Ryano', 'EE.UU.', nota: 'El más dominante del grappling actual.'),
    Leyenda('Garry Tonelli', 'EE.UU.', nota: 'Buscaba la sumisión desde cualquier sitio.'),
    Leyenda('Eddie Cumminus', 'EE.UU.', nota: 'Pionero de las llaves de pierna.'),
    Leyenda('Craig Jonas', 'Australia', nota: 'El de los finales por las piernas.'),
  ],
};

const Map<Deporte?, SalonReal> kSalonesDeVerdad = {
  null: SalonReal('Salón de la Fama de la UFA', ['Royce Grachev', 'Ken Shamolov', 'Dan Severino', 'Randy Coutune', 'Chuck Liddill', 'Matt Hugh', 'B.J. Pena', 'Ronda Rousal', 'Michael Bispo', 'Georges St-Pierce', 'Daniel Corma', 'Khabib Nurmagometov', 'Jose Alda', 'Anderson Silvano', 'Joanna Jedrzejczuk', 'Amanda Nunez', 'Demetrious Johnsson', 'Dominick Crute']),
  Deporte.boxeo: SalonReal('Salón de la Fama Internacional del Boxeo', ['Muhammad Aliev', 'Sugar Ray Robinet', 'Joe Loud', 'Rocky Marcos', 'Willie Peper', 'Henry Armstring', 'Sugar Ray Leong', 'Marvin Haga', 'Roberto Durban', 'Julio Cesar Chavana', 'Mike Tysono', 'Floyd Mayweatner', 'Manny Pacquizo', 'Gennadiy Golovin']),
  Deporte.kickboxing: SalonReal('Salón de la Fama GLORYA', ['Semmy Schisani', 'Joe Valtellili', 'Alex Pereda']),
  Deporte.jiujitsu: SalonReal('Salón de la Fama IBJJK', ['Roger Graves', 'Marcelo Garros', 'Marcus Almelik', 'Andre Galvan', 'Rafael Mendez', 'Lucas Lepecki', 'Beatriz Mesquea', 'Gabi Garros', 'Kyra Graves', 'Leandro La', 'Alexandre Ribeiko', 'Saulo Ribeiko']),
  Deporte.sinGi: SalonReal('Salón de la Fama ADKC', ['Roger Graves', 'Andre Galvan', 'Marcelo Garros', 'Royler Graves', 'Renzo Grachev', 'Ricardo Aronov', 'Mario Sperto', 'Dean Listera', 'Rafael Mendez', 'Saulo Ribeiko', 'Alexandre Ribeiko', 'Jean Jacques Machach', 'Ronaldo Sousa', 'Fabricio Werdim']),
  Deporte.libre: SalonReal('Salón de la Fama UWV', ['Saori Yoshinoda', 'Kaori Ichijo', 'Mavlet Batinic', 'Tonya Verbeck']),
  Deporte.greco: SalonReal('Salón de la Fama UWV', ['Aleksandr Kareem', 'Pertti Ukkoma', 'Gheorghe Berceahu', 'Levon Julfalakian']),
  Deporte.judo: SalonReal('Salón de la Fama IJK', ['Anton Geesick', 'Yasuhiro Yamashima', 'Ryoko Tang', 'Kosei Inouye', 'Ingrid Berghmanas', 'David Douilet', 'Jeon Ki-youne', 'Willem Rus', 'Neil Adamov', 'Robert Van de Wallin', 'Driulis Gonzales', 'Hitoshi Sainz', 'Ayumi Tanimura']),
  Deporte.sambo: SalonReal('Salón de la Fama FIAZ', ['Murat Hasanbek', 'Svetlana Galymuly', 'Rais Rahmatulan', 'Marina Mokhnatkita', 'Sergey Lopovak', 'Jeykhun Mammadzada', 'Viktor Savio', 'Huseyin Khaibulatov', 'Ilya Khlybaev', 'Vladimir Shkaliev']),
  Deporte.combatSambo: SalonReal('Salón de la Fama FIAZ', ['Fedor Emelianeko']),
  Deporte.taekwondo: SalonReal('Salón de la Fama WTK', ['Jung Kook-hyuk', 'Chen Zhou']),
  Deporte.universitaria: SalonReal('Salón de la Fama Nacional de la Lucha', ['Dan Gabner', 'John Smish', 'Cael Sanderon']),
};
