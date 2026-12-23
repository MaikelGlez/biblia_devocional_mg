import 'package:material_ui/material_ui.dart';

class BotonTextoConCuerpo extends StatelessWidget {
  final Widget child; // Acepta cualquier widget, no solo un String
  final VoidCallback onTap;

  const BotonTextoConCuerpo({
    super.key,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool esOscuro = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          // AQUÍ ESTÁN LOS NUEVOS COLORES (Iguales a los de _ChipCitaFijada)
          color: esOscuro ? const Color(0xFF3A3A3C) : const Color(0xFF825515),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(child: child),
      ),
    );
  }
}
