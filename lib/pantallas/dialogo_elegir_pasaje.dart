import 'package:biblia_devocional_mg/otros/repositorio_biblia.dart';
import 'package:flutter/material.dart';

enum _PasoSeleccion { libros, capitulos, versiculos }

class PasajeSeleccionado {
  final LibroBiblia libro;
  final CapituloBiblia capitulo;
  final VersiculoBiblia versiculo;

  const PasajeSeleccionado({
    required this.libro,
    required this.capitulo,
    required this.versiculo,
  });
}

/// Diálogo flotante reutilizable que guía al usuario en el mismo modal:
/// 1) Dos columnas de libros (AT y NT) -> 2) Cuadrícula compacta de capítulos
/// -> 3) Cuadrícula compacta de versículos.
class DialogoElegirPasaje extends StatefulWidget {
  final String tituloInicial;

  const DialogoElegirPasaje({super.key, this.tituloInicial = 'Libros'});

  @override
  State<DialogoElegirPasaje> createState() => _DialogoElegirPasajeState();
}

class _DialogoElegirPasajeState extends State<DialogoElegirPasaje> {
  static const int _cantidadLibrosAntiguoTestamento = 39;
  static const double _anchoMinimoDialogo = 280; // minWidth interno de Dialog
  static const double _paddingHorizontalDialogo = 16; // 8 + 8 del Padding
  static const double _anchoSeparadorColumnas = 13; // 6 + 1 + 6
  static const double _paddingHorizontalTexto = 8; // 4 + 4 por columna
  static const double _margenSeguridad = 4; // evita truncamientos por redondeo

  // =========================================================================
  // AJUSTES PARA PANTALLAS GRANDES (PC / TABLET / EMULADOR EXPANDIBLE)
  // En móviles (< 600 px de ancho) se conservan los valores originales.
  // =========================================================================
  static const double _umbralPantallaGrande = 600.0;
  static const double _tamanoLibroMovil = 13.0;
  static const double _tamanoLibroPantallaGrande =
      16.0; // <-- AJUSTAR: letra libros en PC/tablet
  static const double _tamanoTestamentoMovil = 18.0;
  static const double _tamanoTestamentoPantallaGrande =
      20.0; // <-- AJUSTAR: "AT" y "NT" en PC/tablet
  static const double _factorAltoMaximoPantallaGrande =
      0.80; // <-- AJUSTAR: alto máx. del diálogo (0.70 en móvil)
  static const double _factorAnchoExtraPantallaGrande =
      1.08; // <-- AJUSTAR: holgura extra del ancho en PC/tablet

  late final Future<List<LibroBiblia>> _futuroLibros;

  _PasoSeleccion _pasoActual = _PasoSeleccion.libros;
  LibroBiblia? _libroSeleccionado;
  CapituloBiblia? _capituloSeleccionado;

  @override
  void initState() {
    super.initState();
    _futuroLibros = RepositorioBiblia.instancia.obtenerLibros();
  }

  bool _esPantallaGrande(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= _umbralPantallaGrande;
  }

  // ---------------- Utilidades de medición ----------------

  /// Devuelve el estilo EXACTO con el que se renderiza el Text de los libros.
  /// Importante: `Text` aplica `DefaultTextStyle.of(context).style.merge(...)`,
  /// por eso lo replicamos aquí para que TextPainter mida lo mismo que se ve.
  TextStyle _estiloLibro(BuildContext context) {
    final tamanoLetra = _esPantallaGrande(context)
        ? _tamanoLibroPantallaGrande
        : _tamanoLibroMovil;

    return DefaultTextStyle.of(context).style.merge(
      TextStyle(
        fontSize: tamanoLetra,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  double _anchoMaxTexto(
    List<LibroBiblia> libros,
    TextStyle estilo,
    BuildContext context,
  ) {
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: MediaQuery.textScalerOf(context),
    );
    double max = 0;
    for (final libro in libros) {
      tp.text = TextSpan(text: libro.nombre, style: estilo);
      tp.layout();
      if (tp.width > max) max = tp.width;
    }
    return max;
  }

  ({List<LibroBiblia> at, List<LibroBiblia> nt}) _dividirTestamentos(
    List<LibroBiblia> libros,
  ) {
    final corte = libros.length >= _cantidadLibrosAntiguoTestamento
        ? _cantidadLibrosAntiguoTestamento
        : (libros.length / 2).ceil();
    return (at: libros.sublist(0, corte), nt: libros.sublist(corte));
  }

  double _calcularAnchoDialogo(List<LibroBiblia> libros, BuildContext context) {
    final estilo = _estiloLibro(context);
    final partes = _dividirTestamentos(libros);
    final anchoAT = _anchoMaxTexto(partes.at, estilo, context);
    final anchoNT = _anchoMaxTexto(partes.nt, estilo, context);
    double total =
        anchoAT +
        anchoNT +
        _paddingHorizontalTexto * 2 + // 4+4 a cada columna
        _anchoSeparadorColumnas +
        _paddingHorizontalDialogo +
        _margenSeguridad;

    if (_esPantallaGrande(context)) {
      total *= _factorAnchoExtraPantallaGrande;
    }

    return total < _anchoMinimoDialogo ? _anchoMinimoDialogo : total;
  }

  // ---------------- Navegación ----------------

  String _obtenerTituloEncabezado() {
    switch (_pasoActual) {
      case _PasoSeleccion.libros:
        return widget.tituloInicial;
      case _PasoSeleccion.capitulos:
        return 'Capítulos';
      case _PasoSeleccion.versiculos:
        return 'Versículos';
    }
  }

  void _retroceder() {
    setState(() {
      if (_pasoActual == _PasoSeleccion.versiculos) {
        _pasoActual = _PasoSeleccion.capitulos;
        _capituloSeleccionado = null;
      } else if (_pasoActual == _PasoSeleccion.capitulos) {
        _pasoActual = _PasoSeleccion.libros;
        _libroSeleccionado = null;
      }
    });
  }

  void _seleccionarLibro(LibroBiblia libro) {
    setState(() {
      _libroSeleccionado = libro;
      _capituloSeleccionado = null;
      _pasoActual = _PasoSeleccion.capitulos;
    });
  }

  void _seleccionarCapitulo(CapituloBiblia capitulo) {
    setState(() {
      _capituloSeleccionado = capitulo;
      _pasoActual = _PasoSeleccion.versiculos;
    });
  }

  void _seleccionarVersiculo(VersiculoBiblia versiculo) {
    if (_libroSeleccionado == null || _capituloSeleccionado == null) return;
    Navigator.of(context).pop(
      PasajeSeleccionado(
        libro: _libroSeleccionado!,
        capitulo: _capituloSeleccionado!,
        versiculo: versiculo,
      ),
    );
  }

  // ---------------- Widgets ----------------

  Widget _construirEncabezado(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final esPasoLibros = _pasoActual == _PasoSeleccion.libros;
    final estiloTitulo = Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
      color: scheme.primary,
      // <-- AJUSTAR: descomenta o cambia headlineSmall / fontSize si quieres el título del diálogo más grande en PC
      fontSize: _esPantallaGrande(context) ? 23 : null,
    );

    return Row(
      children: [
        if (!esPasoLibros)
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Volver',
            visualDensity: VisualDensity.compact,
            onPressed: _retroceder,
          ),
        Expanded(
          child: Text(
            _obtenerTituloEncabezado(),
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: estiloTitulo,
          ),
        ),
        if (!esPasoLibros)
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Cerrar',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.of(context).pop(),
          ),
      ],
    );
  }

  Widget _construirColumnaLibros({
    required BuildContext context,
    required List<LibroBiblia> libros,
  }) {
    final estilo = _estiloLibro(context);
    final paddingVerticalItem = _esPantallaGrande(context)
        ? 5.0
        : 3.0; // <-- AJUSTAR: separación vertical entre libros en PC

    return ListView.builder(
      itemCount: libros.length,
      itemBuilder: (context, index) {
        final libro = libros[index];
        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _seleccionarLibro(libro),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _paddingHorizontalTexto / 2, // 4
              vertical: paddingVerticalItem,
            ),
            // FittedBox: si por redondeo faltara 1px, reduce en vez de "…"
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                libro.nombre,
                maxLines: 1,
                softWrap: false,
                style: estilo,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _construirDosColumnasLibros(
    BuildContext context,
    List<LibroBiblia> libros,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final colorTestamento = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB57B4C)
        : const Color(0xFF4E342E);

    final tamanoTestamento = _esPantallaGrande(context)
        ? _tamanoTestamentoPantallaGrande
        : _tamanoTestamentoMovil;

    final partes = _dividirTestamentos(libros);
    final estilo = _estiloLibro(context);

    // Ancho natural que necesita cada columna (texto + padding interno)
    final anchoAT =
        _anchoMaxTexto(partes.at, estilo, context) + _paddingHorizontalTexto;
    final anchoNT =
        _anchoMaxTexto(partes.nt, estilo, context) + _paddingHorizontalTexto;

    // Flex proporcional al ancho natural. `ceil` evita perder fracciones.
    // El +1 garantiza que ninguno quede en 0 si midiera 0 (lista vacía).
    final flexAT = anchoAT.ceil().clamp(1, 1 << 20);
    final flexNT = anchoNT.ceil().clamp(1, 1 << 20);

    return Column(
      children: [
        // Encabezado AT / NT proporcional a las columnas reales
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Expanded(
                flex: flexAT,
                child: Text(
                  'AT',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorTestamento,
                    fontSize: tamanoTestamento,
                  ),
                ),
              ),
              const SizedBox(width: _anchoSeparadorColumnas),
              Expanded(
                flex: flexNT,
                child: Text(
                  'NT',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorTestamento,
                    fontSize: tamanoTestamento,
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
        const SizedBox(height: 5),
        // Columnas: Expanded (tight) → el sobrante se reparte proporcionalmente
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: flexAT,
                child: _construirColumnaLibros(
                  context: context,
                  libros: partes.at,
                ),
              ),
              SizedBox(
                width: _anchoSeparadorColumnas,
                child: Center(
                  child: VerticalDivider(
                    width: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ),
              Expanded(
                flex: flexNT,
                child: _construirColumnaLibros(
                  context: context,
                  libros: partes.nt,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Cuadrícula compacta que llena el ancho disponible con celdas numeradas
  /// una tras otra sin desperdiciar espacio.
  Widget _construirCuadriculaCompacta({
    required BuildContext context,
    required int totalElementos,
    required String Function(int index) etiqueta,
    required void Function(int index) alPulsar,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return GridView.builder(
      shrinkWrap: true,
      itemCount: totalElementos,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 44,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        return Material(
          color: esOscuro ? const Color(0xFF3A3A3C) : const Color(0xFF825515),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => alPulsar(index),
            child: Center(
              child: Text(
                etiqueta(index),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: esOscuro ? scheme.secondary : scheme.onPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _construirContenidoPaso(
    BuildContext context,
    List<LibroBiblia> libros,
  ) {
    switch (_pasoActual) {
      case _PasoSeleccion.libros:
        return _construirDosColumnasLibros(context, libros);

      case _PasoSeleccion.capitulos:
        final capitulos = _libroSeleccionado?.capitulos ?? const [];
        return _construirCuadriculaCompacta(
          context: context,
          totalElementos: capitulos.length,
          etiqueta: (i) => '${capitulos[i].numero}',
          alPulsar: (i) => _seleccionarCapitulo(capitulos[i]),
        );

      case _PasoSeleccion.versiculos:
        final versiculos = _capituloSeleccionado?.versiculos ?? const [];
        return _construirCuadriculaCompacta(
          context: context,
          totalElementos: versiculos.length,
          etiqueta: (i) => '${versiculos[i].versiculo}',
          alPulsar: (i) => _seleccionarVersiculo(versiculos[i]),
        );
    }
  }

  Widget _construirCuerpo(
    BuildContext context,
    AsyncSnapshot<List<LibroBiblia>> snapshot,
  ) {
    final scheme = Theme.of(context).colorScheme;

    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.hasError) {
      return Text(
        'Error al cargar valera.json: ${snapshot.error}',
        style: TextStyle(color: scheme.error),
      );
    }
    final libros = snapshot.data ?? const <LibroBiblia>[];
    if (libros.isEmpty) {
      return const Text('No hay libros disponibles.');
    }
    return _construirContenidoPaso(context, libros);
  }

  @override
  Widget build(BuildContext context) {
    final tamanioPantalla = MediaQuery.sizeOf(context);
    final double anchoMaxPantalla = tamanioPantalla.width - 20;
    final double factorAltoMaximo = _esPantallaGrande(context)
        ? _factorAltoMaximoPantallaGrande
        : 0.70;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: FutureBuilder<List<LibroBiblia>>(
        future: _futuroLibros,
        builder: (context, snapshot) {
          final libros = snapshot.data ?? const <LibroBiblia>[];
          final double anchoCalculado = libros.isEmpty
              ? _anchoMinimoDialogo
              : _calcularAnchoDialogo(libros, context);
          final double anchoFinal = anchoCalculado > anchoMaxPantalla
              ? anchoMaxPantalla
              : anchoCalculado;

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: anchoFinal,
              maxHeight: tamanioPantalla.height * factorAltoMaximo,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _construirEncabezado(context),
                  const SizedBox(height: 1),
                  Flexible(child: _construirCuerpo(context, snapshot)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
