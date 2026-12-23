import 'package:biblia_devocional_mg/otros/utilidades_texto.dart';
import 'package:material_ui/material_ui.dart';

enum _TipoSegmento { normal, cursiva, rojo, tituloInline }

class _Segmento {
  final String texto;
  final _TipoSegmento tipo;
  const _Segmento(this.texto, this.tipo);
}

/// Renderiza un versículo con su número y con los tres tipos de marcadores
/// que usa el JSON oficial de la RVG:
///
///   `[palabra]`  → cursiva   (palabras añadidas por el traductor)
///   `<palabra>`  → rojo      (palabras de Cristo; opcional según "mostrarRojo")
///   `«palabra»`  → título    (títulos de Salmos y algunos del NT)
///
/// Si `palabrasResaltadas` no está vacío, entra en **modo búsqueda**: elimina
/// todos los marcadores y resalta las palabras indicadas en `colorResaltado`.
class TextoVersiculo extends StatelessWidget {
  final int? numero;
  final String texto;
  final TextStyle estiloTexto;
  final TextStyle? estiloNumero;
  final bool mostrarRojo;
  final List<String> palabrasResaltadas;
  final Color? colorResaltado;
  final bool tituloComoEncabezado;
  final int? maxLines;
  final TextOverflow? overflow;

  const TextoVersiculo({
    super.key,
    this.numero,
    required this.texto,
    required this.estiloTexto,
    this.estiloNumero,
    this.mostrarRojo = true,
    this.palabrasResaltadas = const [],
    this.colorResaltado,
    this.tituloComoEncabezado = true,
    this.maxLines,
    this.overflow,
  });

  static final RegExp _patronMarcadores = RegExp(
    r'\[([^\]]+)\]|<([^>]+)>|«([^»]+)»',
  );

  static final Map<String, List<_Segmento>> _cacheSegmentos = {};

  static List<_Segmento> _parsearSegmentos(String texto) {
    return _cacheSegmentos.putIfAbsent(texto, () {
      if (!texto.contains('[') &&
          !texto.contains('<') &&
          !texto.contains('«')) {
        return [_Segmento(texto, _TipoSegmento.normal)];
      }
      final segmentos = <_Segmento>[];
      int ultimo = 0;
      for (final match in _patronMarcadores.allMatches(texto)) {
        if (match.start > ultimo) {
          segmentos.add(
            _Segmento(
              texto.substring(ultimo, match.start),
              _TipoSegmento.normal,
            ),
          );
        }
        if (match.group(1) != null) {
          segmentos.add(_Segmento(match.group(1)!, _TipoSegmento.cursiva));
        } else if (match.group(2) != null) {
          segmentos.add(_Segmento(match.group(2)!, _TipoSegmento.rojo));
        } else if (match.group(3) != null) {
          segmentos.add(_Segmento(match.group(3)!, _TipoSegmento.tituloInline));
        }
        ultimo = match.end;
      }
      if (ultimo < texto.length) {
        segmentos.add(_Segmento(texto.substring(ultimo), _TipoSegmento.normal));
      }
      return segmentos;
    });
  }

  static String _eliminarMarcadores(String texto) {
    if (!texto.contains('[') && !texto.contains('<') && !texto.contains('«')) {
      return texto;
    }
    return texto.replaceAllMapped(_patronMarcadores, (m) {
      return m.group(1) ?? m.group(2) ?? m.group(3) ?? '';
    });
  }

  /// Rojo tenue adaptado al tema. Público para que la pantalla de
  /// configuración pueda usarlo en la etiqueta "Rojo".
  static Color colorRojoCristo(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    return esOscuro ? const Color(0xFFD89A9A) : const Color(0xFFA85C5C);
  }

  @override
  Widget build(BuildContext context) {
    if (palabrasResaltadas.isNotEmpty) {
      return _buildBusqueda(context);
    }
    return _buildLectura(context);
  }

  // ---------------- Modo búsqueda ----------------

  Widget _buildBusqueda(BuildContext context) {
    final textoLimpio = _eliminarMarcadores(texto);
    final spans = _resaltarPalabras(context, textoLimpio);
    return Text.rich(
      TextSpan(style: estiloTexto, children: spans),
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  List<InlineSpan> _resaltarPalabras(BuildContext context, String textoLimpio) {
    final colorResalte = colorResaltado ?? Colors.amber.shade700;
    final estiloBase = estiloTexto;
    final estiloResaltado = estiloTexto.copyWith(
      fontWeight: FontWeight.bold,
      color: colorResalte,
    );

    if (palabrasResaltadas.isEmpty || textoLimpio.isEmpty) {
      return [TextSpan(text: textoLimpio, style: estiloBase)];
    }

    final caracteresOriginales = textoLimpio.characters.toList();
    final normalizadosPorIndice = <String>[];
    final indicesOriginales = <int>[];

    for (var i = 0; i < caracteresOriginales.length; i++) {
      final norm = NormalizadorTexto.normalizarCaracter(
        caracteresOriginales[i],
      );
      if (RegExp(r'[a-z0-9]', caseSensitive: false).hasMatch(norm)) {
        normalizadosPorIndice.add(norm);
        indicesOriginales.add(i);
      }
    }

    final textoPlanoNormalizado = normalizadosPorIndice.join();
    final resaltado = List<bool>.filled(caracteresOriginales.length, false);

    for (final palabra in palabrasResaltadas) {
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

    return spans;
  }

  // ---------------- Modo lectura ----------------

  Widget _buildLectura(BuildContext context) {
    final colorRojo = colorRojoCristo(context);

    String? titulo;
    String resto = texto;
    if (tituloComoEncabezado && texto.startsWith('«')) {
      final cierre = texto.indexOf('»');
      if (cierre > 0) {
        titulo = texto.substring(1, cierre).trim();
        resto = texto.substring(cierre + 1).trim();
      }
    }

    final segmentos = _parsearSegmentos(resto);
    final spansTexto = segmentos.map((seg) {
      switch (seg.tipo) {
        case _TipoSegmento.normal:
          return TextSpan(text: seg.texto);
        case _TipoSegmento.cursiva:
          return TextSpan(
            text: seg.texto,
            style: const TextStyle(fontStyle: FontStyle.italic),
          );
        case _TipoSegmento.rojo:
          return TextSpan(
            text: seg.texto,
            style: mostrarRojo ? TextStyle(color: colorRojo) : null,
          );
        case _TipoSegmento.tituloInline:
          return TextSpan(
            text: seg.texto,
            style: const TextStyle(
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
            ),
          );
      }
    }).toList();

    final children = <InlineSpan>[];
    if (numero != null && (titulo == null || resto.isNotEmpty)) {
      children.add(TextSpan(text: '$numero ', style: estiloNumero));
    }
    children.addAll(spansTexto);

    final textoWidget = Text.rich(
      TextSpan(style: estiloTexto, children: children),
      maxLines: maxLines,
      overflow: overflow,
    );

    if (titulo == null) {
      return textoWidget;
    }

    final tamanioBase = estiloTexto.fontSize ?? 18;
    final estiloTitulo = estiloTexto.copyWith(
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.bold,
      fontSize: tamanioBase * 0.9,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(titulo, textAlign: TextAlign.center, style: estiloTitulo),
        ),
        if (resto.isNotEmpty) textoWidget,
      ],
    );
  }
}
