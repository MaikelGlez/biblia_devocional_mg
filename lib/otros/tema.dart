import 'package:material_ui/material_ui.dart';

// 1. Color semilla
final Color colorSemilla = const Color.fromARGB(255, 197, 130, 30);

// =========================================================================
// HELPERS DE COLOR (a nivel de archivo, importables desde cualquier pantalla)
// =========================================================================

/// Color de TEXTO para todo lo que se dibuja sobre el mismo fondo que la AppBar:
/// AppBar, diálogos, menús de configuración, etc.
/// Coincide con el color del texto "Biblia devocional".
Color colorTextoSobreFondoOscuro(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFE9E9E9) // ← igual que en AppBar
    : Theme.of(context).colorScheme.onSurface; // ← igual que en AppBar

/// Color de TEXTO para los versículos (fondo distinto al de la AppBar).
Color colorTextoVersiculo(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFCBCBCB) // ← tu color en oscuro
    : Colors.black; // ← negro en claro

// =========================================================================
// TEMA
// =========================================================================
ThemeData construirTema(Brightness brightness) {
  final bool esOscuro = brightness == Brightness.dark;

  final scheme = ColorScheme.fromSeed(
    seedColor: colorSemilla,
    brightness: brightness,
  );

  // Fondo compartido por AppBar y diálogos
  final Color colorFondoFlotantes = esOscuro
      ? const Color(0xFF2A2A2A)
      : scheme.surfaceContainerHigh;

  // Color principal de texto/primer plano de la AppBar (AppBarTheme.foregroundColor)
  final Color colorPrimerPlanoAppBar = esOscuro
      ? const Color(0xFFCBCBCB)
      : scheme.onSurface;

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,

    scaffoldBackgroundColor: esOscuro ? const Color(0xFF121212) : Colors.white,

    appBarTheme: AppBarTheme(
      backgroundColor: colorFondoFlotantes,
      foregroundColor: colorPrimerPlanoAppBar,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: colorFondoFlotantes,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 8,
    ),

    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: esOscuro ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorPrimerPlanoAppBar.withValues(alpha: 0.24),
        ),
      ),
      textStyle: TextStyle(
        color: colorPrimerPlanoAppBar,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: esOscuro ? Colors.white : Colors.black,
        splashFactory: NoSplash.splashFactory,
        overlayColor: Colors.transparent,
        elevation: 0,
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(scheme.onSurfaceVariant),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        backgroundColor: WidgetStateProperty.all(Colors.transparent),
      ),
    ),

    cardTheme: CardThemeData(
      color: esOscuro
          ? const Color(0xFF1E1E1E)
          : scheme.surfaceContainerHighest,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: esOscuro ? const Color(0xFF1E1E1E) : Colors.grey.shade200,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
  );
}
