import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/stats_service.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatCard(
            icon: Icons.local_fire_department,
            label: 'Streak de dias consecutivos',
            value: '${stats.streak}',
          ),
          _StatCard(
            icon: Icons.today,
            label: 'Sessões completadas hoje',
            value: '${stats.sessionsToday}',
          ),
          _StatCard(
            icon: Icons.calendar_view_week,
            label: 'Sessões nos últimos 7 dias',
            value: '${stats.sessionsLast7Days}',
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
