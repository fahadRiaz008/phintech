import 'package:flutter/material.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart' show bandShade;

/// Compact people-list building blocks.
///
/// The tile anatomy deliberately mirrors the Teacher Classes list
/// tiles: a slim accent bar, a small avatar chip on the left, the
/// name with one meta line, a small pill and compact actions on
/// the right, tight padding and a soft border/shadow. Heavy
/// gradient-band cards do not scale when a school has hundreds of
/// students or teachers; these tiles do.

/// Live-search matcher: every whitespace-separated token in
/// [query] must appear somewhere in [fields] (case-insensitive).
/// An empty query matches everything.
bool peopleSearchMatches(String query, Iterable<Object?> fields) {
  final tokens = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  if (tokens.isEmpty) return true;
  final haystack = fields
      .where((f) => f != null)
      .map((f) => f.toString().toLowerCase())
      .join(' ');
  return tokens.every(haystack.contains);
}

/// Prominent search field for the top of a people list, with a
/// clear (x) button and a live result-count caption.
class PeopleSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String query;
  final ValueChanged<String> onChanged;

  /// e.g. 'Showing 3 of 42 teachers'. Hidden when null.
  final String? resultText;
  final Color? _color;

  Color get color => _color ?? AppColors.primary;

  const PeopleSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.query,
    required this.onChanged,
    this.resultText,
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(compact ? 15 : 17),
            border: Border.all(color: color.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: compact ? 0.06 : 0.09),
                blurRadius: compact ? 10 : 14,
                offset: Offset(0, compact ? 3 : 5),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 13.5 : 14.5,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: AppColors.textSecondary,
                fontSize: compact ? 13.5 : 14.5,
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: color,
                size: compact ? 20 : 22,
              ),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 19,
                      ),
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                    ),
              border: InputBorder.none,
              // Keep the theme's light fill exactly; in dark mode
              // match the search container so no inset rectangle
              // shows inside the rounded border.
              filled: true,
              fillColor: AppColors.dark
                  ? AppColors.white
                  : const Color(0xFFF4F7FA),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 6,
                vertical: compact ? 13 : 15,
              ),
            ),
          ),
        ),
        if (resultText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              resultText!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One compact person row, in the Teacher Classes tile style.
class PersonTile extends StatelessWidget {
  final String name;

  /// Single meta line under the name (subject, class, roll...).
  final String meta;
  final String avatarUrl;
  final Color? _color;

  Color get color => _color ?? AppColors.primary;

  /// Small pill shown before the actions (class, roll, subject).
  final String? pillLabel;
  final IconData? pillIcon;

  /// Compact trailing actions (edit/delete/performance/...).
  final List<Widget> actions;
  final VoidCallback? onTap;

  /// Highlights the tile (e.g. the selected teacher).
  final bool selected;

  const PersonTile({
    super.key,
    required this.name,
    required this.meta,
    this.avatarUrl = '',
    Color? color,
    this.pillLabel,
    this.pillIcon,
    this.actions = const [],
    this.onTap,
    this.selected = false,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 600;
    final radius = compact ? 17.0 : 20.0;
    // The pill shrinks (ellipsising its label) before the name
    // does: on a narrow phone the avatar + pill + action buttons
    // would otherwise leave the name a few pixels — or overflow
    // the row outright when there are several actions.
    final pillMaxWidth = compact
        ? (screenWidth - 28 - 22 - 52 - 8 - 84 - actions.length * 42).clamp(
            36.0,
            104.0,
          )
        : (actions.length >= 4 ? 72.0 : 104.0);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 64 : 72),
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(
                    color.withValues(alpha: 0.06),
                    AppColors.white,
                  )
                : AppColors.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: 0.45)
                  : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: compact ? 0.06 : 0.08),
                blurRadius: compact ? 10 : 14,
                spreadRadius: -2,
                offset: Offset(0, compact ? 3 : 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: compact ? 13 : 15,
                bottom: compact ? 13 : 15,
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(5),
                      bottomRight: Radius.circular(5),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 13 : 15,
                  compact ? 9 : 10,
                  compact ? 9 : 11,
                  compact ? 9 : 10,
                ),
                child: Row(
                  children: [
                    _PersonAvatar(
                      name: name,
                      avatarUrl: avatarUrl,
                      color: color,
                      size: compact ? 42 : 48,
                    ),
                    SizedBox(width: compact ? 10 : 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? '—' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: compact ? 14.5 : 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          if (meta.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Container(
                                  height: 5,
                                  width: 5,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    meta,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (pillLabel != null && pillLabel!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        constraints: BoxConstraints(maxWidth: pillMaxWidth),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: color.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (pillIcon != null) ...[
                              Icon(pillIcon, size: 11, color: color),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                pillLabel!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    for (final action in actions) ...[
                      const SizedBox(width: 6),
                      action,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small circular photo with an initials fallback.
class _PersonAvatar extends StatelessWidget {
  final String name;
  final String avatarUrl;
  final Color color;
  final double size;

  const _PersonAvatar({
    required this.name,
    required this.avatarUrl,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? '?'
        : name.trim().substring(0, 1).toUpperCase();
    final initialsWidget = Center(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initials,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.42,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            bandShade(color),
            Color.lerp(bandShade(color), Colors.black, 0.18)!,
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: avatarUrl.isEmpty
          ? initialsWidget
          : ClipOval(
              child: Image.network(
                avatarUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => initialsWidget,
              ),
            ),
    );
  }
}

/// Compact tinted icon action for a [PersonTile] (edit, delete,
/// performance...). Keeps a comfortable tap target.
class PersonTileAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const PersonTileAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final size = compact ? 36.0 : 40.0;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: color.withValues(alpha: 0.16)),
            ),
            child: Icon(icon, color: color, size: compact ? 17 : 19),
          ),
        ),
      ),
    );
  }
}

/// Lays tiles out in one column on mobile and a multi-column
/// grid on wide screens, inside an already-scrolling parent.
class ResponsivePeopleTiles extends StatelessWidget {
  final List<Widget> children;

  const ResponsivePeopleTiles({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = !width.isFinite
            ? 1
            : (width >= 1120 ? 3 : (width >= 760 ? 2 : 1));
        final gap = compact ? 9.0 : 12.0;
        if (columns == 1) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          );
        }
        final tileWidth = (width - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: tileWidth, child: child),
          ],
        );
      },
    );
  }
}
