import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/services.dart';

class VersiculoBiblia {
  final int capitulo;
  final int versiculo;
  final String nombre;
  final String texto;

  const VersiculoBiblia({
    required this.capitulo,
    required this.versiculo,
    required this.nombre,
    required this.texto,
  });

  factory VersiculoBiblia.fromJson(
    Map<String, dynamic> json, {
    required int numeroCapitulo,
    required String nombreLibro,
  }) {
    final numeroVersiculo = json['v'] as int? ?? 1;
    return VersiculoBiblia(
      capitulo: numeroCapitulo,
      versiculo: numeroVersiculo,
      nombre: '$nombreLibro $numeroCapitulo:$numeroVersiculo',
      texto: json['t'] as String? ?? '',
    );
  }
}

class CapituloBiblia {
  final int numero;
  final String nombre;
  final List<VersiculoBiblia> versiculos;

  const CapituloBiblia({
    required this.numero,
    required this.nombre,
    required this.versiculos,
  });

  factory CapituloBiblia.fromJson(
    Map<String, dynamic> json, {
    required String nombreLibro,
  }) {
    final numeroCapitulo = json['ch'] as int? ?? 1;
    final rawVerses = json['verses'] as List<dynamic>? ?? const [];
    return CapituloBiblia(
      numero: numeroCapitulo,
      nombre: '$nombreLibro $numeroCapitulo',
      versiculos: rawVerses
          .map(
            (v) => VersiculoBiblia.fromJson(
              v as Map<String, dynamic>,
              numeroCapitulo: numeroCapitulo,
              nombreLibro: nombreLibro,
            ),
          )
          .toList(),
    );
  }
}

class LibroBiblia {
  final int numero;
  final String nombre;
  final List<CapituloBiblia> capitulos;

  const LibroBiblia({
    required this.numero,
    required this.nombre,
    required this.capitulos,
  });

  factory LibroBiblia.fromJson(Map<String, dynamic> json) {
    final rawChapters = json['chapters'] as List<dynamic>? ?? const [];
    final nombreLibro = json['name'] as String? ?? '';
    return LibroBiblia(
      numero: json['nr'] as int? ?? 0,
      nombre: nombreLibro,
      capitulos: rawChapters
          .map(
            (c) => CapituloBiblia.fromJson(
              c as Map<String, dynamic>,
              nombreLibro: nombreLibro,
            ),
          )
          .toList(),
    );
  }
}

class ResultadoBusquedaBiblia {
  final LibroBiblia libro;
  final CapituloBiblia capitulo;
  final VersiculoBiblia versiculo;

  const ResultadoBusquedaBiblia({
    required this.libro,
    required this.capitulo,
    required this.versiculo,
  });
}

class RepositorioBiblia {
  RepositorioBiblia._();

  static final RepositorioBiblia instancia = RepositorioBiblia._();

  List<LibroBiblia>? _cacheLibros;

  /// Carga y cachea los libros de assets/RVG23-RLI-20261230.json.gz.
  Future<List<LibroBiblia>> obtenerLibros({
    String assetPath = 'assets/RVG23-RLI-20261230.json.gz',
  }) async {
    if (_cacheLibros != null) return _cacheLibros!;

    // 1. Leer los bytes comprimidos del asset
    final ByteData data = await rootBundle.load(assetPath);
    final List<int> compressed = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    // 2. Descomprimir con gzip (implementación nativa en Flutter)
    final List<int> decompressed = gzip.decode(compressed);

    // 3. Decodificar a UTF-8 y luego a JSON
    final String contenidoJson = utf8.decode(decompressed);
    final Map<String, dynamic> datos =
        jsonDecode(contenidoJson) as Map<String, dynamic>;

    final rawBooks = datos['books'] as List<dynamic>? ?? const [];

    _cacheLibros = rawBooks
        .map((b) => LibroBiblia.fromJson(b as Map<String, dynamic>))
        .toList();

    return _cacheLibros!;
  }

  /// Obtiene un versículo específico si existe.
  VersiculoBiblia? obtenerVersiculo(
    List<LibroBiblia> libros, {
    required int numeroLibro,
    required int numeroCapitulo,
    required int numeroVersiculo,
  }) {
    final libro = libros.where((l) => l.numero == numeroLibro).firstOrNull;
    if (libro == null) return null;

    final capitulo = libro.capitulos
        .where((c) => c.numero == numeroCapitulo)
        .firstOrNull;
    if (capitulo == null) return null;

    return capitulo.versiculos
        .where((v) => v.versiculo == numeroVersiculo)
        .firstOrNull;
  }

  /// Búsqueda reutilizable por palabra o frase (útil para el botón "Buscar en el texto").
  List<ResultadoBusquedaBiblia> buscarEnTexto(
    List<LibroBiblia> libros,
    String consulta, {
    int limite = 100,
  }) {
    final termino = consulta.trim().toLowerCase();
    if (termino.isEmpty) return const [];

    final resultados = <ResultadoBusquedaBiblia>[];

    for (final libro in libros) {
      for (final capitulo in libro.capitulos) {
        for (final versiculo in capitulo.versiculos) {
          if (versiculo.texto.toLowerCase().contains(termino)) {
            resultados.add(
              ResultadoBusquedaBiblia(
                libro: libro,
                capitulo: capitulo,
                versiculo: versiculo,
              ),
            );
            if (resultados.length >= limite) {
              return resultados;
            }
          }
        }
      }
    }

    return resultados;
  }
}
