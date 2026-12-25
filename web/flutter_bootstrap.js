{{flutter_js}}
{{flutter_build_config}}

// Which build runs is Flutter's own choice, unless the address says otherwise:
//   ?wasm=1  WebAssembly in Safari and Firefox too, where Flutter leaves it off
//   ?wasm=0  JavaScript everywhere
// https://docs.flutter.dev/platform-integration/web/initialization
const wasmOption = new URLSearchParams(window.location.search).get('wasm');
const config = {};
if (wasmOption === '1') {
  config.wasmAllowList = { webkit: true, gecko: true };
} else if (wasmOption === '0') {
  config.wasmAllowList = { blink: false, webkit: false, gecko: false, unknown: false };
}

_flutter.loader.load({
  config,
  onEntrypointLoaded: async (engineInitializer) => {
    // Looks at what was really downloaded: a browser that cannot run the
    // WebAssembly build falls back to JavaScript even with ?wasm=1.
    const isWasm = performance
      .getEntriesByType('resource')
      .some((entry) => entry.name.includes('main.dart.wasm'));
    console.log(
      `Water Sort web: ${isWasm ? 'wasm' : 'js'}` +
        ` (?wasm=${wasmOption ?? 'not set'}, crossOriginIsolated=${window.crossOriginIsolated})`,
    );
    const appRunner = await engineInitializer.initializeEngine(config);
    await appRunner.runApp();
  },
});
