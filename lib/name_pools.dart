// Nombres y apellidos por cultura para los peleadores que van apareciendo con
// los años. Traídos de Draft to Glory: las promesas nuevas tienen que sonar a
// su región y no repetirse nunca, porque el juego identifica a cada peleador
// por su nombre (ver generarNombre en world_sim.dart).
//
// Claves: es, en, it, fr, de, pt, br, nl, tr, pl, sl (eslavo), sc (escandinavo),
// ar (árabe y Cáucaso), jp, kr, cn.

const Map<String, List<String>> kExtraFirstNames = {
  'es': [
    'Álvaro', 'Sergio', 'Pablo', 'Carlos', 'Jorge', 'Víctor', 'Raúl', 'Óscar', 'Miguel', 'Ángel', 'Fran', 'David', 'Alberto', 'Ismael',
    'Gonzalo', 'Marcos', 'Aitor', 'Borja', 'Cristian', 'Ignacio', 'Joel', 'Jon', 'Lluís', 'Mario', 'Nacho', 'Pedro', 'Roberto', 'Samuel',
    'Tomás', 'Xavi', 'Yeray', 'Abel', 'Alejandro', 'Andrés', 'Aleix', 'Biel', 'Dídac', 'Edu', 'Fer', 'Guille', 'Isi', 'Jaime', 'Kevin',
    'Manu', 'Omar', 'Quique', 'Saúl', 'Teo', 'Rafa', 'Sito', 'Ander', 'Julen', 'Mikel', 'Gerard', 'Oriol', 'Pere', 'Joan', 'Jesús', 'Luis',
    'Fernando', 'Ricardo', 'Hugo', 'Sebas', 'Dario', 'Eloy', 'Fidel', 'Gabi', 'Iván', 'Lalo', 'Moi', 'Nando', 'Pepe', 'Sandro', 'Tino',
  ],
  'en': [
    'Daniel', 'Thomas', 'William', 'Samuel', 'Joseph', 'Matthew', 'Joshua', 'Andrew', 'Nathan', 'Adam', 'Scott', 'Craig', 'Danny', 'Lewis',
    'Reece', 'Jordan', 'Marcus', 'Tom', 'Sam', 'Max', 'Alfie', 'Archie', 'Freddie', 'Rhys', 'Owen', 'Declan', 'Morgan', 'Kyle', 'Brandon',
    'Callum', 'Cameron', 'Finley', 'Harvey', 'Isaac', 'Leon', 'Logan', 'Noah', 'Oscar', 'Reuben', 'Theo', 'Toby', 'Zak', 'Billy', 'Elliot',
    'Gareth', 'Ian', 'Kane', 'Mitchell', 'Nick', 'Paul', 'Rob', 'Stuart', 'Wes', 'Chris', 'Jake', 'Joe', 'Michael', 'Patrick', 'Ryan',
  ],
  'it': [
    'Giuseppe', 'Salvatore', 'Vincenzo', 'Pietro', 'Paolo', 'Mattia', 'Tommaso', 'Christian', 'Alberto', 'Claudio', 'Gianluca', 'Michele',
    'Enrico', 'Filippo', 'Giacomo', 'Edoardo', 'Samuele', 'Leonardo', 'Valerio', 'Cristian', 'Dario', 'Ettore', 'Fabrizio', 'Gaetano',
    'Ivan', 'Jacopo', 'Manuel', 'Nicola', 'Omar', 'Pasquale', 'Raffaele', 'Sandro', 'Tiziano', 'Umberto', 'Vittorio', 'Walter', 'Alex', 'Diego',
  ],
  'fr': [
    'Antoine', 'Nicolas', 'Julien', 'Thomas', 'Maxime', 'Alexandre', 'Kévin', 'Romain', 'Florian', 'Anthony', 'Clément', 'Dylan', 'Enzo',
    'Gaëtan', 'Hugo', 'Jérémy', 'Lucas', 'Mathieu', 'Nathan', 'Olivier', 'Paul', 'Quentin', 'Rémi', 'Sébastien', 'Théo', 'Valentin', 'Yoann',
    'Adrien', 'Baptiste', 'Corentin', 'Damien', 'Étienne', 'Fabien', 'Guillaume', 'Jordan', 'Loïc', 'Mickaël', 'Pierre', 'Samuel', 'Tanguy',
  ],
  'de': [
    'Lukas', 'Jonas', 'Felix', 'Leon', 'Maximilian', 'Tim', 'Jan', 'Niklas', 'Philipp', 'Tobias', 'Florian', 'Sebastian', 'Fabian', 'Julian',
    'Moritz', 'Kevin', 'Marvin', 'Dominik', 'Patrick', 'Stefan', 'Daniel', 'Christian', 'Marcel', 'Benedikt', 'Johannes', 'Lars', 'Nico',
    'Robin', 'Simon', 'Timo', 'Elias', 'Finn', 'Henrik', 'Jannik', 'Konstantin', 'Luca', 'Mats', 'Paul', 'Rafael', 'Sven',
  ],
  'pt': [
    'João', 'Pedro', 'Tiago', 'Rui', 'Nuno', 'André', 'Diogo', 'Miguel', 'Ricardo', 'Hugo', 'Bruno', 'Rafael', 'Gonçalo', 'Francisco', 'Vasco',
    'Daniel', 'David', 'Fábio', 'Gil', 'Henrique', 'Jorge', 'Luís', 'Marco', 'Nélson', 'Paulo', 'Renato', 'Sérgio', 'Telmo', 'Vítor', 'Xavier',
    'Afonso', 'Bernardo', 'Duarte', 'Eduardo', 'Filipe', 'Gustavo', 'Ivo', 'Leandro', 'Mário', 'Salvador',
  ],
  'br': [
    'Gabriel', 'Matheus', 'Guilherme', 'Rafael', 'Felipe', 'Leonardo', 'Gustavo', 'Vinícius', 'Thiago', 'Bruno', 'Caio', 'Diego', 'Eduardo',
    'Fernando', 'Igor', 'Júnior', 'Kauã', 'Lucas', 'Marcelo', 'Nathan', 'Otávio', 'Paulo', 'Renan', 'Samuel', 'Wesley', 'Yuri', 'Arthur', 'Breno',
    'Cauã', 'Davi', 'Everton', 'Fabrício', 'Gilberto', 'Henrique', 'Iago', 'João', 'Kaique', 'Luan', 'Murilo', 'Natan',
  ],
  'nl': [
    'Daan', 'Sem', 'Lars', 'Bram', 'Thijs', 'Ruben', 'Jesse', 'Niels', 'Tim', 'Joris', 'Koen', 'Luuk', 'Mees', 'Milan', 'Noah', 'Pim', 'Rick',
    'Stijn', 'Teun', 'Wouter', 'Bas', 'Casper', 'Dirk', 'Erik', 'Floris', 'Gijs', 'Hidde', 'Jelle', 'Kevin', 'Menno', 'Olivier', 'Sven',
  ],
  'tr': [
    'Mehmet', 'Mustafa', 'Ahmet', 'Ali', 'Hüseyin', 'Hasan', 'İbrahim', 'Yusuf', 'Murat', 'Ömer', 'Emre', 'Burak', 'Can', 'Cem', 'Deniz',
    'Efe', 'Furkan', 'Gökhan', 'Halil', 'İsmail', 'Kaan', 'Mert', 'Onur', 'Selçuk', 'Tolga', 'Umut', 'Volkan', 'Yasin', 'Zafer', 'Barış',
  ],
  'pl': [
    'Jakub', 'Mateusz', 'Kamil', 'Michał', 'Piotr', 'Paweł', 'Marcin', 'Łukasz', 'Bartosz', 'Krzysztof', 'Adam', 'Dawid', 'Filip', 'Grzegorz',
    'Jan', 'Karol', 'Maciej', 'Norbert', 'Oskar', 'Radosław', 'Sebastian', 'Tomasz', 'Wojciech', 'Szymon', 'Patryk', 'Damian', 'Rafał',
  ],
  'sl': [
    'Ivan', 'Nikola', 'Marko Atenas', 'Luka', 'Stefan', 'Milan', 'Dejan', 'Dusan', 'Goran', 'Petar', 'Aleksandar', 'Bogdan', 'Damir', 'Dmitri', 'Igor',
    'Jovan', 'Kirill', 'Lazar', 'Mihail', 'Nemanja', 'Oleg', 'Pavel', 'Roman', 'Sergei', 'Tomislav', 'Vladimir', 'Yuri', 'Zoran', 'Andrei',
    'Artem', 'Boris', 'Denis', 'Egor', 'Filip', 'Gleb', 'Ilya', 'Jakub', 'Maksim', 'Oleksandr', 'Viktor',
  ],
  'sc': [
    'Anders', 'Magnus', 'Mikkel', 'Emil', 'Oskar', 'Sander', 'Henrik', 'Jonas', 'Kasper', 'Lasse', 'Marcus', 'Nils', 'Rasmus', 'Simon', 'Tobias',
    'Viktor', 'Axel', 'Björn', 'Casper', 'Elias', 'Filip', 'Gustav', 'Isak', 'Joel', 'Linus', 'Mattias', 'Noel', 'Olof', 'Pelle', 'Sebastian',
  ],
  'ar': [
    'Mohammed', 'Ahmed', 'Abdullah', 'Omar', 'Khalid', 'Yousef', 'Hassan', 'Ali', 'Ibrahim', 'Saleh', 'Faisal', 'Nasser', 'Salem', 'Sultan', 'Turki',
    'Fahad', 'Hamad', 'Majed', 'Nawaf', 'Rashid', 'Saad', 'Tariq', 'Walid', 'Zaid', 'Adel', 'Bilal', 'Karim', 'Mahmoud', 'Samir', 'Youssef',
  ],
  'jp': [
    'Haruto', 'Yuto', 'Sota', 'Riku', 'Takumi', 'Kaito', 'Ren', 'Daiki', 'Shota', 'Kenta', 'Ryota', 'Yuki', 'Hiroki', 'Naoki', 'Takeru', 'Masato',
    'Koki', 'Taiga', 'Shun', 'Tomoya', 'Yusuke', 'Kazuki', 'Ryuji', 'Satoshi', 'Hayato', 'Ayumu', 'Genki', 'Itsuki', 'Minato', 'Toshiki',
  ],
  'kr': [
    'Min-jun', 'Seo-jun', 'Ji-hoon', 'Hyun-woo', 'Joon-ho', 'Sung-min', 'Dong-hyun', 'Tae-yang', 'Woo-jin', 'Jae-won', 'Seung-ho', 'Young-jae',
    'Ki-hyun', 'Chan-ho', 'Do-yoon', 'Eun-woo', 'Ha-joon', 'In-beom', 'Jin-su', 'Kyung-min', 'Myung-soo', 'Sang-hoon', 'Yong-hwa',
  ],
  'cn': [
    'Wei', 'Lei', 'Jun', 'Hao', 'Yang', 'Ming', 'Tao', 'Bo', 'Chen', 'Feng', 'Gang', 'Hui', 'Jian', 'Kai', 'Liang', 'Peng', 'Qiang', 'Rui',
    'Shuai', 'Wen', 'Xin', 'Yu', 'Zhen', 'Bin', 'Cheng', 'Dong', 'Fei', 'Guang', 'Long', 'Nan',
  ],
};

const Map<String, List<String>> kExtraLastNames = {
  'es': [
    'García', 'Martínez', 'López', 'Sánchez', 'Pérez', 'González', 'Rodríguez', 'Fernández', 'Gómez', 'Ruiz', 'Díaz', 'Hernández', 'Álvarez',
    'Jiménez', 'Moreno', 'Muñoz', 'Romero', 'Navarro', 'Torres', 'Domínguez', 'Gil', 'Vázquez', 'Serrano', 'Ramos', 'Blanco', 'Suárez', 'Ortega',
    'Delgado', 'Castillo', 'Iglesias', 'Medina', 'Garrido', 'Cortés', 'Santos', 'Guerrero', 'Lorenzo', 'Rubio', 'Giménez', 'Calvo', 'Soto',
    'Cano', 'Crespo', 'Pascual', 'Herrero', 'Méndez', 'Aguilar', 'Gallego', 'León', 'Vicente', 'Campos', 'Nieto', 'Flores', 'Esteban', 'Pastor',
    'Bravo', 'Santana', 'Reyes', 'Arias', 'Bermúdez', 'Carrasco', 'Diez', 'Fuentes', 'Hidalgo', 'Lara', 'Montero', 'Otero', 'Parra', 'Sosa',
  ],
  'en': [
    'Johnson', 'Brown', 'Davies', 'Robinson', 'Wright', 'Thompson', 'White', 'Hughes', 'Edwards', 'Hill', 'Moore', 'Clark', 'Harrison', 'Martin',
    'Jackson', 'Lee', 'Allen', 'Young', 'King', 'Scott', 'Adams', 'Mitchell', 'Carter', 'Phillips', 'Campbell', 'Parker', 'Collins', 'Stewart',
    'Morris', 'Murphy', 'Cook', 'Rogers', 'Morgan', 'Bell', 'Kelly', 'Cox', 'Ward', 'Richardson', 'Watson', 'Brooks', 'Wood', 'James', 'Bennett',
    'Gray', 'Mason', 'Hunt', 'Palmer', 'Hamilton', 'Graham', 'Ross', 'Marshall', 'Owen', 'Fisher', 'Webb', 'Holmes', 'Barnes', 'Dixon', 'Hayes',
  ],
  'it': [
    'Barbieri', 'Fontana', 'Santoro', 'Mariani', 'Rinaldi', 'Caruso', 'Ferrara', 'Galli', 'Martini', 'Leone', 'Longo', 'Gentile', 'Martinelli',
    'Vitale', 'Lombardo', 'Serra', 'Coppola', 'DeSantis', 'DAngelo', 'Marchetti', 'Parisi', 'Villa Azul', 'Conte', 'Ferraro', 'Ferri', 'Fabbri',
    'Bianco', 'Marini', 'Grasso', 'Valentini', 'Messina', 'Sala', 'DeAngelis', 'Gatti', 'Pellegrini', 'Palumbo', 'Sanna', 'Farina', 'Rizzi', 'Monti',
  ],
  'fr': [
    'Martin', 'Bernard', 'Dubois', 'Thomas', 'Robert', 'Richard', 'Petit', 'Durand', 'Leroy', 'Moreau', 'Simon', 'Laurent', 'Lefebvre', 'Michel',
    'Garcia', 'David', 'Bertrand', 'Roux', 'Vincent', 'Fournier', 'Morel', 'Girard', 'André', 'Lefèvre', 'Mercier', 'Dupont', 'Lambert', 'Bonnet',
    'François', 'Martinez', 'Legrand', 'Garnier', 'Faure', 'Rousseau', 'Blanc', 'Guerin', 'Muller', 'Henry', 'Roussel', 'Nicolas', 'Perrin', 'Morin',
  ],
  'de': [
    'Müller', 'Schmidt', 'Schneider', 'Fischer', 'Weber', 'Meyer', 'Wagner', 'Becker', 'Schulz', 'Hoffmann', 'Schäfer', 'Koch', 'Bauer', 'Richter',
    'Klein', 'Wolf', 'Schröder', 'Neumann', 'Schwarz', 'Zimmermann', 'Braun', 'Krüger', 'Hofmann', 'Hartmann', 'Lange', 'Schmitt', 'Werner', 'Krause',
    'Meier', 'Lehmann', 'Schmid', 'Schulze', 'Maier', 'Köhler', 'Herrmann', 'König', 'Walter', 'Mayer', 'Huber', 'Kaiser', 'Fuchs', 'Peters', 'Lang',
  ],
  'pt': [
    'Silva Celeste', 'Santos', 'Ferreira', 'Pereira', 'Oliveira', 'Costa', 'Rodrigues', 'Martins', 'Jesus', 'Sousa', 'Fernandes', 'Gonçalves', 'Gomes',
    'Lopes', 'Marques', 'Alves', 'Almeida', 'Ribeiro', 'Pinto', 'Carvalho', 'Teixeira', 'Moreira', 'Correia', 'Mendes', 'Nunes', 'Soares',
    'Vieira', 'Monteiro', 'Cardoso', 'Rocha', 'Raposo', 'Neves', 'Coelho', 'Cruz', 'Cunha', 'Pires', 'Ramos', 'Reis', 'Simões', 'Antunes',
  ],
  'br': [
    'Silva Celeste', 'Souza', 'Oliveira', 'Santos', 'Pereira', 'Lima', 'Carvalho', 'Ferreira', 'Rodrigues', 'Almeida', 'Costa', 'Gomes', 'Martins', 'Araújo',
    'Ribeiro', 'Rocha', 'Barbosa', 'Moreira', 'Nascimento', 'Cardoso', 'Teixeira', 'Cavalcante', 'Dias', 'Castro Azul', 'Campos', 'Freitas', 'Mendes',
    'Nunes', 'Pinto', 'Ramos', 'Barros', 'Lopes', 'Monteiro', 'Azevedo', 'Duarte', 'Farias', 'Machado', 'Medeiros', 'Moura', 'Siqueira',
  ],
  'nl': [
    'de Jong', 'Jansen', 'de Vries', 'van den Berg', 'van Dijk', 'Bakker', 'Janssen', 'Visser', 'Smit', 'Meijer', 'de Boer', 'Mulder', 'de Groot',
    'Bos', 'Vos', 'Peters', 'Hendriks', 'van Leeuwen', 'Dekker', 'Brouwer', 'de Wit', 'Dijkstra', 'Smits', 'de Graaf', 'van der Meer', 'Kok',
    'Jacobs', 'de Haan', 'Vermeulen', 'van den Heuvel', 'van der Veen', 'van den Broek', 'de Bruijn', 'de Bruin', 'van der Heijden', 'Schouten',
  ],
  'tr': [
    'Yılmaz', 'Kaya', 'Demir', 'Şahin', 'Çelik', 'Yıldız', 'Yıldırım', 'Öztürk', 'Aydın', 'Özdemir', 'Arslan', 'Doğan', 'Kılıç', 'Aslan', 'Çetin',
    'Kara', 'Koç', 'Kurt', 'Özkan', 'Şimşek', 'Polat', 'Korkmaz', 'Özer', 'Çakır', 'Erdoğan', 'Yavuz', 'Can', 'Acar', 'Şen', 'Aktaş', 'Güneş',
  ],
  'pl': [
    'Nowak', 'Kowalski', 'Wiśniewski', 'Wójcik', 'Kowalczyk', 'Kamiński', 'Lewandowski', 'Zieliński', 'Szymański', 'Woźniak', 'Dąbrowski', 'Kozłowski',
    'Jankowski', 'Mazur', 'Wojciechowski', 'Kwiatkowski', 'Krawczyk', 'Kaczmarek', 'Piotrowski', 'Grabowski', 'Zając', 'Pawłowski', 'Michalski',
    'Król', 'Wieczorek', 'Jabłoński', 'Wróbel', 'Nowakowski', 'Majewski', 'Olszewski', 'Stępień', 'Malinowski', 'Jaworski', 'Adamczyk', 'Dudek',
  ],
  'sl': [
    'Petrov', 'Ivanov', 'Kovač', 'Novak', 'Horvat', 'Marković', 'Jovanović', 'Nikolić', 'Popović', 'Petrović', 'Đorđević', 'Stojanović', 'Ilić',
    'Pavlović', 'Savić', 'Todorović', 'Kozlov', 'Sokolov', 'Volkov', 'Morozov', 'Lebedev', 'Smirnov', 'Popov', 'Kuznetsov', 'Fedorov', 'Orlov',
    'Bondarenko', 'Kovalenko', 'Shevchenko', 'Tkachenko', 'Kravchenko', 'Novotný', 'Svoboda', 'Dvořák', 'Černý', 'Procházka', 'Kučera', 'Veselý',
  ],
  'sc': [
    'Hansen', 'Nielsen', 'Jensen', 'Pedersen', 'Andersen', 'Christensen', 'Larsen', 'Sørensen', 'Rasmussen', 'Jørgensen', 'Petersen', 'Madsen',
    'Kristensen', 'Olsen', 'Thomsen', 'Johansson', 'Andersson', 'Karlsson', 'Nilsson', 'Eriksson', 'Larsson', 'Olsson', 'Persson', 'Svensson',
    'Gustafsson', 'Johnsen', 'Berg', 'Haugen', 'Dahl', 'Lund', 'Strand', 'Bakke', 'Moen', 'Halvorsen', 'Solberg', 'Iversen', 'Eide', 'Aas',
  ],
  'ar': [
    'Al-Harbi', 'Al-Ghamdi', 'Al-Qahtani', 'Al-Otaibi', 'Al-Dosari', 'Al-Shehri', 'Al-Zahrani', 'Al-Mutairi', 'Al-Subaie', 'Al-Anazi', 'Al-Shamrani',
    'Al-Amri', 'Al-Hamdan', 'Al-Maliki', 'Al-Rashid', 'Al-Jaber', 'Hassan', 'Ibrahim', 'Mahmoud', 'Mansour', 'Nasser', 'Saleh', 'Khalil', 'Farouk',
    'Haddad', 'Karam', 'Najjar', 'Sabri', 'Tahir', 'Younes', 'Zidan', 'Bakr', 'Darwish', 'Essam', 'Fawzy', 'Gamal', 'Helmy', 'Idris', 'Jaber',
  ],
  'jp': [
    'Sato', 'Suzuki', 'Takahashi', 'Tanaka', 'Watanabe', 'Ito', 'Yamamoto', 'Nakamura', 'Kobayashi', 'Kato', 'Yoshida', 'Yamada', 'Sasaki', 'Yamaguchi',
    'Matsumoto', 'Inoue', 'Kimura', 'Hayashi', 'Shimizu', 'Yamazaki', 'Mori', 'Abe', 'Ikeda', 'Hashimoto', 'Ishikawa', 'Ogawa', 'Fujita', 'Okada',
    'Goto', 'Hasegawa', 'Murakami', 'Kondo', 'Ishii', 'Saito', 'Sakamoto', 'Endo', 'Aoki', 'Fujii', 'Nishimura', 'Fukuda', 'Ota', 'Miura',
  ],
  'kr': [
    'Kim', 'Lee', 'Park', 'Choi', 'Jung', 'Kang', 'Cho', 'Yoon', 'Jang', 'Lim', 'Han', 'Oh', 'Seo', 'Shin', 'Kwon', 'Hwang', 'Ahn', 'Song', 'Yoo', 'Hong',
    'Jeon', 'Ko', 'Moon', 'Yang', 'Son', 'Bae', 'Baek', 'Heo', 'Nam', 'Sim', 'No', 'Ha', 'Gwak', 'Seong', 'Cha', 'Ju', 'Woo', 'Min', 'Yu', 'Na',
  ],
  'cn': [
    'Wang', 'Li', 'Zhang', 'Liu', 'Chen', 'Yang', 'Huang', 'Zhao', 'Wu', 'Zhou', 'Xu', 'Sun', 'Ma', 'Zhu', 'Hu', 'Guo', 'He', 'Lin', 'Gao', 'Luo',
    'Zheng', 'Liang', 'Xie', 'Tang', 'Han', 'Cao', 'Deng', 'Feng', 'Zeng', 'Peng', 'Xiao', 'Cai', 'Pan', 'Tian', 'Dong', 'Yuan', 'Yu', 'Jiang', 'Du',
  ],
};

