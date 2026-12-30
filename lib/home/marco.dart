part of '../home_screen.dart';

/// Lo que rodea a las pestañas: la franja superior y la navegación.
extension _Marco on _HomeScreenState {
  /// Fecha, promotora, saldo y el engranaje de los ajustes, siempre a mano (la
  /// guía sigue en el móvil).
  Widget _barraSuperior() {
    final m = widget.manager;
    final skin = AppTheme.skin;
    // Con el selector de rol, la fecha va corta y en dos líneas ("4 abr" y el
    // año): a 360 no cabían a la vez "ENTRENADOR" y "Día 4, Mes 4 / 2026".
    final bool conSelector = m.entrenando || rolesDe(m).length > 1;

    return Container(
      height: 52,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: skin.primary.withValues(alpha: 0.55), width: 2)),
      ),
      // El selector y la fecha corta van juntos a la izquierda y el dinero a la
      // derecha: el selector se queda todo el sitio que sobra (un Spacer se
      // llevaba la mitad y dejaba "EN...").
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        if (conSelector)
          Flexible(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              // Entrenando eres el entrenador: la etiqueta dice tu rol y, si
              // llevas más de uno (promotora, agencia, la mesa), sirve para
              // cambiar. Peleando con un negocio abierto (volviste de la
              // retirada), la etiqueta de tu liga lleva a ellos.
              // El rótulo y la fecha se reparten el sitio: con poco (letra
              // grande, mucho dinero) ninguno deja al otro sin nada.
              Flexible(
                flex: 3,
                child: m.entrenando
                    ? ChipDeRol(manager: m, actual: Rol.gimnasio, texto: 'Entrenador', alElegir: _irAlRol)
                    : ChipDeRol(manager: m, actual: Rol.peleador, texto: _rotulo(m), alElegir: _irAlRol),
              ),
              const SizedBox(width: 10),
              Flexible(flex: 2, child: _fechaCorta(m)),
            ]),
          )
        else ...[
          // Con tope de ancho: con la letra grande del móvil se encoge en vez de
          // sacar los botones de la pantalla.
          _conTope(
            104,
            RotuloInclinado(
              child: Tx(_rotulo(m), style: AppTheme.display(size: 14, color: skin.onPrimary, spacing: 0.8)),
            ),
          ),
          const SizedBox(width: 10),
        ],
        if (!conSelector)
          // Con la letra grande del móvil, la fecha se encoge antes que perder
          // el mes y el año.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Tx(m.currentDate,
                  maxLines: 1,
                  style: AppTheme.body(size: 12.5, color: AppColors.silver, weight: FontWeight.w500)),
            ),
          ),
        const SizedBox(width: 6),
        // Sin botón de anuncio: el dinero por anuncio sale en momentos concretos
        // (saldo bajo, rescate), no como un grifo. El jugador: "dos anuncios al
        // mes es demasiado; como salen está bien, de vez en cuando".
        _conTope(
          112,
          Tx(fmtDinero(m.money),
              maxLines: 1, style: AppTheme.stat(size: 20, color: m.money < 0 ? AppColors.danger : AppColors.gold)),
        ),
        const SizedBox(width: 4),
        // La tienda y los ajustes, fuera del móvil y a mano en cualquier pestaña.
        TutorialAncla(
          AnclaTutorial.movilAjustes,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              key: const Key('tiendaArriba'),
              tooltip: traducir('Tienda'),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
              onPressed: _abrirTienda,
              icon: const Icon(Icons.shopping_bag, color: AppColors.gold, size: 21),
            ),
            IconButton(
              key: const Key('ajustesArriba'),
              tooltip: traducir('Ajustes'),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
              onPressed: _abrirAjustes,
              icon: const Icon(Icons.settings, color: AppColors.silver, size: 22),
            ),
          ]),
        ),
      ]),
    );
  }

  /// Como mucho [ancho]: lo que pase de ahí se dibuja más pequeño.
  Widget _conTope(double ancho, Widget hijo) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: ancho),
        child: FittedBox(fit: BoxFit.scaleDown, child: hijo),
      );

  /// Para quién peleas; viviendo de otro deporte, cuál.
  String _rotulo(Manager m) => _miDeporte == null ? m.ligaDelJugador?.siglas ?? 'LIBRE' : rotuloDeDeporte(_miDeporte!);

  /// "4 abr" y el año debajo, para la barra con el selector de rol.
  Widget _fechaCorta(Manager m) {
    const List<String> meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    final String dia = '${m.week * 2} ${traducir(meses[(m.month - 1).clamp(0, 11)])}';
    return Semantics(
      label: traducir(m.currentDate),
      child: ExcludeSemantics(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(dia,
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: AppTheme.body(size: 12.5, color: AppColors.silver, weight: FontWeight.w600, height: 1.1)),
          Tx('${m.year}',
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: AppTheme.body(size: 10.5, color: AppColors.muted, height: 1.1)),
        ]),
      ),
    );
  }

  /// Los ajustes, desde la barra de arriba de cualquier pestaña.
  void _abrirAjustes() {
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => SettingsScreen(
                partida: widget.manager,
                alCambiarIdioma: () => _recarga(() {}),
                alRepetirTutorial: _repetirTutorial,
                alSalirAlMenu: _autoSave)))
        .then((_) {
      _recarga(() {});
      guardarAlAcabarDeCerrar(_autoSave);
    });
  }

  /// La tienda, desde la barra de arriba de cualquier pestaña.
  void _abrirTienda() {
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => TiendaScreen(manager: widget.manager, alUsar: () => _recarga(() {}))))
        .then((_) {
      _recarga(() {});
      guardarAlAcabarDeCerrar(_autoSave);
    });
  }

  /// Del gimnasio a otro de tus oficios: la promotora, la agencia o la mesa.
  void _irAlRol(Rol r) {
    if (r == Rol.gimnasio || r == Rol.peleador) return;
    Navigator.of(context)
        .push(MaterialPageRoute(
            builder: (_) => DespuesScreen(manager: widget.manager, desdeElGimnasio: true, rolInicial: r)))
        .then((_) => _recarga(() {}));
  }

  /// Navegación de retransmisión: bloques planos, la pestaña activa rellena del
  /// color de la promotora y el móvil en el centro.
  Widget _barraNavegacion() {
    final m = widget.manager;

    Widget celda(int i, IconData icono, String texto, {bool punto = false}) => Expanded(
          child: CeldaNav(
              icono: icono, texto: texto, activa: i == _selectedIndex, punto: punto, onTap: () => _onItemTapped(i)),
        );

    final int pendientes = _pendientesMovil();
    final bool hayDecision = m.pendingEvent != null || m.currentOffer != null ||
        m.currentLeagueOffer != null || m.elEquipoTeEspera || m.pendingAgentOffer != null ||
        m.pendingAgentRenewalOffer != null ||
        (_miDeporte != null && m.scheduledFight == null &&
            m.losDeportes.abiertas.any((s) => s.propuesta != null || s.estado == EstadoDeSolicitud.prueba));

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(children: [
            celda(0, Icons.sports_mma, 'Inicio', punto: hayDecision),
            m.entrenando ? celda(1, Icons.groups, 'Establo') : celda(1, Icons.person, 'Peleador'),
            // El móvil se saca del bolsillo: no es una pestaña más.
            Expanded(
              child: Pressable(
                key: const Key('botonMovil'),
                sonido: Sfx.whoosh,
                onTap: () => _abrirMovil(),
                child: Center(
                  child: TutorialAncla(AnclaTutorial.movil, child: Stack(clipBehavior: Clip.none, children: [
                    Container(
                      width: 52,
                      height: 52,
                      padding: const EdgeInsets.all(3.5),
                      // La jaula de oro del emblema: es el centro de todo.
                      decoration: const ShapeDecoration(
                          gradient: Marca.metal,
                          shape: OctagonBorder(cut: 15, side: BorderSide(color: Marca.tinta, width: 2))),
                      child: DecoratedBox(
                        decoration: const ShapeDecoration(color: Marca.tinta, shape: OctagonBorder(cut: 13)),
                        child: const Center(child: Icon(Icons.smartphone, color: AppColors.gold, size: 25)),
                      ),
                    ),
                    if (pendientes > 0)
                      Positioned(
                        top: -5,
                        right: -6,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: AppColors.surface, width: 1.5),
                          ),
                          child: Tx(pendientes > 9 ? '9+' : '$pendientes',
                              style: AppTheme.stat(size: 10, color: Colors.white)),
                        ),
                      ),
                  ])),
                ),
              ),
            ),
            celda(2, Icons.fitness_center, 'Gimnasio'),
            celda(3, Icons.leaderboard, 'Ranking'),
          ]),
        ),
      ),
    );
  }
}
