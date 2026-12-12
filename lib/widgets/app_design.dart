import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

/// Phintech clean design system (v3, EduGlass-inspired).
///
/// One pretty, clean language for the whole app: a solid indigo
/// header block with greeting + live stat pills, a soft lavender
/// sheet below, white section cards, pastel service icon tiles
/// with premium outline icons (hugeicons), an animated fees
/// progress bar and a floating pill bottom navigation.
/// Motion: flutter_animate staggered entrances + press-scale.

/// Soft pastel tile colours: pale background + deep icon shade.
class Pastel {
  final Color bg;
  final Color fg;
  const Pastel(this.bg, this.fg);

  static const lavender = Pastel(Color(0xFFECEBFF), Color(0xFF4F52D6));
  static const mint = Pastel(Color(0xFFDFF5E9), Color(0xFF12805C));
  static const sky = Pastel(Color(0xFFE1F0FD), Color(0xFF1D6FA5));
  static const cream = Pastel(Color(0xFFFFF0D9), Color(0xFF9A6206));
  static const pink = Pastel(Color(0xFFFDE7EE), Color(0xFFB03060));
  static const peach = Pastel(Color(0xFFFFE9E0), Color(0xFFB44A12));
  static const green = Pastel(Color(0xFFE4F5DC), Color(0xFF2E7D32));
  static const rose = Pastel(Color(0xFFFDE8E8), Color(0xFFC62828));
  static const grey = Pastel(Color(0xFFEEEEF2), Color(0xFF4A4A55));
}

/// Page background behind the sheet.
const cleanSheetBg = Color(0xFFF2F3FA);

String greetingLabel() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String dateLabel() {
  const days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
    'Sunday',
  ];
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];
  final now = DateTime.now();
  return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
}

String money(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Staggered entrance: fade + slide-up.
Widget enter(Widget child, int delayMs) {
  return child
      .animate()
      .fadeIn(duration: 460.ms, delay: delayMs.ms)
      .slideY(
        begin: 0.08,
        end: 0,
        duration: 460.ms,
        delay: delayMs.ms,
        curve: Curves.easeOutCubic,
      );
}

/// Tappable wrapper: shrinks to 94% while pressed.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const PressScale({super.key, required this.child, required this.onTap});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Number that counts up from zero.
class AnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;

  const AnimatedCounter({super.key, required this.value, this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('${v.round()}', style: style),
    );
  }
}

/// Section heading: indigo bar + bold title + optional action.
class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 20,
          width: 4,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        if (actionLabel != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

/// White section card on the lavender sheet.
class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// One header statistic (label over bold value, translucent pill).
class HeaderStat {
  final String label;
  final String value;
  const HeaderStat(this.label, this.value);
}

/// Indigo header block: top bar, greeting, date, live stat pills.
class DashboardHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String greeting;
  final List<HeaderStat> stats;
  final VoidCallback onMenu;
  final VoidCallback onBell;
  final int bellCount;
  final VoidCallback onLock;

  const DashboardHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.greeting,
    required this.stats,
    required this.onMenu,
    required this.onBell,
    this.bellCount = 0,
    required this.onLock,
  });

  Widget _tile(List<List<dynamic>> icon, VoidCallback onTap) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: HugeIcon(icon: icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5558EE), Color(0xFF4A4CE0)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 52),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _tile(HugeIcons.strokeRoundedMenu01, onMenu),
                  const SizedBox(width: 12),
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedGraduationCap,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _tile(HugeIcons.strokeRoundedNotification01, onBell),
                      if (bellCount > 0)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            height: 19,
                            width: 19,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.notification,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF4A4CE0),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              '$bellCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  _tile(HugeIcons.strokeRoundedLockPassword, onLock),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                greeting,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dateLabel(),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stats[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              stats[i].value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White search pill overlapping the header sheet.
class SearchPill extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;

  const SearchPill({super.key, required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One service in the grid.
class ServiceItem {
  final List<List<dynamic>> icon;
  final String label;
  final Pastel pastel;
  final VoidCallback onTap;

  const ServiceItem({
    required this.icon,
    required this.label,
    required this.pastel,
    required this.onTap,
  });
}

/// "Services" white card with a 4-column pastel icon grid.
class ServicesCard extends StatelessWidget {
  final String title;
  final List<ServiceItem> items;
  final VoidCallback? onSeeAll;

  const ServicesCard({
    super.key,
    this.title = 'Services',
    required this.items,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <List<ServiceItem>>[];
    for (var i = 0; i < items.length; i += 4) {
      rows.add(items.sublist(i, i + 4 > items.length ? items.length : i + 4));
    }
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: title,
            actionLabel: onSeeAll == null ? null : 'See all',
            onAction: onSeeAll,
          ),
          const SizedBox(height: 18),
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < 4; c++)
                  Expanded(
                    child: c < rows[r].length
                        ? _tile(rows[r][c], r * 4 + c)
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _tile(ServiceItem item, int index) {
    return PressScale(
      onTap: item.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 62,
            width: 62,
            decoration: BoxDecoration(
              color: item.pastel.bg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: HugeIcon(
                icon: item.icon,
                color: item.pastel.fg,
                size: 29,
                strokeWidth: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: (260 + index * 60).ms)
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1, 1),
          duration: 440.ms,
          delay: (260 + index * 60).ms,
          curve: Curves.easeOutBack,
        );
  }
}

/// Fees progress: title, percent, animated bar, collected / left.
class FeesProgressCard extends StatelessWidget {
  final String title;
  final int collected;
  final int outstanding;
  final VoidCallback? onTap;

  const FeesProgressCard({
    super.key,
    this.title = 'Fees collected',
    required this.collected,
    required this.outstanding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final total = collected + outstanding;
    final fraction = total == 0 ? 0.0 : collected / total;
    final pct = (fraction * 100).round();
    final card = SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$pct%',
                style: const TextStyle(
                  color: AppColors.fees,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fraction),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Stack(
                children: [
                  Container(height: 9, color: const Color(0xFFE9EAF1)),
                  FractionallySizedBox(
                    widthFactor: value.clamp(0.0, 1.0),
                    child: Container(
                      height: 9,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF2E9E5B), Color(0xFF35C26E)],
                        ),
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'PKR ${money(collected)} collected',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                'PKR ${money(outstanding)} left',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return PressScale(onTap: onTap!, child: card);
  }
}

/// One upcoming event/exam row inside a SectionCard.
class UpcomingRow extends StatelessWidget {
  final String day;
  final String month;
  final String title;
  final String subtitle;
  final String tag;
  final Pastel pastel;

  const UpcomingRow({
    super.key,
    required this.day,
    required this.month,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.pastel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: pastel.bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: TextStyle(
                    color: pastel.fg,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  month,
                  style: TextStyle(
                    color: pastel.fg.withOpacity(0.85),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: pastel.bg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: pastel.fg,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One bottom-navigation destination. [onTap] may return the
/// pushed route's future; the pill glides back Home on return.
class CleanNavItem {
  final List<List<dynamic>> icon;
  final String label;
  final Future<dynamic>? Function()? onTap;

  const CleanNavItem({required this.icon, required this.label, this.onTap});
}

/// Floating white bottom bar with a sliding light-indigo pill.
class CleanBottomNav extends StatefulWidget {
  final List<CleanNavItem> items;

  const CleanBottomNav({super.key, required this.items});

  @override
  State<CleanBottomNav> createState() => _CleanBottomNavState();
}

class _CleanBottomNavState extends State<CleanBottomNav> {
  int _index = 0;

  void _onTap(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    final route = widget.items[i].onTap?.call();
    route?.then((_) {
      if (mounted) setState(() => _index = 0);
    });
    if (route == null && i != 0) {
      // No navigation (e.g. dialog) — settle back to Home.
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _index = 0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < widget.items.length; i++)
                GestureDetector(
                  onTap: () => _onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.symmetric(
                      horizontal: i == _index ? 18 : 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: i == _index
                          ? const Color(0xFFECEBFF)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HugeIcon(
                          icon: widget.items[i].icon,
                          color: i == _index
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 23,
                          strokeWidth: 1.8,
                        ),
                        if (i == _index) ...[
                          const SizedBox(width: 7),
                          Text(
                            widget.items[i].label,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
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
