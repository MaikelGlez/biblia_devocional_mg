import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Estado global de "palabras de Cristo en rojo".
final ValueNotifier<bool> rojoNotifier = ValueNotifier<bool>(true);

Future<void> cargarRojoDesdePrefs() async {
  final prefs = await SharedPreferences.getInstance();
  rojoNotifier.value = prefs.getBool('mostrar_rojo') ?? true;
}

Future<void> guardarRojoEnPrefs(bool valor) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('mostrar_rojo', valor);
}
