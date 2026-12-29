import 'package:material_ui/material_ui.dart';

import 'pictures.dart';
import 'tokens.dart';

enum StatusTone {
  wait(Hy.wait, Hy.waitSoft, Icons.hourglass_top),
  ok(Hy.ok, Hy.okSoft, Icons.check_circle),
  bad(Hy.bad, Hy.badSoft, Icons.cancel);

  const StatusTone(this.color, this.soft, this.icon);
  final Color color;
  final Color soft;
  final IconData icon;
}

/// A state: icon, word and colour together (rule U5).
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    required this.tone,
    this.icon,
    super.key,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: tone.soft, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Hy.s3, vertical: Hy.s1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Hy.s2,
        children: [
          Icon(icon ?? tone.icon, size: Hy.textSmall, color: tone.color),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: Hy.textSmall,
                color: tone.color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One message across the screen: what waits, what the person must do.
class NoticeBar extends StatelessWidget {
  const NoticeBar({
    required this.text,
    required this.tone,
    this.action,
    this.onAction,
    this.busy = false,
    this.icon,
    super.key,
  });

  final String text;
  final StatusTone tone;
  final String? action;
  final VoidCallback? onAction;
  final bool busy;

  /// Another picture than that of the tone.
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Material(
    color: tone.soft,
    borderRadius: BorderRadius.circular(Hy.radius),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: busy ? null : onAction,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Hy.touch),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Hy.s4,
            vertical: Hy.s1,
          ),
          child: Row(
            spacing: Hy.s3,
            children: [
              if (busy)
                SizedBox.square(
                  dimension: Hy.title,
                  child: CircularProgressIndicator(color: tone.color),
                )
              else
                Icon(icon ?? tone.icon, color: tone.color),
              // Large text: the action goes under the message.
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: Hy.s3,
                  children: [
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: Hy.text,
                        color: tone.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (action != null && !busy)
                      Text(
                        action!,
                        style: const TextStyle(
                          fontSize: Hy.text,
                          color: Hy.brandDark,
                          fontWeight: FontWeight.w700,
                        ),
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

/// Nothing to show: say why, never an empty page (rule 7 of DESIGN.md).
class EmptyState extends StatelessWidget {
  const EmptyState({required this.text, this.icon, this.pic, super.key});

  final IconData? icon;
  final Pic? pic;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Hy.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Hy.s3,
        children: [
          if (pic case final pic?) Picture(pic, size: Hy.hugeIcon),
          if (icon != null) Icon(icon, size: Hy.bigIcon, color: Hy.fieldLine),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// One line at the bottom, for something that needs no touch.
void sayShort(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
