PARTIDA=campeon SEMILLA=6058 CUANTAS=1 ANOS=20 flutter test tool/sim/coherencia_test.dart 2>&1 | grep -A4 '!!' | cut -c1-700 | sed 's/^/SIM| /'
