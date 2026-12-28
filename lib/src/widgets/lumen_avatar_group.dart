import 'package:lumen_kit/src/foundation/lumen_pressable.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:lumen_kit/src/widgets/lumen_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Stacked avatars with overlay and a "+N" for overflow.
///
/// For participants, team members, anyone who liked…
/// The [avatars] are redesigned with the [radius] from the group: the `radius`
/// and the `statusColor` of each [LumenAvatar] are ignored here.
/// ```dart
/// LumenAvatarGroup(
///   avatars: <LumenAvatar>[
///     for (final User u in membros) LumenAvatar(initials: u.iniciais),
///   ],
///   maxVisible: 3,
///   onOverflowTap: abrirLista,
/// )
/// ```
class LumenAvatarGroup extends StatelessWidget {
  /// Create the group.
  ///
  /// [avatars] are displayed in order, up to [maxVisible] (default 4,
  /// greater than zero). [total] defaults to the list length and determines
  /// the overflow count; [onOverflowTap] makes that badge interactive.
  ///
  /// [radius] defaults to 18 logical pixels and replaces each avatar's radius;
  /// individual status indicators are not displayed. [overlap] defaults to
  /// 0.3 and must be at least 0 and less than 1. [accentColor] defaults to
  /// the palette's primary color, and [ringColor] to its deep background.
  /// [semanticLabel] supplies a screen-reader label for the group.
  /// [key] identifies the widget in the tree.
  const LumenAvatarGroup({
    required this.avatars,
    super.key,
    this.maxVisible = 4,
    this.total,
    this.radius = 18,
    this.overlap = 0.3,
    this.accentColor,
    this.ringColor,
    this.onOverflowTap,
    this.semanticLabel,
  }) : assert(maxVisible > 0, 'maxVisible must be greater than 0'),
       assert(overlap >= 0 && overlap < 1, 'overlap must be between 0 and 1');

  /// Group avatars, in display order.
  final List<LumenAvatar> avatars;

  /// How many avatars appear before the "+N".
  final int maxVisible;

  /// Real total of people, when [avatars] only brings a sample (e.g.
  ///
  /// the API returns 3 photos and "128 participants"). Default: `avatars.length`.
  final int? total;

  /// Radius of each avatar.
  final double radius;

  /// Fraction of the outer diameter that overlaps the previous avatar.
  ///
  /// The value must be at least 0 and less than 1.
  final double overlap;

  /// Accent for the overflow badge and fallback for each avatar's own ring.
  ///
  /// Default: `palette.primary`.
  final Color? accentColor;

  /// Color of the outline that separates the avatars.
  ///
  /// Default: `palette.backgroundDeep`.
  final Color? ringColor;

  /// Called by touching "+N".
  ///
  /// `null` = not touchable.
  final VoidCallback? onOverflowTap;

  /// Group label for screen readers (e.g.
  ///
  /// "5 participants").
  final String? semanticLabel;

  static const double _ring = 2;

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final s = LumenStyle.of(context);
    final accent = accentColor ?? p.primary;
    final ring = ringColor ?? p.backgroundDeep;
    final count = total ?? avatars.length;
    final visible = avatars.length < maxVisible ? avatars.length : maxVisible;
    final extra = count - visible;
    final outer = (radius + _ring) * 2;
    final stepX = outer * (1 - overlap);
    final slots = visible + (extra > 0 ? 1 : 0);
    if (slots == 0) {
      return const SizedBox.shrink();
    }

    Widget ringed(Widget child) => Container(
      width: outer,
      height: outer,
      padding: const EdgeInsets.all(_ring),
      decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
      child: child,
    );

    Widget? overflow;
    if (extra > 0) {
      final tint = accent.withValues(alpha: 0.16);
      final chip = ringed(
        Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.alphaBlend(tint, p.surface),
            border: lumenAccentBorder(
              accent.withValues(alpha: 0.6),
              style: s,
              palette: p,
              width: 1,
            ),
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                '+$extra',
                style: TextStyle(
                  color: lumenReadableAccent(accent, p, fill: tint),
                  fontWeight: FontWeight.w700,
                  fontSize: radius * 0.7,
                ),
              ),
            ),
          ),
        ),
      );
      overflow = onOverflowTap == null
          // The group label already announces the count; a separate "+3" would add noise.
          ? ExcludeSemantics(excluding: semanticLabel != null, child: chip)
          : LumenPressable(onTap: onOverflowTap, customBorder: const CircleBorder(), child: chip);
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: SizedBox(
        width: outer + stepX * (slots - 1),
        height: outer,
        child: Stack(
          children: <Widget>[
            for (int i = 0; i < visible; i++)
              Positioned(
                left: stepX * i,
                child: ExcludeSemantics(
                  child: ringed(
                    LumenAvatar(
                      image: avatars[i].image,
                      initials: avatars[i].initials,
                      radius: radius,
                      accentColor: avatars[i].accentColor ?? accent,
                      showRing: avatars[i].showRing,
                    ),
                  ),
                ),
              ),
            if (overflow != null) Positioned(left: stepX * visible, child: overflow),
          ],
        ),
      ),
    );
  }
}
