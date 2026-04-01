import 'fighter.dart';

// Categorías de peso oficiales
const List<String> weightClasses = [
  "Flyweight (125 lbs)", 
  "Bantamweight (135 lbs)", 
  "Featherweight (145 lbs)",
  "Lightweight (155 lbs)", 
  "Welterweight (170 lbs)", 
  "Middleweight (185 lbs)",
  "Light Heavyweight (205 lbs)", 
  "Heavyweight (265 lbs)"
];

// Generador de la base de datos de peleadores NPC
List<Fighter> generateDatabase() {
  return [
    // --- HEAVYWEIGHT ---
    Fighter(name: "John Jones", nickname: "Bones", age: 36, weightClass: "Heavyweight (265 lbs)", striking: 92, grappling: 98, submissions: 95, takedownDefense: 98, power: 85, cardio: 90, chin: 95, discipline: 70, injuryProneness: 85, fightIq: 100, charisma: 95)..wins = 27..losses = 1..kos = 10..subs = 7,
    Fighter(name: "Francis Nganou", nickname: "El Depredador", age: 37, weightClass: "Heavyweight (265 lbs)", striking: 98, grappling: 75, submissions: 60, takedownDefense: 85, power: 100, cardio: 80, chin: 98, discipline: 90, injuryProneness: 90, fightIq: 85, charisma: 90)..wins = 17..losses = 3..kos = 12..subs = 4,
    Fighter(name: "Tom Aspinal", nickname: "El Tejón", age: 31, weightClass: "Heavyweight (265 lbs)", striking: 90, grappling: 92, submissions: 88, takedownDefense: 85, power: 90, cardio: 90, chin: 90, discipline: 95, injuryProneness: 80, fightIq: 95, charisma: 85)..wins = 14..losses = 3..kos = 10..subs = 4,

    // --- LIGHT HEAVYWEIGHT ---
    Fighter(name: "Alex Ferreira", nickname: "Cara de Piedra", age: 36, weightClass: "Light Heavyweight (205 lbs)", striking: 99, grappling: 65, submissions: 50, takedownDefense: 85, power: 100, cardio: 90, chin: 90, discipline: 95, injuryProneness: 90, fightIq: 95, charisma: 95)..wins = 10..losses = 2..kos = 8..subs = 0,
    Fighter(name: "Jiri Prochaz", nickname: "El Samurai", age: 31, weightClass: "Light Heavyweight (205 lbs)", striking: 95, grappling: 70, submissions: 75, takedownDefense: 75, power: 92, cardio: 95, chin: 90, discipline: 90, injuryProneness: 85, fightIq: 80, charisma: 90)..wins = 30..losses = 4..kos = 26..subs = 3,

    // --- MIDDLEWEIGHT ---
    Fighter(name: "Isra Adesanya", nickname: "El Estilista", age: 34, weightClass: "Middleweight (185 lbs)", striking: 98, grappling: 65, submissions: 55, takedownDefense: 90, power: 85, cardio: 95, chin: 88, discipline: 95, injuryProneness: 90, fightIq: 95, charisma: 95)..wins = 24..losses = 3..kos = 16..subs = 0,
    Fighter(name: "Khamzat Chima", nickname: "El Lobo", age: 30, weightClass: "Middleweight (185 lbs)", striking: 85, grappling: 98, submissions: 90, takedownDefense: 95, power: 88, cardio: 85, chin: 92, discipline: 85, injuryProneness: 80, fightIq: 88, charisma: 90)..wins = 13..losses = 0..kos = 6..subs = 5,
    Fighter(name: "Enoc Solves", nickname: "El Conquistador", age: 34, weightClass: "Middleweight (185 lbs)", striking: 80, grappling: 85, submissions: 82, takedownDefense: 80, power: 75, cardio: 85, chin: 85, discipline: 90, injuryProneness: 80, fightIq: 85, charisma: 80)..wins = 28..losses = 12..kos = 10..subs = 12, // WOW/Regionales

    // --- WELTERWEIGHT ---
    Fighter(name: "Leon Edward", nickname: "Rocky", age: 32, weightClass: "Welterweight (170 lbs)", striking: 95, grappling: 85, submissions: 75, takedownDefense: 90, power: 80, cardio: 95, chin: 90, discipline: 95, injuryProneness: 90, fightIq: 98, charisma: 80)..wins = 22..losses = 3..kos = 7..subs = 3,
    Fighter(name: "Cedric Doumb", nickname: "The Best", age: 31, weightClass: "Welterweight (170 lbs)", striking: 96, grappling: 60, submissions: 50, takedownDefense: 70, power: 95, cardio: 85, chin: 90, discipline: 90, injuryProneness: 90, fightIq: 88, charisma: 95)..wins = 5..losses = 1..kos = 5..subs = 0, // PFL
    
    // --- LIGHTWEIGHT ---
    Fighter(name: "Islam Makhaev", nickname: "El Águila", age: 32, weightClass: "Lightweight (155 lbs)", striking: 90, grappling: 99, submissions: 95, takedownDefense: 95, power: 82, cardio: 98, chin: 92, discipline: 98, injuryProneness: 85, fightIq: 95, charisma: 85)..wins = 25..losses = 1..kos = 5..subs = 11,
    Fighter(name: "Connor MacGregor", nickname: "The Notorious", age: 35, weightClass: "Lightweight (155 lbs)", striking: 95, grappling: 65, submissions: 60, takedownDefense: 75, power: 95, cardio: 75, chin: 82, discipline: 60, injuryProneness: 75, fightIq: 85, charisma: 100)..wins = 22..losses = 6..kos = 19..subs = 1,
    Fighter(name: "Alejandro Mostazo", nickname: "El Bicho", age: 26, weightClass: "Lightweight (155 lbs)", striking: 85, grappling: 70, submissions: 65, takedownDefense: 75, power: 85, cardio: 85, chin: 85, discipline: 85, injuryProneness: 85, fightIq: 80, charisma: 80)..wins = 5..losses = 2..kos = 3..subs = 1, // Prospecto AFL/WOW

    // --- FEATHERWEIGHT ---
    Fighter(name: "Elia Topurio", nickname: "El Matador", age: 27, weightClass: "Featherweight (145 lbs)", striking: 96, grappling: 88, submissions: 90, takedownDefense: 92, power: 98, cardio: 90, chin: 95, discipline: 95, injuryProneness: 85, fightIq: 95, charisma: 95)..wins = 15..losses = 0..kos = 5..subs = 8,
    Fighter(name: "Alex Volkan", nickname: "El Grande", age: 35, weightClass: "Featherweight (145 lbs)", striking: 92, grappling: 85, submissions: 75, takedownDefense: 90, power: 80, cardio: 99, chin: 85, discipline: 98, injuryProneness: 80, fightIq: 98, charisma: 85)..wins = 26..losses = 4..kos = 13..subs = 3,

    // --- BANTAMWEIGHT ---
    Fighter(name: "Sean O'Mal", nickname: "Sugar", age: 29, weightClass: "Bantamweight (135 lbs)", striking: 96, grappling: 65, submissions: 60, takedownDefense: 80, power: 92, cardio: 90, chin: 88, discipline: 90, injuryProneness: 85, fightIq: 92, charisma: 98)..wins = 18..losses = 1..kos = 12..subs = 1,
    Fighter(name: "Héctor Sosa", nickname: "El Guanche", age: 28, weightClass: "Bantamweight (135 lbs)", striking: 88, grappling: 80, submissions: 75, takedownDefense: 85, power: 82, cardio: 90, chin: 90, discipline: 90, injuryProneness: 85, fightIq: 85, charisma: 90)..wins = 8..losses = 1..kos = 4..subs = 2, // WOW Estrella

    // --- FLYWEIGHT ---
    Fighter(name: "Alex Pantoja", nickname: "El Caníbal", age: 34, weightClass: "Flyweight (125 lbs)", striking: 85, grappling: 95, submissions: 90, takedownDefense: 85, power: 80, cardio: 90, chin: 92, discipline: 90, injuryProneness: 80, fightIq: 88, charisma: 80)..wins = 27..losses = 5..kos = 8..subs = 10,
  ];
}