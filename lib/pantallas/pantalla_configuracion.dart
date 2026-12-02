import 'package:biblia_devocional_mg/otros/theme_notifier.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_acerca_de.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_donacion.dart';
import 'package:biblia_devocional_mg/pantallas/dialogo_valorar.dart';
import 'package:flutter/material.dart';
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

    return Dialog(
      alignment: Alignment.topRight,
      insetPadding: const EdgeInsets.only(top: kToolbarHeight + 8, right: 8),
      elevation: 8,
      constraints: const BoxConstraints(),

      child: IntrinsicWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color:
                          (AppBarTheme.of(context).foregroundColor ??
                          scheme.onSurface),
                    ),
                  ),
                  const SizedBox(width: 8),

                  _BotonTema(
                    icono: Icons.wb_sunny_outlined,
                    modo: ThemeMode.light,
                    onTap: () => _cambiarTema(ThemeMode.light),
                  ),

                  // distancia entre sol y la luna
                  const SizedBox(width: 12),

                  _BotonTema(
                    icono: Icons.dark_mode_outlined,
                    modo: ThemeMode.dark,
                    onTap: () => _cambiarTema(ThemeMode.dark),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Divider(color: scheme.outlineVariant, height: 1),
              const SizedBox(height: 1),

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
    final double tamanoIcono = esLuna ? 22.0 : 18.0;
    final double paddingHorizontal = esLuna ? 4.0 : 8.0;
    final double paddingVertical = esLuna ? 2.0 : 4.0;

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
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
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
