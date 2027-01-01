import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/entries/entry_state.dart';

void main() {
  test('an entry goes only where the drawing of SYNC.md says', () {
    const allowed = {
      EntryState.saved: {EntryState.sent, EntryState.stopped},
      EntryState.sent: {EntryState.accepted, EntryState.refused},
      EntryState.accepted: {EntryState.sent, EntryState.refused},
      EntryState.refused: {EntryState.sent, EntryState.accepted},
      EntryState.stopped: <EntryState>{},
    };
    for (final from in EntryState.values) {
      for (final to in EntryState.values) {
        expect(
          from.canBecome(to),
          from == to || allowed[from]!.contains(to),
          reason: '$from → $to',
        );
      }
    }
  });

  test('a word of the server that we do not know means « at the office »', () {
    expect(EntryState.ofServer('ACCEPTED'), EntryState.accepted);
    expect(EntryState.ofServer('REFUSED'), EntryState.refused);
    expect(EntryState.ofServer('PENDING'), EntryState.sent);
    expect(EntryState.ofServer('IN_PROGRESS'), EntryState.sent);
  });

  test('the mark of a rock waits for nobody, and may still be refused', () {
    expect(
      EntryState.ofServer('PENDING', EntryState.noted),
      EntryState.accepted,
    );
    expect(EntryState.ofServer('PENDING'), EntryState.sent);
    expect(
      EntryState.ofServer('REFUSED', EntryState.noted),
      EntryState.refused,
    );
    expect(EntryState.accepted.canBecome(EntryState.refused), isTrue);
  });
}
