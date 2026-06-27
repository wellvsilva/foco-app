import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/timer_controller.dart';
import '../services/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final timer = context.read<TimerController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Duração do foco: ${settings.focusMinutes} min'),
          Slider(
            value: settings.focusMinutes.toDouble(),
            min: 5,
            max: 60,
            divisions: 11,
            label: '${settings.focusMinutes} min',
            onChanged: (value) async {
              await settings.setFocusMinutes(value.round());
              if (!timer.isRunning) timer.reset();
            },
          ),
          const SizedBox(height: 16),
          Text('Duração da pausa: ${settings.breakMinutes} min'),
          Slider(
            value: settings.breakMinutes.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            label: '${settings.breakMinutes} min',
            onChanged: (value) async {
              await settings.setBreakMinutes(value.round());
              if (!timer.isRunning) timer.reset();
            },
          ),
          const Divider(height: 32),
          Text('Tema', style: Theme.of(context).textTheme.titleMedium),
          RadioGroup<ThemeMode>(
            groupValue: settings.themeMode,
            onChanged: (mode) => settings.setThemeMode(mode!),
            child: const Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: Text('Igual ao sistema'),
                  value: ThemeMode.system,
                ),
                RadioListTile<ThemeMode>(
                  title: Text('Claro'),
                  value: ThemeMode.light,
                ),
                RadioListTile<ThemeMode>(
                  title: Text('Escuro'),
                  value: ThemeMode.dark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
