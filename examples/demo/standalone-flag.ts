// Evaluated before the MoonBit module: its main() should register the app
// without opening a window, because standalone.ts mounts the host itself with
// the packaged options (including the app icon).
(globalThis as any).__gpuix_mb_no_window = true;
