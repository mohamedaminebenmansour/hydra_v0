import 'dart:io';

import 'package:flutter/painting.dart';

/// A photo of the phone for a screen. Null when it has left the phone.
ImageProvider? photoImage(String? path) =>
    path == null ? null : FileImage(File(path));
