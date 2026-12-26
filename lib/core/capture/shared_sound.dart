import 'package:flutter/foundation.dart';

/// A sound that another app gave to this one with « Partager ».
@immutable
class SharedSound {
  const SharedSound({
    required this.path,
    required this.name,
    required this.size,
  });

  /// A copy, already in the folder of this app.
  final String path;

  /// The name that the other app gives: « PTT-20260120-WA0003.opus ».
  final String name;
  final int size;

  /// The limit of the server for one sound.
  static const mostBytes = 2 * 1024 * 1024;

  /// The first bytes say what it is, never its name: what WhatsApp, a browser
  /// or a phone records.
  static bool isSound(Uint8List head) {
    bool has(int at, List<int> bytes) =>
        head.length >= at + bytes.length &&
        listEquals(head.sublist(at, at + bytes.length), bytes);
    return has(0, const [0x4F, 0x67, 0x67, 0x53]) || // OggS
        has(4, const [0x66, 0x74, 0x79, 0x70]) || // ftyp
        has(0, const [0x1A, 0x45, 0xDF, 0xA3]); // WebM
  }

  static final _full = RegExp(
    r'(20\d\d)-(\d\d)-(\d\d)\D{1,6}(\d{1,2})[.:h](\d\d)(?:[.:](\d\d))?\s*([AaPp][Mm])?',
  );
  static final _day = RegExp(
    r'(?:PTT|AUD)-(20\d\d)(\d\d)(\d\d)-WA',
    caseSensitive: false,
  );

  /// When it was said, read in its name like on the website. Android gives the
  /// day only: noon, which the office sees as « le nom du fichier ». Null when
  /// the name says nothing: never the date of the file, which is the download.
  DateTime? get saidAt {
    int number(String? s) => int.parse(s ?? '0');
    if (_full.firstMatch(name) case final m?) {
      final half = m[7]?.toLowerCase();
      final hour =
          number(m[4]) % (half == null ? 24 : 12) + (half == 'pm' ? 12 : 0);
      return _real(
        number(m[1]),
        number(m[2]),
        number(m[3]),
        hour,
        number(m[5]),
        number(m[6]),
      );
    }
    final m = _day.firstMatch(name);
    return m == null
        ? null
        : _real(number(m[1]), number(m[2]), number(m[3]), 12, 0, 0);
  }

  static DateTime? _real(int y, int mo, int d, int h, int mi, int s) {
    final at = DateTime(y, mo, d, h, mi, s);
    return at.month == mo && at.day == d && mi < 60 ? at : null;
  }
}
