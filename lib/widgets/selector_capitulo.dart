import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/widgets/mi_boton_icono.dart';
import 'package:flutter/material.dart';

class SelectorCapitulo extends StatelessWidget {
  final String etiqueta;
  final VoidCallback alAnterior;
  final VoidCallback alSiguiente;
  final bool compacto;

  const SelectorCapitulo({
    super.key,
    required this.etiqueta,
    required this.alAnterior,
    required this.alSiguiente,
    this.compacto = false,
  });

  static bool debeIrDebajoDeAppBar(BuildContext context) {
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final esHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return !esPantallaGrande && !esHorizontal;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MiBotonIcono(
          icono: Icons.chevron_left,
          tooltip: 'Capítulo anterior',
          color: scheme.onSurfaceVariant,
          alPulsar: alAnterior,
        ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Text(
              etiqueta,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style:
                  (compacto
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.titleLarge)
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
            ),
          ),
        ),
        MiBotonIcono(
          icono: Icons.chevron_right,
          tooltip: 'Capítulo siguiente',
          color: scheme.onSurfaceVariant,
          alPulsar: alSiguiente,
        ),
      ],
    );
  }
}

class BarraCapituloDebajoAppBar extends StatelessWidget {
  final String? etiqueta;
  final VoidCallback alAnterior;
  final VoidCallback alSiguiente;

  const BarraCapituloDebajoAppBar({
    super.key,
    required this.etiqueta,
    required this.alAnterior,
    required this.alSiguiente,
  });

  @override
  Widget build(BuildContext context) {
    if (etiqueta == null || !SelectorCapitulo.debeIrDebajoDeAppBar(context)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Center(
        child: SelectorCapitulo(
          etiqueta: etiqueta!,
          alAnterior: alAnterior,
          alSiguiente: alSiguiente,
          compacto: true,
        ),
      ),
    );
  }
}
