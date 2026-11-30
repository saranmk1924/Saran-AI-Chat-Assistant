// Picks the right file for each platform: the web version on the web,
// the stub everywhere else. The web file is never compiled on phones.
export 'streaming_adapter_stub.dart'
    if (dart.library.js_interop) 'streaming_adapter_web.dart';