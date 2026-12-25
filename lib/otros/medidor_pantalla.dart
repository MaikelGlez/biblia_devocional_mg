import 'package:flutter/widgets.dart';

/// Reúne las mediciones y los criterios de adaptación de la interfaz.
///
/// La idea es que los distintos diálogos, menús y pantallas de la aplicación
/// consulten esta clase en lugar de repetir comprobaciones con MediaQuery.
///
/// Todos los tamaños que devuelve Flutter aquí son píxeles lógicos, no
/// píxeles físicos del monitor o del teléfono.
class MedidorPantalla {
  MedidorPantalla._(); // Esta clase solo ofrece métodos estáticos.

  /// A partir de este lado corto consideramos que hay una pantalla grande.
  ///
  /// Se utiliza el lado más corto y no solamente el ancho porque un móvil
  /// puede girarse horizontalmente. De esta manera, un teléfono no pasa a
  /// considerarse una pantalla grande solo por estar girado.
  ///
  /// 600 px lógicos es un punto de corte habitual para diseños adaptables.
  static const double anchoMinimoPantallaGrande = 600;

  /// Devuelve el tamaño disponible de la pantalla en píxeles lógicos.
  static Size tamano(BuildContext context) {
    return MediaQuery.sizeOf(context);
  }

  /// Indica si la pantalla es grande SIN requerir un [BuildContext].
  ///
  /// Útil en `main()` o en cargas previas a `runApp()`, cuando aún no existe
  /// el árbol de widgets. Usa la primera vista disponible del PlatformDispatcher.
  ///
  /// Requiere que `WidgetsFlutterBinding.ensureInitialized()` se haya llamado
  /// antes (SharedPreferences también lo necesita, así que en la práctica ya
  /// está garantizado).
  static bool esPantallaGrandeSinContexto() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return false;
    final view = views.first;
    final size = view.physicalSize / view.devicePixelRatio;
    final ladoCorto = size.width < size.height ? size.width : size.height;
    return ladoCorto >= anchoMinimoPantallaGrande;
  }

  /// Devuelve el lado más corto de la pantalla.
  ///
  /// En un móvil suele ser el ancho cuando está vertical y la altura cuando
  /// está horizontal. Esto permite clasificarlo igual en ambas posiciones.
  static double ladoCorto(BuildContext context) {
    final size = tamano(context);
    return size.width < size.height ? size.width : size.height;
  }

  /// Devuelve el lado más largo de la pantalla.
  static double ladoLargo(BuildContext context) {
    final size = tamano(context);
    return size.width > size.height ? size.width : size.height;
  }

  /// Indica si el espacio disponible corresponde a una pantalla grande.
  ///
  /// Por ejemplo: una tablet grande, un portátil o un monitor de PC.
  static bool esPantallaGrande(BuildContext context) {
    return ladoCorto(context) >= anchoMinimoPantallaGrande;
  }

  /// Indica si el espacio disponible corresponde a una pantalla móvil.
  ///
  /// Es el criterio inverso a [esPantallaGrande]. Un móvil sigue siendo móvil
  /// aunque se coloque en posición horizontal.
  static bool esPantallaMovil(BuildContext context) {
    return !esPantallaGrande(context);
  }

  /// Indica si la pantalla está en posición horizontal.
  ///
  /// Esta comprobación es independiente de si el dispositivo es móvil o PC.
  static bool esHorizontal(BuildContext context) {
    final size = tamano(context);
    return size.width > size.height;
  }

  /// Indica si la pantalla está en posición vertical o cuadrada.
  static bool esVertical(BuildContext context) {
    return !esHorizontal(context);
  }

  /// Devuelve el ancho disponible de la pantalla.
  static double ancho(BuildContext context) {
    return tamano(context).width;
  }

  /// Devuelve el alto disponible de la pantalla.
  static double alto(BuildContext context) {
    return tamano(context).height;
  }

  /// Devuelve el espacio vertical que queda después de descontar el teclado.
  ///
  /// Es especialmente útil para calcular la altura máxima de diálogos que
  /// contienen campos de texto.
  static double altoDisponible(BuildContext context) {
    final alturaPantalla = alto(context);
    final alturaTeclado = MediaQuery.viewInsetsOf(context).bottom;
    return (alturaPantalla - alturaTeclado)
        .clamp(0.0, alturaPantalla)
        .toDouble();
  }

  /// Permite elegir un valor distinto según el tipo de pantalla.
  ///
  /// Ejemplo para un tamaño de letra:
  ///
  /// ```dart
  /// fontSize: MedidorPantalla.valorAdaptable(
  ///   context,
  ///   movil: 16,
  ///   grande: 20,
  /// ),
  /// ```
  ///
  /// De esta forma se conservan los valores del móvil y se puede aumentar
  /// el tamaño en PC sin repetir la condición en cada widget.
  static double valorAdaptable(
    BuildContext context, {
    required double movil,
    required double grande,
  }) {
    return esPantallaGrande(context) ? grande : movil;
  }

  /// Calcula un ancho máximo para un diálogo según el tipo de pantalla.
  ///
  /// En móviles se deja que el diálogo aproveche el ancho disponible; en
  /// pantallas grandes se limita para que no quede excesivamente extendido.
  /// Los valores son orientativos y cada diálogo puede personalizarlos.
  static double anchoMaximoDialogo(
    BuildContext context, {
    double movil = 480,
    double grande = 720,
  }) {
    return esPantallaGrande(context) ? grande : movil;
  }
}
