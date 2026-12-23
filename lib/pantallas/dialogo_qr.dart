import 'package:material_ui/material_ui.dart';

class DialogoQR extends StatelessWidget {
  const DialogoQR({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: OrientationBuilder(
          builder: (context, orientation) {
            final bool esVertical = orientation == Orientation.portrait;

            return Flex(
              direction: esVertical ? Axis.vertical : Axis.horizontal,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --- IMAGEN DEL CÓDIGO QR OFICIAL DE TRANSFERMÓVIL ---
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        Colors.white, // Fondo blanco para el contraste del QR
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 220,
                      height: 220,
                      child: Image.asset(
                        'assets/qr_transfermovil.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  width: esVertical ? 0 : 20,
                  height: esVertical ? 20 : 0,
                ),

                // --- TEXTO INDICATIVO ---
                Text(
                  'Escanea desde Transfermóvil',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
