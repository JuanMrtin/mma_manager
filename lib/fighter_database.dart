import 'fighter.dart';

const List<String> weightClasses = [
  "Flyweight (125 lbs)", "Bantamweight (135 lbs)", "Featherweight (145 lbs)",
  "Lightweight (155 lbs)", "Welterweight (170 lbs)", "Middleweight (185 lbs)",
  "Light Heavyweight (205 lbs)", "Heavyweight (265 lbs)"
];

List<Fighter> generateDatabase() {
  return [
    // ========================================================================
    // 🥇 LÍDER INDISCUTIBLE: UFC (Ultimate Fighting Championship)
    // Ranks: 0 (Campeón) hasta el 19
    // ========================================================================
    
    // --- UFC: Heavyweight (265 lbs) ---
    Fighter(name: "John Jones", nickname: "Bones", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 92, grappling: 98, submissions: 95, takedownDefense: 98, power: 85, cardio: 90, chin: 95, discipline: 70, injuryProneness: 85, fightIq: 100, charisma: 95)..rank=0..wins=27..losses=1..kos=10..subs=7..leagueTag='UFA',

    Fighter(name: "Tom Aspinol", nickname: "El Oso", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 95, grappling: 85, submissions: 80, takedownDefense: 85, power: 95, cardio: 88, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 85)..rank=1..wins=14..losses=3..kos=10..subs=4..leagueTag='UFA',

    Fighter(name: "Ciril Gan", nickname: "Bon Gamin", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 98, grappling: 65, submissions: 60, takedownDefense: 75, power: 88, cardio: 95, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 92, charisma: 90)..rank=2..wins=12..losses=2..kos=6..subs=3..leagueTag='UFA',

    Fighter(name: "Sergei Pavlo", nickname: "El Ruso Blanco", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 90, grappling: 70, submissions: 60, takedownDefense: 80, power: 99, cardio: 80, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=3..wins=18..losses=2..kos=15..subs=0..leagueTag='UFA',

    Fighter(name: "Curtis Blayde", nickname: "Razor", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 82, grappling: 95, submissions: 75, takedownDefense: 90, power: 88, cardio: 85, chin: 82, discipline: 92, injuryProneness: 80, fightIq: 88, charisma: 75)..rank=4..wins=17..losses=4..kos=12..subs=0..leagueTag='UFA',

    Fighter(name: "Alex Volkov", nickname: "Drago", age: 35, weightClass: "Heavyweight (265 lbs)", striking: 90, grappling: 75, submissions: 70, takedownDefense: 85, power: 85, cardio: 88, chin: 88, discipline: 95, injuryProneness: 85, fightIq: 90, charisma: 80)..rank=5..wins=37..losses=10..kos=24..subs=3..leagueTag='UFA',

    Fighter(name: "Jailton Almeid", nickname: "Malhadinho", age: 32, weightClass: "Heavyweight (265 lbs)", striking: 75, grappling: 96, submissions: 92, takedownDefense: 80, power: 80, cardio: 85, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 78)..rank=6..wins=20..losses=3..kos=7..subs=12..leagueTag='UFA',

    Fighter(name: "Serghei Spiv", nickname: "Oso Polar", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 78, grappling: 90, submissions: 88, takedownDefense: 82, power: 82, cardio: 85, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 75)..rank=7..wins=16..losses=4..kos=7..subs=7..leagueTag='UFA',

    Fighter(name: "Tai Tuivas", nickname: "Bam Bam", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 88, grappling: 60, submissions: 50, takedownDefense: 70, power: 96, cardio: 75, chin: 88, discipline: 75, injuryProneness: 85, fightIq: 75, charisma: 95)..rank=8..wins=14..losses=6..kos=13..subs=0..leagueTag='UFA',

    Fighter(name: "Derrick Lewi", nickname: "La Bestia", age: 39, weightClass: "Heavyweight (265 lbs)", striking: 85, grappling: 55, submissions: 50, takedownDefense: 65, power: 100, cardio: 70, chin: 85, discipline: 70, injuryProneness: 90, fightIq: 78, charisma: 92)..rank=9..wins=27..losses=12..kos=22..subs=1..leagueTag='UFA',

    Fighter(name: "Marcin Tybur", nickname: "Tybur", age: 38, weightClass: "Heavyweight (265 lbs)", striking: 80, grappling: 85, submissions: 75, takedownDefense: 80, power: 82, cardio: 85, chin: 82, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 75)..rank=10..wins=25..losses=8..kos=9..subs=6..leagueTag='UFA',

    Fighter(name: "Jairzinho Rozen", nickname: "Bigi Boy", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 92, grappling: 60, submissions: 50, takedownDefense: 75, power: 95, cardio: 80, chin: 88, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 82)..rank=11..wins=14..losses=5..kos=13..subs=0..leagueTag='UFA',

    Fighter(name: "Alex Romano", nickname: "King Kong", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 75, grappling: 92, submissions: 85, takedownDefense: 80, power: 85, cardio: 75, chin: 85, discipline: 85, injuryProneness: 85, fightIq: 82, charisma: 75)..rank=12..wins=17..losses=2..kos=6..subs=9..leagueTag='UFA',

    Fighter(name: "Rodrigo Nascim", nickname: "Ze Colmeia", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 80, grappling: 85, submissions: 82, takedownDefense: 80, power: 82, cardio: 80, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 82, charisma: 75)..rank=13..wins=11..losses=1..kos=2..subs=6..leagueTag='UFA',

    Fighter(name: "Justin Tafa", nickname: "Bad Man", age: 30, weightClass: "Heavyweight (265 lbs)", striking: 88, grappling: 60, submissions: 50, takedownDefense: 75, power: 94, cardio: 75, chin: 90, discipline: 80, injuryProneness: 85, fightIq: 78, charisma: 80)..rank=14..wins=7..losses=3..kos=7..subs=0..leagueTag='UFA',

    Fighter(name: "Robeli Despaign", nickname: "Big Boy", age: 35, weightClass: "Heavyweight (265 lbs)", striking: 90, grappling: 55, submissions: 50, takedownDefense: 70, power: 98, cardio: 70, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 75, charisma: 82)..rank=15..wins=5..losses=0..kos=5..subs=0..leagueTag='UFA',

    Fighter(name: "Waldo Corte", nickname: "Salsa Boy", age: 32, weightClass: "Heavyweight (265 lbs)", striking: 85, grappling: 65, submissions: 60, takedownDefense: 75, power: 85, cardio: 85, chin: 88, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 80)..rank=16..wins=11..losses=1..kos=5..subs=1..leagueTag='UFA',

    Fighter(name: "Don'Tale May", nickname: "Kong", age: 32, weightClass: "Heavyweight (265 lbs)", striking: 82, grappling: 70, submissions: 65, takedownDefense: 75, power: 88, cardio: 80, chin: 82, discipline: 80, injuryProneness: 85, fightIq: 78, charisma: 78)..rank=17..wins=10..losses=6..kos=5..subs=1..leagueTag='UFA',

    Fighter(name: "Mick Parki", nickname: "Parky", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 80, grappling: 80, submissions: 75, takedownDefense: 80, power: 80, cardio: 85, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 82, charisma: 75)..rank=18..wins=9..losses=0..kos=3..subs=1..leagueTag='UFA',

    Fighter(name: "Karl William", nickname: "K-Will", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 78, grappling: 85, submissions: 75, takedownDefense: 82, power: 78, cardio: 88, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 85, charisma: 75)..rank=19..wins=10..losses=1..kos=3..subs=0..leagueTag='UFA',


    // --- UFC: Light Heavyweight (205 lbs) ---
    Fighter(name: "Alex Pereir", nickname: "Poatan", age: 36, weightClass: "Light Heavyweight (205 lbs)", striking: 99, grappling: 65, submissions: 60, takedownDefense: 82, power: 99, cardio: 88, chin: 85, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 95)..rank=0..wins=10..losses=2..kos=8..subs=0..leagueTag='UFA',

    Fighter(name: "Jiri Prochaz", nickname: "Denisa", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 95, grappling: 70, submissions: 75, takedownDefense: 78, power: 92, cardio: 90, chin: 90, discipline: 99, injuryProneness: 85, fightIq: 85, charisma: 90)..rank=1..wins=30..losses=4..kos=26..subs=3..leagueTag='UFA',

    Fighter(name: "Magomed Ankal", nickname: "El Ruso", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 90, grappling: 92, submissions: 80, takedownDefense: 95, power: 88, cardio: 90, chin: 92, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 75)..rank=2..wins=19..losses=1..kos=10..subs=0..leagueTag='UFA',

    Fighter(name: "Jan Blachow", nickname: "Poder Polaco", age: 41, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 85, submissions: 82, takedownDefense: 88, power: 90, cardio: 82, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 82)..rank=3..wins=29..losses=10..kos=9..subs=9..leagueTag='UFA',

    Fighter(name: "Jamahal Hil", nickname: "Sweet Dreams", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 92, grappling: 75, submissions: 65, takedownDefense: 82, power: 94, cardio: 88, chin: 88, discipline: 85, injuryProneness: 85, fightIq: 85, charisma: 88)..rank=4..wins=12..losses=2..kos=7..subs=0..leagueTag='UFA',

    Fighter(name: "Khalil Rountr", nickname: "The War Horse", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 94, grappling: 65, submissions: 60, takedownDefense: 80, power: 95, cardio: 85, chin: 88, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 85)..rank=5..wins=13..losses=5..kos=9..subs=0..leagueTag='UFA',

    Fighter(name: "Nikita Krylo", nickname: "El Minero", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 85, grappling: 85, submissions: 88, takedownDefense: 82, power: 85, cardio: 88, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=6..wins=30..losses=9..kos=12..subs=15..leagueTag='UFA',

    Fighter(name: "Aleksandar Raki", nickname: "Rocket", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 82, submissions: 75, takedownDefense: 88, power: 88, cardio: 85, chin: 85, discipline: 90, injuryProneness: 90, fightIq: 88, charisma: 80)..rank=7..wins=14..losses=4..kos=9..subs=1..leagueTag='UFA',

    Fighter(name: "Volkan Oezdem", nickname: "No Time", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 75, submissions: 65, takedownDefense: 82, power: 90, cardio: 82, chin: 85, discipline: 85, injuryProneness: 85, fightIq: 85, charisma: 82)..rank=8..wins=19..losses=7..kos=12..subs=1..leagueTag='UFA',

    Fighter(name: "Johnny Walke", nickname: "Walker", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 90, grappling: 70, submissions: 75, takedownDefense: 75, power: 92, cardio: 80, chin: 75, discipline: 80, injuryProneness: 85, fightIq: 78, charisma: 90)..rank=9..wins=21..losses=8..kos=16..subs=3..leagueTag='UFA',

    Fighter(name: "Anthony Smit", nickname: "Lionheart", age: 35, weightClass: "Light Heavyweight (205 lbs)", striking: 82, grappling: 85, submissions: 88, takedownDefense: 78, power: 85, cardio: 85, chin: 80, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 85)..rank=10..wins=37..losses=19..kos=20..subs=14..leagueTag='UFA',

    Fighter(name: "Ryan Span", nickname: "Superman", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 85, grappling: 80, submissions: 85, takedownDefense: 75, power: 88, cardio: 80, chin: 78, discipline: 85, injuryProneness: 85, fightIq: 80, charisma: 80)..rank=11..wins=21..losses=9..kos=6..subs=12..leagueTag='UFA',

    Fighter(name: "Carlos Ulber", nickname: "Black Jag", age: 33, weightClass: "Light Heavyweight (205 lbs)", striking: 92, grappling: 70, submissions: 65, takedownDefense: 80, power: 88, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 85)..rank=12..wins=9..losses=1..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Vitor Petrin", nickname: "Cabuloso", age: 26, weightClass: "Light Heavyweight (205 lbs)", striking: 85, grappling: 82, submissions: 75, takedownDefense: 85, power: 88, cardio: 85, chin: 88, discipline: 88, injuryProneness: 80, fightIq: 82, charisma: 80)..rank=13..wins=11..losses=0..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Alonzo Menifie", nickname: "Atomic", age: 36, weightClass: "Light Heavyweight (205 lbs)", striking: 85, grappling: 75, submissions: 70, takedownDefense: 80, power: 92, cardio: 80, chin: 85, discipline: 85, injuryProneness: 85, fightIq: 80, charisma: 80)..rank=14..wins=13..losses=4..kos=10..subs=2..leagueTag='UFA',

    Fighter(name: "Dominick Reye", nickname: "Devastator", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 75, submissions: 65, takedownDefense: 82, power: 85, cardio: 82, chin: 75, discipline: 88, injuryProneness: 90, fightIq: 85, charisma: 82)..rank=15..wins=12..losses=4..kos=7..subs=2..leagueTag='UFA',

    Fighter(name: "Azamat Murzak", nickname: "The Professional", age: 35, weightClass: "Light Heavyweight (205 lbs)", striking: 90, grappling: 75, submissions: 65, takedownDefense: 85, power: 88, cardio: 82, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 75)..rank=16..wins=13..losses=1..kos=9..subs=1..leagueTag='UFA',

    Fighter(name: "Kennedy Nzechu", nickname: "African Savage", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 82, grappling: 75, submissions: 70, takedownDefense: 80, power: 85, cardio: 85, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 78)..rank=17..wins=12..losses=4..kos=8..subs=1..leagueTag='UFA',

    Fighter(name: "Dustin Jacob", nickname: "Hac", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 85, grappling: 75, submissions: 70, takedownDefense: 78, power: 88, cardio: 82, chin: 82, discipline: 85, injuryProneness: 85, fightIq: 82, charisma: 80)..rank=18..wins=19..losses=8..kos=12..subs=4..leagueTag='UFA',

    Fighter(name: "Bogdan Gusko", nickname: "Czarevitch", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 75, power: 90, cardio: 80, chin: 82, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 78)..rank=19..wins=15..losses=3..kos=13..subs=2..leagueTag='UFA',


    // --- UFC: Middleweight (185 lbs) ---
    Fighter(name: "Driscus Duplesi", nickname: "Stillknocks", age: 30, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 90, submissions: 88, takedownDefense: 85, power: 95, cardio: 88, chin: 95, discipline: 95, injuryProneness: 85, fightIq: 85, charisma: 88)..rank=0..wins=21..losses=2..kos=9..subs=10..leagueTag='UFA',

    Fighter(name: "Isra Adesanya", nickname: "El Estilista", age: 34, weightClass: "Middleweight (185 lbs)", striking: 98, grappling: 65, submissions: 55, takedownDefense: 90, power: 88, cardio: 95, chin: 88, discipline: 95, injuryProneness: 90, fightIq: 95, charisma: 95)..rank=1..wins=24..losses=3..kos=16..subs=0..leagueTag='UFA',

    Fighter(name: "Sean Strikland", nickname: "Tarzán", age: 33, weightClass: "Middleweight (185 lbs)", striking: 92, grappling: 80, submissions: 75, takedownDefense: 90, power: 80, cardio: 98, chin: 95, discipline: 95, injuryProneness: 85, fightIq: 92, charisma: 92)..rank=2..wins=28..losses=6..kos=11..subs=4..leagueTag='UFA',

    Fighter(name: "Robert Whittak", nickname: "The Reaper", age: 33, weightClass: "Middleweight (185 lbs)", striking: 92, grappling: 85, submissions: 75, takedownDefense: 90, power: 85, cardio: 92, chin: 88, discipline: 95, injuryProneness: 85, fightIq: 92, charisma: 90)..rank=3..wins=25..losses=7..kos=9..subs=5..leagueTag='UFA',

    Fighter(name: "Jared Cannoni", nickname: "Killa Gorilla", age: 40, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 75, submissions: 65, takedownDefense: 85, power: 94, cardio: 88, chin: 90, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 82)..rank=4..wins=17..losses=7..kos=10..subs=2..leagueTag='UFA',

    Fighter(name: "Marvin Vettor", nickname: "The Italian Dream", age: 30, weightClass: "Middleweight (185 lbs)", striking: 82, grappling: 88, submissions: 80, takedownDefense: 85, power: 78, cardio: 95, chin: 99, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=5..wins=19..losses=7..kos=2..subs=9..leagueTag='UFA',

    Fighter(name: "Brendan Alle", nickname: "All In", age: 28, weightClass: "Middleweight (185 lbs)", striking: 80, grappling: 92, submissions: 94, takedownDefense: 82, power: 78, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 82)..rank=6..wins=23..losses=5..kos=5..subs=14..leagueTag='UFA',

    Fighter(name: "Roman Dolidz", nickname: "El Caucásico", age: 35, weightClass: "Middleweight (185 lbs)", striking: 82, grappling: 88, submissions: 85, takedownDefense: 80, power: 88, cardio: 85, chin: 90, discipline: 88, injuryProneness: 85, fightIq: 82, charisma: 78)..rank=7..wins=12..losses=3..kos=7..subs=3..leagueTag='UFA',

    Fighter(name: "Jack Hermanns", nickname: "The Joker", age: 35, weightClass: "Middleweight (185 lbs)", striking: 80, grappling: 88, submissions: 85, takedownDefense: 82, power: 78, cardio: 88, chin: 82, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 82)..rank=8..wins=24..losses=8..kos=11..subs=6..leagueTag='UFA',

    Fighter(name: "Khamzat Chima", nickname: "Borz", age: 30, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 99, submissions: 95, takedownDefense: 95, power: 90, cardio: 85, chin: 92, discipline: 88, injuryProneness: 85, fightIq: 90, charisma: 95)..rank=9..wins=13..losses=0..kos=6..subs=5..leagueTag='UFA',

    Fighter(name: "Paul Crai", nickname: "Bearjew", age: 36, weightClass: "Middleweight (185 lbs)", striking: 70, grappling: 85, submissions: 98, takedownDefense: 70, power: 75, cardio: 82, chin: 78, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 82)..rank=10..wins=17..losses=7..kos=4..subs=13..leagueTag='UFA',

    Fighter(name: "Anthony Hernan", nickname: "Fluffy", age: 30, weightClass: "Middleweight (185 lbs)", striking: 80, grappling: 92, submissions: 90, takedownDefense: 85, power: 75, cardio: 95, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 80)..rank=11..wins=12..losses=2..kos=2..subs=8..leagueTag='UFA',

    Fighter(name: "Andre Muni", nickname: "Sergipano", age: 34, weightClass: "Middleweight (185 lbs)", striking: 78, grappling: 94, submissions: 96, takedownDefense: 80, power: 75, cardio: 85, chin: 82, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 78)..rank=12..wins=24..losses=6..kos=4..subs=15..leagueTag='UFA',

    Fighter(name: "Caio Borralh", nickname: "The Natural", age: 31, weightClass: "Middleweight (185 lbs)", striking: 82, grappling: 90, submissions: 88, takedownDefense: 85, power: 80, cardio: 88, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 85)..rank=13..wins=15..losses=1..kos=4..subs=4..leagueTag='UFA',

    Fighter(name: "Chris Curti", nickname: "Action Man", age: 36, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 90, power: 85, cardio: 88, chin: 92, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 82)..rank=14..wins=31..losses=10..kos=17..subs=1..leagueTag='UFA',

    Fighter(name: "Ikram Alisker", nickname: "El Ruso Feroz", age: 31, weightClass: "Middleweight (185 lbs)", striking: 85, grappling: 92, submissions: 85, takedownDefense: 88, power: 85, cardio: 88, chin: 88, discipline: 92, injuryProneness: 80, fightIq: 88, charisma: 78)..rank=15..wins=15..losses=1..kos=6..subs=5..leagueTag='UFA',

    Fighter(name: "Michel Pereir", nickname: "Demolidor", age: 30, weightClass: "Middleweight (185 lbs)", striking: 90, grappling: 75, submissions: 80, takedownDefense: 82, power: 88, cardio: 85, chin: 88, discipline: 80, injuryProneness: 85, fightIq: 78, charisma: 95)..rank=16..wins=30..losses=11..kos=11..subs=8..leagueTag='UFA',

    Fighter(name: "Armen Petrosy", nickname: "Superman", age: 33, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 70, submissions: 60, takedownDefense: 80, power: 82, cardio: 85, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 78)..rank=17..wins=9..losses=3..kos=6..subs=0..leagueTag='UFA',

    Fighter(name: "Brad Tavar", nickname: "Hawaiano", age: 36, weightClass: "Middleweight (185 lbs)", striking: 82, grappling: 75, submissions: 70, takedownDefense: 85, power: 78, cardio: 85, chin: 88, discipline: 90, injuryProneness: 90, fightIq: 85, charisma: 80)..rank=18..wins=20..losses=9..kos=5..subs=2..leagueTag='UFA',

    Fighter(name: "Bruno Silv", nickname: "Blindado", age: 34, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 65, submissions: 60, takedownDefense: 75, power: 92, cardio: 80, chin: 85, discipline: 85, injuryProneness: 85, fightIq: 78, charisma: 82)..rank=19..wins=23..losses=11..kos=20..subs=0..leagueTag='UFA',


    // --- UFC: Welterweight (170 lbs) ---
    Fighter(name: "Leon Edwardo", nickname: "Rocky", age: 32, weightClass: "Welterweight (170 lbs)", striking: 95, grappling: 85, submissions: 75, takedownDefense: 90, power: 80, cardio: 95, chin: 90, discipline: 95, injuryProneness: 90, fightIq: 98, charisma: 80)..rank=0..wins=22..losses=3..kos=7..subs=3..leagueTag='UFA',

    Fighter(name: "Belal Mohamad", nickname: "Recuerda el Nombre", age: 35, weightClass: "Welterweight (170 lbs)", striking: 85, grappling: 92, submissions: 80, takedownDefense: 90, power: 75, cardio: 99, chin: 92, discipline: 98, injuryProneness: 85, fightIq: 95, charisma: 75)..rank=1..wins=24..losses=3..kos=5..subs=1..leagueTag='UFA',

    Fighter(name: "Kamal Usman", nickname: "Pesadilla", age: 37, weightClass: "Welterweight (170 lbs)", striking: 90, grappling: 95, submissions: 75, takedownDefense: 99, power: 88, cardio: 92, chin: 88, discipline: 95, injuryProneness: 95, fightIq: 95, charisma: 85)..rank=2..wins=20..losses=4..kos=9..subs=1..leagueTag='UFA',

    Fighter(name: "Colby Coving", nickname: "Caos", age: 36, weightClass: "Welterweight (170 lbs)", striking: 85, grappling: 95, submissions: 75, takedownDefense: 90, power: 75, cardio: 99, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 90, charisma: 95)..rank=3..wins=17..losses=4..kos=4..subs=4..leagueTag='UFA',

    Fighter(name: "Shavkat Rakhmo", nickname: "Nómada", age: 29, weightClass: "Welterweight (170 lbs)", striking: 92, grappling: 92, submissions: 96, takedownDefense: 85, power: 90, cardio: 95, chin: 95, discipline: 95, injuryProneness: 80, fightIq: 92, charisma: 88)..rank=4..wins=18..losses=0..kos=8..subs=10..leagueTag='UFA',

    Fighter(name: "Jack Madalena", nickname: "JDM", age: 27, weightClass: "Welterweight (170 lbs)", striking: 96, grappling: 75, submissions: 80, takedownDefense: 85, power: 92, cardio: 92, chin: 90, discipline: 90, injuryProneness: 85, fightIq: 90, charisma: 85)..rank=5..wins=17..losses=2..kos=12..subs=2..leagueTag='UFA',

    Fighter(name: "Ian Garri", nickname: "El Futuro", age: 26, weightClass: "Welterweight (170 lbs)", striking: 94, grappling: 75, submissions: 70, takedownDefense: 82, power: 85, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 92, charisma: 90)..rank=6..wins=14..losses=0..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Sean Brad", nickname: "Grappler", age: 31, weightClass: "Welterweight (170 lbs)", striking: 80, grappling: 94, submissions: 90, takedownDefense: 88, power: 75, cardio: 90, chin: 85, discipline: 92, injuryProneness: 85, fightIq: 90, charisma: 80)..rank=7..wins=16..losses=1..kos=3..subs=4..leagueTag='UFA',

    Fighter(name: "Gilbert Burn", nickname: "Durinho", age: 37, weightClass: "Welterweight (170 lbs)", striking: 88, grappling: 95, submissions: 95, takedownDefense: 85, power: 88, cardio: 85, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 88)..rank=8..wins=22..losses=7..kos=6..subs=9..leagueTag='UFA',

    Fighter(name: "Geoff Nea", nickname: "Handz of Steel", age: 33, weightClass: "Welterweight (170 lbs)", striking: 92, grappling: 75, submissions: 65, takedownDefense: 88, power: 92, cardio: 85, chin: 88, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=9..wins=15..losses=6..kos=9..subs=2..leagueTag='UFA',

    Fighter(name: "Vicente Luqu", nickname: "The Silent Assassin", age: 32, weightClass: "Welterweight (170 lbs)", striking: 90, grappling: 82, submissions: 90, takedownDefense: 80, power: 88, cardio: 85, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 85)..rank=10..wins=22..losses=10..kos=11..subs=8..leagueTag='UFA',

    Fighter(name: "Kevin Hollan", nickname: "Trailblazer", age: 31, weightClass: "Welterweight (170 lbs)", striking: 90, grappling: 80, submissions: 85, takedownDefense: 75, power: 85, cardio: 88, chin: 88, discipline: 80, injuryProneness: 80, fightIq: 82, charisma: 95)..rank=11..wins=25..losses=11..kos=14..subs=7..leagueTag='UFA',

    Fighter(name: "Michael Moral", nickname: "Ecuatoriano", age: 24, weightClass: "Welterweight (170 lbs)", striking: 88, grappling: 82, submissions: 75, takedownDefense: 85, power: 88, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 85)..rank=12..wins=16..losses=0..kos=11..subs=1..leagueTag='UFA',

    Fighter(name: "Joaquin Buckl", nickname: "New Mansa", age: 30, weightClass: "Welterweight (170 lbs)", striking: 90, grappling: 75, submissions: 65, takedownDefense: 80, power: 94, cardio: 88, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 88)..rank=13..wins=18..losses=6..kos=13..subs=0..leagueTag='UFA',

    Fighter(name: "Stephen Thomps", nickname: "Wonderboy", age: 41, weightClass: "Welterweight (170 lbs)", striking: 96, grappling: 65, submissions: 60, takedownDefense: 85, power: 82, cardio: 88, chin: 85, discipline: 98, injuryProneness: 85, fightIq: 95, charisma: 90)..rank=14..wins=17..losses=7..kos=8..subs=1..leagueTag='UFA',

    Fighter(name: "Neil Magn", nickname: "Haitian Sensation", age: 36, weightClass: "Welterweight (170 lbs)", striking: 82, grappling: 85, submissions: 80, takedownDefense: 82, power: 75, cardio: 95, chin: 85, discipline: 92, injuryProneness: 85, fightIq: 88, charisma: 80)..rank=15..wins=29..losses=11..kos=7..subs=4..leagueTag='UFA',

    Fighter(name: "Muslim Salikh", nickname: "King of Kung Fu", age: 39, weightClass: "Welterweight (170 lbs)", striking: 92, grappling: 70, submissions: 65, takedownDefense: 80, power: 88, cardio: 80, chin: 82, discipline: 90, injuryProneness: 90, fightIq: 88, charisma: 82)..rank=16..wins=19..losses=5..kos=13..subs=2..leagueTag='UFA',

    Fighter(name: "Andre Fialh", nickname: "Boxer", age: 30, weightClass: "Welterweight (170 lbs)", striking: 88, grappling: 65, submissions: 60, takedownDefense: 75, power: 90, cardio: 80, chin: 82, discipline: 85, injuryProneness: 85, fightIq: 80, charisma: 80)..rank=17..wins=16..losses=8..kos=13..subs=1..leagueTag='UFA',

    Fighter(name: "Miguel Baez", nickname: "Caramel Thunder", age: 31, weightClass: "Welterweight (170 lbs)", striking: 85, grappling: 80, submissions: 82, takedownDefense: 80, power: 82, cardio: 85, chin: 80, discipline: 88, injuryProneness: 85, fightIq: 82, charisma: 82)..rank=18..wins=10..losses=3..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Randy Brow", nickname: "Rude Boy", age: 33, weightClass: "Welterweight (170 lbs)", striking: 88, grappling: 82, submissions: 85, takedownDefense: 80, power: 82, cardio: 88, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 85)..rank=19..wins=18..losses=5..kos=6..subs=5..leagueTag='UFA',


    // --- UFC: Lightweight (155 lbs) ---
    Fighter(name: "Islam Makhav", nickname: "El Águila", age: 32, weightClass: "Lightweight (155 lbs)", striking: 90, grappling: 99, submissions: 96, takedownDefense: 95, power: 85, cardio: 98, chin: 92, discipline: 99, injuryProneness: 85, fightIq: 98, charisma: 85)..rank=0..wins=25..losses=1..kos=5..subs=11..leagueTag='UFA',

    Fighter(name: "Armand Sarukian", nickname: "Ahalkalakets", age: 27, weightClass: "Lightweight (155 lbs)", striking: 88, grappling: 95, submissions: 85, takedownDefense: 92, power: 85, cardio: 95, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 80)..rank=1..wins=22..losses=3..kos=9..subs=5..leagueTag='UFA',

    Fighter(name: "Carlos Olisveira", nickname: "Do Bronx", age: 34, weightClass: "Lightweight (155 lbs)", striking: 92, grappling: 90, submissions: 99, takedownDefense: 75, power: 88, cardio: 88, chin: 82, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 95)..rank=2..wins=34..losses=10..kos=10..subs=21..leagueTag='UFA',

    Fighter(name: "Justin Pourier", nickname: "El Diamante", age: 35, weightClass: "Lightweight (155 lbs)", striking: 96, grappling: 75, submissions: 80, takedownDefense: 82, power: 94, cardio: 92, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 92, charisma: 95)..rank=3..wins=30..losses=8..kos=15..subs=8..leagueTag='UFA',

    Fighter(name: "Dustin Gethje", nickname: "Highlight", age: 35, weightClass: "Lightweight (155 lbs)", striking: 95, grappling: 80, submissions: 60, takedownDefense: 85, power: 98, cardio: 90, chin: 95, discipline: 90, injuryProneness: 90, fightIq: 85, charisma: 92)..rank=4..wins=25..losses=5..kos=20..subs=1..leagueTag='UFA',

    Fighter(name: "Mike Candler", nickname: "Iron", age: 38, weightClass: "Lightweight (155 lbs)", striking: 92, grappling: 85, submissions: 75, takedownDefense: 88, power: 96, cardio: 85, chin: 82, discipline: 90, injuryProneness: 90, fightIq: 75, charisma: 95)..rank=5..wins=23..losses=8..kos=11..subs=7..leagueTag='UFA',

    Fighter(name: "Matos Gamrot", nickname: "Gamer", age: 33, weightClass: "Lightweight (155 lbs)", striking: 80, grappling: 96, submissions: 85, takedownDefense: 90, power: 75, cardio: 98, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 75)..rank=6..wins=24..losses=2..kos=8..subs=5..leagueTag='UFA',

    Fighter(name: "Rafa Fiziv", nickname: "Ataman", age: 31, weightClass: "Lightweight (155 lbs)", striking: 96, grappling: 70, submissions: 65, takedownDefense: 90, power: 88, cardio: 85, chin: 88, discipline: 90, injuryProneness: 95, fightIq: 88, charisma: 85)..rank=7..wins=12..losses=3..kos=8..subs=1..leagueTag='UFA',

    Fighter(name: "Benil Darius", nickname: "Benny", age: 35, weightClass: "Lightweight (155 lbs)", striking: 88, grappling: 92, submissions: 90, takedownDefense: 85, power: 85, cardio: 85, chin: 80, discipline: 95, injuryProneness: 85, fightIq: 90, charisma: 80)..rank=8..wins=22..losses=6..kos=5..subs=8..leagueTag='UFA',

    Fighter(name: "Don Hoker", nickname: "El Verdugo", age: 34, weightClass: "Lightweight (155 lbs)", striking: 90, grappling: 75, submissions: 80, takedownDefense: 80, power: 88, cardio: 88, chin: 95, discipline: 85, injuryProneness: 90, fightIq: 85, charisma: 88)..rank=9..wins=23..losses=12..kos=11..subs=7..leagueTag='UFA',

    Fighter(name: "Jalen Turnir", nickname: "La Tarántula", age: 29, weightClass: "Lightweight (155 lbs)", striking: 92, grappling: 70, submissions: 85, takedownDefense: 75, power: 90, cardio: 85, chin: 82, discipline: 85, injuryProneness: 85, fightIq: 85, charisma: 82)..rank=10..wins=14..losses=8..kos=10..subs=4..leagueTag='UFA',

    Fighter(name: "Renato Mocano", nickname: "Money", age: 35, weightClass: "Lightweight (155 lbs)", striking: 85, grappling: 88, submissions: 92, takedownDefense: 75, power: 80, cardio: 88, chin: 85, discipline: 88, injuryProneness: 85, fightIq: 88, charisma: 90)..rank=11..wins=19..losses=5..kos=1..subs=10..leagueTag='UFA',

    Fighter(name: "Matt Frevol", nickname: "Steamrolla", age: 33, weightClass: "Lightweight (155 lbs)", striking: 85, grappling: 80, submissions: 75, takedownDefense: 80, power: 88, cardio: 85, chin: 82, discipline: 88, injuryProneness: 80, fightIq: 82, charisma: 85)..rank=12..wins=11..losses=4..kos=4..subs=3..leagueTag='UFA',

    Fighter(name: "Benoit Saint", nickname: "God of War", age: 28, weightClass: "Lightweight (155 lbs)", striking: 88, grappling: 88, submissions: 85, takedownDefense: 85, power: 88, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 88)..rank=13..wins=13..losses=2..kos=3..subs=9..leagueTag='UFA',

    Fighter(name: "Robby Gren", nickname: "King", age: 37, weightClass: "Lightweight (155 lbs)", striking: 92, grappling: 75, submissions: 70, takedownDefense: 82, power: 82, cardio: 85, chin: 85, discipline: 80, injuryProneness: 85, fightIq: 85, charisma: 90)..rank=14..wins=31..losses=15..kos=11..subs=9..leagueTag='UFA',

    Fighter(name: "Grant Daws", nickname: "KGD", age: 30, weightClass: "Lightweight (155 lbs)", striking: 82, grappling: 90, submissions: 88, takedownDefense: 85, power: 75, cardio: 90, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 75)..rank=15..wins=20..losses=2..kos=4..subs=13..leagueTag='UFA',

    Fighter(name: "Joel Alvar", nickname: "El Fenómeno", age: 31, weightClass: "Lightweight (155 lbs)", striking: 85, grappling: 82, submissions: 92, takedownDefense: 75, power: 85, cardio: 82, chin: 85, discipline: 85, injuryProneness: 85, fightIq: 82, charisma: 80)..rank=16..wins=20..losses=3..kos=3..subs=17..leagueTag='UFA',

    Fighter(name: "Michael Johns", nickname: "The Menace", age: 37, weightClass: "Lightweight (155 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 82, power: 85, cardio: 82, chin: 80, discipline: 85, injuryProneness: 90, fightIq: 80, charisma: 85)..rank=17..wins=21..losses=19..kos=9..subs=2..leagueTag='UFA',

    Fighter(name: "Joaquim Silv", nickname: "Netto BJJ", age: 35, weightClass: "Lightweight (155 lbs)", striking: 82, grappling: 85, submissions: 88, takedownDefense: 80, power: 80, cardio: 85, chin: 82, discipline: 85, injuryProneness: 85, fightIq: 82, charisma: 78)..rank=18..wins=12..losses=4..kos=7..subs=3..leagueTag='UFA',

    Fighter(name: "Kevin Le", nickname: "The Motown Phenom", age: 31, weightClass: "Lightweight (155 lbs)", striking: 82, grappling: 90, submissions: 85, takedownDefense: 85, power: 82, cardio: 80, chin: 80, discipline: 80, injuryProneness: 90, fightIq: 80, charisma: 88)..rank=19..wins=19..losses=8..kos=3..subs=8..leagueTag='UFA',


    // --- UFC: Featherweight (145 lbs) ---
    Fighter(name: "Elia Topurio", nickname: "El Matador", age: 27, weightClass: "Featherweight (145 lbs)", striking: 96, grappling: 88, submissions: 90, takedownDefense: 92, power: 98, cardio: 90, chin: 95, discipline: 95, injuryProneness: 85, fightIq: 95, charisma: 95)..rank=0..wins=15..losses=0..kos=5..subs=8..leagueTag='UFA',

    Fighter(name: "Mack Holoway", nickname: "Blessed", age: 32, weightClass: "Featherweight (145 lbs)", striking: 98, grappling: 75, submissions: 70, takedownDefense: 88, power: 85, cardio: 99, chin: 99, discipline: 98, injuryProneness: 80, fightIq: 95, charisma: 98)..rank=1..wins=26..losses=7..kos=12..subs=2..leagueTag='UFA',

    Fighter(name: "Alex Volkan", nickname: "El Grande", age: 35, weightClass: "Featherweight (145 lbs)", striking: 95, grappling: 85, submissions: 80, takedownDefense: 90, power: 85, cardio: 98, chin: 90, discipline: 98, injuryProneness: 80, fightIq: 98, charisma: 90)..rank=2..wins=26..losses=4..kos=13..subs=3..leagueTag='UFA',

    Fighter(name: "Yair Rodrigu", nickname: "El Pantera", age: 31, weightClass: "Featherweight (145 lbs)", striking: 94, grappling: 70, submissions: 80, takedownDefense: 75, power: 88, cardio: 90, chin: 88, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 92)..rank=3..wins=19..losses=5..kos=8..subs=4..leagueTag='UFA',

    Fighter(name: "Brian Orteg", nickname: "T-City", age: 33, weightClass: "Featherweight (145 lbs)", striking: 82, grappling: 92, submissions: 99, takedownDefense: 70, power: 82, cardio: 92, chin: 95, discipline: 90, injuryProneness: 85, fightIq: 90, charisma: 88)..rank=4..wins=16..losses=3..kos=3..subs=8..leagueTag='UFA',

    Fighter(name: "Arnold Alle", nickname: "Almighty", age: 30, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 82, submissions: 80, takedownDefense: 88, power: 85, cardio: 90, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 82)..rank=5..wins=19..losses=3..kos=7..subs=4..leagueTag='UFA',

    Fighter(name: "Josh Emmet", nickname: "El Poderoso", age: 39, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 80, submissions: 65, takedownDefense: 85, power: 98, cardio: 85, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=6..wins=19..losses=4..kos=7..subs=2..leagueTag='UFA',

    Fighter(name: "Aljamain Sterli", nickname: "Funk Master", age: 34, weightClass: "Featherweight (145 lbs)", striking: 82, grappling: 95, submissions: 92, takedownDefense: 90, power: 75, cardio: 95, chin: 85, discipline: 95, injuryProneness: 80, fightIq: 92, charisma: 88)..rank=7..wins=24..losses=4..kos=3..subs=8..leagueTag='UFA',

    Fighter(name: "Calvin Katta", nickname: "El Bostoniano", age: 36, weightClass: "Featherweight (145 lbs)", striking: 92, grappling: 75, submissions: 65, takedownDefense: 88, power: 88, cardio: 90, chin: 90, discipline: 90, injuryProneness: 90, fightIq: 88, charisma: 82)..rank=8..wins=23..losses=7..kos=11..subs=2..leagueTag='UFA',

    Fighter(name: "Dan Ig", nickname: "50K", age: 32, weightClass: "Featherweight (145 lbs)", striking: 85, grappling: 80, submissions: 75, takedownDefense: 82, power: 88, cardio: 88, chin: 92, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 85)..rank=9..wins=17..losses=7..kos=5..subs=5..leagueTag='UFA',

    Fighter(name: "Diego Lope", nickname: "El Brasileño", age: 29, weightClass: "Featherweight (145 lbs)", striking: 85, grappling: 90, submissions: 95, takedownDefense: 80, power: 85, cardio: 85, chin: 88, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 90)..rank=10..wins=23..losses=6..kos=9..subs=12..leagueTag='UFA',

    Fighter(name: "Bryce Mitchel", nickname: "Thug Nasty", age: 29, weightClass: "Featherweight (145 lbs)", striking: 75, grappling: 94, submissions: 90, takedownDefense: 85, power: 70, cardio: 90, chin: 85, discipline: 88, injuryProneness: 85, fightIq: 88, charisma: 88)..rank=11..wins=16..losses=2..kos=0..subs=9..leagueTag='UFA',

    Fighter(name: "Edson Barboz", nickname: "Junior", age: 38, weightClass: "Featherweight (145 lbs)", striking: 95, grappling: 65, submissions: 60, takedownDefense: 80, power: 90, cardio: 85, chin: 80, discipline: 92, injuryProneness: 85, fightIq: 88, charisma: 88)..rank=12..wins=24..losses=11..kos=14..subs=1..leagueTag='UFA',

    Fighter(name: "Lerone Murph", nickname: "El Milagro", age: 32, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 82, submissions: 75, takedownDefense: 85, power: 82, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 80)..rank=13..wins=13..losses=0..kos=7..subs=0..leagueTag='UFA',

    Fighter(name: "Sodiq Yusuff", nickname: "Super", age: 30, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 75, submissions: 65, takedownDefense: 82, power: 85, cardio: 85, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 82)..rank=14..wins=13..losses=3..kos=6..subs=0..leagueTag='UFA',

    Fighter(name: "Daniel Pined", nickname: "El Pit", age: 38, weightClass: "Featherweight (145 lbs)", striking: 82, grappling: 85, submissions: 88, takedownDefense: 75, power: 82, cardio: 80, chin: 82, discipline: 85, injuryProneness: 85, fightIq: 80, charisma: 78)..rank=15..wins=28..losses=15..kos=9..subs=19..leagueTag='UFA',

    Fighter(name: "Damon Jackso", nickname: "The Leech", age: 35, weightClass: "Featherweight (145 lbs)", striking: 78, grappling: 88, submissions: 90, takedownDefense: 75, power: 75, cardio: 85, chin: 80, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 75)..rank=16..wins=22..losses=6..kos=4..subs=15..leagueTag='UFA',

    Fighter(name: "Chepe Garci", nickname: "Machine Gun", age: 32, weightClass: "Featherweight (145 lbs)", striking: 85, grappling: 75, submissions: 70, takedownDefense: 80, power: 80, cardio: 88, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 82, charisma: 80)..rank=17..wins=15..losses=4..kos=7..subs=2..leagueTag='UFA',

    Fighter(name: "Gabriel Silv", nickname: "Gabigol", age: 29, weightClass: "Featherweight (145 lbs)", striking: 82, grappling: 85, submissions: 85, takedownDefense: 80, power: 80, cardio: 85, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 78)..rank=18..wins=12..losses=2..kos=4..subs=5..leagueTag='UFA',

    Fighter(name: "Mike Jone", nickname: "El Boxeador", age: 31, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 78, power: 85, cardio: 85, chin: 82, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 80)..rank=19..wins=14..losses=3..kos=8..subs=1..leagueTag='UFA',


    // --- UFC: Bantamweight (135 lbs) ---
    Fighter(name: "Sean O'Mal", nickname: "Sugar", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 96, grappling: 65, submissions: 60, takedownDefense: 80, power: 92, cardio: 90, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 92, charisma: 98)..rank=0..wins=18..losses=1..kos=12..subs=1..leagueTag='UFA',

    Fighter(name: "Merab Dvalish", nickname: "La Máquina", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 82, grappling: 98, submissions: 70, takedownDefense: 90, power: 75, cardio: 100, chin: 92, discipline: 98, injuryProneness: 80, fightIq: 90, charisma: 85)..rank=1..wins=17..losses=4..kos=3..subs=1..leagueTag='UFA',

    Fighter(name: "Cory Sandhag", nickname: "El Hombre de Arena", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 94, grappling: 85, submissions: 80, takedownDefense: 88, power: 85, cardio: 95, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 95, charisma: 88)..rank=2..wins=17..losses=4..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Petr Ya", nickname: "No Mercy", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 95, grappling: 85, submissions: 75, takedownDefense: 90, power: 88, cardio: 95, chin: 92, discipline: 95, injuryProneness: 80, fightIq: 95, charisma: 85)..rank=3..wins=17..losses=5..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Rob Fon", nickname: "El Jefe", age: 36, weightClass: "Bantamweight (135 lbs)", striking: 90, grappling: 75, submissions: 70, takedownDefense: 82, power: 85, cardio: 90, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 82)..rank=4..wins=20..losses=8..kos=9..subs=4..leagueTag='UFA',

    Fighter(name: "Marlon Ver", nickname: "Chito", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 82, submissions: 85, takedownDefense: 80, power: 88, cardio: 95, chin: 99, discipline: 92, injuryProneness: 80, fightIq: 88, charisma: 88)..rank=5..wins=23..losses=9..kos=8..subs=10..leagueTag='UFA',

    Fighter(name: "Deiveson Figueir", nickname: "Deus Da Guerra", age: 36, weightClass: "Bantamweight (135 lbs)", striking: 90, grappling: 88, submissions: 90, takedownDefense: 85, power: 92, cardio: 88, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 90, charisma: 88)..rank=6..wins=23..losses=3..kos=9..subs=8..leagueTag='UFA',

    Fighter(name: "Dominick Cru", nickname: "El Dominador", age: 39, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 85, submissions: 75, takedownDefense: 90, power: 75, cardio: 95, chin: 85, discipline: 95, injuryProneness: 95, fightIq: 98, charisma: 88)..rank=7..wins=24..losses=4..kos=7..subs=1..leagueTag='UFA',

    Fighter(name: "Pedro Munho", nickname: "El Joven Castigador", age: 37, weightClass: "Bantamweight (135 lbs)", striking: 85, grappling: 85, submissions: 88, takedownDefense: 82, power: 82, cardio: 88, chin: 95, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=8..wins=20..losses=9..kos=5..subs=8..leagueTag='UFA',

    Fighter(name: "Chris Gutierre", nickname: "El Guapo", age: 32, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 80, power: 82, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 82)..rank=9..wins=20..losses=5..kos=9..subs=1..leagueTag='UFA',

    Fighter(name: "Adrian Yane", nickname: "El Vaquero", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 90, grappling: 70, submissions: 60, takedownDefense: 78, power: 88, cardio: 85, chin: 82, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 85)..rank=10..wins=16..losses=5..kos=10..subs=2..leagueTag='UFA',

    Fighter(name: "Jonathan Martin", nickname: "Dragon", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 75, submissions: 65, takedownDefense: 82, power: 85, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 82)..rank=11..wins=19..losses=4..kos=9..subs=2..leagueTag='UFA',

    Fighter(name: "Kyler Phillip", nickname: "Matrix", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 85, submissions: 80, takedownDefense: 85, power: 80, cardio: 90, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 85)..rank=12..wins=11..losses=2..kos=5..subs=2..leagueTag='UFA',

    Fighter(name: "Ricky Simo", nickname: "El Matador", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 80, grappling: 92, submissions: 85, takedownDefense: 88, power: 78, cardio: 92, chin: 88, discipline: 92, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=13..wins=20..losses=5..kos=6..subs=4..leagueTag='UFA',

    Fighter(name: "Umar Nurmagom", nickname: "El Águila Joven", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 95, submissions: 90, takedownDefense: 92, power: 80, cardio: 95, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 92, charisma: 85)..rank=14..wins=17..losses=0..kos=2..subs=7..leagueTag='UFA',

    Fighter(name: "Mario Bautist", nickname: "El Gallo", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 85, grappling: 88, submissions: 85, takedownDefense: 85, power: 80, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=15..wins=14..losses=2..kos=3..subs=3..leagueTag='UFA',

    Fighter(name: "Aiemann Zaha", nickname: "Zaha", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 75, submissions: 65, takedownDefense: 82, power: 85, cardio: 85, chin: 82, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=16..wins=10..losses=3..kos=6..subs=2..leagueTag='UFA',

    Fighter(name: "Victor Cost", nickname: "El Rápido", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 85, grappling: 80, submissions: 75, takedownDefense: 80, power: 80, cardio: 88, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 82, charisma: 78)..rank=17..wins=15..losses=4..kos=5..subs=4..leagueTag='UFA',

    Fighter(name: "Hugo Mende", nickname: "El Jefe", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 82, grappling: 85, submissions: 82, takedownDefense: 82, power: 78, cardio: 85, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=18..wins=12..losses=3..kos=3..subs=5..leagueTag='UFA',

    Fighter(name: "Carlos Lope", nickname: "El Cazador", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 85, grappling: 75, submissions: 70, takedownDefense: 78, power: 82, cardio: 85, chin: 82, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 80)..rank=19..wins=14..losses=2..kos=6..subs=2..leagueTag='UFA',


    // --- UFC: Flyweight (125 lbs) ---
    Fighter(name: "Alex Pantoja", nickname: "El Caníbal", age: 34, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 95, submissions: 90, takedownDefense: 85, power: 80, cardio: 90, chin: 92, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 80)..rank=0..wins=27..losses=5..kos=8..subs=10..leagueTag='UFA',

    Fighter(name: "Brandon Moren", nickname: "El Bebé Asesino", age: 30, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 90, submissions: 88, takedownDefense: 88, power: 82, cardio: 95, chin: 95, discipline: 95, injuryProneness: 80, fightIq: 92, charisma: 95)..rank=1..wins=21..losses=8..kos=5..subs=11..leagueTag='UFA',

    Fighter(name: "Amir Albaz", nickname: "El Príncipe", age: 30, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 92, submissions: 90, takedownDefense: 85, power: 80, cardio: 90, chin: 88, discipline: 92, injuryProneness: 85, fightIq: 90, charisma: 80)..rank=2..wins=17..losses=1..kos=5..subs=9..leagueTag='UFA',

    Fighter(name: "Brandon Royva", nickname: "Raw Dawg", age: 31, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 90, submissions: 92, takedownDefense: 80, power: 80, cardio: 98, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 88)..rank=3..wins=16..losses=7..kos=4..subs=9..leagueTag='UFA',

    Fighter(name: "Kai Kara-Franc", nickname: "Don't Blink", age: 31, weightClass: "Flyweight (125 lbs)", striking: 92, grappling: 75, submissions: 65, takedownDefense: 88, power: 88, cardio: 90, chin: 88, discipline: 92, injuryProneness: 80, fightIq: 88, charisma: 85)..rank=4..wins=24..losses=11..kos=11..subs=3..leagueTag='UFA',

    Fighter(name: "Alex Pere", nickname: "El Rápido", age: 32, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 85, submissions: 80, takedownDefense: 82, power: 85, cardio: 88, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=5..wins=25..losses=8..kos=6..subs=7..leagueTag='UFA',

    Fighter(name: "Matheus Nicola", nickname: "El Estratega", age: 31, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 85, submissions: 85, takedownDefense: 85, power: 80, cardio: 90, chin: 85, discipline: 92, injuryProneness: 80, fightIq: 90, charisma: 78)..rank=6..wins=19..losses=3..kos=5..subs=5..leagueTag='UFA',

    Fighter(name: "Steve Erce", nickname: "Astro Boy", age: 28, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 85, submissions: 85, takedownDefense: 82, power: 82, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 82)..rank=7..wins=12..losses=2..kos=2..subs=6..leagueTag='UFA',

    Fighter(name: "Manel Kap", nickname: "Starboy", age: 30, weightClass: "Flyweight (125 lbs)", striking: 92, grappling: 75, submissions: 65, takedownDefense: 85, power: 90, cardio: 88, chin: 90, discipline: 85, injuryProneness: 80, fightIq: 85, charisma: 92)..rank=8..wins=19..losses=6..kos=11..subs=5..leagueTag='UFA',

    Fighter(name: "Tim Elliot", nickname: "El Extraño", age: 37, weightClass: "Flyweight (125 lbs)", striking: 80, grappling: 90, submissions: 85, takedownDefense: 85, power: 75, cardio: 95, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 92, charisma: 85)..rank=9..wins=20..losses=13..kos=3..subs=6..leagueTag='UFA',

    Fighter(name: "Muhammad Moka", nickname: "The Punisher", age: 23, weightClass: "Flyweight (125 lbs)", striking: 80, grappling: 95, submissions: 92, takedownDefense: 90, power: 75, cardio: 95, chin: 88, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 85)..rank=10..wins=11..losses=0..kos=2..subs=5..leagueTag='UFA',

    Fighter(name: "Matt Schne", nickname: "Danger", age: 34, weightClass: "Flyweight (125 lbs)", striking: 82, grappling: 88, submissions: 90, takedownDefense: 75, power: 78, cardio: 85, chin: 78, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 82)..rank=11..wins=16..losses=8..kos=2..subs=9..leagueTag='UFA',

    Fighter(name: "Tagir Ulanbe", nickname: "El Ruso", age: 32, weightClass: "Flyweight (125 lbs)", striking: 80, grappling: 92, submissions: 88, takedownDefense: 88, power: 75, cardio: 90, chin: 85, discipline: 92, injuryProneness: 80, fightIq: 88, charisma: 75)..rank=12..wins=15..losses=2..kos=2..subs=7..leagueTag='UFA',

    Fighter(name: "David Dvora", nickname: "Undertaker", age: 31, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 82, submissions: 80, takedownDefense: 82, power: 80, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=13..wins=20..losses=6..kos=8..subs=8..leagueTag='UFA',

    Fighter(name: "Tyson Na", nickname: "El Poderoso", age: 40, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 70, submissions: 60, takedownDefense: 80, power: 92, cardio: 80, chin: 85, discipline: 88, injuryProneness: 85, fightIq: 80, charisma: 78)..rank=14..wins=21..losses=14..kos=13..subs=1..leagueTag='UFA',

    Fighter(name: "Bruno Silv", nickname: "Bulldog", age: 34, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 80, submissions: 80, takedownDefense: 80, power: 85, cardio: 85, chin: 82, discipline: 85, injuryProneness: 80, fightIq: 82, charisma: 82)..rank=15..wins=13..losses=5..kos=5..subs=4..leagueTag='UFA',

    Fighter(name: "Alan Cost", nickname: "El Flash", age: 29, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 75, submissions: 70, takedownDefense: 78, power: 80, cardio: 88, chin: 82, discipline: 88, injuryProneness: 80, fightIq: 82, charisma: 80)..rank=16..wins=14..losses=3..kos=4..subs=3..leagueTag='UFA',

    Fighter(name: "Carlos Mende", nickname: "El Técnico", age: 28, weightClass: "Flyweight (125 lbs)", striking: 82, grappling: 85, submissions: 82, takedownDefense: 82, power: 75, cardio: 85, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 85, charisma: 78)..rank=17..wins=12..losses=2..kos=2..subs=6..leagueTag='UFA',

    Fighter(name: "Julio Santo", nickname: "El Cazador", age: 30, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 80, power: 85, cardio: 85, chin: 80, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 80)..rank=18..wins=11..losses=4..kos=6..subs=1..leagueTag='UFA',

    Fighter(name: "Jose Lim", nickname: "El Rápido", age: 27, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 80, submissions: 75, takedownDefense: 80, power: 80, cardio: 88, chin: 82, discipline: 88, injuryProneness: 80, fightIq: 82, charisma: 82)..rank=19..wins=15..losses=3..kos=5..subs=4..leagueTag='UFA',



    // ========================================================================
    // 🥈 TIER 4 - ÉLITE MUNDIAL 
    // (PFL, ONE Championship, Bellator MMA, ACA)
    // ========================================================================

    // 🟠 PFL (Professional Fighters League)
    Fighter(name: "Francis Nganou", nickname: "El Depredador", age: 37, weightClass: "Heavyweight (265 lbs)", striking: 98, grappling: 75, submissions: 60, takedownDefense: 85, power: 100, cardio: 80, chin: 99, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 95)..rank=20..wins=17..losses=3..kos=12..subs=4..leagueTag='PFL',

    Fighter(name: "Renan Ferreir", nickname: "Problema", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 92, grappling: 70, submissions: 65, takedownDefense: 75, power: 98, cardio: 80, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 88)..rank=21..wins=13..losses=3..kos=11..subs=0..leagueTag='PFL',

    Fighter(name: "Impa Kasang", nickname: "Tshilobo", age: 30, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 85, submissions: 80, takedownDefense: 85, power: 85, cardio: 88, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 85)..rank=22..wins=15..losses=4..kos=3..subs=4..leagueTag='PFL',

    Fighter(name: "Sadibou Sy", nickname: "El Sueco Dorado", age: 37, weightClass: "Welterweight (170 lbs)", striking: 90, grappling: 70, submissions: 65, takedownDefense: 85, power: 82, cardio: 88, chin: 85, discipline: 92, injuryProneness: 80, fightIq: 90, charisma: 80)..rank=23..wins=16..losses=7..kos=8..subs=0..leagueTag='PFL',

    Fighter(name: "Olivier Aubin", nickname: "The Canadian Gangster", age: 35, weightClass: "Lightweight (155 lbs)", striking: 82, grappling: 92, submissions: 88, takedownDefense: 88, power: 78, cardio: 95, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 92, charisma: 80)..rank=24..wins=21..losses=5..kos=4..subs=8..leagueTag='PFL',

    Fighter(name: "Jesus Pined", nickname: "El Peruano", age: 27, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 80, submissions: 75, takedownDefense: 85, power: 88, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 82)..rank=25..wins=23..losses=6..kos=14..subs=4..leagueTag='PFL',


    // 🟡 ONE Championship
    Fighter(name: "Anatoly Malyh", nickname: "Sladkiy", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 90, grappling: 90, submissions: 85, takedownDefense: 88, power: 95, cardio: 85, chin: 92, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 85)..rank=26..wins=14..losses=0..kos=10..subs=4..leagueTag='VFC',

    Fighter(name: "Reinier Ridder", nickname: "The Dutch Knight", age: 33, weightClass: "Middleweight (185 lbs)", striking: 78, grappling: 95, submissions: 98, takedownDefense: 80, power: 75, cardio: 90, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 90, charisma: 82)..rank=27..wins=16..losses=2..kos=3..subs=11..leagueTag='VFC',

    Fighter(name: "Christian Le", nickname: "El Guerrero Asiático", age: 25, weightClass: "Welterweight (170 lbs)", striking: 88, grappling: 88, submissions: 85, takedownDefense: 85, power: 85, cardio: 95, chin: 88, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 85)..rank=28..wins=17..losses=4..kos=12..subs=4..leagueTag='VFC',

    Fighter(name: "Ok Rae Yoo", nickname: "Coreano de Hierro", age: 33, weightClass: "Lightweight (155 lbs)", striking: 90, grappling: 80, submissions: 75, takedownDefense: 88, power: 80, cardio: 95, chin: 95, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 80)..rank=29..wins=17..losses=4..kos=4..subs=0..leagueTag='VFC',

    Fighter(name: "Tang Ka", nickname: "Guerrero Chino", age: 28, weightClass: "Featherweight (145 lbs)", striking: 92, grappling: 75, submissions: 65, takedownDefense: 85, power: 88, cardio: 92, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 88, charisma: 85)..rank=30..wins=18..losses=2..kos=14..subs=0..leagueTag='VFC',

    Fighter(name: "Fabricio Andrad", nickname: "Chico Maravilla", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 94, grappling: 75, submissions: 70, takedownDefense: 85, power: 90, cardio: 90, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 90)..rank=31..wins=9..losses=2..kos=5..subs=2..leagueTag='VFC',

    Fighter(name: "Demetrious John", nickname: "El Ratón", age: 37, weightClass: "Flyweight (125 lbs)", striking: 95, grappling: 95, submissions: 95, takedownDefense: 95, power: 82, cardio: 99, chin: 95, discipline: 99, injuryProneness: 80, fightIq: 100, charisma: 95)..rank=32..wins=25..losses=4..kos=5..subs=8..leagueTag='VFC',


    // 🔵 Bellator MMA
    Fighter(name: "Ryan Badar", nickname: "Darth", age: 40, weightClass: "Heavyweight (265 lbs)", striking: 85, grappling: 92, submissions: 80, takedownDefense: 90, power: 85, cardio: 85, chin: 80, discipline: 95, injuryProneness: 80, fightIq: 90, charisma: 80)..rank=33..wins=31..losses=7..kos=13..subs=3..leagueTag='CFC',

    Fighter(name: "Vadim Nemk", nickname: "Máquina", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 92, grappling: 90, submissions: 85, takedownDefense: 90, power: 85, cardio: 95, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 92, charisma: 80)..rank=34..wins=17..losses=2..kos=10..subs=3..leagueTag='CFC',

    Fighter(name: "Johnny Eblen", nickname: "Pressure", age: 32, weightClass: "Middleweight (185 lbs)", striking: 85, grappling: 95, submissions: 80, takedownDefense: 92, power: 82, cardio: 95, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 90, charisma: 80)..rank=35..wins=14..losses=0..kos=6..subs=1..leagueTag='CFC',

    Fighter(name: "Jason Jack", nickname: "Máquina de Patadas", age: 33, weightClass: "Welterweight (170 lbs)", striking: 92, grappling: 85, submissions: 75, takedownDefense: 88, power: 85, cardio: 92, chin: 90, discipline: 90, injuryProneness: 80, fightIq: 90, charisma: 80)..rank=36..wins=17..losses=4..kos=5..subs=3..leagueTag='CFC',

    Fighter(name: "Usman Nurmagom", nickname: "El Joven", age: 26, weightClass: "Lightweight (155 lbs)", striking: 92, grappling: 95, submissions: 90, takedownDefense: 95, power: 82, cardio: 95, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 95, charisma: 85)..rank=37..wins=17..losses=0..kos=8..subs=6..leagueTag='CFC',

    Fighter(name: "Patricio Pitbu", nickname: "Rey Pitbull", age: 36, weightClass: "Featherweight (145 lbs)", striking: 92, grappling: 85, submissions: 88, takedownDefense: 90, power: 90, cardio: 90, chin: 92, discipline: 95, injuryProneness: 85, fightIq: 95, charisma: 90)..rank=38..wins=35..losses=7..kos=11..subs=12..leagueTag='CFC',

    Fighter(name: "Patchy Mi", nickname: "El Mago", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 85, grappling: 95, submissions: 96, takedownDefense: 88, power: 80, cardio: 92, chin: 90, discipline: 90, injuryProneness: 80, fightIq: 92, charisma: 85)..rank=39..wins=19..losses=1..kos=2..subs=13..leagueTag='CFC',


    // 🟢 ACA (Absolute Championship Akhmat)
    Fighter(name: "Salimgerey Rasul", nickname: "Grozny", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 88, grappling: 85, submissions: 70, takedownDefense: 85, power: 90, cardio: 82, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 82, charisma: 75)..rank=40..wins=24..losses=9..kos=15..subs=2..leagueTag='ABYSS',

    Fighter(name: "Muslim Magom", nickname: "King of Wushu", age: 39, weightClass: "Light Heavyweight (205 lbs)", striking: 94, grappling: 75, submissions: 70, takedownDefense: 82, power: 88, cardio: 80, chin: 85, discipline: 90, injuryProneness: 90, fightIq: 88, charisma: 80)..rank=41..wins=13..losses=4..kos=5..subs=2..leagueTag='ABYSS',

    Fighter(name: "Magomedrasul Gasan", nickname: "El Tanque", age: 29, weightClass: "Middleweight (185 lbs)", striking: 85, grappling: 92, submissions: 85, takedownDefense: 90, power: 82, cardio: 90, chin: 88, discipline: 92, injuryProneness: 80, fightIq: 88, charisma: 75)..rank=42..wins=19..losses=2..kos=5..subs=2..leagueTag='ABYSS',

    Fighter(name: "Albert Tumen", nickname: "Einstein", age: 32, weightClass: "Welterweight (170 lbs)", striking: 94, grappling: 75, submissions: 70, takedownDefense: 82, power: 90, cardio: 88, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 92, charisma: 80)..rank=43..wins=24..losses=5..kos=15..subs=0..leagueTag='ABYSS',

    Fighter(name: "Abdul-Aziz Abdul", nickname: "León", age: 34, weightClass: "Lightweight (155 lbs)", striking: 88, grappling: 92, submissions: 85, takedownDefense: 90, power: 85, cardio: 90, chin: 90, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 80)..rank=44..wins=20..losses=2..kos=7..subs=6..leagueTag='ABYSS',

    Fighter(name: "Oleg Boris", nickname: "Martillo", age: 39, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 80, submissions: 70, takedownDefense: 85, power: 92, cardio: 85, chin: 92, discipline: 95, injuryProneness: 90, fightIq: 85, charisma: 75)..rank=45..wins=26..losses=6..kos=12..subs=1..leagueTag='ABYSS',



    // ========================================================================
    // 🥉 TIER 3 - POTENCIAS INTERNACIONALES
    // (KSW, Rizin FF, Oktagon MMA, AMC Fight Nights, M-1 Global)
    // ========================================================================

    // 🟣 KSW (Polonia)
    Fighter(name: "Phil De Fries", nickname: "The Freeze", age: 37, weightClass: "Heavyweight (265 lbs)", striking: 75, grappling: 95, submissions: 90, takedownDefense: 85, power: 80, cardio: 90, chin: 88, discipline: 95, injuryProneness: 80, fightIq: 88, charisma: 75)..rank=50..wins=24..losses=6..kos=6..subs=14..leagueTag='CW',

    Fighter(name: "Pawel Pawlak", nickname: "Plastinho", age: 35, weightClass: "Middleweight (185 lbs)", striking: 86, grappling: 84, submissions: 80, takedownDefense: 85, power: 82, cardio: 88, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=51..wins=23..losses=4..kos=11..subs=3..leagueTag='CW',

    Fighter(name: "Adrian Bartos", nickname: "Bartos", age: 28, weightClass: "Welterweight (170 lbs)", striking: 88, grappling: 82, submissions: 75, takedownDefense: 85, power: 90, cardio: 85, chin: 88, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 82)..rank=52..wins=14..losses=0..kos=11..subs=1..leagueTag='CW',

    Fighter(name: "Salahdine Parn", nickname: "La Maravilla", age: 26, weightClass: "Featherweight (145 lbs)", striking: 88, grappling: 88, submissions: 85, takedownDefense: 90, power: 80, cardio: 95, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 92, charisma: 88)..rank=53..wins=18..losses=2..kos=3..subs=7..leagueTag='CW',


    // 🌸 Rizin FF (Japón)
    Fighter(name: "Roberto Satosh", nickname: "Satoshi", age: 34, weightClass: "Lightweight (155 lbs)", striking: 75, grappling: 98, submissions: 99, takedownDefense: 75, power: 75, cardio: 85, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 85)..rank=54..wins=16..losses=3..kos=4..subs=11..leagueTag='SFC',

    Fighter(name: "Kleber Koik", nickname: "Jiu-Jitsu Master", age: 34, weightClass: "Featherweight (145 lbs)", striking: 75, grappling: 95, submissions: 98, takedownDefense: 80, power: 75, cardio: 88, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 85)..rank=55..wins=32..losses=7..kos=2..subs=28..leagueTag='SFC',

    Fighter(name: "Kyoji Horig", nickname: "Samurai", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 92, grappling: 85, submissions: 80, takedownDefense: 88, power: 88, cardio: 90, chin: 88, discipline: 95, injuryProneness: 85, fightIq: 92, charisma: 90)..rank=56..wins=32..losses=5..kos=15..subs=4..leagueTag='SFC',


    // 🟡 Oktagon MMA (Europa del Este)
    Fighter(name: "Karlos Vemo", nickname: "Terminator", age: 38, weightClass: "Light Heavyweight (205 lbs)", striking: 75, grappling: 95, submissions: 85, takedownDefense: 80, power: 82, cardio: 82, chin: 85, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 90)..rank=57..wins=36..losses=8..kos=9..subs=20..leagueTag='HEX',

    Fighter(name: "Patrik Kinc", nickname: "Inspector", age: 34, weightClass: "Middleweight (185 lbs)", striking: 85, grappling: 85, submissions: 88, takedownDefense: 85, power: 80, cardio: 88, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 85)..rank=58..wins=27..losses=10..kos=9..subs=13..leagueTag='HEX',

    Fighter(name: "David Kozm", nickname: "Pantera Rosa", age: 31, weightClass: "Welterweight (170 lbs)", striking: 82, grappling: 90, submissions: 85, takedownDefense: 85, power: 75, cardio: 95, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 88, charisma: 85)..rank=59..wins=32..losses=13..kos=8..subs=13..leagueTag='HEX',


    // 🔴 AMC Fight Nights (Rusia)
    Fighter(name: "Grigory Ponom", nickname: "Grizzly", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 82, grappling: 88, submissions: 80, takedownDefense: 80, power: 92, cardio: 75, chin: 82, discipline: 80, injuryProneness: 90, fightIq: 75, charisma: 75)..rank=60..wins=6..losses=3..kos=4..subs=2..leagueTag='GFN',

    Fighter(name: "Vladimir Minee", nickname: "Volzhanin", age: 34, weightClass: "Middleweight (185 lbs)", striking: 90, grappling: 75, submissions: 70, takedownDefense: 82, power: 88, cardio: 85, chin: 88, discipline: 88, injuryProneness: 85, fightIq: 85, charisma: 85)..rank=61..wins=16..losses=1..kos=11..subs=3..leagueTag='GFN',


    // ⚪ M-1 Global (Rusia Histórica)
    Fighter(name: "Ivan Drago", nickname: "Héroe Soviético", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 88, grappling: 75, submissions: 70, takedownDefense: 80, power: 92, cardio: 80, chin: 90, discipline: 95, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=62..wins=20..losses=4..kos=14..subs=1..leagueTag='N1',

    Fighter(name: "Damir Ismagul", nickname: "Qazaq", age: 33, weightClass: "Lightweight (155 lbs)", striking: 88, grappling: 82, submissions: 75, takedownDefense: 90, power: 78, cardio: 90, chin: 88, discipline: 92, injuryProneness: 80, fightIq: 90, charisma: 80)..rank=63..wins=24..losses=3..kos=12..subs=1..leagueTag='N1',



    // ========================================================================
    // 🏅 TIER 2 - CANTERAS DE TALENTO Y DESARROLLO
    // (Cage Warriors, LFA, Invicta FC, Titan FC, Deep, Road FC)
    // ========================================================================

    // 🟡 Cage Warriors (Reino Unido)
    Fighter(name: "Modestas Bukaus", nickname: "Baltic Gladiator", age: 30, weightClass: "Light Heavyweight (205 lbs)", striking: 85, grappling: 75, submissions: 70, takedownDefense: 80, power: 82, cardio: 85, chin: 82, discipline: 85, injuryProneness: 85, fightIq: 82, charisma: 80)..rank=70..wins=15..losses=6..kos=9..subs=2,
    Fighter(name: "Christian Lero", nickname: "El Inglés", age: 28, weightClass: "Middleweight (185 lbs)", striking: 82, grappling: 80, submissions: 78, takedownDefense: 80, power: 80, cardio: 85, chin: 82, discipline: 85, injuryProneness: 80, fightIq: 80, charisma: 78)..rank=71..wins=10..losses=2..kos=4..subs=3..leagueTag='KOC',

    Fighter(name: "Paul Hugh", nickname: "El Irlandés", age: 27, weightClass: "Featherweight (145 lbs)", striking: 85, grappling: 80, submissions: 82, takedownDefense: 85, power: 82, cardio: 88, chin: 88, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 88)..rank=72..wins=10..losses=1..kos=5..subs=3..leagueTag='KOC',

    Fighter(name: "Sam Creas", nickname: "UFC Vet", age: 36, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 82, submissions: 85, takedownDefense: 82, power: 78, cardio: 88, chin: 85, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 80)..rank=73..wins=16..losses=5..kos=4..subs=5..leagueTag='KOC',


    // 🔵 LFA (Legacy Fighting Alliance - EE.UU.)
    Fighter(name: "Thomas Peters", nickname: "Train", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 80, grappling: 85, submissions: 80, takedownDefense: 80, power: 85, cardio: 80, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 80, charisma: 75)..rank=74..wins=8..losses=2..kos=4..subs=3..leagueTag='RISING',

    Fighter(name: "Josh Silveir", nickname: "El Lobo", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 82, grappling: 85, submissions: 88, takedownDefense: 80, power: 80, cardio: 85, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=75..wins=12..losses=2..kos=5..subs=6..leagueTag='RISING',

    Fighter(name: "Dilano Tayl", nickname: "El Cartero", age: 27, weightClass: "Welterweight (170 lbs)", striking: 85, grappling: 80, submissions: 75, takedownDefense: 80, power: 82, cardio: 88, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 82, charisma: 80)..rank=76..wins=10..losses=3..kos=3..subs=2..leagueTag='RISING',


    // 🟣 Invicta FC (Femenino / Adaptadas Mixtas)
    Fighter(name: "Cris Cyborg", nickname: "La Reina", age: 38, weightClass: "Featherweight (145 lbs)", striking: 95, grappling: 80, submissions: 75, takedownDefense: 88, power: 95, cardio: 90, chin: 92, discipline: 95, injuryProneness: 85, fightIq: 90, charisma: 95)..rank=77..wins=27..losses=2..kos=21..subs=1..leagueTag='HFA',

    Fighter(name: "Tonya Eving", nickname: "Triple Threat", age: 42, weightClass: "Bantamweight (135 lbs)", striking: 80, grappling: 88, submissions: 85, takedownDefense: 80, power: 80, cardio: 85, chin: 90, discipline: 90, injuryProneness: 90, fightIq: 85, charisma: 80)..rank=78..wins=19..losses=9..kos=8..subs=7..leagueTag='HFA',

    Fighter(name: "Vanessa Port", nickname: "La Máquina de Guerra", age: 40, weightClass: "Flyweight (125 lbs)", striking: 88, grappling: 82, submissions: 80, takedownDefense: 85, power: 85, cardio: 85, chin: 88, discipline: 90, injuryProneness: 90, fightIq: 85, charisma: 85)..rank=79..wins=23..losses=10..kos=4..subs=11..leagueTag='HFA',


    // 🔴 Titan FC (EE.UU.)
    Fighter(name: "Jason Soar", nickname: "The Specimen", age: 34, weightClass: "Featherweight (145 lbs)", striking: 80, grappling: 85, submissions: 88, takedownDefense: 80, power: 78, cardio: 85, chin: 85, discipline: 85, injuryProneness: 80, fightIq: 82, charisma: 75)..rank=80..wins=14..losses=0..kos=3..subs=9..leagueTag='FIRST',

    Fighter(name: "Jose Tor", nickname: "Shorty", age: 31, weightClass: "Flyweight (125 lbs)", striking: 82, grappling: 82, submissions: 80, takedownDefense: 85, power: 78, cardio: 88, chin: 85, discipline: 88, injuryProneness: 80, fightIq: 85, charisma: 80)..rank=81..wins=12..losses=1..kos=4..subs=2..leagueTag='FIRST',


    // 🔵 Road FC (Corea del Sur)
    Fighter(name: "Hwang In Su", nickname: "Asesino", age: 30, weightClass: "Middleweight (185 lbs)", striking: 88, grappling: 70, submissions: 65, takedownDefense: 75, power: 90, cardio: 80, chin: 85, discipline: 80, injuryProneness: 85, fightIq: 78, charisma: 80)..rank=82..wins=7..losses=1..kos=7..subs=0..leagueTag='SHO',

    Fighter(name: "Kim Soo Chul", nickname: "Iron Boy", age: 32, weightClass: "Featherweight (145 lbs)", striking: 85, grappling: 85, submissions: 80, takedownDefense: 85, power: 80, cardio: 92, chin: 90, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 82)..rank=83..wins=21..losses=7..kos=6..subs=5..leagueTag='SHO',



    // ========================================================================
    // 🥊 TIER 1 - ESCENA REGIONAL Y ASCENSO
    // (WOW, Combate Global, Deep, Shooto, African KO)
    // ========================================================================

    // ========================================================================
    // 🇪🇸 WFW (WARRIORS FIGHTING WORLD) - TIER 2/3 ESPAÑA/EUROPA
    // Rango 80-95 | Stats: 62-74 | Promesa europea y striking agresivo
    // (Parodias del roster de WOW FC adaptadas para videojuegos sin licencias)
    // ========================================================================

    // --- Heavyweight (265 lbs) ---
    Fighter(name: "Pavle Dailenko", nickname: "El Eclipse", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 74, grappling: 62, submissions: 55, takedownDefense: 68, power: 76, cardio: 63, chin: 72, discipline: 80, injuryProneness: 82, fightIq: 66, charisma: 75)..rank=80..wins=16..losses=3..kos=13..subs=1..leagueTag='WOW',

    Fighter(name: "David Toledo", nickname: "El Caimán", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 68, grappling: 68, submissions: 65, takedownDefense: 70, power: 72, cardio: 64, chin: 70, discipline: 85, injuryProneness: 80, fightIq: 72, charisma: 70)..rank=82..wins=14..losses=5..kos=8..subs=4..leagueTag='WOW',

    Fighter(name: "Mario García", nickname: "El Terremoto", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 70, grappling: 58, submissions: 52, takedownDefense: 62, power: 74, cardio: 61, chin: 71, discipline: 78, injuryProneness: 75, fightIq: 64, charisma: 78)..rank=85..wins=9..losses=1..kos=8..subs=0..leagueTag='WOW',

    Fighter(name: "Luis Domínguez", nickname: "El Titánic", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 66, grappling: 65, submissions: 62, takedownDefense: 68, power: 70, cardio: 58, chin: 75, discipline: 85, injuryProneness: 85, fightIq: 68, charisma: 68)..rank=87..wins=18..losses=8..kos=11..subs=2..leagueTag='WOW',

    Fighter(name: "Carlos Sánchez", nickname: "La Apisonadora", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 69, submissions: 64, takedownDefense: 68, power: 68, cardio: 64, chin: 70, discipline: 82, injuryProneness: 78, fightIq: 68, charisma: 65)..rank=88..wins=10..losses=2..kos=4..subs=5..leagueTag='WOW',

    Fighter(name: "Fran Fernández", nickname: "El Glaciar", age: 30, weightClass: "Heavyweight (265 lbs)", striking: 68, grappling: 60, submissions: 50, takedownDefense: 65, power: 73, cardio: 60, chin: 72, discipline: 72, injuryProneness: 81, fightIq: 62, charisma: 72)..rank=90..wins=11..losses=4..kos=9..subs=0..leagueTag='WOW',

    Fighter(name: "Marcos Ruiz", nickname: "El Kraken", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 70, submissions: 68, takedownDefense: 66, power: 67, cardio: 62, chin: 72, discipline: 80, injuryProneness: 80, fightIq: 70, charisma: 72)..rank=91..wins=15..losses=6..kos=5..subs=8..leagueTag='WOW',

    Fighter(name: "Javi Martínez", nickname: "El Coloso", age: 26, weightClass: "Heavyweight (265 lbs)", striking: 69, grappling: 58, submissions: 54, takedownDefense: 63, power: 72, cardio: 65, chin: 68, discipline: 76, injuryProneness: 77, fightIq: 65, charisma: 74)..rank=93..wins=8..losses=0..kos=7..subs=0..leagueTag='WOW',

    Fighter(name: "Raúl Gutiérrez", nickname: "La Mole", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 67, submissions: 60, takedownDefense: 69, power: 66, cardio: 66, chin: 76, discipline: 84, injuryProneness: 79, fightIq: 67, charisma: 66)..rank=94..wins=12..losses=3..kos=4..subs=3..leagueTag='WOW',

    Fighter(name: "Iván Navarro", nickname: "El Rascacielos", age: 27, weightClass: "Heavyweight (265 lbs)", striking: 68, grappling: 62, submissions: 58, takedownDefense: 68, power: 69, cardio: 64, chin: 67, discipline: 79, injuryProneness: 76, fightIq: 66, charisma: 70)..rank=95..wins=9..losses=2..kos=6..subs=1..leagueTag='WOW',


    // --- Light Heavyweight (205 lbs) ---
    Fighter(name: "Enoch Silva", nickname: "El Decano", age: 36, weightClass: "Light Heavyweight (205 lbs)", striking: 68, grappling: 72, submissions: 68, takedownDefense: 70, power: 68, cardio: 66, chin: 74, discipline: 88, injuryProneness: 85, fightIq: 76, charisma: 78)..rank=80..wins=26..losses=10..kos=8..subs=12..leagueTag='WOW',

    Fighter(name: "Darwin Ramírez", nickname: "El Apagón", age: 30, weightClass: "Light Heavyweight (205 lbs)", striking: 74, grappling: 60, submissions: 56, takedownDefense: 66, power: 75, cardio: 68, chin: 70, discipline: 78, injuryProneness: 78, fightIq: 68, charisma: 82)..rank=82..wins=14..losses=3..kos=11..subs=1..leagueTag='WOW',

    Fighter(name: "David Madero", nickname: "El Coco", age: 29, weightClass: "Light Heavyweight (205 lbs)", striking: 67, grappling: 71, submissions: 69, takedownDefense: 68, power: 66, cardio: 70, chin: 68, discipline: 82, injuryProneness: 76, fightIq: 72, charisma: 70)..rank=84..wins=11..losses=1..kos=3..subs=7..leagueTag='WOW',

    Fighter(name: "Saúl Rivas", nickname: "El Trueno", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 70, grappling: 64, submissions: 60, takedownDefense: 67, power: 71, cardio: 67, chin: 72, discipline: 80, injuryProneness: 82, fightIq: 71, charisma: 75)..rank=86..wins=15..losses=5..kos=10..subs=2..leagueTag='WOW',

    Fighter(name: "Héctor Cruz", nickname: "La Montaña", age: 28, weightClass: "Light Heavyweight (205 lbs)", striking: 65, grappling: 68, submissions: 64, takedownDefense: 72, power: 68, cardio: 68, chin: 73, discipline: 84, injuryProneness: 79, fightIq: 68, charisma: 70)..rank=87..wins=12..losses=4..kos=5..subs=4..leagueTag='WOW',

    Fighter(name: "Bruno Gallego", nickname: "El Herrero", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 69, grappling: 65, submissions: 62, takedownDefense: 65, power: 69, cardio: 67, chin: 70, discipline: 76, injuryProneness: 81, fightIq: 67, charisma: 74)..rank=89..wins=10..losses=5..kos=6..subs=3..leagueTag='WOW',

    Fighter(name: "Ismael Ferrer", nickname: "El Bombardero", age: 26, weightClass: "Light Heavyweight (205 lbs)", striking: 72, grappling: 60, submissions: 55, takedownDefense: 63, power: 73, cardio: 69, chin: 67, discipline: 74, injuryProneness: 75, fightIq: 65, charisma: 78)..rank=91..wins=8..losses=1..kos=7..subs=0..leagueTag='WOW',

    Fighter(name: "Pedro Vidal", nickname: "El Ancla", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 63, grappling: 70, submissions: 67, takedownDefense: 74, power: 64, cardio: 66, chin: 71, discipline: 86, injuryProneness: 83, fightIq: 74, charisma: 66)..rank=92..wins=16..losses=6..kos=2..subs=10..leagueTag='WOW',

    Fighter(name: "Jorge Montes", nickname: "El Gigante", age: 27, weightClass: "Light Heavyweight (205 lbs)", striking: 68, grappling: 62, submissions: 58, takedownDefense: 68, power: 69, cardio: 68, chin: 68, discipline: 79, injuryProneness: 77, fightIq: 68, charisma: 72)..rank=94..wins=7..losses=2..kos=4..subs=1..leagueTag='WOW',

    Fighter(name: "Alfonso Bravo", nickname: "El Escudo", age: 30, weightClass: "Light Heavyweight (205 lbs)", striking: 64, grappling: 66, submissions: 61, takedownDefense: 72, power: 65, cardio: 69, chin: 74, discipline: 81, injuryProneness: 80, fightIq: 70, charisma: 69)..rank=95..wins=11..losses=3..kos=3..subs=3..leagueTag='WOW',


    // --- Middleweight (185 lbs) ---
    Fighter(name: "Daniel Hervías", nickname: "El Misil", age: 28, weightClass: "Middleweight (185 lbs)", striking: 74, grappling: 64, submissions: 60, takedownDefense: 68, power: 73, cardio: 70, chin: 69, discipline: 82, injuryProneness: 76, fightIq: 72, charisma: 82)..rank=80..wins=10..losses=1..kos=8..subs=1..leagueTag='WOW',

    Fighter(name: "Destin Osarumwense", nickname: "El Largo", age: 26, weightClass: "Middleweight (185 lbs)", striking: 71, grappling: 63, submissions: 60, takedownDefense: 66, power: 68, cardio: 71, chin: 68, discipline: 80, injuryProneness: 75, fightIq: 70, charisma: 78)..rank=82..wins=9..losses=2..kos=5..subs=2..leagueTag='WOW',

    Fighter(name: "Tony Forfi", nickname: "La Consola", age: 29, weightClass: "Middleweight (185 lbs)", striking: 66, grappling: 73, submissions: 71, takedownDefense: 69, power: 64, cardio: 70, chin: 68, discipline: 85, injuryProneness: 78, fightIq: 75, charisma: 80)..rank=83..wins=12..losses=3..kos=2..subs=9..leagueTag='WOW',

    Fighter(name: "Josh Vasco", nickname: "El Sevillano", age: 28, weightClass: "Middleweight (185 lbs)", striking: 72, grappling: 69, submissions: 68, takedownDefense: 71, power: 67, cardio: 68, chin: 64, discipline: 90, injuryProneness: 78, fightIq: 72, charisma: 80)..rank=82..wins=12..losses=3..kos=2..subs=9..leagueTag='WOW',

    Fighter(name: "Marcos Ramos", nickname: "El Verdugo", age: 32, weightClass: "Middleweight (185 lbs)", striking: 67, grappling: 70, submissions: 72, takedownDefense: 68, power: 66, cardio: 68, chin: 69, discipline: 84, injuryProneness: 80, fightIq: 73, charisma: 72)..rank=85..wins=15..losses=5..kos=4..subs=10..leagueTag='WOW',

    Fighter(name: "Joel Vargas", nickname: "El Coloso", age: 27, weightClass: "Middleweight (185 lbs)", striking: 70, grappling: 65, submissions: 61, takedownDefense: 67, power: 74, cardio: 67, chin: 71, discipline: 78, injuryProneness: 77, fightIq: 67, charisma: 75)..rank=86..wins=11..losses=3..kos=9..subs=0..leagueTag='WOW',

    Fighter(name: "Adrián Iglesias", nickname: "El Cíborg", age: 31, weightClass: "Middleweight (185 lbs)", striking: 68, grappling: 66, submissions: 64, takedownDefense: 70, power: 68, cardio: 72, chin: 74, discipline: 88, injuryProneness: 82, fightIq: 71, charisma: 65)..rank=88..wins=14..losses=6..kos=6..subs=3..leagueTag='WOW',

    Fighter(name: "Sebas Fuentes", nickname: "El Mago", age: 25, weightClass: "Middleweight (185 lbs)", striking: 71, grappling: 62, submissions: 58, takedownDefense: 65, power: 69, cardio: 70, chin: 67, discipline: 76, injuryProneness: 74, fightIq: 69, charisma: 78)..rank=89..wins=8..losses=1..kos=5..subs=1..leagueTag='WOW',

    Fighter(name: "Gonzalo Molina", nickname: "El Sicario", age: 30, weightClass: "Middleweight (185 lbs)", striking: 72, grappling: 64, submissions: 60, takedownDefense: 66, power: 70, cardio: 68, chin: 68, discipline: 81, injuryProneness: 79, fightIq: 74, charisma: 74)..rank=91..wins=13..losses=4..kos=8..subs=2..leagueTag='WOW',

    Fighter(name: "Pablo Ortiz", nickname: "El Castigador", age: 33, weightClass: "Middleweight (185 lbs)", striking: 69, grappling: 66, submissions: 62, takedownDefense: 69, power: 67, cardio: 71, chin: 70, discipline: 83, injuryProneness: 81, fightIq: 72, charisma: 70)..rank=93..wins=16..losses=7..kos=7..subs=3..leagueTag='WOW',

    Fighter(name: "Néstor Carmona", nickname: "El Oso", age: 28, weightClass: "Middleweight (185 lbs)", striking: 65, grappling: 70, submissions: 65, takedownDefense: 68, power: 68, cardio: 66, chin: 72, discipline: 79, injuryProneness: 78, fightIq: 68, charisma: 68)..rank=95..wins=10..losses=4..kos=3..subs=5..leagueTag='WOW',


    // --- Welterweight (170 lbs) ---
    Fighter(name: "Kike Merino", nickname: "Mostaza", age: 34, weightClass: "Welterweight (170 lbs)", striking: 68, grappling: 74, submissions: 71, takedownDefense: 70, power: 66, cardio: 70, chin: 71, discipline: 88, injuryProneness: 84, fightIq: 76, charisma: 84)..rank=80..wins=22..losses=8..kos=4..subs=14..leagueTag='WOW',

    Fighter(name: "Dmitri Barkov", nickname: "El Finalizador", age: 29, weightClass: "Welterweight (170 lbs)", striking: 69, grappling: 72, submissions: 70, takedownDefense: 68, power: 67, cardio: 71, chin: 69, discipline: 82, injuryProneness: 78, fightIq: 74, charisma: 76)..rank=82..wins=14..losses=2..kos=3..subs=9..leagueTag='WOW',

    Fighter(name: "Jon Izaga", nickname: "El Norteño", age: 27, weightClass: "Welterweight (170 lbs)", striking: 71, grappling: 66, submissions: 62, takedownDefense: 72, power: 72, cardio: 73, chin: 72, discipline: 84, injuryProneness: 76, fightIq: 70, charisma: 80)..rank=84..wins=11..losses=1..kos=7..subs=2..leagueTag='WOW',

    Fighter(name: "Chus Blasco", nickname: "El Ferroviario", age: 28, weightClass: "Welterweight (170 lbs)", striking: 72, grappling: 64, submissions: 60, takedownDefense: 68, power: 70, cardio: 71, chin: 68, discipline: 80, injuryProneness: 77, fightIq: 72, charisma: 82)..rank=85..wins=13..losses=3..kos=8..subs=1..leagueTag='WOW',

    Fighter(name: "Roberto Gil", nickname: "El Espartano", age: 31, weightClass: "Welterweight (170 lbs)", striking: 70, grappling: 65, submissions: 61, takedownDefense: 69, power: 68, cardio: 72, chin: 71, discipline: 85, injuryProneness: 80, fightIq: 71, charisma: 75)..rank=86..wins=15..losses=5..kos=6..subs=3..leagueTag='WOW',

    Fighter(name: "Raúl Méndez", nickname: "El Gladiador", age: 26, weightClass: "Welterweight (170 lbs)", striking: 68, grappling: 67, submissions: 64, takedownDefense: 67, power: 69, cardio: 74, chin: 72, discipline: 81, injuryProneness: 75, fightIq: 69, charisma: 80)..rank=88..wins=10..losses=2..kos=5..subs=2..leagueTag='WOW',

    Fighter(name: "Fernando Soto", nickname: "El Cazador", age: 30, weightClass: "Welterweight (170 lbs)", striking: 66, grappling: 70, submissions: 67, takedownDefense: 68, power: 65, cardio: 70, chin: 68, discipline: 83, injuryProneness: 79, fightIq: 71, charisma: 72)..rank=89..wins=12..losses=4..kos=3..subs=6..leagueTag='WOW',

    Fighter(name: "Alberto Peña", nickname: "El Toro", age: 25, weightClass: "Welterweight (170 lbs)", striking: 71, grappling: 62, submissions: 58, takedownDefense: 65, power: 71, cardio: 69, chin: 69, discipline: 77, injuryProneness: 74, fightIq: 66, charisma: 78)..rank=91..wins=8..losses=2..kos=6..subs=0..leagueTag='WOW',

    Fighter(name: "Cristian López", nickname: "El Buitre", age: 32, weightClass: "Welterweight (170 lbs)", striking: 67, grappling: 68, submissions: 66, takedownDefense: 69, power: 64, cardio: 73, chin: 69, discipline: 84, injuryProneness: 81, fightIq: 72, charisma: 70)..rank=93..wins=14..losses=6..kos=4..subs=7..leagueTag='WOW',

    Fighter(name: "Tomás Reyes", nickname: "El Demoledor", age: 29, weightClass: "Welterweight (170 lbs)", striking: 70, grappling: 63, submissions: 59, takedownDefense: 66, power: 72, cardio: 68, chin: 67, discipline: 79, injuryProneness: 78, fightIq: 68, charisma: 74)..rank=95..wins=11..losses=5..kos=8..subs=1..leagueTag='WOW',


    // --- Lightweight (155 lbs) ---
    Fighter(name: "Bryan Hoy", nickname: "El Holandés", age: 31, weightClass: "Lightweight (155 lbs)", striking: 73, grappling: 68, submissions: 64, takedownDefense: 71, power: 71, cardio: 73, chin: 71, discipline: 86, injuryProneness: 79, fightIq: 76, charisma: 82)..rank=80..wins=19..losses=4..kos=10..subs=4..leagueTag='WOW',

    Fighter(name: "Miguel Palombo", nickname: "Líneas Aéreas", age: 28, weightClass: "Lightweight (155 lbs)", striking: 65, grappling: 75, submissions: 68, takedownDefense: 72, power: 68, cardio: 72, chin: 70, discipline: 82, injuryProneness: 77, fightIq: 73, charisma: 80)..rank=82..wins=13..losses=2..kos=3..subs=8..leagueTag='WOW',

    Fighter(name: "Quique Merino", nickname: "Jalapeño", age: 34, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 74, submissions: 71, takedownDefense: 70, power: 66, cardio: 70, chin: 71, discipline: 88, injuryProneness: 84, fightIq: 76, charisma: 84)..rank=80..wins=22..losses=8..kos=4..subs=14..leagueTag='WOW',

    Fighter(name: "Umar Ibragimov", nickname: "El Caucásico", age: 26, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 74, submissions: 69, takedownDefense: 70, power: 66, cardio: 75, chin: 69, discipline: 85, injuryProneness: 76, fightIq: 72, charisma: 75)..rank=83..wins=11..losses=1..kos=4..subs=5..leagueTag='WOW',

    Fighter(name: "Abel Santino", nickname: "La Lija", age: 30, weightClass: "Lightweight (155 lbs)", striking: 67, grappling: 72, submissions: 71, takedownDefense: 68, power: 64, cardio: 71, chin: 68, discipline: 84, injuryProneness: 80, fightIq: 74, charisma: 78)..rank=85..wins=15..losses=4..kos=2..subs=10..leagueTag='WOW',

    Fighter(name: "Javi Gómez", nickname: "El Pitbull", age: 27, weightClass: "Lightweight (155 lbs)", striking: 70, grappling: 65, submissions: 62, takedownDefense: 67, power: 69, cardio: 74, chin: 73, discipline: 81, injuryProneness: 78, fightIq: 70, charisma: 82)..rank=87..wins=12..losses=3..kos=6..subs=2..leagueTag='WOW',

    Fighter(name: "Rubén Castro", nickname: "El Titán", age: 29, weightClass: "Lightweight (155 lbs)", striking: 72, grappling: 62, submissions: 58, takedownDefense: 66, power: 73, cardio: 69, chin: 70, discipline: 78, injuryProneness: 79, fightIq: 67, charisma: 76)..rank=88..wins=10..losses=4..kos=8..subs=1..leagueTag='WOW',

    Fighter(name: "Sergio Sanz", nickname: "La Máquina", age: 32, weightClass: "Lightweight (155 lbs)", striking: 69, grappling: 68, submissions: 65, takedownDefense: 69, power: 65, cardio: 78, chin: 69, discipline: 88, injuryProneness: 81, fightIq: 72, charisma: 74)..rank=90..wins=16..losses=5..kos=5..subs=4..leagueTag='WOW',

    Fighter(name: "Hugo León", nickname: "El Depredador", age: 25, weightClass: "Lightweight (155 lbs)", striking: 66, grappling: 71, submissions: 68, takedownDefense: 68, power: 67, cardio: 70, chin: 67, discipline: 80, injuryProneness: 75, fightIq: 69, charisma: 72)..rank=92..wins=9..losses=2..kos=3..subs=5..leagueTag='WOW',

    Fighter(name: "Dani Navarro", nickname: "El Martillo", age: 33, weightClass: "Lightweight (155 lbs)", striking: 71, grappling: 63, submissions: 59, takedownDefense: 66, power: 72, cardio: 68, chin: 68, discipline: 83, injuryProneness: 82, fightIq: 71, charisma: 75)..rank=93..wins=14..losses=6..kos=9..subs=1..leagueTag='WOW',

    Fighter(name: "Lucas Vidal", nickname: "El Artista", age: 24, weightClass: "Lightweight (155 lbs)", striking: 72, grappling: 60, submissions: 56, takedownDefense: 64, power: 68, cardio: 71, chin: 66, discipline: 77, injuryProneness: 74, fightIq: 68, charisma: 80)..rank=95..wins=8..losses=1..kos=5..subs=0..leagueTag='WOW',


    // --- Featherweight (145 lbs) ---
    Fighter(name: "Niko Groznyi", nickname: "El Muro", age: 28, weightClass: "Featherweight (145 lbs)", striking: 72, grappling: 68, submissions: 64, takedownDefense: 73, power: 71, cardio: 74, chin: 75, discipline: 86, injuryProneness: 77, fightIq: 74, charisma: 80)..rank=80..wins=16..losses=2..kos=8..subs=2..leagueTag='WOW',

    Fighter(name: "Ignacio Campillo", nickname: "La Anaconda", age: 27, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 75, submissions: 73, takedownDefense: 70, power: 63, cardio: 72, chin: 69, discipline: 85, injuryProneness: 76, fightIq: 75, charisma: 78)..rank=82..wins=12..losses=1..kos=1..subs=9..leagueTag='WOW',

    Fighter(name: "Isaac Villamor", nickname: "El Estratega", age: 29, weightClass: "Featherweight (145 lbs)", striking: 70, grappling: 68, submissions: 65, takedownDefense: 71, power: 65, cardio: 75, chin: 70, discipline: 88, injuryProneness: 78, fightIq: 78, charisma: 75)..rank=84..wins=14..losses=0..kos=4..subs=3..leagueTag='WOW',

    Fighter(name: "Izan Frey", nickname: "El Glaciar", age: 26, weightClass: "Featherweight (145 lbs)", striking: 69, grappling: 66, submissions: 62, takedownDefense: 69, power: 68, cardio: 73, chin: 72, discipline: 82, injuryProneness: 75, fightIq: 71, charisma: 72)..rank=85..wins=10..losses=2..kos=5..subs=2..leagueTag='WOW',

    Fighter(name: "Edu Torres", nickname: "El Águila", age: 25, weightClass: "Featherweight (145 lbs)", striking: 73, grappling: 60, submissions: 55, takedownDefense: 65, power: 70, cardio: 72, chin: 67, discipline: 79, injuryProneness: 74, fightIq: 69, charisma: 82)..rank=87..wins=9..losses=1..kos=6..subs=0..leagueTag='WOW',

    Fighter(name: "Samuel Delgado", nickname: "La Roca", age: 31, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 65, submissions: 61, takedownDefense: 68, power: 72, cardio: 69, chin: 71, discipline: 81, injuryProneness: 80, fightIq: 68, charisma: 74)..rank=89..wins=13..losses=4..kos=7..subs=1..leagueTag='WOW',

    Fighter(name: "David Ortega", nickname: "El Lobo", age: 30, weightClass: "Featherweight (145 lbs)", striking: 67, grappling: 69, submissions: 67, takedownDefense: 68, power: 66, cardio: 71, chin: 68, discipline: 83, injuryProneness: 79, fightIq: 72, charisma: 76)..rank=90..wins=11..losses=3..kos=3..subs=5..leagueTag='WOW',

    Fighter(name: "Víctor Blanco", nickname: "El Samurái", age: 28, weightClass: "Featherweight (145 lbs)", striking: 71, grappling: 63, submissions: 59, takedownDefense: 66, power: 68, cardio: 70, chin: 69, discipline: 84, injuryProneness: 77, fightIq: 70, charisma: 75)..rank=92..wins=12..losses=5..kos=5..subs=2..leagueTag='WOW',

    Fighter(name: "Álex Silva", nickname: "El Tornado", age: 24, weightClass: "Featherweight (145 lbs)", striking: 70, grappling: 61, submissions: 58, takedownDefense: 64, power: 67, cardio: 72, chin: 66, discipline: 76, injuryProneness: 73, fightIq: 67, charisma: 80)..rank=94..wins=8..losses=2..kos=4..subs=1..leagueTag='WOW',

    Fighter(name: "Mario Ruiz", nickname: "El Alquimista", age: 32, weightClass: "Featherweight (145 lbs)", striking: 66, grappling: 67, submissions: 65, takedownDefense: 67, power: 64, cardio: 70, chin: 68, discipline: 85, injuryProneness: 81, fightIq: 73, charisma: 70)..rank=95..wins=14..losses=6..kos=2..subs=6..leagueTag='WOW',


    // --- Bantamweight (135 lbs) ---
    Fighter(name: "Yeray Santana", nickname: "El Volcán", age: 27, weightClass: "Bantamweight (135 lbs)", striking: 74, grappling: 66, submissions: 62, takedownDefense: 71, power: 72, cardio: 75, chin: 72, discipline: 85, injuryProneness: 76, fightIq: 73, charisma: 85)..rank=80..wins=14..losses=1..kos=8..subs=2..leagueTag='WOW',

    Fighter(name: "Patrick Routledge", nickname: "El Dilema", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 73, grappling: 64, submissions: 60, takedownDefense: 69, power: 70, cardio: 74, chin: 70, discipline: 82, injuryProneness: 75, fightIq: 76, charisma: 82)..rank=82..wins=12..losses=2..kos=6..subs=1..leagueTag='WOW',

    Fighter(name: "Yasser Majid", nickname: "El Zafiro", age: 25, weightClass: "Bantamweight (135 lbs)", striking: 72, grappling: 65, submissions: 61, takedownDefense: 68, power: 69, cardio: 73, chin: 69, discipline: 80, injuryProneness: 74, fightIq: 71, charisma: 88)..rank=83..wins=11..losses=1..kos=5..subs=2..leagueTag='WOW',

    Fighter(name: "Karter Coe", nickname: "El Prodigio", age: 23, weightClass: "Bantamweight (135 lbs)", striking: 70, grappling: 68, submissions: 65, takedownDefense: 67, power: 66, cardio: 74, chin: 68, discipline: 84, injuryProneness: 73, fightIq: 72, charisma: 80)..rank=85..wins=9..losses=1..kos=3..subs=4..leagueTag='WOW',

    Fighter(name: "Diego Estévez", nickname: "El Doctor", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 64, grappling: 75, submissions: 74, takedownDefense: 69, power: 62, cardio: 72, chin: 68, discipline: 86, injuryProneness: 79, fightIq: 75, charisma: 74)..rank=86..wins=13..losses=3..kos=1..subs=10..leagueTag='WOW',

    Fighter(name: "Manu Ríos", nickname: "El Francotirador", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 73, grappling: 62, submissions: 58, takedownDefense: 66, power: 71, cardio: 71, chin: 67, discipline: 81, injuryProneness: 77, fightIq: 70, charisma: 76)..rank=88..wins=10..losses=2..kos=7..subs=0..leagueTag='WOW',

    Fighter(name: "Carlos Mora", nickname: "La Víbora", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 66, grappling: 71, submissions: 70, takedownDefense: 67, power: 63, cardio: 73, chin: 69, discipline: 83, injuryProneness: 78, fightIq: 72, charisma: 72)..rank=89..wins=12..losses=4..kos=2..subs=8..leagueTag='WOW',

    Fighter(name: "Aitor Mendieta", nickname: "El Rayo", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 69, submissions: 65, takedownDefense: 68, power: 67, cardio: 74, chin: 68, discipline: 80, injuryProneness: 76, fightIq: 69, charisma: 75)..rank=91..wins=9..losses=3..kos=3..subs=3..leagueTag='WOW',

    Fighter(name: "Fran Vega", nickname: "El Matador", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 70, grappling: 63, submissions: 59, takedownDefense: 65, power: 68, cardio: 70, chin: 71, discipline: 82, injuryProneness: 80, fightIq: 68, charisma: 78)..rank=93..wins=14..losses=6..kos=6..subs=1..leagueTag='WOW',

    Fighter(name: "Leo Cruz", nickname: "El Relámpago", age: 24, weightClass: "Bantamweight (135 lbs)", striking: 69, grappling: 66, submissions: 62, takedownDefense: 66, power: 65, cardio: 73, chin: 66, discipline: 78, injuryProneness: 74, fightIq: 68, charisma: 76)..rank=95..wins=8..losses=2..kos=4..subs=2..leagueTag='WOW',


    // --- Flyweight (125 lbs) ---
    Fighter(name: "Fabian Santes", nickname: "El Rey", age: 27, weightClass: "Flyweight (125 lbs)", striking: 74, grappling: 68, submissions: 64, takedownDefense: 71, power: 67, cardio: 76, chin: 70, discipline: 86, injuryProneness: 76, fightIq: 75, charisma: 82)..rank=80..wins=15..losses=1..kos=6..subs=4..leagueTag='WOW',

    Fighter(name: "Paolo Coronado", nickname: "El Chispas", age: 29, weightClass: "Flyweight (125 lbs)", striking: 73, grappling: 64, submissions: 60, takedownDefense: 68, power: 69, cardio: 74, chin: 69, discipline: 84, injuryProneness: 78, fightIq: 72, charisma: 80)..rank=82..wins=13..losses=2..kos=7..subs=1..leagueTag='WOW',

    Fighter(name: "Andoni Sanchis", nickname: "El Dóberman", age: 26, weightClass: "Flyweight (125 lbs)", striking: 70, grappling: 71, submissions: 68, takedownDefense: 69, power: 66, cardio: 77, chin: 71, discipline: 85, injuryProneness: 75, fightIq: 71, charisma: 78)..rank=83..wins=11..losses=1..kos=3..subs=5..leagueTag='WOW',

    Fighter(name: "Rafa Caldera", nickname: "La Calculadora", age: 30, weightClass: "Flyweight (125 lbs)", striking: 71, grappling: 66, submissions: 62, takedownDefense: 70, power: 65, cardio: 75, chin: 68, discipline: 88, injuryProneness: 79, fightIq: 78, charisma: 75)..rank=85..wins=14..losses=3..kos=4..subs=3..leagueTag='WOW',

    Fighter(name: "Arturo Garza", nickname: "El Felino", age: 25, weightClass: "Flyweight (125 lbs)", striking: 72, grappling: 63, submissions: 59, takedownDefense: 67, power: 66, cardio: 76, chin: 67, discipline: 80, injuryProneness: 74, fightIq: 70, charisma: 84)..rank=87..wins=9..losses=2..kos=5..subs=1..leagueTag='WOW',

    Fighter(name: "Marcos Valls", nickname: "El Lince", age: 24, weightClass: "Flyweight (125 lbs)", striking: 69, grappling: 65, submissions: 61, takedownDefense: 68, power: 64, cardio: 75, chin: 66, discipline: 79, injuryProneness: 73, fightIq: 72, charisma: 76)..rank=88..wins=8..losses=1..kos=3..subs=2..leagueTag='WOW',

    Fighter(name: "Jordi Riba", nickname: "El Huracán", age: 28, weightClass: "Flyweight (125 lbs)", striking: 71, grappling: 62, submissions: 58, takedownDefense: 66, power: 65, cardio: 78, chin: 68, discipline: 82, injuryProneness: 77, fightIq: 69, charisma: 77)..rank=90..wins=12..losses=4..kos=4..subs=0..leagueTag='WOW',

    Fighter(name: "Luis Pineda", nickname: "La Sombra", age: 32, weightClass: "Flyweight (125 lbs)", striking: 68, grappling: 68, submissions: 65, takedownDefense: 69, power: 63, cardio: 74, chin: 69, discipline: 85, injuryProneness: 81, fightIq: 73, charisma: 72)..rank=91..wins=15..losses=5..kos=2..subs=6..leagueTag='WOW',

    Fighter(name: "Tiago Mendes", nickname: "El Ciclón", age: 27, weightClass: "Flyweight (125 lbs)", striking: 70, grappling: 64, submissions: 60, takedownDefense: 65, power: 67, cardio: 73, chin: 67, discipline: 81, injuryProneness: 76, fightIq: 68, charisma: 74)..rank=93..wins=10..losses=3..kos=5..subs=1..leagueTag='WOW',

    Fighter(name: "Iván Valdés", nickname: "El Ninja", age: 29, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 70, submissions: 69, takedownDefense: 67, power: 62, cardio: 74, chin: 68, discipline: 83, injuryProneness: 78, fightIq: 71, charisma: 70)..rank=95..wins=11..losses=4..kos=1..subs=7..leagueTag='WOW',

  
    // ========================================================================
    // 🔴 COMBATE GLOBAL (HISPANOAMÉRICA) - TIER 2/3 LATINO
    // Rango 80-95 | Stats: 62-72 | Especialistas en boxeo y corazón guerrero
    // (Nombres parodiados del roster real de Combate Global + Inventados)
    // ========================================================================

    // --- Heavyweight (265 lbs) (Inventados, CG no tiene apenas pesados) ---
    Fighter(name: "Tito Banderas", nickname: "El Toro", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 68, grappling: 60, submissions: 55, takedownDefense: 66, power: 72, cardio: 63, chin: 70, discipline: 80, injuryProneness: 82, fightIq: 64, charisma: 75)..rank=82..wins=12..losses=3..kos=10..subs=0..leagueTag='GC',

    Fighter(name: "Hugo Valdes", nickname: "Machete", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 66, submissions: 60, takedownDefense: 68, power: 68, cardio: 62, chin: 72, discipline: 75, injuryProneness: 80, fightIq: 66, charisma: 70)..rank=84..wins=14..losses=5..kos=8..subs=2..leagueTag='GC',

    Fighter(name: "Manny Rios", nickname: "El Titán", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 70, grappling: 58, submissions: 52, takedownDefense: 62, power: 70, cardio: 65, chin: 68, discipline: 78, injuryProneness: 75, fightIq: 62, charisma: 78)..rank=85..wins=9..losses=1..kos=7..subs=0..leagueTag='GC',

    Fighter(name: "Jorge Paz", nickname: "El Caudillo", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 65, submissions: 62, takedownDefense: 66, power: 66, cardio: 60, chin: 74, discipline: 85, injuryProneness: 85, fightIq: 70, charisma: 68)..rank=87..wins=16..losses=8..kos=5..subs=4..leagueTag='GC',

    Fighter(name: "Beto Solis", nickname: "La Piedra", age: 26, weightClass: "Heavyweight (265 lbs)", striking: 62, grappling: 68, submissions: 65, takedownDefense: 68, power: 64, cardio: 66, chin: 70, discipline: 82, injuryProneness: 78, fightIq: 68, charisma: 65)..rank=88..wins=8..losses=2..kos=2..subs=5..leagueTag='GC',

    Fighter(name: "Nico Vargas", nickname: "Goliath", age: 30, weightClass: "Heavyweight (265 lbs)", striking: 72, grappling: 55, submissions: 50, takedownDefense: 60, power: 74, cardio: 62, chin: 66, discipline: 72, injuryProneness: 81, fightIq: 60, charisma: 76)..rank=90..wins=11..losses=4..kos=9..subs=0..leagueTag='GC',

    Fighter(name: "Rey Diaz", nickname: "El Patrón", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 66, grappling: 64, submissions: 60, takedownDefense: 65, power: 67, cardio: 64, chin: 72, discipline: 80, injuryProneness: 80, fightIq: 69, charisma: 72)..rank=91..wins=15..losses=6..kos=7..subs=3..leagueTag='GC',

    Fighter(name: "Chuy Ortiz", nickname: "Locomotora", age: 25, weightClass: "Heavyweight (265 lbs)", striking: 69, grappling: 58, submissions: 54, takedownDefense: 63, power: 71, cardio: 65, chin: 68, discipline: 76, injuryProneness: 77, fightIq: 65, charisma: 74)..rank=93..wins=7..losses=0..kos=6..subs=0..leagueTag='GC',

    Fighter(name: "Oscar Silva", nickname: "Terremoto", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 67, submissions: 64, takedownDefense: 67, power: 65, cardio: 67, chin: 69, discipline: 84, injuryProneness: 79, fightIq: 67, charisma: 66)..rank=94..wins=10..losses=3..kos=4..subs=4..leagueTag='GC',

    Fighter(name: "Rafa Mesa", nickname: "El Santo", age: 27, weightClass: "Heavyweight (265 lbs)", striking: 67, grappling: 62, submissions: 58, takedownDefense: 64, power: 69, cardio: 66, chin: 67, discipline: 79, injuryProneness: 76, fightIq: 64, charisma: 70)..rank=95..wins=8..losses=1..kos=5..subs=1..leagueTag='GC',


    // --- Light Heavyweight (205 lbs) ---
    Fighter(name: "Diego Cruz", nickname: "El Verdugo", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 66, grappling: 68, submissions: 65, takedownDefense: 68, power: 68, cardio: 68, chin: 70, discipline: 85, injuryProneness: 80, fightIq: 70, charisma: 72)..rank=82..wins=14..losses=4..kos=6..subs=5..leagueTag='GC',

    Fighter(name: "Hector Ruiz", nickname: "El Matador", age: 28, weightClass: "Light Heavyweight (205 lbs)", striking: 71, grappling: 58, submissions: 54, takedownDefense: 64, power: 70, cardio: 66, chin: 68, discipline: 78, injuryProneness: 78, fightIq: 66, charisma: 80)..rank=84..wins=11..losses=2..kos=8..subs=1..leagueTag='GC',

    Fighter(name: "Memo Soto", nickname: "La Sombra", age: 26, weightClass: "Light Heavyweight (205 lbs)", striking: 64, grappling: 70, submissions: 68, takedownDefense: 66, power: 64, cardio: 70, chin: 66, discipline: 82, injuryProneness: 76, fightIq: 69, charisma: 68)..rank=85..wins=9..losses=1..kos=2..subs=6..leagueTag='GC',

    Fighter(name: "Carlos Leon", nickname: "El Sicario", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 68, grappling: 64, submissions: 60, takedownDefense: 67, power: 69, cardio: 65, chin: 72, discipline: 80, injuryProneness: 82, fightIq: 71, charisma: 75)..rank=86..wins=16..losses=6..kos=9..subs=2..leagueTag='GC',

    Fighter(name: "Gabo Pina", nickname: "El Cazador", age: 29, weightClass: "Light Heavyweight (205 lbs)", striking: 65, grappling: 66, submissions: 64, takedownDefense: 69, power: 66, cardio: 68, chin: 69, discipline: 84, injuryProneness: 79, fightIq: 68, charisma: 70)..rank=88..wins=12..losses=4..kos=4..subs=5..leagueTag='GC',

    Fighter(name: "Saul Mora", nickname: "El Cuervo", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 67, grappling: 65, submissions: 62, takedownDefense: 65, power: 67, cardio: 67, chin: 68, discipline: 76, injuryProneness: 81, fightIq: 67, charisma: 74)..rank=89..wins=10..losses=5..kos=5..subs=3..leagueTag='GC',

    Fighter(name: "Ivan Arce", nickname: "El Demonio", age: 25, weightClass: "Light Heavyweight (205 lbs)", striking: 70, grappling: 60, submissions: 55, takedownDefense: 63, power: 71, cardio: 69, chin: 67, discipline: 74, injuryProneness: 75, fightIq: 64, charisma: 78)..rank=91..wins=8..losses=1..kos=6..subs=0..leagueTag='GC',

    Fighter(name: "Paco Luna", nickname: "El Fiero", age: 33, weightClass: "Light Heavyweight (205 lbs)", striking: 63, grappling: 69, submissions: 67, takedownDefense: 68, power: 63, cardio: 66, chin: 71, discipline: 86, injuryProneness: 83, fightIq: 72, charisma: 66)..rank=92..wins=15..losses=7..kos=3..subs=8..leagueTag='GC',

    Fighter(name: "Tavo Vega", nickname: "El Bravo", age: 27, weightClass: "Light Heavyweight (205 lbs)", striking: 69, grappling: 62, submissions: 58, takedownDefense: 65, power: 68, cardio: 68, chin: 66, discipline: 79, injuryProneness: 77, fightIq: 65, charisma: 72)..rank=94..wins=7..losses=2..kos=5..subs=1..leagueTag='GC',

    Fighter(name: "Lalo Cota", nickname: "El Salvaje", age: 30, weightClass: "Light Heavyweight (205 lbs)", striking: 66, grappling: 64, submissions: 61, takedownDefense: 66, power: 65, cardio: 67, chin: 68, discipline: 81, injuryProneness: 80, fightIq: 68, charisma: 69)..rank=95..wins=11..losses=3..kos=4..subs=3..leagueTag='GC',


    // --- Middleweight (185 lbs) ---
    Fighter(name: "Leo Cardenas", nickname: "El Puma", age: 30, weightClass: "Middleweight (185 lbs)", striking: 69, grappling: 62, submissions: 58, takedownDefense: 66, power: 70, cardio: 68, chin: 68, discipline: 80, injuryProneness: 78, fightIq: 68, charisma: 76)..rank=82..wins=12..losses=3..kos=8..subs=1..leagueTag='GC',

    Fighter(name: "Omar Rivas", nickname: "El Jaguar", age: 27, weightClass: "Middleweight (185 lbs)", striking: 65, grappling: 68, submissions: 65, takedownDefense: 69, power: 64, cardio: 70, chin: 67, discipline: 84, injuryProneness: 76, fightIq: 70, charisma: 72)..rank=83..wins=10..losses=2..kos=3..subs=5..leagueTag='GC',

    Fighter(name: "Fer Castro", nickname: "El Tigre", age: 32, weightClass: "Middleweight (185 lbs)", striking: 71, grappling: 60, submissions: 56, takedownDefense: 64, power: 72, cardio: 66, chin: 70, discipline: 78, injuryProneness: 81, fightIq: 67, charisma: 80)..rank=85..wins=15..losses=5..kos=10..subs=0..leagueTag='GC',

    Fighter(name: "Dani Robles", nickname: "El Asesino", age: 26, weightClass: "Middleweight (185 lbs)", striking: 68, grappling: 64, submissions: 60, takedownDefense: 65, power: 67, cardio: 69, chin: 66, discipline: 76, injuryProneness: 75, fightIq: 66, charisma: 74)..rank=86..wins=9..losses=1..kos=5..subs=2..leagueTag='GC',

    Fighter(name: "Beto Nava", nickname: "El Lobo", age: 29, weightClass: "Middleweight (185 lbs)", striking: 64, grappling: 66, submissions: 64, takedownDefense: 67, power: 65, cardio: 68, chin: 69, discipline: 82, injuryProneness: 79, fightIq: 69, charisma: 70)..rank=88..wins=11..losses=4..kos=4..subs=4..leagueTag='GC',

    Fighter(name: "Mau Velez", nickname: "El Tiburón", age: 34, weightClass: "Middleweight (185 lbs)", striking: 62, grappling: 70, submissions: 68, takedownDefense: 70, power: 63, cardio: 65, chin: 71, discipline: 86, injuryProneness: 82, fightIq: 72, charisma: 66)..rank=89..wins=17..losses=7..kos=2..subs=9..leagueTag='GC',

    Fighter(name: "Santi Muro", nickname: "El Buitre", age: 25, weightClass: "Middleweight (185 lbs)", striking: 67, grappling: 61, submissions: 58, takedownDefense: 63, power: 66, cardio: 70, chin: 65, discipline: 74, injuryProneness: 74, fightIq: 64, charisma: 75)..rank=91..wins=8..losses=1..kos=5..subs=1..leagueTag='GC',

    Fighter(name: "Luis Baca", nickname: "El Cóndor", age: 31, weightClass: "Middleweight (185 lbs)", striking: 66, grappling: 65, submissions: 62, takedownDefense: 68, power: 65, cardio: 67, chin: 68, discipline: 81, injuryProneness: 80, fightIq: 68, charisma: 69)..rank=92..wins=13..losses=6..kos=6..subs=3..leagueTag='GC',

    Fighter(name: "Vic Rico", nickname: "El Guerrero", age: 28, weightClass: "Middleweight (185 lbs)", striking: 69, grappling: 63, submissions: 59, takedownDefense: 66, power: 69, cardio: 68, chin: 67, discipline: 79, injuryProneness: 77, fightIq: 67, charisma: 76)..rank=94..wins=10..losses=3..kos=7..subs=0..leagueTag='GC',

    Fighter(name: "Checo Salas", nickname: "El Ninja", age: 33, weightClass: "Middleweight (185 lbs)", striking: 63, grappling: 69, submissions: 67, takedownDefense: 65, power: 62, cardio: 66, chin: 70, discipline: 85, injuryProneness: 83, fightIq: 71, charisma: 68)..rank=95..wins=14..losses=5..kos=3..subs=6..leagueTag='GC',


    // --- Welterweight (170 lbs) (Basado en peleadores reales como Roberto Romero, Cristian Perez, etc.) ---
    Fighter(name: "Beto Romeo", nickname: "Mariachi Oscuro", age: 28, weightClass: "Welterweight (170 lbs)", striking: 70, grappling: 64, submissions: 60, takedownDefense: 68, power: 70, cardio: 68, chin: 70, discipline: 82, injuryProneness: 78, fightIq: 70, charisma: 82)..rank=82..wins=12..losses=2..kos=7..subs=2..leagueTag='GC',

    Fighter(name: "Cris Peris", nickname: "Pinchos", age: 26, weightClass: "Welterweight (170 lbs)", striking: 66, grappling: 69, submissions: 68, takedownDefense: 67, power: 64, cardio: 71, chin: 68, discipline: 84, injuryProneness: 76, fightIq: 72, charisma: 78)..rank=83..wins=11..losses=1..kos=3..subs=6..leagueTag='GC',

    Fighter(name: "Dani Mora", nickname: "El Azteca", age: 31, weightClass: "Welterweight (170 lbs)", striking: 68, grappling: 65, submissions: 62, takedownDefense: 66, power: 67, cardio: 69, chin: 69, discipline: 80, injuryProneness: 80, fightIq: 68, charisma: 74)..rank=85..wins=14..losses=4..kos=6..subs=3..leagueTag='GC',

    Fighter(name: "Javi Pino", nickname: "El Zorro", age: 29, weightClass: "Welterweight (170 lbs)", striking: 65, grappling: 68, submissions: 66, takedownDefense: 69, power: 63, cardio: 70, chin: 67, discipline: 85, injuryProneness: 79, fightIq: 71, charisma: 70)..rank=86..wins=13..losses=3..kos=2..subs=7..leagueTag='GC',

    Fighter(name: "Lalo Gil", nickname: "El Rápido", age: 25, weightClass: "Welterweight (170 lbs)", striking: 71, grappling: 60, submissions: 56, takedownDefense: 65, power: 69, cardio: 70, chin: 66, discipline: 76, injuryProneness: 75, fightIq: 66, charisma: 80)..rank=88..wins=9..losses=1..kos=6..subs=0..leagueTag='GC',

    Fighter(name: "Gus Rey", nickname: "El Fuego", age: 33, weightClass: "Welterweight (170 lbs)", striking: 67, grappling: 66, submissions: 63, takedownDefense: 68, power: 66, cardio: 67, chin: 71, discipline: 82, injuryProneness: 82, fightIq: 69, charisma: 72)..rank=89..wins=16..losses=6..kos=5..subs=4..leagueTag='GC',

    Fighter(name: "Pepe Paz", nickname: "El Rayo", age: 27, weightClass: "Welterweight (170 lbs)", striking: 69, grappling: 62, submissions: 58, takedownDefense: 64, power: 68, cardio: 69, chin: 65, discipline: 78, injuryProneness: 77, fightIq: 65, charisma: 76)..rank=91..wins=10..losses=2..kos=6..subs=1..leagueTag='GC',

    Fighter(name: "Tony Lara", nickname: "El Tifón", age: 30, weightClass: "Welterweight (170 lbs)", striking: 64, grappling: 67, submissions: 65, takedownDefense: 66, power: 64, cardio: 71, chin: 68, discipline: 81, injuryProneness: 80, fightIq: 70, charisma: 68)..rank=92..wins=12..losses=5..kos=3..subs=5..leagueTag='GC',

    Fighter(name: "Kike Sol", nickname: "El Huracán", age: 24, weightClass: "Welterweight (170 lbs)", striking: 66, grappling: 63, submissions: 59, takedownDefense: 65, power: 65, cardio: 68, chin: 66, discipline: 74, injuryProneness: 74, fightIq: 64, charisma: 72)..rank=94..wins=8..losses=1..kos=4..subs=2..leagueTag='GC',

    Fighter(name: "Manny Luz", nickname: "El Tornado", age: 32, weightClass: "Welterweight (170 lbs)", striking: 63, grappling: 70, submissions: 68, takedownDefense: 70, power: 62, cardio: 66, chin: 70, discipline: 86, injuryProneness: 81, fightIq: 72, charisma: 66)..rank=95..wins=15..losses=7..kos=2..subs=8..leagueTag='GC',


    // --- Lightweight (155 lbs) (Basado en Rafa Garcia, Erick Gonzalez, Alejandro Flores) ---
    Fighter(name: "Rafita Garza", nickname: "El Don", age: 28, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 69, submissions: 66, takedownDefense: 70, power: 67, cardio: 71, chin: 70, discipline: 85, injuryProneness: 77, fightIq: 73, charisma: 82)..rank=82..wins=14..losses=2..kos=4..subs=6..leagueTag='GC',

    Fighter(name: "Eric Gonzal", nickname: "Habanero", age: 30, weightClass: "Lightweight (155 lbs)", striking: 71, grappling: 62, submissions: 58, takedownDefense: 66, power: 71, cardio: 69, chin: 68, discipline: 79, injuryProneness: 80, fightIq: 68, charisma: 80)..rank=83..wins=12..losses=4..kos=8..subs=1..leagueTag='GC',

    Fighter(name: "Andres Quinto", nickname: "Mula", age: 31, weightClass: "Lightweight (155 lbs)", striking: 69, grappling: 65, submissions: 62, takedownDefense: 68, power: 68, cardio: 70, chin: 69, discipline: 82, injuryProneness: 81, fightIq: 71, charisma: 76)..rank=85..wins=15..losses=5..kos=6..subs=3..leagueTag='GC',

    Fighter(name: "Rami Jimen", nickname: "Cachanilla", age: 26, weightClass: "Lightweight (155 lbs)", striking: 72, grappling: 60, submissions: 56, takedownDefense: 65, power: 70, cardio: 71, chin: 67, discipline: 80, injuryProneness: 76, fightIq: 67, charisma: 84)..rank=86..wins=10..losses=1..kos=7..subs=0..leagueTag='GC',

    Fighter(name: "Ale Flor", nickname: "Pollito", age: 29, weightClass: "Lightweight (155 lbs)", striking: 67, grappling: 68, submissions: 65, takedownDefense: 69, power: 65, cardio: 72, chin: 68, discipline: 84, injuryProneness: 78, fightIq: 72, charisma: 78)..rank=88..wins=13..losses=3..kos=4..subs=5..leagueTag='GC',

    Fighter(name: "Ivan Rios", nickname: "El Terrible", age: 33, weightClass: "Lightweight (155 lbs)", striking: 65, grappling: 70, submissions: 68, takedownDefense: 68, power: 64, cardio: 68, chin: 71, discipline: 86, injuryProneness: 82, fightIq: 70, charisma: 72)..rank=89..wins=17..losses=7..kos=3..subs=8..leagueTag='GC',

    Fighter(name: "Chava Soto", nickname: "El Rey", age: 27, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 64, submissions: 60, takedownDefense: 66, power: 67, cardio: 70, chin: 66, discipline: 78, injuryProneness: 77, fightIq: 66, charisma: 75)..rank=91..wins=9..losses=2..kos=5..subs=1..leagueTag='GC',

    Fighter(name: "Marcos Cruz", nickname: "El Jefe", age: 25, weightClass: "Lightweight (155 lbs)", striking: 66, grappling: 66, submissions: 63, takedownDefense: 67, power: 65, cardio: 71, chin: 67, discipline: 81, injuryProneness: 75, fightIq: 69, charisma: 74)..rank=92..wins=8..losses=1..kos=3..subs=3..leagueTag='GC',

    Fighter(name: "Nico Leon", nickname: "El Mago", age: 32, weightClass: "Lightweight (155 lbs)", striking: 64, grappling: 71, submissions: 70, takedownDefense: 69, power: 62, cardio: 69, chin: 69, discipline: 85, injuryProneness: 81, fightIq: 73, charisma: 70)..rank=94..wins=14..losses=6..kos=2..subs=9..leagueTag='GC',

    Fighter(name: "Pato Paz", nickname: "El Niño", age: 24, weightClass: "Lightweight (155 lbs)", striking: 69, grappling: 61, submissions: 57, takedownDefense: 64, power: 68, cardio: 69, chin: 65, discipline: 76, injuryProneness: 74, fightIq: 65, charisma: 77)..rank=95..wins=7..losses=1..kos=5..subs=0..leagueTag='GC',


    // --- Featherweight (145 lbs) (Basado en Levy Marroquin, John Castaneda) ---
    Fighter(name: "Levi Marroco", nickname: "El Rápido", age: 28, weightClass: "Featherweight (145 lbs)", striking: 70, grappling: 66, submissions: 62, takedownDefense: 68, power: 67, cardio: 72, chin: 69, discipline: 84, injuryProneness: 78, fightIq: 71, charisma: 80)..rank=82..wins=15..losses=3..kos=6..subs=4..leagueTag='GC',

    Fighter(name: "Juan Castaño", nickname: "Lindo Mexi", age: 31, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 69, submissions: 66, takedownDefense: 70, power: 66, cardio: 71, chin: 70, discipline: 86, injuryProneness: 80, fightIq: 74, charisma: 84)..rank=83..wins=18..losses=5..kos=5..subs=7..leagueTag='GC',

    Fighter(name: "Gus Lope", nickname: "El Duro", age: 33, weightClass: "Featherweight (145 lbs)", striking: 71, grappling: 64, submissions: 60, takedownDefense: 67, power: 70, cardio: 69, chin: 71, discipline: 82, injuryProneness: 82, fightIq: 70, charisma: 78)..rank=85..wins=16..losses=6..kos=9..subs=2..leagueTag='GC',

    Fighter(name: "Ed Chairo", nickname: "Bulldog", age: 27, weightClass: "Featherweight (145 lbs)", striking: 69, grappling: 67, submissions: 65, takedownDefense: 69, power: 68, cardio: 72, chin: 68, discipline: 85, injuryProneness: 77, fightIq: 72, charisma: 82)..rank=86..wins=11..losses=2..kos=6..subs=3..leagueTag='GC',

    Fighter(name: "Davi Martin", nickname: "Espartano", age: 25, weightClass: "Featherweight (145 lbs)", striking: 72, grappling: 60, submissions: 56, takedownDefense: 65, power: 71, cardio: 70, chin: 67, discipline: 78, injuryProneness: 75, fightIq: 67, charisma: 85)..rank=88..wins=10..losses=1..kos=8..subs=0..leagueTag='GC',

    Fighter(name: "Josue Alda", nickname: "Pochito", age: 30, weightClass: "Featherweight (145 lbs)", striking: 67, grappling: 68, submissions: 64, takedownDefense: 68, power: 65, cardio: 71, chin: 69, discipline: 83, injuryProneness: 79, fightIq: 71, charisma: 76)..rank=89..wins=13..losses=4..kos=4..subs=5..leagueTag='GC',

    Fighter(name: "Manu Gil", nickname: "El Búho", age: 29, weightClass: "Featherweight (145 lbs)", striking: 66, grappling: 65, submissions: 62, takedownDefense: 66, power: 66, cardio: 69, chin: 68, discipline: 80, injuryProneness: 78, fightIq: 69, charisma: 72)..rank=91..wins=12..losses=5..kos=5..subs=3..leagueTag='GC',

    Fighter(name: "Tomi Rey", nickname: "El Lince", age: 26, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 69, submissions: 67, takedownDefense: 67, power: 63, cardio: 70, chin: 67, discipline: 82, injuryProneness: 76, fightIq: 70, charisma: 74)..rank=92..wins=9..losses=2..kos=2..subs=5..leagueTag='GC',

    Fighter(name: "Alex Luz", nickname: "El Francotirador", age: 24, weightClass: "Featherweight (145 lbs)", striking: 70, grappling: 61, submissions: 58, takedownDefense: 64, power: 68, cardio: 69, chin: 66, discipline: 76, injuryProneness: 74, fightIq: 66, charisma: 78)..rank=94..wins=8..losses=1..kos=6..subs=1..leagueTag='GC',

    Fighter(name: "Cesar Paz", nickname: "La Víbora", age: 32, weightClass: "Featherweight (145 lbs)", striking: 64, grappling: 70, submissions: 69, takedownDefense: 69, power: 62, cardio: 68, chin: 70, discipline: 86, injuryProneness: 81, fightIq: 73, charisma: 70)..rank=95..wins=14..losses=7..kos=2..subs=8..leagueTag='GC',


    // --- Bantamweight (135 lbs) ---
    Fighter(name: "Memo Tovar", nickname: "El Indio", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 69, grappling: 65, submissions: 61, takedownDefense: 67, power: 67, cardio: 72, chin: 68, discipline: 82, injuryProneness: 77, fightIq: 70, charisma: 78)..rank=82..wins=13..losses=3..kos=5..subs=3..leagueTag='GC',

    Fighter(name: "Kike Ruiz", nickname: "El Flaco", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 66, grappling: 69, submissions: 66, takedownDefense: 70, power: 63, cardio: 73, chin: 69, discipline: 86, injuryProneness: 80, fightIq: 74, charisma: 75)..rank=83..wins=15..losses=4..kos=3..subs=7..leagueTag='GC',

    Fighter(name: "Chuy Arce", nickname: "El Chango", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 71, grappling: 62, submissions: 58, takedownDefense: 65, power: 69, cardio: 71, chin: 67, discipline: 78, injuryProneness: 76, fightIq: 67, charisma: 82)..rank=85..wins=10..losses=2..kos=7..subs=0..leagueTag='GC',

    Fighter(name: "Paco Luna", nickname: "El Chicano", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 67, submissions: 64, takedownDefense: 68, power: 66, cardio: 70, chin: 68, discipline: 84, injuryProneness: 79, fightIq: 71, charisma: 77)..rank=86..wins=12..losses=3..kos=4..subs=4..leagueTag='GC',

    Fighter(name: "Lalo Vega", nickname: "El Pillo", age: 25, weightClass: "Bantamweight (135 lbs)", striking: 67, grappling: 64, submissions: 60, takedownDefense: 66, power: 65, cardio: 72, chin: 66, discipline: 77, injuryProneness: 75, fightIq: 68, charisma: 76)..rank=88..wins=9..losses=1..kos=4..subs=2..leagueTag='GC',

    Fighter(name: "Gabo Cota", nickname: "El Bandido", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 68, submissions: 67, takedownDefense: 69, power: 64, cardio: 69, chin: 71, discipline: 85, injuryProneness: 82, fightIq: 72, charisma: 72)..rank=89..wins=16..losses=6..kos=3..subs=8..leagueTag='GC',

    Fighter(name: "Saul Mesa", nickname: "El Táctico", age: 27, weightClass: "Bantamweight (135 lbs)", striking: 66, grappling: 66, submissions: 63, takedownDefense: 67, power: 64, cardio: 71, chin: 67, discipline: 81, injuryProneness: 78, fightIq: 69, charisma: 74)..rank=91..wins=11..losses=3..kos=3..subs=3..leagueTag='GC',

    Fighter(name: "Ivan Pina", nickname: "El Reloj", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 64, grappling: 70, submissions: 69, takedownDefense: 71, power: 62, cardio: 72, chin: 68, discipline: 88, injuryProneness: 81, fightIq: 75, charisma: 70)..rank=92..wins=14..losses=5..kos=1..subs=9..leagueTag='GC',

    Fighter(name: "Tavo Mora", nickname: "El Científico", age: 24, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 61, submissions: 57, takedownDefense: 64, power: 67, cardio: 70, chin: 65, discipline: 79, injuryProneness: 74, fightIq: 66, charisma: 75)..rank=94..wins=8..losses=1..kos=5..subs=0..leagueTag='GC',

    Fighter(name: "Leo Silva", nickname: "El Profesor", age: 32, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 68, submissions: 65, takedownDefense: 68, power: 63, cardio: 70, chin: 70, discipline: 86, injuryProneness: 80, fightIq: 73, charisma: 73)..rank=95..wins=13..losses=6..kos=2..subs=6..leagueTag='GC',


    // --- Flyweight (125 lbs) ---
    Fighter(name: "Rafa Cruz", nickname: "El Mosquito", age: 27, weightClass: "Flyweight (125 lbs)", striking: 70, grappling: 64, submissions: 60, takedownDefense: 66, power: 66, cardio: 73, chin: 67, discipline: 82, injuryProneness: 77, fightIq: 70, charisma: 80)..rank=82..wins=12..losses=2..kos=5..subs=2..leagueTag='GC',

    Fighter(name: "Dani Leon", nickname: "La Pulga", age: 30, weightClass: "Flyweight (125 lbs)", striking: 66, grappling: 70, submissions: 68, takedownDefense: 71, power: 62, cardio: 74, chin: 69, discipline: 86, injuryProneness: 80, fightIq: 74, charisma: 76)..rank=83..wins=14..losses=4..kos=2..subs=7..leagueTag='GC',

    Fighter(name: "Beto Rios", nickname: "La Hormiga", age: 25, weightClass: "Flyweight (125 lbs)", striking: 68, grappling: 66, submissions: 63, takedownDefense: 67, power: 65, cardio: 72, chin: 66, discipline: 80, injuryProneness: 75, fightIq: 68, charisma: 78)..rank=85..wins=9..losses=1..kos=4..subs=3..leagueTag='GC',

    Fighter(name: "Mau Soto", nickname: "La Abeja", age: 29, weightClass: "Flyweight (125 lbs)", striking: 71, grappling: 61, submissions: 57, takedownDefense: 64, power: 68, cardio: 71, chin: 68, discipline: 78, injuryProneness: 79, fightIq: 67, charisma: 82)..rank=86..wins=11..losses=3..kos=7..subs=0..leagueTag='GC',

    Fighter(name: "Santi Paz", nickname: "La Avispa", age: 26, weightClass: "Flyweight (125 lbs)", striking: 69, grappling: 64, submissions: 60, takedownDefense: 65, power: 67, cardio: 73, chin: 67, discipline: 81, injuryProneness: 76, fightIq: 69, charisma: 77)..rank=88..wins=10..losses=2..kos=5..subs=1..leagueTag='GC',

    Fighter(name: "Luis Vargas", nickname: "El Grillo", age: 33, weightClass: "Flyweight (125 lbs)", striking: 64, grappling: 69, submissions: 67, takedownDefense: 70, power: 61, cardio: 71, chin: 71, discipline: 88, injuryProneness: 82, fightIq: 73, charisma: 72)..rank=89..wins=16..losses=6..kos=1..subs=9..leagueTag='GC',

    Fighter(name: "Vic Diaz", nickname: "El Insecto", age: 28, weightClass: "Flyweight (125 lbs)", striking: 67, grappling: 65, submissions: 62, takedownDefense: 66, power: 64, cardio: 72, chin: 68, discipline: 83, injuryProneness: 78, fightIq: 71, charisma: 75)..rank=91..wins=11..losses=4..kos=3..subs=4..leagueTag='GC',

    Fighter(name: "Checo Ortiz", nickname: "El Pequeño", age: 24, weightClass: "Flyweight (125 lbs)", striking: 72, grappling: 58, submissions: 54, takedownDefense: 62, power: 69, cardio: 70, chin: 65, discipline: 75, injuryProneness: 74, fightIq: 65, charisma: 79)..rank=92..wins=8..losses=1..kos=6..subs=0..leagueTag='GC',

    Fighter(name: "Javi Ruiz", nickname: "El Niño", age: 31, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 67, submissions: 65, takedownDefense: 68, power: 63, cardio: 71, chin: 69, discipline: 85, injuryProneness: 81, fightIq: 72, charisma: 74)..rank=94..wins=13..losses=5..kos=2..subs=6..leagueTag='GC',

    Fighter(name: "Tony Cardenas", nickname: "El Duende", age: 27, weightClass: "Flyweight (125 lbs)", striking: 66, grappling: 63, submissions: 59, takedownDefense: 65, power: 65, cardio: 70, chin: 66, discipline: 79, injuryProneness: 77, fightIq: 68, charisma: 71)..rank=95..wins=9..losses=3..kos=4..subs=2..leagueTag='GC',


    // ========================================================================
    // 🔵 DEEP (JAPÓN) - TIER 1/2 ASIÁTICO
    // Rango 80-95 | Stats: 58-68 | Cantera de talentos y veteranos japoneses
    // (Nombres ficticios/parodiados basados en el roster actual e históricos)
    // ========================================================================

    // --- Heavyweight (265 lbs) ---
    Fighter(name: "Hideki Shira", nickname: "Megatón", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 58, submissions: 50, takedownDefense: 60, power: 68, cardio: 58, chin: 68, discipline: 70, injuryProneness: 80, fightIq: 60, charisma: 75)..rank=82..wins=12..losses=5..kos=8..subs=1..leagueTag='SHO',

    Fighter(name: "Goro Nishi", nickname: "El Yokozuna", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 58, grappling: 66, submissions: 55, takedownDefense: 65, power: 65, cardio: 55, chin: 70, discipline: 65, injuryProneness: 85, fightIq: 58, charisma: 65)..rank=84..wins=9..losses=3..kos=4..subs=2..leagueTag='SHO',

    Fighter(name: "Ryota Koba", nickname: "Montaña", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 62, grappling: 64, submissions: 60, takedownDefense: 62, power: 67, cardio: 60, chin: 66, discipline: 75, injuryProneness: 78, fightIq: 62, charisma: 60)..rank=85..wins=7..losses=2..kos=5..subs=1..leagueTag='SHO',

    Fighter(name: "Taro Yamada", nickname: "El Ogro", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 66, grappling: 55, submissions: 48, takedownDefense: 58, power: 70, cardio: 56, chin: 68, discipline: 72, injuryProneness: 82, fightIq: 64, charisma: 68)..rank=87..wins=15..losses=8..kos=11..subs=0..leagueTag='SHO',

    Fighter(name: "Kenzo Ota", nickname: "La Bestia", age: 24, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 59, submissions: 52, takedownDefense: 60, power: 68, cardio: 62, chin: 65, discipline: 70, injuryProneness: 75, fightIq: 58, charisma: 62)..rank=88..wins=5..losses=1..kos=4..subs=0..leagueTag='SHO',

    Fighter(name: "Yosu Hira", nickname: "Crash", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 60, grappling: 62, submissions: 58, takedownDefense: 64, power: 63, cardio: 64, chin: 64, discipline: 78, injuryProneness: 80, fightIq: 65, charisma: 58)..rank=90..wins=8..losses=4..kos=2..subs=3..leagueTag='SHO',

    Fighter(name: "Daichi Sano", nickname: "Tsunami", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 63, grappling: 60, submissions: 55, takedownDefense: 62, power: 66, cardio: 59, chin: 67, discipline: 82, injuryProneness: 81, fightIq: 66, charisma: 64)..rank=91..wins=11..losses=6..kos=6..subs=2..leagueTag='SHO',

    Fighter(name: "Nobu Yama", nickname: "El Monje", age: 27, weightClass: "Heavyweight (265 lbs)", striking: 59, grappling: 65, submissions: 64, takedownDefense: 66, power: 60, cardio: 65, chin: 63, discipline: 85, injuryProneness: 77, fightIq: 63, charisma: 60)..rank=93..wins=6..losses=2..kos=1..subs=4..leagueTag='SHO',

    Fighter(name: "Shin Kato", nickname: "Acero", age: 25, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 58, submissions: 50, takedownDefense: 60, power: 69, cardio: 63, chin: 66, discipline: 74, injuryProneness: 76, fightIq: 59, charisma: 66)..rank=94..wins=4..losses=0..kos=3..subs=0..leagueTag='SHO',

    Fighter(name: "Riki Taka", nickname: "El Gallo", age: 30, weightClass: "Heavyweight (265 lbs)", striking: 61, grappling: 63, submissions: 60, takedownDefense: 65, power: 62, cardio: 66, chin: 65, discipline: 80, injuryProneness: 79, fightIq: 68, charisma: 62)..rank=95..wins=9..losses=5..kos=2..subs=3..leagueTag='SHO',


    // --- Light Heavyweight (205 lbs) ---
    Fighter(name: "Yoshi Sudo", nickname: "El Judoca", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 60, grappling: 68, submissions: 65, takedownDefense: 66, power: 62, cardio: 64, chin: 68, discipline: 85, injuryProneness: 80, fightIq: 70, charisma: 65)..rank=82..wins=14..losses=4..kos=3..subs=7..leagueTag='SHO',

    Fighter(name: "Taka Mura", nickname: "El Lobo", age: 28, weightClass: "Light Heavyweight (205 lbs)", striking: 66, grappling: 60, submissions: 55, takedownDefense: 64, power: 67, cardio: 66, chin: 66, discipline: 75, injuryProneness: 78, fightIq: 64, charisma: 70)..rank=84..wins=10..losses=3..kos=6..subs=1..leagueTag='SHO',

    Fighter(name: "Kenjiro Ishi", nickname: "Diamante", age: 25, weightClass: "Light Heavyweight (205 lbs)", striking: 63, grappling: 65, submissions: 62, takedownDefense: 65, power: 64, cardio: 68, chin: 65, discipline: 80, injuryProneness: 75, fightIq: 66, charisma: 62)..rank=85..wins=8..losses=1..kos=3..subs=3..leagueTag='SHO',

    Fighter(name: "Shoma Ando", nickname: "El Sicario", age: 34, weightClass: "Light Heavyweight (205 lbs)", striking: 68, grappling: 58, submissions: 52, takedownDefense: 62, power: 69, cardio: 62, chin: 69, discipline: 78, injuryProneness: 82, fightIq: 68, charisma: 72)..rank=86..wins=16..losses=7..kos=10..subs=0..leagueTag='SHO',

    Fighter(name: "Hiroshi Kawa", nickname: "El Samurai", age: 29, weightClass: "Light Heavyweight (205 lbs)", striking: 65, grappling: 64, submissions: 60, takedownDefense: 66, power: 65, cardio: 67, chin: 67, discipline: 82, injuryProneness: 79, fightIq: 65, charisma: 68)..rank=88..wins=11..losses=4..kos=5..subs=2..leagueTag='SHO',

    Fighter(name: "Daijiro Tano", nickname: "Tornado", age: 26, weightClass: "Light Heavyweight (205 lbs)", striking: 64, grappling: 66, submissions: 64, takedownDefense: 68, power: 63, cardio: 69, chin: 66, discipline: 76, injuryProneness: 77, fightIq: 67, charisma: 64)..rank=89..wins=7..losses=2..kos=2..subs=4..leagueTag='SHO',

    Fighter(name: "Kento Nishi", nickname: "El Fantasma", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 62, grappling: 67, submissions: 68, takedownDefense: 65, power: 60, cardio: 68, chin: 65, discipline: 84, injuryProneness: 81, fightIq: 71, charisma: 60)..rank=91..wins=12..losses=5..kos=1..subs=8..leagueTag='SHO',

    Fighter(name: "Renzo Iida", nickname: "El Muro", age: 35, weightClass: "Light Heavyweight (205 lbs)", striking: 61, grappling: 69, submissions: 66, takedownDefense: 70, power: 62, cardio: 65, chin: 70, discipline: 88, injuryProneness: 85, fightIq: 72, charisma: 66)..rank=92..wins=18..losses=9..kos=4..subs=7..leagueTag='SHO',

    Fighter(name: "Takumi Omi", nickname: "La Máquina", age: 24, weightClass: "Light Heavyweight (205 lbs)", striking: 67, grappling: 59, submissions: 54, takedownDefense: 63, power: 68, cardio: 66, chin: 64, discipline: 72, injuryProneness: 74, fightIq: 62, charisma: 68)..rank=94..wins=5..losses=0..kos=4..subs=0..leagueTag='SHO',

    Fighter(name: "Naoki Yano", nickname: "Bonsai", age: 27, weightClass: "Light Heavyweight (205 lbs)", striking: 63, grappling: 63, submissions: 60, takedownDefense: 64, power: 64, cardio: 67, chin: 65, discipline: 80, injuryProneness: 76, fightIq: 64, charisma: 62)..rank=95..wins=6..losses=2..kos=2..subs=2..leagueTag='SHO',


    // --- Middleweight (185 lbs) ---
    Fighter(name: "Yuta Okamo", nickname: "El Tigre", age: 30, weightClass: "Middleweight (185 lbs)", striking: 67, grappling: 63, submissions: 58, takedownDefense: 66, power: 68, cardio: 68, chin: 67, discipline: 82, injuryProneness: 78, fightIq: 66, charisma: 75)..rank=82..wins=13..losses=3..kos=7..subs=1..leagueTag='SHO',

    Fighter(name: "Satoru Hoshi", nickname: "El Ermitaño", age: 33, weightClass: "Middleweight (185 lbs)", striking: 62, grappling: 69, submissions: 68, takedownDefense: 68, power: 61, cardio: 66, chin: 68, discipline: 86, injuryProneness: 81, fightIq: 72, charisma: 65)..rank=83..wins=15..losses=6..kos=2..subs=9..leagueTag='SHO',

    Fighter(name: "Kohei Kido", nickname: "El Relámpago", age: 26, weightClass: "Middleweight (185 lbs)", striking: 68, grappling: 58, submissions: 52, takedownDefense: 62, power: 66, cardio: 70, chin: 65, discipline: 75, injuryProneness: 76, fightIq: 64, charisma: 78)..rank=84..wins=9..losses=2..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Asahi Mura", nickname: "Corazón", age: 29, weightClass: "Middleweight (185 lbs)", striking: 65, grappling: 65, submissions: 64, takedownDefense: 67, power: 64, cardio: 69, chin: 66, discipline: 80, injuryProneness: 79, fightIq: 68, charisma: 70)..rank=86..wins=11..losses=4..kos=4..subs=4..leagueTag='SHO',

    Fighter(name: "Riku Nishi", nickname: "El Táctico", age: 31, weightClass: "Middleweight (185 lbs)", striking: 64, grappling: 66, submissions: 65, takedownDefense: 69, power: 63, cardio: 67, chin: 69, discipline: 84, injuryProneness: 80, fightIq: 70, charisma: 66)..rank=88..wins=14..losses=5..kos=3..subs=6..leagueTag='SHO',

    Fighter(name: "Minato Ito", nickname: "El Ninja", age: 25, weightClass: "Middleweight (185 lbs)", striking: 66, grappling: 62, submissions: 60, takedownDefense: 65, power: 65, cardio: 68, chin: 65, discipline: 78, injuryProneness: 75, fightIq: 65, charisma: 72)..rank=89..wins=8..losses=1..kos=4..subs=2..leagueTag='SHO',

    Fighter(name: "Shoji Tano", nickname: "La Sombra", age: 34, weightClass: "Middleweight (185 lbs)", striking: 63, grappling: 68, submissions: 66, takedownDefense: 66, power: 62, cardio: 65, chin: 67, discipline: 85, injuryProneness: 82, fightIq: 71, charisma: 64)..rank=91..wins=17..losses=9..kos=2..subs=10..leagueTag='SHO',

    Fighter(name: "Haruto Endo", nickname: "El Búho", age: 27, weightClass: "Middleweight (185 lbs)", striking: 61, grappling: 67, submissions: 68, takedownDefense: 64, power: 60, cardio: 70, chin: 64, discipline: 81, injuryProneness: 77, fightIq: 69, charisma: 68)..rank=92..wins=7..losses=3..kos=1..subs=5..leagueTag='SHO',

    Fighter(name: "Yuma Yano", nickname: "El Cazador", age: 24, weightClass: "Middleweight (185 lbs)", striking: 67, grappling: 59, submissions: 55, takedownDefense: 63, power: 69, cardio: 67, chin: 66, discipline: 72, injuryProneness: 74, fightIq: 61, charisma: 70)..rank=94..wins=5..losses=0..kos=4..subs=0..leagueTag='SHO',

    Fighter(name: "Kosei Aoki", nickname: "El Muro", age: 35, weightClass: "Middleweight (185 lbs)", striking: 65, grappling: 64, submissions: 61, takedownDefense: 68, power: 65, cardio: 62, chin: 71, discipline: 88, injuryProneness: 84, fightIq: 73, charisma: 65)..rank=95..wins=20..losses=12..kos=7..subs=4..leagueTag='SHO',


    // --- Welterweight (170 lbs) ---
    Fighter(name: "Shuto Kida", nickname: "El Samurai", age: 30, weightClass: "Welterweight (170 lbs)", striking: 66, grappling: 67, submissions: 64, takedownDefense: 69, power: 65, cardio: 68, chin: 68, discipline: 84, injuryProneness: 80, fightIq: 71, charisma: 76)..rank=82..wins=14..losses=3..kos=5..subs=5..leagueTag='SHO',

    Fighter(name: "Yama Omi", nickname: "El Prodigio", age: 23, weightClass: "Welterweight (170 lbs)", striking: 68, grappling: 62, submissions: 58, takedownDefense: 65, power: 67, cardio: 71, chin: 66, discipline: 78, injuryProneness: 75, fightIq: 66, charisma: 82)..rank=83..wins=9..losses=1..kos=6..subs=1..leagueTag='SHO',

    Fighter(name: "Taki Hira", nickname: "El Fiero", age: 32, weightClass: "Welterweight (170 lbs)", striking: 69, grappling: 59, submissions: 54, takedownDefense: 63, power: 71, cardio: 66, chin: 69, discipline: 80, injuryProneness: 81, fightIq: 68, charisma: 78)..rank=85..wins=16..losses=6..kos=10..subs=0..leagueTag='SHO',

    Fighter(name: "Kento Eto", nickname: "El Reloj", age: 28, weightClass: "Welterweight (170 lbs)", striking: 64, grappling: 68, submissions: 67, takedownDefense: 67, power: 62, cardio: 70, chin: 67, discipline: 85, injuryProneness: 78, fightIq: 72, charisma: 70)..rank=86..wins=11..losses=4..kos=2..subs=7..leagueTag='SHO',

    Fighter(name: "Riki Nishi", nickname: "El Bombardero", age: 26, weightClass: "Welterweight (170 lbs)", striking: 70, grappling: 58, submissions: 55, takedownDefense: 64, power: 69, cardio: 67, chin: 66, discipline: 75, injuryProneness: 76, fightIq: 65, charisma: 74)..rank=88..wins=8..losses=2..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Gota Mura", nickname: "El Sólido", age: 34, weightClass: "Welterweight (170 lbs)", striking: 62, grappling: 69, submissions: 65, takedownDefense: 70, power: 63, cardio: 65, chin: 72, discipline: 88, injuryProneness: 83, fightIq: 70, charisma: 65)..rank=89..wins=18..losses=8..kos=4..subs=6..leagueTag='SHO',

    Fighter(name: "Sora Sano", nickname: "El Fantasma", age: 29, weightClass: "Welterweight (170 lbs)", striking: 65, grappling: 65, submissions: 62, takedownDefense: 66, power: 65, cardio: 69, chin: 68, discipline: 82, injuryProneness: 79, fightIq: 69, charisma: 71)..rank=91..wins=10..losses=3..kos=4..subs=3..leagueTag='SHO',

    Fighter(name: "Jin Kawa", nickname: "El Guerrero", age: 25, weightClass: "Welterweight (170 lbs)", striking: 67, grappling: 61, submissions: 58, takedownDefense: 65, power: 66, cardio: 68, chin: 65, discipline: 77, injuryProneness: 75, fightIq: 64, charisma: 75)..rank=93..wins=7..losses=1..kos=4..subs=1..leagueTag='SHO',

    Fighter(name: "Nori Ishi", nickname: "La Serpiente", age: 31, weightClass: "Welterweight (170 lbs)", striking: 61, grappling: 68, submissions: 69, takedownDefense: 65, power: 60, cardio: 67, chin: 66, discipline: 84, injuryProneness: 80, fightIq: 73, charisma: 68)..rank=94..wins=12..losses=5..kos=1..subs=8..leagueTag='SHO',

    Fighter(name: "Tetsu Ando", nickname: "El Novato", age: 24, weightClass: "Welterweight (170 lbs)", striking: 64, grappling: 60, submissions: 56, takedownDefense: 63, power: 64, cardio: 66, chin: 65, discipline: 74, injuryProneness: 74, fightIq: 62, charisma: 69)..rank=95..wins=5..losses=0..kos=3..subs=1..leagueTag='SHO',


    // --- Lightweight (155 lbs) (Basado en la cantera ligera de Deep) ---
    Fighter(name: "Yuko Kita", nickname: "El Jefe", age: 31, weightClass: "Lightweight (155 lbs)", striking: 67, grappling: 68, submissions: 65, takedownDefense: 69, power: 65, cardio: 69, chin: 68, discipline: 85, injuryProneness: 80, fightIq: 73, charisma: 78)..rank=82..wins=16..losses=4..kos=5..subs=6..leagueTag='SHO',

    Fighter(name: "Nobu Taka", nickname: "El Salvaje", age: 28, weightClass: "Lightweight (155 lbs)", striking: 70, grappling: 58, submissions: 54, takedownDefense: 64, power: 69, cardio: 68, chin: 66, discipline: 78, injuryProneness: 78, fightIq: 66, charisma: 82)..rank=83..wins=11..losses=3..kos=8..subs=0..leagueTag='SHO',

    Fighter(name: "Max Bodi", nickname: "El Cuerpo", age: 33, weightClass: "Lightweight (155 lbs)", striking: 65, grappling: 69, submissions: 66, takedownDefense: 68, power: 64, cardio: 66, chin: 71, discipline: 86, injuryProneness: 82, fightIq: 70, charisma: 70)..rank=85..wins=18..losses=6..kos=4..subs=7..leagueTag='SHO',

    Fighter(name: "Capi Kido", nickname: "El Héroe", age: 26, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 63, submissions: 60, takedownDefense: 66, power: 67, cardio: 71, chin: 67, discipline: 80, injuryProneness: 76, fightIq: 68, charisma: 76)..rank=86..wins=9..losses=2..kos=5..subs=2..leagueTag='SHO',

    Fighter(name: "Kenji Sasa", nickname: "El Ninja", age: 29, weightClass: "Lightweight (155 lbs)", striking: 64, grappling: 67, submissions: 68, takedownDefense: 65, power: 62, cardio: 69, chin: 66, discipline: 82, injuryProneness: 79, fightIq: 71, charisma: 69)..rank=88..wins=12..losses=4..kos=2..subs=7..leagueTag='SHO',

    Fighter(name: "Hiroto Endo", nickname: "El Destructor", age: 25, weightClass: "Lightweight (155 lbs)", striking: 69, grappling: 60, submissions: 56, takedownDefense: 63, power: 68, cardio: 67, chin: 65, discipline: 76, injuryProneness: 75, fightIq: 65, charisma: 75)..rank=89..wins=8..losses=1..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Daiki Ota", nickname: "El Muro", age: 34, weightClass: "Lightweight (155 lbs)", striking: 62, grappling: 70, submissions: 64, takedownDefense: 71, power: 63, cardio: 65, chin: 73, discipline: 88, injuryProneness: 84, fightIq: 72, charisma: 66)..rank=91..wins=19..losses=8..kos=3..subs=5..leagueTag='SHO',

    Fighter(name: "Toma Yano", nickname: "El Rápido", age: 27, weightClass: "Lightweight (155 lbs)", striking: 66, grappling: 64, submissions: 62, takedownDefense: 67, power: 64, cardio: 70, chin: 68, discipline: 81, injuryProneness: 77, fightIq: 69, charisma: 72)..rank=92..wins=10..losses=3..kos=4..subs=3..leagueTag='SHO',

    Fighter(name: "Kosei Kawa", nickname: "El Lince", age: 30, weightClass: "Lightweight (155 lbs)", striking: 63, grappling: 66, submissions: 67, takedownDefense: 64, power: 61, cardio: 68, chin: 67, discipline: 83, injuryProneness: 80, fightIq: 70, charisma: 68)..rank=94..wins=13..losses=5..kos=2..subs=8..leagueTag='SHO',

    Fighter(name: "Shoji Ito", nickname: "Tornado", age: 24, weightClass: "Lightweight (155 lbs)", striking: 67, grappling: 61, submissions: 58, takedownDefense: 65, power: 66, cardio: 69, chin: 66, discipline: 75, injuryProneness: 74, fightIq: 64, charisma: 74)..rank=95..wins=6..losses=0..kos=4..subs=1..leagueTag='SHO',


    // --- Featherweight (145 lbs) ---
    Fighter(name: "Keiso Kura", nickname: "El Asesino", age: 29, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 66, submissions: 62, takedownDefense: 68, power: 66, cardio: 70, chin: 68, discipline: 84, injuryProneness: 79, fightIq: 71, charisma: 75)..rank=82..wins=12..losses=3..kos=5..subs=3..leagueTag='SHO',

    Fighter(name: "Yuto Ishi", nickname: "El Francotirador", age: 32, weightClass: "Featherweight (145 lbs)", striking: 70, grappling: 59, submissions: 55, takedownDefense: 65, power: 68, cardio: 68, chin: 69, discipline: 80, injuryProneness: 81, fightIq: 68, charisma: 72)..rank=83..wins=15..losses=5..kos=8..subs=1..leagueTag='SHO',

    Fighter(name: "Deri Yamam", nickname: "El Loco", age: 27, weightClass: "Featherweight (145 lbs)", striking: 69, grappling: 63, submissions: 60, takedownDefense: 66, power: 67, cardio: 71, chin: 67, discipline: 78, injuryProneness: 77, fightIq: 69, charisma: 80)..rank=85..wins=10..losses=2..kos=6..subs=2..leagueTag='SHO',

    Fighter(name: "Tatsu Naka", nickname: "El Guerrero", age: 30, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 68, submissions: 65, takedownDefense: 67, power: 64, cardio: 69, chin: 70, discipline: 85, injuryProneness: 80, fightIq: 72, charisma: 70)..rank=86..wins=14..losses=4..kos=3..subs=6..leagueTag='SHO',

    Fighter(name: "Ren Mura", nickname: "El Ágil", age: 25, weightClass: "Featherweight (145 lbs)", striking: 67, grappling: 62, submissions: 58, takedownDefense: 64, power: 65, cardio: 72, chin: 66, discipline: 79, injuryProneness: 76, fightIq: 67, charisma: 76)..rank=88..wins=8..losses=1..kos=4..subs=1..leagueTag='SHO',

    Fighter(name: "Koki Endo", nickname: "El Zorro", age: 31, weightClass: "Featherweight (145 lbs)", striking: 64, grappling: 67, submissions: 67, takedownDefense: 65, power: 62, cardio: 68, chin: 68, discipline: 83, injuryProneness: 80, fightIq: 73, charisma: 68)..rank=89..wins=13..losses=6..kos=2..subs=7..leagueTag='SHO',

    Fighter(name: "Soma Hira", nickname: "El Tanque", age: 34, weightClass: "Featherweight (145 lbs)", striking: 66, grappling: 65, submissions: 60, takedownDefense: 70, power: 66, cardio: 67, chin: 72, discipline: 87, injuryProneness: 83, fightIq: 68, charisma: 66)..rank=91..wins=17..losses=8..kos=6..subs=2..leagueTag='SHO',

    Fighter(name: "Riku Kido", nickname: "Rayo", age: 24, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 60, submissions: 56, takedownDefense: 63, power: 67, cardio: 69, chin: 65, discipline: 75, injuryProneness: 75, fightIq: 65, charisma: 74)..rank=92..wins=7..losses=2..kos=5..subs=0..leagueTag='SHO',

    Fighter(name: "Asahi Mura", nickname: "El Táctico", age: 28, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 66, submissions: 64, takedownDefense: 66, power: 63, cardio: 70, chin: 68, discipline: 81, injuryProneness: 78, fightIq: 70, charisma: 71)..rank=94..wins=9..losses=3..kos=2..subs=4..leagueTag='SHO',

    Fighter(name: "Yuma Yano", nickname: "El Búho", age: 26, weightClass: "Featherweight (145 lbs)", striking: 63, grappling: 68, submissions: 66, takedownDefense: 64, power: 60, cardio: 71, chin: 66, discipline: 82, injuryProneness: 77, fightIq: 71, charisma: 67)..rank=95..wins=8..losses=4..kos=1..subs=5..leagueTag='SHO',


    // --- Bantamweight (135 lbs) ---
    Fighter(name: "Tatsu Ota", nickname: "El Gorila", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 66, submissions: 63, takedownDefense: 68, power: 69, cardio: 70, chin: 69, discipline: 84, injuryProneness: 80, fightIq: 72, charisma: 78)..rank=82..wins=14..losses=3..kos=6..subs=3..leagueTag='SHO',

    Fighter(name: "Ryo Moto", nickname: "El Técnico", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 66, grappling: 69, submissions: 66, takedownDefense: 69, power: 64, cardio: 71, chin: 68, discipline: 86, injuryProneness: 79, fightIq: 74, charisma: 72)..rank=83..wins=13..losses=4..kos=3..subs=6..leagueTag='SHO',

    Fighter(name: "Shoji Mura", nickname: "Showman", age: 34, weightClass: "Bantamweight (135 lbs)", striking: 67, grappling: 64, submissions: 60, takedownDefense: 67, power: 67, cardio: 67, chin: 71, discipline: 81, injuryProneness: 83, fightIq: 70, charisma: 84)..rank=85..wins=18..losses=7..kos=7..subs=2..leagueTag='SHO',

    Fighter(name: "Kenji Matsu", nickname: "El Relámpago", age: 25, weightClass: "Bantamweight (135 lbs)", striking: 69, grappling: 60, submissions: 56, takedownDefense: 64, power: 68, cardio: 72, chin: 66, discipline: 77, injuryProneness: 76, fightIq: 66, charisma: 76)..rank=86..wins=9..losses=1..kos=5..subs=1..leagueTag='SHO',

    Fighter(name: "Hiro Sano", nickname: "El Ninja", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 64, grappling: 68, submissions: 67, takedownDefense: 65, power: 62, cardio: 71, chin: 67, discipline: 83, injuryProneness: 78, fightIq: 73, charisma: 70)..rank=88..wins=10..losses=3..kos=2..subs=5..leagueTag='SHO',

    Fighter(name: "Daiki Ito", nickname: "El Muro", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 67, submissions: 64, takedownDefense: 71, power: 65, cardio: 68, chin: 72, discipline: 87, injuryProneness: 82, fightIq: 70, charisma: 68)..rank=89..wins=16..losses=6..kos=4..subs=4..leagueTag='SHO',

    Fighter(name: "Sora Kawa", nickname: "El Cazador", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 67, grappling: 63, submissions: 59, takedownDefense: 66, power: 66, cardio: 70, chin: 67, discipline: 79, injuryProneness: 77, fightIq: 68, charisma: 74)..rank=91..wins=8..losses=2..kos=4..subs=2..leagueTag='SHO',

    Fighter(name: "Ren Nishi", nickname: "El Demonio", age: 24, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 59, submissions: 55, takedownDefense: 63, power: 67, cardio: 69, chin: 65, discipline: 75, injuryProneness: 75, fightIq: 64, charisma: 73)..rank=92..wins=6..losses=1..kos=4..subs=0..leagueTag='SHO',

    Fighter(name: "Yuta Hoshi", nickname: "El Estratega", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 63, grappling: 68, submissions: 66, takedownDefense: 65, power: 61, cardio: 69, chin: 68, discipline: 85, injuryProneness: 80, fightIq: 72, charisma: 67)..rank=94..wins=11..losses=5..kos=1..subs=6..leagueTag='SHO',

    Fighter(name: "Toma Kido", nickname: "El Fantasma", age: 27, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 65, submissions: 63, takedownDefense: 66, power: 64, cardio: 70, chin: 67, discipline: 82, injuryProneness: 78, fightIq: 69, charisma: 71)..rank=95..wins=7..losses=3..kos=2..subs=3..leagueTag='SHO',


    // --- Flyweight (125 lbs) ---
    Fighter(name: "Sho Wada", nickname: "El Artista", age: 27, weightClass: "Flyweight (125 lbs)", striking: 68, grappling: 66, submissions: 62, takedownDefense: 67, power: 65, cardio: 72, chin: 68, discipline: 85, injuryProneness: 78, fightIq: 72, charisma: 78)..rank=82..wins=12..losses=3..kos=4..subs=4..leagueTag='SHO',

    Fighter(name: "Ryu Taka", nickname: "El Dragón", age: 29, weightClass: "Flyweight (125 lbs)", striking: 67, grappling: 67, submissions: 65, takedownDefense: 68, power: 64, cardio: 71, chin: 69, discipline: 83, injuryProneness: 79, fightIq: 71, charisma: 74)..rank=83..wins=11..losses=4..kos=3..subs=3..leagueTag='SHO',

    Fighter(name: "Hiro Samura", nickname: "El Relámpago", age: 24, weightClass: "Flyweight (125 lbs)", striking: 66, grappling: 69, submissions: 67, takedownDefense: 66, power: 63, cardio: 73, chin: 67, discipline: 81, injuryProneness: 76, fightIq: 70, charisma: 76)..rank=85..wins=9..losses=1..kos=2..subs=5..leagueTag='SHO',

    Fighter(name: "Kenji Mura", nickname: "El Asesino", age: 31, weightClass: "Flyweight (125 lbs)", striking: 69, grappling: 61, submissions: 57, takedownDefense: 65, power: 68, cardio: 70, chin: 68, discipline: 79, injuryProneness: 81, fightIq: 67, charisma: 72)..rank=86..wins=14..losses=5..kos=7..subs=1..leagueTag='SHO',

    Fighter(name: "Soma Ito", nickname: "La Sombra", age: 26, weightClass: "Flyweight (125 lbs)", striking: 64, grappling: 68, submissions: 66, takedownDefense: 65, power: 62, cardio: 72, chin: 66, discipline: 84, injuryProneness: 78, fightIq: 71, charisma: 69)..rank=88..wins=8..losses=2..kos=1..subs=4..leagueTag='SHO',

    Fighter(name: "Asahi Kawa", nickname: "El Muro", age: 33, weightClass: "Flyweight (125 lbs)", striking: 63, grappling: 68, submissions: 65, takedownDefense: 71, power: 61, cardio: 69, chin: 70, discipline: 87, injuryProneness: 82, fightIq: 72, charisma: 67)..rank=89..wins=15..losses=7..kos=2..subs=5..leagueTag='SHO',

    Fighter(name: "Yuta Endo", nickname: "El Loco", age: 25, weightClass: "Flyweight (125 lbs)", striking: 68, grappling: 62, submissions: 59, takedownDefense: 64, power: 66, cardio: 71, chin: 65, discipline: 77, injuryProneness: 76, fightIq: 66, charisma: 75)..rank=91..wins=7..losses=2..kos=4..subs=1..leagueTag='SHO',

    Fighter(name: "Kosei Taka", nickname: "El Zorro", age: 28, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 66, submissions: 64, takedownDefense: 66, power: 64, cardio: 70, chin: 67, discipline: 82, injuryProneness: 79, fightIq: 69, charisma: 70)..rank=92..wins=10..losses=4..kos=2..subs=3..leagueTag='SHO',

    Fighter(name: "Riki Mita", nickname: "El Búho", age: 30, weightClass: "Flyweight (125 lbs)", striking: 62, grappling: 67, submissions: 67, takedownDefense: 65, power: 60, cardio: 72, chin: 66, discipline: 85, injuryProneness: 80, fightIq: 73, charisma: 65)..rank=94..wins=11..losses=5..kos=1..subs=6..leagueTag='SHO',

    Fighter(name: "Hinata Sho", nickname: "El Tanque", age: 23, weightClass: "Flyweight (125 lbs)", striking: 66, grappling: 61, submissions: 58, takedownDefense: 64, power: 65, cardio: 69, chin: 68, discipline: 75, injuryProneness: 75, fightIq: 65, charisma: 73)..rank=95..wins=5..losses=0..kos=3..subs=0..leagueTag='SHO',


    // ========================================================================
    // 🟡 SHOOTO (JAPÓN) - TIER 2/3 ASIÁTICO (ROSTER ACTUAL)
    // Rango 75-88 | Stats: 62-72 | Promesas y campeones japoneses modernos
    // Nombres parodiados de la plantilla actual + inventados para pesos altos
    // ========================================================================

    // --- Heavyweight (265 lbs) ---
    Fighter(name: "Taisei Sudo", nickname: "Godzilla", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 68, submissions: 62, takedownDefense: 66, power: 72, cardio: 63, chin: 70, discipline: 80, injuryProneness: 78, fightIq: 65, charisma: 70)..rank=75..wins=12..losses=3..kos=8..subs=2..leagueTag='SHO',

    Fighter(name: "Hideki Mura", nickname: "El Yokozuna", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 62, grappling: 70, submissions: 65, takedownDefense: 72, power: 68, cardio: 62, chin: 74, discipline: 85, injuryProneness: 80, fightIq: 68, charisma: 65)..rank=77..wins=15..losses=6..kos=5..subs=5..leagueTag='SHO',

    Fighter(name: "Daiki Tano", nickname: "Raijin", age: 26, weightClass: "Heavyweight (265 lbs)", striking: 68, grappling: 60, submissions: 55, takedownDefense: 64, power: 70, cardio: 65, chin: 68, discipline: 75, injuryProneness: 82, fightIq: 64, charisma: 75)..rank=78..wins=10..losses=2..kos=7..subs=0..leagueTag='SHO',

    Fighter(name: "Kenjiro Ota", nickname: "El Monstruo", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 66, submissions: 64, takedownDefense: 65, power: 67, cardio: 64, chin: 72, discipline: 78, injuryProneness: 84, fightIq: 66, charisma: 62)..rank=80..wins=14..losses=7..kos=6..subs=4..leagueTag='SHO',

    Fighter(name: "Hiroshi Iida", nickname: "Montaña", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 63, grappling: 65, submissions: 60, takedownDefense: 68, power: 71, cardio: 60, chin: 75, discipline: 82, injuryProneness: 79, fightIq: 62, charisma: 60)..rank=81..wins=9..losses=4..kos=5..subs=1..leagueTag='SHO',

    Fighter(name: "Shoma Kido", nickname: "El Oso", age: 25, weightClass: "Heavyweight (265 lbs)", striking: 66, grappling: 62, submissions: 58, takedownDefense: 63, power: 69, cardio: 66, chin: 67, discipline: 74, injuryProneness: 77, fightIq: 65, charisma: 68)..rank=83..wins=8..losses=1..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Kenta Nishi", nickname: "Tsunami", age: 30, weightClass: "Heavyweight (265 lbs)", striking: 61, grappling: 69, submissions: 67, takedownDefense: 65, power: 65, cardio: 64, chin: 69, discipline: 80, injuryProneness: 81, fightIq: 70, charisma: 64)..rank=84..wins=11..losses=5..kos=3..subs=6..leagueTag='SHO',

    Fighter(name: "Takumi Hira", nickname: "Rompehuesos", age: 27, weightClass: "Heavyweight (265 lbs)", striking: 67, grappling: 58, submissions: 52, takedownDefense: 62, power: 73, cardio: 63, chin: 66, discipline: 76, injuryProneness: 83, fightIq: 61, charisma: 72)..rank=86..wins=7..losses=3..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Naoki Yano", nickname: "Bonsai", age: 24, weightClass: "Heavyweight (265 lbs)", striking: 60, grappling: 64, submissions: 62, takedownDefense: 67, power: 62, cardio: 67, chin: 68, discipline: 85, injuryProneness: 76, fightIq: 67, charisma: 66)..rank=87..wins=6..losses=2..kos=1..subs=3..leagueTag='SHO',

    Fighter(name: "Ryu Matsu", nickname: "Kaiser", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 63, submissions: 59, takedownDefense: 64, power: 66, cardio: 61, chin: 71, discipline: 79, injuryProneness: 85, fightIq: 69, charisma: 61)..rank=88..wins=16..losses=9..kos=8..subs=2..leagueTag='SHO',


    // --- Light Heavyweight (205 lbs) ---
    Fighter(name: "Yudai Asaka", nickname: "El Samurai", age: 28, weightClass: "Light Heavyweight (205 lbs)", striking: 66, grappling: 67, submissions: 63, takedownDefense: 68, power: 68, cardio: 67, chin: 70, discipline: 82, injuryProneness: 78, fightIq: 71, charisma: 75)..rank=75..wins=14..losses=3..kos=7..subs=4..leagueTag='SHO',

    Fighter(name: "Kaito Gomi", nickname: "El Demonio", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 69, grappling: 60, submissions: 55, takedownDefense: 65, power: 71, cardio: 66, chin: 69, discipline: 78, injuryProneness: 81, fightIq: 68, charisma: 80)..rank=76..wins=12..losses=4..kos=9..subs=1..leagueTag='SHO',

    Fighter(name: "Ryota Sano", nickname: "El Ronin", age: 26, weightClass: "Light Heavyweight (205 lbs)", striking: 63, grappling: 69, submissions: 68, takedownDefense: 66, power: 64, cardio: 69, chin: 68, discipline: 85, injuryProneness: 76, fightIq: 72, charisma: 68)..rank=78..wins=10..losses=2..kos=2..subs=6..leagueTag='SHO',

    Fighter(name: "Sora Hoshi", nickname: "El Cuervo", age: 33, weightClass: "Light Heavyweight (205 lbs)", striking: 67, grappling: 64, submissions: 60, takedownDefense: 69, power: 66, cardio: 65, chin: 72, discipline: 80, injuryProneness: 83, fightIq: 69, charisma: 70)..rank=79..wins=15..losses=6..kos=5..subs=3..leagueTag='SHO',

    Fighter(name: "Takeru Ito", nickname: "La Sombra", age: 29, weightClass: "Light Heavyweight (205 lbs)", striking: 65, grappling: 66, submissions: 65, takedownDefense: 67, power: 65, cardio: 68, chin: 67, discipline: 77, injuryProneness: 79, fightIq: 70, charisma: 72)..rank=81..wins=11..losses=5..kos=4..subs=4..leagueTag='SHO',

    Fighter(name: "Ren Kurosaki", nickname: "Máquina", age: 25, weightClass: "Light Heavyweight (205 lbs)", striking: 68, grappling: 58, submissions: 52, takedownDefense: 64, power: 70, cardio: 67, chin: 66, discipline: 74, injuryProneness: 80, fightIq: 65, charisma: 76)..rank=82..wins=9..losses=2..kos=7..subs=0..leagueTag='SHO',

    Fighter(name: "Haruto Endo", nickname: "El Muro", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 61, grappling: 70, submissions: 66, takedownDefense: 71, power: 63, cardio: 64, chin: 73, discipline: 84, injuryProneness: 82, fightIq: 67, charisma: 64)..rank=84..wins=13..losses=7..kos=3..subs=5..leagueTag='SHO',

    Fighter(name: "Kosei Aoki", nickname: "El Loco", age: 27, weightClass: "Light Heavyweight (205 lbs)", striking: 64, grappling: 63, submissions: 68, takedownDefense: 62, power: 65, cardio: 66, chin: 68, discipline: 71, injuryProneness: 78, fightIq: 66, charisma: 78)..rank=85..wins=8..losses=4..kos=2..subs=6..leagueTag='SHO',

    Fighter(name: "Yuto Naka", nickname: "Asesino", age: 24, weightClass: "Light Heavyweight (205 lbs)", striking: 66, grappling: 61, submissions: 58, takedownDefense: 65, power: 67, cardio: 69, chin: 65, discipline: 79, injuryProneness: 75, fightIq: 68, charisma: 71)..rank=87..wins=6..losses=1..kos=4..subs=1..leagueTag='SHO',

    Fighter(name: "Sho Taishi", nickname: "El Jefe", age: 35, weightClass: "Light Heavyweight (205 lbs)", striking: 62, grappling: 68, submissions: 62, takedownDefense: 68, power: 64, cardio: 62, chin: 71, discipline: 86, injuryProneness: 85, fightIq: 73, charisma: 69)..rank=88..wins=18..losses=10..kos=5..subs=7..leagueTag='SHO',


    // --- Middleweight (185 lbs) ---
    Fighter(name: "Riku Yamato", nickname: "El Dragón", age: 28, weightClass: "Middleweight (185 lbs)", striking: 68, grappling: 65, submissions: 62, takedownDefense: 67, power: 68, cardio: 68, chin: 69, discipline: 82, injuryProneness: 78, fightIq: 72, charisma: 78)..rank=75..wins=13..losses=3..kos=6..subs=3..leagueTag='SHO',

    Fighter(name: "Soma Okada", nickname: "El Francotirador", age: 30, weightClass: "Middleweight (185 lbs)", striking: 70, grappling: 60, submissions: 55, takedownDefense: 65, power: 65, cardio: 69, chin: 68, discipline: 80, injuryProneness: 80, fightIq: 70, charisma: 75)..rank=77..wins=11..losses=4..kos=7..subs=0..leagueTag='SHO',

    Fighter(name: "Ibuki Kawa", nickname: "El Monje", age: 26, weightClass: "Middleweight (185 lbs)", striking: 63, grappling: 71, submissions: 68, takedownDefense: 69, power: 62, cardio: 70, chin: 70, discipline: 86, injuryProneness: 77, fightIq: 73, charisma: 65)..rank=78..wins=10..losses=2..kos=2..subs=6..leagueTag='SHO',

    Fighter(name: "Koki Taka", nickname: "El Relámpago", age: 25, weightClass: "Middleweight (185 lbs)", striking: 67, grappling: 64, submissions: 60, takedownDefense: 66, power: 66, cardio: 71, chin: 67, discipline: 78, injuryProneness: 76, fightIq: 69, charisma: 72)..rank=80..wins=9..losses=2..kos=5..subs=1..leagueTag='SHO',

    Fighter(name: "Yuma Hoshi", nickname: "El Tanque", age: 32, weightClass: "Middleweight (185 lbs)", striking: 64, grappling: 68, submissions: 64, takedownDefense: 70, power: 67, cardio: 65, chin: 73, discipline: 84, injuryProneness: 81, fightIq: 68, charisma: 68)..rank=81..wins=14..losses=6..kos=4..subs=5..leagueTag='SHO',

    Fighter(name: "Hayato Riu", nickname: "Tornado", age: 29, weightClass: "Middleweight (185 lbs)", striking: 69, grappling: 59, submissions: 56, takedownDefense: 64, power: 70, cardio: 67, chin: 66, discipline: 75, injuryProneness: 79, fightIq: 66, charisma: 80)..rank=83..wins=12..losses=5..kos=8..subs=0..leagueTag='SHO',

    Fighter(name: "Asahi Nishi", nickname: "El Táctico", age: 27, weightClass: "Middleweight (185 lbs)", striking: 65, grappling: 66, submissions: 67, takedownDefense: 65, power: 63, cardio: 69, chin: 68, discipline: 81, injuryProneness: 78, fightIq: 74, charisma: 70)..rank=84..wins=8..losses=3..kos=2..subs=4..leagueTag='SHO',

    Fighter(name: "Hinata Mori", nickname: "Corazón", age: 34, weightClass: "Middleweight (185 lbs)", striking: 62, grappling: 67, submissions: 65, takedownDefense: 68, power: 64, cardio: 66, chin: 72, discipline: 88, injuryProneness: 83, fightIq: 71, charisma: 66)..rank=86..wins=15..losses=8..kos=3..subs=6..leagueTag='SHO',

    Fighter(name: "Minato Fuji", nickname: "Araña", age: 24, weightClass: "Middleweight (185 lbs)", striking: 64, grappling: 62, submissions: 70, takedownDefense: 63, power: 61, cardio: 68, chin: 65, discipline: 72, injuryProneness: 75, fightIq: 67, charisma: 74)..rank=87..wins=7..losses=2..kos=1..subs=5..leagueTag='SHO',

    Fighter(name: "Kenjiro Mita", nickname: "El Rápido", age: 31, weightClass: "Middleweight (185 lbs)", striking: 66, grappling: 63, submissions: 60, takedownDefense: 65, power: 65, cardio: 70, chin: 68, discipline: 79, injuryProneness: 80, fightIq: 68, charisma: 71)..rank=88..wins=11..losses=5..kos=4..subs=2..leagueTag='SHO',


    // --- Welterweight (170 lbs) (Basado en Shutaro Debana, Yamato Nishikawa, etc.) ---
    Fighter(name: "Shuto Debano", nickname: "El Judoka", age: 34, weightClass: "Welterweight (170 lbs)", striking: 61, grappling: 72, submissions: 70, takedownDefense: 68, power: 60, cardio: 66, chin: 69, discipline: 85, injuryProneness: 81, fightIq: 74, charisma: 70)..rank=75..wins=16..losses=5..kos=2..subs=10..leagueTag='SHO',

    Fighter(name: "Yama Nishiko", nickname: "El Prodigio", age: 22, weightClass: "Welterweight (170 lbs)", striking: 69, grappling: 64, submissions: 62, takedownDefense: 66, power: 65, cardio: 72, chin: 68, discipline: 80, injuryProneness: 74, fightIq: 72, charisma: 82)..rank=76..wins=12..losses=1..kos=5..subs=4..leagueTag='SHO',

    Fighter(name: "Taki Eto", nickname: "El Fiero", age: 31, weightClass: "Welterweight (170 lbs)", striking: 68, grappling: 65, submissions: 60, takedownDefense: 67, power: 67, cardio: 69, chin: 71, discipline: 82, injuryProneness: 79, fightIq: 69, charisma: 75)..rank=78..wins=14..losses=4..kos=6..subs=2..leagueTag='SHO',

    Fighter(name: "Kento Omi", nickname: "El Reloj", age: 27, weightClass: "Welterweight (170 lbs)", striking: 65, grappling: 67, submissions: 66, takedownDefense: 65, power: 63, cardio: 70, chin: 67, discipline: 84, injuryProneness: 77, fightIq: 71, charisma: 68)..rank=79..wins=10..losses=3..kos=3..subs=5..leagueTag='SHO',

    Fighter(name: "Riki Yoshi", nickname: "El Bombardero", age: 25, weightClass: "Welterweight (170 lbs)", striking: 70, grappling: 58, submissions: 54, takedownDefense: 64, power: 69, cardio: 68, chin: 66, discipline: 76, injuryProneness: 76, fightIq: 65, charisma: 78)..rank=81..wins=9..losses=2..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Gota Hira", nickname: "El Sólido", age: 33, weightClass: "Welterweight (170 lbs)", striking: 64, grappling: 69, submissions: 65, takedownDefense: 69, power: 64, cardio: 67, chin: 72, discipline: 86, injuryProneness: 80, fightIq: 70, charisma: 66)..rank=82..wins=15..losses=7..kos=4..subs=5..leagueTag='SHO',

    Fighter(name: "Sora Kida", nickname: "El Fantasma", age: 29, weightClass: "Welterweight (170 lbs)", striking: 66, grappling: 63, submissions: 68, takedownDefense: 63, power: 62, cardio: 69, chin: 65, discipline: 79, injuryProneness: 78, fightIq: 68, charisma: 74)..rank=84..wins=11..losses=5..kos=2..subs=7..leagueTag='SHO',

    Fighter(name: "Jin Mura", nickname: "El Guerrero", age: 30, weightClass: "Welterweight (170 lbs)", striking: 67, grappling: 65, submissions: 61, takedownDefense: 66, power: 66, cardio: 68, chin: 68, discipline: 81, injuryProneness: 79, fightIq: 67, charisma: 71)..rank=85..wins=12..losses=6..kos=5..subs=2..leagueTag='SHO',

    Fighter(name: "Nori Aoki", nickname: "La Serpiente", age: 26, weightClass: "Welterweight (170 lbs)", striking: 62, grappling: 68, submissions: 70, takedownDefense: 64, power: 61, cardio: 67, chin: 67, discipline: 83, injuryProneness: 75, fightIq: 72, charisma: 69)..rank=87..wins=8..losses=3..kos=1..subs=6..leagueTag='SHO',

    Fighter(name: "Tetsu Sano", nickname: "El Novato", age: 23, weightClass: "Welterweight (170 lbs)", striking: 65, grappling: 61, submissions: 58, takedownDefense: 62, power: 65, cardio: 66, chin: 66, discipline: 74, injuryProneness: 74, fightIq: 62, charisma: 70)..rank=88..wins=6..losses=1..kos=3..subs=1..leagueTag='SHO',


    // --- Lightweight (155 lbs) (Basado en Yuki Kawana, Nobumitsu, Max The Body) ---
    Fighter(name: "Yuko Kawano", nickname: "El Jefe", age: 32, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 68, submissions: 64, takedownDefense: 70, power: 68, cardio: 70, chin: 72, discipline: 85, injuryProneness: 80, fightIq: 74, charisma: 78)..rank=75..wins=18..losses=5..kos=6..subs=4..leagueTag='SHO',

    Fighter(name: "Nobu Tayson", nickname: "El Salvaje", age: 35, weightClass: "Lightweight (155 lbs)", striking: 71, grappling: 58, submissions: 52, takedownDefense: 65, power: 72, cardio: 65, chin: 68, discipline: 75, injuryProneness: 82, fightIq: 65, charisma: 85)..rank=76..wins=14..losses=7..kos=10..subs=0..leagueTag='SHO',

    Fighter(name: "Max El Cuerpo", nickname: "Body", age: 30, weightClass: "Lightweight (155 lbs)", striking: 69, grappling: 64, submissions: 60, takedownDefense: 67, power: 70, cardio: 68, chin: 70, discipline: 80, injuryProneness: 78, fightIq: 68, charisma: 82)..rank=78..wins=12..losses=4..kos=8..subs=1..leagueTag='SHO',

    Fighter(name: "Capi Asia", nickname: "El Héroe", age: 33, weightClass: "Lightweight (155 lbs)", striking: 66, grappling: 70, submissions: 68, takedownDefense: 68, power: 64, cardio: 69, chin: 71, discipline: 88, injuryProneness: 81, fightIq: 72, charisma: 75)..rank=79..wins=15..losses=6..kos=3..subs=7..leagueTag='SHO',

    Fighter(name: "Kenji Sasa", nickname: "El Ninja", age: 28, weightClass: "Lightweight (155 lbs)", striking: 65, grappling: 67, submissions: 66, takedownDefense: 66, power: 63, cardio: 71, chin: 67, discipline: 82, injuryProneness: 77, fightIq: 70, charisma: 70)..rank=81..wins=11..losses=3..kos=4..subs=4..leagueTag='SHO',

    Fighter(name: "Hiroto Mura", nickname: "El Destructor", age: 26, weightClass: "Lightweight (155 lbs)", striking: 70, grappling: 60, submissions: 55, takedownDefense: 64, power: 69, cardio: 67, chin: 66, discipline: 76, injuryProneness: 76, fightIq: 66, charisma: 76)..rank=82..wins=9..losses=2..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Daiki Ota", nickname: "El Muro", age: 31, weightClass: "Lightweight (155 lbs)", striking: 64, grappling: 69, submissions: 65, takedownDefense: 71, power: 65, cardio: 66, chin: 72, discipline: 84, injuryProneness: 80, fightIq: 69, charisma: 68)..rank=84..wins=13..losses=5..kos=3..subs=5..leagueTag='SHO',

    Fighter(name: "Toma Endo", nickname: "El Rápido", age: 25, weightClass: "Lightweight (155 lbs)", striking: 67, grappling: 62, submissions: 60, takedownDefense: 65, power: 66, cardio: 70, chin: 68, discipline: 78, injuryProneness: 75, fightIq: 67, charisma: 72)..rank=85..wins=8..losses=1..kos=5..subs=1..leagueTag='SHO',

    Fighter(name: "Kosei Kawa", nickname: "El Lince", age: 29, weightClass: "Lightweight (155 lbs)", striking: 63, grappling: 65, submissions: 68, takedownDefense: 63, power: 62, cardio: 68, chin: 65, discipline: 81, injuryProneness: 79, fightIq: 71, charisma: 69)..rank=87..wins=10..losses=4..kos=2..subs=6..leagueTag='SHO',

    Fighter(name: "Shoji Ito", nickname: "Tornado", age: 24, weightClass: "Lightweight (155 lbs)", striking: 66, grappling: 60, submissions: 58, takedownDefense: 62, power: 65, cardio: 67, chin: 66, discipline: 74, injuryProneness: 74, fightIq: 64, charisma: 71)..rank=88..wins=7..losses=2..kos=4..subs=1..leagueTag='SHO',


    // --- Featherweight (145 lbs) (Basado en Keisuke Sasu, Yuta Nezu, etc.) ---
    Fighter(name: "Keiso Sasi", nickname: "El Asesino", age: 29, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 67, submissions: 64, takedownDefense: 69, power: 66, cardio: 70, chin: 68, discipline: 85, injuryProneness: 78, fightIq: 73, charisma: 76)..rank=75..wins=14..losses=3..kos=5..subs=4..leagueTag='SHO',

    Fighter(name: "Yuto Neza", nickname: "El Francotirador", age: 34, weightClass: "Featherweight (145 lbs)", striking: 71, grappling: 60, submissions: 55, takedownDefense: 66, power: 68, cardio: 68, chin: 69, discipline: 80, injuryProneness: 81, fightIq: 70, charisma: 74)..rank=76..wins=16..losses=6..kos=8..subs=1..leagueTag='SHO',

    Fighter(name: "Deri Yamam", nickname: "El Loco", age: 27, weightClass: "Featherweight (145 lbs)", striking: 69, grappling: 64, submissions: 60, takedownDefense: 65, power: 69, cardio: 69, chin: 67, discipline: 75, injuryProneness: 76, fightIq: 66, charisma: 82)..rank=78..wins=11..losses=2..kos=7..subs=1..leagueTag='SHO',

    Fighter(name: "Tatsu Naka", nickname: "El Guerrero", age: 31, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 68, submissions: 66, takedownDefense: 68, power: 64, cardio: 68, chin: 71, discipline: 84, injuryProneness: 79, fightIq: 71, charisma: 70)..rank=79..wins=13..losses=4..kos=3..subs=6..leagueTag='SHO',

    Fighter(name: "Ren Ishi", nickname: "El Ágil", age: 25, weightClass: "Featherweight (145 lbs)", striking: 67, grappling: 62, submissions: 58, takedownDefense: 64, power: 65, cardio: 71, chin: 66, discipline: 78, injuryProneness: 75, fightIq: 68, charisma: 75)..rank=81..wins=9..losses=1..kos=4..subs=2..leagueTag='SHO',

    Fighter(name: "Koki Endo", nickname: "El Zorro", age: 30, weightClass: "Featherweight (145 lbs)", striking: 64, grappling: 66, submissions: 68, takedownDefense: 65, power: 62, cardio: 69, chin: 68, discipline: 82, injuryProneness: 80, fightIq: 72, charisma: 68)..rank=82..wins=12..losses=5..kos=2..subs=7..leagueTag='SHO',

    Fighter(name: "Soma Hira", nickname: "El Tanque", age: 33, weightClass: "Featherweight (145 lbs)", striking: 66, grappling: 65, submissions: 60, takedownDefense: 70, power: 67, cardio: 66, chin: 72, discipline: 86, injuryProneness: 82, fightIq: 69, charisma: 66)..rank=84..wins=15..losses=7..kos=5..subs=2..leagueTag='SHO',

    Fighter(name: "Riku Kido", nickname: "Rayo", age: 24, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 60, submissions: 56, takedownDefense: 63, power: 66, cardio: 68, chin: 65, discipline: 74, injuryProneness: 74, fightIq: 64, charisma: 71)..rank=85..wins=7..losses=2..kos=4..subs=0..leagueTag='SHO',

    Fighter(name: "Asahi Mura", nickname: "El Táctico", age: 28, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 65, submissions: 62, takedownDefense: 66, power: 64, cardio: 67, chin: 68, discipline: 80, injuryProneness: 77, fightIq: 68, charisma: 69)..rank=87..wins=10..losses=3..kos=3..subs=3..leagueTag='SHO',

    Fighter(name: "Yuma Yano", nickname: "El Búho", age: 26, weightClass: "Featherweight (145 lbs)", striking: 63, grappling: 67, submissions: 65, takedownDefense: 64, power: 61, cardio: 70, chin: 66, discipline: 81, injuryProneness: 78, fightIq: 70, charisma: 67)..rank=88..wins=8..losses=4..kos=1..subs=5..leagueTag='SHO',


    // --- Bantamweight (135 lbs) (Basado en Tatsuya Ando, Ryo Okada, Shoji) ---
    Fighter(name: "Tatsuo Anda", nickname: "El Gorila", age: 32, weightClass: "Bantamweight (135 lbs)", striking: 69, grappling: 66, submissions: 62, takedownDefense: 68, power: 70, cardio: 68, chin: 70, discipline: 84, injuryProneness: 80, fightIq: 71, charisma: 80)..rank=75..wins=16..losses=4..kos=8..subs=3..leagueTag='SHO',

    Fighter(name: "Ryu Okado", nickname: "El Técnico", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 67, grappling: 69, submissions: 65, takedownDefense: 70, power: 64, cardio: 70, chin: 68, discipline: 88, injuryProneness: 78, fightIq: 75, charisma: 74)..rank=76..wins=15..losses=5..kos=4..subs=5..leagueTag='SHO',

    Fighter(name: "Sho Okado", nickname: "Showman", age: 35, weightClass: "Bantamweight (135 lbs)", striking: 66, grappling: 64, submissions: 60, takedownDefense: 66, power: 68, cardio: 65, chin: 72, discipline: 80, injuryProneness: 82, fightIq: 70, charisma: 85)..rank=78..wins=18..losses=8..kos=7..subs=2..leagueTag='SHO',

    Fighter(name: "Kenji Matsu", nickname: "El Relámpago", age: 25, weightClass: "Bantamweight (135 lbs)", striking: 70, grappling: 60, submissions: 55, takedownDefense: 65, power: 68, cardio: 71, chin: 66, discipline: 76, injuryProneness: 75, fightIq: 67, charisma: 78)..rank=79..wins=10..losses=2..kos=6..subs=0..leagueTag='SHO',

    Fighter(name: "Hiro Sano", nickname: "El Ninja", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 64, grappling: 68, submissions: 67, takedownDefense: 66, power: 62, cardio: 70, chin: 68, discipline: 82, injuryProneness: 77, fightIq: 72, charisma: 70)..rank=81..wins=11..losses=3..kos=2..subs=6..leagueTag='SHO',

    Fighter(name: "Daiki Ito", nickname: "El Muro", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 66, submissions: 62, takedownDefense: 72, power: 65, cardio: 67, chin: 71, discipline: 86, injuryProneness: 81, fightIq: 69, charisma: 68)..rank=82..wins=14..losses=6..kos=4..subs=4..leagueTag='SHO',

    Fighter(name: "Sora Kawa", nickname: "El Cazador", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 63, submissions: 58, takedownDefense: 64, power: 66, cardio: 69, chin: 67, discipline: 78, injuryProneness: 76, fightIq: 66, charisma: 72)..rank=84..wins=8..losses=1..kos=4..subs=2..leagueTag='SHO',

    Fighter(name: "Ren Mura", nickname: "El Demonio", age: 24, weightClass: "Bantamweight (135 lbs)", striking: 67, grappling: 59, submissions: 56, takedownDefense: 62, power: 67, cardio: 68, chin: 65, discipline: 74, injuryProneness: 74, fightIq: 62, charisma: 75)..rank=85..wins=7..losses=2..kos=5..subs=0..leagueTag='SHO',

    Fighter(name: "Yuta Hoshi", nickname: "El Estratega", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 63, grappling: 67, submissions: 65, takedownDefense: 65, power: 62, cardio: 68, chin: 69, discipline: 84, injuryProneness: 79, fightIq: 71, charisma: 66)..rank=87..wins=12..losses=5..kos=2..subs=4..leagueTag='SHO',

    Fighter(name: "Toma Kido", nickname: "El Fantasma", age: 27, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 65, submissions: 63, takedownDefense: 66, power: 64, cardio: 68, chin: 68, discipline: 80, injuryProneness: 78, fightIq: 68, charisma: 69)..rank=88..wins=9..losses=4..kos=3..subs=3..leagueTag='SHO',


    // --- Flyweight (125 lbs) (Basado en Jo Arai, Ryuya Fukuda, Hiroba) ---
    Fighter(name: "Sho Ara", nickname: "El Artista", age: 27, weightClass: "Flyweight (125 lbs)", striking: 69, grappling: 65, submissions: 60, takedownDefense: 67, power: 66, cardio: 71, chin: 68, discipline: 84, injuryProneness: 76, fightIq: 72, charisma: 80)..rank=75..wins=14..losses=3..kos=6..subs=2..leagueTag='SHO',

    Fighter(name: "Ryu Fuku", nickname: "El Dragón", age: 29, weightClass: "Flyweight (125 lbs)", striking: 67, grappling: 68, submissions: 64, takedownDefense: 68, power: 65, cardio: 70, chin: 69, discipline: 82, injuryProneness: 78, fightIq: 70, charisma: 76)..rank=76..wins=12..losses=4..kos=4..subs=3..leagueTag='SHO',

    Fighter(name: "Hiro Samura", nickname: "El Relámpago", age: 24, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 70, submissions: 68, takedownDefense: 66, power: 62, cardio: 73, chin: 67, discipline: 80, injuryProneness: 74, fightIq: 71, charisma: 78)..rank=78..wins=11..losses=1..kos=2..subs=6..leagueTag='SHO',

    Fighter(name: "Kenji Nishi", nickname: "El Asesino", age: 31, weightClass: "Flyweight (125 lbs)", striking: 70, grappling: 60, submissions: 55, takedownDefense: 65, power: 68, cardio: 69, chin: 68, discipline: 78, injuryProneness: 80, fightIq: 68, charisma: 74)..rank=79..wins=15..losses=6..kos=8..subs=1..leagueTag='SHO',

    Fighter(name: "Soma Ito", nickname: "La Sombra", age: 26, weightClass: "Flyweight (125 lbs)", striking: 64, grappling: 67, submissions: 66, takedownDefense: 64, power: 63, cardio: 71, chin: 66, discipline: 82, injuryProneness: 77, fightIq: 69, charisma: 70)..rank=81..wins=9..losses=2..kos=3..subs=4..leagueTag='SHO',

    Fighter(name: "Asahi Kawa", nickname: "El Muro", age: 33, weightClass: "Flyweight (125 lbs)", striking: 63, grappling: 69, submissions: 65, takedownDefense: 71, power: 61, cardio: 68, chin: 71, discipline: 86, injuryProneness: 81, fightIq: 70, charisma: 66)..rank=82..wins=16..losses=7..kos=2..subs=5..leagueTag='SHO',

    Fighter(name: "Yuta Endo", nickname: "El Loco", age: 25, weightClass: "Flyweight (125 lbs)", striking: 68, grappling: 62, submissions: 58, takedownDefense: 63, power: 66, cardio: 70, chin: 65, discipline: 76, injuryProneness: 75, fightIq: 66, charisma: 75)..rank=84..wins=8..losses=2..kos=5..subs=1..leagueTag='SHO',

    Fighter(name: "Kosei Taka", nickname: "El Zorro", age: 28, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 65, submissions: 62, takedownDefense: 66, power: 64, cardio: 69, chin: 67, discipline: 80, injuryProneness: 79, fightIq: 68, charisma: 68)..rank=85..wins=10..losses=4..kos=3..subs=3..leagueTag='SHO',

    Fighter(name: "Riki Mita", nickname: "El Búho", age: 30, weightClass: "Flyweight (125 lbs)", striking: 62, grappling: 66, submissions: 68, takedownDefense: 65, power: 60, cardio: 72, chin: 66, discipline: 84, injuryProneness: 78, fightIq: 71, charisma: 64)..rank=87..wins=11..losses=5..kos=1..subs=6..leagueTag='SHO',

    Fighter(name: "Hinata Sho", nickname: "El Tanque", age: 23, weightClass: "Flyweight (125 lbs)", striking: 66, grappling: 61, submissions: 56, takedownDefense: 64, power: 65, cardio: 68, chin: 68, discipline: 74, injuryProneness: 73, fightIq: 64, charisma: 72)..rank=88..wins=6..losses=1..kos=4..subs=0..leagueTag='SHO',


   // ========================================================================
    // 🟤 AFRICAN KNOCKOUT (AKO) - TIER REGIONAL AFRICANO
    // Rango 85-98 | Stats: 58-68 | El puente perfecto tras los novatos
    // (Nombres ficticios/parodiados libres de derechos)
    // ========================================================================

    // --- Heavyweight (265 lbs) ---
    Fighter(name: "Vandam M'Bolo", nickname: "El Rinoceronte", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 58, submissions: 50, takedownDefense: 62, power: 75, cardio: 58, chin: 72, discipline: 75, injuryProneness: 80, fightIq: 60, charisma: 72)..rank=85..wins=7..losses=2..kos=6..subs=0..leagueTag='AKO',

    Fighter(name: "Kobi Mensa", nickname: "El Elefante", age: 28, weightClass: "Heavyweight (265 lbs)", striking: 60, grappling: 62, submissions: 55, takedownDefense: 65, power: 68, cardio: 60, chin: 68, discipline: 70, injuryProneness: 82, fightIq: 58, charisma: 65)..rank=86..wins=8..losses=3..kos=5..subs=2..leagueTag='AKO',

    Fighter(name: "Baba Adeyemo", nickname: "God of War", age: 33, weightClass: "Heavyweight (265 lbs)", striking: 66, grappling: 55, submissions: 52, takedownDefense: 60, power: 72, cardio: 55, chin: 70, discipline: 65, injuryProneness: 85, fightIq: 62, charisma: 70)..rank=88..wins=10..losses=4..kos=8..subs=0..leagueTag='AKO',

    Fighter(name: "Ousman Dio", nickname: "El Faraón", age: 26, weightClass: "Heavyweight (265 lbs)", striking: 62, grappling: 60, submissions: 58, takedownDefense: 62, power: 65, cardio: 62, chin: 65, discipline: 72, injuryProneness: 78, fightIq: 60, charisma: 68)..rank=89..wins=6..losses=1..kos=4..subs=1..leagueTag='AKO',

    Fighter(name: "Tarik N'Diaye", nickname: "La Bestia", age: 29, weightClass: "Heavyweight (265 lbs)", striking: 65, grappling: 56, submissions: 50, takedownDefense: 58, power: 74, cardio: 56, chin: 69, discipline: 68, injuryProneness: 84, fightIq: 55, charisma: 75)..rank=91..wins=9..losses=5..kos=8..subs=0..leagueTag='AKO',

    Fighter(name: "Chidi Okoa", nickname: "Voodoo", age: 30, weightClass: "Heavyweight (265 lbs)", striking: 58, grappling: 65, submissions: 62, takedownDefense: 64, power: 62, cardio: 65, chin: 66, discipline: 75, injuryProneness: 80, fightIq: 64, charisma: 60)..rank=92..wins=11..losses=6..kos=3..subs=6..leagueTag='AKO',

    Fighter(name: "Maliki Dialo", nickname: "El Jefe", age: 34, weightClass: "Heavyweight (265 lbs)", striking: 63, grappling: 59, submissions: 54, takedownDefense: 61, power: 69, cardio: 59, chin: 71, discipline: 78, injuryProneness: 81, fightIq: 65, charisma: 67)..rank=93..wins=14..losses=7..kos=9..subs=1..leagueTag='AKO',

    Fighter(name: "Sam Ose", nickname: "Silverback", age: 25, weightClass: "Heavyweight (265 lbs)", striking: 67, grappling: 54, submissions: 48, takedownDefense: 59, power: 76, cardio: 54, chin: 67, discipline: 62, injuryProneness: 86, fightIq: 56, charisma: 78)..rank=94..wins=5..losses=0..kos=5..subs=0..leagueTag='AKO',

    Fighter(name: "Cheik Trao", nickname: "El Rey", age: 32, weightClass: "Heavyweight (265 lbs)", striking: 61, grappling: 63, submissions: 59, takedownDefense: 66, power: 66, cardio: 63, chin: 65, discipline: 74, injuryProneness: 79, fightIq: 61, charisma: 64)..rank=96..wins=12..losses=8..kos=4..subs=5..leagueTag='AKO',

    Fighter(name: "Amadu Fal", nickname: "El Titán", age: 27, weightClass: "Heavyweight (265 lbs)", striking: 64, grappling: 61, submissions: 56, takedownDefense: 63, power: 70, cardio: 61, chin: 70, discipline: 71, injuryProneness: 80, fightIq: 59, charisma: 71)..rank=98..wins=7..losses=3..kos=6..subs=1..leagueTag='AKO',


    // --- Light Heavyweight (205 lbs) ---
    Fighter(name: "Kwami Achamp", nickname: "La Pantera", age: 26, weightClass: "Light Heavyweight (205 lbs)", striking: 65, grappling: 58, submissions: 55, takedownDefense: 62, power: 68, cardio: 64, chin: 66, discipline: 72, injuryProneness: 80, fightIq: 61, charisma: 70)..rank=85..wins=8..losses=2..kos=5..subs=2..leagueTag='AKO',

    Fighter(name: "Didi Bambo", nickname: "El Cazador", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 62, grappling: 64, submissions: 60, takedownDefense: 65, power: 65, cardio: 62, chin: 68, discipline: 75, injuryProneness: 82, fightIq: 64, charisma: 68)..rank=87..wins=12..losses=4..kos=6..subs=4..leagueTag='AKO',

    Fighter(name: "Yusuf Keta", nickname: "El León", age: 28, weightClass: "Light Heavyweight (205 lbs)", striking: 66, grappling: 55, submissions: 50, takedownDefense: 60, power: 72, cardio: 60, chin: 69, discipline: 68, injuryProneness: 85, fightIq: 58, charisma: 75)..rank=88..wins=9..losses=3..kos=7..subs=0..leagueTag='AKO',

    Fighter(name: "Idris Sylo", nickname: "Trueno", age: 25, weightClass: "Light Heavyweight (205 lbs)", striking: 64, grappling: 60, submissions: 58, takedownDefense: 63, power: 67, cardio: 65, chin: 65, discipline: 70, injuryProneness: 78, fightIq: 60, charisma: 66)..rank=90..wins=6..losses=1..kos=4..subs=1..leagueTag='AKO',

    Fighter(name: "Habibi Tour", nickname: "El Tigre", age: 30, weightClass: "Light Heavyweight (205 lbs)", striking: 61, grappling: 65, submissions: 63, takedownDefense: 66, power: 64, cardio: 66, chin: 67, discipline: 76, injuryProneness: 80, fightIq: 65, charisma: 62)..rank=91..wins=11..losses=5..kos=3..subs=6..leagueTag='AKO',

    Fighter(name: "Kofi Asamo", nickname: "El Guerrero", age: 33, weightClass: "Light Heavyweight (205 lbs)", striking: 63, grappling: 61, submissions: 56, takedownDefense: 62, power: 66, cardio: 61, chin: 70, discipline: 78, injuryProneness: 81, fightIq: 66, charisma: 69)..rank=93..wins=15..losses=7..kos=8..subs=2..leagueTag='AKO',

    Fighter(name: "Mousa Cama", nickname: "El Mago", age: 24, weightClass: "Light Heavyweight (205 lbs)", striking: 67, grappling: 56, submissions: 52, takedownDefense: 61, power: 70, cardio: 58, chin: 66, discipline: 65, injuryProneness: 84, fightIq: 59, charisma: 73)..rank=94..wins=7..losses=1..kos=6..subs=0..leagueTag='AKO',

    Fighter(name: "Sani Diato", nickname: "El Lobo", age: 32, weightClass: "Light Heavyweight (205 lbs)", striking: 60, grappling: 66, submissions: 64, takedownDefense: 68, power: 62, cardio: 64, chin: 65, discipline: 74, injuryProneness: 79, fightIq: 63, charisma: 64)..rank=95..wins=10..losses=6..kos=2..subs=7..leagueTag='AKO',

    Fighter(name: "Ali Ciss", nickname: "El Carnicero", age: 27, weightClass: "Light Heavyweight (205 lbs)", striking: 65, grappling: 59, submissions: 54, takedownDefense: 64, power: 69, cardio: 63, chin: 68, discipline: 71, injuryProneness: 80, fightIq: 62, charisma: 71)..rank=97..wins=8..losses=3..kos=5..subs=1..leagueTag='AKO',

    Fighter(name: "Bakari Kono", nickname: "La Sombra", age: 29, weightClass: "Light Heavyweight (205 lbs)", striking: 62, grappling: 63, submissions: 59, takedownDefense: 65, power: 65, cardio: 65, chin: 66, discipline: 73, injuryProneness: 82, fightIq: 64, charisma: 67)..rank=98..wins=9..losses=4..kos=4..subs=3..leagueTag='AKO',


    // --- Middleweight (185 lbs) ---
    Fighter(name: "Ebrim Sar", nickname: "El Veneno", age: 27, weightClass: "Middleweight (185 lbs)", striking: 66, grappling: 57, submissions: 54, takedownDefense: 63, power: 68, cardio: 65, chin: 65, discipline: 72, injuryProneness: 80, fightIq: 61, charisma: 72)..rank=85..wins=9..losses=2..kos=6..subs=1..leagueTag='AKO',

    Fighter(name: "Sadi Sano", nickname: "El Huracán", age: 30, weightClass: "Middleweight (185 lbs)", striking: 63, grappling: 65, submissions: 61, takedownDefense: 66, power: 64, cardio: 63, chin: 67, discipline: 75, injuryProneness: 82, fightIq: 65, charisma: 68)..rank=86..wins=13..losses=4..kos=5..subs=5..leagueTag='AKO',

    Fighter(name: "Hakeem Zid", nickname: "El Fuego", age: 25, weightClass: "Middleweight (185 lbs)", striking: 68, grappling: 54, submissions: 50, takedownDefense: 61, power: 71, cardio: 60, chin: 68, discipline: 66, injuryProneness: 84, fightIq: 58, charisma: 76)..rank=88..wins=8..losses=1..kos=7..subs=0..leagueTag='AKO',

    Fighter(name: "Riad Mak", nickname: "El Látigo", age: 28, weightClass: "Middleweight (185 lbs)", striking: 65, grappling: 60, submissions: 57, takedownDefense: 64, power: 66, cardio: 66, chin: 64, discipline: 71, injuryProneness: 78, fightIq: 62, charisma: 70)..rank=89..wins=10..losses=3..kos=6..subs=2..leagueTag='AKO',

    Fighter(name: "Yasin Bado", nickname: "La Roca", age: 33, weightClass: "Middleweight (185 lbs)", striking: 61, grappling: 66, submissions: 62, takedownDefense: 68, power: 63, cardio: 64, chin: 70, discipline: 77, injuryProneness: 80, fightIq: 66, charisma: 65)..rank=91..wins=14..losses=6..kos=4..subs=6..leagueTag='AKO',

    Fighter(name: "Sofian Arab", nickname: "El Demonio", age: 26, weightClass: "Middleweight (185 lbs)", striking: 64, grappling: 62, submissions: 58, takedownDefense: 63, power: 67, cardio: 62, chin: 66, discipline: 73, injuryProneness: 81, fightIq: 60, charisma: 69)..rank=92..wins=7..losses=2..kos=4..subs=2..leagueTag='AKO',

    Fighter(name: "Kali Kanto", nickname: "El Halcón", age: 31, weightClass: "Middleweight (185 lbs)", striking: 67, grappling: 56, submissions: 51, takedownDefense: 62, power: 70, cardio: 59, chin: 67, discipline: 69, injuryProneness: 85, fightIq: 59, charisma: 74)..rank=93..wins=11..losses=5..kos=8..subs=1..leagueTag='AKO',

    Fighter(name: "Nabi Kab", nickname: "El Motor", age: 29, weightClass: "Middleweight (185 lbs)", striking: 60, grappling: 67, submissions: 65, takedownDefense: 67, power: 61, cardio: 68, chin: 65, discipline: 76, injuryProneness: 79, fightIq: 64, charisma: 63)..rank=95..wins=9..losses=4..kos=2..subs=6..leagueTag='AKO',

    Fighter(name: "Isma Bambo", nickname: "El Asesino", age: 24, weightClass: "Middleweight (185 lbs)", striking: 66, grappling: 58, submissions: 55, takedownDefense: 65, power: 69, cardio: 65, chin: 66, discipline: 70, injuryProneness: 80, fightIq: 61, charisma: 71)..rank=96..wins=6..losses=0..kos=5..subs=0..leagueTag='AKO',

    Fighter(name: "Franko Kass", nickname: "El Búfalo", age: 32, weightClass: "Middleweight (185 lbs)", striking: 62, grappling: 64, submissions: 60, takedownDefense: 66, power: 65, cardio: 64, chin: 69, discipline: 74, injuryProneness: 82, fightIq: 63, charisma: 67)..rank=98..wins=12..losses=7..kos=5..subs=4..leagueTag='AKO',


    // --- Welterweight (170 lbs) ---
    Fighter(name: "Temba Goribo", nickname: "La Respuesta", age: 33, weightClass: "Welterweight (170 lbs)", striking: 64, grappling: 66, submissions: 64, takedownDefense: 65, power: 62, cardio: 68, chin: 67, discipline: 78, injuryProneness: 80, fightIq: 67, charisma: 75)..rank=85..wins=12..losses=4..kos=3..subs=6..leagueTag='AKO',

    Fighter(name: "Femi Adeso", nickname: "El Leopardo", age: 27, weightClass: "Welterweight (170 lbs)", striking: 67, grappling: 55, submissions: 52, takedownDefense: 62, power: 68, cardio: 65, chin: 66, discipline: 72, injuryProneness: 82, fightIq: 62, charisma: 74)..rank=86..wins=9..losses=2..kos=6..subs=1..leagueTag='AKO',

    Fighter(name: "Drikus Meya", nickname: "El Rinoceronte", age: 30, weightClass: "Welterweight (170 lbs)", striking: 65, grappling: 64, submissions: 60, takedownDefense: 66, power: 66, cardio: 64, chin: 68, discipline: 75, injuryProneness: 80, fightIq: 65, charisma: 70)..rank=88..wins=11..losses=3..kos=5..subs=3..leagueTag='AKO',

    Fighter(name: "Abdul Razo", nickname: "El Caos", age: 25, weightClass: "Welterweight (170 lbs)", striking: 68, grappling: 53, submissions: 48, takedownDefense: 60, power: 70, cardio: 62, chin: 65, discipline: 68, injuryProneness: 84, fightIq: 59, charisma: 76)..rank=89..wins=8..losses=1..kos=7..subs=0..leagueTag='AKO',

    Fighter(name: "Siya Nomve", nickname: "El Rayo", age: 28, weightClass: "Welterweight (170 lbs)", striking: 63, grappling: 60, submissions: 58, takedownDefense: 64, power: 64, cardio: 67, chin: 64, discipline: 71, injuryProneness: 78, fightIq: 61, charisma: 69)..rank=90..wins=10..losses=4..kos=4..subs=3..leagueTag='AKO',

    Fighter(name: "Perci Tao", nickname: "El Depredador", age: 32, weightClass: "Welterweight (170 lbs)", striking: 61, grappling: 67, submissions: 65, takedownDefense: 68, power: 61, cardio: 65, chin: 69, discipline: 76, injuryProneness: 81, fightIq: 66, charisma: 66)..rank=92..wins=13..losses=5..kos=2..subs=7..leagueTag='AKO',

    Fighter(name: "Itu Khun", nickname: "El Gato", age: 26, weightClass: "Welterweight (170 lbs)", striking: 66, grappling: 58, submissions: 55, takedownDefense: 63, power: 67, cardio: 63, chin: 66, discipline: 70, injuryProneness: 83, fightIq: 60, charisma: 72)..rank=93..wins=7..losses=2..kos=5..subs=1..leagueTag='AKO',

    Fighter(name: "Sifiwe Tshaba", nickname: "El Mago", age: 31, weightClass: "Welterweight (170 lbs)", striking: 60, grappling: 65, submissions: 66, takedownDefense: 67, power: 60, cardio: 69, chin: 65, discipline: 77, injuryProneness: 79, fightIq: 65, charisma: 65)..rank=95..wins=10..losses=6..kos=1..subs=6..leagueTag='AKO',

    Fighter(name: "Teko Modi", nickname: "El Cohete", age: 24, weightClass: "Welterweight (170 lbs)", striking: 65, grappling: 59, submissions: 56, takedownDefense: 65, power: 66, cardio: 66, chin: 67, discipline: 73, injuryProneness: 80, fightIq: 63, charisma: 71)..rank=97..wins=6..losses=0..kos=4..subs=1..leagueTag='AKO',

    Fighter(name: "Renei Letso", nickname: "El General", age: 34, weightClass: "Welterweight (170 lbs)", striking: 62, grappling: 63, submissions: 61, takedownDefense: 66, power: 63, cardio: 64, chin: 70, discipline: 79, injuryProneness: 82, fightIq: 68, charisma: 68)..rank=98..wins=15..losses=8..kos=4..subs=5..leagueTag='AKO',


    // --- Lightweight (155 lbs) ---
    Fighter(name: "Zubari Abach", nickname: "El Corsario", age: 27, weightClass: "Lightweight (155 lbs)", striking: 66, grappling: 58, submissions: 54, takedownDefense: 64, power: 65, cardio: 67, chin: 66, discipline: 74, injuryProneness: 80, fightIq: 63, charisma: 73)..rank=85..wins=9..losses=2..kos=5..subs=2..leagueTag='AKO',

    Fighter(name: "Kamar Usmany", nickname: "La Pesadilla", age: 30, weightClass: "Lightweight (155 lbs)", striking: 63, grappling: 67, submissions: 62, takedownDefense: 68, power: 64, cardio: 66, chin: 68, discipline: 76, injuryProneness: 82, fightIq: 66, charisma: 69)..rank=86..wins=11..losses=3..kos=4..subs=4..leagueTag='AKO',

    Fighter(name: "Efi Ajago", nickname: "El Ágil", age: 25, weightClass: "Lightweight (155 lbs)", striking: 68, grappling: 54, submissions: 49, takedownDefense: 61, power: 69, cardio: 64, chin: 65, discipline: 69, injuryProneness: 84, fightIq: 60, charisma: 75)..rank=88..wins=8..losses=1..kos=6..subs=0..leagueTag='AKO',

    Fighter(name: "Abas Baro", nickname: "El Artista", age: 28, weightClass: "Lightweight (155 lbs)", striking: 65, grappling: 60, submissions: 57, takedownDefense: 65, power: 66, cardio: 68, chin: 64, discipline: 72, injuryProneness: 78, fightIq: 62, charisma: 71)..rank=89..wins=10..losses=4..kos=5..subs=2..leagueTag='AKO',

    Fighter(name: "Suliman Diab", nickname: "El Zorro", age: 33, weightClass: "Lightweight (155 lbs)", striking: 61, grappling: 66, submissions: 65, takedownDefense: 67, power: 62, cardio: 65, chin: 69, discipline: 77, injuryProneness: 81, fightIq: 67, charisma: 66)..rank=91..wins=14..losses=6..kos=2..subs=7..leagueTag='AKO',

    Fighter(name: "Mamadu Sako", nickname: "El Diamante", age: 26, weightClass: "Lightweight (155 lbs)", striking: 67, grappling: 56, submissions: 53, takedownDefense: 63, power: 68, cardio: 63, chin: 67, discipline: 71, injuryProneness: 83, fightIq: 61, charisma: 74)..rank=92..wins=7..losses=2..kos=5..subs=1..leagueTag='AKO',

    Fighter(name: "Buba Barry", nickname: "El Tornado", age: 31, weightClass: "Lightweight (155 lbs)", striking: 60, grappling: 68, submissions: 66, takedownDefense: 69, power: 60, cardio: 70, chin: 65, discipline: 78, injuryProneness: 79, fightIq: 65, charisma: 65)..rank=93..wins=12..losses=5..kos=1..subs=8..leagueTag='AKO',

    Fighter(name: "Modib Maig", nickname: "El Chacal", age: 24, weightClass: "Lightweight (155 lbs)", striking: 65, grappling: 59, submissions: 56, takedownDefense: 66, power: 67, cardio: 66, chin: 66, discipline: 73, injuryProneness: 80, fightIq: 64, charisma: 72)..rank=95..wins=6..losses=0..kos=4..subs=1..leagueTag='AKO',

    Fighter(name: "Seidu Keta", nickname: "El Ninja", age: 34, weightClass: "Lightweight (155 lbs)", striking: 62, grappling: 64, submissions: 61, takedownDefense: 66, power: 63, cardio: 65, chin: 71, discipline: 80, injuryProneness: 82, fightIq: 69, charisma: 68)..rank=96..wins=16..losses=8..kos=3..subs=6..leagueTag='AKO',

    Fighter(name: "Salif Dio", nickname: "El Escorpión", age: 29, weightClass: "Lightweight (155 lbs)", striking: 64, grappling: 62, submissions: 59, takedownDefense: 64, power: 65, cardio: 67, chin: 68, discipline: 75, injuryProneness: 80, fightIq: 63, charisma: 70)..rank=98..wins=9..losses=3..kos=4..subs=3..leagueTag='AKO',


    // --- Featherweight (145 lbs) ---
    Fighter(name: "Jabu Moko", nickname: "El Guepardo", age: 26, weightClass: "Featherweight (145 lbs)", striking: 67, grappling: 56, submissions: 53, takedownDefense: 63, power: 64, cardio: 68, chin: 65, discipline: 72, injuryProneness: 80, fightIq: 62, charisma: 74)..rank=85..wins=8..losses=2..kos=4..subs=1..leagueTag='AKO',

    Fighter(name: "Thula Sere", nickname: "El Águila", age: 30, weightClass: "Featherweight (145 lbs)", striking: 63, grappling: 65, submissions: 61, takedownDefense: 66, power: 62, cardio: 66, chin: 67, discipline: 75, injuryProneness: 82, fightIq: 66, charisma: 69)..rank=87..wins=11..losses=4..kos=3..subs=5..leagueTag='AKO',

    Fighter(name: "Kagi Dikga", nickname: "El Francotirador", age: 25, weightClass: "Featherweight (145 lbs)", striking: 68, grappling: 52, submissions: 48, takedownDefense: 60, power: 68, cardio: 65, chin: 64, discipline: 69, injuryProneness: 84, fightIq: 60, charisma: 76)..rank=88..wins=7..losses=1..kos=5..subs=0..leagueTag='AKO',

    Fighter(name: "Kamo Mokot", nickname: "El Lince", age: 28, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 59, submissions: 56, takedownDefense: 65, power: 65, cardio: 69, chin: 65, discipline: 73, injuryProneness: 78, fightIq: 64, charisma: 72)..rank=90..wins=9..losses=3..kos=4..subs=2..leagueTag='AKO',

    Fighter(name: "Lera Chaban", nickname: "El Avispón", age: 33, weightClass: "Featherweight (145 lbs)", striking: 61, grappling: 67, submissions: 65, takedownDefense: 68, power: 60, cardio: 67, chin: 69, discipline: 78, injuryProneness: 81, fightIq: 67, charisma: 66)..rank=91..wins=13..losses=6..kos=1..subs=8..leagueTag='AKO',

    Fighter(name: "Katle Mphel", nickname: "El Duende", age: 24, weightClass: "Featherweight (145 lbs)", striking: 66, grappling: 57, submissions: 54, takedownDefense: 64, power: 66, cardio: 64, chin: 66, discipline: 71, injuryProneness: 83, fightIq: 61, charisma: 75)..rank=93..wins=6..losses=0..kos=4..subs=1..leagueTag='AKO',

    Fighter(name: "Anel Ngcon", nickname: "El Espectro", age: 31, weightClass: "Featherweight (145 lbs)", striking: 60, grappling: 68, submissions: 66, takedownDefense: 69, power: 59, cardio: 71, chin: 66, discipline: 77, injuryProneness: 79, fightIq: 66, charisma: 65)..rank=94..wins=12..losses=5..kos=0..subs=7..leagueTag='AKO',

    Fighter(name: "Toke Rant", nickname: "El Cobra", age: 27, weightClass: "Featherweight (145 lbs)", striking: 65, grappling: 58, submissions: 55, takedownDefense: 66, power: 67, cardio: 68, chin: 67, discipline: 74, injuryProneness: 80, fightIq: 63, charisma: 71)..rank=96..wins=10..losses=3..kos=6..subs=1..leagueTag='AKO',

    Fighter(name: "Bonga Khuma", nickname: "El Gorila", age: 34, weightClass: "Featherweight (145 lbs)", striking: 62, grappling: 64, submissions: 60, takedownDefense: 67, power: 64, cardio: 66, chin: 71, discipline: 79, injuryProneness: 82, fightIq: 68, charisma: 68)..rank=97..wins=15..losses=7..kos=3..subs=5..leagueTag='AKO',

    Fighter(name: "Sibu Zumo", nickname: "El Silencioso", age: 29, weightClass: "Featherweight (145 lbs)", striking: 64, grappling: 61, submissions: 58, takedownDefense: 65, power: 63, cardio: 69, chin: 68, discipline: 75, injuryProneness: 80, fightIq: 64, charisma: 70)..rank=98..wins=8..losses=4..kos=2..subs=3..leagueTag='AKO',


    // --- Bantamweight (135 lbs) ---
    Fighter(name: "Tebo Moko", nickname: "El Rápido", age: 26, weightClass: "Bantamweight (135 lbs)", striking: 67, grappling: 55, submissions: 52, takedownDefense: 62, power: 63, cardio: 70, chin: 64, discipline: 73, injuryProneness: 79, fightIq: 62, charisma: 74)..rank=85..wins=8..losses=2..kos=3..subs=1..leagueTag='AKO',

    Fighter(name: "Thab Matla", nickname: "El Cazador", age: 30, weightClass: "Bantamweight (135 lbs)", striking: 62, grappling: 66, submissions: 62, takedownDefense: 67, power: 61, cardio: 68, chin: 66, discipline: 76, injuryProneness: 81, fightIq: 66, charisma: 68)..rank=86..wins=10..losses=4..kos=2..subs=5..leagueTag='AKO',

    Fighter(name: "Lebo Moko", nickname: "El Pitbull", age: 25, weightClass: "Bantamweight (135 lbs)", striking: 68, grappling: 53, submissions: 49, takedownDefense: 61, power: 67, cardio: 67, chin: 63, discipline: 70, injuryProneness: 83, fightIq: 60, charisma: 75)..rank=88..wins=7..losses=1..kos=4..subs=0..leagueTag='AKO',

    Fighter(name: "Mfo Makol", nickname: "El Niño", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 58, submissions: 55, takedownDefense: 66, power: 64, cardio: 71, chin: 65, discipline: 74, injuryProneness: 78, fightIq: 65, charisma: 72)..rank=89..wins=9..losses=3..kos=3..subs=2..leagueTag='AKO',

    Fighter(name: "Oup Manyis", nickname: "El Mago", age: 33, weightClass: "Bantamweight (135 lbs)", striking: 61, grappling: 68, submissions: 66, takedownDefense: 68, power: 59, cardio: 69, chin: 68, discipline: 78, injuryProneness: 82, fightIq: 68, charisma: 67)..rank=91..wins=12..losses=5..kos=1..subs=8..leagueTag='AKO',

    Fighter(name: "Hlomp Keka", nickname: "El Asesino", age: 24, weightClass: "Bantamweight (135 lbs)", striking: 66, grappling: 56, submissions: 53, takedownDefense: 64, power: 65, cardio: 66, chin: 65, discipline: 71, injuryProneness: 84, fightIq: 61, charisma: 76)..rank=93..wins=6..losses=0..kos=3..subs=1..leagueTag='AKO',

    Fighter(name: "Tsep Masile", nickname: "El Fantasma", age: 31, weightClass: "Bantamweight (135 lbs)", striking: 60, grappling: 69, submissions: 67, takedownDefense: 70, power: 58, cardio: 72, chin: 66, discipline: 77, injuryProneness: 80, fightIq: 67, charisma: 65)..rank=94..wins=11..losses=6..kos=0..subs=7..leagueTag='AKO',

    Fighter(name: "Dain Klat", nickname: "El Zorro", age: 27, weightClass: "Bantamweight (135 lbs)", striking: 65, grappling: 59, submissions: 56, takedownDefense: 67, power: 66, cardio: 70, chin: 67, discipline: 75, injuryProneness: 81, fightIq: 64, charisma: 71)..rank=95..wins=9..losses=2..kos=4..subs=2..leagueTag='AKO',

    Fighter(name: "Sibo Gax", nickname: "El León", age: 34, weightClass: "Bantamweight (135 lbs)", striking: 62, grappling: 65, submissions: 61, takedownDefense: 68, power: 63, cardio: 68, chin: 70, discipline: 80, injuryProneness: 83, fightIq: 69, charisma: 69)..rank=97..wins=14..losses=7..kos=2..subs=5..leagueTag='AKO',

    Fighter(name: "Mac Sibay", nickname: "El Martillo", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 64, grappling: 61, submissions: 58, takedownDefense: 65, power: 64, cardio: 71, chin: 68, discipline: 76, injuryProneness: 80, fightIq: 65, charisma: 70)..rank=98..wins=8..losses=3..kos=2..subs=3..leagueTag='AKO',


    // --- Flyweight (125 lbs) ---
    Fighter(name: "Papi Zoth", nickname: "La Hormiga", age: 25, weightClass: "Flyweight (125 lbs)", striking: 67, grappling: 54, submissions: 51, takedownDefense: 61, power: 62, cardio: 72, chin: 63, discipline: 72, injuryProneness: 79, fightIq: 61, charisma: 73)..rank=85..wins=7..losses=1..kos=2..subs=1..leagueTag='AKO',

    Fighter(name: "Tshep Moti", nickname: "El Mosquito", age: 29, weightClass: "Flyweight (125 lbs)", striking: 63, grappling: 66, submissions: 63, takedownDefense: 67, power: 60, cardio: 70, chin: 65, discipline: 75, injuryProneness: 80, fightIq: 66, charisma: 68)..rank=87..wins=10..losses=3..kos=1..subs=6..leagueTag='AKO',

    Fighter(name: "Jost Dlad", nickname: "El Avispón", age: 24, weightClass: "Flyweight (125 lbs)", striking: 68, grappling: 52, submissions: 48, takedownDefense: 60, power: 66, cardio: 69, chin: 62, discipline: 70, injuryProneness: 82, fightIq: 60, charisma: 75)..rank=88..wins=6..losses=0..kos=3..subs=0..leagueTag='AKO',

    Fighter(name: "Ben Mhlong", nickname: "La Pulga", age: 28, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 58, submissions: 56, takedownDefense: 65, power: 64, cardio: 73, chin: 64, discipline: 74, injuryProneness: 78, fightIq: 65, charisma: 71)..rank=90..wins=8..losses=2..kos=2..subs=2..leagueTag='AKO',

    Fighter(name: "Del Buckle", nickname: "El Veneno", age: 32, weightClass: "Flyweight (125 lbs)", striking: 61, grappling: 68, submissions: 66, takedownDefense: 69, power: 58, cardio: 71, chin: 67, discipline: 77, injuryProneness: 81, fightIq: 68, charisma: 66)..rank=92..wins=12..losses=5..kos=0..subs=8..leagueTag='AKO',

    Fighter(name: "Brad Carn", nickname: "El Rayo", age: 23, weightClass: "Flyweight (125 lbs)", striking: 66, grappling: 56, submissions: 53, takedownDefense: 63, power: 65, cardio: 68, chin: 64, discipline: 71, injuryProneness: 83, fightIq: 61, charisma: 74)..rank=93..wins=5..losses=1..kos=2..subs=1..leagueTag='AKO',

    Fighter(name: "Quin Fortun", nickname: "La Cobra", age: 31, weightClass: "Flyweight (125 lbs)", striking: 60, grappling: 69, submissions: 68, takedownDefense: 70, power: 57, cardio: 74, chin: 65, discipline: 78, injuryProneness: 79, fightIq: 67, charisma: 65)..rank=94..wins=11..losses=6..kos=0..subs=7..leagueTag='AKO',

    Fighter(name: "Siya Nkos", nickname: "El Gato", age: 27, weightClass: "Flyweight (125 lbs)", striking: 65, grappling: 59, submissions: 57, takedownDefense: 66, power: 65, cardio: 72, chin: 66, discipline: 76, injuryProneness: 80, fightIq: 64, charisma: 72)..rank=96..wins=9..losses=2..kos=3..subs=3..leagueTag='AKO',

    Fighter(name: "Row Fernand", nickname: "El Lince", age: 33, weightClass: "Flyweight (125 lbs)", striking: 62, grappling: 65, submissions: 62, takedownDefense: 68, power: 62, cardio: 70, chin: 69, discipline: 79, injuryProneness: 82, fightIq: 69, charisma: 69)..rank=97..wins=13..losses=7..kos=2..subs=5..leagueTag='AKO',

    Fighter(name: "Aron Moko", nickname: "El Ninja", age: 29, weightClass: "Flyweight (125 lbs)", striking: 64, grappling: 61, submissions: 59, takedownDefense: 64, power: 63, cardio: 73, chin: 67, discipline: 75, injuryProneness: 80, fightIq: 65, charisma: 70)..rank=98..wins=8..losses=3..kos=1..subs=3..leagueTag='AKO',

   
    // ========================================================================
    // ⚪ PROSPECTOS Y NOVATOS REGIONALES (NIVEL INICIAL)
    // Rango 99 | Stats: 50-58 | Ideales para las primeras 5 victorias
    // Nombres ficticios/parodiados libres de derechos
    // ========================================================================

    // --- Heavyweight (265 lbs) ---
    Fighter(name: "Dany Reka", nickname: "El Oso", age: 24, weightClass: "Heavyweight (265 lbs)", striking: 52, grappling: 55, submissions: 48, takedownDefense: 50, power: 58, cardio: 50, chin: 55, discipline: 70, injuryProneness: 80, fightIq: 50, charisma: 45)..rank=99..wins=1..losses=1..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Marcos Solis", nickname: "La Roca", age: 26, weightClass: "Heavyweight (265 lbs)", striking: 50, grappling: 52, submissions: 45, takedownDefense: 54, power: 56, cardio: 48, chin: 58, discipline: 65, injuryProneness: 85, fightIq: 48, charisma: 40)..rank=99..wins=0..losses=2..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Iban Galiano", nickname: "El Terrible", age: 23, weightClass: "Heavyweight (265 lbs)", striking: 55, grappling: 48, submissions: 40, takedownDefense: 50, power: 60, cardio: 45, chin: 52, discipline: 60, injuryProneness: 80, fightIq: 45, charisma: 50)..rank=99..wins=2..losses=0..kos=2..subs=0..leagueTag='AFL',

    Fighter(name: "Tonio Vilar", nickname: "El Martillo", age: 27, weightClass: "Heavyweight (265 lbs)", striking: 54, grappling: 50, submissions: 42, takedownDefense: 52, power: 55, cardio: 52, chin: 54, discipline: 68, injuryProneness: 82, fightIq: 50, charisma: 45)..rank=99..wins=1..losses=0..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Pablo Mazo", nickname: "El Tanque", age: 25, weightClass: "Heavyweight (265 lbs)", striking: 48, grappling: 56, submissions: 50, takedownDefense: 55, power: 52, cardio: 50, chin: 56, discipline: 72, injuryProneness: 75, fightIq: 52, charisma: 40)..rank=99..wins=0..losses=1..kos=0..subs=0..leagueTag='AFL',


    // --- Light Heavyweight (205 lbs) ---
    Fighter(name: "Adrian Box", nickname: "The Punisher", age: 24, weightClass: "Light Heavyweight (205 lbs)", striking: 55, grappling: 52, submissions: 48, takedownDefense: 50, power: 54, cardio: 55, chin: 55, discipline: 75, injuryProneness: 80, fightIq: 52, charisma: 50)..rank=99..wins=2..losses=1..kos=1..subs=1..leagueTag='AFL',

    Fighter(name: "Sergio Gils", nickname: "Iron", age: 25, weightClass: "Light Heavyweight (205 lbs)", striking: 53, grappling: 54, submissions: 45, takedownDefense: 52, power: 53, cardio: 54, chin: 53, discipline: 70, injuryProneness: 85, fightIq: 48, charisma: 45)..rank=99..wins=1..losses=2..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Roberto Ortes", nickname: "El Rayo", age: 22, weightClass: "Light Heavyweight (205 lbs)", striking: 56, grappling: 48, submissions: 42, takedownDefense: 48, power: 58, cardio: 52, chin: 50, discipline: 65, injuryProneness: 80, fightIq: 50, charisma: 55)..rank=99..wins=3..losses=0..kos=2..subs=0..leagueTag='AFL',

    Fighter(name: "Manuel Pontes", nickname: "El Verdugo", age: 28, weightClass: "Light Heavyweight (205 lbs)", striking: 52, grappling: 55, submissions: 52, takedownDefense: 54, power: 50, cardio: 50, chin: 52, discipline: 80, injuryProneness: 75, fightIq: 55, charisma: 40)..rank=99..wins=0..losses=0..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Oskar Ruiz", nickname: "The Blade", age: 23, weightClass: "Light Heavyweight (205 lbs)", striking: 54, grappling: 50, submissions: 45, takedownDefense: 52, power: 55, cardio: 56, chin: 54, discipline: 72, injuryProneness: 82, fightIq: 50, charisma: 48)..rank=99..wins=1..losses=1..kos=0..subs=1..leagueTag='AFL',


    // --- Middleweight (185 lbs) ---
    Fighter(name: "Ray Magano", nickname: "Escorpión", age: 25, weightClass: "Middleweight (185 lbs)", striking: 54, grappling: 52, submissions: 50, takedownDefense: 52, power: 52, cardio: 55, chin: 55, discipline: 75, injuryProneness: 80, fightIq: 54, charisma: 45)..rank=99..wins=1..losses=2..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Eneko Arias", nickname: "The Basque", age: 24, weightClass: "Middleweight (185 lbs)", striking: 50, grappling: 56, submissions: 54, takedownDefense: 55, power: 50, cardio: 54, chin: 52, discipline: 78, injuryProneness: 75, fightIq: 52, charisma: 40)..rank=99..wins=2..losses=0..kos=0..subs=2..leagueTag='AFL',

    Fighter(name: "Santiago Lope", nickname: "The Kid", age: 21, weightClass: "Middleweight (185 lbs)", striking: 56, grappling: 50, submissions: 45, takedownDefense: 48, power: 55, cardio: 58, chin: 50, discipline: 65, injuryProneness: 85, fightIq: 48, charisma: 60)..rank=99..wins=3..losses=1..kos=1..subs=1..leagueTag='AFL',

    Fighter(name: "Polo Fuentes", nickname: "Gladiador", age: 26, weightClass: "Middleweight (185 lbs)", striking: 52, grappling: 54, submissions: 48, takedownDefense: 52, power: 54, cardio: 52, chin: 54, discipline: 70, injuryProneness: 80, fightIq: 50, charisma: 45)..rank=99..wins=0..losses=1..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Hugo Marino", nickname: "Hammer", age: 27, weightClass: "Middleweight (185 lbs)", striking: 55, grappling: 48, submissions: 42, takedownDefense: 50, power: 58, cardio: 50, chin: 55, discipline: 68, injuryProneness: 82, fightIq: 45, charisma: 50)..rank=99..wins=1..losses=0..kos=1..subs=0..leagueTag='AFL',


    // --- Welterweight (170 lbs) ---
    Fighter(name: "Aritza Elorri", nickname: "Machine", age: 23, weightClass: "Welterweight (170 lbs)", striking: 52, grappling: 56, submissions: 52, takedownDefense: 55, power: 50, cardio: 58, chin: 54, discipline: 80, injuryProneness: 75, fightIq: 55, charisma: 45)..rank=99..wins=2..losses=0..kos=0..subs=2..leagueTag='AFL',

    Fighter(name: "Javier Garin", nickname: "Pitbull", age: 25, weightClass: "Welterweight (170 lbs)", striking: 56, grappling: 50, submissions: 45, takedownDefense: 52, power: 54, cardio: 54, chin: 56, discipline: 70, injuryProneness: 85, fightIq: 50, charisma: 50)..rank=99..wins=1..losses=1..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Nicolas Canto", nickname: "Flash", age: 22, weightClass: "Welterweight (170 lbs)", striking: 58, grappling: 48, submissions: 42, takedownDefense: 45, power: 52, cardio: 60, chin: 50, discipline: 65, injuryProneness: 80, fightIq: 52, charisma: 55)..rank=99..wins=3..losses=0..kos=2..subs=0..leagueTag='AFL',

    Fighter(name: "Raul Rios", nickname: "Guerrero", age: 28, weightClass: "Welterweight (170 lbs)", striking: 53, grappling: 54, submissions: 50, takedownDefense: 54, power: 53, cardio: 52, chin: 53, discipline: 75, injuryProneness: 82, fightIq: 54, charisma: 40)..rank=99..wins=0..losses=0..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Leon Cruzado", nickname: "Lion", age: 24, weightClass: "Welterweight (170 lbs)", striking: 55, grappling: 52, submissions: 48, takedownDefense: 50, power: 55, cardio: 55, chin: 55, discipline: 72, injuryProneness: 78, fightIq: 50, charisma: 50)..rank=99..wins=1..losses=1..kos=0..subs=0..leagueTag='AFL',


    // --- Lightweight (155 lbs) ---
    Fighter(name: "Iker Otero", nickname: "Spider", age: 22, weightClass: "Lightweight (155 lbs)", striking: 54, grappling: 52, submissions: 55, takedownDefense: 50, power: 48, cardio: 58, chin: 52, discipline: 82, injuryProneness: 75, fightIq: 55, charisma: 45)..rank=99..wins=2..losses=1..kos=0..subs=2..leagueTag='AFL',

    Fighter(name: "Daniel Varela", nickname: "Kid", age: 21, weightClass: "Lightweight (155 lbs)", striking: 56, grappling: 50, submissions: 48, takedownDefense: 52, power: 52, cardio: 60, chin: 50, discipline: 75, injuryProneness: 80, fightIq: 54, charisma: 60)..rank=99..wins=3..losses=0..kos=1..subs=1..leagueTag='AFL',

    Fighter(name: "Borja Cuesta", nickname: "Mago", age: 24, weightClass: "Lightweight (155 lbs)", striking: 52, grappling: 54, submissions: 52, takedownDefense: 54, power: 50, cardio: 56, chin: 54, discipline: 70, injuryProneness: 82, fightIq: 52, charisma: 48)..rank=99..wins=1..losses=1..kos=0..subs=1..leagueTag='AFL',

    Fighter(name: "Ruben Dias", nickname: "Wolf", age: 26, weightClass: "Lightweight (155 lbs)", striking: 55, grappling: 48, submissions: 45, takedownDefense: 50, power: 55, cardio: 52, chin: 55, discipline: 68, injuryProneness: 85, fightIq: 48, charisma: 45)..rank=99..wins=0..losses=2..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Santiago Matas", nickname: "Ghost", age: 23, weightClass: "Lightweight (155 lbs)", striking: 53, grappling: 52, submissions: 50, takedownDefense: 52, power: 53, cardio: 54, chin: 53, discipline: 72, injuryProneness: 80, fightIq: 50, charisma: 50)..rank=99..wins=1..losses=0..kos=0..subs=0..leagueTag='AFL',


    // --- Featherweight (145 lbs) ---
    Fighter(name: "Mikel Eguiluz", nickname: "Bird", age: 23, weightClass: "Featherweight (145 lbs)", striking: 55, grappling: 50, submissions: 48, takedownDefense: 52, power: 48, cardio: 60, chin: 50, discipline: 78, injuryProneness: 75, fightIq: 52, charisma: 45)..rank=99..wins=1..losses=0..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Kepa Soso", nickname: "Guanche", age: 24, weightClass: "Featherweight (145 lbs)", striking: 53, grappling: 54, submissions: 50, takedownDefense: 54, power: 50, cardio: 56, chin: 54, discipline: 75, injuryProneness: 82, fightIq: 54, charisma: 50)..rank=99..wins=2..losses=1..kos=0..subs=1..leagueTag='AFL',

    Fighter(name: "Gari Urbano", nickname: "Finisher", age: 22, weightClass: "Featherweight (145 lbs)", striking: 50, grappling: 52, submissions: 56, takedownDefense: 50, power: 52, cardio: 55, chin: 52, discipline: 70, injuryProneness: 80, fightIq: 55, charisma: 40)..rank=99..wins=1..losses=1..kos=0..subs=1..leagueTag='AFL',

    Fighter(name: "Unai Larran", nickname: "Hawk", age: 25, weightClass: "Featherweight (145 lbs)", striking: 56, grappling: 48, submissions: 42, takedownDefense: 48, power: 54, cardio: 58, chin: 50, discipline: 65, injuryProneness: 85, fightIq: 50, charisma: 55)..rank=99..wins=2..losses=0..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Rafael Estevez", nickname: "Bull", age: 27, weightClass: "Featherweight (145 lbs)", striking: 54, grappling: 52, submissions: 45, takedownDefense: 50, power: 55, cardio: 52, chin: 55, discipline: 72, injuryProneness: 78, fightIq: 48, charisma: 45)..rank=99..wins=0..losses=1..kos=0..subs=0..leagueTag='AFL',


    // --- Bantamweight (135 lbs) ---
    Fighter(name: "Lolo Soriano", nickname: "Flash", age: 21, weightClass: "Bantamweight (135 lbs)", striking: 58, grappling: 48, submissions: 45, takedownDefense: 45, power: 50, cardio: 62, chin: 50, discipline: 70, injuryProneness: 80, fightIq: 52, charisma: 60)..rank=99..wins=3..losses=0..kos=2..subs=0..leagueTag='AFL',

    Fighter(name: "Xavi Rius", nickname: "Monk", age: 23, weightClass: "Bantamweight (135 lbs)", striking: 50, grappling: 55, submissions: 52, takedownDefense: 56, power: 48, cardio: 58, chin: 54, discipline: 85, injuryProneness: 75, fightIq: 58, charisma: 40)..rank=99..wins=2..losses=1..kos=0..subs=2..leagueTag='AFL',

    Fighter(name: "Toni Bello", nickname: "Snake", age: 25, weightClass: "Bantamweight (135 lbs)", striking: 54, grappling: 52, submissions: 48, takedownDefense: 50, power: 52, cardio: 55, chin: 52, discipline: 72, injuryProneness: 82, fightIq: 50, charisma: 45)..rank=99..wins=1..losses=1..kos=0..subs=1..leagueTag='AFL',

    Fighter(name: "Alex Grao", nickname: "Rat", age: 22, weightClass: "Bantamweight (135 lbs)", striking: 56, grappling: 50, submissions: 45, takedownDefense: 52, power: 50, cardio: 58, chin: 50, discipline: 68, injuryProneness: 85, fightIq: 48, charisma: 50)..rank=99..wins=2..losses=2..kos=1..subs=0..leagueTag='AFL',

    Fighter(name: "Pere Mira", nickname: "Bullet", age: 24, weightClass: "Bantamweight (135 lbs)", striking: 55, grappling: 52, submissions: 50, takedownDefense: 54, power: 53, cardio: 54, chin: 53, discipline: 75, injuryProneness: 78, fightIq: 54, charisma: 45)..rank=99..wins=1..losses=0..kos=0..subs=0..leagueTag='AFL',


    // --- Flyweight (125 lbs) ---
    Fighter(name: "Jan Peque", nickname: "Ant", age: 20, weightClass: "Flyweight (125 lbs)", striking: 56, grappling: 52, submissions: 50, takedownDefense: 50, power: 45, cardio: 65, chin: 50, discipline: 75, injuryProneness: 80, fightIq: 52, charisma: 55)..rank=99..wins=2..losses=0..kos=0..subs=1..leagueTag='AFL',

    Fighter(name: "Oriol Sol", nickname: "Bee", age: 22, weightClass: "Flyweight (125 lbs)", striking: 54, grappling: 50, submissions: 52, takedownDefense: 54, power: 48, cardio: 60, chin: 52, discipline: 80, injuryProneness: 75, fightIq: 55, charisma: 45)..rank=99..wins=1..losses=1..kos=0..subs=1..leagueTag='AFL',

    Fighter(name: "Eric Gilo", nickname: "Wasp", age: 23, weightClass: "Flyweight (125 lbs)", striking: 52, grappling: 54, submissions: 55, takedownDefense: 52, power: 46, cardio: 58, chin: 54, discipline: 72, injuryProneness: 82, fightIq: 54, charisma: 40)..rank=99..wins=0..losses=2..kos=0..subs=0..leagueTag='AFL',

    Fighter(name: "Leon Nodal", nickname: "Fly", age: 21, weightClass: "Flyweight (125 lbs)", striking: 58, grappling: 48, submissions: 45, takedownDefense: 48, power: 50, cardio: 62, chin: 50, discipline: 65, injuryProneness: 85, fightIq: 50, charisma: 50)..rank=99..wins=3..losses=0..kos=2..subs=0..leagueTag='AFL',

    Fighter(name: "Marcos Pep", nickname: "Mosquito", age: 24, weightClass: "Flyweight (125 lbs)", striking: 55, grappling: 52, submissions: 48, takedownDefense: 50, power: 47, cardio: 55, chin: 53, discipline: 70, injuryProneness: 78, fightIq: 48, charisma: 45)..rank=99..wins=1..losses=1..kos=0..subs=1..leagueTag='AFL',

  ];
}