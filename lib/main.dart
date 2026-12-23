import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:biblia_devocional_mg/otros/notificador_rojo.dart';
import 'package:biblia_devocional_mg/otros/notificador_tamano_letra.dart';
import 'package:biblia_devocional_mg/otros/tema.dart';
import 'package:biblia_devocional_mg/otros/theme_notifier.dart';
import 'package:biblia_devocional_mg/pantallas/pantalla_inicio.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final String? temaGuardado = prefs.getString('tema_app');

  if (temaGuardado == 'light') themeNotifier.value = ThemeMode.light;
  if (temaGuardado == 'dark') themeNotifier.value = ThemeMode.dark;

  await cargarRojoDesdePrefs();
  await cargarTamanoLetraDesdePrefs();

  runApp(const BibliaDevocionalMG());
}

class BibliaDevocionalMG extends StatelessWidget {
  const BibliaDevocionalMG({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Biblia devocional MG',
          theme: construirTema(Brightness.light),
          darkTheme: construirTema(Brightness.dark),
          themeMode: currentMode,
          home: const PantallaDeInicio(),
        );
      },
    );
  }
}
