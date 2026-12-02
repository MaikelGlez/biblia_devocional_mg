import 'package:biblia_devocional_mg/otros/repositorio_biblia.dart';
import 'package:biblia_devocional_mg/widgets/mi_boton_icono.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class BotonLectura extends StatefulWidget {
  const BotonLectura({
    super.key,
    required this.obtenerVersiculos,
    required this.obtenerIndiceInicial,
    required this.onDesplazarHaciaVersiculo,
    required this.onVersiculoLeyendoChanged,
    required this.onEstadoLeyendoChanged,
    required this.onError,
  });

  final List<VersiculoBiblia> Function() obtenerVersiculos;
  final int Function() obtenerIndiceInicial;
  final void Function(int numeroVersiculo) onDesplazarHaciaVersiculo;
  final void Function(int? numeroVersiculo) onVersiculoLeyendoChanged;
  final void Function(bool estaLeyendo) onEstadoLeyendoChanged;
  final Future<void> Function(String detalle) onError;

  @override
  State<BotonLectura> createState() => BotonLecturaState();
}

class BotonLecturaState extends State<BotonLectura> {
  FlutterTts? _tts;
  bool _leyendo = false;
  bool _cancelado = false;
  List<VersiculoBiblia> _cola = const [];
  int _indice = 0;

  bool get estaLeyendo => _leyendo;

  bool get _soportaTts =>
      kIsWeb || defaultTargetPlatform != TargetPlatform.linux;

  Future<void> alternar() async {
    if (_leyendo) {
      await detener(manual: true);
      return;
    }
    if (!_soportaTts) {
      await widget.onError('TTS no disponible en Linux.');
      return;
    }

    final versiculos = widget.obtenerVersiculos();
    if (versiculos.isEmpty) return;

    await detener(manual: true);

    final tts = FlutterTts();
    _tts = tts;
    _cancelado = false;
    _cola = versiculos;
    _indice = widget
        .obtenerIndiceInicial()
        .clamp(0, versiculos.length - 1)
        .toInt();

    try {
      await tts.awaitSpeakCompletion(false);
      await tts.setLanguage('es-ES');
      await tts.setSpeechRate(0.5);

      tts.setCompletionHandler(() {
        if (!mounted || !_leyendo || _cancelado) return;
        _indice++;
        if (_indice >= _cola.length) {
          detener(manual: true);
        } else {
          _hablar();
        }
      });

      tts.setErrorHandler((msg) {
        if (!mounted || _cancelado) return;
        detener(manual: true);
        widget.onError(msg.toString());
      });

      _setEstado(true, _cola[_indice].versiculo);
      await _hablar();
    } catch (e) {
      await detener(manual: true);
      if (mounted) await widget.onError(e.toString());
    }
  }

  Future<void> _hablar() async {
    final tts = _tts;
    if (!mounted || !_leyendo || _cancelado || tts == null) return;
    if (_indice >= _cola.length) {
      await detener(manual: true);
      return;
    }

    final v = _cola[_indice];
    _setEstado(true, v.versiculo);
    widget.onDesplazarHaciaVersiculo(v.versiculo);

    final texto = v.texto.trim();
    if (texto.isEmpty) {
      _indice++;
      await _hablar();
      return;
    }

    await tts.speak(texto);
  }

  Future<void> detener({bool manual = true}) async {
    _cancelado = manual;
    final tts = _tts;
    _tts = null;
    if (_soportaTts && tts != null) {
      try {
        await tts.stop();
      } catch (_) {}
    }
    _cola = const [];
    _indice = 0;
    if (mounted) _setEstado(false, null);
  }

  void _setEstado(bool leyendo, int? versiculo) {
    _leyendo = leyendo;
    if (mounted) setState(() {});
    widget.onEstadoLeyendoChanged(leyendo);
    widget.onVersiculoLeyendoChanged(versiculo);
  }

  @override
  void dispose() {
    _cancelado = true;
    final tts = _tts;
    _tts = null;
    if (_soportaTts && tts != null) {
      try {
        tts.stop();
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorActivo = Theme.of(context).colorScheme.primary;
    return MiBotonIcono(
      icono: _leyendo ? Icons.stop_circle : Icons.volume_up,
      tooltip: _leyendo ? 'Detener lectura' : 'Leer en voz alta',
      color: !_soportaTts
          ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)
          : (_leyendo ? colorActivo : null),
      alPulsar: alternar,
    );
  }
}
