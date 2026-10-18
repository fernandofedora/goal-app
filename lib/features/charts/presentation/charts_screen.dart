import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached.dart';
import '../../../core/ui/common.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/user_scope.dart';

class CategorySeries {
  const CategorySeries({
    required this.id,
    required this.name,
    required this.color,
    required this.values,
  });

  final int id;
  final String name;
  final Color color;

  /// Gasto por mes (12 valores, enero..diciembre).
  final List<double> values;

  double get total => values.fold(0, (s, v) => s + v);
}

/// `GET /stats/categories-timeline?period=YYYY` (granularidad mensual),
/// reorganizado como una serie por categoría, de mayor a menor gasto.
List<CategorySeries> parseTimeline(Map<String, dynamic> json) {
  final series = (json['series'] as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>();
  final categories = (json['categories'] as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>();
  final result = [
    for (final c in categories)
      CategorySeries(
        id: c['id'] as int,
        name: (c['name'] as String?) ?? '',
        color: parseHexColor(c['color']),
        values: List.generate(12, (m) {
          final row = m < series.length ? series[m] : const {};
          return toDouble(row['cat_${c['id']}']);
        }),
      ),
  ]..sort((a, b) => b.total.compareTo(a.total));
  return result.where((s) => s.total > 0).toList();
}

final timelineProvider = FutureProvider.family<List<CategorySeries>, int>((
  ref,
  year,
) {
  ref.watchUserId();
  final dio = ref.watch(dioProvider);
  return cachedFetch(ref, 'timeline:$year', () async {
    try {
      final res = await dio.get<Map<String, dynamic>>(
        '/stats/categories-timeline',
        queryParameters: {'period': '$year'},
      );
      return res.data;
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }, (json) => parseTimeline(json! as Map<String, dynamic>));
});

/// Evolución mensual del gasto por categoría en un año.
class ChartsScreen extends ConsumerStatefulWidget {
  const ChartsScreen({super.key});

  @override
  ConsumerState<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends ConsumerState<ChartsScreen> {
  int _year = DateTime.now().year;

  /// Categorías ocultas (se alternan desde la leyenda). `null` hasta que
  /// llegan los datos del año: entonces se muestran solo las 5 mayores.
  Set<int>? _hidden;

  void _setYear(int year) => setState(() {
    _year = year;
    _hidden = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(timelineProvider(_year));
    final money = moneyFormatter(context, ref);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chartsTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _setYear(_year - 1),
              ),
              Text('$_year', style: Theme.of(context).textTheme.titleSmall),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _year >= DateTime.now().year
                    ? null
                    : () => _setYear(_year + 1),
              ),
            ],
          ),
        ),
      ),
      body: AsyncBody(
        value: value,
        onRetry: () => ref.invalidate(timelineProvider(_year)),
        builder: (series) {
          if (series.isEmpty) {
            return EmptyState(icon: Icons.show_chart, title: l10n.chartsEmpty);
          }
          final hidden = _hidden ??= {for (final s in series.skip(5)) s.id};
          final visible = series.where((s) => !hidden.contains(s.id)).toList();
          final total = series.fold<double>(0, (s, c) => s + c.total);
          return ListView(
            padding: const EdgeInsets.all(Space.gutter),
            children: [
              Text(
                l10n.chartsTotalYear('$_year'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              AmountText(
                total,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: Space.lg),
              SizedBox(height: 240, child: _LineChart(visible)),
              const SizedBox(height: Space.lg),
              Card(
                child: Column(
                  children: [
                    for (final s in series)
                      CheckboxListTile(
                        value: !hidden.contains(s.id),
                        onChanged: (on) => setState(() {
                          on == true ? hidden.remove(s.id) : hidden.add(s.id);
                        }),
                        controlAffinity: ListTileControlAffinity.leading,
                        secondary: Text(money(s.total)),
                        title: Row(
                          children: [
                            ColorDot(s.color),
                            const SizedBox(width: Space.sm),
                            Expanded(child: Text(s.name)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart(this.series);

  final List<CategorySeries> series;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final months = DateFormat.MMM(locale);
    final maxY = series.fold<double>(
      0,
      (m, s) => s.values.fold(m, (a, v) => v > a ? v : a),
    );
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 11,
        minY: 0,
        maxY: maxY <= 0 ? 1 : maxY * 1.15,
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              // El máximo (con margen) no cae en la grilla: se omite para
              // que no se encime con la etiqueta de abajo.
              getTitlesWidget: (v, meta) => v == meta.max
                  ? const SizedBox.shrink()
                  : Text(
                      NumberFormat.compact(locale: locale).format(v),
                      style: labelStyle,
                    ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 2,
              getTitlesWidget: (v, meta) => Padding(
                padding: const EdgeInsets.only(top: Space.xs),
                child: Text(
                  months.format(DateTime(2000, v.toInt() + 1)),
                  style: labelStyle,
                ),
              ),
            ),
          ),
        ),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          for (final s in series)
            LineChartBarData(
              spots: [
                for (var m = 0; m < 12; m++) FlSpot(m.toDouble(), s.values[m]),
              ],
              color: s.color,
              barWidth: 3,
              // Datos mensuales: líneas rectas, sin inventar valores entre meses.
              dotData: FlDotData(checkToShowDot: (spot, _) => spot.y > 0),
            ),
        ],
      ),
    );
  }
}
