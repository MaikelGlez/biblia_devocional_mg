import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/widgets/mi_boton_icono.dart';
import 'package:material_ui/material_ui.dart';

class SelectorCapitulo extends StatelessWidget {
  final String etiqueta;
  final VoidCallback alAnterior;
  final VoidCallback alSiguiente;
  final VoidCallback? alTocarEtiqueta;
  final bool compacto;

  const SelectorCapitulo({
    super.key,
    required this.etiqueta,
    required this.alAnterior,
    required this.alSiguiente,
    this.alTocarEtiqueta,
    this.compacto = false,
  });

  static bool debeIrDebajoDeAppBar(BuildContext context) {
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final esHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return !esPantallaGrande && !esHorizontal;
  }

  Widget _construirEtiqueta(BuildContext context, ColorScheme scheme) {
    final texto = Text(
      etiqueta,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
    );

    if (alTocarEtiqueta == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0),
        child: texto,
      );
    }

    return Tooltip(
      message: 'Fijar capítulo',
      child: InkWell(
        onTap: alTocarEtiqueta,
        // Sin honda expansiva ni resaltado: aspecto idéntico al texto plano
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        child: texto,
      ),
    );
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
        Flexible(child: _construirEtiqueta(context, scheme)),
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
  final VoidCallback? alTocarEtiqueta;

  const BarraCapituloDebajoAppBar({
    super.key,
    required this.etiqueta,
    required this.alAnterior,
    required this.alSiguiente,
    this.alTocarEtiqueta,
  });

  @override
  Widget build(BuildContext context) {
    if (etiqueta == null || !SelectorCapitulo.debeIrDebajoDeAppBar(context)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: Colors.transparent,
      // Espaciado de barra nombre del libro
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 0),
      child: Center(
        child: SelectorCapitulo(
          etiqueta: etiqueta!,
          alAnterior: alAnterior,
          alSiguiente: alSiguiente,
          alTocarEtiqueta: alTocarEtiqueta,
          compacto: true,
        ),
      ),
    );
  }
}
