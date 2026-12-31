part of '../home_screen.dart';

/// La app Dinero del móvil: todo lo que tiene que ver con el dinero, en un
/// sitio. Antes eran cuatro apps (Banco, Inversiones, Patrimonio y Negocios) y
/// dos pantallas escondidas detrás del banco.
extension _AppDinero on _HomeScreenState {
  Widget _appDinero(BuildContext ctx) {
    final m = widget.manager;
    final (String? en, String? sub) = _tomarDestino();
    final bool economia = m.modoDeEconomia != Modo.apagado;
    final bool conBolsillo = economia && m.conPatrimonio;
    void cambio() {
      _recarga(() {});
      _autoSave();
    }

    return Pestanas(
      clave: 'dinero',
      inicial: en,
      pestanas: [
        (id: 'resumen', nombre: 'Resumen', icono: Icons.account_balance),
        (id: 'invertir', nombre: 'Invertir', icono: Icons.trending_up),
        (id: 'comprar', nombre: 'Comprar', icono: Icons.villa),
        if (economia) (id: 'deudas', nombre: 'Deudas y gastos', icono: Icons.account_balance_wallet),
      ],
      cuerpo: (id) => switch (id) {
        'invertir' => InversionesScreen(
            manager: m,
            incrustada: true,
            alCambiar: cambio,
            pagina: switch (sub) {
              'negocios' => PaginaDeInversiones.negocios,
              'promotoras' => PaginaDeInversiones.promotoras,
              _ => PaginaDeInversiones.tuyas,
            },
            extra: sub,
            extras: [
              if (conBolsillo)
                (
                  'aMedias',
                  'A medias',
                  () => BolsilloScreen(
                      manager: m, incrustada: true, alCambiar: cambio, paginas: const [PaginaDelBolsillo.aMedias]),
                ),
              ('academia', 'Academia y marca', () => _pagina(_negociosPropios(ctx))),
            ],
          ),
        'comprar' => _comprarCosas(sub, conBolsillo, cambio),
        'deudas' => BolsilloScreen(
            manager: m,
            incrustada: true,
            alCambiar: cambio,
            conCoche: false,
            pagina: sub == 'debes' ? PaginaDelBolsillo.debes : PaginaDelBolsillo.vives,
            paginas: const [PaginaDelBolsillo.vives, PaginaDelBolsillo.debes],
          ),
        _ => _resumenDelDinero(ctx),
      },
    );
  }

  /// Lo que se compra con dinero: la casa y lo que hay dentro, el coche y lo
  /// de tu gente.
  Widget _comprarCosas(String? sub, bool conCoche, VoidCallback cambio) {
    final m = widget.manager;
    return Pestanas(
      clave: 'comprar',
      principales: false,
      inicial: sub,
      pestanas: [
        (id: 'casa', nombre: 'Casa', icono: null),
        if (conCoche) (id: 'coche', nombre: 'Coche', icono: null),
        (id: 'gente', nombre: 'Familia y legado', icono: null),
      ],
      cuerpo: (id) => switch (id) {
        'coche' => BolsilloScreen(
            manager: m, incrustada: true, alCambiar: cambio, paginas: const [PaginaDelBolsillo.coche]),
        'gente' => _pagina([
            if (!m.entrenando) _seccionTuGente(),
            _seccionFundacion(),
            if (m.activo(Sistema.documentales) || m.patrimonio.documental >= 0) _seccionDocumental(),
          ]),
        _ => _pagina([
            _seccionCasa(),
            _seccionExtras(),
            if (!m.entrenando && m.mesesLejos == 0 && m.isProfessional && m.playerGym == null)
              _buildOwnGymEntryButton(),
          ]),
      },
    );
  }

  /// Lo que entra, lo que sale, lo que vales y quién tiene más.
  Widget _resumenDelDinero(BuildContext ctx) {
    final m = widget.manager;
    final (List<Fortuna> lista, int puesto) = m.listaDeLosMasRicos();
    final int academia = m.academyLevel > 0 ? [0, 800, 2000, 4500][m.academyLevel] : 0;
    final int gym = (m.currentGym == null ? 0 : m.cuotaDe(m.currentGym!)) + m.costeDeTuGimnasio;
    final int equipo = m.costeDeTuEquipo;
    final int especialistas = m.entrenando ? m.sueldosDelCuerpoTecnico : 0;
    final int medicos = costeDelServicio(m.servicioMedico);
    final int vida = m.costeDeVida;
    final int casa = m.mantenimientoDeLaCasa;
    final int documental = m.patrimonio.mesesDeRegalias > 0 ? m.patrimonio.regaliaMensual : 0;
    final List<PagoAlMes> pagos = m.consecuencias.pagos;
    final int entra = pagos.where((p) => p.alMes > 0).fold(0, (a, p) => a + p.alMes);
    final Bolsillo b = m.bolsillo;
    final int cuotas = b.deudas.where((d) => d.con != Acreedor.promotora).fold(0, (a, d) => a + d.cuota);
    final int coche = b.coche?.alMes ?? 0;
    final int aMedias = b.aMedias.fold(0, (a, x) => a + x.deEsteMes);
    final int sale = -pagos.where((p) => p.alMes < 0).fold(0, (a, p) => a + p.alMes);
    final int inversiones = m.rentaDeTusInversiones;
    final int ingresos = m.totalSponsorIncome + academia + documental + m.sueldoDeEntrenador + entra + inversiones + max(0, aMedias);
    final int gastos = m.vida.manutencion + gym + equipo + especialistas + medicos + m.currentDiet.monthlyCost + vida + casa + sale + cuotas + coche + b.papeles.alMes + max(0, -aMedias);
    return _pagina([
      TarjetaDelBanco(
        titular: m.entrenando ? (m.entrenador?.nombre ?? m.currentFighter.name) : m.currentFighter.name,
        saldo: m.money,
        ingresosMes: ingresos,
        gastosMes: gastos,
      ),
      const SizedBox(height: 14),
      _cabeceraPatrimonio(lista, puesto),
      // Las marcas tienen su app; desde aquí se llega con un toque.
      FilaLinea(
        key: const Key('verMarcas'),
        titulo: 'Patrocinios',
        detalle: 'Las marcas que te pagan cada mes',
        icono: Icons.workspace_premium,
        margin: EdgeInsets.zero,
        onTap: () => PhoneHubScreen.abrirApp(ctx, 'marcas'),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx('Cada mes', style: AppTheme.body(size: 15, color: AppColors.text, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          _filaImporte('Patrocinios', m.totalSponsorIncome),
          if (m.sueldoDeEntrenador > 0) _filaImporte('Entrenador', m.sueldoDeEntrenador),
          if (academia > 0) _filaImporte('Academia', academia),
          if (documental > 0) _filaImporte('Documental', documental),
          if (inversiones > 0) _filaImporte('Inversiones', inversiones),
          _filaImporte('Gimnasio', -gym),
          if (equipo > 0) _filaImporte('Equipo', -equipo),
          if (especialistas > 0) _filaImporte('Cuerpo técnico', -especialistas),
          if (medicos > 0) _filaImporte('Servicio médico', -medicos),
          if (m.currentDiet.monthlyCost > 0) _filaImporte('Dieta', -m.currentDiet.monthlyCost),
          _filaImporte('Coste de vida', -vida),
          if (casa > 0) _filaImporte('Tu casa', -casa),
          if (m.vida.manutencion > 0) _filaImporte('Manutención', -m.vida.manutencion),
          if (cuotas > 0) _filaImporte('Deudas', -cuotas),
          if (coche > 0) _filaImporte('Coche', -coche),
          if (b.papeles.alMes > 0) _filaImporte('Papeles', -b.papeles.alMes),
          if (aMedias != 0) _filaImporte('A medias', aMedias),
          for (final p in pagos) _filaImporte(p.concepto, p.alMes),
          const Divider(height: 14),
          _filaImporte('Balance mensual', ingresos - gastos,
              color: ingresos >= gastos ? AppColors.success : AppColors.danger),
        ]),
      ),
      if (m.cuentasDelAno.isNotEmpty) MovimientosDelAno(titulo: 'Movimientos de ${m.year}', cuentas: m.cuentasDelAno),
      if (m.cuentasAnoPasado.isNotEmpty) MovimientosDelAno(titulo: 'Movimientos de ${m.year - 1}', cuentas: m.cuentasAnoPasado),
      if (!m.viveDeOtroDeporte) _seccionLista(lista, puesto),
    ]);
  }

  /// La esquina, el personal y el representante: tu gente de trabajo.
  Widget _appMiEquipo() {
    final m = widget.manager;
    final (String? en, _) = _tomarDestino();
    return Pestanas(
      clave: 'equipo',
      inicial: en,
      pestanas: [
        // Entrenando, la esquina eres tú y el personal es el del gimnasio.
        if (!m.entrenando) (id: 'esquina', nombre: 'Esquina', icono: Icons.groups),
        if (!m.entrenando) (id: 'personal', nombre: 'Personal', icono: Icons.medical_services),
        (id: 'agente', nombre: 'Representante', icono: Icons.business_center),
      ],
      cuerpo: (id) => switch (id) {
        'esquina' => _appEsquina(),
        'personal' => _pagina([
            if (m.mesesLejos > 0)
              OctaCard(child: EmptyNote(icono: Icons.flight_takeoff, texto: 'Tu equipo te espera en casa.'))
            else ...[
              Tx('Puedes tener a varios a la vez', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              const SizedBox(height: 8),
              ..._fichasDelPersonal(),
            ],
          ]),
        _ => _pagina([_buildAgentSection()]),
      },
    );
  }

  // Lo que cuesta cada nivel de la academia y lo que deja al mes (los mismos
  // números que `Manager.buildAcademy`).
  static const List<int> _precioDeAcademia = [25000, 60000, 120000];
  static const List<int> _ingresoDeAcademia = [800, 2000, 4500];

  /// Lo que es tuyo y da dinero: la academia, la marca y, entrenando, el paso
  /// a la promotora o la agencia.
  List<Widget> _negociosPropios(BuildContext ctx) {
    final m = widget.manager;
    final int nivel = m.academyLevel;
    const int precioMarca = 15000;
    final SegundaVida? v = m.segundaVida;
    final bool conAlguno =
        (v?.promotora?.activa ?? false) || (v?.agencia?.activa ?? false) || (v?.mesa?.activa ?? false);
    return [
      // Entrenando, también puedes ser promotor, mánager o comentarista: aquí
      // es donde se busca (antes solo estaba al final del Inicio).
      if (m.entrenador != null)
        _buildBusinessSection(
          title: 'Fuera del gimnasio',
          sectionIcon: Icons.business_center,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(
                conAlguno
                    ? 'Tu promotora, tu agencia y la mesa, a la vez que entrenas.'
                    : 'Monta una promotora, una agencia de mánager o siéntate en la mesa de comentaristas, a la vez que entrenas.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            CtaButton(
              key: const Key('negociosFueraDelGimnasio'),
              label: conAlguno ? 'Ir a tus negocios' : 'Montar una promotora o una agencia',
              icon: Icons.stadium,
              height: 48,
              siguiente: true,
              onPressed: () {
                Navigator.of(ctx, rootNavigator: true).pop();
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => DespuesScreen(manager: m, desdeElGimnasio: true)))
                    .then((_) => _recarga(() {}));
              },
            ),
          ]),
        ),
      _buildBusinessSection(
        title: m.viveDeOtroDeporte ? 'ACADEMIA' : t('mmaAcademy'),
        sectionIcon: Icons.school,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx(
              m.viveDeOtroDeporte
                  ? (nivel == 0 ? 'Sin academia. Abre una y cobra cada mes dando clases.' : 'Das clases y cobras cada mes, compitas o no.')
                  : nivel == 0 ? t('noAcademy') : 'Enseñas MMA y cobras cada mes, peleando o no.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          const SizedBox(height: 10),
          // La escalera: los tres niveles, el tuyo en oro y el siguiente marcado.
          Row(children: [
            for (int n = 1; n <= 3; n++) ...[
              if (n > 1) const SizedBox(width: 6),
              Expanded(child: _escalonDeAcademia(n, nivel)),
            ],
          ]),
          const SizedBox(height: 12),
          if (nivel < 3) ...[
            _precioDeNegocio(_precioDeAcademia[nivel], m.money),
            const SizedBox(height: 8),
            CtaButton(
              key: const Key('negocioAcademia'),
              label: nivel == 0 ? 'Abrir academia' : traducir('Mejorar a nivel ${nivel + 1}'),
              icon: nivel == 0 ? Icons.school : Icons.trending_up,
              height: 48,
              onPressed: () => _recarga(() => _avisar(m.buildAcademy())),
            ),
          ] else
            const TagChip('Nivel máximo', icono: Icons.emoji_events, color: AppColors.gold),
        ]),
      ),
      _buildBusinessSection(
        title: t('personalBrand'),
        sectionIcon: Icons.verified,
        child: m.hasPersonalBrand
            ? Row(children: [
                const MarcaDeEleccion(activa: true, lado: 20),
                const SizedBox(width: 10),
                Expanded(child: Tx(t('brandRegistered'), style: AppTheme.body(size: 13, color: AppColors.success))),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx(t('registerBrand'), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                const SizedBox(height: 10),
                _precioDeNegocio(precioMarca, m.money),
                const SizedBox(height: 8),
                CtaButton(
                  key: const Key('negocioMarca'),
                  label: 'Registrar marca',
                  icon: Icons.verified,
                  height: 48,
                  onPressed: m.money >= precioMarca
                      ? () => _recarga(() => _avisar(m.buildPersonalBrand()))
                      : null,
                ),
              ]),
      ),
    ];
  }

  /// Un nivel de la academia: lo que deja al mes y lo que cuesta, o la marca
  /// de hecho si ya lo tienes.
  Widget _escalonDeAcademia(int n, int nivel) {
    final bool hecho = nivel >= n;
    final bool siguiente = nivel + 1 == n;
    final Color borde = hecho
        ? AppColors.gold.withValues(alpha: 0.75)
        : (siguiente ? AppTheme.skin.ink.withValues(alpha: 0.7) : AppColors.border);
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      decoration: ShapeDecoration(
        color: hecho ? Color.alphaBlend(AppColors.gold.withValues(alpha: 0.12), AppColors.card) : AppColors.card,
        shape: CorteBorder(cut: 8, side: BorderSide(color: borde, width: hecho || siguiente ? 1.4 : 1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Tx('${traducir('Nivel')} $n',
                maxLines: 1, style: AppTheme.label(size: 9.5, color: hecho ? AppColors.gold : AppColors.muted)),
          ),
          if (hecho) const Icon(Icons.check, size: 13, color: AppColors.gold),
        ]),
        const SizedBox(height: 4),
        Text('+${fmtDinero(_ingresoDeAcademia[n - 1])}',
            maxLines: 1, style: AppTheme.stat(size: 15, color: hecho ? AppColors.gold : AppColors.text)),
        Tx('al mes', style: AppTheme.body(size: 10.5, color: AppColors.muted)),
        if (!hecho) ...[
          const SizedBox(height: 4),
          Text(fmtDinero(_precioDeAcademia[n - 1]),
              maxLines: 1, style: AppTheme.body(size: 11, color: AppColors.silver, weight: FontWeight.w700)),
        ],
      ]),
    );
  }

  /// Lo que cuesta, y lo que te falta si no llegas.
  Widget _precioDeNegocio(int precio, int dinero) => Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, runSpacing: 2, children: [
        Tx(traducir('Cuesta ${fmtDinero(precio)}'),
            style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
        if (dinero < precio)
          Tx(traducir('Te faltan ${fmtDinero(precio - dinero)}'),
              style: AppTheme.body(size: 12, color: AppColors.warning, weight: FontWeight.w700)),
      ]);
}
