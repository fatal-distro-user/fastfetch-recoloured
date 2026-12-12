# Fastfetch Recoloured

A custom fork of [Fastfetch](https://github.com/fastfetch-cli/fastfetch) (v2.57.1) with **all 509 built-in OS/distro logos upgraded to 24-bit truecolor art** and a **sub-15ms high-density grouped dashboard** compiled directly into the binary — zero config file needed.

## Highlights

- **All 509 Built-In Logos Upgraded (Compiled into the Binary)**:
  - **33 hand-crafted 32×32 half-block geometric hero emblems** (`Kubuntu`, `ubuntu`, `arch`, `Debian`, `Fedora`, `NixOS`, `Gentoo`, `linuxmint`, `manjaro`, `opensuse`, `EndeavourOS`, `pop`, `CachyOS`, `Kali`, `Alpine`, `void`, `Freebsd`, `Apple`, `macOS`, `Windows 11`, `Windows`, `Linux`, `Garuda`, `nobara`, `Zorin`, `Elementary`, `SteamOS`, `rhel`, `rocky`, `Almalinux`, `android`, `Xubuntu`, `CentOS`) with authentic per-distro truecolor gradients.
  - **476 upgraded built-in logos** covering every remaining fastfetch distro — legacy `dMMyyysssoo` raster blobs converted into shaded Unicode blocks (`█▓▒░`), line art & Unicode/braille logos preserved cleanly, all upgraded to 24-bit truecolor gradients.
  - **Pipe-safe**: `fastfetch --pipe true` and piped stdout automatically strip embedded ANSI escape codes cleanly.
- **Fast High-Density Default Layout (`presets/recoloured.jsonc`)**:
  - Baked into the binary as the zero-config default (and also installed as a preset: `fastfetch -c recoloured`).
  - Grouped sections (`System`, `Desktop`, `Hardware`, `Network & Load`, `Palette`) with universal Unicode glyphs (no Nerd Font required), color-coded `━`/`─` percentage bars, live CPU/GPU temperatures, Wi-Fi band/signal, and automatic desktop/laptop battery handling.
  - Runs in **~10–15 ms** with threaded module execution and zero slow network/probe modules.
  - 100% backwards compatible: user `~/.config/fastfetch/config.jsonc`, `-c none`, `NO_CONFIG=1`, `-s`, and `-l <distro>` all work natively.
- **KDE Plasma 6.6+ Wayland Fix**:
  - Includes the missing `kde_output_device_mode_v2_listener.flags` stub handler and Wayland protocol version clamping.

## Installation

### Quick Install (Any Linux `amd64` / `arm64`)
```bash
# User install (~/.local/bin, no sudo required)
curl -fsSL https://raw.githubusercontent.com/fatal-distro-user/fastfetch-recoloured/main/install.sh | bash

# System-wide install (/usr/local/bin)
curl -fsSL https://raw.githubusercontent.com/fatal-distro-user/fastfetch-recoloured/main/install.sh | sudo bash -s -- --system
```

### Debian / Ubuntu / Kubuntu / Mint / Pop!_OS (`.deb`)
Download the latest `.deb` from [GitHub Releases](https://github.com/fatal-distro-user/fastfetch-recoloured/releases/latest) and run:
```bash
sudo apt install ./fastfetch-recoloured_2.57.1-1_amd64.deb
```

### Arch Linux / CachyOS / EndeavourOS / Manjaro (`PKGBUILD`)
```bash
git clone https://github.com/fatal-distro-user/fastfetch-recoloured.git
cd fastfetch-recoloured/packaging
makepkg -si
```

### Build from Source
```bash
git clone https://github.com/fatal-distro-user/fastfetch-recoloured.git
cd fastfetch-recoloured
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --target fastfetch -j"$(nproc)"
./build/fastfetch
```

To build `.deb` and `.tar.gz` packages locally:
```bash
./scripts/build-packages.sh
```

## Usage

```bash
fastfetch                  # Auto-detects distro logo + fast grouped dashboard
fastfetch -l arch          # Try any of the 509 compiled-in truecolor logos
fastfetch -l ubuntu
fastfetch -l nixos
fastfetch -l apple
fastfetch --list-logos     # List all 509 built-in logos
fastfetch -c none          # Classic minimal fastfetch layout
```

## Credits & License

Built on top of upstream [fastfetch-cli/fastfetch](https://github.com/fastfetch-cli/fastfetch). Released under the **MIT License** (see [LICENSE](LICENSE)).
