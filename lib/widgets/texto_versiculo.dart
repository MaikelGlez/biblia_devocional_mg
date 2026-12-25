import 'package:biblia_devocional_mg/otros/utilidades_texto.dart';
import 'package:material_ui/material_ui.dart';

enum _TipoSegmento { normal, cursiva, rojo, rojoCursiva, tituloInline }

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
/// Los marcadores pueden anidarse. Por ejemplo:
///   `<palabra [añadida] de Cristo>` se renderiza en rojo, con
///   `añadida` además en cursiva.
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

  static final Map<String, List<_Segmento>> _cacheSegmentos = {};

  /// Parser por estado: recorre el texto carácter a carácter llevando la
  /// cuenta de cuántos marcadores de cada tipo están abiertos. Esto permite
  /// anidamiento (`[` dentro de `<>`, por ejemplo) sin perder información.
  static List<_Segmento> _parsearSegmentos(String texto) {
    return _cacheSegmentos.putIfAbsent(texto, () {
      // Camino rápido: sin marcadores.
      if (!texto.contains('[') &&
          !texto.contains('<') &&
          !texto.contains('«')) {
        return [_Segmento(texto, _TipoSegmento.normal)];
      }

      final segmentos = <_Segmento>[];
      final buffer = StringBuffer();
      int profundidadCursiva = 0;
      int profundidadRojo = 0;
      int profundidadTitulo = 0;

      void volcar() {
        if (buffer.isEmpty) return;
        final contenido = buffer.toString();
        buffer.clear();
        final _TipoSegmento tipo;
        if (profundidadRojo > 0 && profundidadCursiva > 0) {
          tipo = _TipoSegmento.rojoCursiva;
        } else if (profundidadRojo > 0) {
          tipo = _TipoSegmento.rojo;
        } else if (profundidadTitulo > 0) {
          tipo = _TipoSegmento.tituloInline;
        } else if (profundidadCursiva > 0) {
          tipo = _TipoSegmento.cursiva;
        } else {
          tipo = _TipoSegmento.normal;
        }
        segmentos.add(_Segmento(contenido, tipo));
      }

      for (final rune in texto.runes) {
        final ch = String.fromCharCode(rune);
        switch (ch) {
          case '[':
            volcar();
            profundidadCursiva++;
            break;
          case ']':
            volcar();
            if (profundidadCursiva > 0) profundidadCursiva--;
            break;
          case '<':
            volcar();
            profundidadRojo++;
            break;
          case '>':
            volcar();
            if (profundidadRojo > 0) profundidadRojo--;
            break;
          case '«':
            volcar();
            profundidadTitulo++;
            break;
          case '»':
            volcar();
            if (profundidadTitulo > 0) profundidadTitulo--;
            break;
          default:
            buffer.write(ch);
        }
      }
      volcar();
      return segmentos;
    });
  }

  /// Elimina todos los marcadores, incluidos los anidados. Ahora se apoya
  /// en el parser para que sea consistente con el renderizado.
  static String _eliminarMarcadores(String texto) {
    if (!texto.contains('[') && !texto.contains('<') && !texto.contains('«')) {
      return texto;
    }
    return _parsearSegmentos(texto).map((s) => s.texto).join();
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
        case _TipoSegmento.rojoCursiva:
          return TextSpan(
            text: seg.texto,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: mostrarRojo ? colorRojo : null,
            ),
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
