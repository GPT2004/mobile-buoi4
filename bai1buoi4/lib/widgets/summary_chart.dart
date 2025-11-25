// lib/widgets/summary_chart.dart
import 'dart:math';
import 'package:flutter/material.dart';

class SummaryChart extends StatelessWidget {
  final Map<String, double> dataByCategory;
  final double height;

  const SummaryChart({
    Key? key,
    this.dataByCategory = const {},
    this.height = 180,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final map = Map<String, double>.from(dataByCategory);
    if (map.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('No data yet', style: TextStyle(color: Colors.grey[600])),
        ),
      );
    }

    final entries = map.entries.toList();
    final total = entries.fold<double>(0, (s, e) => s + e.value);

    // Keep predictable color palette
    final colors = [
      theme.colorScheme.primary,
      Colors.orangeAccent,
      Colors.green,
      Colors.purpleAccent,
      Colors.teal,
      Colors.redAccent,
      Colors.brown,
      Colors.indigo,
    ];

    return SizedBox(
      height: height,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Chart area
              Expanded(
                flex: 2,
                child: Center(
                  child: CustomPaint(
                    size: Size(height * 0.9, height * 0.9),
                    painter: _DonutPainter(entries, colors),
                    child: SizedBox(
                      width: height * 0.9,
                      height: height * 0.9,
                      // Center label (total)
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatCurrency(total),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('Total', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Legend
              Expanded(
                flex: 3,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(entries.length, (i) {
                      final e = entries[i];
                      final pct = total > 0 ? (e.value / total) * 100 : 0.0;
                      final color = colors[i % colors.length];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(3),
                                boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 4, offset: Offset(0,1))],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                e.key,
                                style: const TextStyle(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(e.value.toStringAsFixed(0), style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                            const SizedBox(width: 6),
                            Text('${pct.toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double n) {
    if (n >= 1000000) return '${(n/1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n/1000).toStringAsFixed(0)}k';
    return n.toStringAsFixed(0);
  }
}

class _DonutPainter extends CustomPainter {
  final List<MapEntry<String, double>> entries;
  final List<Color> palette;

  _DonutPainter(this.entries, this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final total = entries.fold<double>(0.0, (s, e) => s + e.value);
    if (total <= 0) return;

    final center = Offset(size.width/2, size.height/2);
    final radius = min(size.width, size.height) * 0.45;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.28 // donut thickness
      ..strokeCap = StrokeCap.butt;

    double start = -pi/2;
    for (int i = 0; i < entries.length; i++) {
      final sweep = (entries[i].value / total) * 2 * pi;
      paint.color = palette[i % palette.length];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }

    // optional inner circle to make center clean (not required because stroke creates hole)
    final innerPaint = Paint()..color = Colors.white.withOpacity(0.0);
    canvas.drawCircle(center, radius * 0.56, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
