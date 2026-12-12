<h1 align='center'>term-nixCfg</h1>
<div align='center'>
    <p></p>
    <div align='center'>
        <a href='https://github.com/DivitMittal/term-nixCfg'>
            <img src='https://img.shields.io/github/repo-size/DivitMittal/term-nixCfg?&style=for-the-badge&logo=github'>
        </a>
        <a href='https://github.com/DivitMittal/term-nixCfg/blob/master/LICENSE'>
            <img src='https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=HONCL--1.0&logo=unlicense'/>
        </a>
    </div>
    <br>
</div>

---

<div align='center'>
    <a href="https://github.com/DivitMittal/term-nixCfg/actions/workflows/flake-check.yml">
        <img src="https://github.com/DivitMittal/term-nixCfg/actions/workflows/flake-check.yml/badge.svg" alt="Nix Flake Check"/>
    </a>
    <a href="https://github.com/DivitMittal/term-nixCfg/actions/workflows/flake-lock-update.yml">
        <img src="https://github.com/DivitMittal/term-nixCfg/actions/workflows/flake-lock-update.yml/badge.svg" alt="Update Flake Lock"/>
    </a>
</div>

---
This repository manages terminal emulator and multiplexer configurations as a [Nix flake](https://nixos.wiki/wiki/Flakes), consumed by [infra-nixCfg](https://github.com/DivitMittal/infra-nixCfg) via home-manager.

## Contents

| Directory | Description |
|---|---|
| `config/home/gui/emulators/wezterm/` | Pure-Lua [WezTerm](https://github.com/wez/wezterm) config (font, bindings, smart-splits, tabline) |
| `config/home/gui/emulators/kitty/` | [Kitty](https://github.com/kovidgoyal/kitty) config and custom theme |
| `config/home/gui/emulators/rex/` | Lua [Rex](https://superlogical.com) client config (`init.lua` keybindings for panes, tabs, and sessions) |
| `config/` | home-manager modules that install emulator and multiplexer configs into `$XDG_CONFIG_HOME` |
| `flake/` | Dev environment, formatters, pre-commit hooks, packages, and CI actions |
| `pkgs/` | nvfetcher-managed external package sources and macOS binary packages (`pkgs/darwin/rex-bin/`) |

Multiplexers managed: **tmux** (native home-manager), **zellij**, **screen**.

## Rex (macOS)

[lazyrex](https://github.com/rbobillot/lazyrex) is installed with Rex. Run `lazyrex` to manage local sessions or `lazyrex -S <label>` for a Rex host. Set `termNixCfg.rex.lazyrex.enable = false;` to opt out or override `termNixCfg.rex.lazyrex.package`.

[Axel](https://github.com/lgalabru/axel) is installed with Rex on Intel and Apple Silicon. With a harness such as Codex or Claude Code on `PATH`, run `axel setup --custom` inside Rex to choose an agent and permissions, then launch `axel`. Set `termNixCfg.rex.axel.enable = false;` to opt out or override `termNixCfg.rex.axel.package` to use another build.

[Rex](https://superlogical.com) is packaged and configured for Darwin (`isDarwin`) in the `gui` home-manager profile:

- **Package (`pkgs/darwin/rex-bin/`)**: Unpacks the signed universal (`x86_64` + `arm64`) preview DMG via `7zz`, installs `Rex.app`, and exposes the bundled `rex` server/CLI binary at `$out/bin/rex`. Also exported as `packages.<darwin>.rex-bin`.
- **Source updates**: `pkgs/nvfetcher.toml` tracks the Rex preview Sparkle appcast; run `pkgs-update` in the devshell to refresh `pkgs/_sources/`.
- **Module (`config/home/gui/rex.nix`)**: Exposes `termNixCfg.rex` (`enable` defaults to `true`, `package` defaults to `pkgs/darwin/rex-bin`, and `agentConfig` appends optional Lua to `$XDG_CONFIG_HOME/rex/init.lua` after `config/home/gui/emulators/rex/init.lua`).

## Development

```bash
nix develop   # enter devshell (auto-activated via direnv)
pkgs-update   # refresh nvfetcher-generated package sources
nix fmt       # format Nix (alejandra + deadnix + statix) and Lua (stylua)
nix flake check
```

## For AI Agents

Context files (`AGENTS.md`, `CLAUDE.md`) are generated — not committed. Run `apm compile` before exploring the repo to get directory-level guidance.

## Related Repositories

- [DivitMittal/infra-nixCfg](https://github.com/DivitMittal/infra-nixCfg): Main Nix configurations repository
