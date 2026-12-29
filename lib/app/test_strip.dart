import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_localizations.dart';
import '../core/session/test_version.dart';
import '../core/ui/tokens.dart';

/// « Version d'essai, données inventées », above every page (T368). Nobody may
/// take an invented amount for a real one, nor write a real one here.
class TestStrip extends ConsumerWidget {
  const TestStrip({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(testVersionProvider) == null) return child;
    return Column(
      children: [
        Material(
          color: Hy.wait,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                L10n.of(context).testStrip,
                textAlign: TextAlign.center,
                // One line, whatever the size of the text of the phone: the
                // page under it keeps its place.
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  color: Hy.onBrand,
                  fontSize: Hy.textSmall,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
