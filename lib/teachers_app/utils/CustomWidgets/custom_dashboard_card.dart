import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

class CustomDashboardCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool wide;
  final VoidCallback onTap;

  // Staggers the entrance animation when several cards appear
  // together (dashboard grids).
  final Duration animationDelay;

  const CustomDashboardCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.wide = false,
    this.animationDelay = Duration.zero,
  });

  @override
  State<CustomDashboardCard> createState() => _CustomDashboardCardState();
}

class _CustomDashboardCardState extends State<CustomDashboardCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  late final AnimationController _entrance;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    final curved = CurvedAnimation(parent: _entrance, curve: Curves.easeOut);
    _fade = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(curved);

    if (widget.animationDelay == Duration.zero) {
      _entrance.forward();
    } else {
      Future.delayed(widget.animationDelay, () {
        if (mounted) _entrance.forward();
      });
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapCancel: () => _setPressed(false),
          onTapUp: (_) => _setPressed(false),
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          child: AnimatedScale(
            scale: _pressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.white,
                    Color.alphaBlend(color.withOpacity(0.07), AppColors.white),
                  ],
                ),
                border: Border.all(color: color.withOpacity(0.14), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.14),
                    blurRadius: 22,
                    spreadRadius: -4,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: AppColors.shadow.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final h = c.maxHeight;

                    final iconBox = (h * (widget.wide ? 0.55 : 0.34)).clamp(
                      28.0,
                      58.0,
                    );
                    final titleSize = (h * 0.11).clamp(12.5, 18.0);
                    final subSize = (h * 0.078).clamp(10.0, 13.0);

                    // Gradient icon tile with glow
                    final iconWidget = Container(
                      height: iconBox,
                      width: iconBox,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color.lerp(color, Colors.white, 0.12)!,
                            Color.lerp(color, Colors.black, 0.15)!,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.38),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.icon,
                        color: Colors.white,
                        size: iconBox * 0.5,
                      ),
                    );

                    // Outlined arrow pill
                    final arrowWidget = Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceRaised.withOpacity(0.9),
                        shape: BoxShape.circle,
                        border: Border.all(color: color.withOpacity(0.22)),
                      ),
                      child: Icon(
                        Icons.north_east_rounded,
                        color: color,
                        size: 15,
                      ),
                    );

                    final titleWidget = Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    );

                    final subtitleWidget = Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: subSize,
                        fontWeight: FontWeight.w500,
                      ),
                    );

                    return Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // Soft glow top-right
                        Positioned(
                          top: -h * 0.35,
                          right: -h * 0.30,
                          child: Container(
                            height: h * 0.95,
                            width: h * 0.95,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  color.withOpacity(0.16),
                                  color.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Subtle ring
                        Positioned(
                          bottom: -h * 0.40,
                          right: -h * 0.15,
                          child: Container(
                            height: h * 0.9,
                            width: h * 0.9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: color.withOpacity(0.06),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        // Content is laid out at its natural size and
                        // scaled DOWN to fit when the card is shorter
                        // than that (small phones, large text scaling).
                        // Fixed minimum icon/font sizes used to overflow
                        // the card bottom by a few pixels on short rows.
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            (h * 0.07).clamp(6.0, 12.0),
                            14,
                            (h * 0.07).clamp(6.0, 12.0),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: c.maxWidth - 30,
                              child: widget.wide
                                  ? Row(
                                      children: [
                                        iconWidget,
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              titleWidget,
                                              const SizedBox(height: 3),
                                              subtitleWidget,
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        arrowWidget,
                                      ],
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [iconWidget, arrowWidget],
                                        ),
                                        SizedBox(
                                          height: (h * 0.10).clamp(4.0, 14.0),
                                        ),
                                        titleWidget,
                                        const SizedBox(height: 3),
                                        subtitleWidget,
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
