import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:flutter/material.dart';

class DialogoAcercaDe extends StatelessWidget {
  const DialogoAcercaDe({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Tamaño disponible real de la pantalla (se actualiza solo cuando cambia).
    final size = MedidorPantalla.tamano(context);
    final isLandscape = MedidorPantalla.esHorizontal(context);
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);

    // ---------------------------------------------------------------
    // Padding HORIZONTAL calculado en función del ANCHO disponible.
    //   - Portrait:  10% del ancho en el cálculo base
    //   - Landscape: 10% del ancho en el cálculo base
    // Se limita entre 12 y 240 px para evitar valores absurdos en tablets.
    // ---------------------------------------------------------------
    final double horizontalInset =
        (isLandscape ? size.width * 0.1 : size.width * 0.1).clamp(12.0, 240.0);

    // Padding VERTICAL calculado en función del ALTO disponible.
    //   - Portrait:  3% del alto   (~20 px en móviles)
    //   - Landscape: 6% del alto   (~25 px en móviles tumbados)
    // Se limita entre 12 y 120 px.
    // ---------------------------------------------------------------
    final double verticalInset =
        (isLandscape ? size.height * 0.06 : size.height * 0.03).clamp(
          12.0,
          120.0,
        );

    // <-- AJUSTAR: ancho máximo del diálogo en PC/pantallas grandes
    final double anchoMaximo = MedidorPantalla.anchoMaximoDialogo(
      context,
      movil: double.infinity,
      grande: 460,
    );

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: horizontalInset,
        vertical: verticalInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: SingleChildScrollView(
          child: Padding(
            // Padding interno del contenido (independiente del anterior).
            padding: EdgeInsets.fromLTRB(
              esPantallaGrande ? 24 : 15,
              esPantallaGrande ? 18 : 10,
              esPantallaGrande ? 24 : 15,
              esPantallaGrande ? 14 : 3,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book,
                  size: MedidorPantalla.valorAdaptable(
                    context,
                    movil: 36,
                    grande: 44,
                  ),
                  color: scheme.primary,
                ),
                const SizedBox(height: 16),

                Text(
                  'Biblia devocional MG',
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
                const SizedBox(height: 8),

                Text(
                  'Versión 1.0.0',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 15,
                      grande: 17,
                    ),
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),

                Text(
                  'Una aplicación diseñada para acercarte a la Palabra '
                  'de Dios de una manera sencilla, rápida y sin distracciones.',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 16,
                      grande: 18.5,
                    ),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),

                Text(
                  'Desarrollado por Maikel González Guadarrama',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 13,
                      grande: 15,
                    ),
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
