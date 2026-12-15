import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

/// Shared building blocks for the Admin Reports centre screens:
/// scaffold with modern header, filter dropdowns, KPI tiles,
/// count-up money and the gradient Download PDF button — all in
/// the existing glass/AppColors design language.

/// Inner-screen scaffold: modern gradient header fixed on top,
/// centred max-width body scrolling below it (full multi-column
/// width on web, dense stacked on mobile). On web (>=1024) only
/// the header is pinned and [summary] scrolls together with
/// [child]; on mobile/tablet (<1024) the header and [summary]
/// stay fixed and only [child] below scrolls.
class ReportScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;

  /// Optional summary band/card: fixed below the header on
  /// mobile/tablet, first item in the scroll view on web.
  final Widget? summary;
  final Widget child;

  const ReportScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    this.summary,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final width = MediaQuery.of(context).size.width;
    final wide = width >= kWebBreakpoint;
    final horizontal = wide ? 28.0 : (compact ? 14.0 : 16.0);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // + horizontal padding each side, so the header/body
            // content width stays capped at 1160 exactly as when
            // the padding sat outside the constrained box.
            constraints: BoxConstraints(maxWidth: 1160 + horizontal * 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    wide ? 22 : (compact ? 11 : 14),
                    horizontal,
                    0,
                  ),
                  child: ModernInnerHeader(
                    title: title,
                    subtitle: subtitle,
                    icon: icon,
                    gradientColors: gradientColors,
                    onBack: () => Get.back(),
                  ),
                ),
                if (!wide && summary != null) ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      compact ? 12 : 16,
                      horizontal,
                      0,
                    ),
                    child: summary,
                  ),
                  SizedBox(height: compact ? 12 : 16),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      (!wide && summary != null) ? 0 : (compact ? 12 : 16),
                      horizontal,
                      wide ? 420 : 32,
                    ),
                    child: (wide && summary != null)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              summary!,
                              SizedBox(height: compact ? 12 : 16),
                              child,
                            ],
                          )
                        : child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Labelled dropdown in a soft white field, used for the
/// class / month / test filters.
class ReportFilterDropdown<T> extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const ReportFilterDropdown({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    dropdownColor: AppColors.surfaceRaised,
                    value: value,
                    isExpanded: true,
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 12.5 : 13.5,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                    ),
                    items: items,
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small KPI tile: tinted icon, count-up value, label.
class ReportKpiTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget value;
  final Color color;

  const ReportKpiTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return SoftCard(
      tint: color,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 12,
        compact ? 12 : 14,
        compact ? 10 : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  bandShade(Color.lerp(color, Colors.white, 0.22)!),
                  bandShade(color),
                ],
              ),
              borderRadius: BorderRadius.circular(11),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(compact ? 0.2 : 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: value,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

TextStyle get kKpiValueStyle => TextStyle(
  color: AppColors.textPrimary,
  fontSize: 19,
  fontWeight: FontWeight.w900,
  letterSpacing: -0.4,
);

/// Count-up rupee amount, e.g. "Rs. 1,25,000" animating in.
class MoneyCountUp extends StatelessWidget {
  final int amount;
  final TextStyle? _style;

  TextStyle get style => _style ?? kKpiValueStyle;

  const MoneyCountUp({super.key, required this.amount, TextStyle? style})
    : _style = style;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    // KPI numbers step down on mobile (19 -> 17.5).
    final effectiveStyle = compact && (style.fontSize ?? 0) >= 19
        ? style.copyWith(fontSize: 17.5)
        : style;
    final format = NumberFormat('#,##0');
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: amount),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) =>
          Text('Rs. ${format.format(value)}', style: effectiveStyle),
    );
  }
}

/// Gradient Download PDF button with a busy state.
class DownloadPdfButton extends StatelessWidget {
  final bool busy;
  final bool enabled;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const DownloadPdfButton({
    super.key,
    required this.busy,
    this.enabled = true,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final active = enabled && !busy;
    return PressScale(
      onTap: active ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: compact ? 48 : 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: bandGradient(gradientColors),
            ),
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(compact ? 0.23 : 0.35),
                blurRadius: compact ? 12 : 18,
                offset: Offset(0, compact ? 5 : 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              else
                Icon(
                  Icons.picture_as_pdf_rounded,
                  color: Colors.white,
                  size: compact ? 19 : 21,
                ),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  busy ? 'Preparing PDF...' : 'Download PDF',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 14 : 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section heading inside a preview card.
class ReportSectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  final Color color;

  const ReportSectionTitle({
    super.key,
    required this.title,
    this.trailing,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Row(
      children: [
        Container(
          width: 4,
          height: 17,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 14 : 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              trailing!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Tinted status pill (PAID / UNPAID / OVERDUE / Draft...).
class ReportStatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const ReportStatusPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

Color voucherStatusColor(String status) {
  switch (status) {
    case 'paid':
      return AppColors.fees;
    case 'overdue':
      return AppColors.notification;
    default:
      return AppColors.unpaid;
  }
}

/// Loading placeholder while a report query runs.
class ReportLoading extends StatelessWidget {
  final String message;
  final Color? _color;

  Color get color => _color ?? AppColors.primary;

  const ReportLoading({
    super.key,
    this.message = 'Loading report...',
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GentleFloat(
            child: Container(
              width: compact ? 60 : 72,
              height: compact ? 60 : 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withOpacity(0.16), color.withOpacity(0.07)],
                ),
                borderRadius: BorderRadius.circular(compact ? 18 : 24),
                border: Border.all(color: color.withOpacity(0.20)),
              ),
              child: Center(
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 12 : 16),
          Text(
            message,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Friendly error state with a retry button.
class ReportError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ReportError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return SoftCard(
      tint: AppColors.notification,
      padding: EdgeInsets.all(compact ? 14 : 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: AppColors.notification,
            size: 38,
          ),
          SizedBox(height: compact ? 9 : 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 12.5 : 13.5,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          SizedBox(height: compact ? 12 : 16),
          PressScale(
            onTap: onRetry,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 19 : 22,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                gradient: AppColors.welcomeGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, color: Colors.white, size: 17),
                  SizedBox(width: 7),
                  Text(
                    'Try Again',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 12.5 : 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Runs a PDF build + share, showing a friendly snackbar on
/// failure. Returns true when the share/print flow completed.
Future<bool> downloadReportPdf({
  required Future<List<int>> Function() build,
  required String filename,
  required Future<void> Function(List<int> bytes, String filename) share,
}) async {
  try {
    final bytes = await build();
    await share(bytes, filename);
    return true;
  } catch (e) {
    Get.snackbar(
      'Download Failed',
      'The report PDF could not be prepared. Please try again.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
    );
    return false;
  }
}

/// Lays KPI tiles out in a responsive row/grid: all in one row on
/// wide screens, two per row on phones.
class KpiGrid extends StatelessWidget {
  final List<Widget> tiles;

  const KpiGrid({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 760
            ? tiles.length
            : (tiles.length > 2 ? 2 : tiles.length);
        final rows = <Widget>[];
        for (var i = 0; i < tiles.length; i += perRow) {
          final slice = tiles.sublist(
            i,
            i + perRow > tiles.length ? tiles.length : i + perRow,
          );
          if (rows.isNotEmpty) rows.add(SizedBox(height: compact ? 9 : 12));
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < slice.length; j++) ...[
                  if (j > 0) SizedBox(width: compact ? 10 : 12),
                  Expanded(child: slice[j]),
                ],
                // Keep a short last row the same tile width.
                for (var j = slice.length; j < perRow; j++) ...[
                  SizedBox(width: compact ? 10 : 12),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ],
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}
