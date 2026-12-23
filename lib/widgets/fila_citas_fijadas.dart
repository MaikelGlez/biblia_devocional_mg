import 'package:material_ui/material_ui.dart';

class CitaFijadaItem {
  final String claveUnica;
  final String etiqueta;
  final String libroNombre;
  final int capitulo;
  final int versiculo;

  const CitaFijadaItem({
    required this.claveUnica,
    required this.etiqueta,
    required this.libroNombre,
    required this.capitulo,
    required this.versiculo,
  });

  Map<String, dynamic> toJson() => {
    'claveUnica': claveUnica,
    'etiqueta': etiqueta,
    'libroNombre': libroNombre,
    'capitulo': capitulo,
    'versiculo': versiculo,
  };

  factory CitaFijadaItem.fromJson(Map<String, dynamic> json) {
    return CitaFijadaItem(
      claveUnica: json['claveUnica'] as String? ?? '',
      etiqueta: json['etiqueta'] as String? ?? '',
      libroNombre: json['libroNombre'] as String? ?? '',
      capitulo: json['capitulo'] as int? ?? 1,
      versiculo: json['versiculo'] as int? ?? 1,
    );
  }
}

class FilaCitasFijadas extends StatefulWidget {
  final List<CitaFijadaItem> citas;
  final VoidCallback onAgregarCitaActual;
  final ValueChanged<CitaFijadaItem> onSeleccionarCita;
  final ValueChanged<CitaFijadaItem> onEliminarCita;

  const FilaCitasFijadas({
    super.key,
    required this.citas,
    required this.onAgregarCitaActual,
    required this.onSeleccionarCita,
    required this.onEliminarCita,
  });

  @override
  State<FilaCitasFijadas> createState() => _FilaCitasFijadasState();
}

class _FilaCitasFijadasState extends State<FilaCitasFijadas> {
  final ScrollController _controladorHorizontal = ScrollController();
  bool _animar = false; // Controla la animación de entrada

  @override
  void initState() {
    super.initState();
    // Dispara la animación justo después de que el widget se dibuje por primera vez
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _animar = true;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant FilaCitasFijadas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.citas.length > oldWidget.citas.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controladorHorizontal.hasClients) return;
        _controladorHorizontal.animateTo(
          _controladorHorizontal.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  @override
  void dispose() {
    _controladorHorizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colorBarra =
        AppBarTheme.of(context).backgroundColor ?? scheme.surface;

    // Animaciones de entrada: rebote (easeOutBack) y expansión de tamaño
    return AnimatedSize(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: AnimatedSlide(
        offset: _animar ? Offset.zero : const Offset(0, 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutBack,
        child: Material(
          color: colorBarra,
          elevation: 2,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: widget.citas.isEmpty
                      ? Text(
                          'Pulsa + para fijar la cita visible',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        )
                      : SingleChildScrollView(
                          controller: _controladorHorizontal,
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: widget.citas.map((cita) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: _ChipCitaFijada(
                                  cita: cita,
                                  onTap: () => widget.onSeleccionarCita(cita),
                                  onClose: () => widget.onEliminarCita(cita),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: widget.onAgregarCitaActual,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.add,
                      size: 25,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipCitaFijada extends StatelessWidget {
  final CitaFijadaItem cita;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _ChipCitaFijada({
    required this.cita,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    final colorTextoCita = esOscuro ? scheme.primary : scheme.onPrimary;

    final colorFondoCita = esOscuro
        ? const Color(0xFF3A3A3C)
        : const Color(0xFF825515);

    final colorFondoCerrar = esOscuro
        ? const Color(0xFF303031)
        : const Color(0xFF654211);

    return Material(
      color: colorFondoCita,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 3, 4, 1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cita.etiqueta,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorTextoCita,
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: onClose,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: colorFondoCerrar,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.close, size: 13, color: colorTextoCita),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
