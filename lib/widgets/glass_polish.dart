import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/notifications_data.dart';

/// True on phone-width layouts (<600 logical px) where shared
/// widgets use their compact sizing. >=600 (web/tablet) keeps
/// the original sizes exactly.
bool compactMobile(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600;

/// Colour for a filled band / chip / button that carries white
/// text or icons. Feature colours brighten in dark mode so they
/// stay readable as text on dark cards, but that same bright
/// shade behind white text washes out — so in dark mode a bright
/// fill is deepened back down. Deep fills (burgundy, navy, deep
/// teal) and everything in light mode pass through unchanged, so
/// light mode looks exactly as before.
Color bandShade(Color color) {
  if (!AppColors.dark || color.computeLuminance() <= 0.18) return color;
  return Color.lerp(color, Colors.black, 0.30)!;
}

/// [bandShade] applied to a whole gradient.
List<Color> bandGradient(List<Color> colors) => [
  for (final color in colors) bandShade(color),
];

/// Card-gradient end stop: [color] at [alpha] blended over the
/// card surface. A plain translucent stop fades toward the page
/// background instead, which in dark mode leaves half the card
/// noticeably darker than the rest.
Color cardTint(Color color, double alpha) =>
    Color.alphaBlend(color.withValues(alpha: alpha), AppColors.white);

/// Shared polish pieces for the Admin inner screens: a glass
/// summary band with frosted stat pills and count-up numbers,
/// staggered list entrances, press feedback and a pretty empty
/// state — all in the existing AppColors scheme, so the Style B
/// cards underneath stay exactly as they are.

class GlassStat {
  final IconData icon;
  final String label;
  final int value;

  const GlassStat({
    required this.icon,
    required this.label,
    required this.value,
  });
}

/// Gradient band (feature colour) with soft white circles and
/// frosted-glass stat pills. Slides/fades in on appear; numbers
/// count up.
class GlassSummaryBand extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final List<GlassStat> stats;

  const GlassSummaryBand({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bandGradient(gradientColors),
          ),
          borderRadius: BorderRadius.circular(compact ? 20 : 24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(compact ? 0.22 : 0.30),
              blurRadius: compact ? 14 : 20,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 20 : 24),
          child: Stack(
            children: [
              // Soft sheen + decorative circles (Style B family)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.16),
                        Colors.white.withOpacity(0.0),
                      ],
                      stops: const [0.0, 0.55],
                    ),
                  ),
                ),
              ),
              Positioned(top: -42, right: -14, child: _circle(120, 0.10)),
              Positioned(bottom: -52, left: -22, child: _circle(110, 0.08)),
              Padding(
                padding: compact
                    ? const EdgeInsets.fromLTRB(14, 12, 14, 12)
                    : const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Frosted glass icon tile
                        _glass(
                          radius: 14,
                          child: Container(
                            width: compact ? 38 : 44,
                            height: compact ? 38 : 44,
                            alignment: Alignment.center,
                            child: Icon(
                              icon,
                              color: Colors.white,
                              size: compact ? 19 : 22,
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
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 15 : 16.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: compact ? 11 : 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 10 : 14),
                    // Stats strip: pills share the width when they
                    // fit, otherwise each keeps a readable minimum
                    // width and the strip scrolls sideways — labels
                    // and values are never truncated.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final gap = 10.0;
                        final minPill = compact ? 122.0 : 138.0;
                        final share = stats.isEmpty
                            ? constraints.maxWidth
                            : (constraints.maxWidth -
                                      gap * (stats.length - 1)) /
                                  stats.length;
                        final pillWidth = share > minPill ? share : minPill;
                        final pills = Row(
                          children: [
                            for (var i = 0; i < stats.length; i++) ...[
                              if (i > 0) SizedBox(width: gap),
                              SizedBox(
                                width: pillWidth,
                                child: _statPill(stats[i], i, compact),
                              ),
                            ],
                          ],
                        );
                        // When the pills fit, no sideways scrollable:
                        // a wheel/drag over the card must scroll the
                        // page (summary moves with the list), not get
                        // captured by the strip.
                        if (share >= minPill) return pills;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: pills,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  /// Frosted glass: backdrop blur + translucent white + hairline
  /// border, clipped to [radius].
  Widget _glass({required double radius, required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.28)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _statPill(GlassStat stat, int index, bool compact) {
    return FadeSlideIn(
      delay: Duration(milliseconds: 120 + index * 90),
      child: _glass(
        radius: 16,
        child: Padding(
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
              : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(stat.icon, color: Colors.white, size: 14),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      stat.label,
                      maxLines: 2,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: compact ? 10 : 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              CountUpText(
                value: stat.value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 16.5 : 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Number that counts up from 0 when it appears.
class CountUpText extends StatelessWidget {
  final int value;
  final TextStyle style;

  const CountUpText({super.key, required this.value, required this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      // Big numbers scale down to the space they are given
      // instead of wrapping or pushing past the pill/card edge.
      builder: (context, v, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text('$v', style: style, maxLines: 1, softWrap: false),
      ),
    );
  }
}

/// Staggered entrance for list items: fade + rise, delay grows
/// with index but is capped so long lists never lag.
class StaggeredItem extends StatelessWidget {
  final int index;
  final Widget child;

  const StaggeredItem({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final step = index > 8 ? 8 : index;
    return FadeSlideIn(
      delay: Duration(milliseconds: 60 + step * 55),
      child: child,
    );
  }
}

/// Tap-shrink press feedback wrapper.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const PressScale({super.key, required this.child, this.onTap});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Pretty animated empty state: gently floating glass icon tile
/// with fade-in title/subtitle.
class GlassEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? _color;

  Color get color => _color ?? AppColors.primary;

  const GlassEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return Center(
      // In a short area (small phone, split view) the whole
      // empty state scales down to fit instead of overflowing;
      // at normal heights it renders exactly as before.
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Cap the width at the space actually available so
          // long titles/subtitles still wrap (FittedBox alone
          // would lay them out on one line and scale tiny).
          final available = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width - 32;
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: available.clamp(240.0, 520.0),
              ),
              child: Padding(
                padding: EdgeInsets.all(compact ? 24 : 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeSlideIn(
                      child: GentleFloat(
                        child: Container(
                          width: compact ? 72 : 84,
                          height: compact ? 72 : 84,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                color.withOpacity(0.16),
                                color.withOpacity(0.07),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              compact ? 22 : 26,
                            ),
                            border: Border.all(color: color.withOpacity(0.20)),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(compact ? 0.10 : 0.14),
                                blurRadius: compact ? 14 : 20,
                                offset: Offset(0, compact ? 5 : 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            icon,
                            color: color,
                            size: compact ? 32 : 38,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? 13 : 16),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 140),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: compact ? 14 : 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: compact ? 5 : 6),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 240),
                        child: Text(
                          subtitle!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: compact ? 11.5 : 12.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Attractive modern dashboard header shared by Admin, Teacher
/// and Student: a gradient-bordered glass card with a slow
/// sheen sweep, aurora glow blobs, the gradient role icon with
/// layered glow and a floating sparkle, greeting + name with an
/// icon role pill, and tinted action buttons with hover lift.
class ModernDashboardHeader extends StatefulWidget {
  final String greeting;
  final Widget name;
  final String roleLabel;
  final IconData roleIcon;
  final bool showMenu;

  /// User profile photo URL (reactive); empty shows the
  /// graduation-cap avatar instead.
  final RxString? avatarUrl;
  final VoidCallback onNotifications;

  const ModernDashboardHeader({
    super.key,
    required this.greeting,
    required this.name,
    required this.roleLabel,
    required this.roleIcon,
    required this.showMenu,
    this.avatarUrl,
    required this.onNotifications,
  });

  @override
  State<ModernDashboardHeader> createState() => _ModernDashboardHeaderState();
}

class _ModernDashboardHeaderState extends State<ModernDashboardHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen;

  @override
  void initState() {
    super.initState();
    _sheen = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mobile: the lock (change password) button is gone from the
    // header entirely — it lives in the drawer/sidebar — so the
    // greeting, name and role pill get full breathing room.
    final compact = MediaQuery.sizeOf(context).width < 600;
    return FadeSlideIn(
      child: Container(
        padding: const EdgeInsets.all(1.4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.timetable,
              AppColors.calendar,
              const Color(0xFFF5C15D),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.20),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: AppColors.calendar.withOpacity(0.10),
              blurRadius: 30,
              offset: const Offset(10, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.white,
                  AppColors.dark
                      ? const Color(0xFF1B2C3D)
                      : const Color(0xFFEAF4F4),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Aurora glow blobs
                Positioned(
                  top: -46,
                  right: 52,
                  child: _glowBlob(110, AppColors.primary, 0.10),
                ),
                Positioned(
                  bottom: -52,
                  right: -24,
                  child: _glowBlob(120, AppColors.calendar, 0.10),
                ),
                Positioned(
                  bottom: -58,
                  left: 90,
                  child: _glowBlob(100, const Color(0xFFF5C15D), 0.08),
                ),
                // Slow sheen sweep across the card
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _sheen,
                    builder: (context, child) {
                      final t = _sheen.value;
                      // Sweep in the first 35% of the cycle, rest.
                      final x = -1.4 + (t / 0.35).clamp(0.0, 1.0) * 2.8;
                      return Transform.translate(
                        offset: Offset(
                          x * MediaQuery.of(context).size.width * 0.35,
                          0,
                        ),
                        child: child,
                      );
                    },
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.white.withOpacity(0.0),
                              Colors.white.withOpacity(
                                AppColors.dark ? 0.12 : 0.35,
                              ),
                              Colors.white.withOpacity(0.0),
                            ],
                            stops: const [0.42, 0.5, 0.58],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 14,
                    vertical: compact ? 11 : 12,
                  ),
                  child: Row(
                    children: [
                      if (widget.showMenu) ...[
                        Builder(
                          builder: (headerContext) => _HeaderActionButton(
                            icon: Icons.menu_rounded,
                            tint: AppColors.primary,
                            onTap: () =>
                                Scaffold.of(headerContext).openDrawer(),
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                      ],
                      _profileAvatar(compact),
                      SizedBox(width: compact ? 10 : 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.greeting.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: compact ? 10 : 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: compact ? 0.8 : 1.1,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Expanded(
                                  child: DefaultTextStyle(
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    child: widget.name,
                                  ),
                                ),
                                if (!compact) ...[
                                  const SizedBox(width: 8),
                                  _rolePill(),
                                ],
                              ],
                            ),
                            if (compact) ...[
                              const SizedBox(height: 5),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _rolePill(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _HeaderActionButton(
                            icon: Icons.notifications_rounded,
                            tint: const Color(0xFFE8A33D),
                            onTap: widget.onNotifications,
                          ),
                          Positioned(
                            right: 2,
                            top: 2,
                            child: Obx(() {
                              final count = NotificationsService
                                  .instance
                                  .unreadCount
                                  .value;
                              if (count == 0) return const SizedBox.shrink();
                              return Container(
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.notification,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.white,
                                    width: 1.6,
                                  ),
                                ),
                                child: Text(
                                  count > 99 ? '99+' : '$count',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rolePill() {
    // Capped + ellipsised: a long role label (or a large system
    // font) must shrink inside the header instead of pushing
    // the name column / bell off the card.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 190),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bandGradient([AppColors.primary, AppColors.timetable]),
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.roleIcon, color: Colors.white, size: 10),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                widget.roleLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowBlob(double size, Color color, double opacity) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(opacity), color.withOpacity(0.0)],
        ),
      ),
    );
  }

  /// Dribbble-style profile avatar: gradient ring, the user's
  /// photo when set, otherwise a graduation-cap avatar, with a
  /// gold cap badge and presence dot.
  Widget _profileAvatar(bool compact) {
    final avatar = widget.avatarUrl;
    Widget inner(String url) {
      if (url.isNotEmpty) {
        return Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _capAvatarFallback(),
        );
      }
      return _capAvatarFallback();
    }

    return GentleFloat(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: compact ? 48 : 56,
            width: compact ? 48 : 56,
            padding: const EdgeInsets.all(2.6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.timetable,
                  AppColors.calendar,
                  const Color(0xFFF5C15D),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.38),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
              ),
              child: ClipOval(
                child: avatar == null
                    ? inner('')
                    : Obx(() => inner(avatar.value)),
              ),
            ),
          ),
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              height: 21,
              width: 21,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF5C15D), Color(0xFFE8A33D)],
                ),
                border: Border.all(color: AppColors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE8A33D).withOpacity(0.45),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
          Positioned(
            right: 1,
            top: 1,
            child: Container(
              height: 11,
              width: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.fees,
                border: Border.all(color: AppColors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Pretty fallback when no photo is set: just a graduation
  /// cap centred on a glowing gradient disc.
  Widget _capAvatarFallback() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.35, -0.45),
          radius: 1.15,
          colors: [Color(0xFF0E7490), Color(0xFF0E7C86), Color(0xFF155E75)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft glow behind the cap
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.16),
            ),
          ),
          const Icon(Icons.school_rounded, size: 30, color: Colors.white),
          // Gold tassel accent + sparkles
          const Positioned(
            right: 9,
            top: 15,
            child: Icon(Icons.circle, size: 5, color: Color(0xFFF5C15D)),
          ),
          const Positioned(
            left: 8,
            top: 10,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 9,
              color: Color(0xFFFFE3A3),
            ),
          ),
          const Positioned(
            right: 11,
            bottom: 9,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 7,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tinted header action button with hover lift (web) and
/// press feedback (mobile).
class _HeaderActionButton extends StatefulWidget {
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  double sizeFor(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? 38 : 42;

  @override
  State<_HeaderActionButton> createState() => _HeaderActionButtonState();
}

class _HeaderActionButtonState extends State<_HeaderActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.07 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: PressScale(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: widget.sizeFor(context),
            width: widget.sizeFor(context),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.tint.withOpacity(_hovered ? 0.20 : 0.10),
                  widget.tint.withOpacity(_hovered ? 0.12 : 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: widget.tint.withOpacity(_hovered ? 0.35 : 0.16),
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: widget.tint.withOpacity(0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : const [],
            ),
            child: Icon(widget.icon, color: widget.tint, size: 20),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Dribbble-inspired inner-screen pieces (teacher + student):
// subject colour-coding, elevated subject pills, a modern
// gradient inner header, timetable timeline tiles and day
// chips — all harmonised with the AppColors feature palette.
// ============================================================

/// Consistent soft colour per subject, used everywhere a subject
/// appears so students/teachers recognise it at a glance.
class SubjectColors {
  // Brightness-aware getters (not const literals) so subject
  // colours brighten on dark cards and follow the Dark Mode
  // toggle instantly; light values are unchanged.
  static Map<String, Color> get _map => {
    'english': AppColors.primary,
    'mathematics': AppColors.calendar,
    'maths': AppColors.calendar,
    'math': AppColors.calendar,
    'science': AppColors.homework,
    'physics': AppColors.timetable,
    'chemistry': AppColors.datesheet,
    'biology': AppColors.fees,
    'urdu': AppColors.timetable,
    'computer': AppColors.timetable,
    'islamiyat': AppColors.dark
        ? const Color(0xFF34C7A5)
        : const Color(0xFF0F766E),
    'social studies': AppColors.dark
        ? const Color(0xFF38A3D1)
        : const Color(0xFF0E7490),
    'art': AppColors.results,
    'physical education': AppColors.timetable,
  };

  static List<Color> get _fallback => [
    AppColors.primary,
    AppColors.homework,
    AppColors.calendar,
    AppColors.timetable,
    AppColors.datesheet,
    AppColors.attendance,
  ];

  static Color of(String? subject) {
    final key = (subject ?? '').trim().toLowerCase();
    final known = _map[key];
    if (known != null) return known;
    if (key.isEmpty) return AppColors.primary;
    return _fallback[key.hashCode.abs() % _fallback.length];
  }

  static IconData iconOf(String? subject) {
    switch ((subject ?? '').trim().toLowerCase()) {
      case 'english':
        return Icons.translate_rounded;
      case 'mathematics':
      case 'maths':
      case 'math':
        return Icons.calculate_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'physics':
        return Icons.bolt_rounded;
      case 'chemistry':
        return Icons.biotech_rounded;
      case 'biology':
        return Icons.eco_rounded;
      case 'urdu':
        return Icons.menu_book_rounded;
      case 'computer':
        return Icons.computer_rounded;
      case 'islamiyat':
        return Icons.auto_stories_rounded;
      case 'art':
        return Icons.palette_rounded;
      default:
        return Icons.book_rounded;
    }
  }
}

/// Elevated subject pill/tab: tinted gradient chip with a dot and
/// soft shadow, sitting on top of cards like Dribbble LMS shots.
class SubjectPill extends StatelessWidget {
  final String subject;
  final bool showIcon;

  const SubjectPill({super.key, required this.subject, this.showIcon = true});

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    final color = SubjectColors.of(subject);
    // Capped so a long subject ellipsises inside the pill even
    // when the pill sits in a Row (which gives it unbounded
    // width); normal subjects are far below the cap.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: compact ? MediaQuery.sizeOf(context).width * 0.72 : 360,
      ),
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.16), color.withOpacity(0.08)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.22)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(compact ? 0.10 : 0.14),
              blurRadius: compact ? 5 : 8,
              offset: Offset(0, compact ? 2 : 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              Icon(SubjectColors.iconOf(subject), color: color, size: 12),
              const SizedBox(width: 5),
            ] else ...[
              Container(
                height: 6,
                width: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                subject,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 10.5 : 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modern gradient header for inner screens: back button in a
/// glass tile, title/subtitle, feature icon tile, soft circles.
class ModernInnerHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback? onBack;

  const ModernInnerHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.gradientColors = const [Color(0xFF0E7C86), Color(0xFF0B6E7A)],
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bandGradient(gradientColors),
          ),
          borderRadius: BorderRadius.circular(compact ? 20 : 24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(compact ? 0.20 : 0.28),
              blurRadius: compact ? 14 : 20,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 20 : 24),
          child: Stack(
            children: [
              Positioned(top: -46, right: -16, child: _circle(124, 0.10)),
              Positioned(bottom: -56, left: 56, child: _circle(104, 0.07)),
              Padding(
                padding: compact
                    ? const EdgeInsets.fromLTRB(10, 11, 12, 11)
                    : const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Row(
                  children: [
                    PressScale(
                      onTap: onBack,
                      child: Container(
                        height: compact ? 40 : 44,
                        width: compact ? 40 : 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 17 : 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: compact ? 11 : 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    GentleFloat(
                      child: Container(
                        height: compact ? 40 : 46,
                        width: compact ? 40 : 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: compact ? 20 : 23,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}

/// Day selector chip with selected-day gradient pill and an
/// optional "today" dot.
class DayChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isToday;
  final Color color;
  final VoidCallback onTap;

  const DayChip({
    super.key,
    required this.label,
    required this.selected,
    this.isToday = false,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        height: compact ? 46 : 54,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    bandShade(color),
                    bandShade(color).withOpacity(0.72),
                  ],
                )
              : null,
          color: selected ? null : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color.withOpacity(0.4) : AppColors.border,
          ),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 5,
              width: 5,
              decoration: BoxDecoration(
                color: isToday
                    ? (selected ? Colors.white : color)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical timeline entry for timetables: time rail with a
/// subject-coloured node, soft gradient card, optional highlight
/// (e.g. first/next period) and trailing widget.
class TimelineTile extends StatelessWidget {
  final String time;
  final String periodLabel;
  final String subject;
  final String meta;
  final bool isLast;
  final bool highlighted;
  final Widget? trailing;

  const TimelineTile({
    super.key,
    required this.time,
    required this.periodLabel,
    required this.subject,
    required this.meta,
    this.isLast = false,
    this.highlighted = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    final color = SubjectColors.of(subject);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Time rail
          SizedBox(
            width: compact ? 50 : 58,
            child: Column(
              children: [
                SizedBox(height: compact ? 11 : 14),
                Text(
                  time,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: highlighted ? color : AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          // Rail line + node
          SizedBox(
            width: 22,
            child: Column(
              children: [
                SizedBox(height: compact ? 13 : 16),
                Container(
                  height: highlighted ? 15 : 11,
                  width: highlighted ? 15 : 11,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.65)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.dark
                          ? AppColors.background
                          : Colors.white,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withOpacity(0.35), AppColors.border],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Subject card
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: compact ? 9 : 12),
              padding: compact
                  ? const EdgeInsets.fromLTRB(12, 10, 10, 10)
                  : const EdgeInsets.fromLTRB(14, 12, 12, 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: highlighted
                      ? [color.withOpacity(0.14), color.withOpacity(0.05)]
                      : [AppColors.white, cardTint(color, 0.035)],
                ),
                borderRadius: BorderRadius.circular(compact ? 17 : 20),
                border: Border.all(
                  color: highlighted
                      ? color.withOpacity(0.35)
                      : AppColors.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(
                      highlighted
                          ? (compact ? 0.12 : 0.16)
                          : (compact ? 0.04 : 0.06),
                    ),
                    blurRadius: compact ? 10 : 14,
                    offset: Offset(0, compact ? 4 : 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: compact ? 40 : 46,
                    width: compact ? 40 : 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          bandShade(color),
                          bandShade(color).withOpacity(0.68),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(compact ? 0.28 : 0.35),
                          blurRadius: compact ? 7 : 10,
                          offset: Offset(0, compact ? 3 : 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      SubjectColors.iconOf(subject),
                      color: Colors.white,
                      size: compact ? 19 : 22,
                    ),
                  ),
                  SizedBox(width: compact ? 10 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              flex: 4,
                              child: Text(
                                subject,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: compact ? 13.5 : 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (highlighted) ...[
                              const SizedBox(width: 7),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bandShade(color),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'NEXT',
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: compact ? 10.5 : 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    // Cap the trailing slot so a wide trailing
                    // widget ellipsises/wraps inside it instead
                    // of pushing the card past the screen edge.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: compact ? 96 : 160),
                      child: trailing!,
                    ),
                  ] else
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: compact ? 72 : 96),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          periodLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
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

/// Soft modern card shell: white, rounded 22, hairline border,
/// tinted shadow — the base for inner-screen list cards.
class SoftCard extends StatelessWidget {
  final Widget child;
  final Color? tint;

  /// Null (the default) means 16 on >=600 and a tighter 12 on
  /// mobile; an explicitly passed padding is used as-is.
  final EdgeInsetsGeometry? padding;

  const SoftCard({super.key, required this.child, this.tint, this.padding});

  @override
  Widget build(BuildContext context) {
    final compact = compactMobile(context);
    final color = tint ?? AppColors.primary;
    return Container(
      padding: padding ?? EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.white, cardTint(color, 0.035)],
        ),
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(compact ? 0.05 : 0.07),
            blurRadius: compact ? 10 : 16,
            offset: Offset(0, compact ? 4 : 7),
          ),
        ],
      ),
      child: child,
    );
  }
}
