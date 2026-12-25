import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tamaño de letra mínimo y máximo permitidos (en puntos lógicos).
const double tamanoLetraMinimo = 12.0;
const double tamanoLetraMaximo = 48.0;

/// Paso de incremento/decremento en la pantalla de configuración.
const double tamanoLetraPaso = 1.0;

/// Tamaño por defecto en móviles (primera ejecución, sin valor guardado).
const double tamanoLetraPorDefectoMovil = 20.0;

/// Tamaño por defecto en pantallas grandes (PC, tablet grande).
const double tamanoLetraPorDefectoGrande = 22.0;

/// Estado global del tamaño de letra de los versículos.
///
/// Se inicializa con el valor de móvil; [cargarTamanoLetraDesdePrefs] lo
/// ajustará al valor guardado o al defecto según el tamaño de pantalla real.
final ValueNotifier<double> tamanoLetraNotifier = ValueNotifier(
  tamanoLetraPorDefectoMovil,
);

/// Carga el tamaño de letra guardado en SharedPreferences.
///
/// Si no hay valor guardado (primera ejecución), elige el defecto según el
/// tamaño de pantalla actual: 20 en móvil, 25 en pantalla grande.
///
/// Llama a esto en `main()` antes de `runApp`.
Future<void> cargarTamanoLetraDesdePrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final valor = prefs.getDouble('tamano_letra');

  if (valor != null) {
    tamanoLetraNotifier.value = valor.clamp(
      tamanoLetraMinimo,
      tamanoLetraMaximo,
    );
    return;
  }

  tamanoLetraNotifier.value = MedidorPantalla.esPantallaGrandeSinContexto()
      ? tamanoLetraPorDefectoGrande
      : tamanoLetraPorDefectoMovil;
}

/// Guarda el tamaño de letra en SharedPreferences.
Future<void> guardarTamanoLetraEnPrefs(double valor) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble('tamano_letra', valor);
}
