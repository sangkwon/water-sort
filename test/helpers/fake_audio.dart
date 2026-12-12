import 'dart:io';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the audioplayers platform channels so Flame audio works silently
/// in widget tests (there is no native plugin under `flutter test`): players
/// are "created", and every source reports itself prepared at once.
///
/// It also pre-fills Flame's audio cache with placeholder files: otherwise the
/// cache copies each asset to a temp file with real file I/O, which never
/// finishes under a widget test's fake clock.
/// Call it in setUp: the test binding clears channel mocks after each test.
void installFakeAudio() {
  final dir = Directory.systemTemp.createTempSync('watersort_audio_');
  for (final asset in Directory('assets/audio').listSync().whereType<File>()) {
    final fileName = asset.uri.pathSegments.last;
    final placeholder = File('${dir.path}/$fileName')..writeAsBytesSync(const [0]);
    FlameAudio.audioCache.loadedFiles[fileName] = placeholder.uri;
  }

  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final sinks = <String, MockStreamHandlerEventSink>{};

  messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (_) async => null);
  messenger.setMockStreamHandler(
    const EventChannel('xyz.luan/audioplayers.global/events'),
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
  messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
    final id = (call.arguments as Map)['playerId'] as String;
    if (call.method == 'create') {
      messenger.setMockStreamHandler(
        EventChannel('xyz.luan/audioplayers/events/$id'),
        MockStreamHandler.inline(onListen: (_, sink) {
          sinks[id] = sink;
        }),
      );
    } else if (call.method.startsWith('setSource')) {
      sinks[id]?.success({'event': 'audio.onPrepared', 'value': true});
    }
    return null;
  });
}

/// Initializes audioplayers' global scope outside any widget test.
///
/// The scope caches its init future in a static field. If the first widget
/// test created it, that future belongs to the test's fake-async zone, which
/// is gone once the test ends, and every later test awaiting it hangs.
/// Call it from setUpAll, which runs in a real zone.
Future<void> initAudioOutsideFakeAsync() async {
  installFakeAudio();
  await AudioPlayer.global.ensureInitialized();
}
