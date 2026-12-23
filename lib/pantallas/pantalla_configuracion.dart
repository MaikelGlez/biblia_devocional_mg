import 'package:biblia_devocional_mg/otros/notificador_rojo.dart';
import 'package:biblia_devocional_mg/otros/notificador_tamano_letra.dart';
import 'package:biblia_devocional_mg/otros/theme_notifier.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_acerca_de.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_donacion.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_valorar.dart';
import 'package:biblia_devocional_mg/widgets/texto_versiculo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PantallaConfiguracion extends StatelessWidget {
  final BuildContext parentContext;

  const PantallaConfiguracion({super.key, required this.parentContext});

  Future<void> _cambiarTema(ThemeMode nuevoModo) async {
    themeNotifier.value = nuevoModo;
    final prefs = await SharedPreferences.getInstance();
    if (nuevoModo == ThemeMode.light) {
      await prefs.setString('tema_app', 'light');
    } else if (nuevoModo == ThemeMode.dark) {
      await prefs.setString('tema_app', 'dark');
    } else {
      await prefs.remove('tema_app');
    }
  }

  Future<void> _cambiarTamano(double nuevoValor) async {
    final clamped = nuevoValor.clamp(tamanoLetraMinimo, tamanoLetraMaximo);
    tamanoLetraNotifier.value = clamped;
    await guardarTamanoLetraEnPrefs(clamped);
  }

  void _abrirDialogoReemplazo(BuildContext context, Widget nuevoDialogo) {
    Navigator.of(context).pop();
    showDialog(
      context: parentContext,
      barrierDismissible: true,
      builder: (_) => nuevoDialogo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colorEtiqueta =
        AppBarTheme.of(context).foregroundColor ?? scheme.onSurface;

    return Dialog(
      alignment: Alignment.topRight,
      insetPadding: const EdgeInsets.only(top: kToolbarHeight + 8, right: 8),
      elevation: 8,
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 280),
      child: IntrinsicWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SECCIÓN 1: EL TEMA
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Tema',
                    style: TextStyle(fontSize: 16, color: colorEtiqueta),
                  ),
                  const SizedBox(width: 8),
                  _BotonTema(
                    icono: Icons.wb_sunny_outlined,
                    modo: ThemeMode.light,
                    onTap: () => _cambiarTema(ThemeMode.light),
                  ),
                  const SizedBox(width: 8),
                  _BotonTema(
                    icono: Icons.dark_mode_outlined,
                    modo: ThemeMode.dark,
                    onTap: () => _cambiarTema(ThemeMode.dark),
                  ),
                ],
              ),
              const SizedBox(height: 0),

              // SECCIÓN 1b: PALABRAS DE CRISTO EN ROJO
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Rojo',
                    style: TextStyle(
                      fontSize: 16,
                      color: TextoVersiculo.colorRojoCristo(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<bool>(
                    valueListenable: rojoNotifier,
                    builder: (context, valor, _) {
                      return SizedBox(
                        width: 36,
                        height: 20,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Switch.adaptive(
                            value: valor,
                            onChanged: (nuevo) async {
                              rojoNotifier.value = nuevo;
                              await guardarRojoEnPrefs(nuevo);
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // SECCIÓN 1c: TAMAÑO DE LETRA
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Letra',
                    style: TextStyle(fontSize: 16, color: colorEtiqueta),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<double>(
                    valueListenable: tamanoLetraNotifier,
                    builder: (context, valor, _) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _BotonTamano(
                            icono: Icons.remove,
                            onTap: valor > tamanoLetraMinimo
                                ? () => _cambiarTamano(valor - tamanoLetraPaso)
                                : null,
                          ),
                          SizedBox(
                            width: 26,
                            child: Text(
                              '${valor.round()}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.normal,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          _BotonTamano(
                            icono: Icons.add,
                            onTap: valor < tamanoLetraMaximo
                                ? () => _cambiarTamano(valor + tamanoLetraPaso)
                                : null,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Divider(color: scheme.outlineVariant, height: 1),
              const SizedBox(height: 2),

              // SECCIÓN 2: VALORAR
              _BotonMenu(
                texto: 'Valorar',
                onTap: () {
                  _abrirDialogoReemplazo(context, const DialogoValorar());
                },
              ),

              // SECCIÓN 3: DONAR
              _BotonMenu(
                texto: 'Donar',
                icono: Icons.attach_money,
                colorIcono: scheme.primary,
                onTap: () {
                  _abrirDialogoReemplazo(context, const DialogoDonacion());
                },
              ),

              // SECCIÓN 4: ACERCA DE
              _BotonMenu(
                texto: 'Acerca de',
                onTap: () {
                  _abrirDialogoReemplazo(context, const DialogoAcercaDe());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// BOTONES INTERNOS DE CONFIGURACIÓN
class _BotonTema extends StatelessWidget {
  final IconData icono;
  final ThemeMode modo;
  final VoidCallback onTap;

  const _BotonTema({
    required this.icono,
    required this.modo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool esLuna = icono == Icons.dark_mode_outlined;
    final double tamanoIcono = esLuna ? 17.0 : 14.0;
    final double paddingHorizontal = esLuna ? 2.0 : 4.0;
    final double paddingVertical = 2.0;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, temaActual, _) {
        final bool estaActivo = temaActual == modo;
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: paddingHorizontal,
              vertical: paddingVertical,
            ),
            decoration: BoxDecoration(
              color: estaActivo
                  ? scheme.primary
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icono,
              size: tamanoIcono,
              color: estaActivo ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}

class _BotonTamano extends StatelessWidget {
  final IconData icono;
  final VoidCallback? onTap;

  const _BotonTamano({required this.icono, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool activo = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icono,
          size: 14,
          color: activo
              ? scheme.onSurfaceVariant
              : scheme.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

// BOTÓN DE MENÚ
class _BotonMenu extends StatelessWidget {
  final String texto;
  final IconData? icono;
  final Color? colorIcono;
  final VoidCallback onTap;

  const _BotonMenu({
    required this.texto,
    this.icono,
    this.colorIcono,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 0.5, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              texto,
              style: TextStyle(fontSize: 15, color: scheme.onSurface),
            ),
            if (icono != null) ...[
              const SizedBox(width: 4),
              Icon(icono, color: colorIcono, size: 20),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
