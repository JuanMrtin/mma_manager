part of '../home_screen.dart';

/// La pestaña Gimnasio cuando entrenas. Aviso del jugador: "la pantalla de
/// gimnasio que me sale un peleador solo, eso quítalo todo si ya se puede
/// entrenar desde la principal; todo lo que no sea solo de entrenador quítalo
/// de ese modo". Qué entrena cada uno se pone en Inicio («Esta semana») y el
/// peso de cada pupilo va en su ficha. Aquí solo lo que es tuyo y cuenta para
/// todo el establo: dónde entrenáis, el vestuario, el cuerpo técnico, las
/// normas, los cinturones de la pared y la ciudad.
extension _GimnasioDelEntrenador on _HomeScreenState {
  Widget _tabGimnasioDelEntrenador() {
    final m = widget.manager;
    final String sitio = m.playerGym?.name ?? m.currentGym?.name ?? '';
    return PistaDeMas(
      child: ListView(
        key: const Key('gimnasioDelEntrenador'),
        controller: _desliza[2],
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
        cacheExtent: Tutorial.instancia.activo ? 6000 : null,
        children: [
          CabeceraConFoto('Tu gimnasio', foto: Escena.entreno, clave: 0, subtitulo: '$sitio · ${m.base.ciudad}'),
          _resumenDelGimnasio(),
          if (m.puedesDarSesionExtra)
            BotonDeAnuncio(
              key: const Key('sesionExtra'),
              titulo: 'Sesión extra',
              descripcion: 'Te quedas con tu pupilo principal después de cerrar: sube un punto en algo de lo que '
                  'entrena. Una vez al mes.',
              premio: '+1 en una habilidad',
              alCobrar: () {
                String? cual;
                _recarga(() => cual = m.darSesionExtra());
                _autoSave();
                if (cual != null) _avisarArriba('${traducir('Sesión extra')}: ${traducir(kSubSkillNames[cual!] ?? cual!)} +1');
              },
            ),
          if (m.puedesConseguirMarcaDelGimnasio)
            BotonDeAnuncio(
              key: const Key('marcaDelGimnasio'),
              titulo: 'Una marca en tu gimnasio',
              descripcion: 'Una marca de material pone su logo en tus paredes y en las camisetas del equipo. '
                  'Una vez al mes.',
              premio: '+${fmtDinero(m.premioAnuncio)}',
              alCobrar: () {
                int n = 0;
                _recarga(() => n = m.conseguirMarcaDelGimnasio());
                _autoSave();
                if (n > 0) _avisarArriba('${traducir('Una marca en tu gimnasio')}: +${fmtDinero(n)}');
              },
            ),
          if (m.puedesHacerComidaDeEquipo)
            BotonDeAnuncio(
              key: const Key('comidaDeEquipo'),
              titulo: 'Comida de equipo',
              descripcion: 'Invitas a todo el vestuario a comer: se habla de algo más que de peleas y el grupo se une. '
                  'Una vez al mes.',
              premio: '+$kQuimicaPorComida ${traducir('de química')}',
              alCobrar: () {
                int n = 0;
                _recarga(() => n = m.hacerComidaDeEquipo());
                _autoSave();
                if (n > 0) _avisarArriba('${traducir('Comida de equipo')}: +$n ${traducir('de química')}');
              },
            ),
          if (m.puedesDarClaseMagistral)
            BotonDeAnuncio(
              key: const Key('claseMagistral'),
              titulo: 'Clase magistral',
              descripcion: 'Una clase solo para el resto de tu establo: uno de ellos sube un punto en algo que aún '
                  'puede mejorar. Una vez al mes.',
              premio: '+1 a uno de tu establo',
              alCobrar: () {
                ({String quien, String que})? r;
                _recarga(() => r = m.darClaseMagistral());
                _autoSave();
                if (r != null) {
                  _avisarArriba('${traducir('Clase magistral')}: ${r!.quien.split(' ').first}, '
                      '${traducir(kSubSkillNames[r!.que] ?? r!.que)} +1');
                }
              },
            ),
          AppTheme.sectionHeader('Dónde entrenáis'),
          TutorialAncla(
            AnclaTutorial.equipo,
            margen: kMargenDeTarjeta,
            child: m.playerGym != null ? _buildPlayerGymBadge(m.playerGym!) : _buildGymDropdown(),
          ),
          if (m.playerGym == null) ...[
            const SizedBox(height: AppSpace.sm),
            _buildOwnGymEntryButton(),
          ],
          // Cada panel trae su título.
          const SizedBox(height: AppSpace.md),
          _panelVestuario(),
          _panelCuerpoTecnico(),
          _panelNormas(),
          if (m.paredDelGimnasio.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            _paredDelGimnasio(),
          ],
          _seccionBase(),
        ],
      ),
    );
  }

  /// De un vistazo: cuánto rinde el gimnasio para todos y cómo está la casa.
  Widget _resumenDelGimnasio() {
    final m = widget.manager;
    final CarreraDeEntrenador e = m.entrenador!;
    Widget dato(String valor, String etiqueta, {Color color = AppColors.text}) => Expanded(
          child: Column(children: [
            FittedBox(fit: BoxFit.scaleDown, child: Tx(valor, maxLines: 1, style: AppTheme.stat(size: 18, color: color))),
            const SizedBox(height: 2),
            Tx(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 8)),
          ]),
        );
    final int q = m.quimica;
    return OctaCard(
      key: const Key('resumenDelGimnasio'),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      border: AppColors.gold.withValues(alpha: 0.35),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          dato('x${m.multiplicadorDelGimnasio.toStringAsFixed(2)}', 'RINDE', color: AppColors.gold),
          dato('${m.companeros.length + 1}/${e.capacidadDelEstablo + 1}', 'PELEADORES'),
          dato('$q', 'VESTUARIO', color: q >= 60 ? AppColors.success : (q >= 40 ? AppColors.warning : AppColors.danger)),
          dato('${m.especialistas.length}', 'TÉCNICOS'),
        ]),
        const SizedBox(height: 8),
        Tx('Todo lo de esta página cuenta para todos tus peleadores a la vez. Qué entrena cada uno se pone en '
            'Inicio, en «Esta semana».',
            style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.35)),
      ]),
    );
  }
}
