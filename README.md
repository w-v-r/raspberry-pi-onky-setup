# raspberry-pi-onky-setup

A working installer for the Raspberry Pi Foundation's [AI images on Raspberry Pi](https://projects.raspberrypi.org/en/projects/ai-images-on-pi/1) tutorial, which uses [OnnxStream](https://github.com/vitoplantamura/OnnxStream) to run Stable Diffusion XL Turbo locally on a Pi.

The original tutorial points users at:

```
wget -qO- rpf.io/install-sd | bash
```

…which fetches [MarcScott's `sd_install` gist](https://gist.github.com/MarcScott/4023f4486fb402c2201bffc19df9ceba). As of April 2026 that script no longer produces a working install. This repo is a drop-in replacement.

## What was broken

Three things conspired to break the original flow:

1. **XNNPACK version skew.** The gist pre-clones XNNPACK at commit `1c8ee1b68f…` and passes it to OnnxStream via `-DXNNPACK_DIR`. OnnxStream's own `src/CMakeLists.txt` pins XNNPACK to a *different* commit (`5671db05…`) via `ExternalProject_Add`, and `onnxstream.cpp` calls `xnn_run_binary_elementwise_nd`, which doesn't exist in `1c8ee1b68f…`. Result: compile error inside `onnxstream.cpp`, build aborts, `sd` binary never produced.
2. **Parallelism + memory.** The original uses unbounded `cmake --build`, which on a Pi with `MAX_SPEED=ON` can OOM.
3. **Missing `--download` flag.** The generated `run_sd.sh` calls `sd` without `--download A`, so on first run the binary exits with `"The model ... was not downloaded"` instead of fetching the weights.

## The fix

`install-sd-fixed.sh` is a minimal patch of the original gist:

- **Removes the manual XNNPACK pre-clone** and the `-DXNNPACK_DIR=…` flag. OnnxStream's build now downloads the XNNPACK commit it actually wants.
- **Caps parallel build jobs at 2** (`-j2`) to keep memory pressure manageable.
- **Wipes prior broken state** (`~/XNNPACK`, `~/OnnxStream/src/build`) before rebuilding, so it's safe to re-run after a failed attempt.
- **Adds `--download A`** to the generated `run_sd.sh`, so the first invocation auto-fetches the ~8 GB model weights.

Nothing else is changed — same apt dependencies, same OnnxStream clone, same `--turbo --rpi` runtime flags, same `run_sd.sh` prompt-driven UX.

## Quick start

SSH into your Pi, then from its home directory:

```bash
wget -q https://raw.githubusercontent.com/<your-user>/raspberry-pi-onky-setup/main/install-sd-fixed.sh
bash install-sd-fixed.sh
```

Or copy the script from a Mac:

```bash
scp install-sd-fixed.sh <pi-user>@<pi-host>.local:~/
ssh <pi-user>@<pi-host>.local 'bash ~/install-sd-fixed.sh'
```

Build takes ~1 hour on a Pi 4/5. First image run downloads the SDXL Turbo weights (~8 GB).

Generate an image:

```bash
./run_sd.sh
```

## Day-to-day usage

See [USAGE.md](USAGE.md) for the post-install cheat sheet — how to generate images, view them on your Mac, clean up, and call the `sd` binary directly for things like reproducible seeds or higher resolution.

## Credits

- [vitoplantamura/OnnxStream](https://github.com/vitoplantamura/OnnxStream) — does all the real work
- [Raspberry Pi Foundation tutorial](https://projects.raspberrypi.org/en/projects/ai-images-on-pi/1) — the original guide
- [MarcScott's `sd_install` gist](https://gist.github.com/MarcScott/4023f4486fb402c2201bffc19df9ceba) — the script this one patches
