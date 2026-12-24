/// 30 s, 1 min, 2 min … 30 min at most (SYNC.md §3).
Duration waitAfter(int tries) {
  const first = Duration(seconds: 30);
  const longest = Duration(minutes: 30);
  if (tries > 6) return longest;
  final wait = first * (1 << (tries < 1 ? 0 : tries - 1));
  return wait > longest ? longest : wait;
}
