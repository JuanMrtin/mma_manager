part of '../home_screen.dart';

/// El índice del buscador del móvil (widgets/buscador_ui.dart): cada cosa del
/// juego, dónde está y el camino para llegar. **Algo nuevo que se pueda hacer,
/// con su línea aquí.**
extension _AppBuscar on _HomeScreenState {
  Widget _appBuscar(BuildContext ctx) {
    final m = widget.manager;
    final bool entrena = m.entrenando;
    final bool economia = m.modoDeEconomia != Modo.apagado;
    final bool aMedias = economia && m.conPatrimonio;
    final Set<String> apps = {for (final a in _appsDelMovil()) a.id};

    // Abre una app del móvil, en su pestaña.
    VoidCallback app(String id, [String? en, String? sub]) => () {
          _destinoEn = en;
          _destinoSub = sub;
          PhoneHubScreen.abrirApp(ctx, id);
        };
    // Guarda el móvil y hace [luego] en el juego.
    VoidCallback fuera(VoidCallback luego) => () {
          Navigator.of(ctx, rootNavigator: true).pop();
          luego();
        };
    VoidCallback pestana(int i) => fuera(() => _onItemTapped(i));
    VoidCallback desarrollo(_PaginaDesarrollo p) => fuera(() {
          _onItemTapped(1);
          _abrirDesarrollo(pagina: p);
        });

    VoidCallback carrera(String pagina) => fuera(() {
          _onItemTapped(1);
          _abrirCarrera(pagina: pagina);
        });

    Hallazgo h(String id, String titulo, String donde, String claves, IconData icono, VoidCallback abrir) =>
        (id: id, titulo: titulo, donde: donde, claves: claves, icono: icono, abrir: abrir);

    final List<Hallazgo> todo = [
      h('peleadores', 'Buscar y comparar peleadores', 'Ranking · Buscar peleador',
          'ficha, rival, récord, comparador, quién es', Icons.person_search, fuera(() {
            _onItemTapped(3);
            _abrirBuscarPeleador();
          })),
      h('saldo', 'Lo que tienes y lo que gastas', 'Móvil · Dinero · Resumen',
          'saldo, banco, cuentas, balance, ingresos, patrimonio, los más ricos', Icons.account_balance,
          app('dinero', 'resumen')),
      h('negocios', 'Invertir en negocios', 'Móvil · Dinero · Invertir', 'inversión, inversiones, rentabilidad',
          Icons.trending_up, app('dinero', 'invertir', 'negocios')),
      h('promotoras', 'Comprar parte de una promotora', 'Móvil · Dinero · Invertir',
          'socio, participación, acciones, inversión', Icons.pie_chart, app('dinero', 'invertir', 'promotoras')),
      if (aMedias)
        h('aMedias', 'Negocios a medias', 'Móvil · Dinero · Invertir', 'bar, piso, escuela, socio',
            Icons.handshake, app('dinero', 'invertir', 'aMedias')),
      h('academia', 'Academia y marca personal', 'Móvil · Dinero · Invertir',
          'clases, registrar marca, promotora propia, agencia', Icons.school, app('dinero', 'invertir', 'academia')),
      h('casa', 'Comprar casa o piso', 'Móvil · Dinero · Comprar',
          'vivienda, mansión, alquiler, sauna, jaula en casa, cámara hiperbárica, vender casa', Icons.home,
          app('dinero', 'comprar', 'casa')),
      if (aMedias)
        h('coche', 'Comprar o vender coche', 'Móvil · Dinero · Comprar', 'moto, furgoneta, vehículo',
            Icons.directions_car, app('dinero', 'comprar', 'coche')),
      h('familia', 'Familia, fundación y documental', 'Móvil · Dinero · Comprar',
          'donar, donación, casa de tus padres, hijos, viaje en pareja', Icons.volunteer_activism,
          app('dinero', 'comprar', 'gente')),
      if (economia) ...[
        h('deudas', 'Deudas y préstamos', 'Móvil · Dinero · Deudas y gastos', 'préstamo, adelanto, embargo, pagar',
            Icons.money_off, app('dinero', 'deudas', 'debes')),
        h('tren', 'Tren de vida y gastos', 'Móvil · Dinero · Deudas y gastos',
            'gasto, ahorrar, apretarse el cinturón, los papeles', Icons.restaurant_menu,
            app('dinero', 'deudas', 'vives')),
      ],
      if (apps.contains('marcas'))
        h('marcas', 'Patrocinios y marcas', 'Móvil · Marcas', 'sponsor, patrocinador, contrato de marca',
            Icons.workspace_premium, app('marcas')),
      if (!entrena) ...[
        h('esquina', 'Tu esquina', 'Móvil · Mi equipo · Esquina', 'entrenador, cutman, cortes, equipo técnico',
            Icons.groups, app('esquina', 'esquina')),
        h('personal', 'Contratar personal', 'Móvil · Mi equipo · Personal',
            'nutricionista, fisio, médico, psicólogo, preparador físico', Icons.medical_services,
            app('esquina', 'personal')),
      ],
      h('agente', 'Tu representante', 'Móvil · Mi equipo · Representante', 'agente, mánager, comisión',
          Icons.business_center, app('esquina', 'agente')),
      if (apps.contains('promotora'))
        h('contrato', 'Tu contrato con la promotora', 'Móvil · Promotora', 'bolsa, peleas que quedan, renovar',
            Icons.assignment, app('promotora')),
      h('clinica', 'Lesiones, médicos y tu cabeza', 'Móvil · Clínica',
          'operar, tratamiento, servicio médico, psicólogo, suspensión', Icons.local_hospital, app('clinica')),
      if (apps.contains('mi-vida'))
        h('vida', 'Pareja, hijos y tiempo libre', 'Móvil · Mi vida', 'novia, boda, familia, tardes, separarse',
            Icons.favorite, app('mi-vida')),
      if (apps.contains('mi-vida'))
        h('en-casa', 'Perro y vacaciones', 'Móvil · Mi vida', 'mascota, cachorro, playa, viaje, descansar',
            Icons.pets, app('mi-vida')),
      if (apps.contains('deportes'))
        h('deportes', 'Cambiar de deporte', 'Móvil · Deportes', 'boxeo, judo, jiu-jitsu, lucha, kickboxing',
            Icons.sports_martial_arts, app('deportes')),
      h('agenda', 'Fechas, plazos y objetivos', 'Móvil · Agenda', 'calendario, próxima pelea, pagos',
          Icons.event, app('agenda')),
      h('mensajes', 'Mensajes', 'Móvil · Mensajes', 'escribir, contestar, chat', Icons.chat_bubble, app('mensajes')),
      h('buzon', 'Avisos y buzón', 'Móvil · Buzón', 'correo, premios, novedades', Icons.inbox, app('buzon')),
      h('noticias', 'Noticias y redes', 'Móvil · Prensa', 'periodistas, reportajes, seguidores', Icons.newspaper,
          app('prensa')),
      if (apps.contains('redes'))
        h('redes', 'Tus redes y tus seguidores', 'Móvil · Redes', 'publicar, picar al rival, perfil', Icons.forum,
            app('redes')),
      if (apps.contains('tubo'))
        h('tubo', 'Vídeos', 'Móvil · Tubo', 'canales, análisis, rankings', Icons.play_circle_fill, app('tubo')),
      if (apps.contains('tubo'))
        h('mi-canal', 'Tu canal', 'Móvil · Tubo', 'subir vídeo, youtube, suscriptores, comentarios',
            Icons.account_circle_outlined, app('tubo')),
      if (!entrena && !widget.manager.isRetired && apps.contains('marcas'))
        h('estilo', 'Pantalón, salida, celebración y camiseta', 'Móvil · Marcas · Estilo',
            'música, canción, ropa, bandera, capucha, peinado, tatuajes, merchandising', Icons.checkroom, app('marcas', 'estilo')),
        h('imagen', 'Apariciones y redes', 'Móvil · Marcas · Imagen', 'firmas, fama, aficionados', Icons.people,
            app('marcas', 'imagen')),
      if (apps.contains('video'))
        h('video', 'Estudiar rivales', 'Móvil · Vídeo', 'vídeo, plan, preparar la pelea', Icons.ondemand_video,
            app('video')),
      if (apps.contains('tuGimnasio'))
        h('tuNegocio', 'Clases, pruebas y cursos', 'Móvil · Tu negocio', 'socios, chavales, gimnasio',
            Icons.store_mall_directory, app('tuGimnasio')),
      if (apps.contains('equipo'))
        h('tuEquipo', 'Quien trabaja contigo', 'Móvil · Equipo', 'entrenador, puntos, ayudantes', Icons.sports,
            app('equipo')),
      if (apps.contains('despacho'))
        h('despacho', 'Tu promotora', 'Móvil · Despacho', 'patrocinador principal, derechos, gala', Icons.stadium,
            app('despacho')),
      if (apps.contains('contactos'))
        h('contactos', 'Tu agencia', 'Móvil · Contactos', 'clientes, pujas, promotoras', Icons.contacts,
            app('contactos')),
      if (apps.contains('laMesa'))
        h('laMesa', 'Comentar en televisión', 'Móvil · La mesa', 'comentarista, tele', Icons.mic, app('laMesa')),
      if (apps.contains('cuentas'))
        h('cuentasNegocio', 'Cuentas de tus negocios', 'Móvil · Cuentas', 'ingresos, gastos, mes', Icons.receipt_long,
            app('cuentas')),
      h('logros', 'Logros', 'Móvil · Trofeos', 'retos, conseguido', Icons.emoji_events, app('logros', 'logros')),
      h('vitrina', 'Cinturones y portadas', 'Móvil · Trofeos · Vitrina', 'títulos, tu historia, película',
          Icons.workspace_premium, app('logros', 'vitrina')),
      h('cartas', 'Cartas', 'Móvil · Trofeos · Cartas', 'sobres, colección', Icons.style, app('logros', 'cartas')),
      h('archivo', 'Récords y estadísticas', 'Móvil · Trofeos · Récords',
          'números, archivo, marcas de cada promotora', Icons.inventory_2, app('logros', 'archivo')),
      h('guia', 'Cómo se juega', 'Móvil · Guía', 'ayuda, tutorial, reglas, glosario', Icons.menu_book, app('guia')),
      if (entrena) ...[
        h('establo', 'Tus peleadores', 'Pestaña Establo', 'fichar, ojear, pupilos', Icons.groups, pestana(1)),
        h('gimnasio', 'El gimnasio', 'Pestaña Gimnasio', 'sede, mudarte, normas', Icons.fitness_center, pestana(2)),
      ] else ...[
        h('entrenar', 'Entrenar y descansar', 'Pestaña Gimnasio', 'sparring, habilidades, campamento',
            Icons.fitness_center, pestana(2)),
        h('mudarte', 'Cambiar de gimnasio o mudarte', 'Pestaña Gimnasio', 'ciudad, país, base, dónde vives',
            Icons.home_work, pestana(2)),
        h('peso', 'Peso, dieta y estilo de vida', 'Peleador · Desarrollo · Cuerpo',
            'categoría, subir de peso, comida', Icons.monitor_weight, desarrollo(_PaginaDesarrollo.cuerpo)),
        h('cabeza', 'Cabeza, cicatrices y golpe de firma', 'Peleador · Desarrollo · Cuerpo',
            'confianza, dudas, lesiones, cara, rivales que te estudian', Icons.psychology,
            desarrollo(_PaginaDesarrollo.cuerpo)),
        h('atributos', 'Atributos y habilidades', 'Peleador · Desarrollo',
            'habilidades pasivas, puntos, media', Icons.bar_chart, desarrollo(_PaginaDesarrollo.atributos)),
        h('potencial', 'Techo y retirada', 'Peleador · Desarrollo · Potencial',
            'potencial, edad, declive', Icons.auto_awesome,
            desarrollo(_PaginaDesarrollo.potencial)),
        h('historial', 'Tu historial de peleas', 'Peleador · Tu carrera · Peleas', 'récord, ficha, estadísticas',
            Icons.history, carrera('peleas')),
        h('carteles', 'Tus carteles', 'Peleador · Tu carrera · Carteles', 'póster, pared, peleas, recuerdos, veladas',
            Icons.collections, carrera('carteles')),
        h('mapas', 'Tus mapas', 'Peleador · Tu carrera · Mapas', 'mundo, ciudades, dónde has peleado, golpes, cabeza, cuerpo, piernas',
            Icons.map, carrera('mapas')),
        if (_miDeporte == null)
          h('publico', 'Tu tirón con el público', 'Peleador · Tu carrera · Público', 'taquilla, notas, seguidores',
              Icons.groups_2, carrera('publico')),
        if (widget.manager.hitos.isNotEmpty)
          h('historia', 'Tu historia', 'Peleador · Tu carrera · Historia', 'momentos, línea del tiempo, logros',
              Icons.auto_stories, carrera('historia')),
        h('retirarte', 'Retirarte', 'Pestaña Peleador', 'colgar los guantes, última pelea, dejarlo',
            Icons.flag_outlined, pestana(1)),
      ],
      h('ranking', 'Ranking y campeones', 'Pestaña Ranking', 'clasificación, puesto, cinturón', Icons.leaderboard,
          pestana(3)),
      h('tienda', 'Tienda', 'Arriba, la bolsa', 'comprar, ventajas, segunda oportunidad', Icons.shopping_bag,
          fuera(_abrirTienda)),
      h('ajustes', 'Ajustes', 'Arriba, el engranaje', 'idioma, sonido, vibración, animaciones, guardar, salir',
          Icons.settings, fuera(_abrirAjustes)),
    ];
    return Buscador(todo: todo);
  }
}
