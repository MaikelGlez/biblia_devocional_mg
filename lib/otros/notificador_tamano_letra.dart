import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tamaño de letra mínimo y máximo permitidos (en puntos lógicos).
const double tamanoLetraMinimo = 12.0;
const double tamanoLetraMaximo = 48.0;

/// Tamaño de letra por defecto en el primer arranque.
const double tamanoLetraPorDefecto = 20.0;

/// Paso de incremento/decremento en la pantalla de configuración.
const double tamanoLetraPaso = 1.0;

/// Estado global del tamaño de letra de los versículos.
final ValueNotifier<double> tamanoLetraNotifier = ValueNotifier(
  tamanoLetraPorDefecto,
);

/// Carga el tamaño de letra guardado en SharedPreferences.
/// Llama a esto en main() antes de runApp.
Future<void> cargarTamanoLetraDesdePrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final valor = prefs.getDouble('tamano_letra');
  if (valor != null) {
    tamanoLetraNotifier.value = valor.clamp(
      tamanoLetraMinimo,
      tamanoLetraMaximo,
    );
  }
}

/// Guarda el tamaño de letra en SharedPreferences.
Future<void> guardarTamanoLetraEnPrefs(double valor) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble('tamano_letra', valor);
}
