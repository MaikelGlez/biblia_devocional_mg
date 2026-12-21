/// Utilidades para manipular el texto bíblico de manera coherente entre
/// la vista en pantalla, la copia al portapapeles y la lectura en voz alta.
class UtilidadesTexto {
  UtilidadesTexto._();

  /// Detecta los tres tipos de marcadores de la RVG.
  static final RegExp _patronMarcadores = RegExp(
    r'\[([^\]]+)\]|<([^>]+)>|«([^»]+)»',
  );

  /// Elimina todos los marcadores de formato de la RVG y deja solo el
  /// texto plano:
  ///   [palabra]  → palabra  (palabras añadidas por el traductor)
  ///   `<palabra>`  → palabra  (palabras de Cristo)
  ///   «palabra»  → palabra  (títulos de Salmos y algunos del NT)
  static String eliminarMarcadoresRVG(String texto) {
    if (!texto.contains('[') && !texto.contains('<') && !texto.contains('«')) {
      return texto;
    }
    return texto.replaceAllMapped(_patronMarcadores, (m) {
      return m.group(1) ?? m.group(2) ?? m.group(3) ?? '';
    });
  }
}

/// Utilidades de normalización para la búsqueda (acentos, mayúsculas, etc.).
class NormalizadorTexto {
  NormalizadorTexto._();

  static String normalizarCaracter(String ch) {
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

  static String normalizarTexto(String texto) {
    final buffer = StringBuffer();
    var espacioAnterior = false;

    for (final rune in texto.runes) {
      final ch = String.fromCharCode(rune);
      final norm = normalizarCaracter(ch);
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

  static int contarOcurrencias(String textoNormalizado, String palabra) {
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
}
