import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';

/// Animated fees analytics: collection donut with count-up
/// percentage, stat tiles, per-class collection bars and a
/// month-by-month collected vs outstanding chart. Everything
/// animates in when the card appears.
class FeeAnalyticsCard extends StatelessWidget {
  final List<Map<String, dynamic>> vouchers;

  const FeeAnalyticsCard({super.key, required this.vouchers});

  String _money(int amount) => 'Rs ${NumberFormat('#,###').format(amount)}';

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    var collected = 0;
    var outstanding = 0;
    var paidCount = 0;
    var defaulterCount = 0;
    final byClass = <String, List<int>>{}; // class -> [collected, total]
    final byMonth = <String, List<int>>{}; // month -> [collected, outstanding]

    for (final v in vouchers) {
      final total = (v['total'] as num?)?.toInt() ?? 0;
      final paid = v['status'] == 'paid';
      if (paid) {
        collected += total;
        paidCount++;
      } else {
        outstanding += total;
        defaulterCount++;
      }
      final className = (v['className'] ?? '').toString();
      final classRow = byClass.putIfAbsent(className, () => [0, 0]);
      classRow[1] += total;
      if (paid) classRow[0] += total;

      final month = (v['month'] ?? '').toString();
      final monthRow = byMonth.putIfAbsent(month, () => [0, 0]);
      if (paid) {
        monthRow[0] += total;
      } else {
        monthRow[1] += total;
      }
    }

    final grandTotal = collected + outstanding;
    final fraction = grandTotal == 0 ? 0.0 : collected / grandTotal;

    final classNames = byClass.keys.toList()..sort(_classOrder);
    final months = byMonth.keys.toList()
      ..sort((a, b) => _monthDate(a).compareTo(_monthDate(b)));
    final recentMonths = months.length > 6
        ? months.sublist(months.length - 6)
        : months;
    var monthMax = 1;
    for (final m in recentMonths) {
      monthMax = math.max(monthMax, byMonth[m]![0] + byMonth[m]![1]);
    }

    return Container(
      padding: EdgeInsets.all(compact ? 13 : 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(compact ? 18 : 24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.05),
            blurRadius: compact ? 12 : 18,
            offset: Offset(0, compact ? 4 : 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                Icon(
                  Icons.insights_rounded,
                  color: AppColors.fees,
                  size: compact ? 18 : 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Fees Analytics',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 15 : 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 12 : 16),

          // Donut + legend stats
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Row(
              children: [
                _DonutChart(fraction: fraction),
                SizedBox(width: compact ? 12 : 18),
                Expanded(
                  child: Column(
                    children: [
                      _statRow(
                        compact,
                        AppColors.fees,
                        'Collected',
                        collected,
                        paidCount,
                        'paid',
                      ),
                      SizedBox(height: compact ? 9 : 12),
                      _statRow(
                        compact,
                        AppColors.notification,
                        'Outstanding',
                        outstanding,
                        defaulterCount,
                        'defaulters',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (classNames.isNotEmpty) ...[
            SizedBox(height: compact ? 12 : 20),
            FadeSlideIn(
              delay: Duration(milliseconds: 220),
              child: Text(
                'Collection by Class',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 12.5 : 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: compact ? 8 : 10),
            for (var i = 0; i < classNames.length; i++)
              _classBar(
                compact,
                classNames[i],
                byClass[classNames[i]]![0],
                byClass[classNames[i]]![1],
                i,
              ),
          ],

          if (recentMonths.length > 1) ...[
            SizedBox(height: compact ? 12 : 20),
            FadeSlideIn(
              delay: Duration(milliseconds: 320),
              child: Text(
                'Month by Month',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 12.5 : 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: compact ? 9 : 12),
            SizedBox(
              height: compact ? 112 : 132,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < recentMonths.length; i++)
                    Expanded(
                      child: _monthBars(
                        compact,
                        recentMonths[i],
                        byMonth[recentMonths[i]]![0],
                        byMonth[recentMonths[i]]![1],
                        monthMax,
                        i,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: compact ? 12 : 16,
              runSpacing: 6,
              children: [
                _LegendDot(color: AppColors.fees, label: 'Collected'),
                _LegendDot(color: AppColors.notification, label: 'Outstanding'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statRow(
    bool compact,
    Color color,
    String label,
    int amount,
    int count,
    String countLabel,
  ) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _CountUp(
                value: amount,
                builder: (v) => Text(
                  _money(v),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 15 : 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$count $countLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _classBar(
    bool compact,
    String className,
    int collected,
    int total,
    int index,
  ) {
    final fraction = total == 0 ? 0.0 : collected / total;
    final percent = (fraction * 100).round();
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 8 : 10),
      child: Row(
        children: [
          SizedBox(
            width: compact ? 96 : 140,
            child: Text(
              className.isEmpty ? '—' : className,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  Container(height: 14, color: AppColors.background),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: fraction),
                    duration: Duration(milliseconds: 700 + index * 110),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) {
                      return FractionallySizedBox(
                        widthFactor: t.clamp(0.0, 1.0),
                        child: Container(
                          height: 14,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.fees, AppColors.homework],
                            ),
                            borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(8),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          SizedBox(
            width: compact ? 104 : 124,
            child: _CountUp(
              value: percent,
              builder: (v) => Text(
                '$v% • ${_money(collected)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthBars(
    bool compact,
    String month,
    int collected,
    int outstanding,
    int maxTotal,
    int index,
  ) {
    final chartHeight = compact ? 78.0 : 96.0;
    Widget bar(int amount, Color color, int delayMs) {
      final h = maxTotal == 0 ? 0.0 : amount / maxTotal * chartHeight;
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: h),
        duration: Duration(milliseconds: 650 + delayMs),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) {
          return Container(
            width: 13,
            height: t < 3 && amount > 0 ? 3 : t,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(5),
              ),
            ),
          );
        },
      );
    }

    final label = _monthDate(month).year == 1970
        ? month
        : DateFormat('MMM').format(_monthDate(month));
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            bar(collected, AppColors.fees, index * 90),
            const SizedBox(width: 3),
            bar(outstanding, AppColors.notification, index * 90 + 60),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  static DateTime _monthDate(String month) {
    try {
      return DateFormat('MMMM yyyy').parse(month);
    } catch (_) {
      return DateTime(1970);
    }
  }

  static int _classOrder(String a, String b) {
    int rank(String name) {
      if (name == 'Nursery') return 0;
      if (name == 'Prep') return 1;
      final n = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), ''));
      return n == null ? 99 : n + 1;
    }

    return rank(a).compareTo(rank(b));
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Count-up number that animates from 0 to [value] on appear.
class _CountUp extends StatelessWidget {
  final int value;
  final Widget Function(int) builder;

  const _CountUp({required this.value, required this.builder});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => builder(v),
    );
  }
}

/// Animated donut: green collected arc sweeps in, percentage
/// counts up in the centre.
class _DonutChart extends StatelessWidget {
  final double fraction;

  const _DonutChart({required this.fraction});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return SizedBox(
          width: compact ? 104 : 128,
          height: compact ? 104 : 128,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(compact ? 104 : 128, compact ? 104 : 128),
                painter: _DonutPainter(t, dark: AppColors.dark),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(t * 100).round()}%',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 20 : 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'collected',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double fraction;

  /// Carried only so toggling Dark Mode repaints the arc/track
  /// colours, which are read from AppColors inside [paint].
  final bool dark;

  _DonutPainter(this.fraction, {required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 15.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.notification.withOpacity(0.16);
    canvas.drawArc(rect, 0, math.pi * 2, false, base);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = AppColors.fees;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * fraction.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.dark != dark;
}
