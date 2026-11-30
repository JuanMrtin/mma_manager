part of '../home_screen.dart';

/// Lo que rodea a las pestañas: la franja superior y la navegación.
extension _Marco on _HomeScreenState {
  /// Fecha, promotora y saldo. Ajustes y la guía viven ahora en el móvil.
  Widget _barraSuperior() {
    final m = widget.manager;
    final skin = AppTheme.skin;
    final liga = m.ligaDelJugador;

    return Container(
      height: 50,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(children: [
        // Entrenando eres el entrenador: la etiqueta dice tu rol y, si llevas
        // más de uno (promotora, agencia, la mesa), sirve para cambiar.
        if (m.entrenando)
          ChipDeRol(manager: m, actual: Rol.gimnasio, texto: 'Entrenador', alElegir: _irAlRol)
        else
        Transform(
          transform: Matrix4.skewX(-0.2),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            color: skin.primary,
            child: Transform(
              transform: Matrix4.skewX(0.2),
              alignment: Alignment.center,
              child: Tx(liga?.siglas ?? 'LIBRE',
                  style: AppTheme.display(size: 14, color: skin.onPrimary, spacing: 0.8)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Tx(m.currentDate,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12.5, color: AppColors.silver, weight: FontWeight.w500)),
        ),
        // Sin botón de anuncio: el dinero por anuncio sale en momentos concretos
        // (saldo bajo, rescate), no como un grifo. El jugador: "dos anuncios al
        // mes es demasiado; como salen está bien, de vez en cuando".
        Tx(fmtDinero(m.money),
            style: AppTheme.stat(size: 20, color: m.money < 0 ? AppColors.danger : AppColors.gold)),
      ]),
    );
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
    final skin = AppTheme.skin;

    Widget celda(int i, IconData icono, String texto, {bool punto = false}) {
      final bool activa = i == _selectedIndex;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _onItemTapped(i),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.quick),
            color: activa ? skin.primary : Colors.transparent,
            alignment: Alignment.center,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Stack(clipBehavior: Clip.none, children: [
                Icon(icono, size: 20, color: activa ? skin.onPrimary : AppColors.muted),
                if (punto && !activa)
                  Positioned(
                    right: -3,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                    ),
                  ),
              ]),
              const SizedBox(height: 4),
              Tx(texto.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: AppTheme.display(
                    size: 10.5,
                    spacing: 0.6,
                    weight: activa ? FontWeight.w700 : FontWeight.w500,
                    color: activa ? skin.onPrimary : AppColors.muted,
                  )),
            ]),
          ),
        ),
      );
    }

    final int pendientes = _pendientesMovil();
    final bool hayDecision = m.pendingEvent != null || m.currentOffer != null ||
        m.currentLeagueOffer != null || m.pendingAgentOffer != null ||
        m.pendingAgentRenewalOffer != null;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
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
                      width: 42,
                      height: 42,
                      decoration: ShapeDecoration(
                        color: AppColors.cardHigh,
                        shape: OctagonBorder(
                            cut: 12, side: BorderSide(color: skin.ink, width: 1.5)),
                      ),
                      child: Icon(Icons.smartphone, color: skin.ink, size: 22),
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
