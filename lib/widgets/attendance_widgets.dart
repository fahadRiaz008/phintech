import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart'
    show bandShade, compactMobile;
import 'package:phintech/widgets/web_layout.dart';

/// Shared building blocks for the Attendance + Results screens:
/// animated % ring, status pills, animated bars, class chips and
/// the standard inner-screen scaffold — all in the AppColors
/// scheme so the new screens sit naturally beside the polished
/// Admin screens.

Color statusColor(String status) {
  switch (status) {
    case kStatusPresent:
      return AppColors.fees;
    case kStatusAbsent:
      return AppColors.notification;
    case kStatusLeave:
      return AppColors.leave;
    default:
      return AppColors.textSecondary;
  }
}

IconData statusIcon(String status) {
  switch (status) {
    case kStatusPresent:
      return Icons.check_circle_rounded;
    case kStatusAbsent:
      return Icons.cancel_rounded;
    case kStatusLeave:
      return Icons.schedule_rounded;
    default:
      return Icons.help_outline_rounded;
  }
}

/// Standard inner screen: background, title + tagline AppBar and
/// a centred max-width body on mobile (full width on web).
class AttendanceScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget body;
  final List<Widget>? actions;

  const AttendanceScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        actions: actions,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 17.5 : 19,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: compact ? 11 : 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                ? 1160
                : 980,
          ),
          child: body,
        ),
      ),
    );
  }
}

/// Animated percentage ring with a count-up % in the centre.
class PercentRing extends StatelessWidget {
  final double percent; // 0..100
  final double size;
  final Color? _color;

  Color get color => _color ?? AppColors.attendance;
  final String? caption;

  const PercentRing({
    super.key,
    required this.percent,
    this.size = 116,
    Color? color,
    this.caption,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final target = (percent / 100).clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(value: value, color: color),
              ),
              // Centre text scales down inside the ring instead
              // of overflowing it at small sizes / large fonts.
              SizedBox(
                width: size * 0.84,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(value * 100).round()}%',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: size * 0.24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption!,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;

  const _RingPainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.105;
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color.withOpacity(0.13);
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    if (value <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [
          Color.lerp(color, Colors.white, AppColors.dark ? 0.10 : 0.25)!,
          color,
          Color.lerp(color, Colors.black, 0.18)!,
        ],
        stops: const [0.0, 0.55, 1.0],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}

/// Small tinted pill showing Present / Absent / Leave.
class StatusPill extends StatelessWidget {
  final String status;

  const StatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    final color = statusColor(status);
    // Capped + ellipsised so a long status shrinks inside the
    // pill instead of overflowing its row/column.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: compact ? MediaQuery.sizeOf(context).width * 0.72 : 360,
      ),
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5)
            : const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(statusIcon(status), size: 12, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 10.5 : 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated horizontal bar for a percentage (class reports,
/// subject performance).
class AnimatedPercentBar extends StatelessWidget {
  final double percent; // 0..100
  final Color? _color;

  Color get color => _color ?? AppColors.attendance;
  final double height;

  const AnimatedPercentBar({
    super.key,
    required this.percent,
    Color? color,
    this.height = 9,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final target = (percent / 100).clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: Stack(
            children: [
              Container(height: height, color: color.withOpacity(0.13)),
              FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height),
                    gradient: LinearGradient(
                      colors: [
                        Color.lerp(
                          color,
                          Colors.white,
                          AppColors.dark ? 0.08 : 0.22,
                        )!,
                        color,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Avatar with photo when available, gradient initials otherwise.
class StudentAvatar extends StatelessWidget {
  final StudentInfo student;
  final double size;
  final Color? _color;

  Color get color => _color ?? AppColors.attendance;

  const StudentAvatar({
    super.key,
    required this.student,
    this.size = 46,
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final ring = Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, AppColors.dark ? 0.10 : 0.25)!,
            color,
          ],
        ),
      ),
      child: ClipOval(
        child: student.avatarUrl.isNotEmpty
            ? Image.network(
                student.avatarUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _initials(),
              )
            : _initials(),
      ),
    );
    return ring;
  }

  Widget _initials() {
    return Container(
      color: color.withOpacity(0.14),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(3),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          student.initials,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: color,
            fontSize: size * 0.34,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrolling class selector chips.
class ClassChipsRow extends StatelessWidget {
  final List<ClassInfo> classes;
  final String? selectedId;
  final ValueChanged<ClassInfo> onSelected;
  final Color? _color;

  Color get color => _color ?? AppColors.attendance;

  const ClassChipsRow({
    super.key,
    required this.classes,
    required this.selectedId,
    required this.onSelected,
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
      child: Row(
        children: [
          for (final cls in classes) ...[
            _chip(cls, compact),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _chip(ClassInfo cls, bool compact) {
    final selected = cls.id == selectedId;
    return GestureDetector(
      onTap: () => onSelected(cls),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 13, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    bandShade(Color.lerp(color, Colors.white, 0.15)!),
                    bandShade(color),
                  ],
                )
              : null,
          color: selected ? null : AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? color : AppColors.border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.24 : 0.32),
                    blurRadius: compact ? 8 : 12,
                    offset: Offset(0, compact ? 3 : 5),
                  ),
                ]
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Text(
            cls.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textPrimary,
              fontSize: compact ? 12.5 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Date button that opens the date picker (no future dates).
class DateSelectorButton extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final Color? _color;

  Color get color => _color ?? AppColors.attendance;

  const DateSelectorButton({
    super.key,
    required this.date,
    required this.onChanged,
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    final isToday = dateKey(date) == dateKey(DateTime.now());
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2024),
          lastDate: DateTime.now(),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: color,
                brightness: AppColors.dark ? Brightness.dark : Brightness.light,
                surface: AppColors.white,
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.30)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(compact ? 0.07 : 0.10),
              blurRadius: compact ? 7 : 10,
              offset: Offset(0, compact ? 3 : 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: compact ? 16 : 17,
              color: color,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                isToday ? 'Today • ${prettyDate(date)}' : prettyDate(date),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 12.5 : 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// White rounded section card used across the new screens.
class SectionCard extends StatelessWidget {
  final Widget child;

  /// Null (the default) means 18 on >=600 and a tighter 14 on
  /// mobile; an explicitly passed padding is used as-is.
  final EdgeInsets? padding;

  const SectionCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(compact ? 0.03 : 0.04),
            blurRadius: compact ? 10 : 16,
            offset: Offset(0, compact ? 3 : 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Section heading with the little gradient bar (dashboard style).
class SectionTitle extends StatelessWidget {
  final String text;
  final Color? _color;

  Color get color => _color ?? AppColors.attendance;

  const SectionTitle({super.key, required this.text, Color? color})
    : _color = color;

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: compact ? 16 : 18,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color.withOpacity(0.45)],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 14.5 : 15.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }
}
