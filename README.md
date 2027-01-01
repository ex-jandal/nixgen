<p align="center">
  <img src="./assets/nixgen-animated.svg" width="170" alt="Animated nixgen logo: blood rising to fill a NixOS snowflake">
</p>

<h1 align="center">nixgen</h1>

<p align="center">
  <strong>Nix generation explorer and safe cleanup for NixOS, Home Manager, and Devenv.</strong><br>
  A dense, keyboard-first terminal UI and native desktop GUI written in <a href="https://blood-lang.org/">Blood</a>.
</p>

<p align="center">
  <img alt="Written in Blood" src="https://img.shields.io/badge/written%20in-Blood-cf3a3f?style=flat-square">
  <img alt="Interfaces: TUI and native GUI" src="https://img.shields.io/badge/interfaces-TUI%20%2B%20native%20GUI-5277c3?style=flat-square">
  <img alt="Browsing is read-only" src="https://img.shields.io/badge/browsing-read--only-2ea043?style=flat-square">
  <img alt="Cleanup requires preview and typed confirmation" src="https://img.shields.io/badge/cleanup-preview%20%2B%20typed%20confirmation-f59e0b?style=flat-square">
  <img alt="NixOS" src="https://img.shields.io/badge/NixOS-flakes-5277c3?style=flat-square&amp;logo=nixos&amp;logoColor=white">
</p>

[![ex-jandal/nixgen, explained in a one-minute video](https://gitdiagram.com/api/video/file?username=ex-jandal&repo=nixgen&format=poster)](https://gitdiagram.com/ex-jandal/nixgen/video)

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#features">Features</a> ·
  <a href="#install-and-run">Install and run</a> ·
  <a href="#terminal-ui-key-bindings">Key bindings</a> ·
  <a href="#safety-model">Safety</a>
</p>

---

## Overview

**`nixgen` is a read-only-first cockpit for inspecting Nix generations and cleaning them up safely.** It shows System and Home Manager generations plus Devenv environments with closure sizes, compares closures, estimates reclaimable old-generation space, enumerates GC roots, explains dependency chains with `nix why-depends`, and lists installed flakes, registry aliases, and OS symlinks.

The terminal UI is the default entry point:

```sh
nixgen          # terminal UI (default)
nixgen --gui    # native desktop GUI
nixgen --tui    # explicit terminal UI
```

Browsing, comparisons, overviews, GC-root inspection, and dependency queries are **read-only**. Destructive cleanup actions exist only behind full-screen previews and exact-word confirmations. `nixgen` never runs `sudo`, never uses a shell, and never edits files outside those confirmed cleanup actions.

> [!NOTE]
> The repository is at [github.com/ex-jandal/nixgen](https://github.com/ex-jandal/nixgen).

## Scope

### The idea

Nix keeps every generation around, but the answers to *what changed, what still roots it, what is taking space, and what is actually safe to remove* are spread across profile links, store paths, GC roots, and several Nix commands. `nixgen` puts those answers in one dense keyboard-first cockpit and puts a hard confirmation gate in front of every mutation.

### In scope

| Area | What `nixgen` covers |
| --- | --- |
| **Generations** | System, standalone and embedded Home Manager, and Devenv environments |
| **Closure sizes** | Background-loaded per-path closure sizes, shared across tabs and reloads |
| **Comparison** | `nix store diff-closures` with added/removed/changed highlighting and size delta |
| **Discovery** | Fuzzy search, unified overviews, systemd unit detail, GC roots, `why-depends` |
| **Links** | Installed store flakes, local registry aliases, and Nix/NixOS symlink chains |
| **Reclaim** | Old-generation space estimates and safe, previewed cleanup actions |
| **Interfaces** | Terminal UI by default and a native desktop GUI via `--gui` |

### Out of scope

- `nixgen` is not a replacement for `nixos-rebuild`, `home-manager`, or profile switching commands.
- It does not evaluate Nix code, fetch remote flakes, or download the remote flake registry.
- It does not mutate the registry or symlinks, and it never invokes `sudo` or a shell.
- It does not silently delete generations or garbage-collect without a preview and an exact-word confirmation.

## Design principles

| Principle | In practice |
| --- | --- |
| **Read-only by default** | All browsing, overviews, comparisons, roots, and dependency queries only read existing state or run read-only Nix queries. |
| **Explicit consent for mutations** | Every cleanup action opens a full-screen preview with the exact target and argv, then requires typing `DELETE`, `DELETE ALL`, `GC`, or `OPTIMISE`. |
| **Boring, direct execution** | Commands run as argv arrays, never through a shell, and never with `sudo`. |
| **Fast, responsive UI** | Closure sizes load in background workers in both interfaces; the UI keeps redrawing while sizes fill in. |
| **Offline-friendly discovery** | The Links tab reads local store sources and cached registry data without waiting on network access. |
| **Keyboard-first** | Vim-style navigation, search, yank, and actions across both the TUI and the native GUI. |

## Screenshots

### Native GUI

| System generations | Closure comparison |
| :---: | :---: |
| [![System generation table in the native GUI with loaded closure sizes](./docs/screenshots/generations.png)](./docs/screenshots/generations.png) | [![Semantic coloring in the closure comparison view](./docs/screenshots/compare.png)](./docs/screenshots/compare.png) |
| **Links tab** | **Reclaim estimate** |
| [![Links tab with installed flakes, registry aliases, and OS symlinks](./docs/screenshots/links.png)](./docs/screenshots/links.png) | [![Reclaim estimate with loaded closure sizes](./docs/screenshots/reclaim.png)](./docs/screenshots/reclaim.png) |

### Terminal UI

| System generations | Closure comparison |
| :---: | :---: |
| [![System generation table in the terminal UI](./docs/screenshots/tui-generations.png)](./docs/screenshots/tui-generations.png) | [![Closure comparison in the terminal UI](./docs/screenshots/tui-compare.png)](./docs/screenshots/tui-compare.png) |
| **Links tab** | **Reclaim estimate** |
| [![Links tab in the terminal UI](./docs/screenshots/tui-links.png)](./docs/screenshots/tui-links.png) | [![Reclaim estimate in the terminal UI](./docs/screenshots/tui-reclaim.png)](./docs/screenshots/tui-reclaim.png) |

## Features

- **Generations** — System and Home Manager tabs, newest first, with date, current/booted markers, store path, and closure size. Home Manager generations embedded in NixOS are discovered from each system generation's `home-manager-<user>.service` unit and marked `embedded <user>`.
- **Devenv environments** — a Devenv tab discovered from Devenv GC roots under `.devenv`, one row per project, preferring `.devenv/gc/shell` then `.devenv/profile` (falling back to another rooted path). Shows project path, date, closure size, and target store path; supports search, the environment overview (press `c` or `Enter`), and why-depends like other tabs.
- **Devenv environment overview** — press `c`, `Enter`, or `o` on a Devenv row to inspect the project's shell/profile/bash/run paths, exposed applications and their packages, services, declared and runtime processes, tasks, environment variables (from `.devenv/shell-env.sh` and `devenv.nix` declarations, filtering Nix build internals), profile directory counts, and GC roots. Press `/` to filter rows live; `j`/`k`, `Ctrl-D`/`Ctrl-U`, `gg`/`G` scroll; `r` reloads; `Esc` clears the filter first, then returns to the list. Reads files only; no Nix evaluation or shell execution is performed.
- **System overview** — press `o` on a System generation to inspect paths, boot label (from `boot.json`), NixOS specialisations, NixOS version/arch, kernel/initrd, kernel command line, enabled systemd units with their wanted-by targets, environment variables from `etc/set-environment`, command packages grouped from `sw/bin`, and system-path directory counts. Press `/` to filter rows, `w` on a package row to run `nix why-depends` from the generation root to that package, and `Enter` on a systemd unit row to open its unit detail view. Scroll with `j`/`k`, `Ctrl-D`/`Ctrl-U`, `gg`/`G`; press `r` to reload and `Esc` or `o` to return. Reads files and links under the generation store path only.
- **Home Manager overview** — press `o` on a Home generation to inspect the generation, home-path and home-files paths, `home-manager` generation version metadata, user systemd units and wanted-by targets, environment variables from `hm-session-vars.sh`, command packages grouped from `home-path/bin`, profile directory counts, and managed files from `putter.json`. Press `/` to filter rows, `w` on a package row to run `nix why-depends` from the Home generation root to that package, and `y` to yank the selected path. `Esc` clears the filter first, then returns to the list. Embedded NixOS Home Manager generations work without standalone profile links or invoking the `home-manager` CLI.
- **Systemd unit detail** — press `Enter` on a systemd unit row in the System overview to inspect the unit file path and resolved source under the generation store path, `Description`, `Type`, `User`, `ExecStart`/`ExecStop`/`ExecReload`, dependency directives (`After`, `Before`, `Wants`, `Requires`, `WantedBy`), `Environment` lines, and the raw unit file content. Press `y` to yank the selected path, `r` to reload, and `Esc` or `Enter` to return to the System overview.
- **Closure sizes** — loaded through `nix path-info --json -r -s -S`; cached once per store path and shared across generations, tabs, and reloads. Both the TUI and native GUI queue missing paths automatically on open and reload in a background worker, so the UI stays responsive while sizes fill in; press `s` or `Load sizes` to re-queue missing paths.
- **Comparison** — press `c` to compare the selected generation with the newest one (or the two newest when the newest is selected), or mark a generation with `Space` to compare it against the selected one. Differences come from `nix store diff-closures`, with added, removed, and changed packages highlighted and a signed closure-size delta. On the Devenv tab, `c` or `Enter` opens the environment overview instead of comparing closures.
- **Fuzzy search** — press `/`, type a query, and filter the active tab live. Generation number, kind, date, markers, and store path are searchable. Overview views (System, Home Manager, and Devenv) support case-insensitive substring filtering with `/` as well; `Esc` clears the overview filter before closing the view.
- **GC roots** — press `R` for a read-only filesystem walk of `/nix/var/nix/gcroots` grouped by System, Home, Profile, Devenv, and Other; dangling roots are marked explicitly.
- **Why-depends** — from a generation, a GC root, or a package row in the System or Home Manager overview, press `w` to inspect the `nix why-depends` tree. On list and GC root views this opens the prompt for a store path or package; in overviews it uses the generation root and selected package path immediately. Missing dependencies and command errors are shown clearly.
- **Reclaim estimate & safe cleanup** — press `e` for an old-generation summary and reclaimable upper bound. Current and booted generations are excluded; sizes still loading are shown as pending. Shared closures are counted per generation, so actual GC savings may be lower. Press `d` on a generation list row (System/Home) or on a Reclaim row to delete one generation, or `D` in Reclaim to delete all old System and standalone Home generations except current/booted. Press `c` in Reclaim to run `nix-collect-garbage` and `p` to run `nix store optimise` (packages cleaner). Every action opens a preview showing the exact target and argv and requires typing `DELETE`, `DELETE ALL`, `GC`, or `OPTIMISE` before anything runs. Commands run as the current user through direct argv, never a shell and never `sudo`. Embedded Home Manager generations are deleted by deleting their System generation instead.
- **Other flakes and links** — press `4` or cycle to the Links tab. It shows installed flakes found as `/nix/store/*-source` directories containing `flake.nix` (using the flake's description when present, otherwise the store basename), read-only registry flakes from a local-only `nix registry list` call (system and user aliases, plus global aliases when Nix's cached `flake-registry.json` exists, with their target refs and local path resolutions; `nixgen` never downloads the remote flake registry) followed by OS symlink entries for `/etc/nix/registry.json`, `/etc/nix/nix.conf`, `/etc/static/nix/*`, `/run/current-system`, `/run/booted-system`, and the system profile link. Symlink rows show the direct target, resolved final path, and dangling status. Press `y` to yank the resolved path (or target/ref when unresolved).
- **Yank path** — press `y` to copy the selected path through terminal OSC 52 in the terminal UI or through the native system clipboard in the GUI: generation store path in list tabs (Devenv project path on the Devenv tab), selected path in the System, Home Manager, Devenv, or unit detail overviews, resolved target path for GC roots, and store path for reclaim rows.
- **Help overlay** — press `?` from any view for the scrollable key-binding and safety reference; `Esc`, `h`, or `?` closes it and returns to the previous view.
- **Config** — optional TOML file overrides profile directories; invalid configuration displays a clear error instead of crashing.
- **Home Manager module** — exposes `homeManagerModules.default`, installs the package and writes the config file.

## Install and run

### Requirements

- Linux or another Unix with Blood runtime support. Build through the flake or its dev shell to get the Linux graphics and text libraries plus the vendored Blood workspace packages for the native GUI, and run the binary on a machine with a Vulkan driver. The terminal UI has no such requirement and is the default entry point (also selectable with `--tui`).
- Nix installed and `nix` on `PATH` for closure sizes, comparisons, and why-depends.
- The `nix-command` experimental feature enabled for those Nix subcommands. If disabled, `nixgen` stays usable for listing generations, fuzzy search, and GC roots, and shows the Nix error for features that need it.
- Optional: Home Manager profile links under the standard locations or directories configured in the config file. Home Manager embedded as a NixOS module is detected automatically from the system generations, even when no standalone Home Manager profile links exist.
- Optional privileges for destructive cleanup: `nixgen` runs commands as the current user without `sudo`. Deleting System generations, garbage collection, and store optimisation usually need to be run by root (start `nixgen` with appropriate privileges or run the previewed command manually).

### Clone and run from the checkout

```sh
git clone git@github.com:ex-jandal/nixgen.git
cd nixgen

nix run .#                 # run the terminal UI
nix run .# -- --gui        # open the native GUI
nix build .#               # build ./result/bin/nixgen
nix develop -c blood test nix_generation_explorer  # project tests with the pinned toolchain
nix flake check            # build/lint/test check
```

### Run directly from GitHub without cloning

```sh
nix run github:ex-jandal/nixgen                 # run the terminal UI
nix run github:ex-jandal/nixgen -- --gui        # open the native GUI
```

### Add the flake input

```nix
{
  inputs.nixgen.url = "github:ex-jandal/nixgen";
  # ...
}
```

The package installs `nixgen.desktop` and hicolor icons (scalable SVG plus 128, 256, and 512 px PNGs), so after installing it `nixgen` appears in desktop application launchers.

### Home Manager module

The flake exports `homeManagerModules.default`.

```nix
{
  imports = [ inputs.nixgen.homeManagerModules.default ];

  programs.nixgen = {
    enable = true;
    # Optional overrides:
    # package = inputs.nixgen.packages.${pkgs.stdenv.hostPlatform.system}.default;
    # systemProfileDir = "/nix/var/nix/profiles";
    # homeProfileDirs = [
    #   "${config.home.homeDirectory}/.local/state/nix/profiles"
    #   "/nix/var/nix/profiles/per-user/${config.home.username}"
    # ];
  };
}
```

Enabling the module installs `nixgen` into `home.packages` and writes `$XDG_CONFIG_HOME/nixgen/config.toml` (normally `~/.config/nixgen/config.toml`) with the selected profile directories.

## Native GUI

Run `nixgen --gui` to open a native desktop window. It has System, Home, Devenv, and Links tabs; searchable generation lists; a Reload button; automatically background-loaded closure sizes; Mark and Compare for closure diffs; Overview for read-only System, Home Manager, and Devenv details; Why depends for a selected generation or an overview row with a path; GC roots; Reclaim estimate; and the same preview-plus-exact-word confirmation workflow for Delete selected, Delete all old, GC, and Optimise. In a System overview, select a systemd unit row and press Inspect unit or `Enter` for unit detail.

The GUI follows the terminal UI's dense, keyboard-first layout and Melange Dark palette: compact tab/action rows, bordered tables with aligned column headers, a status line, and a contextual key-hint footer. Generation rows show cursor, number, date, closure size, flags, and store path (Devenv rows show project/date/size/store path); Links rows show type, scope, name, target/ref, and resolved; Reclaim rows show kind, generation, date, closure size, and store path; GC roots show kind, root, and target store path. Compare rows color added closures green, removed closures red, and changed closures amber. Selected rows use the Melange selection background with amber cursors, and flags use the terminal UI's semantic colors. Mouse buttons, row clicks, and the scroll wheel still work, but every view can be driven from the keyboard.

### Vim-style keys in the native GUI

- `j`/`k` or `Down`/`Up` move the selection or scroll; `gg` and `G` (also `Home`/`End`) jump to the top and bottom; `Ctrl-D`/`Ctrl-U` move half a page and `PageDown`/`PageUp` move a full page.
- `Ctrl-=` / `Ctrl-+` zoom the GUI in, `Ctrl--` zooms out, and `Ctrl-0` resets to 100%. Layout reflows at the new scale while the window keeps its current size.
- `h`/`l` or `Left`/`Right` cycle tabs on the main screen; `1`–`4` select System, Home, Devenv, and Links directly. In detail, reclaim, and help views, `h` or `Left` goes back.
- `/` focuses the active search or detail filter; `Enter` applies/blurs it and `Esc` clears it.
- Main screen: `Space` (or `m`) marks a generation; `c` or `Enter` compares (opens the environment overview on the Devenv tab); `o` opens the overview; `w` opens why-depends; `R` opens GC roots; `e` opens Reclaim; `d` deletes the selected generation; `D` deletes all old generations; `r` reloads; `s` loads missing closure sizes; `y` yanks the selected path; `?` toggles help; `q` quits.
- Detail/overview screens: `j`/`k` and paging navigate selectable rows only (headings and notes are skipped); `/` filters rows live; `Enter` inspects a systemd service row (and leaves unit detail); `w` runs why-depends for the selected row path; `y` yanks the selected row path; `r` reloads the overview, unit detail, or GC roots; `h`, `Left`, `Esc`, `o`, or `c` returns.
- Reclaim screen: `d` deletes the selected old generation, `D` deletes all old generations, `c` collects garbage, `p` optimises the store, `s` loads sizes, `y` yanks the selected store path, `r` reloads, and `e`/`h`/`Esc` returns.
- Modals: `Enter` submits the confirmation or why-depends prompt; `Esc` cancels. Confirmation still requires typing the exact word shown in the preview.

The GUI does not invoke Nix evaluation, fetch remote flakes, mutate the registry or symlinks, use `sudo`, or run a shell. Window open failures return a clear error suggesting running without `--gui` or using `--tui`. On Linux, the flake supplies the native window host's libraries through `blood-nix.packages.${system}.blood-ui` (Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig, and `wgpu-native` v29), and the Blood `ui` workspace packages needed on Linux are vendored under `pkg/` and listed in `workspace.blood`. Build through the flake or its dev shell to link a native window host; opening the window also requires a Vulkan driver on the machine. A build outside that environment is headless and reports the missing headers, while the terminal UI remains the default.

## Terminal UI key bindings

Run `nixgen` (or `nixgen --tui`) for the terminal interface. Vim-style keys work throughout; search, confirmation, and why-depends prompts accept text input.

<details>
<summary><strong>Generation list</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move selection down / up |
| `Down` / `Up` | Move selection down / up |
| `Ctrl-D` / `Ctrl-U` | Half-page down / up |
| `gg` / `G` | Jump to top / bottom |
| `Home` / `End` | Jump to top / bottom |
| `h` / `l` | Previous / next tab (System → Home → Devenv → Links) |
| `1` / `2` / `3` / `4` | Switch to System / Home / Devenv / Links tabs |
| `Tab` | Cycle to the next tab |
| `/` | Open fuzzy search prompt |
| `Enter` | Keep search filter (in search prompt) or compare |
| `Esc` | Cancel prompt or clear active search filter |
| `Space` | Mark/unmark the selected generation for comparison |
| `o` | Open overview for the selected System/Home/Devenv generation |
| `c` | Open comparison view |
| `w` | Why-depends prompt for the selected generation |
| `R` | Open GC roots view |
| `e` | Open reclaim estimate and safe cleanup actions |
| `d` | Delete selected System/Home generation (requires `DELETE`) |
| `y` | Yank selected path (Devenv: project path) |
| `?` | Open help overlay |
| `r` | Reload generations, config, and sizes |
| `q` | Quit |

</details>

<details>
<summary><strong>System overview view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move selected item |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `/` | Filter overview rows (case-insensitive substring) |
| `w` | Why-depends from selected package row |
| `Enter` | Open systemd unit detail for selected unit row |
| `y` | Yank selected path (system, kernel, package, env path, etc.) |
| `r` | Reload the System overview |
| `Esc` | Clear filter first, else return to the generation list |
| `o` / `c` / `h` / `Left` | Return to the generation list |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Home Manager overview view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move selected item |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `/` | Filter overview rows (case-insensitive substring) |
| `w` | Why-depends from selected package row |
| `y` | Yank selected path (generation, home path, unit, package, etc.) |
| `r` | Reload the Home Manager overview |
| `Esc` | Clear filter first, else return to the generation list |
| `o` / `c` / `h` / `Left` | Return to the generation list |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Devenv overview view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move selected item |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `/` | Filter overview rows (case-insensitive substring) |
| `y` | Yank selected path (paths, apps, env, dirs, roots) |
| `r` | Reload the Devenv overview |
| `Esc` | Clear filter first, else return to the generation list |
| `c` / `o` / `h` / `Left` | Return to the generation list |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Systemd unit detail view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move selected item |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `y` | Yank selected path |
| `r` | Reload the unit detail |
| `Esc` / `Enter` | Return to the System overview |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Comparison view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Scroll diff lines |
| `Ctrl-D` / `Ctrl-U` | Half-page scroll |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `r` | Retry the diff query |
| `Esc` / `c` | Return to the generation list |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>GC roots view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move root selection |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `w` | Why-depends prompt for a non-dangling selected root |
| `y` | Yank resolved target path (or root link path if dangling) |
| `r` | Reload GC roots |
| `Esc` / `Left` | Return to the generation list |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Why-depends view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Scroll output |
| `Ctrl-D` / `Ctrl-U` | Half-page scroll |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `r` | Retry the why-depends query |
| `Esc` / `c` | Return to the previous view |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Reclaim estimate and cleanup view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move old-generation selection |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `y` | Yank selected old generation store path |
| `d` | Delete selected old generation (preview then type `DELETE`) |
| `D` | Delete all old generations (preview then type `DELETE ALL`) |
| `c` | Collect garbage with `nix-collect-garbage` (type `GC`) |
| `p` | Optimise Nix store / packages cleaner (type `OPTIMISE`) |
| `r` | Reload generations |
| `Esc` / `e` / `h` / `Left` | Return to generation list |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Links view</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Move link selection |
| `Ctrl-D` / `Ctrl-U` | Half-page move |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `y` | Yank resolved path or target/reference |
| `r` | Reload registry flakes and OS links |
| `h` / `l` / `Tab` / `1`–`4` | Switch top-level tabs |
| `?` | Open help overlay |
| `q` | Quit |

</details>

<details>
<summary><strong>Confirmation and cleanup result views</strong></summary>

The confirmation view lists the exact target, paths, warnings, and argv, and shows the word that must be typed exactly (`DELETE`, `DELETE ALL`, `GC`, or `OPTIMISE`). Typing edits the input; `Backspace` deletes; `Ctrl-U` clears; `Enter` runs only when the word matches; `Esc` cancels and returns to the previous view. A mismatch shows an error and never runs a command.

The cleanup result view displays the command stdout/stderr while running and after completion, or the permission/process error clearly. `j`/`k` and `Ctrl-D`/`Ctrl-U` scroll; `gg`/`G` and `Home`/`End` jump; `Esc` or `h`/`Left` returns to the previous view. Successful deletions reload generations automatically. No `sudo` is attempted; run `nixgen` or the previewed command with appropriate privileges when required.

</details>

<details>
<summary><strong>Help overlay</strong></summary>

| Key | Action |
| --- | --- |
| `j` / `k` | Scroll help |
| `Ctrl-D` / `Ctrl-U` | Half-page scroll |
| `gg` / `G` | Top / bottom |
| `Home` / `End` | Top / bottom |
| `Esc` / `h` / `Left` / `?` | Return to the previous view |
| `q` | Quit |

</details>

<details>
<summary><strong>Search / Why / Confirmation prompts</strong></summary>

Typing appends text; `Backspace` deletes a character; `Ctrl-U` clears the field; `Enter` submits (or keeps the search filter, or executes a matching confirmation word); `Esc` cancels. In the search prompt, matches update live.

</details>

## Safety model

### Read-only default

- Browsing, generation lists, comparisons, GC-root inspection, why-depends, and all overview views are read-only.
- GC roots are enumerated by reading `/nix/var/nix/gcroots` with filesystem calls. `nix-store --gc --print-roots` is intentionally not used because it can remove stale root links and temporary root files as a side effect.
- Query commands are read-only: `nix path-info`, `nix store diff-closures`, `nix why-depends`, and `nix registry list` (with the flake registry pointed at the local cache or disabled). Arguments are passed directly as argv, never through a shell string. Opening `nixgen` never waits on the remote flake-registry download when offline.
- The Links tab only reads local flake sources in `/nix/store`, the registry listing, and OS symlinks; it does not evaluate Nix code, fetch remote flakes, or modify the registry or symlinks.
- System overview and systemd unit detail only read files and links under the selected generation store path.
- Home Manager overview only reads files and links under the selected Home generation store path and its `home-path` / `home-files` links.
- Embedded Home Manager generations are discovered by scanning system generation `home-manager-<user>.service` units; standalone profile links are still checked first.
- Devenv environment overview only reads project files and links under `.devenv` and `devenv.nix`.
- Reclaim estimate and generation sizes are informational only.
- Yank writes only to the clipboard (system clipboard in the GUI, OSC 52 escape sequence in the terminal UI); no files are written.
- `nixgen` does not invoke `nixos-rebuild`, `home-manager`, or profile switching commands.

### Confirmed cleanup only

- Destructive actions are only reachable through a full-screen preview that shows the target, profile/link paths, exact command, warnings, and the exact word to type. Pressing `Enter` with a non-matching word never queues a command; `Esc` cancels.
- Supported destructive commands are `nix-env --profile <path> --delete-generations <numbers>`, `nix-collect-garbage`, and `nix store optimise`. Each runs directly by argv with no shell.
- Deletion refuses current and booted generations, refuses embedded Home Manager rows (delete their System generation instead), and refuses Devenv environments. Bulk delete explicitly lists every generation number and keeps current/booted entries.
- `D` delete-all never uses `nix-env --delete-generations old`; it passes explicit numbers so protected generations cannot be swept by surprise.
- `nixgen` never invokes `sudo` or any other privilege escalation. Commands run as the current user; permission failures are shown in the cleanup result view.
- `nix-collect-garbage` and `nix store optimise` affect the whole Nix store and generally need root on NixOS. The preview shows the exact command if you prefer to run it manually with elevated privileges.

## Configuration

`nixgen` looks for a TOML config file in this order:

1. `$NIXGEN_CONFIG` (explicit file path)
2. `$XDG_CONFIG_HOME/nixgen/config.toml`
3. `$HOME/.config/nixgen/config.toml`

A missing file is fine and means defaults. An unreadable or malformed file shows a config error in the generation panel, with `r` to reload after fixing it.

```toml
# Directory containing system-N-link symlinks.
system_profile_dir = "/nix/var/nix/profiles"

# Candidate Home Manager profile directories, checked in order.
# If omitted, nixgen checks:
#   $HOME/.local/state/nix/profiles
#   /nix/var/nix/profiles/per-user/$USER
home_profile_dirs = [
  "/home/me/.local/state/nix/profiles",
  "/nix/var/nix/profiles/per-user/me",
]
```

Unknown keys and wrong value types are reported as config errors. The Home Manager module generates this exact format; see `fixtures/config-hm-example.toml`.

## Error handling and limitations

- Missing Home Manager profile directories produce a clear message; the System and Devenv tabs remain usable. If standalone Home Manager profile links are absent or contain no generations, `nixgen` falls back to embedded Home Manager units in the System generations. An empty Devenv tab simply reports that no devenv environments were found.
- A disabled `nix-command` experimental feature produces the underlying Nix error for closure sizes, comparisons, and why-depends. Listing, fuzzy search, and GC roots still work.
- Unreadable or dangling profile/root paths never panic; they are shown as errors, skipped, or labeled `dangling`.
- Closure sizes are queried per unique generation store path. Large closures can take a few seconds; pending cells show `…` until the background worker finishes. System, Home Manager, Devenv, and unit detail overviews read generation files synchronously on demand and can be reloaded with `r`.
- Embedded Home Manager generations are deduplicated by Home generation store path and labeled with the newest system generation number/date; `current` and `booted` are derived from the current and booted system generation's Home Manager service path.
- Overview search is a case-insensitive substring match over displayed row fields rather than the fuzzy matcher used by the generation lists.
- Cleanup commands run asynchronously in a background worker. Delete, GC, and optimise failures show the process stderr/stdout without crashing; a Delete-all across both profiles stops at the first failing command and reports the error. Re-run `r` after fixing permissions to refresh the lists.
- Reclaim and Delete-all exclude derived embedded Home Manager rows; standalone Home rows are deleted through their `home-manager` profile. Embedded Home Manager lives under the System profile.
- `nix-collect-garbage` and `nix store optimise` affect the whole Nix store and generally need root on NixOS. The preview shows the exact command if you prefer to run it manually with elevated privileges.
- Reclaim estimate sums closure sizes of old System/Home generations; because closures overlap, it is an upper bound rather than an exact GC savings number. Pending sizes are reported explicitly.
- Yank uses OSC 52 in the terminal UI; terminals that disable clipboard writes will ignore the sequence. The native GUI writes the selected path to the system clipboard through the window host. `nixgen` itself does not shell out to `xclip`, `wl-copy`, or similar tools.
- Native GUI closure-size queries run in a background worker fed by the event loop, matching the terminal UI, so the window keeps redrawing while sizes fill in. Comparisons, why-depends, overview reads, and confirmed cleanup commands still run synchronously on the UI thread when invoked and can pause the window for slow operations. Headless tests cover GUI drawing, Vim key routing, and state transitions without requiring a graphics device.
- GC roots are the links under `/nix/var/nix/gcroots`; runtime-only temporary roots and kernel/other non-link state are not enumerated.
- Generation search is fuzzy over displayed metadata (number, kind, date, markers, store path).
- Links scans `/nix/store/*-source` directories for `flake.nix` and reads a top-level description line without evaluating Nix; entries lacking a description use the store basename. It also runs `nix registry list` to include system, user, and global registry aliases; if the command fails, the error is shown while OS symlink rows still load. OS links are a fixed set of common Nix/NixOS symlink paths and are only shown when the path is a symlink. Registry path targets and symlinks are checked for existence to mark dangling rows. No network fetch or Nix evaluation is performed.

## How it works

```text
Nix profiles + GC roots + local store + local registry cache
                         │
                         ▼
nix.blood ── Nix backend: direct argv queries, read-only filesystem reads,
             background workers, generation / link / overview collection
                         │
                         ▼
model.blood ── Pure parsing, normalization, diff classification, matching,
               overview models, config parsing
                         │
              ┌──────────┴──────────┐
              ▼                     ▼
ui.blood (TUI)               gui.blood (native GUI)
default entry point          opened with --gui
```

The native GUI and terminal UI share the same backend and pure model layer, so generation discovery, size caching, closure comparison, safety checks, and key semantics stay aligned.

## Project layout

| File | Purpose |
| --- | --- |
| `model.blood` | Pure model/parsing/matching: generations, sizes, diff lines, GC roots, why-output, registry parser, overview parsers, fuzzy search, config TOML |
| `nix.blood` | Backend service and live layer: generation loading, Nix commands with direct argv, registry/link collection, GC root walk, overview collection, config file loading |
| `ui.blood` | TUI state, key handling, background worker entry points, Melange Dark rendering |
| `gui.blood` | Native desktop GUI state, screens, and reusable Nix backend calls |
| `main.blood` | Entry point: default terminal UI, `--gui` native GUI, `--tui` explicit terminal UI, `--help`, CLI dispatch |
| `model_tests.blood`, `nix_tests.blood`, `ui_tests.blood`, `gui_tests.blood` | Unit and headless UI tests |
| `fixtures/` | Real outputs from the host's Nix 2.35.6 and Home Manager-generated config examples |
| `assets/` | Logo, animated logo, PNG icons, and desktop entry |
| `docs/screenshots/` | Native GUI and terminal UI screenshots |

## Development

```sh
blood check
blood lint
blood test
nix flake check
```

Tests do not run Nix against the host for feature behavior: parsing, diff classification, GC-root classification, fuzzy search, registry parsing, config parsing, argv construction, cache deduplication, and UI state transitions are tested with real saved fixtures and in-memory state. Destructive cleanup tests verify argv, protected-generation guards, typed confirmation gates, and cancellation without executing any destructive command against the host. PTY smoke checks exercise the real Nix integration.

Fixtures currently include:

- `fixtures/system-profiles.tsv`, `fixtures/profile-links.txt`, `fixtures/nix-version.txt`
- `fixtures/path-info-libunistring.json`, `fixtures/path-info-libunistring-format2.json`, `fixtures/path-info-system-root.json`
- `fixtures/store-diff-592-603.txt`, `fixtures/store-diff-602-603.txt`, `fixtures/store-diff-same.txt`
- `fixtures/why-depends-system-bash.txt`, `fixtures/why-depends-not-dep.txt`
- `fixtures/config-hm-example.toml`
- `fixtures/bootspec-example.json`, `fixtures/hm-putter-example.json`, `fixtures/unit-home-manager.service`, `fixtures/unit-sshd.service`

---

<p align="center">
  <a href="https://github.com/ex-jandal/nixgen">github.com/ex-jandal/nixgen</a> ·
  built with <a href="https://blood-lang.org/">Blood</a>
</p>
