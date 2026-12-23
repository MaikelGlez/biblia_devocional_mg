import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mantenemos la clave para que no vuelva a salir
const String _claveBienvenida = 'bienvenida_inicial_vista_v10';

class DialogoBienvenida extends StatelessWidget {
  const DialogoBienvenida({super.key});

  static Future<void> mostrarSiEsPrimeraVez(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final yaVista = prefs.getBool(_claveBienvenida) ?? false;

    // Si ya se vio antes, no hacemos nada y salimos de la función.
    if (yaVista) return;
    if (!context.mounted) return;

    // =========================================================
    // Usamos 'await' para esperar a que el diálogo se cierre.
    // El diálogo se cerrará si tocan fuera (barrierDismissible por defecto es true)
    // o si presionan el botón de retroceso del teléfono.
    // =========================================================
    await showDialog<void>(
      context: context,
      // barrierDismissible: true permite cerrar tocando fuera del diálogo.
      barrierDismissible: true,
      builder: (_) => const DialogoBienvenida(),
    );

    // Cuando el usuario cierra el diálogo (de cualquier forma),
    // el código continúa aquí y guarda que ya lo vio.
    await prefs.setBool(_claveBienvenida, true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Como el PopScope se eliminó, el botón de retroceso ahora funciona por defecto.
    return Dialog(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromLTRB(15, 10, 15, 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              children: [
                // Primera frase: Color de texto normal
                Text(
                  'No hay tiempo mejor invertido que leer toda la Palabra de Dios.',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color:
                        (AppBarTheme.of(context).foregroundColor ??
                        scheme.onSurface),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Segunda frase: Color semilla (naranja) y negrita
                Text(
                  'Empieza hoy.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
