import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../ui/buttons.dart';
import '../ui/status.dart';
import '../ui/tokens.dart';
import '../session/phone_lock.dart';

/// Amounts: shown behind the lock of the phone, closed again when the app
/// leaves the screen. « Mon argent » and « Gestion » (T382).
class BehindLock extends ConsumerStatefulWidget {
  const BehindLock({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BehindLock> createState() => _BehindLockState();
}

class _BehindLockState extends ConsumerState<BehindLock> {
  late final AppLifecycleListener _life;
  bool _open = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    // The window of the lock itself also hides the app: it closes nothing.
    _life = AppLifecycleListener(
      onHide: () {
        if (!_asking && mounted) setState(() => _open = false);
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_asking || !mounted) return;
    _asking = true;
    final reason = L10n.of(context).moneyLock;
    final open = await ref.read(phoneLockProvider).open(reason);
    _asking = false;
    if (mounted) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) =>
      _open ? widget.child : _Locked(onOpen: _unlock);
}

class _Locked extends StatelessWidget {
  const _Locked({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Column(
      children: [
        Expanded(
          child: EmptyState(icon: Icons.lock_outline, text: words.moneyLock),
        ),
        Padding(
          padding: const EdgeInsets.all(Hy.s4),
          child: MainButton(
            label: words.see,
            icon: Icons.lock_open,
            onPressed: onOpen,
          ),
        ),
      ],
    );
  }
}
