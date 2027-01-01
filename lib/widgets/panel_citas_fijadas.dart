import 'dart:convert';

import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/otros/tema.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CitaFijadaItem {
  final String claveUnica;
  final String etiqueta;
  final String libroNombre;
  final int capitulo;
  final int versiculo;
  final String textoCopiado;

  const CitaFijadaItem({
    required this.claveUnica,
    required this.etiqueta,
    required this.libroNombre,
    required this.capitulo,
    required this.versiculo,
    this.textoCopiado = '',
  });

  Map<String, dynamic> toJson() => {
    'claveUnica': claveUnica,
    'etiqueta': etiqueta,
    'libroNombre': libroNombre,
    'capitulo': capitulo,
    'versiculo': versiculo,
    'textoCopiado': textoCopiado,
  };

  factory CitaFijadaItem.fromJson(Map<String, dynamic> json) {
    return CitaFijadaItem(
      claveUnica: json['claveUnica'] as String? ?? '',
      etiqueta: json['etiqueta'] as String? ?? '',
      libroNombre: json['libroNombre'] as String? ?? '',
      capitulo: json['capitulo'] as int? ?? 1,
      versiculo: json['versiculo'] as int? ?? 1,
      textoCopiado: json['textoCopiado'] as String? ?? '',
    );
  }
}

class AlmacenCitasFijadas {
  AlmacenCitasFijadas._();

  static const String _clavePrefs = 'citas_fijadas_lista';

  static Future<List<CitaFijadaItem>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_clavePrefs);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => CitaFijadaItem.fromJson(e as Map<String, dynamic>))
          .where((c) => c.etiqueta.isNotEmpty && c.libroNombre.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> guardar(List<CitaFijadaItem> citas) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _clavePrefs,
      jsonEncode(citas.map((c) => c.toJson()).toList()),
    );
  }
}

Future<void> mostrarPanelCitasFijadas({
  required BuildContext context,
  required GlobalKey claveBotonAncla,
  required ScrollController controladorScroll,
  required List<CitaFijadaItem> citas,
  required Future<void> Function(CitaFijadaItem cita) onEliminar,
  required ValueChanged<CitaFijadaItem> onAbrirCita,
}) async {
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar citas fijadas',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, _, _) {
      var listaLocal = List<CitaFijadaItem>.from(citas);
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return PanelCitasFijadasContenido(
            claveBotonAncla: claveBotonAncla,
            controladorScroll: controladorScroll,
            citas: listaLocal,
            onEliminar: (cita) async {
              await onEliminar(cita);
              listaLocal = listaLocal
                  .where((c) => c.claveUnica != cita.claveUnica)
                  .toList();
              setModalState(() {});
            },
            onAbrirCita: onAbrirCita,
          );
        },
      );
    },
  );
}

class PanelCitasFijadasContenido extends StatelessWidget {
  const PanelCitasFijadasContenido({
    super.key,
    required this.claveBotonAncla,
    required this.controladorScroll,
    required this.citas,
    required this.onEliminar,
    required this.onAbrirCita,
  });

  final GlobalKey claveBotonAncla;
  final ScrollController controladorScroll;
  final List<CitaFijadaItem> citas;
  final Future<void> Function(CitaFijadaItem cita) onEliminar;
  final ValueChanged<CitaFijadaItem> onAbrirCita;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esOscuro = tema.brightness == Brightness.dark;
    final colorBarra =
        AppBarTheme.of(context).backgroundColor ?? tema.colorScheme.surface;
    final colorTexto = tema.colorScheme.onSurfaceVariant;
    final colorTextoCita = esOscuro ? colorSemilla : const Color(0xFF5A3A12);

    final media = MediaQuery.of(context);
    final altoPantalla = media.size.height;
    final paddingTop = media.padding.top;
    final paddingBottom = media.padding.bottom;

    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final paddingItem = EdgeInsets.only(
      left: esPantallaGrande ? 15.0 : 10.0,
      right: esPantallaGrande ? 9.0 : 4.0,
    );

    const double anchoPanelCitas = 200.0;
    const double separacionInferiorMovil = 70.0;
    const double separacionInferiorPc = 64.0;
    const double holguraAppBar = kToolbarHeight + 16.0;

    final double separacionInferior = esPantallaGrande
        ? separacionInferiorPc
        : separacionInferiorMovil;

    // Alto máximo disponible entre AppBar y BottomNavigationBar.
    final double alturaMaximaLista =
        (altoPantalla -
                paddingTop -
                paddingBottom -
                holguraAppBar -
                separacionInferior)
            .clamp(96.0, altoPantalla);

    final double tamanoTexto = esPantallaGrande ? 15.0 : 12.5;
    final double tamanoIconoCerrar = esPantallaGrande ? 18.0 : 20.0;
    final double tamanoBotonCerrar = esPantallaGrande ? 28.0 : 34.0;

    final double altoEstimadoItem = MedidorPantalla.valorAdaptable(
      context,
      movil: 34.0,
      grande: 36.0,
    );
    final bool necesitaScroll =
        citas.isNotEmpty &&
        (citas.length * altoEstimadoItem) > alturaMaximaLista;

    final contenidoLista = citas.isEmpty
        ? SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: esPantallaGrande ? 16 : 10,
                vertical: esPantallaGrande ? 5 : 3.5,
              ),
              child: Text(
                'No hay citas fijadas',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: tamanoTexto,
                  fontWeight: FontWeight.w500,
                  color: colorTexto,
                ),
              ),
            ),
          )
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: alturaMaximaLista),
            child: ListView.separated(
              controller: controladorScroll,
              primary: false,
              shrinkWrap: true,
              physics: necesitaScroll
                  ? const ClampingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: citas.length,
              separatorBuilder: (_, _) => const Divider(height: 0),
              itemBuilder: (context, index) {
                final cita = citas[index];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    splashFactory: NoSplash.splashFactory,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    onTap: () {
                      Navigator.of(context).pop();
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        onAbrirCita(cita);
                      });
                    },
                    child: Padding(
                      padding: paddingItem,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: altoEstimadoItem,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                cita.etiqueta,
                                style: TextStyle(
                                  fontSize: tamanoTexto,
                                  fontWeight: FontWeight.w500,
                                  color: colorTextoCita,
                                ),
                              ),
                            ),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onEliminar(cita),
                              child: SizedBox(
                                width: tamanoBotonCerrar,
                                height: tamanoBotonCerrar,
                                child: Center(
                                  child: Icon(
                                    Icons.close,
                                    size: tamanoIconoCerrar,
                                    color: colorTextoCita,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );

    final tarjetaPanel = Theme(
      data: tema.copyWith(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: SizedBox(
        width: anchoPanelCitas,
        child: Material(
          color: colorBarra,
          elevation: 2,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: contenidoLista,
        ),
      ),
    );

    if (!esPantallaGrande) {
      return SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(
              left: 8,
              right: 8,
              top: holguraAppBar,
              bottom: separacionInferiorMovil,
            ),
            child: tarjetaPanel,
          ),
        ),
      );
    }

    final box =
        claveBotonAncla.currentContext?.findRenderObject() as RenderBox?;
    final tamanoPantalla = MediaQuery.sizeOf(context);
    double izquierda = (tamanoPantalla.width - anchoPanelCitas) / 2;
    if (box != null && box.hasSize) {
      final centroBoton =
          box.localToGlobal(Offset.zero).dx + (box.size.width / 2);
      izquierda = (centroBoton - (anchoPanelCitas / 2)).clamp(
        12.0,
        tamanoPantalla.width - anchoPanelCitas - 12.0,
      );
    }

    return Stack(
      children: [
        Positioned(
          left: izquierda,
          bottom: separacionInferiorPc,
          child: tarjetaPanel,
        ),
      ],
    );
  }
}
