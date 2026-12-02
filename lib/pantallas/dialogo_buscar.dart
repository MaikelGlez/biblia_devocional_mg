import 'dart:async';

import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/otros/repositorio_biblia.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_elegir_pasaje.dart';
import 'package:flutter/material.dart';

class DialogoBuscar extends StatefulWidget {
  const DialogoBuscar({super.key});

  @override
  State<DialogoBuscar> createState() => _DialogoBuscarState();
}

class _ResultadoBusqueda {
  final PasajeSeleccionado pasaje;
  final int frecuenciaTotal;

  const _ResultadoBusqueda({
    required this.pasaje,
    required this.frecuenciaTotal,
  });

  int compararCon(_ResultadoBusqueda otro) {
    return otro.frecuenciaTotal.compareTo(frecuenciaTotal);
  }
}

class _DialogoBuscarState extends State<DialogoBuscar> {
  static const int _limiteResultadosMostrados = 150;

  final TextEditingController _controladorBusqueda = TextEditingController();
  late final Future<List<LibroBiblia>> _futuroLibros;

  Timer? _debounce;
  String _consultaActual = '';
  List<String> _palabrasBusqueda = const [];
  List<_ResultadoBusqueda> _resultados = const [];
  int _totalCoincidencias = 0;

  @override
  void initState() {
    super.initState();
    _futuroLibros = RepositorioBiblia.instancia.obtenerLibros();
    _futuroLibros.then((libros) {
      if (!mounted || _consultaActual.trim().isEmpty) return;
      _ejecutarBusqueda(_consultaActual, libros);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controladorBusqueda.dispose();
    super.dispose();
  }

  String _normalizarCaracter(String ch) {
    switch (ch.toLowerCase()) {
      case 'á':
      case 'à':
      case 'ä':
      case 'â':
        return 'a';
      case 'é':
      case 'è':
      case 'ë':
      case 'ê':
        return 'e';
      case 'í':
      case 'ì':
      case 'ï':
      case 'î':
        return 'i';
      case 'ó':
      case 'ò':
      case 'ö':
      case 'ô':
        return 'o';
      case 'ú':
      case 'ù':
      case 'ü':
      case 'û':
        return 'u';
      case 'ñ':
        return 'n';
      default:
        return ch.toLowerCase();
    }
  }

  String _normalizarTexto(String texto) {
    final buffer = StringBuffer();
    var espacioAnterior = false;

    for (final rune in texto.runes) {
      final ch = String.fromCharCode(rune);
      final norm = _normalizarCaracter(ch);
      final esAlfanumerico = RegExp(
        r'[a-z0-9]',
        caseSensitive: false,
      ).hasMatch(norm);

      if (esAlfanumerico) {
        buffer.write(norm);
        espacioAnterior = false;
      } else if (!espacioAnterior) {
        buffer.write(' ');
        espacioAnterior = true;
      }
    }

    return buffer.toString().trim();
  }

  int _contarOcurrencias(String textoNormalizado, String palabra) {
    if (palabra.isEmpty || textoNormalizado.isEmpty) return 0;
    var contador = 0;
    var inicio = 0;

    while (true) {
      final indice = textoNormalizado.indexOf(palabra, inicio);
      if (indice == -1) break;
      contador++;
      inicio = indice + palabra.length;
    }

    return contador;
  }

  void _alCambiarTexto(String valor, List<LibroBiblia> libros) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      _ejecutarBusqueda(valor, libros);
    });
  }

  void _ejecutarBusqueda(String consulta, List<LibroBiblia> libros) {
    final consultaLimpia = consulta.trim();
    final normalizada = _normalizarTexto(consultaLimpia);

    if (normalizada.isEmpty) {
      setState(() {
        _consultaActual = consultaLimpia;
        _palabrasBusqueda = const [];
        _resultados = const [];
        _totalCoincidencias = 0;
      });
      return;
    }

    final palabras = normalizada
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList();

    final candidatas = <_ResultadoBusqueda>[];

    for (final libro in libros) {
      for (final capitulo in libro.capitulos) {
        for (final versiculo in capitulo.versiculos) {
          final textoNormalizado = _normalizarTexto(versiculo.texto);
          var coincideTodas = true;
          var frecuenciaTotal = 0;

          for (final palabra in palabras) {
            final veces = _contarOcurrencias(textoNormalizado, palabra);
            if (veces == 0) {
              coincideTodas = false;
              break;
            }
            frecuenciaTotal += veces;
          }

          if (coincideTodas) {
            candidatas.add(
              _ResultadoBusqueda(
                pasaje: PasajeSeleccionado(
                  libro: libro,
                  capitulo: capitulo,
                  versiculo: versiculo,
                ),
                frecuenciaTotal: frecuenciaTotal,
              ),
            );
          }
        }
      }
    }

    candidatas.sort((a, b) => a.compararCon(b));

    setState(() {
      _consultaActual = consultaLimpia;
      _palabrasBusqueda = palabras;
      _totalCoincidencias = candidatas.length;
      _resultados = candidatas.take(_limiteResultadosMostrados).toList();
    });
  }

  TextSpan _construirTextoResaltado(
    BuildContext context,
    String textoOriginal,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final fontSize = MedidorPantalla.valorAdaptable(
      context,
      movil: 16.5,
      grande: 19.0,
    );

    final estiloBase = TextStyle(
      height: 1.4,
      color: scheme.onSurface,
      fontSize: fontSize,
    );

    if (_palabrasBusqueda.isEmpty || textoOriginal.isEmpty) {
      return TextSpan(text: textoOriginal, style: estiloBase);
    }

    final caracteresOriginales = textoOriginal.characters.toList();
    final normalizadosPorIndice = <String>[];
    final indicesOriginales = <int>[];

    for (var i = 0; i < caracteresOriginales.length; i++) {
      final norm = _normalizarCaracter(caracteresOriginales[i]);
      if (RegExp(r'[a-z0-9]', caseSensitive: false).hasMatch(norm)) {
        normalizadosPorIndice.add(norm);
        indicesOriginales.add(i);
      }
    }

    final textoPlanoNormalizado = normalizadosPorIndice.join();
    final resaltado = List<bool>.filled(caracteresOriginales.length, false);

    for (final palabra in _palabrasBusqueda) {
      if (palabra.isEmpty) continue;
      var inicio = 0;

      while (true) {
        final hallado = textoPlanoNormalizado.indexOf(palabra, inicio);
        if (hallado == -1) break;

        final fin = hallado + palabra.length;
        for (var k = hallado; k < fin && k < indicesOriginales.length; k++) {
          resaltado[indicesOriginales[k]] = true;
        }

        inicio = fin;
      }
    }

    final estiloResaltado = TextStyle(
      height: 1.4,
      fontWeight: FontWeight.bold,
      color: scheme.primary,
      fontSize: fontSize,
    );

    final spans = <TextSpan>[];
    var i = 0;
    while (i < caracteresOriginales.length) {
      final estaResaltado = resaltado[i];
      var j = i + 1;
      while (j < caracteresOriginales.length && resaltado[j] == estaResaltado) {
        j++;
      }

      final segmento = caracteresOriginales.sublist(i, j).join();
      spans.add(
        TextSpan(
          text: segmento,
          style: estaResaltado ? estiloResaltado : estiloBase,
        ),
      );
      i = j;
    }

    return TextSpan(children: spans, style: estiloBase);
  }

  Widget _construirEncabezado(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Text(
        'Buscar en el texto',
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: scheme.primary,
          fontSize: MedidorPantalla.valorAdaptable(
            context,
            movil: 22,
            grande: 26,
          ),
        ),
      ),
    );
  }

  Widget _construirListaResultados(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colorReferencia = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB57B4C)
        : const Color(0xFF4E342E);
    final tamanoReferencia = MedidorPantalla.valorAdaptable(
      context,
      movil: 15.5,
      grande: 18.0,
    );

    if (_consultaActual.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final alturaMinima = (constraints.maxHeight - 16)
              .clamp(0.0, double.infinity)
              .toDouble();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: alturaMinima),
              child: Center(
                child: Text(
                  'Escribe una o varias palabras para buscar en toda la Biblia.',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    // <-- AJUSTAR: tamaño del mensaje inicial ("Escribe una o varias palabras...")
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 12,
                      grande: 16,
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      );
    }

    if (_resultados.isEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Text(
            'No se encontraron versículos con "$_consultaActual".',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: MedidorPantalla.valorAdaptable(
                context,
                movil: 14,
                grande: 17,
              ),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    final avisoLimite = _totalCoincidencias > _limiteResultadosMostrados
        ? 'Mostrando los primeros $_limiteResultadosMostrados de $_totalCoincidencias resultados'
        : '$_totalCoincidencias ${_totalCoincidencias == 1 ? 'resultado' : 'resultados'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Text(
            avisoLimite,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontSize: MedidorPantalla.valorAdaptable(
                context,
                movil: 13,
                grande: 15.5,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: _resultados.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
            itemBuilder: (context, index) {
              final resultado = _resultados[index];
              final item = resultado.pasaje;
              final referencia =
                  '${item.libro.nombre} ${item.capitulo.numero}:${item.versiculo.versiculo}';

              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).pop(item),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        referencia,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: tamanoReferencia,
                          color: colorReferencia,
                        ),
                      ),
                      const SizedBox(height: 3),
                      RichText(
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        text: _construirTextoResaltado(
                          context,
                          item.versiculo.texto,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final tieneTeclado = viewInsets.bottom > 0;
    final isLandscape = MedidorPantalla.esHorizontal(context);
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);

    // Alto útil real = pantalla menos el teclado.
    final availableHeight = MedidorPantalla.altoDisponible(context);

    // En móvil horizontal con teclado y poco espacio, pasamos a pantalla completa.
    final esMuyBajo = !esPantallaGrande && isLandscape && availableHeight < 180;

    // En pantallas grandes (como Linux) o cuando hay teclado, evitamos ocupar
    // el 95% de toda la ventana para que no se vea desbordado o pegado.
    final double factorAlto = tieneTeclado
        ? (isLandscape ? 0.88 : 0.78)
        : (esPantallaGrande ? 0.76 : 0.78);

    // <-- AJUSTAR: alto máximo seguro descontando márgenes del Dialog
    final double maxHeightCalculado = (availableHeight * factorAlto)
        .clamp(160.0, (availableHeight - 48).clamp(160.0, double.infinity))
        .toDouble();

    final double maxWidthCalculado =
        MedidorPantalla.anchoMaximoDialogo(
              context,
              movil: isLandscape ? 720 : 480,
              grande: 680, // <-- AJUSTAR: ancho máximo del diálogo en PC/Linux
            )
            .clamp(
              240.0,
              (MedidorPantalla.ancho(context) - 32).clamp(
                240.0,
                double.infinity,
              ),
            )
            .toDouble();

    final contenido = FutureBuilder<List<LibroBiblia>>(
      future: _futuroLibros,
      builder: (context, snapshot) {
        final librosCargados = snapshot.data ?? const <LibroBiblia>[];

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isLandscape || esPantallaGrande) _construirEncabezado(context),
            if (!isLandscape || esPantallaGrande) const SizedBox(height: 6),

            TextField(
              controller: _controladorBusqueda,
              autofocus: true,
              maxLines: 1,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontSize: MedidorPantalla.valorAdaptable(
                  context,
                  movil: 13,
                  grande: 16.5,
                ),
              ),
              onChanged: (valor) => _alCambiarTexto(valor, librosCargados),
              decoration: InputDecoration(
                hintText: 'Ej. gracia fe paz',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: esPantallaGrande ? 10 : (isLandscape ? 8 : 6),
                ),
                prefixIcon: IconButton(
                  icon: const Icon(Icons.refresh),
                  iconSize: esPantallaGrande ? 22 : (isLandscape ? 20 : 24),
                  tooltip: 'Reiniciar búsqueda',
                  onPressed: () {
                    _controladorBusqueda.clear();
                    _alCambiarTexto('', librosCargados);
                  },
                ),
              ),
            ),

            SizedBox(height: esPantallaGrande ? 8 : (isLandscape ? 2 : 1)),

            Flexible(
              child:
                  snapshot.connectionState == ConnectionState.waiting &&
                      librosCargados.isEmpty
                  ? const SizedBox(
                      height: 80,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : snapshot.hasError && librosCargados.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      children: [
                        Text(
                          'Error al cargar valera.json: ${snapshot.error}',
                          style: TextStyle(color: scheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  : _construirListaResultados(context),
            ),
          ],
        );
      },
    );

    if (esMuyBajo) {
      return Dialog.fullscreen(
        child: Padding(
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
              child: contenido,
            ),
          ),
        ),
      );
    }

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: esPantallaGrande ? 32 : (isLandscape ? 8 : 40),
        vertical: esPantallaGrande ? 28 : (isLandscape ? 4 : 24),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidthCalculado,
          maxHeight: maxHeightCalculado,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            esPantallaGrande ? 20 : 16,
            esPantallaGrande ? 16 : (isLandscape ? 6 : 14),
            esPantallaGrande ? 20 : 16,
            esPantallaGrande ? 18 : (isLandscape ? 6 : 16),
          ),
          child: contenido,
        ),
      ),
    );
  }
}
