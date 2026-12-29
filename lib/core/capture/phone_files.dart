import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'captured.dart';
import 'photo_image.dart';
import 'ports.dart';
import 'shared_sound.dart';

/// PERFORMANCE.md §3: a photo is 1920 px on its long side, JPEG 80.
class PhoneFiles implements FileStore {
  static const _side = 1920;
  static const _shortSide = 1080;
  static const _quality = 80;

  /// One large photo as the camera makes it, before it is reduced.
  static const _room = 4 * 1024 * 1024;

  Directory? _folder;

  Future<Directory> _open() async => _folder ??= await Directory(
    p.join((await getApplicationDocumentsDirectory()).path, 'media'),
  ).create(recursive: true);

  @override
  Future<String> newPath(String name) async =>
      p.join((await _open()).path, name);

  @override
  Future<CapturedFile> keepPhoto(String id, String rawPath) async {
    final path = await newPath('$id.jpg');
    // The plugin keeps the proportions and works outside the drawing thread.
    // The place written by the camera inside the picture is not kept.
    final small = await FlutterImageCompress.compressAndGetFile(
      rawPath,
      path,
      minWidth: _shortSide,
      minHeight: _side,
      quality: _quality,
    );
    try {
      if (small == null) await File(rawPath).copy(path);
      if (!await isWholePhoto(await File(path).readAsBytes())) {
        await delete(path);
        throw const UnreadablePhoto();
      }
      return await _kept(id, MediaKind.photo, path);
    } on FileSystemException {
      // Half a photo proves nothing, and holds the last space.
      await delete(path);
      rethrow;
    } finally {
      await delete(rawPath);
    }
  }

  @override
  Future<CapturedFile?> keepVoice(String id, String path) async {
    final file = File(path);
    if (!file.existsSync() || await file.length() == 0) return null;
    return _kept(id, MediaKind.voice, path);
  }

  @override
  Future<CapturedFile?> keepShared(String id, String path) async {
    final file = File(path);
    final head = Uint8List.fromList(
      await file.openRead(0, 16).expand((bytes) => bytes).toList(),
    );
    try {
      if (!SharedSound.isSound(head)) return null;
      final kept = await newPath('$id.audio');
      await file.copy(kept);
      return await _kept(id, MediaKind.voice, kept);
    } finally {
      await delete(path);
    }
  }

  @override
  Future<CapturedFile?> copy(String id, MediaKind kind, String from) async {
    final file = File(from);
    if (!file.existsSync()) return null;
    final path = await newPath('$id${p.extension(from)}');
    await file.copy(path);
    return _kept(id, kind, path);
  }

  Future<CapturedFile> _kept(String id, MediaKind kind, String path) async =>
      CapturedFile(
        id: id,
        kind: kind,
        path: path,
        sha256: '${await sha256.bind(File(path).openRead()).first}',
      );

  @override
  Future<void> delete(String path) async {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }

  @override
  Future<void> write(String path, List<int> bytes) =>
      File(path).writeAsBytes(bytes, flush: true);

  /// Android gives no simple figure: writing is the only sure answer. Asked
  /// only after a failure.
  @override
  Future<bool> isFull() async {
    final path = await newPath('space');
    try {
      await write(path, Uint8List(_room));
      return false;
    } on FileSystemException {
      return true;
    } finally {
      await delete(path);
    }
  }

  @override
  Future<bool> has(String path) => File(path).exists();

  @override
  Future<List<String>> olderThan(DateTime limit) async => [
    await for (final f in (await _open()).list())
      if ((await f.stat()).modified.isBefore(limit)) f.path,
  ];
}
