// La entrevista en la jaula, nada más ganar: el micrófono es tuyo un minuto.
// Puedes dar las gracias (lo que gusta a casi todos), pedir a un rival por su
// nombre (la promotora a veces escucha) o calentar al público (más tirón,
// pero el siguiente rival llega con ganas).
//
// Sin interfaz (test/tanda9_test.dart).

enum OpcionEntrevista { agradecer, pedirRival, provocar }

String nombreDeOpcion(OpcionEntrevista o, {String? rival}) => switch (o) {
      OpcionEntrevista.agradecer => 'Dar las gracias',
      OpcionEntrevista.pedirRival => rival == null ? 'Pedir un rival' : 'Pedir a $rival',
      OpcionEntrevista.provocar => 'Calentar al público',
    };

String detalleDeOpcion(OpcionEntrevista o) => switch (o) {
      OpcionEntrevista.agradecer => 'A tu equipo y a los tuyos. Gusta a todos; no levanta polvo.',
      OpcionEntrevista.pedirRival => 'Le nombras delante de todos. Si la promotora escucha, será tu próxima pelea.',
      OpcionEntrevista.provocar => 'Más tirón y más seguidores, pero el siguiente rival vendrá con ganas.',
    };

/// Probabilidad de que la promotora te dé al rival que pediste.
const int kProbRivalPedido = 60;

/// Lo que se mueve el tirón con cada respuesta.
int tironDeEntrevista(OpcionEntrevista o) => switch (o) {
      OpcionEntrevista.agradecer => 1,
      OpcionEntrevista.pedirRival => 3,
      OpcionEntrevista.provocar => 4,
    };

/// Lo que gana de forma el rival siguiente si le has calentado.
const double kRivalMotivado = 0.015;
