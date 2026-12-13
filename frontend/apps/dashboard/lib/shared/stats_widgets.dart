import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'formatting.dart';

// ---------------------------------------------------------------------------
// Période et mise en forme (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// ?days=… lu dans l'adresse : une des périodes proposées, sinon la période par défaut.
int statsDaysFromUri(Uri uri) {
  final days = int.tryParse(uri.queryParameters['days'] ?? '');
  return statsPeriods.contains(days) ? days! : defaultStatsDays;
}

/// Adresse avec la période (omise si c'est la période par défaut).
String withStatsDays(String path, int days) => Uri(
  path: path,
  queryParameters: days == defaultStatsDays ? null : {'days': '$days'},
).toString();

/// « 7 jours », « 1 an ».
String statsPeriodLabel(int days) => days == 365 ? '1 an' : '$days jours';

/// « 12,5 % » ; « — » sans valeur (aucun visiteur).
String formatPercent(double? value) =>
    value == null ? '—' : '${value.toStringAsFixed(1).replaceAll('.', ',').replaceAll(',0', '')} %';

/// « 11/12 » : jour d'un point de série (date sans heure : champs lus tels quels).
String dayLabel(DateTime day) => '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}';

/// Montant compact pour un axe : « 950 », « 1,5 k », « 25 k », « 2,6 M », « 1,2 Md ».
String compactAmount(num value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  String short(double x) {
    final text = x >= 10 ? x.toStringAsFixed(0) : x.toStringAsFixed(1);
    return text.replaceAll('.', ',').replaceAll(RegExp(r',0$'), '');
  }

  if (abs >= 1e9) return '$sign${short(abs / 1e9)} Md';
  if (abs >= 1e6) return '$sign${short(abs / 1e6)} M';
  if (abs >= 1e3) return '$sign${short(abs / 1e3)} k';
  return '$sign${abs.round()}';
}

/// Pas des étiquettes de l'axe des jours : au plus ~8 étiquettes.
double dayLabelInterval(int count) => math.max(1, (count / 8).ceil()).toDouble();

/// Étiquette affichée pour ce jour ? Comptée depuis le dernier jour (aujourd'hui toujours
/// étiqueté), un jour sur [dayLabelInterval] : jamais deux étiquettes collées.
bool showDayLabel(int index, int count) {
  if (index < 0 || index >= count) return false;
  final step = dayLabelInterval(count).toInt();
  return (count - 1 - index) % step == 0;
}

// ---------------------------------------------------------------------------
// Couleurs des séries (palette validée : contraste, daltonisme)
// ---------------------------------------------------------------------------

/// Série 1 (vues, billets) : couleur de marque ; série 2 (visiteurs) : bleu `info` du design system.
/// Paire vérifiée avec le validateur de palette (daltonismes, vision normale, contraste ≥ 3:1 sur blanc).
const chartSeries1 = AppColors.primary;
const chartSeries2 = AppColors.info;

// ---------------------------------------------------------------------------
// Composants
// ---------------------------------------------------------------------------

/// Sélecteur de période (7, 30, 90 jours, 1 an).
class StatsPeriodSelector extends StatelessWidget {
  const StatsPeriodSelector({super.key, required this.days, required this.onChanged});

  final int days;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<int>(
    showSelectedIcon: false,
    segments: [for (final period in statsPeriods) ButtonSegment(value: period, label: Text(statsPeriodLabel(period)))],
    selected: {days},
    onSelectionChanged: (selection) => onChanged(selection.single),
  );
}

/// Indicateur chiffré : libellé, valeur, précision.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.help, this.highlight = false});

  final String label;
  final String value;
  final String? help;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: 190,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primarySoft : Theme.of(context).colorScheme.surface,
        border: Border.all(color: highlight ? AppColors.primary : AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelLarge?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          if (help != null) Text(help!, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// Cadre d'un graphique : titre, légende (≥ 2 séries), graphique, données jour par jour.
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.chart,
    required this.legend,
    required this.table,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget chart;
  final List<({String label, Color color})> legend;
  final List<(String, String)> Function() table;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (subtitle != null) Text(subtitle!, style: muted),
          if (legend.length > 1) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.lg,
              children: [
                for (final item in legend)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 16, height: 3, color: item.color),
                      const SizedBox(width: AppSpacing.xs),
                      Text(item.label, style: text.bodySmall),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SizedBox(height: 220, child: chart),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Données jour par jour', style: text.bodyMedium),
              children: [
                SizedBox(
                  height: 220,
                  child: Builder(
                    builder: (context) {
                      final rows = table();
                      return ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (_, index) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              SizedBox(width: 90, child: Text(rows[index].$1, style: muted)),
                              Expanded(child: Text(rows[index].$2, style: text.bodySmall)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Axes communs : jours en bas (`days`, dates sans heure), valeurs à gauche (`left` : mise en forme,
/// entiers par défaut).
FlTitlesData _titles(List<DateTime> days, TextStyle? style, {String Function(double value)? left}) => FlTitlesData(
  topTitles: const AxisTitles(),
  rightTitles: const AxisTitles(),
  leftTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: left == null ? 40 : 48,
      getTitlesWidget: (value, meta) {
        if (value % 1 != 0) return const SizedBox();
        return Text(left == null ? '${value.toInt()}' : left(value), style: style);
      },
    ),
  ),
  bottomTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 24,
      // Appel pour chaque jour (le pas est appliqué par showDayLabel, identique en barres et en courbes)
      interval: 1,
      getTitlesWidget: (value, meta) {
        final index = value.toInt();
        if (value % 1 != 0 || !showDayLabel(index, days.length)) return const SizedBox();
        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(dayLabel(days[index]), style: style),
        );
      },
    ),
  ),
);

FlGridData _grid() => FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.divider, strokeWidth: 1),
);

/// Plafond de l'axe vertical : au moins 4 (une série vide reste lisible).
double _maxY(Iterable<int> values) => math.max(4, values.fold(0, math.max)).toDouble() * 1.15;

/// Fréquentation : vues et visiteurs uniques par jour (deux courbes).
class TrafficChart extends StatelessWidget {
  const TrafficChart({super.key, required this.daily});

  final List<DailyPoint> daily;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final axis = text.bodySmall?.copyWith(color: AppColors.textSecondary, fontSize: 11);

    LineChartBarData line(int Function(DailyPoint) value, Color color) => LineChartBarData(
      spots: [for (final (index, point) in daily.indexed) FlSpot(index.toDouble(), value(point).toDouble())],
      color: color,
      barWidth: 2,
      isCurved: false,
      // Points seulement sur les jours non vides (pas de chapelet de points sur la ligne zéro)
      dotData: FlDotData(show: daily.length <= 31, checkToShowDot: (spot, _) => spot.y > 0),
    );

    return _ChartCard(
      title: 'Fréquentation',
      subtitle: 'Vues des fiches et visiteurs uniques par jour',
      legend: const [(label: 'Vues', color: chartSeries1), (label: 'Visiteurs', color: chartSeries2)],
      table: () => [
        for (final point in daily.reversed) (dayLabel(point.day), '${point.views} vues · ${point.visitors} visiteurs'),
      ],
      chart: daily.isEmpty
          ? const SizedBox()
          : LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(daily.length - 1, 1).toDouble(),
                minY: 0,
                maxY: _maxY(daily.map((p) => p.views)),
                gridData: _grid(),
                borderData: FlBorderData(show: false),
                titlesData: _titles([for (final point in daily) point.day], axis),
                lineBarsData: [line((p) => p.views, chartSeries1), line((p) => p.visitors, chartSeries2)],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    getTooltipItems: (spots) => [
                      for (final spot in spots)
                        LineTooltipItem(
                          spot.barIndex == 0
                              ? '${dayLabel(daily[spot.x.toInt()].day)}\n${spot.y.toInt()} vues'
                              : '${spot.y.toInt()} visiteurs',
                          const TextStyle(color: AppColors.textOnDark, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// Ventes : billets vendus par jour (barres), chiffre d'affaires dans l'infobulle.
class TicketSalesChart extends StatelessWidget {
  const TicketSalesChart({super.key, required this.daily});

  final List<DailyPoint> daily;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final axis = text.bodySmall?.copyWith(color: AppColors.textSecondary, fontSize: 11);
    final barWidth = daily.isEmpty ? 8.0 : math.max(2, math.min(14, 600 / daily.length - 2)).toDouble();

    return _ChartCard(
      title: 'Ventes',
      subtitle: 'Billets émis par jour (payants et gratuits)',
      legend: const [(label: 'Billets', color: chartSeries1)],
      table: () => [
        for (final point in daily.reversed)
          (dayLabel(point.day), '${point.ticketsSold} billets · ${fcfa(point.revenue)}'),
      ],
      chart: daily.isEmpty
          ? const SizedBox()
          : BarChart(
              BarChartData(
                minY: 0,
                maxY: _maxY(daily.map((p) => p.ticketsSold)),
                gridData: _grid(),
                borderData: FlBorderData(show: false),
                titlesData: _titles([for (final point in daily) point.day], axis),
                barGroups: [
                  for (final (index, point) in daily.indexed)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: point.ticketsSold.toDouble(),
                          color: chartSeries1,
                          width: barWidth,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    ),
                ],
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    getTooltipItem: (group, _, rod, _) {
                      final point = daily[group.x];
                      return BarTooltipItem(
                        '${dayLabel(point.day)}\n${point.ticketsSold} billets · ${fcfa(point.revenue)}',
                        const TextStyle(color: AppColors.textOnDark, fontSize: 12),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Administration : vue d'ensemble de la plateforme
// ---------------------------------------------------------------------------

/// Ventes de la plateforme : ventes brutes par jour (barres, FCFA), billets dans l'infobulle.
class AdminSalesChart extends StatelessWidget {
  const AdminSalesChart({super.key, required this.daily});

  final List<AdminDailyPoint> daily;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final axis = text.bodySmall?.copyWith(color: AppColors.textSecondary, fontSize: 11);
    final barWidth = daily.isEmpty ? 8.0 : math.max(2, math.min(14, 600 / daily.length - 2)).toDouble();

    return _ChartCard(
      title: 'Ventes',
      subtitle: 'Ventes brutes par jour (FCFA)',
      legend: const [(label: 'Ventes', color: chartSeries1)],
      table: () => [
        for (final point in daily.reversed)
          (dayLabel(point.day), '${fcfa(point.revenue)} · ${point.ticketsSold} billets'),
      ],
      chart: daily.isEmpty
          ? const SizedBox()
          : BarChart(
              BarChartData(
                minY: 0,
                maxY: _maxY(daily.map((p) => p.revenue)),
                gridData: _grid(),
                borderData: FlBorderData(show: false),
                titlesData: _titles([for (final point in daily) point.day], axis, left: compactAmount),
                barGroups: [
                  for (final (index, point) in daily.indexed)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: point.revenue.toDouble(),
                          color: chartSeries1,
                          width: barWidth,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    ),
                ],
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    getTooltipItem: (group, _, rod, _) {
                      final point = daily[group.x];
                      return BarTooltipItem(
                        '${dayLabel(point.day)}\n${fcfa(point.revenue)} · ${point.ticketsSold} billets',
                        const TextStyle(color: AppColors.textOnDark, fontSize: 12),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

/// Activité de la plateforme : inscriptions et billets émis par jour (deux courbes, même échelle).
class AdminActivityChart extends StatelessWidget {
  const AdminActivityChart({super.key, required this.daily});

  final List<AdminDailyPoint> daily;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final axis = text.bodySmall?.copyWith(color: AppColors.textSecondary, fontSize: 11);

    LineChartBarData line(int Function(AdminDailyPoint) value, Color color) => LineChartBarData(
      spots: [for (final (index, point) in daily.indexed) FlSpot(index.toDouble(), value(point).toDouble())],
      color: color,
      barWidth: 2,
      isCurved: false,
      dotData: FlDotData(show: daily.length <= 31, checkToShowDot: (spot, _) => spot.y > 0),
    );

    return _ChartCard(
      title: 'Inscriptions et billets',
      subtitle: 'Nouveaux comptes et billets émis par jour',
      legend: const [(label: 'Inscriptions', color: chartSeries1), (label: 'Billets', color: chartSeries2)],
      table: () => [
        for (final point in daily.reversed)
          (dayLabel(point.day), '${point.signups} inscriptions · ${point.ticketsSold} billets'),
      ],
      chart: daily.isEmpty
          ? const SizedBox()
          : LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(daily.length - 1, 1).toDouble(),
                minY: 0,
                maxY: _maxY(daily.expand((p) => [p.signups, p.ticketsSold])),
                gridData: _grid(),
                borderData: FlBorderData(show: false),
                titlesData: _titles([for (final point in daily) point.day], axis),
                lineBarsData: [line((p) => p.signups, chartSeries1), line((p) => p.ticketsSold, chartSeries2)],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    getTooltipItems: (spots) => [
                      for (final spot in spots)
                        LineTooltipItem(
                          spot.barIndex == 0
                              ? '${dayLabel(daily[spot.x.toInt()].day)}\n${spot.y.toInt()} inscriptions'
                              : '${spot.y.toInt()} billets',
                          const TextStyle(color: AppColors.textOnDark, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// Barre de remplissage (billets / jauge) ; rien sans jauge.
class FillBar extends StatelessWidget {
  const FillBar({super.key, required this.ratio});

  final double? ratio;

  @override
  Widget build(BuildContext context) {
    final value = ratio;
    if (value == null) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: AppRadius.mdAll,
      child: LinearProgressIndicator(
        value: value,
        minHeight: 6,
        color: AppColors.primary,
        backgroundColor: AppColors.divider,
      ),
    );
  }
}