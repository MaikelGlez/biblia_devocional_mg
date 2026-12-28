import 'dart:async';

import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/widgets/boton_texto_con_cuerpo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class DialogoValorar extends StatefulWidget {
  final double anchoHorizontalMovil;

  const DialogoValorar({super.key, this.anchoHorizontalMovil = 420});

  @override
  State<DialogoValorar> createState() => _DialogoValorarState();
}

class _DialogoValorarState extends State<DialogoValorar> {
  // =========================================================================
  // GOOGLE PLAY (oculto por ahora; descomentar cuando se publique en la tienda)
  // =========================================================================
  /*
  static const String _urlGooglePlay = '';
  */
  static const String _urlGitHub =
      'https://github.com/MaikelGlez/biblia_devocional_mg';

  bool _procesandoAccion = false;
  Timer? _temporizadorAviso;
  bool _avisoVisible = false;

  @override
  void dispose() {
    _temporizadorAviso?.cancel();
    super.dispose();
  }

  double _obtenerAnchoMaximo(BuildContext context) {
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final esHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final anchoMovil = (!esPantallaGrande && esHorizontal)
        ? widget.anchoHorizontalMovil
        : double.infinity;

    return MedidorPantalla.anchoMaximoDialogo(
      context,
      movil: anchoMovil,
      grande: 500,
    );
  }

  Color _obtenerColorAdvertencia(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFF6E6E)
        : const Color(0xFFC62828);
  }

  Future<void> _mostrarAvisoTemporalYRegresarInicio(
    BuildContext context,
    double anchoMaximo,
  ) async {
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final esHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final altoPantalla = MediaQuery.sizeOf(context).height;
    final colorAdvertencia = _obtenerColorAdvertencia(context);
    final rootNav = Navigator.of(context, rootNavigator: true);

    _temporizadorAviso?.cancel();
    _avisoVisible = true;

    final completer = Completer<void>();

    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (dialogContext) {
        final altoMinimo = esHorizontal
            ? 120.0
            : (esPantallaGrande ? 210.0 : 185.0);
        final altoMaximo = esHorizontal
            ? altoPantalla * 0.65
            : altoPantalla * 0.45;

        return Dialog(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: anchoMaximo,
              minHeight: altoMinimo,
              maxHeight: altoMaximo,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                esPantallaGrande ? 28 : 24,
                esHorizontal ? 16 : (esPantallaGrande ? 26 : 22),
                esPantallaGrande ? 28 : 24,
                esHorizontal ? 16 : (esPantallaGrande ? 26 : 22),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    'Enlace disponible próximamente.',
                    style: TextStyle(
                      fontSize: MedidorPantalla.valorAdaptable(
                        dialogContext,
                        movil: 20,
                        grande: 24,
                      ),
                      fontWeight: FontWeight.bold,
                      color: colorAdvertencia,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      _avisoVisible = false;
      if (!completer.isCompleted) {
        completer.complete();
      }
    });

    _temporizadorAviso = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      if (_avisoVisible && rootNav.canPop()) {
        rootNav.pop();
      }
      Future.microtask(() {
        if (!mounted) return;
        rootNav.popUntil((route) => route.isFirst);
      });
    });

    await completer.future;
  }

  Future<void> _abrirEnlace(
    BuildContext context,
    String url,
    double anchoMaximo,
  ) async {
    if (_procesandoAccion) return;

    if (url.trim().isEmpty) {
      setState(() => _procesandoAccion = true);
      try {
        await _mostrarAvisoTemporalYRegresarInicio(context, anchoMaximo);
      } finally {
        if (mounted) {
          setState(() => _procesandoAccion = false);
        }
      }
      return;
    }

    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('No se pudo abrir el enlace.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  // =========================================================================
  // BOTÓN GOOGLE PLAY (oculto por ahora)
  // =========================================================================
  /*
  Widget _construirBotonGooglePlay(
    BuildContext context,
    Color colorTexto,
    double anchoMaximo,
  ) {
    return BotonTextoConCuerpo(
      onTap: () => _abrirEnlace(context, _urlGooglePlay, anchoMaximo),
      child: Text(
        'Google Play',
        style: TextStyle(
          fontSize: MedidorPantalla.valorAdaptable(
            context,
            movil: 17,
            grande: 18.5,
          ),
          fontWeight: FontWeight.bold,
          color: colorTexto,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
  */

  Widget _construirBotonGitHub(
    BuildContext context,
    Color colorTexto,
    double anchoMaximo,
  ) {
    return BotonTextoConCuerpo(
      onTap: () => _abrirEnlace(context, _urlGitHub, anchoMaximo),
      child: Text(
        'GitHub',
        style: TextStyle(
          fontSize: MedidorPantalla.valorAdaptable(
            context,
            movil: 17,
            grande: 18.5,
          ),
          fontWeight: FontWeight.bold,
          color: colorTexto,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _construirEstrellas(BuildContext context, Color color) {
    final tamanoEstrella = MedidorPantalla.valorAdaptable(
      context,
      movil: 20,
      grande: 24,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) => Padding(
          padding: EdgeInsets.only(right: index < 4 ? 4 : 0),
          child: Icon(Icons.star_rounded, size: tamanoEstrella, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final colorBoton = esOscuro ? scheme.primary : scheme.onPrimary;
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final anchoMaximo = _obtenerAnchoMaximo(context);

    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              esPantallaGrande ? 28 : 24,
              esPantallaGrande ? 18 : 12,
              esPantallaGrande ? 28 : 24,
              esPantallaGrande ? 20 : 15,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _construirEstrellas(context, scheme.primary),
                const SizedBox(height: 16),
                Text(
                  'Gracias por valorar nuestra aplicación',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 20,
                      grande: 24,
                    ),
                    fontWeight: FontWeight.bold,
                    color:
                        AppBarTheme.of(context).foregroundColor ??
                        scheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                /*
                LayoutBuilder(
                  builder: (context, constraints) {
                    final bool cabeEnFila = constraints.maxWidth >= 340;

                    if (cabeEnFila) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _construirBotonGooglePlay(
                              context,
                              colorBoton,
                              anchoMaximo,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _construirBotonGitHub(
                              context,
                              colorBoton,
                              anchoMaximo,
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _construirBotonGooglePlay(
                          context,
                          colorBoton,
                          anchoMaximo,
                        ),
                        const SizedBox(height: 15),
                        _construirBotonGitHub(context, colorBoton, anchoMaximo),
                      ],
                    );
                  },
                ),
                */
                SizedBox(
                  width: double.infinity,
                  child: _construirBotonGitHub(
                    context,
                    colorBoton,
                    anchoMaximo,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
