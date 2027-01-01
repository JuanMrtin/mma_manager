PELEAS=1500 flutter test tool/sim/ordenes_sim_test.dart 2>&1 | grep "ORD|\|Error\|error" | sed 's/^/SIM| /'
flutter analyze lib tool test 2>&1 | grep -v "zz_" | tail -15
flutter test test/plan_en_la_jaula_test.dart test/gameplan_test.dart test/suelo_quien_manda_test.dart test/vestuario_test.dart test/traduccion_test.dart test/esquina_test.dart test/boxeo_test.dart test/deportes_2d_test.dart 2>&1 | tail -40
