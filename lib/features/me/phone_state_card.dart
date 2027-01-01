import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/hydra_api.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// « État du téléphone » (T408): one press, and the office knows why nothing
/// leaves. The card says first what the office will see (rule C6).
class PhoneStateCard extends ConsumerStatefulWidget {
  const PhoneStateCard({super.key});

  @override
  ConsumerState<PhoneStateCard> createState() => _PhoneStateCardState();
}

class _PhoneStateCardState extends ConsumerState<PhoneStateCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            words.phoneState,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: Hy.s2),
          Text(words.phoneStateWhat),
          const SizedBox(height: Hy.s3),
          MainButton(
            label: words.phoneStateSend,
            icon: Icons.phone_android,
            busy: _busy,
            onPressed: _send,
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final person = ref.read(sessionProvider);
    if (person == null) return;
    final words = L10n.of(context);
    setState(() => _busy = true);
    final said = await _say(person.token, words);
    if (!mounted) return;
    setState(() => _busy = false);
    sayShort(context, said);
  }

  Future<String> _say(String token, L10n words) async {
    try {
      await ref.read(phoneStateProvider).byPerson(token);
      return words.phoneStateSent;
    } on HydraUnreachable {
      return words.phoneStateOffline;
    } on HydraRefusal catch (e) {
      if (!e.mustSignIn) return words.phoneStateOld;
      await ref.read(sessionProvider.notifier).end();
      return words.signInAgain;
    }
  }
}
