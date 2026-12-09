part of '../home_screen.dart';

/// La app Patrimonio del móvil (lib/patrimonio.dart): lo que vales, tu casa y
/// lo que hay dentro, tu gente, tu fundación, tu documental y la lista de los
/// más ricos del MMA.
extension _AppPatrimonio on _HomeScreenState {
  Widget _appPatrimonio() {
    final m = widget.manager;
    final (List<Fortuna> lista, int puesto) = m.listaDeLosMasRicos();
    return _pagina([
      _cabeceraPatrimonio(puesto),
      _seccionCasa(),
      _seccionExtras(),
      if (!m.entrenando) _seccionTuGente(),
      _seccionFundacion(),
      _seccionDocumental(),
      _seccionLista(lista, puesto),
    ]);
  }

  Widget _cabeceraPatrimonio(int puesto) {
    final m = widget.manager;
    return OctaCard(
      key: const Key('patrimonioNeto'),
      margin: const EdgeInsets.only(bottom: AppSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx('Lo que vales', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        const SizedBox(height: 2),
        Tx(fmtDinero(m.patrimonioNeto), style: AppTheme.stat(size: 30, color: AppColors.gold)),
        const SizedBox(height: 4),
        Tx('Dinero, tu casa a precio de venta y lo invertido.', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 8),
        Tx(
            puesto >= 1 && puesto <= 10
                ? 'Puesto $puesto en la lista de los más ricos del MMA'
                : puesto > 10
                    ? 'Puesto $puesto en la lista de los más ricos del MMA: entran los diez primeros'
                    : 'Aún no cuentas en la lista de los más ricos del MMA',
            style: AppTheme.body(
                size: 12.5, color: puesto >= 1 && puesto <= 10 ? AppColors.success : AppColors.text, weight: FontWeight.w700)),
      ]),
    );
  }

  /// Una fila con lo que se compra y su botón.
  Widget _filaCompra(String titulo, String detalle, String boton, VoidCallback? alPulsar,
      {Key? key, Color? color, double ancho = 96}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(titulo, style: AppTheme.body(size: 13, color: color ?? AppColors.text, weight: FontWeight.w700)),
            if (detalle.isNotEmpty) Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: ancho,
          child: GhostButton(
            key: key,
            label: boton,
            height: 36,
            color: alPulsar != null ? AppColors.gold : null,
            onPressed: alPulsar,
          ),
        ),
      ]),
    );
  }

  void _comprarYAvisar(String Function() accion) {
    _recarga(() => _avisar(accion()));
    _postActionChecks();
  }

  Widget _seccionCasa() {
    final m = widget.manager;
    final p = m.patrimonio;
    return _buildBusinessSection(
      title: 'Tu casa',
      sectionIcon: Icons.home,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx(p.laCasa.nombre, style: AppTheme.body(size: 14, color: AppColors.gold, weight: FontWeight.w800)),
        Tx(p.laCasa.efecto, style: AppTheme.body(size: 12, color: AppColors.muted)),
        if (p.casa > 0)
          Tx('Mantenimiento: ${fmtDinero(m.mantenimientoDeLaCasa)} al mes', style: AppTheme.body(size: 12, color: AppColors.silver)),
        const Divider(height: 18),
        for (int i = p.casa + 1; i < kCasas.length; i++)
          _filaCompra(
            kCasas[i].nombre,
            '${kCasas[i].efecto} ${fmtDinero(kCasas[i].mantenimiento)} al mes.',
            fmtDinero(m.costeDeCasa(i)),
            m.money >= m.costeDeCasa(i) ? () => _comprarYAvisar(() => m.comprarCasa(i)) : null,
            key: Key('casa$i'),
          ),
        if (p.casa > 0 && p.casa < kCasas.length - 1)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Tx('El precio ya descuenta lo que te dan por la de ahora.',
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ),
        if (p.casa > 0) ...[
          const SizedBox(height: 8),
          GhostButton(
            key: const Key('venderCasa'),
            label: 'Vender por ${fmtDinero(p.valorDeLaCasa)}',
            icon: Icons.sell,
            height: 38,
            onPressed: () => _comprarYAvisar(m.venderCasa),
          ),
        ],
      ]),
    );
  }

  Widget _seccionExtras() {
    final m = widget.manager;
    final p = m.patrimonio;
    return _buildBusinessSection(
      title: 'Dentro de casa',
      sectionIcon: Icons.hot_tub,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final e in ExtraDeCasa.values)
          if (p.extras.contains(e))
            _filaCompra(kExtras[e]!.nombre, kExtras[e]!.efecto, 'Lo tienes', null, color: AppColors.success)
          else if (p.casa < kExtras[e]!.casaMinima)
            _filaCompra(kExtras[e]!.nombre, 'Hace falta ${kCasas[kExtras[e]!.casaMinima].nombre.toLowerCase()}.',
                fmtDinero(kExtras[e]!.precio), null)
          else
            _filaCompra(
              kExtras[e]!.nombre,
              kExtras[e]!.efecto,
              fmtDinero(kExtras[e]!.precio),
              m.money >= kExtras[e]!.precio ? () => _comprarYAvisar(() => m.ponerExtra(e)) : null,
              key: Key('extra${e.name}'),
            ),
      ]),
    );
  }

  Widget _seccionTuGente() {
    final m = widget.manager;
    final p = m.patrimonio;
    final int fondo = m.hijosSinFondo * kFondoPorHijo;
    return _buildBusinessSection(
      title: 'Tu gente',
      sectionIcon: Icons.family_restroom,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        p.casaDeTusPadres
            ? _filaCompra('La casa de tus padres', 'Ya la tienen.', 'Hecho', null, color: AppColors.success)
            : _filaCompra(
                'La casa de tus padres',
                'Una vez en la carrera: la moral por las nubes y algo de fama.',
                fmtDinero(kCasaDeTusPadres),
                m.money >= kCasaDeTusPadres ? () => _comprarYAvisar(m.casaParaTusPadres) : null,
                key: const Key('casaPadres'),
              ),
        if (m.vida.conPareja)
          _filaCompra(
            'Unos días fuera con ${m.vida.pareja}',
            m.scheduledFight != null
                ? 'Con una pelea firmada, tendrá que esperar.'
                : m.mesesParaElViaje > 0
                    ? 'El próximo, dentro de ${m.mesesParaElViaje} meses.'
                    : 'Baja mucho la tensión en casa y descansas.',
            fmtDinero(kViajeEnPareja),
            m.puedesViajarEnPareja && m.money >= kViajeEnPareja ? () => _comprarYAvisar(m.viajeEnPareja) : null,
            key: const Key('viajePareja'),
          ),
        if (m.vida.hijos > 0)
          m.hijosSinFondo == 0
              ? _filaCompra('Los estudios de tus hijos', 'Pagados pase lo que pase.', 'Hecho', null, color: AppColors.success)
              : _filaCompra(
                  'Los estudios de tus hijos',
                  'Un fondo por hijo: en casa se respira.',
                  fmtDinero(fondo),
                  m.money >= fondo ? () => _comprarYAvisar(m.fondoParaTusHijos) : null,
                  key: const Key('fondoHijos'),
                ),
      ]),
    );
  }

  Widget _seccionFundacion() {
    final m = widget.manager;
    final p = m.patrimonio;
    return _buildBusinessSection(
      title: 'Tu fundación',
      sectionIcon: Icons.volunteer_activism,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx(p.donado > 0 ? 'Has donado ${fmtDinero(p.donado)} en tu carrera.' : 'Una de cada tamaño al año: reputación, seguidores y prensa.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        for (int i = 0; i < kDonaciones.length; i++)
          _filaCompra(
            kDonaciones[i].nombre,
            m.puedesDonar(i)
                ? '+${kDonaciones[i].reputacion} de reputación, +${cifraCorta(kDonaciones[i].seguidores)} seguidores'
                : 'Este año ya: el que viene.',
            fmtDinero(kDonaciones[i].cantidad),
            m.puedesDonar(i) && m.money >= kDonaciones[i].cantidad ? () => _comprarYAvisar(() => m.donar(i)) : null,
            key: Key('donar$i'),
          ),
      ]),
    );
  }

  Widget _seccionDocumental() {
    final m = widget.manager;
    final p = m.patrimonio;
    return _buildBusinessSection(
      title: 'Tu documental',
      sectionIcon: Icons.movie,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (p.documental >= 0)
          Tx('${kDocumentales[p.documental].nombre}: ${fmtDinero(p.regaliaMensual)} al mes durante ${p.mesesDeRegalias} meses más.',
              style: AppTheme.body(size: 13, color: AppColors.success, weight: FontWeight.w700))
        else ...[
          Tx(
              m.mesesParaOtroDocumental > 0
                  ? 'El próximo, dentro de ${m.mesesParaOtroDocumental} meses.'
                  : 'Se paga por adelantado y devuelve durante un año según tus seguidores: con los justos, pierdes dinero.',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
          const SizedBox(height: 4),
          for (int i = 0; i < kDocumentales.length; i++)
            _filaCompra(
              kDocumentales[i].nombre,
              m.currentFighter.socialMediaFollowers < kDocumentales[i].seguidoresMinimos
                  ? 'Hacen falta ${cifraCorta(kDocumentales[i].seguidoresMinimos)} seguidores.'
                  : 'Devolvería unos ${fmtDinero(m.devolucionDelDocumental(i))} en un año.',
              fmtDinero(kDocumentales[i].coste),
              m.puedesHacerDocumental(i) && m.money >= kDocumentales[i].coste
                  ? () => _comprarYAvisar(() => m.hacerDocumental(i))
                  : null,
              key: Key('documental$i'),
            ),
        ],
      ]),
    );
  }

  Widget _seccionLista(List<Fortuna> lista, int puesto) {
    Widget fila(int n, Fortuna x) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            SizedBox(
              width: 30,
              child: Tx('$n', style: AppTheme.stat(size: 14, color: x.tuya ? AppTheme.skin.ink : AppColors.muted)),
            ),
            Expanded(
              child: Tx(x.liga.isEmpty ? x.nombre : '${x.nombre} (${x.liga})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13, color: x.tuya ? AppTheme.skin.ink : AppColors.text, weight: FontWeight.w700)),
            ),
            Tx(fmtDinero(x.dinero), style: AppTheme.stat(size: 13, color: x.tuya ? AppTheme.skin.ink : AppColors.gold)),
          ]),
        );
    final m = widget.manager;
    return _buildBusinessSection(
      title: 'Los más ricos del MMA',
      sectionIcon: Icons.diamond,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (int i = 0; i < lista.length; i++) fila(i + 1, lista[i]),
        if (puesto > lista.length) ...[
          const Divider(height: 14),
          fila(puesto, Fortuna(m.entrenando ? (m.entrenador?.nombre ?? m.currentFighter.name) : m.currentFighter.name,
              m.patrimonioNeto, m.currentLeague?.siglas ?? '', tuya: true)),
        ],
        const SizedBox(height: 6),
        Tx('Lo de los demás es una estimación de la prensa: bolsas, cinturones y marcas.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
      ]),
    );
  }
}
