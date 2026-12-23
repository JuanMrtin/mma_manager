// Los paneles de "veinte más de realismo" (lib/realismo.dart) en las apps de
// cada oficio: Imagen (peleador), Tu negocio (entrenador), Despacho
// (promotor) y Contactos (agente).
part of 'apps_de_oficio.dart';

extension _PanelesDeRealismo on _EstadoDeApp<_AppDeOficio> {
  Widget _botones(List<Widget> hijos) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Wrap(spacing: 6, runSpacing: 6, children: hijos),
      );

  Widget _nota(String texto, {Color? color}) => Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 4),
        child: Tx(texto, style: AppTheme.body(size: 11.5, color: color ?? AppColors.muted)),
      );

  // ── PELEADOR ──

  List<Widget> panelesDelPeleador() {
    final Fighter f = m.currentFighter;
    final Fighter? rival = m.scheduledFight?.opponent;
    final League? liga = m.currentLeague;
    final int fallos = liga == null ? 0 : (m.fallosConLaPromotora[liga.acronym] ?? 0);
    return [
      PanelCard(
        key: const Key('panelCuerpo'),
        etiqueta: 'Tu cuerpo',
        icono: Icons.straighten,
        children: [
          linea('${estaturaDe(f)} cm · ${traducir('envergadura')} ${envergaduraDe(f)} cm', guardiaDe(f)),
          if (rival != null) ...[
            linea('${traducir('Tu rival')}: ${rival.name}',
                '${estaturaDe(rival)} cm · ${traducir('envergadura')} ${envergaduraDe(rival)} cm · ${traducir(guardiaDe(rival))}'),
            _nota(_lecturaDelCruce(f, rival)),
          ],
          _nota('Más envergadura, más golpeo de lejos. Un zurdo incomoda a un diestro; al revés, menos.'),
        ],
      ),
      if (liga != null)
        PanelCard(
          key: const Key('panelBascula'),
          etiqueta: 'Tu historial con la báscula',
          icono: Icons.monitor_weight,
          acento: fallos >= 4 ? AppColors.danger : (fallos >= 3 ? AppColors.gold : null),
          children: [
            linea('${traducir('Pesos fallados con la')} ${liga.siglas}: $fallos',
                switch (fallos) {
                  0 => 'Limpio. Que siga así.',
                  1 => 'Uno. La promotora lo apunta.',
                  _ => avisoDeLaPromotora(fallos, liga.siglas),
                }),
            if (m.sinTituloPorPeso)
              _nota('Sin pelea por el título hasta que des el peso dos veces seguidas: llevas ${m.pesosBuenosSeguidos}.',
                  color: AppColors.gold),
            _nota('Al tercero, multa extra y sin título. Al cuarto, último aviso. Al quinto, rescinden. Cada año se olvida uno.'),
          ],
        ),
      if (liga != null && kLigasConRopaOficial.contains(liga.acronym))
        PanelCard(
          key: const Key('panelRopa'),
          etiqueta: 'La ropa de la promotora',
          icono: Icons.checkroom,
          children: [
            linea(
                '${fmtDinero(pagoPorVestimenta(f.history.where((r) => r.leagueName == liga.name).length + 1, campeon: f.rank == 0, liga: liga.acronym))} ${traducir('por pelea')}',
                'Sales a la jaula con la ropa oficial: la promotora paga según las peleas que llevas con ella. '
                'Tus marcas no salen y pagan un 25% menos.'),
          ],
        ),
      PanelCard(
        key: const Key('panelIdiomas'),
        etiqueta: 'Idiomas',
        icono: Icons.translate,
        children: [
          _nota('Pelear fuera sin hablar el idioma: las entrevistas se pierden (menos seguidores) y pagas traductor. '
              'Hablándolo, el público de allí te adopta.'),
          for (final idioma in Manager.idiomasQueSeEstudian)
            if (idioma != idiomaDe(m.paisDelJugador))
              linea(
                  idioma,
                  m.hablasIdioma(idioma)
                      ? traducir('Te defiendes.')
                      : '${m.idiomas[idioma] ?? 0}%${m.claseDeIdioma == idioma ? ' · ${traducir('en clase')}' : ''}',
                  trailing: m.hablasIdioma(idioma)
                      ? const Icon(Icons.check, color: AppColors.success)
                      : m.claseDeIdioma == idioma
                          ? boton('Dejarlo', () => hecho(m.apuntarseAClases(null)))
                          : boton('Clases', () => hecho(m.apuntarseAClases(idioma)), key: Key('idioma-$idioma'))),
          _nota('${fmtDinero(kCosteDeLasClases)}/${traducir('mes')}; ${traducir('con carisma se aprende antes.')}'),
        ],
      ),
    ];
  }

  String _lecturaDelCruce(Fighter yo, Fighter rival) {
    final int alcance = ventajaDeAlcance(yo, rival), guardia = ventajaDeGuardia(yo, rival);
    final int total = alcance + guardia;
    if (total == 0) return traducir('Ni el alcance ni la guardia deciden esta pelea.');
    return total > 0
        ? '${traducir('El cruce te favorece')}: +$total ${traducir('golpeo')}.'
        : '${traducir('El cruce le favorece a él')}: $total ${traducir('golpeo')}.';
  }

  // ── ENTRENADOR ──

  List<Widget> panelesDelEntrenador() {
    final CruceEnElEstablo? cruce = m.cruceDelEstablo;
    final List<Fighter> amateurs = m.paraElAmateur();
    final List<Fighter> equipo = m.equipo;
    final List<Fighter> sinPapeles = [for (final f in equipo) if (m.sinVisado(f.name)) f];
    return [
      if (cruce != null)
        PanelCard(
          key: const Key('panelCruce'),
          etiqueta: 'Dos de los tuyos, cara a cara',
          icono: Icons.compare_arrows,
          acento: AppColors.gold,
          children: [
            Tx('${traducir('La promotora quiere enfrentar a')} ${cruce.a} ${traducir('y')} ${cruce.b}.',
                style: AppTheme.body(size: 12.5, color: AppColors.text)),
            _nota('Si aceptas, cobras de los dos pero el vestuario se resiente. Puedes subir a uno de peso o negarte.'),
            _botones([
              boton('Aceptar', () => hecho(m.responderAlCruce(RespuestaAlCruce.aceptar)),
                  key: const Key('cruce-aceptar'), color: AppColors.gold),
              boton('Subir de peso', () => hecho(m.responderAlCruce(RespuestaAlCruce.cambiarDePeso)), ancho: 140),
              boton('Negarte', () => hecho(m.responderAlCruce(RespuestaAlCruce.negarte))),
            ]),
          ],
        ),
      PanelCard(
        key: const Key('panelAmateur'),
        etiqueta: 'Circuito amateur',
        icono: Icons.military_tech,
        children: [
          _nota('Torneos de cuatro peleas para los que aún no son profesionales: medallas, récord aparte y una '
              'primera bolsa mejor. ${traducir('Inscripción')}: ${fmtDinero(kInscripcionAmateur)}.'),
          if (amateurs.isEmpty) _nota('Nadie de tu establo está sin debutar.'),
          for (final f in amateurs)
            linea(f.name, m.amateur[f.name]?.texto ?? traducir('Sin torneos todavía.'),
                trailing: boton('Inscribir', () => hecho(m.inscribirEnElAmateur(f.name)), key: Key('amateur-${f.name}'))),
          for (final e in m.amateur.entries)
            if (!amateurs.any((f) => f.name == e.key) && m.esCompanero(e.key)) linea(e.key, e.value.texto),
        ],
      ),
      PanelCard(
        key: const Key('panelBecas'),
        etiqueta: 'Becas',
        icono: Icons.volunteer_activism,
        children: [
          _nota('${fmtDinero(kCosteDeUnaBeca)}/${traducir('mes')} ${traducir('cada una, hasta')} $kBecasMaximas. '
              '${traducir('Un becado no se va de tu gimnasio, y si llega arriba trae socios.')}'),
          if (equipo.isEmpty) _nota('Tu establo está vacío.'),
          for (final f in equipo)
            linea(f.name, m.becados.contains(f.name) ? traducir('Becado') : traducir('Sin beca'),
                trailing: Interruptor(
                  key: Key('beca-${f.name}'),
                  value: m.becados.contains(f.name),
                  onChanged: (x) => hecho(m.becar(f.name, x)),
                )),
          if (m.sociosPorBecas > 0) _nota('${traducir('Socios que te han traído tus becados')}: ${m.sociosPorBecas}.'),
        ],
      ),
      PanelCard(
        key: const Key('panelMarcaGimnasio'),
        etiqueta: 'Patrocinador del gimnasio',
        icono: Icons.storefront,
        children: [
          if (m.ofertaDeMarcaDelGimnasio case final String oferta) ...[
            linea(oferta, '${traducir('Quiere patrocinar tu gimnasio')}: ${fmtDinero(m.pagoDeLaMarcaDelGimnasio)}/${traducir('mes')}.'),
            _botones([
              boton('Aceptar', () => hecho(m.responderAMarcaDelGimnasio(true)),
                  key: const Key('marcaGym-si'), color: AppColors.gold),
              boton('No', () => hecho(m.responderAMarcaDelGimnasio(false))),
            ]),
          ] else if (m.marcaDelGimnasio case final String marca) ...[
            linea(marca,
                '${fmtDinero(m.pagoDeLaMarcaDelGimnasio)}/${traducir('mes')} · ${traducir('contenta')}: ${m.contentoDeLaMarca}/100',
                trailing: boton('Dejarla', () => hecho(m.dejarLaMarcaDelGimnasio()))),
            _nota('Cada victoria de los tuyos la contenta; cada derrota, al revés. Si baja mucho, se va.'),
          ] else
            _nota('Las marcas se fijan en los gimnasios con nivel $kNivelParaPatrocinio o más. Ganar ayuda.'),
        ],
      ),
      if (sinPapeles.isNotEmpty)
        PanelCard(
          key: const Key('panelVisados'),
          etiqueta: 'Visados',
          icono: Icons.badge,
          children: [
            _nota('Los de fuera entrenan a medias hasta que llega su visado deportivo.'),
            for (final f in sinPapeles)
              linea(f.name, '${traducir('Llega en')} ${(m.visadoHasta[f.name] ?? 0) - mesAbsoluto(m.year, m.month)} ${traducir('meses')}',
                  trailing: boton('Gestor (${fmtDinero(kCosteDelGestor)})', () => hecho(m.contratarGestor(f.name)),
                      ancho: 140)),
          ],
        ),
    ];
  }

  // ── PROMOTOR ──

  List<Widget> panelesDelPromotor(Promotora p) {
    final Set<String> pesos = {
      for (final n in p.plantilla)
        if (m.delMundo(n) case final Fighter f) f.weightClass,
    };
    return [
      PanelCard(
        key: const Key('panelAsociacion'),
        etiqueta: 'Asociación de peleadores',
        icono: Icons.groups_2,
        acento: m.peticionDeLaAsociacion || m.enHuelga ? AppColors.danger : null,
        children: [
          if (m.peticionDeLaAsociacion) ...[
            Tx('Tus peleadores piden un porcentaje más de los ingresos en sus bolsas. Si no contestas este mes, '
                'se declaran en huelga.',
                style: AppTheme.body(size: 12.5, color: AppColors.text)),
            _botones([
              boton('Aceptar (+8%)', () => hecho(m.responderALaAsociacion(RespuestaALaAsociacion.aceptar)),
                  key: const Key('asociacion-aceptar'), color: AppColors.gold, ancho: 140),
              boton('Negociar (+4%)', () => hecho(m.responderALaAsociacion(RespuestaALaAsociacion.negociar)), ancho: 140),
              boton('Ignorarles', () => hecho(m.responderALaAsociacion(RespuestaALaAsociacion.ignorar)), ancho: 120),
            ]),
          ] else if (m.enHuelga)
            _nota('En huelga hasta dentro de ${m.huelgaHasta - mesAbsoluto(m.year, m.month) + 1} meses: algunos se niegan a pelear.',
                color: AppColors.danger)
          else if (m.asociacionFormada)
            linea('Formada', '${traducir('Las bolsas llevan')} +${m.subidaPorLaAsociacion}% ${traducir('por lo pactado con ella.')}')
          else
            _nota('Con $kPlantillaParaAsociacion peleadores y $kPrestigioParaAsociacion de prestigio, se organizarán.'),
        ],
      ),
      PanelCard(
        key: const Key('panelPirateria'),
        etiqueta: 'Piratería del PPV',
        icono: Icons.wifi_tethering_off,
        children: [
          linea('Servicio antipiratería',
              '${fmtDinero(kCosteAntipirateria)}/${traducir('mes')}: ${traducir('la piratería se come un 6% de las compras en vez de un 20%.')}',
              trailing: Interruptor(
                key: const Key('antipirateria'),
                value: m.antipirateria,
                onChanged: (x) => hecho(m.cambiarAntipirateria(x)),
              )),
        ],
      ),
      PanelCard(
        key: const Key('panelRanking'),
        etiqueta: 'Ranking oficial',
        extra: '${traducir('credibilidad')} ${m.credibilidadDelRanking}',
        icono: Icons.format_list_numbered,
        children: [
          _nota('Lo votan los periodistas. Dar el título a quien no es de los dos primeros le quita credibilidad, '
              'y con menos credibilidad vende menos.'),
          for (final peso in pesos)
            linea(
                nombrePeso(peso),
                [
                  if (p.campeones[peso] case final String c) '${traducir('C')}: $c',
                  for (final (i, f) in m.rankingOficial(peso).take(3).indexed) '${i + 1}. ${f.name}',
                ].join(' · ')),
          if (pesos.isEmpty) _nota('Sin plantilla, no hay ranking.'),
        ],
      ),
      PanelCard(
        key: const Key('panelRopaPromotora'),
        etiqueta: 'Acuerdo de ropa',
        icono: Icons.checkroom,
        children: [
          if (m.ofertaDeRopa case final String oferta) ...[
            linea(oferta, '${traducir('Quiere vestir a toda tu plantilla')}: ${fmtDinero(m.pagoDeLaRopa)}/${traducir('mes')}.'),
            _botones([
              boton('Firmar', () => hecho(m.responderAlAcuerdoDeRopa(true)), key: const Key('ropa-si'), color: AppColors.gold),
              boton('No', () => hecho(m.responderAlAcuerdoDeRopa(false))),
            ]),
          ] else if (m.marcaDeRopa case final String marca) ...[
            linea(marca, '${fmtDinero(m.pagoDeLaRopa)}/${traducir('mes')}',
                trailing: boton('Romper', () => hecho(m.dejarElAcuerdoDeRopa()))),
            _nota('Tus estrellas pierden sus marcas: cada mes, algo menos de ánimo.'),
          ] else
            _nota('Con $kPrestigioParaRopa de prestigio, alguna marca querrá vestir a tu plantilla.'),
        ],
      ),
    ];
  }

  // ── AGENTE ──

  List<Widget> panelesDelAgente(Agencia a) {
    final int hoy = mesAbsoluto(m.year, m.month);
    final List<Fighter> veteranos = [
      for (final n in a.representados.keys)
        if (m.delMundo(n) case final Fighter f)
          if (f.age >= 30) f,
    ];
    return [
      if (m.tentaciones.isNotEmpty)
        PanelCard(
          key: const Key('panelTentaciones'),
          etiqueta: 'Otras agencias tientan a los tuyos',
          icono: Icons.campaign,
          acento: AppColors.danger,
          children: [
            for (final t in [...m.tentaciones]) ...[
              linea('${t.cliente} · ${t.agencia}', 'Le prometen más. Contesta antes de fin de mes.'),
              _botones([
                boton('Detalle (${fmtDinero(kCosteDelDetalle)})', () => hecho(m.responderATentacion(t, RespuestaATentacion.atencion)),
                    key: Key('tentacion-${t.cliente}'), color: AppColors.gold, ancho: 150),
                boton('Bajar comisión', () => hecho(m.responderATentacion(t, RespuestaATentacion.rebajarComision)), ancho: 140),
                boton('Ignorar', () => hecho(m.responderATentacion(t, RespuestaATentacion.ignorar))),
              ]),
              const SizedBox(height: 6),
            ],
          ],
        ),
      PanelCard(
        key: const Key('panelAgenda'),
        etiqueta: 'Tu agenda',
        icono: Icons.event,
        children: [
          _nota('Ir a la semana de pelea de un cliente (${fmtDinero(kCosteDeAcompanar)}) le da confianza y algo en la jaula. '
              'Solo puedes estar en una por mes, y faltar a su noche grande se nota.'),
          if (a.pactadas.isEmpty) _nota('Ningún cliente tiene pelea pactada.'),
          for (final o in a.pactadas)
            linea('${o.cliente} ${traducir('vs')} ${o.rival}${o.titulo ? ' · ${traducir('título')}' : ''}',
                o.mes <= hoy ? traducir('Este mes') : '${traducir('Dentro de')} ${o.mes - hoy} ${traducir('meses')}',
                trailing: m.vasA(o)
                    ? boton('No ir', () => hecho(m.acompanar(o)), color: AppColors.success)
                    : boton('Ir', () => hecho(m.acompanar(o)), key: Key('ir-${o.cliente}'))),
        ],
      ),
      PanelCard(
        key: const Key('panelLicencias'),
        etiqueta: 'Licencias y leyes',
        icono: Icons.verified_user,
        children: [
          _nota('Sin licencia en un país, un intermediario de allí se lleva el 35% de tu comisión por las peleas de allí.'),
          for (final e in kLicenciasDeAgente.entries)
            linea('${traducir('Licencia en')} ${e.key}',
                '${traducir('Examen')} ${fmtDinero(e.value.$1)} · ${fmtDinero(e.value.$2)}/${traducir('año')}',
                trailing: m.licenciasDeAgente.contains(e.key)
                    ? const Icon(Icons.check, color: AppColors.success)
                    : boton('Sacarla', () => hecho(m.sacarLicencia(e.key)), key: Key('licencia-${e.key}'))),
          _nota('En EE.UU. y Reino Unido, la ley pone un tope del 20% a tu comisión y las bolsas son públicas: '
              'tus clientes saben si cobran lo que toca.'),
        ],
      ),
      PanelCard(
        key: const Key('panelRetirada'),
        etiqueta: 'Preparar la retirada',
        icono: Icons.savings,
        children: [
          _nota('${traducir('Asesor, ahorro y cursos')}: ${fmtDinero(kCosteDelPlanDeRetirada)}/${traducir('mes')}. '
              '${traducir('Quien se retira bien habla bien de ti; quien acaba sin nada, al revés.')}'),
          if (veteranos.isEmpty) _nota('Ningún cliente tiene 30 años todavía.'),
          for (final f in veteranos)
            linea(f.name, '${f.age} ${traducir('años')}',
                trailing: Interruptor(
                  key: Key('retirada-${f.name}'),
                  value: m.planesDeRetirada.contains(f.name),
                  onChanged: (x) => hecho(m.planDeRetirada(f.name, x)),
                )),
        ],
      ),
      PanelCard(
        key: const Key('panelOtrasAgencias'),
        etiqueta: 'Clientes de otras agencias',
        icono: Icons.person_add_alt,
        children: [
          GhostButton(
            key: const Key('verLasOficinas'),
            label: 'Ver las demás oficinas',
            icon: Icons.contacts,
            height: 42,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => RepresentantesScreen(manager: m))),
          ),
          const SizedBox(height: 10),
          _nota('${traducir('Intentar llevarte a uno cuesta')} ${fmtDinero(kCosteDeTentar)}: '
              '${traducir('una vez al mes, y depende de tu fama.')}'),
          for (final f in m.clientesDeOtros())
            linea(f.name, '${m.agenciaDe(f).isEmpty ? 'Por libre' : m.agenciaDe(f)} · ${fmtDinero(valorDeMercado(f))}',
                trailing: boton('Tentar', () => hecho(m.tentarA(f)), key: Key('tentar-${f.name}'))),
        ],
      ),
    ];
  }
}
