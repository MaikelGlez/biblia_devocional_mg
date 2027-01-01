import 'dart:async';

import 'package:biblia_devocional_mg/otros/formateador_cita_biblica.dart';
import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/otros/notificador_rojo.dart';
import 'package:biblia_devocional_mg/otros/notificador_tamano_letra.dart';
import 'package:biblia_devocional_mg/otros/repositorio_biblia.dart';
import 'package:biblia_devocional_mg/otros/tema.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_bienvenida.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_buscar.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_elegir_pasaje.dart';
import 'package:biblia_devocional_mg/pantallas/pantalla_configuracion.dart';
import 'package:biblia_devocional_mg/widgets/barra_seleccion_versiculos.dart';
import 'package:biblia_devocional_mg/widgets/mi_boton_icono.dart';
import 'package:biblia_devocional_mg/widgets/panel_citas_fijadas.dart';
import 'package:biblia_devocional_mg/widgets/selector_capitulo.dart';
import 'package:biblia_devocional_mg/widgets/texto_versiculo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PantallaDeInicio extends StatefulWidget {
  final double? margenInferiorCartelCopia;
  final double anchoMaximoCartelCopia;

  const PantallaDeInicio({
    super.key,
    this.margenInferiorCartelCopia,
    this.anchoMaximoCartelCopia = 420,
  });

  @override
  State<PantallaDeInicio> createState() => _PantallaDeInicioState();
}

class _PantallaDeInicioState extends State<PantallaDeInicio>
    with TickerProviderStateMixin {
  static const String _claveUltimoLibro = 'ultimo_pasaje_libro';
  static const String _claveUltimoCapitulo = 'ultimo_pasaje_capitulo';
  static const String _claveUltimoVersiculo = 'ultimo_pasaje_versiculo';
  bool _panelCitasAbierto = false;

  AnimationController? _controladorOpacidadAviso;
  Animation<double>? _animacionOpacidadAviso;
  OverlayEntry? _overlayAvisoCitaFijada;
  Timer? _timerOcultarAviso;
  bool _avisoPromovidoAModal = false;

  static const Duration _duracionPulsacionLarga = Duration(milliseconds: 500);
  double _acumuladorZoom = 0;
  static const double _umbralScrollZoom = 60.0;

  PasajeSeleccionado? _pasajeActual;
  bool _esPantallaCompleta = false;
  bool _cambiandoPantallaCompleta = false;

  List<CitaFijadaItem> _citasFijadas = const [];
  List<LibroBiblia> _todosLosLibros = [];

  final ScrollController _controladorScroll = ScrollController();
  final ScrollController _controladorScrollCitas = ScrollController();
  final ScrollController _controladorScrollCitasAviso = ScrollController();
  final Map<int, GlobalKey> _clavesVersiculos = {};

  final GlobalKey _claveBotonFijar = GlobalKey();
  final GlobalKey _claveBotonBuscar = GlobalKey();
  final GlobalKey _claveBotonElegirPasaje = GlobalKey();

  final FocusNode _nodoFocoTeclado = FocusNode(debugLabel: 'lector_biblia');
  bool _ctrlTeclaAbajo = false;
  bool _shiftTeclaAbajo = false;

  final Set<int> _versiculosSeleccionados = <int>{};
  bool get _modoSeleccionActivo => _versiculosSeleccionados.isNotEmpty;

  int? _ultimoVersiculoAncla;
  int? _ultimoVersiculoArrastrado;
  int? _versiculoCtrlPendiente;
  bool _ctrlArrastrando = false;
  bool _ignorarSiguienteTapCtrl = false;
  bool _arrastrandoSeleccion = false;
  bool _ratonPrimarioAbajo = false;

  // --- Nuevos campos para arranque inmediato de arrastre ---
  bool _ignorarSiguienteTapPorArrastre = false;
  int? _versiculoInicioArrastre;
  Offset? _posicionInicialRaton;
  static const double _umbralArrastreSeleccion = 4.0;

  String? get _etiquetaCapituloActual {
    final pasaje = _pasajeActual;
    if (pasaje == null) return null;
    return '${pasaje.libro.nombre} ${pasaje.capitulo.numero}';
  }

  bool get _esPlataformaEscritorio {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  bool get _esEscritorioLinuxWindows {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows;
  }

  bool get _ctrlEstaPulsado {
    if (_ctrlTeclaAbajo) return true;
    final teclado = HardwareKeyboard.instance;
    if (teclado.isControlPressed || teclado.isMetaPressed) return true;
    final teclas = teclado.logicalKeysPressed;
    return teclas.contains(LogicalKeyboardKey.controlLeft) ||
        teclas.contains(LogicalKeyboardKey.controlRight) ||
        teclas.contains(LogicalKeyboardKey.metaLeft) ||
        teclas.contains(LogicalKeyboardKey.metaRight);
  }

  bool get _shiftEstaPulsado {
    if (_shiftTeclaAbajo) return true;
    final teclado = HardwareKeyboard.instance;
    if (teclado.isShiftPressed) return true;
    final teclas = teclado.logicalKeysPressed;
    return teclas.contains(LogicalKeyboardKey.shiftLeft) ||
        teclas.contains(LogicalKeyboardKey.shiftRight);
  }

  KeyEventResult _manejarEventoTeclado(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;

    if (event is KeyDownEvent && key == LogicalKeyboardKey.escape) {
      if (_modoSeleccionActivo) {
        _limpiarSeleccion();
        return KeyEventResult.handled;
      }
    }

    final esCtrl =
        key == LogicalKeyboardKey.controlLeft ||
        key == LogicalKeyboardKey.controlRight ||
        key == LogicalKeyboardKey.metaLeft ||
        key == LogicalKeyboardKey.metaRight;
    final esShift =
        key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight;

    if (esCtrl) {
      if (event is KeyDownEvent || event is KeyRepeatEvent) {
        _ctrlTeclaAbajo = true;
      } else if (event is KeyUpEvent) {
        _ctrlTeclaAbajo = false;
        _acumuladorZoom = 0;
      }
    }

    if (esShift) {
      if (event is KeyDownEvent || event is KeyRepeatEvent) {
        _shiftTeclaAbajo = true;
      } else if (event is KeyUpEvent) {
        _shiftTeclaAbajo = false;
      }
    }

    return KeyEventResult.ignored;
  }

  Animation<double> _asegurarControladorOpacidadAviso() {
    var controller = _controladorOpacidadAviso;
    if (controller == null) {
      // Anima opacidad ventana citas fijas
      controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320), // Fade-in
        reverseDuration: const Duration(milliseconds: 520), // Fade-out
      );
      _controladorOpacidadAviso = controller;
      _animacionOpacidadAviso = CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
      );
    }
    return _animacionOpacidadAviso!;
  }

  @override
  void initState() {
    super.initState();
    _asegurarControladorOpacidadAviso();
    _cargarBibliaYUltimoPasaje();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_esPlataformaEscritorio && !_nodoFocoTeclado.hasFocus) {
        _nodoFocoTeclado.requestFocus();
      }
      DialogoBienvenida.mostrarSiEsPrimeraVez(context);
    });
  }

  Future<void> _cargarBibliaYUltimoPasaje() async {
    final libros = await RepositorioBiblia.instancia.obtenerLibros();
    if (!mounted || libros.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final nombreLibroGuardado = prefs.getString(_claveUltimoLibro);
    final numeroCapGuardado = prefs.getInt(_claveUltimoCapitulo);
    final numeroVerGuardado = prefs.getInt(_claveUltimoVersiculo);
    final citasCargadas = await AlmacenCitasFijadas.cargar();

    PasajeSeleccionado? pasajeInicial;

    if (nombreLibroGuardado != null &&
        numeroCapGuardado != null &&
        numeroVerGuardado != null) {
      final libroEncontrado = libros.cast<LibroBiblia?>().firstWhere(
        (l) => l?.nombre == nombreLibroGuardado,
        orElse: () => null,
      );

      if (libroEncontrado != null && libroEncontrado.capitulos.isNotEmpty) {
        final capituloEncontrado = libroEncontrado.capitulos
            .cast<CapituloBiblia?>()
            .firstWhere(
              (c) => c?.numero == numeroCapGuardado,
              orElse: () => libroEncontrado.capitulos.first,
            )!;

        if (capituloEncontrado.versiculos.isNotEmpty) {
          final versiculoEncontrado = capituloEncontrado.versiculos
              .cast<VersiculoBiblia?>()
              .firstWhere(
                (v) => v?.versiculo == numeroVerGuardado,
                orElse: () => capituloEncontrado.versiculos.first,
              )!;

          pasajeInicial = PasajeSeleccionado(
            libro: libroEncontrado,
            capitulo: capituloEncontrado,
            versiculo: versiculoEncontrado,
          );
        }
      }
    }

    if (pasajeInicial == null) {
      final primerLibro = libros.first;
      if (primerLibro.capitulos.isNotEmpty &&
          primerLibro.capitulos.first.versiculos.isNotEmpty) {
        pasajeInicial = PasajeSeleccionado(
          libro: primerLibro,
          capitulo: primerLibro.capitulos.first,
          versiculo: primerLibro.capitulos.first.versiculos.first,
        );
      }
    }

    setState(() {
      _todosLosLibros = libros;
      _citasFijadas = citasCargadas;
    });

    if (pasajeInicial != null) {
      _establecerPasajeYDesplazar(pasajeInicial, guardarEnPrefs: false);
    }
  }

  Future<void> _guardarUltimoPasaje(PasajeSeleccionado pasaje) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveUltimoLibro, pasaje.libro.nombre);
    await prefs.setInt(_claveUltimoCapitulo, pasaje.capitulo.numero);
    await prefs.setInt(_claveUltimoVersiculo, pasaje.versiculo.versiculo);
  }

  double _calcularOffsetXPc(
    BuildContext context,
    GlobalKey claveBoton, {
    required double anchoContenido,
    double margenBorde = 12.0,
  }) {
    final box = claveBoton.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return 0.0;

    final centroBotonX =
        box.localToGlobal(Offset.zero).dx + (box.size.width / 2);
    final anchoPantalla = MediaQuery.sizeOf(context).width;
    final centroPantallaX = anchoPantalla / 2;

    double dx = centroBotonX - centroPantallaX;

    final izquierdaFinal = centroPantallaX + dx - (anchoContenido / 2);
    final derechaFinal = centroPantallaX + dx + (anchoContenido / 2);

    if (izquierdaFinal < margenBorde) {
      dx += margenBorde - izquierdaFinal;
    } else if (derechaFinal > anchoPantalla - margenBorde) {
      dx -= derechaFinal - (anchoPantalla - margenBorde);
    }

    return dx;
  }

  Future<T?> _mostrarDialogoSobreBoton<T>({
    required GlobalKey claveBoton,
    required double anchoEstimadoPc,
    required WidgetBuilder builder,
  }) {
    return showDialog<T>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (dialogContext) {
        final esPantallaGrande = MedidorPantalla.esPantallaGrande(
          dialogContext,
        );
        final contenido = builder(dialogContext);
        if (!esPantallaGrande) {
          return contenido;
        }

        final dx = _calcularOffsetXPc(
          dialogContext,
          claveBoton,
          anchoContenido: anchoEstimadoPc,
        );

        return Transform.translate(offset: Offset(dx, 0), child: contenido);
      },
    );
  }

  void _removerOverlayAvisoInmediato() {
    _timerOcultarAviso?.cancel();
    _timerOcultarAviso = null;
    _overlayAvisoCitaFijada?.remove();
    _overlayAvisoCitaFijada = null;
  }

  Future<void> _ocultarAvisoConAnimacion() async {
    _timerOcultarAviso?.cancel();
    _timerOcultarAviso = null;
    final entry = _overlayAvisoCitaFijada;
    final controller = _controladorOpacidadAviso;
    if (entry == null || controller == null) return;

    try {
      await controller.reverse();
    } catch (_) {
      // Ignorado si el controlador ya fue descartado.
    }

    if (_overlayAvisoCitaFijada == entry) {
      entry.remove();
      _overlayAvisoCitaFijada = null;
    }
  }

  void _mostrarAvisoTemporalPanelCitas() {
    if (!mounted || _panelCitasAbierto) return;

    final animacionOpacidad = _asegurarControladorOpacidadAviso();
    final controller = _controladorOpacidadAviso!;

    _timerOcultarAviso?.cancel();
    _avisoPromovidoAModal = false;

    if (_overlayAvisoCitaFijada == null) {
      final overlay = Overlay.of(context, rootOverlay: true);
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (overlayContext) {
          return FadeTransition(
            opacity: animacionOpacidad,
            child: IgnorePointer(
              ignoring: _avisoPromovidoAModal,
              child: Listener(
                onPointerDown: (_) {
                  if (_avisoPromovidoAModal) return;
                  _timerOcultarAviso?.cancel();
                  _avisoPromovidoAModal = true;
                  entry.remove();
                  if (_overlayAvisoCitaFijada == entry) {
                    _overlayAvisoCitaFijada = null;
                  }
                  unawaited(_abrirPanelCitasFijadas());
                },
                child: PanelCitasFijadasContenido(
                  claveBotonAncla: _claveBotonFijar,
                  controladorScroll: _controladorScrollCitasAviso,
                  citas: _citasFijadas,
                  onEliminar: _eliminarCitaFijada,
                  onAbrirCita: (cita) {
                    _removerOverlayAvisoInmediato();
                    _abrirCitaFijadaEnVisor(cita);
                  },
                ),
              ),
            ),
          );
        },
      );
      _overlayAvisoCitaFijada = entry;
      overlay.insert(entry);
    } else {
      _overlayAvisoCitaFijada!.markNeedsBuild();
    }

    controller.forward(from: 0.0);

    _timerOcultarAviso = Timer(const Duration(milliseconds: 1850), () {
      if (!mounted || _avisoPromovidoAModal) return;
      unawaited(_ocultarAvisoConAnimacion());
    });
  }

  Future<void> _abrirPanelCitasFijadas() async {
    if (_panelCitasAbierto) return;

    _removerOverlayAvisoInmediato();
    _controladorOpacidadAviso?.value = 0.0;

    _panelCitasAbierto = true;
    try {
      await mostrarPanelCitasFijadas(
        context: context,
        claveBotonAncla: _claveBotonFijar,
        controladorScroll: _controladorScrollCitas,
        citas: _citasFijadas,
        onEliminar: _eliminarCitaFijada,
        onAbrirCita: _abrirCitaFijadaEnVisor,
      );
    } finally {
      if (mounted) {
        _panelCitasAbierto = false;
      }
    }
  }

  List<VersiculoBiblia> _obtenerVersiculosSeleccionadosOrdenados() {
    final pasaje = _pasajeActual;
    if (pasaje == null || _versiculosSeleccionados.isEmpty) return const [];

    final seleccionados =
        pasaje.capitulo.versiculos
            .where((v) => _versiculosSeleccionados.contains(v.versiculo))
            .toList()
          ..sort((a, b) => a.versiculo.compareTo(b.versiculo));
    return seleccionados;
  }

  Future<void> _fijarVersiculosSeleccionados() async {
    final pasaje = _pasajeActual;
    final seleccionados = _obtenerVersiculosSeleccionadosOrdenados();
    if (pasaje == null || seleccionados.isEmpty) return;

    final primerVersiculo = seleccionados.first.versiculo;
    final textoCompleto = FormateadorCitaBiblica.construirTextoParaPortapapeles(
      libro: pasaje.libro,
      numeroCapitulo: pasaje.capitulo.numero,
      versiculosSeleccionados: seleccionados,
    );

    final abrev = FormateadorCitaBiblica.obtenerAbreviaturaLibro(pasaje.libro);
    final rango = FormateadorCitaBiblica.formatearRangoVersiculos(
      seleccionados.map((v) => v.versiculo).toList(),
    );
    final etiqueta = '$abrev ${pasaje.capitulo.numero}:$rango';
    final claveUnica =
        '${pasaje.libro.nombre}_${pasaje.capitulo.numero}_$rango';

    if (_citasFijadas.any((c) => c.claveUnica == claveUnica)) {
      _limpiarSeleccion();
      return;
    }

    final nuevaCita = CitaFijadaItem(
      claveUnica: claveUnica,
      etiqueta: etiqueta,
      libroNombre: pasaje.libro.nombre,
      capitulo: pasaje.capitulo.numero,
      versiculo: primerVersiculo,
      textoCopiado: textoCompleto,
    );

    final actualizada = [..._citasFijadas, nuevaCita];
    setState(() {
      _citasFijadas = actualizada;
    });

    await AlmacenCitasFijadas.guardar(actualizada);
    if (!mounted) return;
    _limpiarSeleccion();
    _mostrarAvisoTemporalPanelCitas();
  }

  Future<void> _fijarCapituloActualEnCitas() async {
    final pasaje = _pasajeActual;
    if (pasaje == null || pasaje.capitulo.versiculos.isEmpty) return;

    final primerVersiculo = pasaje.capitulo.versiculos.first;
    final textoCompleto = FormateadorCitaBiblica.construirTextoParaPortapapeles(
      libro: pasaje.libro,
      numeroCapitulo: pasaje.capitulo.numero,
      versiculosSeleccionados: [primerVersiculo],
    );

    final abrev = FormateadorCitaBiblica.obtenerAbreviaturaLibro(pasaje.libro);
    final rango = FormateadorCitaBiblica.formatearRangoVersiculos([
      primerVersiculo.versiculo,
    ]);
    final etiqueta = '$abrev ${pasaje.capitulo.numero}:$rango';
    final claveUnica =
        '${pasaje.libro.nombre}_${pasaje.capitulo.numero}_$rango';

    // Si ya existe esa cita (cap:1), no duplicamos, pero mostramos el
    // panel temporal para que el usuario vea que ya estaba fijada.
    if (_citasFijadas.any((c) => c.claveUnica == claveUnica)) {
      _mostrarAvisoTemporalPanelCitas();
      return;
    }

    final nuevaCita = CitaFijadaItem(
      claveUnica: claveUnica,
      etiqueta: etiqueta,
      libroNombre: pasaje.libro.nombre,
      capitulo: pasaje.capitulo.numero,
      versiculo: primerVersiculo.versiculo,
      textoCopiado: textoCompleto,
    );

    final actualizada = [..._citasFijadas, nuevaCita];
    setState(() {
      _citasFijadas = actualizada;
    });

    await AlmacenCitasFijadas.guardar(actualizada);
    if (!mounted) return;
    _mostrarAvisoTemporalPanelCitas();
  }

  Future<void> _eliminarCitaFijada(CitaFijadaItem cita) async {
    final actualizada = _citasFijadas
        .where((c) => c.claveUnica != cita.claveUnica)
        .toList();
    setState(() {
      _citasFijadas = actualizada;
    });
    await AlmacenCitasFijadas.guardar(actualizada);
    _overlayAvisoCitaFijada?.markNeedsBuild();
  }

  void _abrirCitaFijadaEnVisor(CitaFijadaItem cita) {
    if (_todosLosLibros.isEmpty) return;

    final libroEncontrado = _todosLosLibros.cast<LibroBiblia?>().firstWhere(
      (l) => l?.nombre == cita.libroNombre,
      orElse: () => null,
    );
    if (libroEncontrado == null || libroEncontrado.capitulos.isEmpty) return;

    final capituloEncontrado = libroEncontrado.capitulos
        .cast<CapituloBiblia?>()
        .firstWhere(
          (c) => c?.numero == cita.capitulo,
          orElse: () => libroEncontrado.capitulos.first,
        )!;
    if (capituloEncontrado.versiculos.isEmpty) return;

    final versiculoEncontrado = capituloEncontrado.versiculos
        .cast<VersiculoBiblia?>()
        .firstWhere(
          (v) => v?.versiculo == cita.versiculo,
          orElse: () => capituloEncontrado.versiculos.first,
        )!;

    _establecerPasajeYDesplazar(
      PasajeSeleccionado(
        libro: libroEncontrado,
        capitulo: capituloEncontrado,
        versiculo: versiculoEncontrado,
      ),
    );
  }

  @override
  void dispose() {
    _removerOverlayAvisoInmediato();
    _controladorOpacidadAviso?.dispose();
    _controladorOpacidadAviso = null;
    _animacionOpacidadAviso = null;
    _nodoFocoTeclado.dispose();
    _controladorScroll.dispose();
    _controladorScrollCitas.dispose();
    _controladorScrollCitasAviso.dispose();
    if (!_esPlataformaEscritorio) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _seleccionarRangoDesdeAHasta(int ancla, int destino) {
    final pasaje = _pasajeActual;
    if (pasaje == null || pasaje.capitulo.versiculos.isEmpty) return;

    final numeros = pasaje.capitulo.versiculos.map((v) => v.versiculo).toList();
    final idxAncla = numeros.indexOf(ancla);
    final idxDestino = numeros.indexOf(destino);
    if (idxAncla == -1 || idxDestino == -1) return;

    final inicio = idxAncla < idxDestino ? idxAncla : idxDestino;
    final fin = idxAncla > idxDestino ? idxAncla : idxDestino;

    setState(() {
      _versiculosSeleccionados
        ..clear()
        ..addAll(numeros.sublist(inicio, fin + 1));
    });
  }

  void _seleccionarRangoHasta(int destino) {
    final ancla = _ultimoVersiculoAncla ?? destino;
    _seleccionarRangoDesdeAHasta(ancla, destino);
  }

  void _alMantenerPresionadoVersiculo(int numeroVersiculo) {
    setState(() {
      _ultimoVersiculoAncla = numeroVersiculo;
      if (_versiculosSeleccionados.contains(numeroVersiculo)) {
        _versiculosSeleccionados.remove(numeroVersiculo);
      } else {
        _versiculosSeleccionados.add(numeroVersiculo);
      }
    });
  }

  void _alternarVersiculoIndividual(int numeroVersiculo) {
    setState(() {
      _ultimoVersiculoAncla = numeroVersiculo;
      if (_versiculosSeleccionados.contains(numeroVersiculo)) {
        _versiculosSeleccionados.remove(numeroVersiculo);
      } else {
        _versiculosSeleccionados.add(numeroVersiculo);
      }
    });
  }

  void _alTocarVersiculo(int numeroVersiculo) {
    if (_esPlataformaEscritorio && !_nodoFocoTeclado.hasFocus) {
      _nodoFocoTeclado.requestFocus();
    }

    if (_ignorarSiguienteTapPorArrastre) {
      _ignorarSiguienteTapPorArrastre = false;
      return;
    }

    if (_ignorarSiguienteTapCtrl) {
      _ignorarSiguienteTapCtrl = false;
      return;
    }

    final shiftPulsado = _shiftEstaPulsado;
    final ctrlPulsado = _ctrlEstaPulsado;

    if (!_modoSeleccionActivo && !shiftPulsado && !ctrlPulsado) return;

    if (shiftPulsado) {
      _seleccionarRangoHasta(numeroVersiculo);
      return;
    }

    if (ctrlPulsado) {
      _alternarVersiculoIndividual(numeroVersiculo);
      return;
    }

    _alternarVersiculoIndividual(numeroVersiculo);
  }

  void _limpiarSeleccion() {
    if (_versiculosSeleccionados.isEmpty &&
        _ultimoVersiculoAncla == null &&
        _versiculoCtrlPendiente == null) {
      return;
    }
    setState(() {
      _versiculosSeleccionados.clear();
      _ultimoVersiculoAncla = null;
      _ultimoVersiculoArrastrado = null;
      _versiculoCtrlPendiente = null;
      _ctrlArrastrando = false;
      _ignorarSiguienteTapCtrl = false;
      _ignorarSiguienteTapPorArrastre = false;
      _versiculoInicioArrastre = null;
      _posicionInicialRaton = null;
      _arrastrandoSeleccion = false;
      _ratonPrimarioAbajo = false;
    });
  }

  int? _encontrarVersiculoEnPosicionGlobal(Offset posicionGlobal) {
    for (final entry in _clavesVersiculos.entries) {
      final ctx = entry.value.currentContext;
      final box = ctx?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;

      final origen = box.localToGlobal(Offset.zero);
      final rect = origen & box.size;
      if (rect.contains(posicionGlobal)) {
        return entry.key;
      }
    }
    return null;
  }

  bool _esBotonPrincipalRatONoSinBoton(PointerEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return false;
    return event.buttons == 0 || (event.buttons & kPrimaryMouseButton) != 0;
  }

  void _alIniciarPunteroCuerpo(PointerDownEvent event) {
    if (!_esPlataformaEscritorio) return;
    if (!_nodoFocoTeclado.hasFocus) {
      _nodoFocoTeclado.requestFocus();
    }
    if (!_esBotonPrincipalRatONoSinBoton(event)) return;

    _ratonPrimarioAbajo = true;
    _ignorarSiguienteTapPorArrastre = false;
    _posicionInicialRaton = event.position;

    final versiculo = _encontrarVersiculoEnPosicionGlobal(event.position);
    _versiculoInicioArrastre = versiculo;
    if (versiculo == null) return;

    final shiftPulsado = _shiftEstaPulsado;
    final ctrlPulsado = _ctrlEstaPulsado;

    if (shiftPulsado) {
      _arrastrandoSeleccion = true;
      _ultimoVersiculoArrastrado = versiculo;
      _seleccionarRangoHasta(versiculo);
      return;
    }

    if (ctrlPulsado) {
      _versiculoCtrlPendiente = versiculo;
      _ctrlArrastrando = false;
      _ultimoVersiculoArrastrado = versiculo;
      return;
    }

    if (_modoSeleccionActivo) {
      _arrastrandoSeleccion = true;
      _ultimoVersiculoArrastrado = versiculo;
      setState(() {
        _ultimoVersiculoAncla ??= versiculo;
        _versiculosSeleccionados.add(versiculo);
      });
    }
  }

  void _alMoverPunteroCuerpo(PointerMoveEvent event) {
    if (!_esPlataformaEscritorio || !_ratonPrimarioAbajo) return;

    final versiculo = _encontrarVersiculoEnPosicionGlobal(event.position);
    if (versiculo == null) return;

    if (_versiculoCtrlPendiente != null) {
      if (versiculo != _versiculoCtrlPendiente) {
        _ctrlArrastrando = true;
        _arrastrandoSeleccion = true;
        _ultimoVersiculoAncla ??= _versiculoCtrlPendiente;
        _seleccionarRangoDesdeAHasta(_versiculoCtrlPendiente!, versiculo);
        _ultimoVersiculoArrastrado = versiculo;
      }
      return;
    }

    if (!_arrastrandoSeleccion) {
      if (_ultimoVersiculoArrastrado == null) {
        // Umbral: evita seleccionar por el jitter de un clic normal
        final inicio = _posicionInicialRaton;
        if (inicio != null &&
            (event.position - inicio).distance < _umbralArrastreSeleccion) {
          return;
        }

        // Arranque inmediato: marcamos el verso donde empezó el arrastre
        final versoInicio = _versiculoInicioArrastre ?? versiculo;
        _arrastrandoSeleccion = true;
        _ignorarSiguienteTapPorArrastre = true;
        setState(() {
          _ultimoVersiculoAncla ??= versoInicio;
          _versiculosSeleccionados.add(versoInicio);
          _versiculosSeleccionados.add(versiculo);
        });
        _ultimoVersiculoArrastrado = versiculo;
        return;
      }
      if (versiculo != _ultimoVersiculoArrastrado) {
        _arrastrandoSeleccion = true;
        setState(() {
          _ultimoVersiculoAncla ??= _ultimoVersiculoArrastrado;
          _versiculosSeleccionados.add(_ultimoVersiculoArrastrado!);
        });
        _seleccionarRangoHasta(versiculo);
        _ultimoVersiculoArrastrado = versiculo;
      }
      return;
    }

    if (versiculo == _ultimoVersiculoArrastrado) return;
    _ultimoVersiculoArrastrado = versiculo;
    _seleccionarRangoHasta(versiculo);
  }

  void _alSoltarPunteroCuerpo(PointerUpEvent event) {
    _ratonPrimarioAbajo = false;
    _versiculoInicioArrastre = null;
    _posicionInicialRaton = null;

    if (_versiculoCtrlPendiente != null) {
      final pendiente = _versiculoCtrlPendiente!;
      final estabaArrastrando = _ctrlArrastrando;
      _versiculoCtrlPendiente = null;
      _ctrlArrastrando = false;
      _arrastrandoSeleccion = false;
      _ultimoVersiculoArrastrado = null;

      if (!estabaArrastrando) {
        final versiculoSoltado = _encontrarVersiculoEnPosicionGlobal(
          event.position,
        );
        if (versiculoSoltado == null || versiculoSoltado == pendiente) {
          _ignorarSiguienteTapCtrl = true;
          _alternarVersiculoIndividual(pendiente);
        }
      }
      return;
    }

    if (!_arrastrandoSeleccion) {
      _ultimoVersiculoArrastrado = null;
      return;
    }
    _arrastrandoSeleccion = false;
    _ultimoVersiculoArrastrado = null;
  }

  void _alCancelarPunteroCuerpo(PointerCancelEvent event) {
    _ratonPrimarioAbajo = false;
    _versiculoCtrlPendiente = null;
    _ctrlArrastrando = false;
    _arrastrandoSeleccion = false;
    _ultimoVersiculoArrastrado = null;
    _versiculoInicioArrastre = null;
    _posicionInicialRaton = null;
  }

  void _alRecibirSenalPuntero(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!_esPlataformaEscritorio) return;

    if (!_ctrlEstaPulsado) {
      _acumuladorZoom = 0;
      return;
    }

    if (event.scrollDelta.dy == 0) return;

    GestureBinding.instance.pointerSignalResolver.register(
      event,
      _alResolverSenalPuntero,
    );
  }

  void _alResolverSenalPuntero(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      _procesarScrollZoom(event);
    }
  }

  void _procesarScrollZoom(PointerScrollEvent event) {
    _acumuladorZoom += event.scrollDelta.dy;

    final pasos = (_acumuladorZoom / _umbralScrollZoom).truncate();
    if (pasos == 0) return;

    _acumuladorZoom -= pasos * _umbralScrollZoom;

    final nuevoValor = (tamanoLetraNotifier.value - pasos * tamanoLetraPaso)
        .clamp(tamanoLetraMinimo, tamanoLetraMaximo);

    if (nuevoValor == tamanoLetraNotifier.value) return;

    tamanoLetraNotifier.value = nuevoValor;
    guardarTamanoLetraEnPrefs(nuevoValor);
  }

  Future<void> _copiarVersiculosSeleccionados() async {
    final pasaje = _pasajeActual;
    final seleccionados = _obtenerVersiculosSeleccionadosOrdenados();
    if (pasaje == null || seleccionados.isEmpty) return;

    final textoFinal = FormateadorCitaBiblica.construirTextoParaPortapapeles(
      libro: pasaje.libro,
      numeroCapitulo: pasaje.capitulo.numero,
      versiculosSeleccionados: seleccionados,
    );

    await Clipboard.setData(ClipboardData(text: textoFinal));
    if (!mounted) return;

    _limpiarSeleccion();
  }

  void _desplazarHaciaVersiculo(
    int numeroVersiculo, {
    double alineacion = 0.0,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final claveObjetivo = _clavesVersiculos[numeroVersiculo];
      final contextoVersiculo = claveObjetivo?.currentContext;
      if (contextoVersiculo != null) {
        Scrollable.ensureVisible(
          contextoVersiculo,
          alignment: alineacion,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _establecerPasajeYDesplazar(
    PasajeSeleccionado nuevoPasaje, {
    bool guardarEnPrefs = true,
  }) {
    _versiculosSeleccionados.clear();
    _ultimoVersiculoAncla = null;
    _ultimoVersiculoArrastrado = null;
    _versiculoCtrlPendiente = null;
    _ctrlArrastrando = false;
    _ignorarSiguienteTapCtrl = false;
    _ignorarSiguienteTapPorArrastre = false;
    _versiculoInicioArrastre = null;
    _posicionInicialRaton = null;
    _arrastrandoSeleccion = false;
    _ratonPrimarioAbajo = false;
    _clavesVersiculos.clear();
    for (final v in nuevoPasaje.capitulo.versiculos) {
      _clavesVersiculos[v.versiculo] = GlobalKey();
    }

    setState(() {
      _pasajeActual = nuevoPasaje;
    });

    if (guardarEnPrefs) {
      _guardarUltimoPasaje(nuevoPasaje);
    }

    _desplazarHaciaVersiculo(nuevoPasaje.versiculo.versiculo, alineacion: 0.0);
  }

  void _alternarPantallaCompleta() {
    if (_cambiandoPantallaCompleta) return;
    _cambiandoPantallaCompleta = true;

    final siguienteEstado = !_esPantallaCompleta;

    setState(() {
      _esPantallaCompleta = siguienteEstado;
      _cambiandoPantallaCompleta = false;
    });

    if (!_esPlataformaEscritorio) {
      Future.microtask(() {
        if (!mounted) return;
        if (siguienteEstado) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        } else {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        }
      });
    }
  }

  void _cambiarCapitulo(bool siguiente) {
    if (_pasajeActual == null || _todosLosLibros.isEmpty) return;

    final libros = _todosLosLibros;
    int libroIndex = libros.indexWhere(
      (l) => l.nombre == _pasajeActual!.libro.nombre,
    );
    if (libroIndex == -1) return;

    int capIndex = _pasajeActual!.capitulo.numero - 1;

    if (siguiente) {
      if (capIndex + 1 < libros[libroIndex].capitulos.length) {
        capIndex++;
      } else if (libroIndex + 1 < libros.length) {
        libroIndex++;
        capIndex = 0;
      } else {
        return;
      }
    } else {
      if (capIndex > 0) {
        capIndex--;
      } else if (libroIndex > 0) {
        libroIndex--;
        capIndex = libros[libroIndex].capitulos.length - 1;
      } else {
        return;
      }
    }

    final capituloDestino = libros[libroIndex].capitulos[capIndex];
    _establecerPasajeYDesplazar(
      PasajeSeleccionado(
        libro: libros[libroIndex],
        capitulo: capituloDestino,
        versiculo: capituloDestino.versiculos.first,
      ),
    );
  }

  Future<void> _abrirSelectorPasaje() async {
    final resultado = await _mostrarDialogoSobreBoton<PasajeSeleccionado>(
      claveBoton: _claveBotonElegirPasaje,
      anchoEstimadoPc: 480.0,
      builder: (context) => const DialogoElegirPasaje(),
    );

    if (resultado != null && mounted) {
      _establecerPasajeYDesplazar(resultado);
    }
  }

  Future<void> _abrirBuscadorTexto() async {
    final resultado = await _mostrarDialogoSobreBoton<PasajeSeleccionado>(
      claveBoton: _claveBotonBuscar,
      anchoEstimadoPc: 520.0,
      builder: (context) => const DialogoBuscar(),
    );

    if (resultado != null && mounted) {
      _establecerPasajeYDesplazar(resultado);
    }
  }

  Widget _construirItemVersiculo({
    required VersiculoBiblia v,
    required bool mostrarRojo,
    required double tamanoLetra,
    required Color colorNumeroVersiculo,
    required Color colorSombreadoSeleccion,
  }) {
    final clave = _clavesVersiculos.putIfAbsent(v.versiculo, () => GlobalKey());
    final estaSeleccionado = _versiculosSeleccionados.contains(v.versiculo);

    final double separacionInferior = MedidorPantalla.valorAdaptable(
      context,
      movil: 8.0,
      grande: 2.0,
    );
    final double paddingVertical = MedidorPantalla.valorAdaptable(
      context,
      movil: 6.0,
      grande: 2.0,
    );

    return Padding(
      key: clave,
      padding: EdgeInsets.only(bottom: separacionInferior),
      child: Material(
        color: estaSeleccionado ? colorSombreadoSeleccion : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _alTocarVersiculo(v.versiculo),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: paddingVertical,
            ),
            child: TextoVersiculo(
              numero: v.versiculo,
              texto: v.texto,
              mostrarRojo: mostrarRojo,
              estiloTexto: TextStyle(
                fontSize: tamanoLetra,
                height: 1.5,
                fontWeight: FontWeight.normal,
                color: colorTextoVersiculo(context),
              ),
              estiloNumero: TextStyle(
                fontSize: tamanoLetra * 0.90,
                fontWeight: FontWeight.bold,
                color: colorNumeroVersiculo,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirCuerpo(BuildContext context, bool mostrarRojo) {
    final scheme = Theme.of(context).colorScheme;

    if (_pasajeActual == null) {
      return const SizedBox.shrink();
    }

    final pasaje = _pasajeActual!;
    final versiculos = pasaje.capitulo.versiculos;
    final colorNumeroVersiculo = Theme.of(context).brightness == Brightness.dark
        ? colorSemilla.withValues(alpha: 0.42)
        : const Color(0xFF4E342E);

    final colorSombreadoSeleccion = scheme.primaryContainer.withValues(
      alpha: 0.72,
    );

    final bool esHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final double paddingSuperior;
    final double paddingInferiorExtra;
    final bool mostrarSizedBoxExtra;

    if (_esPantallaCompleta) {
      paddingSuperior = 5.0;
      paddingInferiorExtra = 0.0;
      mostrarSizedBoxExtra = true;
    } else if (esHorizontal) {
      paddingSuperior = 16.0;
      paddingInferiorExtra = 0.0;
      mostrarSizedBoxExtra = false;
    } else {
      paddingSuperior = 0.0;
      paddingInferiorExtra = 0.0;
      mostrarSizedBoxExtra = false;
    }

    final double paddingInferior =
        MediaQuery.of(context).padding.bottom + paddingInferiorExtra;

    return SafeArea(
      top: true,
      bottom: false,
      left: true,
      right: true,
      child: Column(
        children: [
          if (!_esPantallaCompleta)
            BarraCapituloDebajoAppBar(
              etiqueta: _etiquetaCapituloActual,
              alAnterior: () => _cambiarCapitulo(false),
              alSiguiente: () => _cambiarCapitulo(true),
              alTocarEtiqueta: _fijarCapituloActualEnCitas,
            ),
          Expanded(
            child: SingleChildScrollView(
              controller: _controladorScroll,
              padding: EdgeInsets.fromLTRB(
                20,
                paddingSuperior,
                20,
                paddingInferior,
              ),
              child: ValueListenableBuilder<double>(
                valueListenable: tamanoLetraNotifier,
                builder: (context, tamanoLetra, _) {
                  return Listener(
                    onPointerSignal: _alRecibirSenalPuntero,
                    child: RawGestureDetector(
                      gestures: {
                        LongPressGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              LongPressGestureRecognizer
                            >(
                              () => LongPressGestureRecognizer(
                                duration: _duracionPulsacionLarga,
                              ),
                              (LongPressGestureRecognizer instance) {
                                instance.onLongPressStart =
                                    (LongPressStartDetails details) {
                                      final versiculo =
                                          _encontrarVersiculoEnPosicionGlobal(
                                            details.globalPosition,
                                          );
                                      if (versiculo != null) {
                                        _alMantenerPresionadoVersiculo(
                                          versiculo,
                                        );
                                      }
                                    };
                              },
                            ),
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...versiculos.map(
                            (v) => _construirItemVersiculo(
                              v: v,
                              mostrarRojo: mostrarRojo,
                              tamanoLetra: tamanoLetra,
                              colorNumeroVersiculo: colorNumeroVersiculo,
                              colorSombreadoSeleccion: colorSombreadoSeleccion,
                            ),
                          ),
                          if (mostrarSizedBoxExtra && versiculos.isNotEmpty)
                            SizedBox(height: tamanoLetra * 1.1),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirBarraInferior(BuildContext context) {
    final colorBarra =
        AppBarTheme.of(context).backgroundColor ??
        Theme.of(context).colorScheme.surface;

    final esPantallaGrande = MedidorPantalla.esPantallaGrande(context);
    final esHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final anchoMovil = (!esPantallaGrande && esHorizontal)
        ? 480.0
        : double.infinity;
    final anchoMaximo = MedidorPantalla.anchoMaximoDialogo(
      context,
      movil: anchoMovil,
      grande: 520,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_modoSeleccionActivo)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: anchoMaximo),
                child: Material(
                  color: colorBarra,
                  elevation: AppBarTheme.of(context).elevation ?? 2,
                  borderRadius: BorderRadius.circular(14),
                  child: BarraSeleccionVersiculos(
                    cantidadSeleccionados: _versiculosSeleccionados.length,
                    onCancelar: _limpiarSeleccion,
                    onCopiar: _copiarVersiculosSeleccionados,
                    onFijar: _fijarVersiculosSeleccionados,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Material(
          color: colorBarra,
          elevation: AppBarTheme.of(context).elevation ?? 0,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  MiBotonIcono(
                    key: _claveBotonFijar,
                    icono: Icons.push_pin,
                    tooltip: 'Fijar',
                    alPulsar: _abrirPanelCitasFijadas,
                  ),
                  MiBotonIcono(
                    key: _claveBotonBuscar,
                    icono: Icons.search,
                    tooltip: 'Buscar',
                    alPulsar: _abrirBuscadorTexto,
                  ),
                  MiBotonIcono(
                    key: _claveBotonElegirPasaje,
                    icono: Icons.menu_book,
                    tooltip: 'Elegir pasaje',
                    alPulsar: _abrirSelectorPasaje,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final ponerDebajo = SelectorCapitulo.debeIrDebajoDeAppBar(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: esOscuro
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: PopScope(
        canPop: !_esPantallaCompleta && !_modoSeleccionActivo,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (_modoSeleccionActivo) {
            _limpiarSeleccion();
          }
          if (_esPantallaCompleta) {
            _alternarPantallaCompleta();
          }
        },
        child: Focus(
          focusNode: _nodoFocoTeclado,
          onKeyEvent: _manejarEventoTeclado,
          onFocusChange: (tieneFoco) {
            if (!tieneFoco) {
              _ctrlTeclaAbajo = false;
              _shiftTeclaAbajo = false;
              _acumuladorZoom = 0;
            }
          },
          child: Scaffold(
            extendBody: true,
            appBar: _esPantallaCompleta
                ? null
                : AppBar(
                    titleSpacing: 16,
                    title: LayoutBuilder(
                      builder: (context, constraints) {
                        final etiqueta = _etiquetaCapituloActual;
                        final mostrarEnAppBar =
                            !ponerDebajo &&
                            etiqueta != null &&
                            constraints.maxWidth >= 260;

                        return Row(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Biblia devocional',
                                  textScaler: TextScaler.linear(1.15),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'MG',
                                  textScaler: TextScaler.linear(1.15),
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (mostrarEnAppBar) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Center(
                                  child: SelectorCapitulo(
                                    etiqueta: etiqueta,
                                    alAnterior: () => _cambiarCapitulo(false),
                                    alSiguiente: () => _cambiarCapitulo(true),
                                    alTocarEtiqueta:
                                        _fijarCapituloActualEnCitas,
                                    compacto: false,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: MiBotonIcono(
                          icono: Icons.settings,
                          tooltip: 'Ajustes',
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          alPulsar: () {
                            showDialog(
                              context: context,
                              barrierColor: Colors.transparent,
                              builder: (dialogContext) =>
                                  PantallaConfiguracion(parentContext: context),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
            bottomNavigationBar: (!_esPantallaCompleta || _modoSeleccionActivo)
                ? _construirBarraInferior(context)
                : null,
            body: Listener(
              onPointerDown: _alIniciarPunteroCuerpo,
              onPointerMove: _alMoverPunteroCuerpo,
              onPointerUp: _alSoltarPunteroCuerpo,
              onPointerCancel: _alCancelarPunteroCuerpo,
              child: GestureDetector(
                onDoubleTap: (_modoSeleccionActivo || _esEscritorioLinuxWindows)
                    ? null
                    : _alternarPantallaCompleta,
                onHorizontalDragEnd: (details) {
                  if (_modoSeleccionActivo || _arrastrandoSeleccion) return;
                  final vx = details.velocity.pixelsPerSecond.dx;
                  final vy = details.velocity.pixelsPerSecond.dy;
                  if (vx.abs() > 350 && vx.abs() > vy.abs() * 1.4) {
                    if (vx > 0) {
                      _cambiarCapitulo(false);
                    } else {
                      _cambiarCapitulo(true);
                    }
                  }
                },
                child: ValueListenableBuilder<bool>(
                  valueListenable: rojoNotifier,
                  builder: (context, mostrarRojo, _) =>
                      _construirCuerpo(context, mostrarRojo),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
