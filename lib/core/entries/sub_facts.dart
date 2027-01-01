import 'package:flutter/foundation.dart';

/// Between a subcontractor and our foreman (T384). On his phone: the
/// [contractId] his words are about. On the phone of the foreman: the answer
/// to what he proposed.
@immutable
class SubFacts {
  const SubFacts.his(String this.contractId)
    : proposalId = null,
      accepted = null,
      reason = null;

  const SubFacts.answer(
    String this.proposalId, {
    required bool this.accepted,
    this.reason,
  }) : contractId = null;

  static SubFacts? of(Map<String, dynamic> json) {
    if (json['proposal'] case final Map<String, dynamic> p) {
      return SubFacts.answer(
        p['id'] as String,
        accepted: p['accepted'] as bool,
        reason: p['reason'] as String?,
      );
    }
    final contract = json['contractId'] as String?;
    return contract == null ? null : SubFacts.his(contract);
  }

  final String? contractId;
  final String? proposalId;
  final bool? accepted;

  /// COUNT, ABSENT or KNOWN, with a no.
  final String? reason;

  Map<String, dynamic> toServer() => {
    'contractId': ?contractId,
    if (proposalId != null)
      'proposal': {'id': proposalId, 'accepted': accepted, 'reason': ?reason},
  };
}
