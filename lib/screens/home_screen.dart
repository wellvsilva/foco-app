import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/timer_controller.dart';
import '../widgets/banner_ad_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerController>();
    final isFocus = timer.phase == TimerPhase.focus;

    return Scaffold(
      appBar: AppBar(title: const Text('Foco')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isFocus ? 'Foco' : 'Pausa',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              _formatDuration(timer.remaining),
              style: Theme.of(context)
                  .textTheme
                  .displayLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: timer.isRunning ? timer.pause : timer.start,
                  icon: Icon(timer.isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(timer.isRunning ? 'Pausar' : 'Iniciar'),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: timer.reset,
                  icon: const Icon(Icons.replay),
                  label: const Text('Reiniciar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: timer.skip,
              child: const Text('Pular para a próxima fase'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SafeArea(child: BannerAdWidget()),
    );
  }
}
