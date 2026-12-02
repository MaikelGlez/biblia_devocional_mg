import 'dart:async';
import 'dart:convert';

import 'package:biblia_devocional_mg/otros/formateador_cita_biblica.dart';
import 'package:biblia_devocional_mg/otros/medidor_pantalla.dart';
import 'package:biblia_devocional_mg/otros/repositorio_biblia.dart';
import 'package:biblia_devocional_mg/otros/tema.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_bienvenida.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_buscar.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_elegir_pasaje.dart';
import 'package:biblia_devocional_mg/pantallas/pantalla_configuracion.dart';
import 'package:biblia_devocional_mg/widgets/barra_seleccion_versiculos.dart';
import 'package:biblia_devocional_mg/widgets/boton_lectura.dart';
import 'package:biblia_devocional_mg/widgets/fila_citas_fijadas.dart';
import 'package:biblia_devocional_mg/widgets/mi_boton_icono.dart';
import 'package:biblia_devocional_mg/widgets/selector_capitulo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PantallaDeInicio extends StatefulWidget {
  /// Desplazamiento vertical opcional bajo la AppBar para el cartel de copia.
  final double? margenInferiorCartelCopia;

  /// Ancho máximo del cartel de confirmación al copiar en cualquier pantalla.
  final double anchoMaximoCartelCopia;

  const PantallaDeInicio({
    super.key,
    this.margenInferiorCartelCopia,
    this.anchoMaximoCartelCopia = 420,
  });

  @override
  State<PantallaDeInicio> createState() => _PantallaDeInicioState();
}

class _PantallaDeInicioState extends State<PantallaDeInicio> {
  static const String _claveUltimoLibro = 'ultimo_pasaje_libro';
  static const String _claveUltimoCapitulo = 'ultimo_pasaje_capitulo';
  static const String _claveUltimoVersiculo = 'ultimo_pasaje_versiculo';
  static const String _claveCitasFijadas = 'citas_fijadas_lista';
  static const String _claveFilaPinVisible = 'fila_pin_visible';

  static const double _tamanoLetraMinimo = 12.0;
  static const double _tamanoLetraMaximo = 48.0;
  static const double _pasoZoomCtrlScroll = 2.0;

  PasajeSeleccionado? _pasajeActual;
  bool _esPantallaCompleta = false;
  bool _cambiandoPantallaCompleta = false;

  // Fila de citas fijadas (pin)
  bool _mostrarFilaPin = false;
  List<CitaFijadaItem> _citasFijadas = const [];

  // Guardamos toda la Biblia aquí para poder navegar entre capítulos y libros
  List<LibroBiblia> _todosLosLibros = [];

  // Control de scroll y claves por número de versículo
  final ScrollController _controladorScroll = ScrollController();
  final GlobalKey _claveViewportScroll = GlobalKey();
  final Map<int, GlobalKey> _clavesVersiculos = {};

  // Foco y seguimiento explícito de Ctrl/Shift en escritorio (Linux Mint)
  final FocusNode _nodoFocoTeclado = FocusNode(debugLabel: 'lector_biblia');
  bool _ctrlTeclaAbajo = false;
  bool _shiftTeclaAbajo = false;

  // Variables para controlar el tamaño de la letra (Pellizco o Ctrl + Scroll)
  double _tamanoLetra = 18.0;
  double _tamanoLetraBase = 18.0;
  bool _huboPellizco = false;
  DateTime? _ultimoZoomRueda;

  // Variables para selección y copia de versículos
  final Set<int> _versiculosSeleccionados = <int>{};
  bool get _modoSeleccionActivo => _versiculosSeleccionados.isNotEmpty;

  // Estado de selección con Shift, Ctrl y arrastre con ratón en PC
  int? _ultimoVersiculoAncla;
  int? _ultimoVersiculoArrastrado;
  int? _versiculoCtrlPendiente;
  bool _ctrlArrastrando = false;
  bool _ignorarSiguienteTapCtrl = false;
  bool _arrastrandoSeleccion = false;
  bool _ratonPrimarioAbajo = false;

  // =========================================================================
  // Lectura en voz alta (TTS) — toda la lógica vive en BotonLectura.
  // =========================================================================
  final GlobalKey<BotonLecturaState> _claveBotonLectura = GlobalKey();
  bool _estaLeyendo = false;
  int? _versiculoLeyendo;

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

  void _detenerLecturaSegura() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }
    try {
      _claveBotonLectura.currentState?.detener(manual: true);
    } catch (_) {
      if (mounted && (_estaLeyendo || _versiculoLeyendo != null)) {
        setState(() {
          _estaLeyendo = false;
          _versiculoLeyendo = null;
        });
      }
    }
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

  @override
  void initState() {
    super.initState();
    _cargarBibliaYUltimoPasaje();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_esPlataformaEscritorio && !_nodoFocoTeclado.hasFocus) {
        _nodoFocoTeclado.requestFocus();
      }
      DialogoBienvenida.mostrarSiEsPrimeraVez(context);
    });
  }

  void _aplicarIncrementoLetra(double incremento) {
    final nuevoTamano = (_tamanoLetra + incremento).clamp(
      _tamanoLetraMinimo,
      _tamanoLetraMaximo,
    );
    if (nuevoTamano == _tamanoLetra) return;
    setState(() {
      _tamanoLetra = nuevoTamano;
    });
  }

  void _alRecibirSenalPuntero(PointerSignalEvent event) {
    if (_cambiandoPantallaCompleta) return;
    if (event is! PointerScrollEvent) return;
    if (!_ctrlEstaPulsado) return;
    if (event.scrollDelta.dy == 0) return;

    final ahora = DateTime.now();
    if (_ultimoZoomRueda != null &&
        ahora.difference(_ultimoZoomRueda!).inMilliseconds < 50) {
      return;
    }
    _ultimoZoomRueda = ahora;

    final incremento = event.scrollDelta.dy < 0
        ? _pasoZoomCtrlScroll
        : -_pasoZoomCtrlScroll;
    _aplicarIncrementoLetra(incremento);
  }

  Future<void> _mostrarDialogoError(String detalle) async {
    if (!mounted) return;

    final esTiempoEsperaRed = detalle.contains('-4');
    final explicacion = esTiempoEsperaRed
        ? 'El motor de voz del dispositivo agotó el tiempo de espera de red. Comprueba tu conexión a internet o revisa los datos de voz sin conexión en los ajustes de Texto a voz del teléfono.'
        : 'No se pudo completar la lectura en voz alta en este dispositivo.';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            contentPadding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            title: Text(
              'Lectura no disponible',
              style: TextStyle(
                fontSize: MedidorPantalla.esPantallaGrande(dialogContext)
                    ? 22
                    : null,
              ),
            ),
            content: SingleChildScrollView(
              child: Text(
                '$explicacion\n\nDetalle: $detalle',
                style: TextStyle(
                  fontSize: MedidorPantalla.valorAdaptable(
                    dialogContext,
                    movil: 14,
                    grande: 17,
                  ),
                  height: 1.4,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'Aceptar',
                  semanticsLabel: 'Aceptar y cerrar diálogo de error',
                  style: TextStyle(
                    fontSize: MedidorPantalla.valorAdaptable(
                      dialogContext,
                      movil: 14,
                      grande: 17,
                    ),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cargarBibliaYUltimoPasaje() async {
    final libros = await RepositorioBiblia.instancia.obtenerLibros();
    if (!mounted || libros.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final nombreLibroGuardado = prefs.getString(_claveUltimoLibro);
    final numeroCapGuardado = prefs.getInt(_claveUltimoCapitulo);
    final numeroVerGuardado = prefs.getInt(_claveUltimoVersiculo);
    await prefs.setBool(_claveFilaPinVisible, false);
    final jsonCitas = prefs.getString(_claveCitasFijadas);

    List<CitaFijadaItem> citasCargadas = const [];
    if (jsonCitas != null && jsonCitas.isNotEmpty) {
      try {
        final decoded = jsonDecode(jsonCitas) as List<dynamic>;
        citasCargadas = decoded
            .map((e) => CitaFijadaItem.fromJson(e as Map<String, dynamic>))
            .where((c) => c.etiqueta.isNotEmpty && c.libroNombre.isNotEmpty)
            .toList();
      } catch (_) {
        citasCargadas = const [];
      }
    }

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
      _mostrarFilaPin = false;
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

  Future<void> _guardarCitasFijadas() async {
    final prefs = await SharedPreferences.getInstance();
    final codificado = jsonEncode(
      _citasFijadas.map((c) => c.toJson()).toList(),
    );
    await prefs.setString(_claveCitasFijadas, codificado);
    await prefs.setBool(_claveFilaPinVisible, _mostrarFilaPin);
  }

  Future<void> _alternarFilaPin() async {
    setState(() {
      _mostrarFilaPin = !_mostrarFilaPin;
    });
    await _guardarCitasFijadas();
  }

  VersiculoBiblia? _obtenerPrimerVersiculoVisibleActual() {
    final pasaje = _pasajeActual;
    if (pasaje == null || pasaje.capitulo.versiculos.isEmpty) return null;

    final versiculos = pasaje.capitulo.versiculos;
    final indice = _obtenerIndicePrimerVersiculoVisible(versiculos);
    if (indice >= 0 && indice < versiculos.length) {
      return versiculos[indice];
    }
    return versiculos.first;
  }

  Future<void> _agregarCitaActualAFijadas() async {
    final pasaje = _pasajeActual;
    final primerVisible = _obtenerPrimerVersiculoVisibleActual();
    if (pasaje == null || primerVisible == null) return;

    final abrev = FormateadorCitaBiblica.obtenerAbreviaturaLibro(pasaje.libro);
    final etiqueta =
        '$abrev ${pasaje.capitulo.numero}:${primerVisible.versiculo}';
    final claveUnica =
        '${pasaje.libro.nombre}_${pasaje.capitulo.numero}_${primerVisible.versiculo}';

    if (_citasFijadas.any((c) => c.claveUnica == claveUnica)) {
      return;
    }

    final nuevaCita = CitaFijadaItem(
      claveUnica: claveUnica,
      etiqueta: etiqueta,
      libroNombre: pasaje.libro.nombre,
      capitulo: pasaje.capitulo.numero,
      versiculo: primerVisible.versiculo,
    );

    setState(() {
      _citasFijadas = [..._citasFijadas, nuevaCita];
      _mostrarFilaPin = true;
    });

    await _guardarCitasFijadas();
  }

  Future<void> _eliminarCitaFijada(CitaFijadaItem cita) async {
    setState(() {
      _citasFijadas = _citasFijadas
          .where((c) => c.claveUnica != cita.claveUnica)
          .toList();
    });
    await _guardarCitasFijadas();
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
    _nodoFocoTeclado.dispose();
    _controladorScroll.dispose();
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

    final versiculo = _encontrarVersiculoEnPosicionGlobal(event.position);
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
  }

  Future<void> _copiarVersiculosSeleccionados() async {
    final pasaje = _pasajeActual;
    if (pasaje == null || _versiculosSeleccionados.isEmpty) return;

    final seleccionados = pasaje.capitulo.versiculos
        .where((v) => _versiculosSeleccionados.contains(v.versiculo))
        .toList();
    if (seleccionados.isEmpty) return;

    final textoFinal = FormateadorCitaBiblica.construirTextoParaPortapapeles(
      libro: pasaje.libro,
      numeroCapitulo: pasaje.capitulo.numero,
      versiculosSeleccionados: seleccionados,
    );

    await Clipboard.setData(ClipboardData(text: textoFinal));
    if (!mounted) return;

    _limpiarSeleccion();
  }

  int _obtenerIndicePrimerVersiculoVisible(List<VersiculoBiblia> versiculos) {
    if (versiculos.isEmpty) return 0;

    final contextoScroll = _claveViewportScroll.currentContext;
    final cajaScroll = contextoScroll?.findRenderObject() as RenderBox?;
    if (cajaScroll == null || !cajaScroll.hasSize) {
      return 0;
    }

    final superiorScroll = cajaScroll.localToGlobal(Offset.zero).dy;
    final barrasOcultas = MediaQuery.of(contextoScroll!).padding.bottom;
    final inferiorScroll =
        superiorScroll + cajaScroll.size.height - barrasOcultas;

    for (var i = 0; i < versiculos.length; i++) {
      final versiculo = versiculos[i];
      final contextoItem =
          _clavesVersiculos[versiculo.versiculo]?.currentContext;
      final cajaItem = contextoItem?.findRenderObject() as RenderBox?;
      if (cajaItem == null || !cajaItem.hasSize) continue;

      final posicionY = cajaItem.localToGlobal(Offset.zero).dy;
      final altoItem = cajaItem.size.height;

      if (posicionY + altoItem > superiorScroll + 8 &&
          posicionY < inferiorScroll) {
        return i;
      }
    }

    return 0;
  }

  void _desplazarHaciaVersiculo(
    int numeroVersiculo, {
    double alineacion = 0.12,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final claveObjetivo = _clavesVersiculos[numeroVersiculo];
      final contextoVersiculo = claveObjetivo?.currentContext;
      if (contextoVersiculo != null) {
        Scrollable.ensureVisible(
          contextoVersiculo,
          alignment: alineacion,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _establecerPasajeYDesplazar(
    PasajeSeleccionado nuevoPasaje, {
    bool guardarEnPrefs = true,
  }) {
    _detenerLecturaSegura();

    _versiculosSeleccionados.clear();
    _ultimoVersiculoAncla = null;
    _ultimoVersiculoArrastrado = null;
    _versiculoCtrlPendiente = null;
    _ctrlArrastrando = false;
    _ignorarSiguienteTapCtrl = false;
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

    _desplazarHaciaVersiculo(nuevoPasaje.versiculo.versiculo, alineacion: 0.12);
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
    final resultado = await showDialog<PasajeSeleccionado>(
      context: context,
      builder: (context) => const DialogoElegirPasaje(),
    );

    if (resultado != null && mounted) {
      _establecerPasajeYDesplazar(resultado);
    }
  }

  Future<void> _abrirBuscadorTexto() async {
    final resultado = await showDialog<PasajeSeleccionado>(
      context: context,
      builder: (context) => const DialogoBuscar(),
    );

    if (resultado != null && mounted) {
      _establecerPasajeYDesplazar(resultado);
    }
  }

  Widget _construirCuerpo(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (_pasajeActual == null) {
      return const SizedBox.shrink();
    }

    final pasaje = _pasajeActual!;
    final versiculos = pasaje.capitulo.versiculos;
    final colorNumeroVersiculo = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB57B4C)
        : const Color(0xFF4E342E);

    final colorSombreadoSeleccion = scheme.primaryContainer.withValues(
      alpha: 0.72,
    );

    final paddingSuperior = _esPantallaCompleta ? 44.0 : 16.0;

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
            ),
          Expanded(
            child: SingleChildScrollView(
              key: _claveViewportScroll,
              controller: _controladorScroll,
              padding: EdgeInsets.fromLTRB(
                20,
                paddingSuperior,
                20,
                MediaQuery.of(context).padding.bottom + 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...versiculos.map((v) {
                    final clave = _clavesVersiculos.putIfAbsent(
                      v.versiculo,
                      () => GlobalKey(),
                    );
                    final estaSiendoLeido =
                        _estaLeyendo && _versiculoLeyendo == v.versiculo;
                    final estaSeleccionado = _versiculosSeleccionados.contains(
                      v.versiculo,
                    );

                    return Padding(
                      key: clave,
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: estaSeleccionado
                            ? colorSombreadoSeleccion
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _alTocarVersiculo(v.versiculo),
                          onLongPress: () =>
                              _alMantenerPresionadoVersiculo(v.versiculo),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: _tamanoLetra,
                                  height: 1.5,
                                  fontWeight: estaSiendoLeido
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: estaSiendoLeido
                                      ? scheme.primary
                                      : colorTextoVersiculo(context),
                                ),
                                children: [
                                  TextSpan(
                                    text: '${v.versiculo} ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: estaSiendoLeido
                                          ? scheme.primary
                                          : colorNumeroVersiculo,
                                    ),
                                  ),
                                  TextSpan(text: v.texto),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  if (versiculos.isNotEmpty)
                    SizedBox(height: _tamanoLetra * 1.1),
                ],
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
    final colorActivo = Theme.of(context).colorScheme.primary;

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
                  ),
                ),
              ),
            ),
          ),
        if (_mostrarFilaPin)
          FilaCitasFijadas(
            citas: _citasFijadas,
            onAgregarCitaActual: _agregarCitaActualAFijadas,
            onSeleccionarCita: _abrirCitaFijadaEnVisor,
            onEliminarCita: _eliminarCitaFijada,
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
                  if (kIsWeb || defaultTargetPlatform != TargetPlatform.linux)
                    BotonLectura(
                      key: _claveBotonLectura,
                      obtenerVersiculos: () =>
                          _pasajeActual?.capitulo.versiculos ??
                          const <VersiculoBiblia>[],
                      obtenerIndiceInicial: () {
                        final versiculos =
                            _pasajeActual?.capitulo.versiculos ??
                            const <VersiculoBiblia>[];
                        if (versiculos.isEmpty) return 0;
                        return _obtenerIndicePrimerVersiculoVisible(versiculos);
                      },
                      onDesplazarHaciaVersiculo: (n) =>
                          _desplazarHaciaVersiculo(n, alineacion: 0.25),
                      onVersiculoLeyendoChanged: (n) {
                        if (_versiculoLeyendo == n) return;
                        setState(() => _versiculoLeyendo = n);
                      },
                      onEstadoLeyendoChanged: (v) {
                        if (_estaLeyendo == v) return;
                        setState(() => _estaLeyendo = v);
                      },
                      onError: _mostrarDialogoError,
                    ),
                  MiBotonIcono(
                    icono: Icons.push_pin,
                    tooltip: 'Fijar',
                    color: _mostrarFilaPin ? colorActivo : null,
                    alPulsar: _alternarFilaPin,
                  ),
                  MiBotonIcono(
                    icono: Icons.menu_book,
                    tooltip: 'Elegir pasaje',
                    alPulsar: _abrirSelectorPasaje,
                  ),
                  MiBotonIcono(
                    icono: Icons.search,
                    tooltip: 'Buscar',
                    alPulsar: _abrirBuscadorTexto,
                  ),
                  MiBotonIcono(
                    icono: Icons.fullscreen,
                    tooltip: 'Maximizar',
                    alPulsar: _alternarPantallaCompleta,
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
        canPop: !_esPantallaCompleta && !_estaLeyendo && !_modoSeleccionActivo,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (_modoSeleccionActivo) {
            _limpiarSeleccion();
          }
          if (_estaLeyendo) {
            _detenerLecturaSegura();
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
                                const Text('Biblia devocional'),
                                const SizedBox(width: 8),
                                Text(
                                  'MG',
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
              onPointerSignal: _alRecibirSenalPuntero,
              onPointerDown: _alIniciarPunteroCuerpo,
              onPointerMove: _alMoverPunteroCuerpo,
              onPointerUp: _alSoltarPunteroCuerpo,
              onPointerCancel: _alCancelarPunteroCuerpo,
              child: GestureDetector(
                onDoubleTap: _modoSeleccionActivo
                    ? null
                    : _alternarPantallaCompleta,
                onScaleStart: (details) {
                  _tamanoLetraBase = _tamanoLetra;
                  _huboPellizco = details.pointerCount >= 2;
                },
                onScaleUpdate: (details) {
                  if (details.pointerCount >= 2) {
                    _huboPellizco = true;
                  }
                  setState(() {
                    _tamanoLetra = (_tamanoLetraBase * details.scale).clamp(
                      _tamanoLetraMinimo,
                      _tamanoLetraMaximo,
                    );
                  });
                },
                onScaleEnd: (details) {
                  final eraPellizco = _huboPellizco || details.pointerCount > 1;
                  _huboPellizco = false;
                  if (eraPellizco ||
                      _modoSeleccionActivo ||
                      _arrastrandoSeleccion) {
                    return;
                  }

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
                child: _construirCuerpo(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
