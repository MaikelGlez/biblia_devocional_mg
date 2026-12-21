import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:flutter/material.dart';

class DialogoFuentesBiblicas extends StatelessWidget {
  const DialogoFuentesBiblicas({super.key});

  // <-- AJUSTAR: color amarillo base para resaltar símbolos (©, CC, etc.)
  static final Color _amarillo = Colors.amber.shade700;

  /// Construye una lista de TextSpan resaltando con amarillo los
  /// símbolos indicados (por defecto © y CC).
  List<TextSpan> _resaltar(
    String texto, {
    List<String> simbolos = const ['©', 'CC'],
  }) {
    final spans = <TextSpan>[];
    final pattern = RegExp(simbolos.map(RegExp.escape).join('|'));
    int ultimo = 0;

    for (final match in pattern.allMatches(texto)) {
      if (match.start > ultimo) {
        spans.add(TextSpan(text: texto.substring(ultimo, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(color: _amarillo, fontWeight: FontWeight.bold),
        ),
      );
      ultimo = match.end;
    }
    if (ultimo < texto.length) {
      spans.add(TextSpan(text: texto.substring(ultimo)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = MedidorPantalla.tamano(context);
    final isLandscape = MedidorPantalla.esHorizontal(context);
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);

    final double horizontalInset =
        (isLandscape ? size.width * 0.19 : size.width * 0.1).clamp(12.0, 240.0);

    final double verticalInset =
        (isLandscape ? size.height * 0.06 : size.height * 0.03).clamp(
          12.0,
          120.0,
        );

    final double anchoMaximo = MedidorPantalla.anchoMaximoDialogo(
      context,
      movil: double.infinity,
      grande: 460,
    );

    final double fontSizeBase = MedidorPantalla.valorAdaptable(
      context,
      movil: 12.5,
      grande: 14,
    );
    final double fontSizeTitulo = MedidorPantalla.valorAdaptable(
      context,
      movil: 14.5,
      grande: 16.5,
    );

    final TextStyle estiloTexto = TextStyle(
      fontSize: fontSizeBase,
      height: 1.45,
      color: scheme.onSurfaceVariant,
    );

    final TextStyle estiloTitulo = TextStyle(
      fontSize: fontSizeTitulo,
      fontWeight: FontWeight.bold,
      color: scheme.onSurface,
    );

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: horizontalInset,
        vertical: verticalInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              esPantallaGrande ? 24 : 15,
              esPantallaGrande ? 18 : 10,
              esPantallaGrande ? 24 : 15,
              esPantallaGrande ? 14 : 3,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icono superior
                Icon(
                  Icons.library_books_outlined,
                  size: MedidorPantalla.valorAdaptable(
                    context,
                    movil: 36,
                    grande: 44,
                  ),
                  color: scheme.primary,
                ),
                const SizedBox(height: 16),

                // Título
                Text(
                  'Fuentes Bíblicas',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 20,
                      grande: 24,
                    ),
                    fontWeight: FontWeight.bold,
                    color:
                        AppBarTheme.of(context).foregroundColor ??
                        scheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // TODO: Subtítulo (singular: solo una versión activa en 1.0.0)
                Text(
                  'Texto bíblico utilizado en esta aplicación',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 15,
                      grande: 17,
                    ),
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),

                // -------------------------------------------------------
                // Reina Valera Gómez (RVG) — ACTIVA en 1.0.0
                // -------------------------------------------------------
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Reina Valera Gómez (RVG)', style: estiloTitulo),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      style: estiloTexto,
                      children: _resaltar(
                        '© 2004, 2010, 2023 Dr. Humberto Gómez Caballero\n'
                        'Licencia CC BY-NC-ND 4.0\n'
                        'creativecommons.org/licenses/by-nc-nd/4.0/',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // =======================================================
                // SECCIONES OCULTAS EN 1.0.0
                // TODO: Se activarán en versiones futuras:
                //   - 2.0: Jubilee Bible 2000 (JUB) y UKJV (inglés)
                //   - 3.0: 新標點和合本神版 (CUV) (chino)
                // Para activar una sección, descomenta su bloque completo
                // y cambia el subtítulo de arriba a plural:
                //   'Textos bíblicos utilizados en esta aplicación'
                // =======================================================

                /*
                // -------------------------------------------------------
                // Jubilee Bible 2000 (JUB) — Activar en 2.0
                // -------------------------------------------------------
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Jubilee Bible 2000 (JUB)', style: estiloTitulo),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      style: estiloTexto,
                      children: _resaltar(
                        '© 2000-2021 Ransom Press International\n'
                        'Uso gratuito no comercial. El contenido no debe ser alterado.',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // -------------------------------------------------------
                // Updated King James Version (UKJV) — Activar en 2.0
                // -------------------------------------------------------
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Updated King James Version (UKJV)',
                    style: estiloTitulo,
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      style: estiloTexto,
                      children: [
                        const TextSpan(text: 'Dominio público · '),
                        const TextSpan(text: '"I love Jesus (UKJV)."'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // -------------------------------------------------------
                // 新標點和合本神版 (CUV) — Activar en 3.0
                // -------------------------------------------------------
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('新標點和合本神版 (繁體)', style: estiloTitulo),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      style: estiloTexto,
                      children: _resaltar(
                        'Dominio público (Public Domain)\n'
                        'Chinese Union Version with New Punctuation (Shen Edition, Traditional)',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                */
              ],
            ),
          ),
        ),
      ),
    );
  }
}
