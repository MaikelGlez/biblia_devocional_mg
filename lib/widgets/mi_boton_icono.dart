import 'package:material_ui/material_ui.dart';

class MiBotonIcono extends StatelessWidget {
  final IconData icono;
  final VoidCallback alPulsar;
  final String? tooltip;
  final Color? color; // <-- NUEVO: Color opcional

  const MiBotonIcono({
    super.key,
    required this.icono,
    required this.alPulsar,
    this.tooltip,
    this.color, // <-- NUEVO
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icono, color: color), // <-- APLICAMOS EL COLOR AQUÍ
      onPressed: alPulsar,
      tooltip: tooltip,
    );
  }
}
