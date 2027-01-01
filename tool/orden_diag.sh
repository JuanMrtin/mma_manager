PARTIDA=campeon SEMILLA=7064 CUANTAS=1 ANOS=20 flutter test tool/sim/coherencia_test.dart 2>&1 | grep 'ESPERA\|== \|🎉\|❌\|rror' | cut -c1-600 | sed 's/^/SIM| /'
