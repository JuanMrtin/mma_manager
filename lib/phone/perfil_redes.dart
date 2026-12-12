// El perfil de un creador en Redes, la red del juego: su cabecera, su foto,
// sus cifras y lo que ha publicado en el muro. Desde aquí se va a su canal de
// Tubo, y desde su canal se viene aquí: el jugador (diciembre de 2026) pidió
// que los enlaces de los perfiles fueran a las redes del juego, no a las de
// verdad.

import 'package:flutter/material.dart';

import '../creadores.dart';
import '../manager.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../videos.dart';
import '../widgets/anim.dart';
import '../widgets/canal_ui.dart';
import '../widgets/tx.dart';
import 'app_tubo.dart';
import 'estilo_apps.dart';

/// Abre el perfil de [creador] en Redes.
void abrirPerfilEnRedes(BuildContext context, Manager manager, Creador creador, {VoidCallback? alCambiar}) {
  sfx(Sfx.select);
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PerfilEnRedes(manager: manager, creador: creador, alCambiar: alCambiar),
  ));
}

/// El creador de un canal de Tubo (MMARC incluido), si es real.
Creador? creadorDeCanal(Canal c) => c.esMmarc ? creadorDe(kCreadorMmarc) : creadorDelCanal(c.id);

String _cifra(int n) => n >= 1000000
    ? '${(n / 1000000).toStringAsFixed(1)}M'
    : n >= 1000
        ? '${(n / 1000).toStringAsFixed(1)}K'
        : '$n';

class PerfilEnRedes extends StatelessWidget {
  final Manager manager;
  final Creador creador;
  final VoidCallback? alCambiar;
  const PerfilEnRedes({super.key, required this.manager, required this.creador, this.alCambiar});

  @override
  Widget build(BuildContext context) {
    final Creador c = creador;
    final List<SocialPost> suyos = [
      for (final p in manager.socialFeed)
        if (!p.isPlayer && creadorDeCuenta(p.author, p.handle)?.id == c.id) p,
    ];
    final Canal? canal = c.canal == null ? null : kCanales.where((x) => x.id == c.canal).firstOrNull;
    final Color color = Color(c.color);
    const double alto = 120, foto = 76;
    return Scaffold(
      backgroundColor: SocialColors.fondo,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Stack(clipBehavior: Clip.none, children: [
            // La cabecera: la de su canal o, si no tiene, su color.
            SizedBox(
              height: alto + MediaQuery.paddingOf(context).top,
              width: double.infinity,
              child: c.cabecera != null
                  ? Image.asset(c.cabecera!, fit: BoxFit.cover, cacheWidth: 900,
                      errorBuilder: (_, _, _) => ColoredBox(color: color.withValues(alpha: 0.5)))
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [color, Color.lerp(color, Colors.black, 0.6)!]),
                      ),
                    ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 6,
              left: 6,
              child: Material(
                color: Colors.black.withValues(alpha: 0.55),
                shape: const CircleBorder(),
                child: IconButton(
                  key: const Key('perfilRedesAtras'),
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: -foto / 2,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(color: SocialColors.fondo, shape: BoxShape.circle),
                child: FotoDeCreador(c, tam: foto),
              ),
            ),
          ]),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, foto / 2 + 10, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.nombreX,
                  style: AppTheme.body(size: 20, color: SocialColors.texto, weight: FontWeight.w800)
                      .copyWith(fontStyle: FontStyle.normal)),
              Text(c.handleX, style: AppTheme.body(size: 14, color: SocialColors.secundario)),
              const SizedBox(height: 10),
              Row(children: [
                Text(_cifra(c.seguidoresX),
                    style: AppTheme.body(size: 14, color: SocialColors.texto, weight: FontWeight.w800)),
                const SizedBox(width: 4),
                Tx('seguidores', style: AppTheme.body(size: 14, color: SocialColors.secundario)),
              ]),
              if (canal != null) ...[
                const SizedBox(height: 14),
                // Su canal de Tubo: el enlace de su perfil, dentro del juego.
                Pressable(
                  key: const Key('perfilRedesTubo'),
                  sonido: Sfx.select,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PaginaCanal(manager: manager, canal: canal, alCambiar: alCambiar),
                  )),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: SocialColors.tarjeta,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SocialColors.divisor),
                    ),
                    child: Row(children: [
                      const Icon(Icons.play_circle_fill, color: Color(0xFFFF5A2E), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Tx('Su canal en Tubo',
                              style: AppTheme.body(size: 14, color: SocialColors.texto, weight: FontWeight.w700)
                                  .copyWith(fontStyle: FontStyle.normal)),
                          Text(canal.nombre, style: AppTheme.body(size: 12.5, color: SocialColors.azul)),
                        ]),
                      ),
                      const Icon(Icons.chevron_right, color: SocialColors.secundario),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: SocialColors.divisor)),
            ),
            child: Tx('Publicaciones',
                style: AppTheme.body(size: 15, color: SocialColors.texto, weight: FontWeight.w800)
                    .copyWith(fontStyle: FontStyle.normal)),
          ),
        ),
        if (suyos.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Tx('Aún no ha publicado nada', style: AppTheme.body(size: 13.5, color: SocialColors.secundario)),
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: suyos.length,
            itemBuilder: (context, i) => _Publicacion(c, suyos[i]),
          ),
        SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),
      ]),
    );
  }
}

class _Publicacion extends StatelessWidget {
  final Creador creador;
  final SocialPost post;
  const _Publicacion(this.creador, this.post);

  @override
  Widget build(BuildContext context) {
    Widget accion(IconData i, int n) => Expanded(
          child: Row(children: [
            Icon(i, size: 16, color: SocialColors.secundario),
            const SizedBox(width: 4),
            Text(_cifra(n), style: AppTheme.body(size: 12, color: SocialColors.secundario)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: SocialColors.divisor))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FotoDeCreador(creador, tam: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(creador.nombreX,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 14, color: SocialColors.texto, weight: FontWeight.w800)
                        .copyWith(fontStyle: FontStyle.normal)),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(creador.handleX,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, color: SocialColors.secundario)),
              ),
            ]),
            const SizedBox(height: 2),
            Tx(post.content, style: AppTheme.body(size: 14.5, color: SocialColors.texto, height: 1.35)),
            const SizedBox(height: 8),
            Row(children: [
              accion(Icons.chat_bubble_outline, post.likes ~/ 14 + post.retweets ~/ 3),
              accion(Icons.repeat, post.retweets),
              accion(Icons.favorite_border, post.likes),
            ]),
          ]),
        ),
      ]),
    );
  }
}
