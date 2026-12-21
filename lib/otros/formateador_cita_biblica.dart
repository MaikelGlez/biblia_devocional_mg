import 'package:biblia_devocional_mg/otros/repositorio_biblia.dart';
import 'package:biblia_devocional_mg/otros/utilidades_texto.dart';

class FormateadorCitaBiblica {
  static const Map<String, String> _abreviaturas = {
    // --- Antiguo Testamento ---
    'Génesis': 'Gén',
    'Éxodo': 'Éxo',
    'Levítico': 'Lev',
    'Números': 'Núm',
    'Deuteronomio': 'Deu',
    'Josué': 'Jos',
    'Jueces': 'Jue',
    'Rut': 'Rut',
    '1 Samuel': '1Sam',
    '2 Samuel': '2Sam',
    '1 Reyes': '1Rey',
    '2 Reyes': '2Rey',
    '1 Crónicas': '1Cro',
    '2 Crónicas': '2Cro',
    'Esdras': 'Esd',
    'Nehemías': 'Neh',
    'Ester': 'Est',
    'Job': 'Job',
    'Salmos': 'Sal',
    'Salmo': 'Sal', // Por si acaso el JSON usa singular
    'Proverbios': 'Pro',
    'Eclesiastés': 'Ecl',
    'Cantares': 'Cnt',
    'Isaías': 'Isa',
    'Jeremías': 'Jer',
    'Lamentaciones': 'Lam',
    'Ezequiel': 'Eze',
    'Daniel': 'Dan',
    'Oseas': 'Ose',
    'Joel': 'Joe',
    'Amós': 'Amo',
    'Abdías': 'Abd',
    'Jonás': 'Jon',
    'Miqueas': 'Miq',
    'Nahúm': 'Nah',
    'Habacuc': 'Hab',
    'Sofonías': 'Sof',
    'Hageo': 'Hag',
    'Zacarías': 'Zac',
    'Malaquías': 'Mal',

    // --- Nuevo Testamento ---
    'Mateo': 'Mat',
    'Marcos': 'Mar',
    'Lucas': 'Luc',
    'Juan': 'Jua',
    'Hechos': 'Hch',
    'Romanos': 'Rom',
    '1 Corintios': '1Cor',
    '2 Corintios': '2Cor',
    'Gálatas': 'Gál',
    'Efesios': 'Efe',
    'Filipenses': 'Fil',
    'Colosenses': 'Col',
    '1 Tesalonicenses': '1Tes',
    '2 Tesalonicenses': '2Tes',
    '1 Timoteo': '1Tim',
    '2 Timoteo': '2Tim',
    'Tito': 'Tit',
    'Filemón': 'Flm',
    'Hebreos': 'Heb',
    'Santiago': 'Stg',
    '1 Pedro': '1Ped',
    '2 Pedro': '2Ped',
    '1 Juan': '1Jua',
    '2 Juan': '2Jua',
    '3 Juan': '3Jua',
    'Judas': 'Jud',
    'Apocalipsis': 'Apo',
  };

  static String obtenerAbreviaturaLibro(LibroBiblia libro) {
    final nombreLibro = libro.nombre.trim();

    // 1. Buscamos el libro en nuestro mapa de abreviaturas
    if (_abreviaturas.containsKey(nombreLibro)) {
      return _abreviaturas[nombreLibro]!;
    }

    // 2. PLAN B (Fallback): Si el libro no está en el mapa,
    // usamos la lógica anterior de quitar el número y tomar 3 letras.
    final sinNumeroInicial = nombreLibro
        .replaceFirst(RegExp(r'^\d+\s*'), '')
        .trim();

    final base = sinNumeroInicial.isNotEmpty ? sinNumeroInicial : nombreLibro;

    if (base.isEmpty) return '';

    final longitud = base.length >= 3 ? 3 : base.length;
    return base.substring(0, longitud);
  }

  static String formatearRangoVersiculos(List<int> numerosOrdenados) {
    if (numerosOrdenados.isEmpty) return '';

    final rangos = <String>[];
    int inicio = numerosOrdenados.first;
    int anterior = numerosOrdenados.first;

    for (var i = 1; i < numerosOrdenados.length; i++) {
      final actual = numerosOrdenados[i];
      if (actual == anterior + 1) {
        anterior = actual;
      } else {
        rangos.add(inicio == anterior ? '$inicio' : '$inicio-$anterior');
        inicio = actual;
        anterior = actual;
      }
    }
    rangos.add(inicio == anterior ? '$inicio' : '$inicio-$anterior');

    return rangos.join(', ');
  }

  static String construirTextoParaPortapapeles({
    required LibroBiblia libro,
    required int numeroCapitulo,
    required List<VersiculoBiblia> versiculosSeleccionados,
  }) {
    final ordenados = List<VersiculoBiblia>.from(versiculosSeleccionados)
      ..sort((a, b) => a.versiculo.compareTo(b.versiculo));

    final abrev = obtenerAbreviaturaLibro(libro);
    final rango = formatearRangoVersiculos(
      ordenados.map((v) => v.versiculo).toList(),
    );
    final cita = '$abrev $numeroCapitulo:$rango';

    // Los corchetes de la RVG (palabras añadidas por el traductor) se
    // eliminan al copiar, para que el texto pegado sea coherente con lo
    // que se ve en pantalla (donde se muestran en cursiva, sin corchetes).
    final cuerpoVersiculos = ordenados
        .map(
          (v) =>
              '${v.versiculo} ${UtilidadesTexto.eliminarMarcadoresRVG(v.texto.trim())}',
        )
        .join('\n');
    return '$cita\n$cuerpoVersiculos';
  }
}
