import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/otros/tema.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class DialogoAcercaDe extends StatelessWidget {
  const DialogoAcercaDe({super.key});

  static final Uri _urlRepositorio = Uri.parse(
    'https://github.com/MaikelGlez/biblia_devocional_mg',
  );

  /// Construye una lista de TextSpan resaltando con el color semilla del tema
  /// los símbolos indicados (por defecto © y CC).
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
          style: TextStyle(color: colorSemilla, fontWeight: FontWeight.bold),
        ),
      );
      ultimo = match.end;
    }
    if (ultimo < texto.length) {
      spans.add(TextSpan(text: texto.substring(ultimo)));
    }
    return spans;
  }

  Future<void> _abrirRepositorio(BuildContext context) async {
    final lanzado = await launchUrl(
      _urlRepositorio,
      mode: LaunchMode.externalApplication,
    );
    if (!lanzado && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('No se pudo abrir el enlace de GitHub.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Tamaño disponible real de la pantalla (se actualiza solo cuando cambia).
    final size = MedidorPantalla.tamano(context);
    final isLandscape = MedidorPantalla.esHorizontal(context);
    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);

    // Padding HORIZONTAL calculado en función del ANCHO disponible.
    final double horizontalInset =
        (isLandscape ? size.width * 0.1 : size.width * 0.1).clamp(12.0, 240.0);

    // Padding VERTICAL calculado en función del ALTO disponible.
    final double verticalInset =
        (isLandscape ? size.height * 0.06 : size.height * 0.03).clamp(
          12.0,
          120.0,
        );

    // <-- AJUSTAR: ancho máximo del diálogo en PC/pantallas grandes
    final double anchoMaximo = MedidorPantalla.anchoMaximoDialogo(
      context,
      movil: double.infinity,
      grande: 460,
    );

    // Estilos para la sección de fuentes bíblicas.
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
            // Padding interno del contenido (independiente del anterior).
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
                  Icons.menu_book,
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
                  'Biblia devocional MG',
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

                // TODO: Aquí cambio la versión
                Text(
                  'Versión 1.9.0',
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
                const SizedBox(height: 14),

                // Descripción
                Text(
                  'Una aplicación diseñada para acercarte a la Palabra '
                  'de Dios de una manera sencilla, rápida y sin distracciones.',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 16,
                      grande: 18.5,
                    ),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),

                // Autor
                Text(
                  'Desarrollado por Maikel González Guadarrama',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      context,
                      movil: 13,
                      grande: 15,
                    ),
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),

                // -------------------------------------------------------
                // FUENTES BÍBLICAS — centrado, sin subtítulo
                // -------------------------------------------------------

                // Reina Valera Gómez (RVG) — ACTIVA en 1.0.0
                Text('Reina Valera Gómez (RVG)', style: estiloTitulo),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: estiloTexto,
                    children: _resaltar(
                      '© 2004, 2010, 2023 Dr. Humberto Gómez Caballero\n'
                      'Licencia CC BY-NC-ND 4.0\n'
                      'creativecommons.org/licenses/by-nc-nd/4.0/',
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Enlace al repositorio
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _abrirRepositorio(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.code_rounded,
                          size: MedidorPantalla.valorAdaptable(
                            context,
                            movil: 18,
                            grande: 20,
                          ),
                          color: colorSemilla,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Más información en GitHub',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: MedidorPantalla.valorAdaptable(
                              context,
                              movil: 12,
                              grande: 14,
                            ),
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const url =
                                'github.com/MaikelGlez/biblia_devocional_mg';
                            final estiloUrl = TextStyle(
                              fontSize: MedidorPantalla.valorAdaptable(
                                context,
                                movil: 11.5,
                                grande: 13,
                              ),
                              color: scheme.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: scheme.primary,
                            );

                            final caracteres = url.characters.toList();
                            if (caracteres.isEmpty ||
                                !constraints.maxWidth.isFinite) {
                              return Text(
                                url,
                                textAlign: TextAlign.center,
                                style: estiloUrl,
                              );
                            }

                            final lineas = <String>[];
                            final tp = TextPainter(
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              textScaler: MediaQuery.textScalerOf(context),
                            );

                            var i = 0;
                            while (i < caracteres.length) {
                              var mejorFin = i + 1;
                              for (var j = i + 1; j <= caracteres.length; j++) {
                                tp.text = TextSpan(
                                  text: caracteres.sublist(i, j).join(),
                                  style: estiloUrl,
                                );
                                tp.layout();
                                if (tp.width <= constraints.maxWidth) {
                                  mejorFin = j;
                                } else {
                                  break;
                                }
                              }
                              lineas.add(
                                caracteres.sublist(i, mejorFin).join(),
                              );
                              i = mejorFin;
                            }

                            return Text(
                              lineas.join('\n'),
                              textAlign: TextAlign.center,
                              style: estiloUrl,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // =======================================================
                // SECCIONES OCULTAS EN 1.0.0
                // Se activarán en versiones futuras:
                //   - 2.0: Jubilee Bible 2000 (JUB) y UKJV (inglés)
                //   - 3.0: 新標點和合本神版 (CUV) (chino)
                // Para activar una sección, descomenta su bloque completo.
                // =======================================================

                /*
                // -------------------------------------------------------
                // Jubilee Bible 2000 (JUB) — Activar en 2.0
                // -------------------------------------------------------
                Text('Jubilee Bible 2000 (JUB)', style: estiloTitulo),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: estiloTexto,
                    children: _resaltar(
                      '© 2000-2021 Ransom Press International\n'
                      'Uso gratuito no comercial. El contenido no debe ser alterado.',
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // -------------------------------------------------------
                // Updated King James Version (UKJV) — Activar en 2.0
                // -------------------------------------------------------
                Text('Updated King James Version (UKJV)', style: estiloTitulo),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: estiloTexto,
                    children: [
                      const TextSpan(text: 'Dominio público · '),
                      const TextSpan(text: '"I love Jesus (UKJV)."'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // -------------------------------------------------------
                // 新標點和合本神版 (CUV) — Activar en 3.0
                // -------------------------------------------------------
                Text('新標點和合本神版 (繁體)', style: estiloTitulo),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: estiloTexto,
                    children: _resaltar(
                      'Dominio público (Public Domain)\n'
                      'Chinese Union Version with New Punctuation (Shen Edition, Traditional)',
                    ),
                  ),
                  textAlign: TextAlign.center,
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
