import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Below this size, parsing is quicker than starting an isolate to do it
const int backgroundParsingThreshold = 50 * 1024;

/// Decodes a UTF-8 JSON response and maps it with [parser], in a background isolate if it's large so that the UI stays
/// smooth in the meantime. Web has no isolates, everything runs on the main thread there.
///
/// [parser] is sent to the isolate, so it must be a top level or static function.
Future<T> parseJson<T>(Uint8List bytes, T Function(Object? json) parser) async {
  final job = (bytes: bytes, parser: parser);
  return bytes.length < backgroundParsingThreshold ? _parse<T>(job) : compute(_parse<T>, job, debugLabel: 'parseJson');
}

T _parse<T>(({Uint8List bytes, T Function(Object? json) parser}) job) =>
    job.parser(utf8.decoder.fuse(json.decoder).convert(job.bytes));
