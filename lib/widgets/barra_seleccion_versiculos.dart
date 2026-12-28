import 'package:material_ui/material_ui.dart';

class BarraSeleccionVersiculos extends StatelessWidget {
  const BarraSeleccionVersiculos({
    super.key,
    required this.cantidadSeleccionados,
    required this.onCancelar,
    required this.onCopiar,
    required this.onFijar,
  });

  final int cantidadSeleccionados;
  final VoidCallback onCancelar;
  final VoidCallback onCopiar;
  final VoidCallback onFijar;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final etiquetaCantidad = cantidadSeleccionados == 1
        ? '1 verso'
        : '$cantidadSeleccionados versos';

    final estiloBoton = FilledButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Material(
      color: scheme.surfaceContainerHighest,
      elevation: 4,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              tooltip: 'Cancelar selección',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              padding: EdgeInsets.zero,
              onPressed: onCancelar,
            ),
            const SizedBox(width: 4),
            Text(
              etiquetaCantidad,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: onCopiar,
              icon: const Icon(Icons.copy, size: 16),
              label: const Text('Copiar', style: TextStyle(fontSize: 13)),
              style: estiloBoton,
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              onPressed: onFijar,
              icon: const Icon(Icons.push_pin, size: 16),
              label: const Text('Fijar', style: TextStyle(fontSize: 13)),
              style: estiloBoton,
            ),
          ],
        ),
      ),
    );
  }
}
