import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_qr.dart';
import 'package:biblia_devocional_mg/widgets/boton_texto_con_cuerpo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class DialogoDonacion extends StatelessWidget {
  const DialogoDonacion({super.key});

  // Función para abrir el correo (Donaciones del extranjero)
  Future<void> _enviarCorreoDonacion(
    BuildContext context,
    ScaffoldMessengerState messenger,
  ) async {
    final String asunto = 'Interés en donar a Biblia Devocional MG';
    final String cuerpo =
        'Hola Maikel, me gustaría apoyar tu proyecto. Estoy escribiendo desde [Tu País]. ¿Cuál es la mejor vía para enviar una donación?';

    final String asuntoCodificado = Uri.encodeComponent(asunto);
    final String cuerpoCodificado = Uri.encodeComponent(cuerpo);

    final Uri emailLaunchUri = Uri.parse(
      'mailto:maikel.glez.guad@gmail.com?subject=$asuntoCodificado&body=$cuerpoCodificado',
    );

    try {
      if (!await launchUrl(emailLaunchUri)) {
        throw Exception('No se pudo abrir la app de correo');
      }
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No se encontró una app de correo instalada.'),
        ),
      );
    }
  }

  void _onSeleccionarCuba(BuildContext context) {
    final navigator = Navigator.of(context);
    // Cierra DialogoDonacion y abre DialogoQR sobre la pantalla de fondo
    navigator.pop();
    navigator.push(
      DialogRoute<void>(
        context: navigator.context,
        builder: (_) => const DialogoQR(),
      ),
    );
  }

  void _onSeleccionarExtranjero(BuildContext context) {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Cierra DialogoDonacion para dejar pantalla_inicio visible al volver
    navigator.pop();
    _enviarCorreoDonacion(context, messenger);
  }

  Widget _construirBotonCuba(BuildContext context, Color colorTexto) {
    return BotonTextoConCuerpo(
      onTap: () => _onSeleccionarCuba(context),
      child: Text(
        'Desde Cuba',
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

  Widget _construirBotonExtranjero(BuildContext context, Color colorTexto) {
    return BotonTextoConCuerpo(
      onTap: () => _onSeleccionarExtranjero(context),
      child: Text(
        'Desde el extranjero',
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final colorBoton = esOscuro ? scheme.primary : scheme.onPrimary;
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);

    // <-- AJUSTAR: ancho máximo del diálogo en PC/pantallas grandes
    final double anchoMaximo = MedidorPantalla.anchoMaximoDialogo(
      context,
      movil: double.infinity,
      grande: 550,
    );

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
                Icon(
                  Icons.volunteer_activism,
                  size: MedidorPantalla.valorAdaptable(
                    context,
                    movil: 36,
                    grande: 44,
                  ),
                  color: scheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Elige cómo quieres donar',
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

                LayoutBuilder(
                  builder: (context, constraints) {
                    final bool cabeEnFila = constraints.maxWidth >= 340;

                    if (cabeEnFila) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _construirBotonCuba(context, colorBoton),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _construirBotonExtranjero(
                              context,
                              colorBoton,
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _construirBotonCuba(context, colorBoton),
                        const SizedBox(height: 15),
                        _construirBotonExtranjero(context, colorBoton),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),

                Text(
                  'Para donaciones internacionales, te contactaremos por correo para coordinar el método más seguro.',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 11.5,
                      grande: 13.5,
                    ),
                    color:
                        AppBarTheme.of(context).foregroundColor ??
                        scheme.onSurface,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
