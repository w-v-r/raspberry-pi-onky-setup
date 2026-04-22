# Raspberry Pi Stable Diffusion — Usage

Quick reference for generating images with OnnxStream on the Pi (`onky-1`).

## Generate an image

From your Mac:

```bash
ssh onky-1@onky-1.local
./run_sd.sh
```

The script prompts for:

- **Prompt** — text description
- **Steps** — 5–8 is the sweet spot for SDXL Turbo. More steps ≈ more detail, linearly more time
- **Output filename** — pick something unique each run (e.g. `chihuahua-v2.png`), otherwise it overwrites

Expect roughly **~5 minutes per step** at default settings. So 8 steps ≈ 40 minutes. The Pi sits at ~0.4 GB RAM during inference.

When done, exit the SSH session with `exit` or Ctrl-D.

## View the image on your Mac

In a **separate terminal on your Mac** (not the SSH session):

```bash
scp onky-1@onky-1.local:~/<filename>.png ~/Downloads/
open ~/Downloads/<filename>.png
```

Replace `<filename>.png` with whatever you named it.

## Where things live on the Pi

| Path | What it is |
|---|---|
| `~/run_sd.sh` | The prompt-and-generate wrapper script |
| `~/OnnxStream/src/build/sd` | The actual SD binary |
| `~/stable-diffusion-xl-turbo-1.0-anyshape-onnxstream/` | Model weights (~8 GB, already downloaded) |
| `~/*.png` | Your generated images |

Generated images pile up in `~/` on the Pi. Clean up occasionally:

```bash
ssh onky-1@onky-1.local 'ls -lh ~/*.png'   # check what's there
ssh onky-1@onky-1.local 'rm ~/old.png'     # remove specific files
```

## If something breaks

### "No such file or directory: ./OnnxStream/src/build/sd"

The binary is missing. Rebuild it:

```bash
cd ~/OnnxStream/src/build && cmake --build . --config Release -j2
```

### "The model ... was not downloaded"

The `--download A` flag is missing from `run_sd.sh`. Re-apply:

```bash
sed -i 's|--turbo --rpi|--turbo --rpi --download A|' ~/run_sd.sh
```

### Nuclear option — reinstall from scratch

If the install is truly broken, rerun the patched installer (keeps the `~/stable-diffusion-xl-turbo-1.0-anyshape-onnxstream/` weights directory intact — only blows away the build):

```bash
bash ~/install-sd-fixed.sh
```

## Command-line flags (for when you outgrow run_sd.sh)

You can bypass `run_sd.sh` and call `sd` directly for more control:

```bash
./OnnxStream/src/build/sd --turbo --rpi --download A \
  --prompt "your prompt" \
  --neg-prompt "things to avoid" \
  --steps 8 \
  --seed 42 \
  --output myimage.png
```

Useful flags:

- `--seed <n>` — reproducible output; same seed + prompt + steps = same image
- `--res 768x768` — output resolution (default 512x512). Larger = slower
- `--ram` — loads UNET entirely into RAM; faster per-step but uses more memory
- `--preview-steps` — saves a low-res thumbnail after each step so you can watch progress

Full flag list: run `./OnnxStream/src/build/sd --help` or see [OnnxStream README](https://github.com/vitoplantamura/OnnxStream#readme).
