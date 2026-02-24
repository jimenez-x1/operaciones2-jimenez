// Importa Material Design
import 'package:flutter/material.dart';
// Importa el modelo Order
import '../models/order.dart';

// Pantalla de estadísticas (Stateless porque solo muestra datos)
class StatsScreen extends StatelessWidget {
  // Lista de órdenes recibida desde Home
  final List<Order> orders;

  // Constructor
  const StatsScreen({super.key, required this.orders});

  // Lista base (de acuerdo a los dropdowns del formulario)
  static const List<String> _areas = ['Motor', 'Banda', 'Compresor', 'Tablero'];
  static const List<String> _priorities = ['Baja', 'Media', 'Alta', 'Crítica'];

  // Método helper: cuenta cuántas órdenes cumplen una condición
  int _countWhere(bool Function(Order o) test) {
    int c = 0;
    for (final o in orders) {
      if (test(o)) c++;
    }
    return c;
  }

  // Método helper: devuelve el texto de "Top" (más frecuente) en una lista de candidatos
  String _mostFrequent({
    required List<String> candidates,
    required String Function(Order o) selector,
  }) {
    String best = candidates.first;
    int bestCount = -1;

    for (final item in candidates) {
      final count = _countWhere((o) => selector(o) == item);
      if (count > bestCount) {
        bestCount = count;
        best = item;
      }
    }

    // Si no hay órdenes, devuelve "-"
    if (orders.isEmpty) return '-';
    return best;
  }

  // Widget helper: tarjeta KPI
  Widget _kpiCard({
    required String title,
    required String value,
    IconData? icon,
  }) {
    return Card(
      child: ListTile(
        leading: icon == null ? null : Icon(icon),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // Widget helper: fila con barra y porcentaje
  Widget _barRow({
    required String label,
    required int count,
    required int total,
  }) {
    final double pct = total == 0 ? 0 : (count / total);
    final int pctInt = (pct * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado: "Motor (3) - 30%"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$label ($count)'),
              Text('$pctInt%'),
            ],
          ),
          const SizedBox(height: 6),
          // Barra
          LinearProgressIndicator(value: pct),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int total = orders.length;

    // Top (más frecuente)
    final String topArea = _mostFrequent(
      candidates: _areas,
      selector: (o) => o.area,
    );

    final String topPriority = _mostFrequent(
      candidates: _priorities,
      selector: (o) => o.priority,
    );

    // Conteos por prioridad
    final Map<String, int> prCounts = {
      for (final p in _priorities) p: _countWhere((o) => o.priority == p),
    };

    // Conteos por área
    final Map<String, int> areaCounts = {
      for (final a in _areas) a: _countWhere((o) => o.area == a),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: total == 0
            ? const Center(
                child: Text('No hay órdenes registradas para generar estadísticas'),
              )
            : ListView(
                children: [
                  // KPIs
                  _kpiCard(
                    title: 'Total de órdenes',
                    value: '$total',
                    icon: Icons.assignment,
                  ),
                  _kpiCard(
                    title: 'Área más frecuente',
                    value: topArea,
                    icon: Icons.factory,
                  ),
                  _kpiCard(
                    title: 'Prioridad más frecuente',
                    value: topPriority,
                    icon: Icons.flag,
                  ),

                  const SizedBox(height: 12),

                  // Sección: Por prioridad
                  const Text(
                    'Órdenes por prioridad',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          for (final p in _priorities)
                            _barRow(
                              label: p,
                              count: prCounts[p] ?? 0,
                              total: total,
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Sección: Por área
                  const Text(
                    'Órdenes por área',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          for (final a in _areas)
                            _barRow(
                              label: a,
                              count: areaCounts[a] ?? 0,
                              total: total,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}